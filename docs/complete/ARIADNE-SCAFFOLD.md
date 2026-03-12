# Pj-ARIADNE — Repo Scaffold

Run from repo root to create the full directory structure and placeholder files.

```bash
#!/bin/bash
# Pj-ARIADNE scaffold generator
# Run: chmod +x scaffold.sh && ./scaffold.sh

# Root files
touch README.md
touch EXPERIMENT_LOG.md
touch requirements.txt
touch conftest.py
touch .gitignore

# Fixtures (pre-cached LLM responses)
mkdir -p fixtures/llm_extraction
mkdir -p fixtures/llm_graphrag
touch fixtures/llm_extraction/.gitkeep
touch fixtures/llm_graphrag/.gitkeep

# Data
mkdir -p data
touch data/.gitkeep

# Source package
mkdir -p src/ariadne
touch src/__init__.py
touch src/ariadne/__init__.py
touch src/ariadne/graph_utils.py
touch src/ariadne/triple_store.py
touch src/ariadne/embeddings.py
touch src/ariadne/viz.py

# Tests
mkdir -p tests
touch tests/__init__.py
touch tests/test_graph_utils.py
touch tests/test_triple_store.py
touch tests/test_embeddings.py

# Phase 1 — Foundations
mkdir -p notebooks/phase1_foundations
touch notebooks/phase1_foundations/NB-A01_graph_as_mental_model.ipynb
touch notebooks/phase1_foundations/NB-A02_traversal_and_pathfinding.ipynb
touch notebooks/phase1_foundations/NB-A03_graph_metrics_and_centrality.ipynb
touch notebooks/phase1_foundations/NB-A04_community_detection.ipynb
touch notebooks/phase1_foundations/NB-A05_bipartite_and_multipartite.ipynb
touch notebooks/phase1_foundations/NB-A06_directed_acyclic_graphs.ipynb
touch notebooks/phase1_foundations/NB-A07_temporal_graphs.ipynb
touch notebooks/phase1_foundations/NB-A08_hypergraphs_and_higher_order.ipynb
touch notebooks/phase1_foundations/NB-A09_graph_data_models_compared.ipynb
touch notebooks/phase1_foundations/NB-A10_scaling_considerations.ipynb

# Phase 2 — Knowledge Representation & Ontology
mkdir -p notebooks/phase2_ontology
touch notebooks/phase2_ontology/NB-B01_triples_and_semantic_web.ipynb
touch notebooks/phase2_ontology/NB-B02_sparql_querying.ipynb
touch notebooks/phase2_ontology/NB-B03_ontology_engineering.ipynb
touch notebooks/phase2_ontology/NB-B04_schema_design_for_domain_kgs.ipynb
touch notebooks/phase2_ontology/NB-B05_kg_construction_from_text.ipynb
touch notebooks/phase2_ontology/NB-B06_entity_resolution_and_linking.ipynb
touch notebooks/phase2_ontology/NB-B07_knowledge_graph_completion.ipynb
touch notebooks/phase2_ontology/NB-B08_validation_and_quality.ipynb
touch notebooks/phase2_ontology/NB-B09_provenance_and_lineage.ipynb
touch notebooks/phase2_ontology/NB-B10_multi_modal_knowledge_graphs.ipynb

# Phase 3 — Embeddings & Learning
mkdir -p notebooks/phase3_embeddings
touch notebooks/phase3_embeddings/NB-C01_why_embed_graphs.ipynb
touch notebooks/phase3_embeddings/NB-C02_transe_and_translational_models.ipynb
touch notebooks/phase3_embeddings/NB-C03_node2vec_and_deepwalk.ipynb
touch notebooks/phase3_embeddings/NB-C04_gnns_from_scratch.ipynb
touch notebooks/phase3_embeddings/NB-C05_gnn_variants.ipynb
touch notebooks/phase3_embeddings/NB-C06_link_prediction_with_gnns.ipynb
touch notebooks/phase3_embeddings/NB-C07_node_and_graph_classification.ipynb
touch notebooks/phase3_embeddings/NB-C08_heterogeneous_graph_learning.ipynb
touch notebooks/phase3_embeddings/NB-C09_explainability_on_graphs.ipynb
touch notebooks/phase3_embeddings/NB-C10_temporal_graph_networks.ipynb

# Phase 4 — Integration & Application
mkdir -p notebooks/phase4_integration
touch notebooks/phase4_integration/NB-D01_graphrag.ipynb
touch notebooks/phase4_integration/NB-D02_llm_based_kg_construction.ipynb
touch notebooks/phase4_integration/NB-D03_reasoning_over_kgs.ipynb
touch notebooks/phase4_integration/NB-D04_kgs_for_decision_support.ipynb
touch notebooks/phase4_integration/NB-D05_kgs_and_simulation_coupling.ipynb
touch notebooks/phase4_integration/NB-D06_geospatial_knowledge_graphs.ipynb
touch notebooks/phase4_integration/NB-D07_operational_kg_deployment_optional.ipynb
touch notebooks/phase4_integration/NB-D08_capstone_e2e_pipeline.ipynb

# Research Track
mkdir -p notebooks/research
touch notebooks/research/NB-R01_casevac_kg_schema.ipynb
touch notebooks/research/NB-R02_doctrinal_knowledge_extraction.ipynb
touch notebooks/research/NB-R03_atmist_as_graph.ipynb
touch notebooks/research/NB-R04_facility_capability_matching.ipynb
touch notebooks/research/NB-R05_degradation_and_constraint_propagation.ipynb
touch notebooks/research/NB-R06_mascal_triage_decision_graph.ipynb
touch notebooks/research/NB-R07_multi_echelon_supply_kg.ipynb
touch notebooks/research/NB-R08_lessons_learned_kg.ipynb
touch notebooks/research/NB-R09_coalition_interoperability_light.ipynb
touch notebooks/research/NB-R10_faermil_kg_bridge.ipynb
touch notebooks/research/NB-R11_synthetic_kg_generation.ipynb
touch notebooks/research/NB-R12_explainable_evacuation_recommendations.ipynb
touch notebooks/research/NB-R13_research_synthesis.ipynb

echo "Pj-ARIADNE scaffold created."
```

## Resulting Structure

```
pj-ariadne/
├── README.md
├── EXPERIMENT_LOG.md
├── requirements.txt
├── conftest.py
├── .gitignore
├── fixtures/
│   ├── llm_extraction/
│   └── llm_graphrag/
├── data/
├── src/
│   └── ariadne/
│       ├── __init__.py
│       ├── graph_utils.py
│       ├── triple_store.py
│       ├── embeddings.py
│       └── viz.py
├── tests/
│   ├── __init__.py
│   ├── test_graph_utils.py
│   ├── test_triple_store.py
│   └── test_embeddings.py
└── notebooks/
    ├── phase1_foundations/       # NB-A01 → NB-A10
    ├── phase2_ontology/         # NB-B01 → NB-B10
    ├── phase3_embeddings/       # NB-C01 → NB-C10
    ├── phase4_integration/      # NB-D01 → NB-D08
    └── research/                # NB-R01 → NB-R13
```

## Notes

- `touch` on `.ipynb` files creates empty files — populate with notebook JSON template when building each notebook
- D07 filename includes `_optional` suffix as a visible reminder
- R09 filename includes `_light` suffix per scoping decision
- `.gitkeep` files hold empty directories in version control
