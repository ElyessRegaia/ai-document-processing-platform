import tempfile
from contextlib import asynccontextmanager
from pathlib import Path

import pandas as pd
from dotenv import load_dotenv
from fastapi import (
    FastAPI,
    File,
    HTTPException,
    Request,
    UploadFile,
)
from fastapi.responses import FileResponse
from fastapi.staticfiles import StaticFiles

from ai_pipeline.graph import GraphAutoSync
from ai_pipeline.graphrag import GraphRagService
from ai_pipeline.graphrag.schemas import (
    GraphRagRequest,
    GraphRagResponse,
    GraphRagStatus,
)
from ai_pipeline.extraction.document_reader import extract_text
from ai_pipeline.extraction.ocr import get_ocr_status
from ai_pipeline.extraction.text_cleaner import clean_text
from ai_pipeline.pipeline import (
    load_employees,
    normalize_matricule,
    process_document_with_matching,
)
from ai_pipeline.search.pgvector_search_engine import (
    PgVectorSearchEngine,
    SearchIndexError,
)
from ai_pipeline.search.schemas import (
    DeleteDocumentResponse,
    IndexDocumentRequest,
    IndexDocumentResponse,
    SearchIndexStatus,
    SearchRequest,
    SearchResponse,
)
# Racine du projet STAGE
BASE_DIR = Path(__file__).resolve().parent.parent

BACKEND_DIR = Path(__file__).resolve().parent

# Référentiel connu par le serveur
PERSONNEL_FILE_PATH = (
    BASE_DIR
    / "storage"
    / "referentiels"
    / "personnel.xlsx"
)

EXTRACTABLE_EXTENSIONS = {
    ".docx", ".pdf", ".doc", ".png", ".jpg", ".jpeg", ".tif", ".tiff"
}
ANALYZABLE_EXTENSIONS = {".docx", ".pdf", ".png", ".jpg", ".jpeg"}


@asynccontextmanager
async def lifespan(app: FastAPI):
    """
    Charge le référentiel une seule fois au démarrage
    et le partage entre toutes les analyses.
    """

    load_dotenv(BASE_DIR / "neo4j" / ".env", override=False)

    if not PERSONNEL_FILE_PATH.exists():
        raise RuntimeError(
            "Référentiel personnel introuvable : "
            f"{PERSONNEL_FILE_PATH}"
        )

    employees_df = load_employees(
        PERSONNEL_FILE_PATH
    )

    app.state.employees_df = employees_df
    app.state.search_engine = PgVectorSearchEngine()
    app.state.graphrag_service = GraphRagService(app.state.search_engine)
    app.state.graph_auto_sync = GraphAutoSync()
    app.state.graph_auto_sync.start()

    print(
        f"Référentiel chargé : "
        f"{len(employees_df)} employé(s)"
    )

    yield

    # Nettoyage lors de l'arrêt de l'application
    await app.state.graph_auto_sync.stop()
    del app.state.employees_df
    del app.state.search_engine
    del app.state.graphrag_service
    del app.state.graph_auto_sync

app = FastAPI(
    title="ADWYA Document Intelligence RH",
    description=(
        "Interface locale de test de la "
        "pipeline documentaire RH."
    ),
    version="0.1.0",
    lifespan=lifespan,  
)
app.mount(
    "/static",
    StaticFiles(
        directory=str(BACKEND_DIR / "static")
    ),
    name="static",
)
  
@app.get("/")
def test_interface():
    return FileResponse(
        path=str(
            BACKEND_DIR
            / "templates"
            / "index.html"
        )
    )

@app.get("/health")
def health() -> dict:
    return {"status": "ok", "service": "document-intelligence-rh"}


@app.get("/api/ocr/status")
def ocr_status() -> dict:
    """Vérifie Tesseract, les langues installées et les formats disponibles."""
    return get_ocr_status()


@app.get("/api/graph/sync/status")
def graph_sync_status(request: Request) -> dict:
    """État de la synchronisation automatique PostgreSQL vers Neo4j."""
    return request.app.state.graph_auto_sync.status()


@app.get("/api/graphrag/status", response_model=GraphRagStatus)
def graphrag_status(request: Request) -> GraphRagStatus:
    """Vérifie les trois briques : Neo4j, pgvector et Qwen/Ollama."""
    return request.app.state.graphrag_service.status()


@app.post("/api/graphrag/chat", response_model=GraphRagResponse)
def graphrag_chat(
    payload: GraphRagRequest,
    request: Request,
) -> GraphRagResponse:
    """Répond avec un contexte limité aux dossiers autorisés par Spring."""
    return request.app.state.graphrag_service.answer(payload)


@app.post("/api/extract-text")
async def extract_document_text(document: UploadFile = File(...)) -> dict:
    """Extrait uniquement le texte, sans classification ni matching."""
    filename = Path(document.filename or "document").name
    extension = Path(filename).suffix.lower()
    if extension not in EXTRACTABLE_EXTENSIONS:
        return {
            "file_name": filename,
            "full_text": "",
            "extraction_method": "unsupported",
            "confidence": 0.0,
            "requires_review": True,
        }

    content = await document.read()
    with tempfile.TemporaryDirectory() as temporary_directory:
        temporary_path = Path(temporary_directory) / filename
        temporary_path.write_bytes(content)
        extraction = extract_text(temporary_path)

    return {
        "file_name": filename,
        "full_text": clean_text(extraction.get("text", "")),
        "extraction_method": extraction.get("method", "unknown"),
        "confidence": extraction.get("confidence", 0.0),
        "page_count": extraction.get("page_count", 0),
        "ocr_page_count": extraction.get("ocr_page_count", 0),
        "requires_review": extraction.get("requires_review", False),
        "warnings": extraction.get("warnings", []),
    }


@app.get(
    "/api/search/index/status",
    response_model=SearchIndexStatus,
)
def search_index_status(request: Request) -> dict:
    """Retourne l'état de l'index sans charger le modèle d'embeddings."""
    return request.app.state.search_engine.status()


@app.post(
    "/api/search/index",
    response_model=IndexDocumentResponse,
)
def index_document(
    payload: IndexDocumentRequest,
    request: Request,
) -> dict:
    """Ajoute ou remplace le texte complet d'un document dans l'index."""
    try:
        return request.app.state.search_engine.index_document(
            **payload.model_dump()
        )
    except ValueError as error:
        raise HTTPException(status_code=400, detail=str(error)) from error
    except SearchIndexError as error:
        raise HTTPException(status_code=500, detail=str(error)) from error


@app.delete(
    "/api/search/index/{document_id}",
    response_model=DeleteDocumentResponse,
)
def delete_indexed_document(
    document_id: str,
    request: Request,
) -> dict:
    """Retire un document et tous ses passages de l'index local."""
    return request.app.state.search_engine.delete_document(document_id)


@app.post(
    "/api/search",
    response_model=SearchResponse,
)
def semantic_search(
    payload: SearchRequest,
    request: Request,
) -> dict:
    """Recherche en langage naturel dans les passages indexés."""
    engine = request.app.state.search_engine
    try:
        results = engine.search(
            payload.query,
            top_k=payload.top_k,
            min_score=payload.min_score,
            document_type=payload.document_type,
            employee_id=payload.employee_id,
        )
        status = engine.status()
        return {
            "query": payload.query,
            "total_indexed_documents": status["total_documents"],
            "total_indexed_chunks": status["total_chunks"],
            "result_count": len(results),
            "results": results,
        }
    except ValueError as error:
        raise HTTPException(status_code=400, detail=str(error)) from error
    except SearchIndexError as error:
        raise HTTPException(status_code=500, detail=str(error)) from error


@app.get("/api/employees")
def list_employees(request: Request) -> dict:
    """Expose le référentiel Excel normalisé pour la synchronisation Spring."""

    employees_df = request.app.state.employees_df

    def optional_text(value) -> str | None:
        if value is None or pd.isna(value):
            return None
        text = str(value).strip()
        return text or None

    def iso_date(value, include_time: bool = False) -> str | None:
        if value is None or pd.isna(value):
            return None

        parsed = pd.to_datetime(value, errors="coerce", dayfirst=True)
        if pd.isna(parsed):
            return None

        converted = parsed.to_pydatetime()
        if include_time:
            return converted.isoformat()
        return converted.date().isoformat()

    employees = []

    for employee in employees_df.to_dict(orient="records"):
        balance = employee.get("solde_conge")

        employees.append({
            "matricule": normalize_matricule(employee.get("matricule")),
            "nom": optional_text(employee.get("nom")),
            "prenom": optional_text(employee.get("prenom")),
            "fonction": optional_text(employee.get("fonction")),
            "site": optional_text(employee.get("site")),
            "service": optional_text(employee.get("service")),
            "dateRecrutement": iso_date(employee.get("date_recrutement")),
            "signataire": normalize_matricule(employee.get("signataire")),
            "email": optional_text(employee.get("email")),
            "soldeConge": (
                float(balance)
                if balance is not None and not pd.isna(balance)
                else None
            ),
            "dernierMajSoldeConge": iso_date(
                employee.get("dernier_maj_solde_conge"),
                include_time=True,
            ),
            "etat": optional_text(employee.get("etat")),
            "statut": optional_text(employee.get("statut")),
            "societe": optional_text(employee.get("societe")),
        })

    return {
        "count": len(employees),
        "employees": employees,
    }


@app.post("/api/analyze")
async def analyze_documents(
    request: Request,
    documents: list[UploadFile] = File(...),
) -> dict:

    if not documents:
        raise HTTPException(
            status_code=400,
            detail="Aucun document n'a été envoyé"
        )

    invalid_files = [
        document.filename
        for document in documents
        if Path(document.filename or "").suffix.lower()
        not in ANALYZABLE_EXTENSIONS
    ]

    if invalid_files:
        raise HTTPException(
            status_code=400,
            detail=(
                "Formats acceptés : DOCX, PDF, PNG, JPG et JPEG. "
                "Fichiers refusés : "
                + ", ".join(
                    str(name)
                    for name in invalid_files
                )
            )
        )

    try:
        # Référentiel déjà chargé au démarrage
        employees_df = (
            request.app.state.employees_df
        )

        with tempfile.TemporaryDirectory() as temporary_directory:
            temporary_path = Path(
                temporary_directory
            )

            results = []

            for document in documents:
                file_name = (
                    document.filename
                    or "document.docx"
                )

                document_path = (
                    temporary_path
                    / Path(file_name).name
                )

                document_path.write_bytes(
                    await document.read()
                )

                result = (
                    process_document_with_matching(
                        str(document_path),
                        employees_df,
                    )
                )

                result.pop("file_path", None)
                result["file_name"] = file_name

                results.append(result)

        summary = {
            "processed": len(results),

            "classified": sum(
                item["classification"][
                    "document_type"
                ] != "unknown"
                for item in results
            ),

            "matched": sum(
                item["matching"]["matched"]
                for item in results
            ),

            "pending_validation": len(results),
            "approved": 0,
            "rejected": 0,
        }

        return {
            "summary": summary,
            "results": results,
        }

    except ValueError as error:
        raise HTTPException(
            status_code=400,
            detail=str(error),
        ) from error

    except Exception as error:
        raise HTTPException(
            status_code=500,
            detail=(
                "Erreur pendant le traitement : "
                f"{error}"
            ),
        ) from error
