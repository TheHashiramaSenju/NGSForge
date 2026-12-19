"""Smoke test for the initial source package."""


def test_ngsforge_package_imports():
    import ngsforge

    assert ngsforge.__name__ == "ngsforge"
