from ai_pipeline.graph.graph_sync_service import GraphSyncService
from ai_pipeline.graph.schemas import GraphSnapshot


class FakeNeo4jClient:
    def __init__(self):
        self.writes = []

    def write(self, query, parameters=None):
        self.writes.append((query, parameters))
        return []


def test_graph_sync_writes_every_node_family_in_batches():
    client = FakeNeo4jClient()
    snapshot = GraphSnapshot(
        employees=[{"postgres_id": 1}, {"postgres_id": 2}],
        dossiers=[{"postgres_id": 10}],
        document_types=[{"postgres_id": 20}],
        documents=[{"postgres_id": 30}],
        chunks=[{"postgres_id": 40}],
    )

    report = GraphSyncService(client, batch_size=1).synchronize(snapshot)

    assert len(client.writes) == 11
    assert report.employees == 2
    assert report.dossiers == 1
    assert report.document_types == 1
    assert report.documents == 1
    assert report.chunks == 1
    assert report.total_nodes == 6
    batch_writes = [
        parameters for _, parameters in client.writes if "rows" in parameters
    ]
    cleanup_writes = [
        parameters for _, parameters in client.writes if "ids" in parameters
    ]
    assert all(len(parameters["rows"]) == 1 for parameters in batch_writes)
    assert len(cleanup_writes) == 5


def test_graph_sync_rejects_invalid_batch_size():
    client = FakeNeo4jClient()

    try:
        GraphSyncService(client, batch_size=0)
    except ValueError as error:
        assert "supérieur à zéro" in str(error)
    else:
        raise AssertionError("Une taille de lot nulle doit être refusée")
