import ariadne.triple_store as triple_store


def test_triple_store_module_imports() -> None:
    assert triple_store.__name__ == "ariadne.triple_store"
