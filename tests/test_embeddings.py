import ariadne.embeddings as embeddings


def test_embeddings_module_imports() -> None:
    assert embeddings.__name__ == "ariadne.embeddings"
