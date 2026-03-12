# Research Track — Military Medical KG: Notebook Build Specs

> NB-R01 → NB-R13 | Domain: Military medical knowledge management
> Target journals: BMJ Military Health, JDMS
> 5 pre-registered hypotheses (H1–H5) tested across track
> Each notebook: ~60–120 min, Feynman throughout

---

## NB-R01 — CASEVAC KG Schema

### Learning Objective
Design a comprehensive ontology for casualty evacuation covering patients, injuries, facilities, transport, and timelines.

### Sections

**1. The CASEVAC Information Problem (Feynman Opening)**
- "A CASEVAC decision requires knowing: who's hurt, how badly, what's available, how far, and how fast. That's 5 entity types and dozens of relationships. Currently this lives in radio messages, whiteboards, and people's heads."
- Visual: current information flow (messy) vs KG-structured flow (clean)

**2. Competency Questions**
- 20 questions the KG must answer (e.g., "Which Role 2 facility within 60 minutes has surgical capability and available beds?")
- Visual: competency questions grouped by entity type — patients, facilities, transport, supplies, personnel

**3. Entity Types & Properties**
- Patient: triageCategory, injuryType, mechanism, GCS, tourniquet, ATMIST fields
- Facility: role (1–4), capabilities[], bedCount, surgicalCapable, bloodProducts, coordinates
- Transport: type (ambulance, helicopter, stretcher), capacity, speed, currentLocation
- Personnel: rank, qualification[], unit, currentAssignment
- Supply: itemType, quantity, expiryDate, location
- Code: define all entity types with properties in RDFLib
- Visual: entity-relationship diagram (ERD-style) for the full schema

**4. Relationship Types**
- treatedAt, evacuatedBy, locatedAt, hasCapability, assignedTo, carriedBy, requires, suppliedBy
- Code: define relationships with domain/range constraints
- Visual: relationship matrix — which entity types connect via which relationships

**5. SHACL Shapes**
- Code: write SHACL shapes for every entity type — required properties, cardinality, value constraints
- Visual: shape validation examples — valid patient vs invalid (missing triageCategory)

**6. Schema Validation**
- Code: generate 50 synthetic entities, validate against shapes, report violations
- Visual: validation report — pass/fail by entity type

**7. Feynman Debrief**
- "Walk through a single CASEVAC scenario and trace every entity and relationship that the KG must capture"
- Self-test: find a relationship that's missing from the schema by asking a competency question it can't answer
- Prompt: "A Prolonged Field Care scenario changes the schema requirements. What do you add?"

### Visuals Summary
| # | Type | Description |
|---|------|-------------|
| 1 | flow diagram x2 | Current vs KG information flow |
| 2 | grouped list | Competency questions by type |
| 3 | ERD | Full entity-relationship diagram |
| 4 | matrix | Entity-relationship connectivity |
| 5 | examples | Valid vs invalid entity validation |
| 6 | report | Validation pass/fail summary |

### Hypothesis Connection
- Foundation for H1 (facility matching), H4 (supply cascades), H5 (GraphRAG)

---

## NB-R02 — Doctrinal Knowledge Extraction

### Learning Objective
Automatically extract structured knowledge from JSP, BATLS, and TCCC textual doctrine into schema-adherent triples.

### Sections

**1. Doctrine Is Trapped in PDFs (Feynman Opening)**
- "BATLS teaches that a tourniquet should be applied within 3 minutes of limb haemorrhage. That fact exists in a PDF somewhere. It should exist as a queryable triple: (limb_haemorrhage, requiresTreatment, tourniquet) with temporal constraint ≤3min."
- Visual: PDF paragraph → highlighted entities → extracted triples

**2. Corpus Preparation**
- Code: load and chunk BATLS/TCCC-equivalent text (synthetic, unclassified equivalents)
- Visual: document structure analysis — section boundaries, heading hierarchy

**3. Rule-Based Extraction**
- Dependency patterns for doctrinal statements ("X should be applied", "Y is indicated for Z")
- Code: 10 extraction rules targeting treatment protocols
- Visual: dependency parse with rule match highlighted

**4. LLM-Based Extraction (Cached)**
- Prompt engineering with doctrinal schema constraints
- Code: schema-pinned extraction prompt, run on chunked doctrine
- Visual: extraction comparison — rule-based vs LLM-based on same paragraph

**5. Gold Standard Annotation**
- Code: manually annotate 50 sentences as ground truth
- Visual: annotation interface mockup with entity/relation labels

**6. Evaluation Against Gold Standard**
- Precision, recall, F1 by relation type
- Code: evaluate both pipelines against gold standard
- Visual: P/R/F1 bar chart by extraction method and relation type
- **H3 test point**: LLM extraction F1 ≥ 0.80 after entity linking?

**7. Error Analysis**
- Categorise errors: missed entities, wrong relation type, hallucinated triples
- Code: error breakdown with examples
- Visual: error type distribution pie chart + example errors

**8. Feynman Debrief**
- "Explain doctrinal extraction to a training officer — you're building a machine that reads the manual and builds a quiz from it, automatically"
- Self-test: extract triples from a TCCC paragraph by hand, then compare with pipeline output
- Prompt: "The pipeline extracts 'tourniquet applied to chest wound'. Why is that wrong and how do you catch it?"

### Visuals Summary
| # | Type | Description |
|---|------|-------------|
| 1 | annotation diagram | PDF → entities → triples |
| 2 | structural analysis | Document hierarchy |
| 3 | dependency parse | Rule match visualisation |
| 4 | comparison | Rule vs LLM extraction |
| 5 | mockup | Annotation interface |
| 6 | bar chart | P/R/F1 by method and relation |
| 7 | pie chart + examples | Error type distribution |

### Hypothesis Test: H3
- **H3**: LLM-extracted triples from BATLS/TCCC doctrine achieve ≥0.80 F1 against expert-annotated ground truth after entity linking
- **Protocol**: 50-sentence gold standard, stratified by relation type. Micro-averaged F1. Entity linking via UMLS/SNOMED lookups. Bootstrap CI (n=1000).
- **Decision**: Accept if lower 95% CI bound ≥ 0.80

---

## NB-R03 — ATMIST as Graph

### Learning Objective
Model the ATMIST handover record as a temporal knowledge subgraph. Show that graph representation enables richer querying than flat forms.

### Sections

**1. ATMIST: Seven Fields, Infinite Relationships (Feynman Opening)**
- "ATMIST (Age, Time of injury, Mechanism, Injury, Signs, Treatment) is a handover checklist. As flat text, it's a record. As a graph, it's a queryable patient state with connections to doctrine, facilities, and outcomes."
- Visual: ATMIST form → graph representation showing connections to other KG entities

**2. ATMIST Schema as Subgraph**
- Code: define ATMIST as a temporal subgraph within the R01 schema
- Visual: ATMIST subgraph with temporal ordering of treatments

**3. Temporal Modelling**
- Each ATMIST snapshot is a time-stamped subgraph
- Code: generate ATMIST records at T+0, T+15, T+30 showing patient state evolution
- Visual: 3 ATMIST subgraphs side by side, diffs highlighted

**4. Linking ATMIST to Doctrine**
- Connect treatments to doctrinal protocols via relations
- Code: link ATMIST treatment nodes to R02 doctrinal triples
- Visual: patient subgraph linked to doctrinal subgraph — "treatment X was per protocol Y"

**5. Querying ATMIST Graphs**
- Code: 5 SPARQL queries that are easy on graph, hard on flat form
  - "All patients with mechanism IED AND treatment tourniquet within 5 minutes"
  - "Evolution of GCS for patient X over time"
- Visual: query results as subgraph highlights

**6. Feynman Debrief**
- "Explain why a graph ATMIST beats a paper form using the analogy of a spreadsheet vs a relational database"
- Self-test: take a written ATMIST handover and convert it to a graph by hand
- Prompt: "The ATMIST graph for a patient has contradictory treatments at T+10 and T+15. How do you model this?"

### Visuals Summary
| # | Type | Description |
|---|------|-------------|
| 1 | diagram x2 | Flat form vs graph ATMIST |
| 2 | matplotlib | ATMIST subgraph |
| 3 | matplotlib x3 | Temporal evolution with diffs |
| 4 | matplotlib | Patient ↔ doctrine links |
| 5 | matplotlib | Query result subgraphs |

---

## NB-R04 — Facility Capability Matching

### Learning Objective
Match patient needs to facility capabilities using graph traversal. Compare KG-based matching with rule-based lookup.

### Sections

**1. The Matching Problem (Feynman Opening)**
- "Patient X needs surgical intervention, O-negative blood, and ventilator support. Which facility within evacuation range has ALL of these? Rule-based lookup checks a table. KG matching traverses relationships."
- Visual: patient needs subgraph ↔ facility capability subgraph — alignment

**2. Capability Ontology**
- Code: define capability taxonomy — surgical levels, blood products, ventilation, imaging
- Visual: capability hierarchy tree

**3. KG-Based Matching Algorithm**
- Code: graph traversal matching — patient.requires → capability → facility.hasCapability
- Visual: matching path diagram with match/mismatch indicators

**4. Rule-Based Baseline**
- Code: implement traditional lookup table matching
- Visual: rule table with match logic

**5. Degradation Scenarios**
- Remove capabilities from facilities (simulating damage, supply exhaustion)
- Code: run matching under full capability vs degraded states
- Visual: matched facilities shrinking as degradation increases — bar chart or map

**6. Comparative Evaluation**
- **H1 test point**: generate 200 patient-facility allocation scenarios, compare KG vs rule-based accuracy
- Code: synthetic scenario generation, both matchers, accuracy/precision/recall
- Visual: comparison metrics chart + confusion matrices

**7. Feynman Debrief**
- "Explain capability matching using a restaurant menu analogy — the patient has dietary requirements, the facility is the restaurant, the KG is the menu"
- Self-test: design a degradation scenario where the KG matcher finds a solution the rule-based one misses
- Prompt: "The KG matcher sends a patient to Facility C, which has the capability but is overwhelmed. What's missing from the model?"

### Visuals Summary
| # | Type | Description |
|---|------|-------------|
| 1 | alignment diagram | Patient needs ↔ facility capabilities |
| 2 | tree | Capability taxonomy |
| 3 | path diagram | Match/mismatch traversal |
| 4 | table | Rule-based lookup |
| 5 | bar chart/map | Degradation impact on matching |
| 6 | metrics + confusion | KG vs rule-based comparison |

### Hypothesis Test: H1
- **H1**: KG-based facility matching outperforms rule-based lookup on patient-facility allocation accuracy under partially degraded capability sets
- **Protocol**: 200 scenarios (100 full capability, 100 degraded at 3 levels). Ground truth from manual expert allocation. Measure accuracy, precision, recall. McNemar's test for paired comparison.
- **Decision**: Accept if KG accuracy > rule-based accuracy with p < 0.05 under degraded conditions

---

## NB-R05 — Degradation & Constraint Propagation

### Learning Objective
Model resource degradation in PFC scenarios as constraint propagation over a knowledge graph. Predict cascade effects.

### Sections

**1. When Everything Runs Out (Feynman Opening)**
- "Prolonged Field Care means operating beyond normal timelines. Blood expires. Morphine runs low. Generator fuel depletes. Each shortage constrains the next decision. Constraint propagation models this cascade."
- Visual: resource depletion cascade diagram — blood shortage → reduced surgical capability → increased evacuation priority

**2. Constraint Modelling in KG**
- Code: add supply quantities, consumption rates, and threshold constraints as KG properties
- Visual: facility subgraph with resource nodes showing levels and thresholds

**3. Propagation Algorithm**
- When a resource drops below threshold → dependent capabilities degrade → dependent decisions change
- Code: implement forward propagation of constraints through KG relationships
- Visual: propagation wavefront through the KG — step-by-step panels

**4. Scenario Simulation**
- Code: simulate 24-hour PFC scenario with consumption ticking down
- Visual: resource level time series (multi-line) with threshold breach markers

**5. Cascade Detection**
- **H4 test point**: graph-based detection vs threshold-only monitoring
- Code: implement both detectors, compare time-to-detect on simulated cascades
- Visual: detection timing comparison — graph catches cascade earlier

**6. Feynman Debrief**
- "Explain constraint propagation using a power grid analogy — one substation failing overloads its neighbours"
- Self-test: trace a morphine shortage through the KG and identify all downstream effects
- Prompt: "Your constraint propagation predicts surgical capability loss in 6 hours. What information does the CO need and in what format?"

### Visuals Summary
| # | Type | Description |
|---|------|-------------|
| 1 | cascade diagram | Resource depletion chain |
| 2 | subgraph | Facility with resource levels |
| 3 | step panels | Propagation wavefront |
| 4 | multi-line time series | Resource levels with breach markers |
| 5 | timing comparison | Graph vs threshold detection |

### Hypothesis Test: H4
- **H4**: Graph-based constraint propagation detects supply cascade failures earlier than threshold-based monitoring in simulated MASCAL
- **Protocol**: 50 simulated MASCAL scenarios with known cascade timing. Measure detection lead time (minutes before actual cascade). Paired t-test or Wilcoxon signed-rank.
- **Decision**: Accept if graph detection mean lead time > threshold detection mean lead time with p < 0.05

---

## NB-R06 — MASCAL Triage Decision Graph

### Learning Objective
Implement triage algorithms as executable decision graphs. Compare with BehaviorTree approach used in FAER(MIL).

### Sections

**1. Triage as Computation (Feynman Opening)**
- "Every triage protocol is a decision tree. START, SALT, Sieve — they all ask a sequence of yes/no questions. A decision graph makes this explicit, executable, and verifiable."
- Visual: START triage as a clean decision graph

**2. Building Decision Graphs**
- Code: implement START and Sieve triage as directed graphs with decision predicates on edges
- Visual: both triage algorithms as decision graphs, side by side

**3. Execution Engine**
- Code: graph walker that takes patient parameters, traverses decision edges, returns triage category
- Visual: patient example walking through the graph with decision trace highlighted

**4. BehaviorTree Comparison**
- Code: same triage logic as a BehaviorTree (FAER(MIL) style)
- Visual: decision graph vs BehaviorTree for same algorithm — structural comparison

**5. Verification**
- Code: exhaustive enumeration of all paths, verify every terminal node maps to a valid triage category
- Visual: path enumeration table — all reachable outcomes with input conditions

**6. MASCAL Application**
- Code: process 50 synthetic patients through decision graph, produce triage distribution
- Visual: triage category distribution histogram + decision pathway Sankey diagram

**7. Feynman Debrief**
- "Explain why a decision graph is more verifiable than an if-else chain in code"
- Self-test: design a decision graph for a simplified paediatric triage algorithm
- Prompt: "Your decision graph and BehaviorTree disagree on 3 out of 50 patients. How do you debug this?"

### Visuals Summary
| # | Type | Description |
|---|------|-------------|
| 1 | decision graph | START triage |
| 2 | decision graph x2 | START vs Sieve side by side |
| 3 | matplotlib | Patient trace through graph |
| 4 | structural comparison | Decision graph vs BehaviorTree |
| 5 | table | Exhaustive path enumeration |
| 6 | histogram + Sankey | Triage distribution + pathways |

---

## NB-R07 — Multi-Echelon Supply KG

### Learning Objective
Model military medical supply chains as a knowledge graph. Predict stockout cascades using graph analysis.

### Sections

**1. The Supply Chain Is a Graph (Feynman Opening)**
- "Medical supplies flow from depot → Role 3 → Role 2 → Role 1 → point of injury. Each link has capacity, delay, and failure probability. A KG makes this queryable."
- Visual: supply chain as a layered graph with flow quantities

**2. Supply Chain Schema**
- Code: extend R01 schema with supply-specific entities and relationships
- Visual: supply chain ERD integrated with CASEVAC schema

**3. Stock Level Queries**
- Code: SPARQL queries for "which facilities have <7 days of blood products remaining?"
- Visual: map with facilities coloured by supply criticality

**4. Flow Analysis**
- Code: max-flow / min-cut analysis on the supply graph
- Visual: supply graph with bottleneck edges highlighted

**5. Cascade Prediction**
- Code: simulate supply disruptions, propagate through graph
- Visual: cascade timeline — initial disruption → propagation → downstream stockouts

**6. Feynman Debrief**
- "Explain min-cut using a water pipe analogy — the weakest pipe limits the whole system"
- Self-test: identify the single edge whose removal causes the worst downstream impact
- Prompt: "Intelligence reports suggest the main supply route will be interdicted in 48 hours. What queries do you run?"

### Visuals Summary
| # | Type | Description |
|---|------|-------------|
| 1 | layered graph | Supply chain flow |
| 2 | ERD | Supply schema |
| 3 | map | Supply criticality |
| 4 | graph | Bottleneck edges (min-cut) |
| 5 | timeline | Cascade propagation |

---

## NB-R08 — Lessons Learned KG

### Learning Objective
Structure after-action reports into a queryable knowledge graph. Detect recurring patterns across operations.

### Sections

**1. Lessons Observed vs Lessons Learned (Feynman Opening)**
- "Armies write after-action reports. The same lessons appear operation after operation. They're 'observed' not 'learned' until you can query them systematically."
- Visual: stack of reports → unstructured vs KG-structured knowledge

**2. AAR Schema**
- Code: define schema — Operation, Event, Observation, Recommendation, Outcome
- Visual: AAR entity-relationship diagram

**3. Extraction from Reports**
- Code: extract triples from 10 synthetic AAR paragraphs (cached LLM)
- Visual: report paragraph → extracted triples

**4. Pattern Detection**
- Code: find recurring observation-recommendation patterns across multiple AARs
- Visual: pattern frequency chart + example recurring pattern subgraph

**5. Cross-Operation Querying**
- Code: "All recommendations related to tourniquet application across 5 operations"
- Visual: query result — recommendations clustered by theme

**6. Feynman Debrief**
- "Explain the value of a lessons-learned KG using an airline safety analogy — every incident report feeds a database that prevents the next crash"
- Self-test: take 3 fictional AAR paragraphs and build the KG by hand
- Prompt: "The same recommendation appears in 4 operations. It was implemented in 1. What does the KG tell you?"

### Visuals Summary
| # | Type | Description |
|---|------|-------------|
| 1 | diagram x2 | Unstructured vs structured reports |
| 2 | ERD | AAR schema |
| 3 | extraction diagram | Report → triples |
| 4 | bar chart + subgraph | Recurring patterns |
| 5 | cluster diagram | Cross-operation recommendations |

---

## NB-R09 — Coalition Interoperability *(Lightweight)*

### Learning Objective
Perform a single pairwise ontology mapping between STANAG 2132 medical terminology and UK BATLS terminology.

### Sections

**1. Same Concept, Different Words (Feynman Opening)**
- "A US medic calls it 'MEDEVAC'. A UK medic calls it 'CASEVAC'. They mean slightly different things. Interoperability requires mapping these precisely."
- Visual: two ontology fragments side by side with mapping arrows

**2. Source Ontologies**
- Code: define simplified STANAG medical fragment (10 classes, 5 properties)
- Code: define simplified BATLS fragment (10 classes, 5 properties)
- Visual: both ontologies as trees

**3. Mapping Types**
- exactMatch, broadMatch, narrowMatch, relatedMatch (SKOS vocabulary)
- Code: manually create 15 mappings between the two ontologies
- Visual: mapping diagram with match type colour-coded

**4. Automated Alignment Assistance**
- Code: string similarity + structural similarity to suggest candidate mappings
- Visual: candidate matrix with confidence scores

**5. Validation**
- Code: test mappings with cross-ontology queries — "find UK equivalent of STANAG concept X"
- Visual: query results showing correct and incorrect mappings

**6. Feynman Debrief**
- "Explain ontology mapping using a translation dictionary analogy — some words translate perfectly, some only approximately"
- Self-test: given 5 unmapped STANAG terms, suggest BATLS mappings and classify the match type
- Prompt: "There's no BATLS equivalent for a STANAG concept. What's your mapping strategy?"

### Visuals Summary
| # | Type | Description |
|---|------|-------------|
| 1 | side-by-side | Two ontology fragments with mappings |
| 2 | tree x2 | Both ontologies |
| 3 | mapping diagram | Colour-coded match types |
| 4 | matrix | Candidate alignment with scores |
| 5 | query results | Cross-ontology validation |

---

## NB-R10 — FAER(MIL) ↔ KG Bridge

### Learning Objective
Design and implement the bidirectional data interface between ARIADNE KG and FAER(MIL) simulation engine.

### Sections

**1. The Bridge Between Knowledge and Simulation (Feynman Opening)**
- "ARIADNE knows the world. FAER(MIL) simulates what happens in it. The bridge translates between them."
- Visual: ARIADNE ↔ bridge ↔ FAER(MIL) architecture diagram

**2. KG → FAER(MIL) Data Contract**
- What FAER(MIL) needs: facilities, capabilities, transport network, injury distributions
- Code: SPARQL queries that export KG state as FAER(MIL) YAML config
- Visual: KG subgraph → YAML config mapping diagram

**3. FAER(MIL) → KG State Updates**
- Simulation events that modify KG state: resource consumption, patient movement, facility overload
- Code: event callback handlers that generate temporal triples
- Visual: simulation event log → KG triple additions

**4. Scenario Generation via KG Modification**
- Code: programmatically modify KG (remove facility, degrade route), export new FAER(MIL) config, compare outcomes
- Visual: base scenario vs modified scenario comparison

**5. Validation**
- Code: round-trip test — KG → FAER(MIL) config → run simulation → update KG → verify consistency
- Visual: round-trip validation diagram with checkpoints

**6. Feynman Debrief**
- "Explain the bridge using an architect-builder analogy — the architect (KG) draws the plans, the builder (FAER(MIL)) constructs the building, and the as-built drawings update the plans"
- Self-test: design the data contract for a new entity type (e.g., helicopter)
- Prompt: "The simulation reveals that a KG-specified facility can't handle the load. What updates flow back?"

### Visuals Summary
| # | Type | Description |
|---|------|-------------|
| 1 | architecture diagram | ARIADNE ↔ FAER(MIL) |
| 2 | mapping diagram | KG → YAML config |
| 3 | dual panel | Event log → KG updates |
| 4 | comparison | Base vs modified scenario |
| 5 | validation diagram | Round-trip test |

---

## NB-R11 — Synthetic KG Generation

### Learning Objective
Generate realistic synthetic medical KG instances using MnemosyneGenerator clinical distributions. Enable reproducible experiments.

### Sections

**1. You Need Data You Don't Have (Feynman Opening)**
- "Real CASEVAC data is classified. Synthetic data with the right distributions lets you develop and test without clearance issues."
- Visual: real distribution (blurred/placeholder) → synthetic distribution (matching shape)

**2. MnemosyneGenerator Integration**
- Code: import clinical distributions from MNEMOSYNE — injury types, severity, treatment times
- Visual: distribution comparison — source distributions from MNEMOSYNE

**3. Entity Generation**
- Code: generate N patients with realistic injury profiles, M facilities with capability distributions
- Visual: generated entity property distributions — histograms

**4. Relationship Generation**
- Code: generate realistic CASEVAC relationships — patient → facility based on proximity + capability
- Visual: generated KG visualisation — realistic structure

**5. Validation Against Distributional Targets**
- Code: KS tests comparing generated distributions to MnemosyneGenerator targets
- Visual: QQ plots for key distributions + KS test p-values

**6. Scalability**
- Code: generate KGs at 100, 1K, 10K patient scale, profile generation time
- Visual: generation time scaling plot

**7. Feynman Debrief**
- "Explain synthetic data generation using a flight simulator analogy — not the real thing, but realistic enough to train on"
- Self-test: identify a distributional property that your generator gets wrong and propose a fix
- Prompt: "Your synthetic KG has exactly the right distributions but the graph STRUCTURE is unrealistic (too many connections per patient). What's missing?"

### Visuals Summary
| # | Type | Description |
|---|------|-------------|
| 1 | distribution comparison | Real vs synthetic |
| 2 | histograms | Source distributions |
| 3 | histograms | Generated entity properties |
| 4 | matplotlib | Generated KG visualisation |
| 5 | QQ plots | Distributional validation |
| 6 | line plot | Generation time scaling |

---

## NB-R12 — Explainable Evacuation Recommendations

### Learning Objective
Generate path-based explanations for patient-facility routing decisions. Provide human-interpretable justifications for KG-derived recommendations.

### Sections

**1. Why This Facility? (Feynman Opening)**
- "The KG recommends Facility B. The medic needs to know WHY — not a confidence score, but a chain of reasoning: 'Facility B has surgical capability matching the injury, is within helicopter range, and has available capacity.'"
- Visual: recommendation with explanation path highlighted on KG

**2. Explanation as Path**
- Code: extract all paths from patient to recommended facility, score by relevance
- Visual: top-3 explanation paths ranked by relevance

**3. Natural Language Generation**
- Code: template-based NLG from explanation paths → human-readable justification
- Visual: path → template → natural language output

**4. Contrastive Explanations**
- "Why Facility B and NOT Facility A?"
- Code: extract differentiating subgraphs between recommended and rejected options
- Visual: contrastive diagram — shared context + differentiating factors

**5. Evaluation**
- Code: human-readable quality scoring on 20 generated explanations (manual evaluation rubric)
- Visual: quality scores by explanation type (path, contrastive, feature-based)

**6. Feynman Debrief**
- "Explain contrastive explanations using a restaurant choice analogy — 'we picked Thai over Italian because you wanted vegetarian options and Thai had more'"
- Self-test: generate an explanation for a non-obvious recommendation and evaluate whether a medic would find it helpful
- Prompt: "Your explanation system generates a correct but irrelevant justification ('Facility B is painted blue'). How do you filter?"

### Visuals Summary
| # | Type | Description |
|---|------|-------------|
| 1 | matplotlib | Recommendation with explanation path |
| 2 | ranked paths | Top-3 explanation paths |
| 3 | transformation | Path → template → NL output |
| 4 | contrastive diagram | Why B and not A |
| 5 | bar chart | Explanation quality scores |

---

## NB-R13 — Research Synthesis & Publication Prep

### Learning Objective
Consolidate findings across R01–R12 into a coherent research narrative. Prepare for journal submission.

### Sections

**1. The Story Arc (Feynman Opening)**
- "You've built a KG, extracted doctrine, matched facilities, detected cascades, and explained recommendations. Now you need to tell the story to a journal reviewer who has 20 minutes and no patience."
- Visual: research track as a flow diagram — R01 foundations → R02-R03 data → R04-R06 methods → R07-R09 applications → R10-R12 integration → R13 synthesis

**2. Hypothesis Results Summary**
- Code: aggregate all H1–H5 results into a single table
- Visual: hypothesis results table — ID, hypothesis, result, effect size, CI, accept/reject

**3. Key Figures for Publication**
- Code: generate publication-quality versions of key figures from R01–R12
- Visual: 4–6 curated figures at journal resolution (300 DPI, appropriate sizing)

**4. Limitations & Threats to Validity**
- Internal: synthetic data, simplified ontology, cached LLM calls
- External: unclassified doctrine only, single-nation baseline
- Visual: limitations mapped to affected hypotheses

**5. Related Work Positioning**
- Code: build a simple citation KG — this work's contributions linked to related papers
- Visual: citation KG showing where this work fits in the literature

**6. Abstract & Contribution Statement Drafting**
- Code: template-based abstract generation from results summary
- Plain English: structured abstract following BMJ Military Health format

**7. Feynman Debrief**
- "Explain the entire research track to a non-technical senior officer in 3 minutes"
- Final self-test: can you defend every hypothesis result against a hostile reviewer?
- Prompt: "Reviewer 2 says your synthetic data invalidates all results. How do you respond?"

### Visuals Summary
| # | Type | Description |
|---|------|-------------|
| 1 | flow diagram | Research track narrative arc |
| 2 | results table | H1–H5 summary |
| 3 | publication figures | 4–6 curated outputs |
| 4 | mapping | Limitations → hypotheses |
| 5 | citation KG | Related work positioning |

---

## Consolidated Hypothesis Testing Protocol

### H1 — KG vs Rule-Based Facility Matching (R04)
- **Metric**: Allocation accuracy under degraded conditions
- **N**: 200 scenarios (100 full, 100 degraded)
- **Test**: McNemar's test, α = 0.05
- **Accept if**: KG accuracy > rule-based with p < 0.05 under degradation

### H2 — GNN Link Prediction for Missing Routes (R04 + C06)
- **Metric**: Novel valid routes predicted (precision@10)
- **N**: 50-node evacuation network, 20% edges held out
- **Test**: Precision@10, compared against random baseline
- **Accept if**: Precision@10 > 2× random baseline

### H3 — LLM Doctrinal Extraction Quality (R02)
- **Metric**: Micro-averaged F1 after entity linking
- **N**: 50 annotated sentences
- **Test**: Bootstrap 95% CI (n=1000)
- **Accept if**: Lower CI bound ≥ 0.80

### H4 — Graph vs Threshold Cascade Detection (R05)
- **Metric**: Detection lead time (minutes before cascade)
- **N**: 50 simulated MASCAL scenarios
- **Test**: Wilcoxon signed-rank (paired)
- **Accept if**: Graph mean lead time > threshold mean lead time, p < 0.05

### H5 — GraphRAG vs Flat RAG Doctrinal Accuracy (D01 + R02)
- **Metric**: Doctrinal accuracy score (expert-rated 1–5 scale)
- **N**: 30 operational questions, 2 evaluators
- **Test**: Wilcoxon signed-rank (paired), inter-rater reliability (Cohen's κ)
- **Accept if**: GraphRAG mean score > flat RAG mean score, p < 0.05, κ > 0.6
