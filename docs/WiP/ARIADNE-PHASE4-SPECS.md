# Phase 4 — Integration & Application: Notebook Build Specs

> NB-D01 → NB-D08 | Stack: LangChain/LlamaIndex (cached), NetworkX, PyG, folium, SimPy
> Each notebook: ~60–90 min, self-contained, Feynman throughout
> D07 is OPTIONAL (requires Docker/Neo4j)

---

## NB-D01 — KG-Augmented Retrieval (GraphRAG)

### Learning Objective
Use knowledge graph structure to improve LLM retrieval. Understand why graph-structured context outperforms flat document chunks.

### Sections

**1. The Problem with Flat RAG (Feynman Opening)**
- "Standard RAG retrieves text chunks by similarity. But 'What surgeon is closest to the casualty?' requires traversing relationships — similarity search can't do that."
- Visual: flat RAG (document chunks ranked by similarity) vs GraphRAG (subgraph extraction) side by side

**2. Graph-Structured Retrieval**
- Extract a relevant subgraph around the query entities
- Code: given a query, identify seed entities → expand k-hops → extract subgraph → serialise as context
- Visual: full KG with query-relevant subgraph highlighted (extracted context)

**3. Subgraph Serialisation Strategies**
- Triple list, natural language, structured summary
- Code: convert same subgraph into all three formats, compare token counts
- Visual: three format examples side by side with token counts
- Dev explainer: "Natural language serialisation costs more tokens but gives the LLM more to work with. Triples are compact but brittle."

**4. Community-Based Summarisation**
- Microsoft GraphRAG approach: detect communities → summarise each → use summaries as retrieval units
- Code: run Louvain on KG, generate summaries per community (cached LLM)
- Visual: graph with communities → summary cards per community

**5. End-to-End GraphRAG Pipeline**
- Code: query → entity extraction → subgraph retrieval → context serialisation → LLM call (cached) → answer
- Visual: full pipeline architecture diagram
- Exercise: compare answer quality for 5 questions: flat RAG vs GraphRAG (qualitative)

**6. Limitations**
- Entity extraction failures cascade
- Subgraph can be too large or too small
- Plain English: "GraphRAG is as good as your entity linker. If it can't find the seed entities, you get nothing."

**7. Feynman Debrief**
- "Explain GraphRAG vs flat RAG using a library analogy — flat RAG is keyword searching the catalogue. GraphRAG is following the references between books."
- Self-test: given a question and a KG, manually extract the optimal subgraph context
- Prompt: "Your GraphRAG returns great context but the LLM still hallucinates. Where in the pipeline do you intervene?"

### Visuals Summary
| # | Type | Description |
|---|------|-------------|
| 1 | diagram x2 | Flat RAG vs GraphRAG |
| 2 | matplotlib | Full KG with extracted subgraph |
| 3 | code comparison | Three serialisation formats |
| 4 | matplotlib + cards | Community summaries |
| 5 | architecture diagram | Full GraphRAG pipeline |

---

## NB-D02 — LLM-Based KG Construction

### Learning Objective
Use LLMs to build knowledge graphs at scale from unstructured text. Design prompts for schema-adherent extraction.

### Sections

**1. The LLM as Triple Extractor (Feynman Opening)**
- "You have 500 pages of clinical reports. You need a KG. An NER pipeline gets you 60% of the way. An LLM with the right prompt gets you to 85%."
- Visual: document stack → LLM → structured KG

**2. Prompt Engineering for Extraction**
- System prompt with schema definition
- Few-shot examples of correct extraction
- Code: build extraction prompt with schema constraints and 3 examples
- Visual: prompt structure diagram — schema + examples + input text → structured output
- Dev explainer: "Pin the schema in the system prompt. Give examples of EVERY relation type. Explicitly say 'do not invent entities not in the text.'"

**3. Schema-Constrained Extraction**
- Force outputs to match ontology from B03
- Code: post-processing — validate extracted triples against SHACL shapes
- Visual: extraction pipeline with validation gate — accepted vs rejected triples

**4. Chunking Strategies**
- Document → chunk boundaries matter for relation extraction
- Code: compare paragraph-level vs section-level vs overlapping chunks
- Visual: same document chunked three ways, extraction quality comparison chart
- Tech explainer: "Relations that span chunk boundaries get lost. Overlap by 2 sentences minimum."

**5. Iterative Refinement**
- First pass: extract. Second pass: resolve entities. Third pass: validate.
- Code: three-pass pipeline with cached LLM calls
- Visual: multi-pass pipeline diagram with quality metrics improving at each pass

**6. Cost and Scale**
- Token usage estimation for a corpus
- Code: estimate cost for 500 documents at current API rates
- Visual: cost breakdown chart — extraction + validation + refinement
- Dev explainer: "Batch API is 50% cheaper. Use it for bulk extraction."

**7. Feynman Debrief**
- "Explain schema-constrained extraction using a form-filling analogy — the LLM is filling in a structured form, not writing free text"
- Self-test: write an extraction prompt for a new relation type not in the examples
- Prompt: "Your LLM keeps extracting a 'treats' relation between injuries and facilities instead of between medics and patients. How do you fix the prompt?"

### Visuals Summary
| # | Type | Description |
|---|------|-------------|
| 1 | diagram | Document → LLM → KG |
| 2 | diagram | Prompt structure |
| 3 | pipeline diagram | Extraction + validation gate |
| 4 | bar chart | Chunking strategy comparison |
| 5 | pipeline diagram | Multi-pass refinement |
| 6 | chart | Cost breakdown |

---

## NB-D03 — Reasoning Over KGs

### Learning Objective
Go beyond retrieval to inference. Learn rule mining, path-based reasoning, and neuro-symbolic approaches.

### Sections

**1. From Lookup to Logic (Feynman Opening)**
- "Retrieval tells you what's in the graph. Reasoning tells you what MUST be true given what's in the graph. 'If A commands B, and B is at Location X, then A has operational responsibility for X' — that's an inference, not a stored fact."
- Visual: stored triples (solid) → inferred triples (dashed, derived) in a KG

**2. Rule Mining with AMIE+**
- Automatically discover logical rules from KG patterns
- Code: implement simplified rule mining — find horn clauses with support and confidence
- Visual: top 10 mined rules with support/confidence bars
- Tech explainer: "AMIE+ mines rules like: commands(X,Y) ∧ locatedAt(Y,Z) → operatesIn(X,Z). High confidence = reliable inference."

**3. Path-Based Reasoning**
- Paths between entities encode reasoning chains
- Code: enumerate all paths between two entities, score by type sequence
- Visual: KG with multiple paths between two entities — each path is a different reasoning chain
- Dev explainer: "Path A→commands→B→at→Location is more semantically meaningful than A→knows→C→at→Location"

**4. Neuro-Symbolic: GNN + Rules**
- Use GNN embeddings to score rule-generated candidates
- Code: generate candidates via rules, re-rank using GNN link prediction scores
- Visual: pipeline diagram — rules generate candidates → GNN scores → ranked output

**5. Chain-of-Thought on KGs**
- LLM-based multi-hop reasoning with KG as grounding
- Code: prompt LLM to reason step-by-step, each step verified against KG (cached)
- Visual: reasoning chain with KG verification checkpoints at each step

**6. Application: Operational Inference**
- Code: given a CASEVAC KG, infer "which facilities can receive patients within 60 minutes given current transport availability?"
- Visual: inference result mapped onto the KG — reachable facilities highlighted
- Military context: "This isn't in the graph. It's DERIVED from the graph. That's the power of reasoning."

**7. Feynman Debrief**
- "Explain rule mining using a 'pattern spotting' analogy — like noticing that every time it rains, the café gets crowded"
- Self-test: given 5 rules with confidence scores, decide which to deploy and which to reject
- Prompt: "Your mined rule has 0.95 confidence but the one exception case would be catastrophic in a CASEVAC scenario. Do you use it?"

### Visuals Summary
| # | Type | Description |
|---|------|-------------|
| 1 | matplotlib | Stored vs inferred triples |
| 2 | bar chart | Top rules with confidence |
| 3 | matplotlib | Multiple reasoning paths |
| 4 | pipeline diagram | Rules → GNN re-ranking |
| 5 | chain diagram | LLM reasoning with KG checkpoints |
| 6 | matplotlib | Operational inference result |

---

## NB-D04 — KGs for Decision Support

### Learning Objective
Turn KG queries into actionable operational insights. Build query templates, alerting rules, and simple dashboards.

### Sections

**1. From Graph to Decision (Feynman Opening)**
- "A KG that nobody queries is a database nobody uses. Decision support means packaging graph queries into forms that operators can act on."
- Visual: KG → query → dashboard → decision → action chain

**2. Query Templates**
- Parameterised SPARQL/Cypher queries for common operational questions
- Code: build 5 query templates — "nearest capable facility", "personnel with qualification X", "supply chain status for item Y"
- Visual: query template cards with parameter slots highlighted

**3. Alerting Rules**
- Continuous monitoring of KG state against thresholds
- Code: implement 3 alert rules — "facility at capacity", "supply below threshold", "evacuation route blocked"
- Visual: alert dashboard with green/amber/red status indicators

**4. Dashboard Prototype**
- Code: simple matplotlib dashboard — 4-panel summary of KG state
- Visual: 2x2 dashboard — facility status map, personnel distribution, supply levels, active evacuations

**5. Natural Language Interface**
- Code: translate natural language questions to SPARQL via template matching (no LLM)
- Visual: NL question → template match → SPARQL → result flow
- Dev explainer: "Template matching is brittle but predictable. LLM-based NL→SPARQL is flexible but hallucinates queries."

**6. Feynman Debrief**
- "Explain query templates to a battalion operations officer — it's like the standard questions they already ask, but the answers come back instantly"
- Self-test: design 3 query templates for questions a Role 1 facility commander would ask
- Prompt: "Your alert system fires 50 alerts per hour. Nobody reads them. What's wrong?"

### Visuals Summary
| # | Type | Description |
|---|------|-------------|
| 1 | chain diagram | KG → query → dashboard → decision |
| 2 | cards | Query template examples |
| 3 | dashboard | Alert status indicators |
| 4 | matplotlib 2x2 | Operational dashboard prototype |
| 5 | flow diagram | NL → template → SPARQL → result |

---

## NB-D05 — KGs & Simulation Coupling

### Learning Objective
Bidirectionally couple a KG with a discrete-event simulation. KG provides scenario configuration; simulation updates KG state.

### Sections

**1. Two Systems, One Truth (Feynman Opening)**
- "Your KG knows what exists — facilities, personnel, routes. Your simulation models what happens over time. Coupling them means the simulation reads the world from the KG, and writes changes back."
- Visual: KG ↔ SimPy bidirectional data flow diagram

**2. KG → Simulation Configuration**
- Extract entities, capabilities, and relationships as simulation parameters
- Code: query KG → generate SimPy resource pool and network topology
- Visual: KG subgraph → simulation initialisation code (mapping diagram)

**3. Simulation → KG State Update**
- Simulation events (patient arrives, resource consumed) update KG triples
- Code: SimPy event callbacks that write temporal triples back to KG
- Visual: simulation event log alongside KG triple additions/modifications

**4. Scenario Comparison via KG Variants**
- Modify KG (remove a facility, add a route) → re-run simulation → compare
- Code: base KG → variant KG → two simulation runs → metric comparison
- Visual: side-by-side simulation outcomes for two KG configurations

**5. FAER(MIL) Integration Pattern**
- Code: design the interface between ARIADNE KG and FAER(MIL) SimPy engine
- Visual: integration architecture diagram — ARIADNE ↔ FAER(MIL) data contracts
- Dev explainer: "This is R10 in miniature. The full bridge is in the research track."

**6. Feynman Debrief**
- "Explain KG-simulation coupling using a war game analogy — the map (KG) sets up the game, the dice rolls (simulation) play it out, and the map gets updated with the results"
- Self-test: design the data contract between a KG and a simulation for a hospital ward
- Prompt: "Your simulation runs 1000 times. Do you update the KG after each run? Why or why not?"

### Visuals Summary
| # | Type | Description |
|---|------|-------------|
| 1 | architecture diagram | KG ↔ SimPy data flow |
| 2 | mapping diagram | KG query → SimPy config |
| 3 | dual-panel | Event log + KG updates |
| 4 | comparison | Two KG variants → two outcomes |
| 5 | architecture diagram | ARIADNE ↔ FAER(MIL) |

---

## NB-D06 — Geospatial Knowledge Graphs

### Learning Objective
Integrate spatial reasoning into KGs. Use GeoSPARQL concepts and couple with folium/geopandas for visualisation.

### Sections

**1. Where Things Are Matters (Feynman Opening)**
- "A KG that says 'Facility X has surgical capability' is useful. One that adds 'Facility X is at grid 51.5074,-0.1278 and 23km from the casualty' is actionable."
- Visual: KG nodes plotted on a folium map with relationship edges

**2. Representing Space in RDF**
- GeoSPARQL: points, polygons, spatial relations (within, near, intersects)
- Code: add WKT geometries to facility nodes in RDFLib
- Visual: facility locations on map + their RDF representation side by side

**3. Spatial Queries**
- "All facilities within 50km of grid reference X"
- Code: implement spatial distance query using haversine + SPARQL FILTER
- Visual: folium map with query centre + radius circle + matching facilities highlighted

**4. Network Distance vs Euclidean Distance**
- Plain English: "50km as the crow flies ≠ 50km by road"
- Code: compute both, show divergence on real-ish road network
- Visual: map with Euclidean radius vs actual road-network isochrone

**5. Spatial-Temporal Queries**
- "Which facilities were operational within 50km between 0600–1200?"
- Code: combine spatial + temporal filters
- Visual: animated-style map showing facility availability changing over time (static frames)

**6. Integration with REACH Map Patterns**
- Code: replicate a REACH-style coverage analysis using KG spatial queries
- Visual: coverage heat map generated from KG spatial queries
- Dev explainer: "This is how ARIADNE extends REACH — same analysis, but the data lives in a queryable KG instead of hardcoded GeoDataFrames"

**7. Feynman Debrief**
- "Explain GeoSPARQL using a 'find my nearest pizza' analogy — same technology, different stakes"
- Self-test: write a spatial query for "all helicopters within 30 minutes flight time of the casualty"
- Prompt: "Your spatial query returns a facility 10km away, but the road is blocked. How does your KG handle this?"

### Visuals Summary
| # | Type | Description |
|---|------|-------------|
| 1 | folium map | KG nodes with relationship edges |
| 2 | map + code | Facilities with GeoSPARQL representation |
| 3 | folium map | Radius query result |
| 4 | folium map | Euclidean vs network distance |
| 5 | folium x3 | Temporal facility availability |
| 6 | heat map | Coverage analysis from KG |

---

## NB-D07 — Operational KG Deployment *(OPTIONAL)*

### Learning Objective
Deploy a KG in Neo4j. Understand production concerns: indexing, versioning, access control, performance.

> **Requires Docker.** Not on critical path. Skip if Docker unavailable.

### Sections

**1. From Prototype to Production (Feynman Opening)**
- "NetworkX is your lab bench. Neo4j is your production line."
- Visual: development stack → production stack architecture comparison

**2. Neo4j Setup**
- Code: Docker compose for Neo4j, load CASEVAC KG via CSV import
- Visual: Neo4j browser screenshot-style diagram showing loaded graph

**3. Cypher Queries**
- Code: rewrite 5 SPARQL queries from Phase 2 in Cypher
- Visual: SPARQL vs Cypher side by side for same queries

**4. Indexing & Performance**
- Code: create indexes, compare query times before/after
- Visual: query time bar chart — unindexed vs indexed

**5. Versioning & Schema Migration**
- Strategies for evolving a production KG schema
- Dev explainer: "Label-based versioning, migration scripts, blue-green deployment for KGs"

**6. Access Control**
- Role-based access: analyst (read), operator (read/write), admin (schema changes)
- Plain English: "Not everyone should edit the KG. Some shouldn't even see all of it."

**7. Feynman Debrief**
- "Explain why a production KG needs indexing using a library with no catalogue analogy"
- Prompt: "Your Neo4j instance is getting slow. Queries that took 50ms now take 2s. First three things you check?"

### Visuals Summary
| # | Type | Description |
|---|------|-------------|
| 1 | architecture diagram | Dev vs production stack |
| 2 | diagram | Loaded graph in Neo4j |
| 3 | code comparison | SPARQL vs Cypher |
| 4 | bar chart | Query time improvement |

---

## NB-D08 — Capstone: End-to-End KG Pipeline

### Learning Objective
Build a complete KG pipeline from raw data to served queries. Integrate skills from all prior notebooks.

### Sections

**1. Everything Together (Feynman Opening)**
- "You now know every piece. This notebook assembles them into one pipeline: ingest → extract → link → validate → embed → reason → serve."
- Visual: full pipeline architecture diagram with notebook references at each stage

**2. Ingest**
- Code: load 3 data sources — clinical text, facility spreadsheet, geospatial coordinates
- Visual: data source inventory with format and size

**3. Extract & Link**
- Code: B05 extraction pipeline → B06 entity resolution → unified graph
- Visual: extraction metrics (P/R/F1) and entity resolution before/after

**4. Validate & Enrich**
- Code: B08 SHACL validation → B07 completion → B09 provenance annotation
- Visual: validation report + completion additions + provenance overlay

**5. Embed & Reason**
- Code: C02 TransE embeddings → D03 rule mining → inferred triples
- Visual: embedding space + mined rules + inference results

**6. Serve**
- Code: D04 query templates + D06 spatial queries → simple API (FastAPI or function calls)
- Visual: query → response demo for 5 operational questions

**7. Pipeline Metrics Dashboard**
- Code: aggregate metrics from each stage into one dashboard
- Visual: full-pipeline quality dashboard — ingestion count, extraction quality, coverage, embedding quality, query latency

**8. Feynman Debrief**
- "Walk someone through the entire pipeline using a single patient's journey as the example — from the field report mentioning them to answering 'where should this patient go?'"
- Self-test: identify the weakest stage in your pipeline and propose an improvement
- Prompt: "You have budget to improve one stage by 20%. Which stage gives the biggest downstream impact?"

### Visuals Summary
| # | Type | Description |
|---|------|-------------|
| 1 | architecture diagram | Full pipeline with notebook references |
| 2 | data summary | Source inventory |
| 3 | metrics + before/after | Extraction and linking quality |
| 4 | report + overlay | Validation, completion, provenance |
| 5 | scatter + rules | Embeddings and reasoning |
| 6 | demo | Query-response examples |
| 7 | dashboard | Full pipeline metrics |
