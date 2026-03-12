# ARIADNE Setup

This file defines the canonical local setup for authoring notebooks and tests in
`Pj-ARIADNE`.

## Environment Baseline

- Recommended interpreter: `python3.13`.
- `python3.14` may work, but on this machine it triggers long source builds for
  parts of the scientific stack.
- Use a local virtual environment per clone.
- Treat `requirements.txt` as the pinned baseline for Phase 1 and Phase 2 work.
- Keep the heavy Phase 3 stack out of the base environment until the project is
  ready to commit to a PyTorch variant.

Recommended bootstrap:

```bash
python3.13 -m venv .venv
source .venv/bin/activate
python -m pip install --upgrade pip setuptools wheel
pip install -r requirements.txt
```

## Pinned Baseline Packages

The canonical baseline lives in `requirements.txt`. It covers:

- notebook authoring and execution
- graph analytics and visualization
- RDF / semantic web work
- lightweight classical ML utilities
- repo linting and test execution

Phase 3 and Phase 4 additions such as `torch`, `sentence-transformers`, or
`torch-geometric` should be added later in a phase-specific requirements file.

## Canonical Repo Conventions

### Paths

Use this pattern in notebooks whenever a notebook needs to locate the repo root:

```python
from pathlib import Path
import random
import sys

ROOT = Path.cwd().resolve()
while ROOT != ROOT.parent and not (ROOT / "src").exists():
    ROOT = ROOT.parent

SRC = ROOT / "src"
DATA = ROOT / "data"
NOTEBOOKS = ROOT / "notebooks"
SEED = 42

if str(SRC) not in sys.path:
    sys.path.insert(0, str(SRC))

random.seed(SEED)
```

If `numpy` is imported in the notebook, also run:

```python
np.random.seed(SEED)
```

### Imports

- Import project code from `src/ariadne`.
- Prefer `import ariadne.graph_utils as graph_utils` style imports in notebooks
  and tests.
- Keep notebook-specific helper code in the notebook until it is reused twice;
  then move it into `src/ariadne`.

### Reproducibility

- Use `SEED = 42` as the default deterministic seed.
- Keep synthetic data and stable fixtures under `data/` and `fixtures/`.
- Record notable notebook decisions and outcomes in `EXPERIMENT_LOG.md`.

## Test and Execution Workflow

The repo baseline uses the following commands:

```bash
make install
make test
make test-phase1
make test-all
make lint
```

Notes:

- `pytest` uses `conftest.py` to add `src/` to `sys.path`.
- Notebook execution targets skip zero-byte placeholder notebooks until the
  notebooks are authored.
- `make test-all` is intended to become the notebook execution gate once the
  notebooks contain valid JSON content.

## Authoring Rule of Thumb

Start with Phase 1 and Phase 2 using the pinned baseline in this repo. Delay the
 ML stack until the first embedding notebook is ready to be built end to end.
