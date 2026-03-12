from __future__ import annotations

import random
import sys
from pathlib import Path

import pytest

ROOT = Path(__file__).resolve().parent
SRC = ROOT / "src"
DATA = ROOT / "data"
FIXTURES = ROOT / "fixtures"
NOTEBOOKS = ROOT / "notebooks"
SEED = 42

if str(SRC) not in sys.path:
    sys.path.insert(0, str(SRC))

try:
    import numpy as np
except ImportError:
    np = None


@pytest.fixture(scope="session")
def project_root() -> Path:
    return ROOT


@pytest.fixture(scope="session")
def data_dir() -> Path:
    return DATA


@pytest.fixture(scope="session")
def fixtures_dir() -> Path:
    return FIXTURES


@pytest.fixture(autouse=True)
def reset_random_state() -> None:
    random.seed(SEED)
    if np is not None:
        np.random.seed(SEED)
