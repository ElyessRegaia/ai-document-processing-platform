from ai_pipeline.graphrag.graph_retriever import GraphRetriever, RetrievedContext
from ai_pipeline.graphrag.intent_router import route_intent
from ai_pipeline.graphrag.schemas import (
    ConversationMessage,
    GraphRagRequest,
    GraphRagSource,
)
from ai_pipeline.graphrag.service import GraphRagService


class FakeSearchEngine:
    def status(self):
        return {"ready": True}

    def search(self, *_args, **_kwargs):
        return [
            {
                "document_id": "10",
                "dossier_id": "7",
                "file_name": "autorise.docx",
                "employee_name": "MARIEM ABBASSI",
                "employee_id": "0074",
                "text": "Contrat à durée indéterminée.",
            },
            {
                "document_id": "11",
                "dossier_id": "99",
                "file_name": "interdit.docx",
                "employee_name": "AUTRE EMPLOYE",
                "employee_id": "0099",
                "text": "Contenu non autorisé.",
            },
        ]


class FakeGraphRetriever:
    def available(self):
        return True

    def missing_documents(self, _question, allowed):
        assert allowed == [7]
        return RetrievedContext(
            facts={
                "employee_found": True,
                "employee": {
                    "employee_name": "MARIEM ABBASSI",
                    "matricule": "0074",
                    "dossier_id": 7,
                },
                "missing": [{"label": "Contrat de travail"}],
                "present": [{"label": "Pièce administrative"}],
            },
            sources=[
                GraphRagSource(
                    source_id="S1",
                    source_type="DOSSIER",
                    label="Dossier 0074",
                    dossier_id=7,
                )
            ],
        )

    def employee_documents(self, *_args):
        raise AssertionError("Mauvaise intention")

    def by_type_or_service(self, *_args):
        return RetrievedContext()

    def employee_count(self, _question, allowed):
        assert allowed == [7]
        return RetrievedContext(
            facts={"employee_count": 12, "scope": "périmètre autorisé"},
            sources=[
                GraphRagSource(
                    source_id="G1",
                    source_type="GRAPH",
                    label="Employés autorisés",
                )
            ],
        )

    def document_count(self, _question, allowed):
        assert allowed == [7]
        return RetrievedContext(
            facts={
                "document_count": 18,
                "dossier_count": 7,
                "employee_count": 12,
            },
            sources=[
                GraphRagSource(
                    source_id="G1",
                    source_type="GRAPH",
                    label="Documents autorisés",
                )
            ],
        )

    def employee_document_ranking(self, _question, allowed):
        assert allowed == [7]
        return RetrievedContext(
            facts={
                "ranking_mode": "MOST",
                "employees": [
                    {
                        "employee_name": "MARIEM ABBASSI",
                        "matricule": "0074",
                        "dossier_id": 7,
                        "document_count": 4,
                    }
                ],
            },
            sources=[
                GraphRagSource(
                    source_id="G1",
                    source_type="GRAPH",
                    label="MARIEM ABBASSI",
                    dossier_id=7,
                    employee_name="MARIEM ABBASSI",
                    matricule="0074",
                )
            ],
        )

    def employee_profile(self, _question, allowed):
        assert allowed == [7]
        return RetrievedContext(
            facts={
                "employee_found": True,
                "employee": {
                    "employee_name": "MARIEM ABBASSI",
                    "matricule": "0074",
                    "dossier_id": 7,
                    "job_title": "Déléguée médicale",
                    "service": "PM",
                    "site": "Tunis",
                    "company": "ADWYA",
                },
            },
            sources=[
                GraphRagSource(
                    source_id="G1",
                    source_type="DOSSIER",
                    label="Dossier 0074",
                    dossier_id=7,
                )
            ],
        )


class UnavailableOllama:
    class Settings:
        model = "qwen-test"

    settings = Settings()

    def is_available(self):
        return False


class FollowUpOllama(UnavailableOllama):
    def is_available(self):
        return True

    def classify_intent(self, question):
        assert "Mariem Abbassi" in question
        assert "son service" in question
        return "EMPLOYEE_PROFILE"


class ReturnToWorkSearchEngine(FakeSearchEngine):
    def search(self, *_args, **_kwargs):
        text = (
            "Mme INSAF HAJRI Matricule : 0012 Nous vous invitons à rejoindre "
            "votre poste de travail au plus tard le 20/07/2026."
        )
        return [
            {
                "document_id": "20",
                "dossier_id": "11",
                "file_name": "mise-en-demeure.docx",
                "employee_name": "INSAF HAJRI",
                "employee_id": "0012",
                "text": text,
            },
            {
                "document_id": "21",
                "dossier_id": "73",
                "file_name": "copie.docx",
                "employee_name": "MARIEM ABBASSI",
                "employee_id": "0074",
                "text": text,
            },
        ]


class ExplicitSearchGraph(FakeGraphRetriever):
    def resolve_employee(self, question, allowed):
        assert "Ramzi Saidani" in question
        return {
            "employee_name": "RAMZI SAIDANI",
            "matricule": "0009",
            "dossier_id": 8,
        }


class CapturingSearchEngine(FakeSearchEngine):
    def __init__(self):
        self.parameters = {}

    def search(self, *_args, **kwargs):
        self.parameters = kwargs
        return [
            {
                "document_id": "9",
                "dossier_id": "8",
                "file_name": "Contrat_CDI01.docx",
                "employee_name": "RAMZI SAIDANI",
                "employee_id": "0009",
                "text": "Contrat CDI de Ramzi Saidani.",
            }
        ]


class MissingEmployeeGraph(FakeGraphRetriever):
    def employee_documents(self, *_args):
        return RetrievedContext(facts={"employee_found": False})


def test_intent_router_uses_controlled_routes():
    assert route_intent("Combien d'employés on a ?") == "EMPLOYEE_COUNT"
    assert route_intent("Quels documents manquent à Mariem ?") == (
        "MISSING_DOCUMENTS"
    )
    assert route_intent("Quels documents sont associés à Mariem ?") == (
        "EMPLOYEE_DOCUMENTS"
    )
    assert route_intent("Documents du service Vente") == "TYPE_OR_SERVICE"
    assert route_intent("Qui doit reprendre son poste ?") == "RETURN_TO_WORK"
    assert route_intent("C'est quoi une GED ?") == "GENERAL_KNOWLEDGE"
    assert route_intent("Que peux-tu me dire sur la GED ?") == (
        "GENERAL_KNOWLEDGE"
    )
    assert route_intent("Présente ADWYA et KGS") == "GENERAL_KNOWLEDGE"
    assert route_intent("Salut") == "CONVERSATION"
    assert route_intent("quee peux tu m aider avec") == "CONVERSATION"
    assert route_intent("comment peu tu m aider") == "CONVERSATION"
    assert route_intent("Bonjour, quel employé a le plus de documents ?") == (
        "EMPLOYEE_DOCUMENT_RANKING"
    )
    assert route_intent("Quels salariés n'ont aucun document ?") == (
        "EMPLOYEE_DOCUMENT_RANKING"
    )
    assert route_intent("Combien de documents avons-nous ?") == "DOCUMENT_COUNT"
    assert route_intent("Quel est le poste de Mariem Abbassi ?") == (
        "EMPLOYEE_PROFILE"
    )
    assert route_intent("Retrouve le contrat CDI de Ramzi Saidani") == (
        "SEMANTIC_CONTENT"
    )
    assert route_intent("Trouve la mise à pied de Marwen Hajlaoui") == (
        "SEMANTIC_CONTENT"
    )
    assert route_intent("Retrouve l'avertissement adressé à Afef") == (
        "SEMANTIC_CONTENT"
    )


def test_service_code_does_not_match_inside_a_regular_word():
    assert not GraphRetriever._contains_token("combien d employes", "com")
    assert GraphRetriever._contains_token("employes du service com", "com")


def test_graphrag_returns_sourced_template_when_ollama_is_stopped():
    service = GraphRagService(
        FakeSearchEngine(),
        graph_retriever=FakeGraphRetriever(),
        ollama_client=UnavailableOllama(),
    )

    response = service.answer(
        GraphRagRequest(
            question="Quels documents manquent à Mariem Abbassi ?",
            allowed_dossier_ids=[7],
        )
    )

    assert response.intent == "MISSING_DOCUMENTS"
    assert response.retrieval_mode == "GRAPH"
    assert response.generation_mode == "TEMPLATE"
    assert response.confidence == "HIGH"
    assert "Contrat de travail" in response.answer
    assert response.sources[0].dossier_id == 7


def test_semantic_retrieval_filters_unauthorized_dossiers():
    service = GraphRagService(
        FakeSearchEngine(),
        graph_retriever=FakeGraphRetriever(),
        ollama_client=UnavailableOllama(),
    )

    response = service.answer(
        GraphRagRequest(
            question="contrat à durée indéterminée",
            allowed_dossier_ids=[7],
        )
    )

    assert [source.document_id for source in response.sources] == [10]


def test_employee_count_comes_from_graph_instead_of_semantic_content():
    service = GraphRagService(
        FakeSearchEngine(),
        graph_retriever=FakeGraphRetriever(),
        ollama_client=UnavailableOllama(),
    )

    response = service.answer(
        GraphRagRequest(
            question="Combien d'employés on a ?",
            allowed_dossier_ids=[7],
        )
    )

    assert response.intent == "EMPLOYEE_COUNT"
    assert response.retrieval_mode == "GRAPH"
    assert response.confidence == "HIGH"
    assert "12" in response.answer


def test_employee_document_ranking_comes_from_graph():
    service = GraphRagService(
        FakeSearchEngine(),
        graph_retriever=FakeGraphRetriever(),
        ollama_client=UnavailableOllama(),
    )

    response = service.answer(
        GraphRagRequest(
            question="Bonjour, quel employee a le plus de documents ?",
            allowed_dossier_ids=[7],
        )
    )

    assert response.intent == "EMPLOYEE_DOCUMENT_RANKING"
    assert response.retrieval_mode == "GRAPH"
    assert response.confidence == "HIGH"
    assert "MARIEM ABBASSI" in response.answer
    assert "4 document" in response.answer


def test_document_count_and_employee_profile_use_structured_graph_facts():
    service = GraphRagService(
        FakeSearchEngine(),
        graph_retriever=FakeGraphRetriever(),
        ollama_client=UnavailableOllama(),
    )

    count_response = service.answer(
        GraphRagRequest(
            question="Combien de documents avons-nous ?",
            allowed_dossier_ids=[7],
        )
    )
    profile_response = service.answer(
        GraphRagRequest(
            question="Quel est le poste de Mariem Abbassi ?",
            allowed_dossier_ids=[7],
        )
    )

    assert count_response.intent == "DOCUMENT_COUNT"
    assert "18 document" in count_response.answer
    assert profile_response.intent == "EMPLOYEE_PROFILE"
    assert "Déléguée médicale" in profile_response.answer
    assert "PM" in profile_response.answer


def test_follow_up_reuses_previous_employee_and_reclassifies_ambiguous_question():
    service = GraphRagService(
        FakeSearchEngine(),
        graph_retriever=FakeGraphRetriever(),
        ollama_client=UnavailableOllama(),
    )

    response = service.answer(
        GraphRagRequest(
            question="Et son service ?",
            allowed_dossier_ids=[7],
            history=[
                ConversationMessage(
                    role="user",
                    content="Donne-moi le profil de Mariem Abbassi",
                )
            ],
        )
    )

    assert response.intent == "EMPLOYEE_PROFILE"
    assert "PM" in response.answer


def test_general_knowledge_uses_verified_company_sources():
    service = GraphRagService(
        FakeSearchEngine(),
        graph_retriever=FakeGraphRetriever(),
        ollama_client=UnavailableOllama(),
    )

    response = service.answer(
        GraphRagRequest(question="Présente ADWYA et Kilani Groupe")
    )

    assert response.intent == "GENERAL_KNOWLEDGE"
    assert response.sources
    assert any(source.url for source in response.sources)
    assert "pharmaceutique" in response.answer


def test_greeting_returns_a_conversational_answer_without_document_search():
    service = GraphRagService(
        FakeSearchEngine(),
        graph_retriever=FakeGraphRetriever(),
        ollama_client=UnavailableOllama(),
    )

    response = service.answer(GraphRagRequest(question="Salut"))

    assert response.intent == "CONVERSATION"
    assert "Bonjour" in response.answer
    assert response.sources == []
    assert response.warning is None


def test_return_to_work_extracts_employee_and_deadline_without_duplicate():
    service = GraphRagService(
        ReturnToWorkSearchEngine(),
        graph_retriever=FakeGraphRetriever(),
        ollama_client=UnavailableOllama(),
    )

    response = service.answer(
        GraphRagRequest(
            question="Qui doit reprendre son poste après une absence injustifiée ?"
        )
    )

    assert response.intent == "RETURN_TO_WORK"
    assert "INSAF HAJRI" in response.answer
    assert "20/07/2026" in response.answer
    assert len(response.sources) == 1


def test_explicit_document_search_filters_pgvector_by_employee_and_type():
    search_engine = CapturingSearchEngine()
    service = GraphRagService(
        search_engine,
        graph_retriever=ExplicitSearchGraph(),
        ollama_client=UnavailableOllama(),
    )

    response = service.answer(
        GraphRagRequest(question="Retrouve le contrat CDI de Ramzi Saidani")
    )

    assert response.intent == "SEMANTIC_CONTENT"
    assert response.retrieval_mode == "SEMANTIC"
    assert search_engine.parameters["employee_id"] == "0009"
    assert search_engine.parameters["document_type"] == "CONTRAT"
    assert response.sources[0].document_id == 9


def test_unknown_employee_triggers_an_interactive_clarification():
    service = GraphRagService(
        FakeSearchEngine(),
        graph_retriever=MissingEmployeeGraph(),
        ollama_client=UnavailableOllama(),
    )

    response = service.answer(
        GraphRagRequest(question="Quels documents sont associés à cette personne ?")
    )

    assert response.needs_clarification is True
    assert "nom complet ou son matricule" in response.clarification_question
    assert "De quel employé" in response.answer
    assert response.suggestions


def test_graphrag_renumbers_mixed_sources_for_reliable_citations():
    context = RetrievedContext(
        sources=[
            GraphRagSource(
                source_id="D1",
                source_type="DOSSIER",
                label="Dossier 0074",
                dossier_id=7,
            ),
            GraphRagSource(
                source_id="P1",
                source_type="POLICY",
                label="Contrat obligatoire",
                dossier_id=7,
            ),
        ]
    )

    normalized = GraphRagService._renumber_sources(context)

    assert [source.source_id for source in normalized.sources] == ["S1", "S2"]
