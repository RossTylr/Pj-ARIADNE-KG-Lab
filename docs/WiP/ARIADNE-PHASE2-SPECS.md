# Phase 2 — Knowledge Representation & Ontology: Notebook Build Specs

> NB-B01 → NB-B10 | Stack: RDFLib, pyoxigraph, spaCy, NetworkX, matplotlib
> Each notebook: ~45–60 min, self-contained, Feynman throughout

---

## NB-B01 — Triples & the Semantic Web

### Learning Objective
Understand the subject-predicate-object triple as the atomic unit of knowledge. Build a first ontology in RDF.

### Sections

**1. The Sentence That Machines Can Read (Feynman Opening)**
- "Every fact is a sentence: 'Major Smith commands 3 Platoon.' Subject: Major Smith. Predicate: commands. Object: 3 Platoon. That's a triple. String enough together and you have a knowledge graph."
- Visual: sentence parsed into SPO triple with arrows

**2. RDF Basics**
- URIs as global identifiers; literals for values
- Code: build 10 triples about a military unit in RDFLib
- Visual: triple diagram — 10 triples rendered as a mini knowledge graph
- Tech explainer: "URIs solve the 'which John Smith?' problem permanently"

**3. Namespaces & Prefixes**
- Plain English: "Namespaces are like domain names for vocabulary — `foaf:Person`, `schema:name`"
- Code: define custom namespace (`mil:`), use standard ones (`rdf:`, `rdfs:`, `foaf:`)
- Visual: namespace prefix table + graph with prefixed labels

**4. Serialisation Formats**
- Turtle, N-Triples, JSON-LD, RDF/XML
- Code: serialise same graph in all four formats, compare readability
- Visual: side-by-side code blocks (Turtle vs JSON-LD vs N-Triples) — formatted comparison
- Dev explainer: "Turtle for humans. JSON-LD for APIs. N-Triples for bulk loading. RDF/XML for masochists."

**5. Building Your First Ontology**
- Code: define classes (Person, Unit, Facility), properties (commands, locatedAt, hasTriage)
- Visual: ontology class hierarchy as a tree diagram
- Dev explainer: "An ontology is a schema for your knowledge graph. It says what CAN exist, not what DOES exist."

**6. Connecting to Existing Vocabularies**
- Link to Schema.org, FOAF, Dublin Core
- Code: use `owl:sameAs` and `rdfs:subClassOf` to connect custom ontology to standards
- Visual: custom ontology linked to external vocabularies via arrows

**7. Feynman Debrief**
- "Explain triples to someone who only knows Excel — each triple is one row with three columns"
- Self-test: take a military ORBAT and express 15 facts as triples on paper
- Prompt: "Why are URIs better than database IDs for knowledge graphs that need to cross organisational boundaries?"

### Visuals Summary
| # | Type | Description |
|---|------|-------------|
| 1 | diagram | SPO sentence parse |
| 2 | matplotlib | 10-triple mini KG |
| 3 | table + graph | Namespace prefixes |
| 4 | code comparison | 4 serialisation formats |
| 5 | tree diagram | Class hierarchy |
| 6 | matplotlib | Custom ontology linked to standards |

---

## NB-B02 — SPARQL Querying

### Learning Objective
Query knowledge graphs using SPARQL. Understand pattern matching, filtering, aggregation, and how SPARQL compares to Cypher.

### Sections

**1. SQL for Graphs (Feynman Opening)**
- "SPARQL does for triples what SQL does for tables — pattern matching. But instead of matching rows, you match subgraphs."
- Visual: SQL query vs SPARQL query for the same question, side by side

**2. Basic Patterns**
- SELECT, WHERE, triple patterns
- Code: query the military ontology from B01 — "who commands which unit?"
- Visual: query result table + the matched subgraph highlighted

**3. Filters & OPTIONAL**
- FILTER, OPTIONAL, BIND
- Code: "all facilities within 50km" using FILTER; "all personnel with optional qualification" using OPTIONAL
- Visual: query results with NULL values for missing optionals highlighted

**4. Aggregation & Grouping**
- COUNT, GROUP BY, HAVING
- Code: "how many personnel per unit?" with GROUP BY
- Visual: bar chart of results

**5. Subqueries & Path Patterns**
- Property paths: `+`, `*`, `/`
- Code: "find all units reachable from HQ via any chain of commands" using `mil:commands+`
- Visual: KG with reachable subgraph highlighted
- Tech explainer: "Property paths are SPARQL's superpower — transitive closure in one line"

**6. SPARQL vs Cypher**
- Side-by-side: same 5 queries in SPARQL and Cypher
- Visual: comparison table with complexity ratings
- Dev explainer: "SPARQL is standard (W3C). Cypher is Neo4j-specific but more readable for property graphs."

**7. Federated Queries**
- Plain English: "Query YOUR graph and Wikidata in the same query"
- Code: federated SPARQL querying a local graph + DBpedia
- Visual: diagram showing query spanning two endpoints

**8. Feynman Debrief**
- "Explain SPARQL triple patterns using a 'fill in the blank' sentence analogy — '??? commands 3 Platoon'"
- Self-test: write 5 SPARQL queries from English questions without looking at syntax reference
- Prompt: "When would you choose Cypher over SPARQL for a military knowledge graph?"

### Visuals Summary
| # | Type | Description |
|---|------|-------------|
| 1 | code comparison | SQL vs SPARQL |
| 2 | matplotlib + table | Matched subgraph + results |
| 3 | table | OPTIONAL results with NULLs |
| 4 | bar chart | Aggregation results |
| 5 | matplotlib | Transitive reachability |
| 6 | comparison table | SPARQL vs Cypher |
| 7 | diagram | Federated query architecture |

---

## NB-B03 — Ontology Engineering

### Learning Objective
Design ontologies that are expressive, maintainable, and interoperable. Understand OWL axioms, design patterns, and common pitfalls.

### Sections

**1. The Blueprint for Knowledge (Feynman Opening)**
- "An ontology is like a building code — it doesn't build the house, but it says what shapes are allowed. Without it, everyone builds incompatible structures."
- Visual: well-structured vs chaotic knowledge graph side by side

**2. RDFS: Classes & Properties**
- `rdfs:Class`, `rdfs:subClassOf`, `rdfs:domain`, `rdfs:range`
- Code: define a medical hierarchy (Casualty → TriageCategory → Treatment)
- Visual: class hierarchy tree with property annotations

**3. OWL: Richer Constraints**
- `owl:ObjectProperty`, `owl:DatatypeProperty`, `owl:FunctionalProperty`
- Cardinality restrictions, disjointness
- Code: "a Patient has exactly one TriageCategory" as OWL axiom
- Visual: UML-style class diagram with OWL constraints annotated
- Tech explainer: "OWL-Lite → OWL-DL → OWL-Full: more expressiveness = harder reasoning"

**4. Ontology Design Patterns**
- Normalisation (single inheritance where possible)
- Roles vs types (a Person can be a Medic AND a Commander — use roles, not multiple inheritance)
- Code: refactor a tangled ontology using the role pattern
- Visual: before/after class diagrams

**5. Upper Ontologies**
- BFO, DOLCE, SUMO — what they are and why you'd use one
- Plain English: "An upper ontology is a shared root. If your 'Person' and NATO's 'Person' both descend from BFO:Object, they're compatible."
- Visual: upper ontology tree with domain ontologies plugging in

**6. Common Pitfalls**
- Over-modelling (representing everything, querying nothing)
- Under-constraining (no domain/range → garbage in)
- Class vs instance confusion
- Dev explainer: "Build the ontology you need for the queries you'll run. Not the ontology that's theoretically perfect."

**7. Feynman Debrief**
- "Explain `rdfs:subClassOf` vs `rdf:type` using the animal kingdom — 'Dog is a subclass of Animal' vs 'Fido is a type of Dog'"
- Self-test: design a 15-class ontology for a field hospital from scratch
- Prompt: "Your ontology has 200 classes and nobody uses it. What went wrong?"

### Visuals Summary
| # | Type | Description |
|---|------|-------------|
| 1 | matplotlib x2 | Well-structured vs chaotic KG |
| 2 | tree diagram | Medical class hierarchy |
| 3 | UML-style | Class diagram with OWL constraints |
| 4 | matplotlib x2 | Before/after role pattern refactor |
| 5 | tree diagram | Upper ontology with domain plugins |

---

## NB-B04 — Schema Design for Domain KGs

### Learning Objective
Design KG schemas that balance expressiveness with query performance. Apply to a concrete military medical domain.

### Sections

**1. The Schema Is the Product (Feynman Opening)**
- "A bad schema makes every query painful. A good schema makes the hard questions obvious."
- Visual: same question answered in 1 hop vs 5 hops depending on schema design

**2. Requirements-Driven Design**
- Start with competency questions: "What questions must this KG answer?"
- Code: list 10 competency questions for a CASEVAC KG
- Visual: competency questions mapped to required entity types and relationships

**3. Entity Typing Strategies**
- Coarse vs fine-grained types
- Code: compare `Facility` vs `Role1Facility / Role2Facility / Role3Facility`
- Visual: type hierarchy comparison — flat vs deep
- Dev explainer: "Fine-grained types make queries shorter but schema evolution harder"

**4. Reification — When Edges Need Properties**
- Plain English: "Patient A was treated by Medic B — but when? Where? With what outcome? The edge needs its own properties."
- Code: reification using intermediate nodes vs RDF reification vs named graphs
- Visual: 3 approaches to the same reified fact
- Tech explainer: "Intermediate nodes are ugly but universal. Named graphs are cleaner but tooling varies."

**5. Temporal Schema Patterns**
- Valid time vs transaction time
- Code: schema for "Major Smith commanded 3 Platoon from Jan–June 2024"
- Visual: temporal entity with start/end dates shown on timeline

**6. Schema Evolution**
- Plain English: "Your schema will change. Plan for it."
- Code: add a new entity type to an existing KG without breaking queries
- Visual: before/after schema diff
- Dev explainer: "Additive changes are safe. Removing or renaming breaks consumers. Version your schema."

**7. Feynman Debrief**
- "Explain reification to someone who understands spreadsheets — it's like adding metadata to a cell"
- Self-test: design a schema for a 9-liner MEDEVAC request
- Prompt: "You need to add 'Prolonged Field Care duration' to your CASEVAC KG. What's your migration plan?"

### Visuals Summary
| # | Type | Description |
|---|------|-------------|
| 1 | matplotlib x2 | 1-hop vs 5-hop query comparison |
| 2 | mapping diagram | Competency questions → entities/relations |
| 3 | tree x2 | Flat vs deep type hierarchies |
| 4 | matplotlib x3 | Three reification approaches |
| 5 | timeline | Temporal entity with validity period |
| 6 | diff diagram | Schema evolution before/after |

---

## NB-B05 — KG Construction from Text

### Learning Objective
Extract structured knowledge from unstructured text. Build NER + relation extraction pipelines. Compare rule-based, spaCy, and LLM approaches.

### Sections

**1. Text Is Trapped Knowledge (Feynman Opening)**
- "A clinical report contains facts. 'Patient presented with GSW to left thigh, tourniquet applied at T+3.' That's 4 entities and 3 relationships. Locked in prose."
- Visual: clinical sentence with entities highlighted and relationships drawn as arcs above

**2. Named Entity Recognition**
- spaCy NER on clinical text
- Code: run spaCy on 5 clinical sentences, extract entities
- Visual: entity annotations overlaid on text (displacy-style)
- Dev explainer: "spaCy's en_core_web_sm misses medical entities. Use SciSpacy or fine-tune."

**3. Relation Extraction — Rule-Based**
- Dependency parse patterns: "X applied to Y" → (X, appliedTo, Y)
- Code: write 5 dependency rules, extract relations
- Visual: dependency parse tree with relation extraction path highlighted

**4. Relation Extraction — LLM-Based (Cached)**
- Prompt engineering for triple extraction
- Code: send clinical paragraph to cached LLM response, parse structured output
- Visual: raw text → prompt → extracted triples table → mini KG
- Tech explainer: "LLMs are remarkably good at this. But hallucinate relations. Always validate."
- Uses `fixtures/llm_extraction/` cached responses

**5. Pipeline Assembly**
- Code: NER → coreference resolution → relation extraction → triple generation → RDFLib graph
- Visual: pipeline architecture diagram with sample data flowing through each stage

**6. Quality Assessment**
- Precision, recall, F1 against hand-annotated gold standard
- Code: annotate 20 sentences by hand, evaluate pipeline
- Visual: confusion matrix + P/R/F1 bar chart

**7. Feynman Debrief**
- "Explain NER using a highlighter pen analogy — you're colouring different types of words different colours"
- Self-test: take a paragraph from a field report and manually extract all triples before running the pipeline
- Prompt: "Your LLM extraction pipeline has 0.92 precision but 0.61 recall. What do you do?"

### Visuals Summary
| # | Type | Description |
|---|------|-------------|
| 1 | text annotation | Clinical sentence with entity/relation arcs |
| 2 | displacy-style | NER annotations |
| 3 | tree diagram | Dependency parse with extraction path |
| 4 | pipeline diagram | Text → prompt → triples → KG |
| 5 | architecture diagram | Full extraction pipeline |
| 6 | confusion matrix + bar chart | Quality metrics |

---

## NB-B06 — Entity Resolution & Linking

### Learning Objective
Solve the "same thing, different name" problem. Deduplicate entities and link to canonical sources (Wikidata, UMLS, SNOMED).

### Sections

**1. The Same Person, Three Names (Feynman Opening)**
- "'Maj Smith', 'Major J. Smith', 'John Smith (3 Platoon)' — one person, three strings. Your KG thinks they're three people unless you fix this."
- Visual: three disconnected subgraphs that should be one, with merge arrows

**2. String Similarity**
- Levenshtein, Jaro-Winkler, token-based (Jaccard on tokens)
- Code: compute pairwise similarity for 20 entity name variants
- Visual: similarity heat map with threshold line

**3. Blocking & Candidate Generation**
- Plain English: "You can't compare every pair — O(n²). Block by type, first letter, or TF-IDF to narrow candidates."
- Code: blocking strategy on 1000 entities, show candidate reduction
- Visual: before/after pair counts — 500K pairs → 2K candidates

**4. Entity Linking to External KBs**
- Link extracted entities to Wikidata QIDs and UMLS CUIs
- Code: use `wikidata` API for general entities, UMLS REST API for medical terms (cached)
- Visual: local entity → candidate matches → selected link with confidence score

**5. Coreference Resolution**
- Plain English: "In a document, 'the patient', 'he', and 'Cpl Jones' might all refer to the same person"
- Code: simple rule-based coreference on a clinical narrative
- Visual: document with coreference chains drawn as arcs

**6. Merge Strategies**
- Which properties win when two entities merge?
- Code: implement priority-based merge (authoritative source > extracted)
- Visual: two entity cards merging into one with property provenance labels

**7. Feynman Debrief**
- "Explain entity resolution to a librarian — it's cataloguing the same book that arrives with different cover art"
- Self-test: given 30 messy entity names, cluster them into canonical entities by hand
- Prompt: "Two entities have 0.87 similarity but different UMLS codes. Merge or not?"

### Visuals Summary
| # | Type | Description |
|---|------|-------------|
| 1 | matplotlib | Three subgraphs merging |
| 2 | heat map | String similarity matrix |
| 3 | bar chart | Pair reduction via blocking |
| 4 | diagram | Entity → candidates → selected link |
| 5 | text annotation | Coreference arcs |
| 6 | diagram | Entity merge with provenance |

---

## NB-B07 — Knowledge Graph Completion

### Learning Objective
Predict missing links in a knowledge graph. Understand closed-world vs open-world assumptions and basic completion methods.

### Sections

**1. The Graph with Holes (Feynman Opening)**
- "Your KG knows that Facility A has a surgeon and Facility B has blood products. It DOESN'T know that Facility A also has blood products — but it probably does. KG completion fills the holes."
- Visual: KG with visible gaps (dashed lines) where links are likely missing

**2. Closed World vs Open World**
- CWA: "If it's not in the graph, it's false"
- OWA: "If it's not in the graph, it's unknown"
- Visual: same missing triple interpreted under CWA (red X) vs OWA (question mark)
- Plain English: "Databases use CWA. Knowledge graphs should use OWA."

**3. Rule-Based Completion**
- If (A commands B) and (B locatedAt C) → (A operatesIn C)
- Code: define 5 rules, apply to KG, count new triples generated
- Visual: rule application diagram — premise triples → inferred triple

**4. Embedding-Based Completion (Preview)**
- TransE scoring: head + relation ≈ tail
- Code: toy TransE on 50-triple KG, rank candidate completions
- Visual: embedding space plot (2D PCA) showing head + relation → tail geometry
- Dev explainer: "Full embedding methods in Phase 3. This is just the intuition."

**5. Evaluation Protocol**
- Train/validation/test split for link prediction
- Metrics: MRR, Hits@1, Hits@10
- Code: evaluate the toy TransE model properly
- Visual: ranked candidate list with correct answer position highlighted
- Tech explainer: "Filtered setting: remove other known true triples from ranking. Unfiltered is misleadingly optimistic."

**6. Feynman Debrief**
- "Explain the open-world assumption using an address book — just because someone's number isn't there doesn't mean they don't have a phone"
- Self-test: given a 30-triple KG with 5 removed triples, predict which are missing using only graph structure
- Prompt: "Your completion model suggests that Facility X has surgical capability, but it doesn't. What went wrong?"

### Visuals Summary
| # | Type | Description |
|---|------|-------------|
| 1 | matplotlib | KG with dashed missing links |
| 2 | diagram x2 | CWA vs OWA interpretation |
| 3 | diagram | Rule application flow |
| 4 | scatter plot | 2D embedding space |
| 5 | ranked list | Candidate ranking with ground truth |

---

## NB-B08 — Validation & Quality

### Learning Objective
Validate knowledge graph correctness and completeness. Use SHACL constraints and coverage metrics.

### Sections

**1. Garbage In, Garbage Out (Feynman Opening)**
- "A KG with wrong triples is worse than no KG — it gives you confident wrong answers."
- Visual: pipeline diagram with quality checkpoint gates

**2. SHACL Constraints**
- Shape Constraint Language for RDF validation
- Code: define SHACL shapes — "every Patient must have exactly one TriageCategory"
- Visual: valid vs invalid entity examples against the shape
- Tech explainer: "SHACL is like database constraints but for graphs"

**3. Consistency Checking**
- Logical contradictions: A `commands` B and B `commands` A (if commands is asymmetric)
- Code: write consistency rules, scan KG for violations
- Visual: flagged violations highlighted in red on the graph

**4. Coverage Metrics**
- Completeness: what fraction of expected entities/relations exist?
- Code: compare KG against a checklist of expected facts
- Visual: coverage heat map by entity type and relationship type

**5. Provenance-Based Trust**
- Triple confidence based on extraction method and source reliability
- Code: assign confidence scores, filter KG at different thresholds
- Visual: KG at confidence > 0.9 vs > 0.5 — show what disappears

**6. Automated Quality Pipeline**
- Code: SHACL validation + consistency check + coverage report as a single pipeline
- Visual: quality dashboard — pass/fail counts, coverage %, violation list

**7. Feynman Debrief**
- "Explain SHACL shapes using a form with required fields — the shape IS the form"
- Self-test: write 5 SHACL shapes for the CASEVAC ontology from B04
- Prompt: "Your KG passes all SHACL validation but gives wrong answers. What's missing?"

### Visuals Summary
| # | Type | Description |
|---|------|-------------|
| 1 | pipeline diagram | Quality checkpoint gates |
| 2 | diagram x2 | Valid vs invalid entity examples |
| 3 | matplotlib | Flagged violations on graph |
| 4 | heat map | Coverage by entity/relation type |
| 5 | matplotlib x2 | KG at high vs low confidence threshold |
| 6 | dashboard | Quality metrics summary |

---

## NB-B09 — Provenance & Lineage

### Learning Objective
Track where knowledge comes from, when it was valid, and how confident you are. Essential for operational decision-making.

### Sections

**1. Who Said That? (Feynman Opening)**
- "A triple says 'Facility X has 2 surgeons.' But who said that? When? Is it still true? In operational planning, the source matters as much as the fact."
- Visual: triple with provenance metadata (source, timestamp, confidence) attached

**2. Named Graphs for Provenance**
- RDF named graphs: each graph = one source/time period
- Code: load triples from 3 sources into separate named graphs
- Visual: Venn diagram of named graphs with overlapping and unique triples

**3. Temporal Validity**
- Valid-time annotations: this fact was true from T1 to T2
- Code: annotate triples with temporal validity, query "what was true at time T?"
- Visual: timeline showing triple validity periods (Gantt-style)

**4. Confidence Scoring**
- Assign confidence based on: source reliability × extraction method × recency
- Code: compute composite confidence scores, propagate through inference chains
- Visual: inference chain with confidence decay at each hop

**5. Lineage Tracking**
- "This triple was inferred from these two triples" — dependency graph
- Code: build a lineage graph for inferred triples
- Visual: lineage DAG — source triples → rules → inferred triples

**6. Feynman Debrief**
- "Explain provenance using a news article — 'sources say' vs 'confirmed by' vs 'unverified reports'"
- Self-test: take 10 triples and assign provenance metadata — which would you trust for a CASEVAC decision?
- Prompt: "Your KG says a facility has O-negative blood. The triple is 72 hours old. Do you trust it?"

### Visuals Summary
| # | Type | Description |
|---|------|-------------|
| 1 | diagram | Triple with provenance metadata |
| 2 | Venn diagram | Named graphs overlap |
| 3 | Gantt-style | Temporal validity periods |
| 4 | chain diagram | Confidence decay through inference |
| 5 | DAG | Lineage tracking |

---

## NB-B10 — Multi-Modal Knowledge Graphs

### Learning Objective
Integrate knowledge from text, tables, geospatial data, and images into a unified graph. Handle heterogeneous sources.

### Sections

**1. Knowledge Isn't Just Text (Feynman Opening)**
- "A field hospital's capability comes from a written report, a GPS coordinate, a supply spreadsheet, and a photo of the facility. A multi-modal KG connects them all."
- Visual: four data sources (doc, spreadsheet, map pin, photo) converging into one graph

**2. Tabular → Triples**
- CSV/Excel to RDF mapping
- Code: convert a facility capabilities spreadsheet to triples
- Visual: table row → triples transformation diagram

**3. Geospatial → Triples**
- GeoSPARQL basics: points, regions, spatial relations
- Code: convert facility coordinates to GeoSPARQL triples, query "within 50km"
- Visual: map with facilities plotted + spatial query result highlighted

**4. Text → Triples (Recap)**
- Reference B05 pipeline, apply to a new document
- Code: extract triples from a SITREP paragraph
- Visual: text → extraction → triples flow (compact)

**5. Cross-Modal Linking**
- Same entity from different modalities: "Facility X" in the spreadsheet = "Role 2 at grid ref 123456" in the SITREP
- Code: entity resolution across modalities
- Visual: multi-modal entity resolution diagram — 4 sources → 1 canonical entity

**6. Querying Across Modalities**
- Code: SPARQL query that combines text-derived injury data with geospatial facility locations
- Visual: query result — "nearest facility with surgical capability for this injury type" on a map

**7. Feynman Debrief**
- "Explain multi-modal KGs using a police investigation board — photos, notes, maps, phone records, all connected with string"
- Self-test: given 4 heterogeneous data sources about the same operation, sketch the unified graph
- Prompt: "Which modality is most likely to introduce errors into your KG, and why?"

### Visuals Summary
| # | Type | Description |
|---|------|-------------|
| 1 | diagram | Four sources converging into one graph |
| 2 | transformation diagram | Table row → triples |
| 3 | map + query | Geospatial SPARQL result |
| 4 | pipeline diagram | Text extraction flow (compact) |
| 5 | resolution diagram | Multi-modal entity resolution |
| 6 | map | Cross-modal query result |
