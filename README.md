# Pj-ARIADNE

Pj-ARIADNE is a learning and research repo for graph thinking, knowledge
representation, and GraphRAG-style workflows. In the broader portfolio,
MNEMOSYNE focuses on learning from data, STOCHASM on uncertainty, ARIADNE on
structuring knowledge, and FAER(MIL) on operational integration.

## Before You Start

- Use `python3.13` if it is available on your machine. The current pinned
  scientific stack is a better fit for that interpreter than `python3.14`.
- Be comfortable with Python, virtual environments, and basic Git workflows.
- Be able to work with lists, dictionaries, functions, and CSV/JSON data.
- Expect Phase 1 to start from graph first principles.
- Expect Phase 3 to be a steeper ramp because it introduces PyTorch-oriented
  thinking and embedding workflows.

## Quick Start

```bash
python3.13 -m venv .venv
source .venv/bin/activate
make install
make test
```

## Core Docs

- `ARIADNE-SCAFFOLD.md`: scaffold reference used to generate the repo structure
- `ARIADNE-SETUP.md`: canonical local setup, path, seed, and execution rules
- `ARIADNE-DATASETS.md`: recurring synthetic datasets reused across notebooks

## Repo Shape

- `src/ariadne/`: shared Python helpers that graduate out of notebooks
- `notebooks/`: teaching and research notebooks by phase
- `tests/`: lightweight smoke tests and later execution checks
- `fixtures/`: stable cached fixtures such as precomputed LLM outputs
- `data/`: recurring synthetic datasets and derived artifacts
