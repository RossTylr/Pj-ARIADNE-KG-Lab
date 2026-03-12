# Pj-ARIADNE — Light PRD

> Knowledge Graph Methods Laboratory
> Named for Ariadne, who gave Theseus the thread to navigate the labyrinth.

## Purpose

Structured notebook sequence teaching knowledge graph theory, construction, querying, embedding, and application. Research track targets military medical and defence operational domains. Third entry in the learning repo series alongside MNEMOSYNE (ML) and STOCHASM (Monte Carlo).

## Scope

- 38 notebooks across 4 phases + 13-notebook research track
- 5 pre-registered hypotheses (H1–H5)
- All notebooks executable locally via `pip install -r requirements.txt`
- No Docker or external services required on the critical path

## Stack

| Layer | Tools |
|-------|-------|
| Core graph | NetworkX |
| Triple store | RDFLib, pyoxigraph |
| GNN / embeddings | PyTorch Geometric (CPU-only pin) |
| NLP / extraction | spaCy, LLM APIs (pre-cached) |
| Visualisation | matplotlib, pyvis |
| Optional only | Neo4j via Docker (D07 only) |

## Conventions (inherited RAIE v3 / MNEMOSYNE canon)

- `seed=42`
- ROOT-relative paths
- Canonical imports via `conftest.py`
- `nbconvert` as execution gate
- `EXPERIMENT_LOG.md` append-only record
- Feynman Debrief section in every notebook
- Each notebook self-contained, builds on prior concepts

## LLM Dependency Pattern

Notebooks requiring LLM calls (B05, D01, D02) ship pre-cached JSON fixtures in `fixtures/`. Set `USE_LIVE_API=true` env var to use real API calls. Notebooks execute fully without any API key.

---

## Phase 1 — Foundations (NB-A01 → NB-A10)

Graphs as knowledge representation. All NetworkX.

| NB | Title | Core Concept |
|----|-------|--------------|
| A01 | The Graph as Mental Model | Nodes, edges, properties; adjacency vs edge list; when graphs beat tables |
| A02 | Traversal & Pathfinding | BFS, DFS, Dijkstra, A*; shortest path as reasoning primitive |
| A03 | Graph Metrics & Centrality | Degree, betweenness, closeness, eigenvector; identifying critical nodes |
| A04 | Community Detection | Louvain, label propagation, modularity; latent structure |
| A05 | Bipartite & Multipartite Graphs | Two-mode networks; projection; patient-provider mappings |
| A06 | Directed Acyclic Graphs | DAGs for causal reasoning, dependency resolution, clinical pathways |
| A07 | Temporal Graphs | Time-varying edges; event graphs; evolving relationships |
| A08 | Hypergraphs & Higher-Order | Group relationships, n-ary events; when pairwise isn't enough |
| A09 | Graph Data Models Compared | Property graphs vs RDF triples vs labelled property graphs |
| A10 | Scaling Considerations | Sparse representations, graph DBs vs in-memory, NetworkX limits |

## Phase 2 — Knowledge Representation & Ontology (NB-B01 → NB-B10)

From raw graphs to semantically meaningful knowledge structures.

| NB | Title | Core Concept |
|----|-------|--------------|
| B01 | Triples & the Semantic Web | SPO, RDF, URIs, namespaces; first ontology |
| B02 | SPARQL Querying | Pattern matching over triple stores; comparison to Cypher |
| B03 | Ontology Engineering | OWL, RDFS, class hierarchies, property constraints |
| B04 | Schema Design for Domain KGs | Balancing expressiveness with query performance |
| B05 | KG Construction from Text | NER + relation extraction; spaCy, OpenIE, LLM-based (cached) |
| B06 | Entity Resolution & Linking | Deduplication, coreference, linking to Wikidata/UMLS |
| B07 | Knowledge Graph Completion | Missing link prediction; CWA vs OWA |
| B08 | Validation & Quality | SHACL constraints, consistency checking, coverage metrics |
| B09 | Provenance & Lineage | Triple sourcing, confidence scores, temporal validity |
| B10 | Multi-Modal Knowledge Graphs | Integrating text, tabular, geospatial, image-derived knowledge |

## Phase 3 — Embeddings & Learning (NB-C01 → NB-C10)

Graph representation learning. PyTorch Geometric (CPU).

| NB | Title | Core Concept |
|----|-------|--------------|
| C01 | Why Embed Graphs? | Representation learning motivation; symbolic → geometric |
| C02 | TransE & Translational Models | KG embeddings; TransE, TransR, RotatE; scoring functions |
| C03 | Node2Vec & DeepWalk | Random walk embeddings; homophily vs structural equivalence |
| C04 | GNNs from Scratch | Message passing, neighbourhood aggregation; GCN in PyTorch |
| C05 | GNN Variants | GAT, GraphSAGE, GIN; selection criteria |
| C06 | Link Prediction with GNNs | Predicting missing edges; evaluation protocols; negative sampling |
| C07 | Node & Graph Classification | Whole-graph embeddings; readout functions; pooling |
| C08 | Heterogeneous Graph Learning | R-GCN, HAN; multiple node/edge types |
| C09 | Explainability on Graphs | GNNExplainer, attention viz; subgraph attribution |
| C10 | Temporal Graph Networks | TGN, TGAT; learning over dynamic graphs |

## Phase 4 — Integration & Application (NB-D01 → NB-D08)

Connecting KGs to real systems, LLMs, and operational use.

| NB | Title | Core Concept |
|----|-------|--------------|
| D01 | KG-Augmented Retrieval (GraphRAG) | Graph-structured retrieval for LLMs; subgraph as context (cached) |
| D02 | LLM-Based KG Construction | Triple extraction at scale; prompt engineering for ontology (cached) |
| D03 | Reasoning Over KGs | Rule mining (AMIE+), path-based reasoning, neuro-symbolic |
| D04 | KGs for Decision Support | Query templates, alerting, dashboard integration |
| D05 | KGs & Simulation Coupling | KG ↔ SimPy/ABM; simulation outputs updating KG |
| D06 | Geospatial Knowledge Graphs | Spatial relations, GeoSPARQL, folium/geopandas coupling |
| D07 | Operational KG Deployment *(optional)* | Neo4j via Docker; versioning, access control, performance. **Not on critical path.** |
| D08 | Capstone: End-to-End KG Pipeline | Ingest → extract → link → embed → reason → serve |

## Research Track (NB-R01 → NB-R13)

Domain: military medical knowledge management and operational decision support.

| NB | Title | Focus |
|----|-------|-------|
| R01 | CASEVAC KG Schema | Ontology: patients, injuries, facilities, transport, timelines |
| R02 | Doctrinal Knowledge Extraction | Automated extraction from JSP/BATLS/TCCC into triples |
| R03 | ATMIST as Graph | ATMIST handover as temporal knowledge subgraph |
| R04 | Facility Capability Matching | Role 1–4 capability ontology; patient-facility matching via traversal |
| R05 | Degradation & Constraint Propagation | PFC resource degradation as constraint propagation over KG |
| R06 | MASCAL Triage Decision Graph | Triage as executable decision graph; comparison with BehaviorTree |
| R07 | Multi-Echelon Supply KG | Medical logistics KG; predicting stockout cascades |
| R08 | Lessons Learned KG | After-action reports → queryable knowledge; pattern detection |
| R09 | Coalition Interoperability *(lightweight)* | Single pairwise ontology mapping exercise: STANAG 2132 ↔ UK BATLS terminology. Not a full multi-national framework. |
| R10 | FAER(MIL) ↔ KG Bridge | ARIADNE KG outputs as FAER(MIL) scenario configuration inputs |
| R11 | Synthetic KG Generation | MnemosyneGenerator distributions → realistic medical KG instances |
| R12 | Explainable Evacuation Recommendations | Path-based explanations for patient-facility routing |
| R13 | Research Synthesis & Publication Prep | Targeting BMJ Military Health / JDMS |

## Pre-Registered Hypotheses

| ID | Hypothesis |
|----|-----------|
| H1 | KG-based facility matching outperforms rule-based lookup on patient-facility allocation accuracy under partially degraded capability sets |
| H2 | GNN link prediction on a CASEVAC KG identifies missing evacuation route options that manual planning overlooks |
| H3 | LLM-extracted triples from BATLS/TCCC doctrine achieve ≥0.80 F1 against expert-annotated ground truth after entity linking |
| H4 | Graph-based constraint propagation detects supply cascade failures earlier than threshold-based monitoring in simulated MASCAL |
| H5 | GraphRAG over a military medical KG produces more doctrinally accurate LLM responses than flat-text RAG on the same corpus |

## Cross-Project Integration

| Project | Integration Point |
|---------|------------------|
| FAER(MIL) | R10: KG as scenario config source; KG updated by sim outputs |
| MNEMOSYNE | R11: shared MnemosyneGenerator; C06/C07 link prediction methods |
| STOCHASM | MC uncertainty quantification over KG embeddings (C02, C06) |
| REACH Map | D06: geospatial KG extends NetworkX/folium stack |
| SEKHMET | KG embeddings as features for workforce prediction |

## Repo Structure

```
pj-ariadne/
├── README.md
├── EXPERIMENT_LOG.md
├── requirements.txt
├── conftest.py
├── fixtures/                # Pre-cached LLM responses
│   ├── llm_extraction/
│   └── llm_graphrag/
├── data/                    # Small datasets for exercises
├── notebooks/
│   ├── phase1_foundations/   # NB-A01 → NB-A10
│   ├── phase2_ontology/     # NB-B01 → NB-B10
│   ├── phase3_embeddings/   # NB-C01 → NB-C10
│   ├── phase4_integration/  # NB-D01 → NB-D08
│   └── research/            # NB-R01 → NB-R13
├── src/
│   └── ariadne/             # Shared utilities
│       ├── __init__.py
│       ├── graph_utils.py
│       ├── triple_store.py
│       ├── embeddings.py
│       └── viz.py
└── tests/
```

## Key Design Decisions

1. **Pip-only critical path** — no Docker, no external services, no accounts needed
2. **Pre-cached LLM fixtures** — `USE_LIVE_API=true` flag toggles real calls
3. **CPU-only PyTorch Geometric** — avoids CUDA version coupling
4. **Neo4j optional** — D07 only, clearly marked, not in critical path
5. **R09 scoped lightweight** — single pairwise ontology mapping, not full coalition framework
6. **pyoxigraph over Neo4j** — pip-installable Rust-based triple store for core notebooks

## Status

- [x] Design complete
- [ ] Repo scaffolding
- [ ] Phase 1 notebooks
- [ ] Phase 2 notebooks
- [ ] Phase 3 notebooks
- [ ] Phase 4 notebooks
- [ ] Research track
- [ ] Hypothesis testing
