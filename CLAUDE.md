# Pj-ARIADNE
# RAIE v3. Lesson IDs trace to RAIE_v3_LessonsRegistry.

Knowledge Graph Methods Laboratory — 38 core notebooks + 13 research track.
Third in series: MNEMOSYNE (ML) → STOCHASM (MC) → **ARIADNE (KG)**.
Owner: Ross, British Army Major, MSc Health Data Science.
Domain: military medical knowledge management.
Target journals: BMJ Military Health, JDMS.

## Current State
Phase: Pre-build
Last completed notebook: —
Active phase spec: docs/ARIADNE-PHASE1-SPECS.md

## Commands

```bash
pip install -r requirements.txt --break-system-packages
jupyter nbconvert --to notebook --execute <notebook.ipynb>  # execution gate
python -m pytest tests/ -v
```

## Architecture

```
pj-ariadne/
├── CLAUDE.md              ← you are here
├── conftest.py            # seed, ROOT, canonical imports
├── fixtures/              # pre-cached LLM responses
├── data/                  # canonical datasets (reused across notebooks)
├── src/ariadne/           # shared utilities
├── tests/
├── docs/                  # phase specs, Feynman answers, PRD
└── notebooks/{phase1..4,research}/
```

---

## Three Laws (RAIE v3)

### 1. Verify Always [ARCH-01, PROC-03]
Execute every cell before writing the next. Every notebook runs clean
via nbconvert. Every phase checklist walked item-by-item. Specification
without verification is the primary failure mode.

### 2. Vertical Slices Only [ARCH-02, PROC-01]
50–100 LOC net new per iteration. Build cell-by-cell. Never write a
full notebook in one pass. Debug surface grows exponentially with
batch size.

### 3. Observability Is Structural [ARCH-06, PROC-04]
Every notebook includes at least one silent correctness assertion
(output shape, value range, graph connectivity). Every research notebook
produces a diagnostic visualisation a human can inspect. Test counts
without domain correctness are vanity metrics.

---

## Conventions

- `seed = 42` everywhere. No exceptions.
- `ROOT = Path(__file__).resolve().parent` — all paths relative to repo root.
- Canonical imports via `conftest.py`.
- `nbconvert` is the execution gate — if it doesn't run headless, it's broken.
- `EXPERIMENT_LOG.md` is append-only. Timestamped entries for all experiments.

## Inviolable

- No building out of sequence — Phase 1 before Phase 2, always
- No scope additions — no new notebooks, features, or "while I'm here"
- No fabricated results, no [x.xx] placeholders in committed notebooks
- No design work during implementation — execute the spec, don't redesign it
- No silent reinterpretation of ontology definitions — flag and wait
- Hypothesis definitions frozen after registration — results go in EXPERIMENT_LOG
- Generator/fixture constants frozen after first use — do not tune to confirm H

## Failure Modes [CC-02]

| ID | Name | Signature | Prevention |
|----|------|-----------|------------|
| ARCH-01 | Spec Without Verification | Complete notebook, never executed | Execute cells as you write |
| PROC-04 | Handoff Theatre | Tests pass, outputs are empty/default | Assert on output range/shape |
| BUG-01 | Silent Reinterpretation | Ontology constraint quietly "improved" | Invariants are inviolable |
| BUG-02 | Placeholder Debt | [x.xx] in findings, TODO in code | Fill now, not later |
| BUG-05 | Silent Creation | Default objects mask bugs | Reject unknowns, don't default |
| NEW-01 | Design Drift | Agent redesigns during build | Flag and stop. Execute spec. |
| NEW-02 | Scope Creep | Extra notebooks, extra features | Spec is complete. Build it. |
| NEW-03 | Visual Debt | Notebook has <4 visuals | Check visual count before marking done |

## Session Protocol

### Start [PROC-05, CC-01]
1. Read THIS file → active phase + last completed notebook
2. Load the relevant phase spec (ONE file, not all four) from docs/
3. Load the relevant Feynman answers file for Debrief sections
4. Check conftest.py exists. Check canonical dataset exists in data/
5. Begin first incomplete notebook

Do not load all phase specs. Do not load the PRD. Context compression
matters — load only what you need for the active phase.

### Per Notebook [PROC-01, PROC-03]
1. Write cells in order specified by phase spec
2. Execute each cell — fix before writing next
3. Silent correctness: assert output is in domain-plausible range
4. Domain validity: does the graph/query/embedding make operational sense?
5. Research notebooks: computed values only (no placeholders)
6. Research notebooks: EXPERIMENT_LOG entry appended
7. Run full nbconvert --execute as final gate
8. Update "Last completed notebook" in this file

### Per Phase
1. Walk every quality checklist item (see below)
2. Update Current State section above
3. STOP. Human confirms before next phase starts.

---

## Notebook Structure (every notebook follows this)

```
1. Feynman Opening          — plain English analogy, zero jargon, sets mental model
2. Core Concept              — theory with visuals
3. Code Implementation       — working code with inline comments
4. Dev/Tech Explainer Boxes  — callout cells (markdown) with deeper technical context
5. Application/Exercise      — hands-on task using the concept
6. Feynman Debrief           — 3 self-test questions with model answers in expandable cells
```

### Feynman Components

Every notebook has a Feynman Opening (Section 1) and Feynman Debrief (final section). The Debrief contains 2-3 questions. Each question gets:
- A model answer (substantive, domain-grounded, military medical context where relevant)
- A "Why this works" explainer (pedagogical reasoning)
- A "Common misconception to avoid" warning

Answers are in collapsible HTML details tags so students attempt before revealing:
```html
<details><summary>Click to reveal model answer</summary>

**Model Answer:** [answer text]

**Why this works:** [pedagogical reasoning]

**Common misconception to avoid:** [trap to sidestep]

</details>
```

### Visual Standards

- Minimum 4 visuals per notebook, typically 5-7.
- Use matplotlib for static graphs. Use pyvis for interactive HTML graphs.
- Every visual has a title, axis labels, and legend where applicable.
- Colour palette: use `tab10` or a consistent military-themed palette. No rainbow defaults.
- Figures saved to `figures/` subdirectory within notebook folder if reused.
- Side-by-side comparisons use `fig, (ax1, ax2) = plt.subplots(1, 2, figsize=(14, 6))`.
- Dev explainer boxes use markdown cells with bold header: **Dev Explainer:** or **Tech Explainer:**

### Cell Conventions

- First cell: markdown with notebook title, learning objective, estimated time, prerequisites.
- Second cell: imports (from conftest pattern).
- Code cells: 20-50 lines max. If longer, split.
- Markdown cells between every code cell explaining what comes next.
- Final cell before Feynman Debrief: summary of key takeaways (3-5 bullet points).

## Stack & Dependencies

| Package | Version Pin | Purpose |
|---------|-------------|---------|
| networkx | >=3.1 | Core graph operations |
| rdflib | >=7.0 | RDF/SPARQL (Phase 2+) |
| pyoxigraph | >=0.4 | Triple store (replaces Neo4j) |
| torch | >=2.0 | GNN foundation (CPU only) |
| torch-geometric | >=2.5 | GNN layers (CPU only, Phase 3) |
| spacy | >=3.7 | NER/NLP (Phase 2) |
| matplotlib | >=3.8 | Static visualisation |
| pyvis | >=0.3 | Interactive graph viz |
| gensim | >=4.3 | Word2Vec for DeepWalk/Node2Vec |
| folium | >=0.15 | Geospatial maps (D06) |
| geopandas | >=0.14 | Geospatial data (D06) |
| scikit-learn | >=1.3 | Evaluation metrics |
| jupyter | >=1.0 | Notebook runtime |

**No Docker on critical path.** Neo4j only in D07 (optional, clearly marked).

### LLM Fixture Pattern

Notebooks B05, D01, D02 use pre-cached LLM responses from `fixtures/`. Pattern:

```python
import json, os
USE_LIVE_API = os.getenv("USE_LIVE_API", "false").lower() == "true"

if USE_LIVE_API:
    # Real API call
    response = call_anthropic_api(prompt)
else:
    # Load cached fixture
    with open(ROOT / "fixtures" / "llm_extraction" / "b05_clinical_ner.json") as f:
        response = json.load(f)
```

## Build Specs (progressive disclosure)

Do NOT load these into context unless building a specific phase. Use @import when needed:

- Phase 1 (Foundations, NB-A01→A10): @docs/ARIADNE-PHASE1-SPECS.md
- Phase 2 (Ontology, NB-B01→B10): @docs/ARIADNE-PHASE2-SPECS.md
- Phase 3 (Embeddings, NB-C01→C10): @docs/ARIADNE-PHASE3-SPECS.md
- Phase 4 (Integration, NB-D01→D08): @docs/ARIADNE-PHASE4-SPECS.md
- Research Track (NB-R01→R13): @docs/ARIADNE-RESEARCH-SPECS.md

Feynman model answers (load when building Feynman Debrief sections):

- Phase 1 answers: @docs/ARIADNE-FEYNMAN-PHASE1.md
- Phase 2 answers: @docs/ARIADNE-FEYNMAN-PHASE2.md
- Phase 3 answers: @docs/ARIADNE-FEYNMAN-PHASE3.md
- Phase 4 + Research answers: @docs/ARIADNE-FEYNMAN-PHASE4-RESEARCH.md

Full PRD: @docs/ARIADNE-PRD.md

## Canonical Datasets (reused across notebooks)

When building notebooks, prefer these canonical datasets over creating new ones each time. Continuity matters — the student should see the SAME graph from different analytical angles.

### MilComms50
50-node military communications network. Used in A02 (traversal), A03 (centrality), A04 (community detection), A10 (scaling baseline). Generate once in A01 and save to `data/milcomms50.graphml`.

### CASEVAC_Toy
20 patients, 5 facilities, 3 transport types, 8 personnel. Used across Phase 2 (ontology exercises), Phase 4 (integration), and Research Track. Schema matches R01 ontology. Save to `data/casevac_toy.ttl` (RDF Turtle).

### PubGraph
8-node pub social network from A01 Feynman Opening. Tiny, used for rapid prototyping and teaching basic concepts. Hardcoded in A01, referenced by name elsewhere.

### DoctrineParagraphs
25 synthetic BATLS/TCCC-style paragraphs (unclassified). Used in B05, R02, R03. Save to `data/doctrine_paragraphs.json`. Each paragraph has hand-annotated gold-standard triples in `data/doctrine_gold.json`.

### SupplyChain30
30-node multi-echelon supply chain graph. Used in R07 (supply KG), R05 (degradation). Save to `data/supplychain30.graphml`.

## Hypothesis Testing

5 pre-registered hypotheses (H1–H5). Each has:
- Specific notebook where tested (R02, R04, R05, D01)
- Sample size, statistical test, acceptance criteria
- Full protocol in ARIADNE-RESEARCH-SPECS.md

Never modify hypothesis definitions after they're registered. Results go in EXPERIMENT_LOG.md.

## Cross-Project Integration

These projects may or may not be present locally. Code MUST degrade gracefully:

```python
try:
    from mnemosyne.generator import MnemosyneGenerator
    HAS_MNEMOSYNE = True
except ImportError:
    HAS_MNEMOSYNE = False
    # Use local fallback distributions
```

| Project | Integration | Graceful Fallback |
|---------|------------|-------------------|
| FAER(MIL) | R10: KG ↔ simulation bridge | Mock SimPy interface |
| MNEMOSYNE | R11: clinical distributions | Local distribution dicts |
| STOCHASM | C02/C06: uncertainty quantification | Skip UQ sections |
| REACH Map | D06: geospatial patterns | Standalone folium |
| SEKHMET | KG embeddings as features | Skip integration cell |

## Quality Checklist (before marking a notebook complete)

- [ ] Runs headless via nbconvert without error
- [ ] Has Feynman Opening with plain English analogy
- [ ] Has ≥4 visuals with titles, labels, legends
- [ ] Has ≥1 Dev/Tech Explainer box
- [ ] Has Feynman Debrief with 2-3 questions + collapsible model answers
- [ ] Uses seed=42
- [ ] Uses ROOT-relative paths
- [ ] Imports from conftest pattern
- [ ] No cells exceed 50 lines
- [ ] Markdown between every code cell
- [ ] Learning objective stated in first cell
- [ ] Key takeaways summarised before Debrief

## conftest.py Template

```python
"""Pj-ARIADNE canonical imports and configuration."""
import os
import random
from pathlib import Path

import numpy as np
import matplotlib.pyplot as plt
import networkx as nx

# Seed everything
SEED = 42
random.seed(SEED)
np.random.seed(SEED)

# Root path
ROOT = Path(__file__).resolve().parent

# Matplotlib defaults
plt.rcParams.update({
    "figure.figsize": (10, 6),
    "figure.dpi": 100,
    "axes.titlesize": 14,
    "axes.labelsize": 12,
    "font.size": 11,
    "legend.fontsize": 10,
    "savefig.bbox": "tight",
    "savefig.dpi": 150,
})

# LLM fixture toggle
USE_LIVE_API = os.getenv("USE_LIVE_API", "false").lower() == "true"
```

## requirements.txt Template

```
networkx>=3.1
rdflib>=7.0
pyoxigraph>=0.4
torch>=2.0
torch-geometric>=2.5
torch-scatter
torch-sparse
spacy>=3.7
matplotlib>=3.8
pyvis>=0.3
gensim>=4.3
folium>=0.15
geopandas>=0.14
scikit-learn>=1.3
scipy>=1.11
pandas>=2.1
jupyter>=1.0
nbconvert>=7.0
pytest>=7.4
```

## Portfolio Positioning

MNEMOSYNE taught how to learn from data. STOCHASM taught how to quantify
uncertainty. ARIADNE teaches how to structure knowledge. FAER(MIL) ties
them together operationally. Data → uncertainty → knowledge → simulation.

## Phase Notes
<!-- Append on phase completion:
### Phase [X] — [date]
Completed: [list of notebooks]
Key metrics: [numbers that prove it works]
Deviation from spec: [none / description]
Lesson learned: [one sentence]
Verified baseline for next phase: [what was confirmed working]
-->