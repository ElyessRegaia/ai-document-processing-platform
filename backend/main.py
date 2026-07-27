import tempfile
from contextlib import asynccontextmanager
from pathlib import Path

import pandas as pd
from fastapi import (
    FastAPI,
    File,
    HTTPException,
    Request,
    UploadFile,
)
from fastapi.responses import FileResponse
from fastapi.staticfiles import StaticFiles

from ai_pipeline.pipeline import (
    load_employees,
    normalize_matricule,
    process_document_with_matching,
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


@asynccontextmanager
async def lifespan(app: FastAPI):
    """
    Charge le référentiel une seule fois au démarrage
    et le partage entre toutes les analyses.
    """

    if not PERSONNEL_FILE_PATH.exists():
        raise RuntimeError(
            "Référentiel personnel introuvable : "
            f"{PERSONNEL_FILE_PATH}"
        )

    employees_df = load_employees(
        PERSONNEL_FILE_PATH
    )

    app.state.employees_df = employees_df

    print(
        f"Référentiel chargé : "
        f"{len(employees_df)} employé(s)"
    )

    yield

    # Nettoyage lors de l'arrêt de l'application
    del app.state.employees_df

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
        if not (
            document.filename or ""
        ).lower().endswith(".docx")
    ]

    if invalid_files:
        raise HTTPException(
            status_code=400,
            detail=(
                "Seuls les documents DOCX sont "
                "acceptés pour ce test : "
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
