import pytest

from ai_pipeline.search.chunker import chunk_text, normalize_search_text


def test_normalize_search_text_preserves_content_and_normalizes_spaces():
    assert normalize_search_text("  contrat\n\n de\ttravail  ") == (
        "contrat de travail"
    )


def test_chunk_text_creates_ordered_overlapping_passages():
    text = " ".join(f"mot-{index}" for index in range(80))

    chunks = chunk_text(text, chunk_size=120, overlap=20)

    assert len(chunks) > 1
    assert [chunk["chunk_index"] for chunk in chunks] == list(
        range(len(chunks))
    )
    assert all(len(chunk["text"]) <= 120 for chunk in chunks)
    assert chunks[1]["start_position"] < chunks[0]["end_position"]


@pytest.mark.parametrize(
    ("chunk_size", "overlap"),
    [(0, 0), (100, -1), (100, 100), (100, 101)],
)
def test_chunk_text_rejects_invalid_configuration(chunk_size, overlap):
    with pytest.raises(ValueError):
        chunk_text("document", chunk_size=chunk_size, overlap=overlap)
