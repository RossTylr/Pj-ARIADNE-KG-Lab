# Phase 1 — Foundations: Notebook Build Specs

> NB-A01 → NB-A10 | Stack: NetworkX, matplotlib, pyvis
> Each notebook: ~45–60 min learning time, self-contained, Feynman throughout

---

## NB-A01 — The Graph as Mental Model

### Learning Objective
Understand when and why graphs are the right data structure. Build intuition for nodes, edges, and properties before touching any theory.

### Sections

**1. The Pub Analogy (Feynman Opening)**
- "Imagine you walk into a pub. Everyone knows someone. Some people are talking. Some aren't. You've just described a graph."
- Plain English: nodes = people, edges = relationships, properties = what you know about each
- Visual: hand-drawn-style diagram of 8 people in a pub with conversation links

**2. Three Ways to Store a Graph**
- Adjacency matrix (dense, good for maths)
- Adjacency list (sparse, good for traversal)
- Edge list (minimal, good for storage)
- Visual: side-by-side comparison of the same 6-node graph in all three representations
- Code: build the pub graph in NetworkX using each method, show equivalence
- Tech explainer box: "Why adjacency matrices blow up — O(n²) memory for sparse real-world graphs"

**3. When Graphs Beat Tables**
- Dev explainer: "You have a table of patients and a table of hospitals. You want to know which hospital a patient can reach within 30 minutes via any combination of ambulance, helicopter, or foot. SQL can do this. It will hurt."
- Same problem as a graph: 3 lines of code
- Visual: SQL join chain vs graph traversal diagram
- Code: build both solutions, time them on a toy dataset

**4. Property Graphs**
- Adding attributes to nodes and edges
- Code: extend pub graph with `age`, `role`, `trust_level` on edges
- Visual: colour-coded property graph using pyvis (interactive HTML output)

**5. Directed vs Undirected**
- Plain English: "Knowing someone vs following someone on Twitter"
- Code: same 6 people, undirected (friendship) vs directed (command chain)
- Visual: side-by-side NetworkX plots with arrows

**6. Weighted Edges**
- Plain English: "Not all relationships are equal — a 5-year friendship vs met-once"
- Code: weighted pub graph, edge thickness proportional to weight
- Visual: matplotlib graph with variable edge widths

**7. Feynman Debrief**
- "Explain to a 10-year-old why a graph is better than a spreadsheet for understanding who knows who"
- Self-test: given a CSV of email exchanges, sketch the graph on paper before coding it
- Prompt: "What real-world thing in your job would be better as a graph than a table?"

### Visuals Summary
| # | Type | Description |
|---|------|-------------|
| 1 | matplotlib | Pub social network, styled nodes |
| 2 | side-by-side | Adjacency matrix / list / edge list comparison |
| 3 | diagram | SQL joins vs graph traversal |
| 4 | pyvis HTML | Interactive property graph |
| 5 | matplotlib x2 | Directed vs undirected |
| 6 | matplotlib | Weighted edges with variable thickness |

---

## NB-A02 — Traversal & Pathfinding

### Learning Objective
Master BFS, DFS, Dijkstra, and A*. Understand shortest path as a reasoning primitive — the foundation for every KG query.

### Sections

**1. The Maze Runner (Feynman Opening)**
- "You're in a maze. You can either explore every branch to a dead end before backtracking (DFS), or check every room one step away before going deeper (BFS). Neither is wrong. They find different things."
- Visual: animated-style step-by-step grid showing BFS vs DFS exploration order (static frames, numbered cells)

**2. BFS — Breadth First**
- Plain English: "Like ripples in a pond — everything at distance 1, then distance 2, then 3..."
- Code: BFS on a 20-node network, tracking visit order
- Visual: concentric rings showing BFS layers, colour-coded by distance
- Dev explainer: "BFS gives you shortest path in unweighted graphs for free"

**3. DFS — Depth First**
- Plain English: "Like following one corridor to the end before trying the next"
- Code: DFS on same network, tracking visit order
- Visual: same graph, DFS visit order highlighted as a path with backtrack markers
- Tech explainer: "DFS is your friend for cycle detection and topological sorting"

**4. Dijkstra's Algorithm**
- Plain English: "BFS but the corridors have different lengths — always expand the cheapest total path"
- Code: step-by-step Dijkstra with priority queue on a weighted road network
- Visual: 4-panel progression showing frontier expansion with cumulative costs labelled
- Dev explainer: "O(V + E log V) with a min-heap — know this for interviews"

**5. A* — Dijkstra with a Hint**
- Plain English: "Dijkstra explores in all directions. A* knows roughly where the goal is and leans that way."
- Code: A* with Euclidean heuristic on a grid with obstacles
- Visual: side-by-side Dijkstra vs A* showing nodes explored (A* explores fewer)
- Tech explainer: "Heuristic must be admissible (never overestimate) or you lose optimality"

**6. Shortest Path as Reasoning**
- "In a knowledge graph, the shortest path between two entities IS the explanation of their relationship"
- Code: build a small KG (person → works_at → company → located_in → city), find path from person to city
- Visual: KG with highlighted shortest path as a chain of relationships

**7. Feynman Debrief**
- "You're briefing a Colonel who needs to understand why the convoy should take Route B not Route A. Explain Dijkstra without using the word 'algorithm'."
- Self-test: draw a 10-node weighted graph, run Dijkstra by hand
- Prompt: "When would DFS give you a better answer than BFS for a military planning problem?"

### Visuals Summary
| # | Type | Description |
|---|------|-------------|
| 1 | matplotlib grid x2 | BFS vs DFS numbered exploration |
| 2 | matplotlib | BFS concentric distance rings |
| 3 | matplotlib | DFS path with backtrack markers |
| 4 | matplotlib x4 | Dijkstra step-by-step frontier expansion |
| 5 | matplotlib x2 | Dijkstra vs A* explored nodes comparison |
| 6 | matplotlib | KG shortest path as relationship chain |

---

## NB-A03 — Graph Metrics & Centrality

### Learning Objective
Quantify node importance. Identify critical infrastructure, key personnel, and single points of failure using centrality measures.

### Sections

**1. Who Matters Most? (Feynman Opening)**
- "In a military HQ, the person who matters most isn't always the highest rank. Sometimes it's the signaller everyone routes through. Centrality measures tell you who that person is."
- Visual: org chart with the actual communication flow overlaid — they differ

**2. Degree Centrality**
- Plain English: "Who has the most connections"
- Code: compute degree centrality, rank nodes
- Visual: node size proportional to degree centrality
- Dev explainer: "Cheap to compute — O(V). Good first look."

**3. Betweenness Centrality**
- Plain English: "Who sits on the most shortest paths — the gatekeeper"
- Code: compute betweenness, highlight bridge nodes
- Visual: same graph, nodes coloured by betweenness — bridges light up
- Tech explainer: "O(VE) — expensive on large graphs. Approximate with sampling."
- Military context: "The signaller who relays between two platoons. Remove them and comms collapse."

**4. Closeness Centrality**
- Plain English: "Who can reach everyone else fastest"
- Code: compute closeness, compare with degree
- Visual: graph with closeness heat map — centre vs periphery

**5. Eigenvector Centrality (and PageRank)**
- Plain English: "It's not just who you know — it's who THEY know"
- Code: eigenvector centrality + PageRank side by side
- Visual: comparison plot showing where they agree and diverge
- Tech explainer: "PageRank is eigenvector centrality with a damping factor. Google built a company on this."

**6. Putting It Together — Finding Single Points of Failure**
- Code: generate a realistic 50-node military comms network, compute all four centralities
- Visual: 4-panel dashboard — same graph, different centrality colourings
- Dev explainer: "If a node is top-3 in betweenness AND closeness, it's a critical vulnerability"
- Exercise: identify the node whose removal maximally disconnects the graph

**7. Feynman Debrief**
- "Explain betweenness centrality using a school playground analogy"
- Self-test: given a new graph, predict which centrality measure matters most before computing
- Prompt: "Your CO asks 'who is the most important person in this network?' — which centrality do you report and why?"

### Visuals Summary
| # | Type | Description |
|---|------|-------------|
| 1 | matplotlib | Org chart vs actual comms overlay |
| 2 | matplotlib | Degree centrality — sized nodes |
| 3 | matplotlib | Betweenness — coloured bridge nodes |
| 4 | matplotlib | Closeness — centre-periphery heat map |
| 5 | matplotlib x2 | Eigenvector vs PageRank comparison |
| 6 | matplotlib 4-panel | Dashboard of all centralities on same graph |

---

## NB-A04 — Community Detection

### Learning Objective
Discover latent group structure in networks. Understand modularity, and when detected communities are meaningful vs artefacts.

### Sections

**1. Cliques in the Mess Hall (Feynman Opening)**
- "Walk into any military mess and you can see the groups — medics sit with medics, signals with signals. Community detection is the maths that does this automatically."
- Visual: stylised mess hall seating as a graph with visible clusters

**2. What Is a Community?**
- Dense internal connections, sparse external
- Plain English: "More edges inside the group than you'd expect by chance"
- Visual: clean graph with 3 planted communities, colour-coded

**3. Modularity**
- The modularity score Q: what it measures, range [-0.5, 1]
- Code: compute modularity for correct vs random partitions
- Visual: bar chart — modularity of planted partition vs 5 random partitions
- Tech explainer: "Q > 0.3 is generally considered meaningful community structure"

**4. Louvain Algorithm**
- Plain English: "Greedy local optimisation — keep merging nodes into the community that improves modularity most"
- Code: Louvain on a 100-node synthetic graph with 4 planted communities
- Visual: before (uncoloured) and after (community-coloured) — side by side
- Dev explainer: "O(n log n) in practice — fast enough for millions of nodes"

**5. Label Propagation**
- Plain English: "Each node asks its neighbours what group they're in. Majority wins. Repeat."
- Code: label propagation on same graph, compare with Louvain
- Visual: 3-step animation (static frames) showing labels spreading
- Tech explainer: "Near-linear time, non-deterministic — run multiple times"

**6. Resolution Limit & Hierarchical Structure**
- Plain English: "Louvain can miss small communities inside big ones"
- Code: Leiden algorithm (resolution parameter), show nested communities
- Visual: dendrogram of hierarchical community structure

**7. When Communities Lie**
- Plain English: "Random graphs can produce 'communities' that mean nothing"
- Code: run Louvain on an Erdős–Rényi random graph — it finds communities
- Visual: detected communities on random graph + modularity score (low but non-zero)
- Dev explainer: "Always compare against a null model. Communities in random graphs are noise."

**8. Feynman Debrief**
- "Explain modularity to someone who understands percentages but not graph theory"
- Self-test: sketch a graph where Louvain would fail without resolution tuning
- Prompt: "You've detected 6 communities in a patient transfer network. How do you validate they're clinically meaningful?"

### Visuals Summary
| # | Type | Description |
|---|------|-------------|
| 1 | matplotlib | Mess hall seating graph |
| 2 | matplotlib | 3-community planted graph |
| 3 | bar chart | Modularity: planted vs random partitions |
| 4 | matplotlib x2 | Before/after Louvain colouring |
| 5 | matplotlib x3 | Label propagation step frames |
| 6 | matplotlib | Hierarchical dendrogram |
| 7 | matplotlib | Communities on random graph (cautionary) |

---

## NB-A05 — Bipartite & Multipartite Graphs

### Learning Objective
Model two-mode and multi-mode networks. Project bipartite graphs into single-mode for analysis. Apply to patient-provider, unit-equipment, and supply-demand problems.

### Sections

**1. Two Sides of the Story (Feynman Opening)**
- "Patients don't connect to patients directly. Hospitals don't connect to hospitals directly. But patients connect to hospitals. That's a bipartite graph."
- Visual: bipartite layout — patients on left, hospitals on right, edges crossing

**2. Bipartite Graph Construction**
- Code: build patient-hospital bipartite graph from a toy admission dataset
- Visual: bipartite spring layout with node shapes distinguishing types
- Dev explainer: "NetworkX has `bipartite_layout` and `is_bipartite` — use them"

**3. Projection**
- Plain English: "If two patients share a hospital, they're connected in the patient projection. If two hospitals share a patient, they're connected in the hospital projection."
- Code: project both ways, weighted by shared connections
- Visual: original bipartite → patient projection → hospital projection (3-panel)
- Tech explainer: "Projection loses information — two patients sharing 1 hospital looks the same as sharing 5. Weight the projection."

**4. Multipartite Graphs**
- Extending to 3+ types: patients, hospitals, clinicians
- Code: build a tripartite graph, visualise with layered layout
- Visual: 3-layer layout with edges between adjacent layers

**5. Real-World Application: Unit-Equipment Assignment**
- Code: military units (left) ↔ equipment types (right), build bipartite, project to find units with similar capability profiles
- Visual: bipartite + unit-similarity projection with community detection applied
- Dev explainer: "This is how you find units that could substitute for each other in a pinch"

**6. Feynman Debrief**
- "Explain projection using a Venn diagram analogy — what's gained, what's lost"
- Self-test: given a CSV of soldiers and their qualifications, sketch the bipartite graph and both projections
- Prompt: "When would you NOT project a bipartite graph?"

### Visuals Summary
| # | Type | Description |
|---|------|-------------|
| 1 | matplotlib | Bipartite patient-hospital layout |
| 2 | matplotlib | Spring layout bipartite |
| 3 | matplotlib x3 | Bipartite → patient proj → hospital proj |
| 4 | matplotlib | Tripartite layered layout |
| 5 | matplotlib x2 | Unit-equipment bipartite + similarity projection |

---

## NB-A06 — Directed Acyclic Graphs

### Learning Objective
Use DAGs for dependency resolution, causal reasoning, and clinical pathway modelling. Understand topological sort and its applications.

### Sections

**1. One-Way Streets with No Loops (Feynman Opening)**
- "A DAG is like a flowchart that never circles back. Time flows forward. Effects follow causes. Tasks have prerequisites."
- Visual: clean DAG with 10 nodes showing a morning routine (wake → shower → dress → eat → leave)

**2. Building DAGs**
- Code: construct a clinical treatment pathway as a DAG
- Visual: treatment pathway — triage → assessment → intervention → monitoring → discharge
- Dev explainer: "If `nx.is_directed_acyclic_graph()` returns False, you have a cycle. Find it with `nx.find_cycle()`."

**3. Topological Sort**
- Plain English: "A valid ordering where every prerequisite comes before the thing that needs it"
- Code: topological sort of a task dependency graph (like a project plan)
- Visual: DAG with topological ordering numbers overlaid
- Tech explainer: "Kahn's algorithm: O(V + E). Multiple valid orderings may exist."

**4. Critical Path**
- Plain English: "The longest path through the DAG — the minimum time to complete everything"
- Code: compute critical path on a weighted task DAG
- Visual: DAG with critical path highlighted in red, slack shown on non-critical edges

**5. DAGs for Causal Reasoning**
- Plain English: "If A → B → C, and you intervene on B, you break the path from A to C. That's the do-calculus intuition."
- Code: build a simple causal DAG (smoking → cancer, smoking → yellow fingers)
- Visual: causal DAG with d-separation illustrated
- Tech explainer: "This is the foundation of Pearl's causal inference framework"

**6. Clinical Pathways as DAGs**
- Code: build a TCCC treatment flowchart as a DAG — massive haemorrhage → airway → respiration → circulation → hypothermia
- Visual: TCCC MARCH algorithm as a clean DAG with decision nodes
- Military context: "Every triage protocol is a DAG. Making it explicit lets you simulate it."

**7. Feynman Debrief**
- "Explain topological sort using a recipe analogy — you can't frost the cake before baking it"
- Self-test: given a list of 8 tasks with prerequisites, draw the DAG and find the critical path by hand
- Prompt: "Why can't a feedback loop (like monitor → adjust → monitor) be modelled as a DAG? What do you use instead?"

### Visuals Summary
| # | Type | Description |
|---|------|-------------|
| 1 | matplotlib | Morning routine DAG |
| 2 | matplotlib | Clinical treatment pathway |
| 3 | matplotlib | Topological ordering overlaid |
| 4 | matplotlib | Critical path highlighted red |
| 5 | matplotlib | Causal DAG with d-separation |
| 6 | matplotlib | TCCC MARCH algorithm DAG |

---

## NB-A07 — Temporal Graphs

### Learning Objective
Model relationships that change over time. Understand snapshots, event-based representations, and temporal metrics.

### Sections

**1. Friendships Have Timestamps (Feynman Opening)**
- "A static graph says 'A knows B'. A temporal graph says 'A met B on Tuesday, they stopped talking on Friday, and reconnected in March.' Most real networks live in time."
- Visual: same 6-node graph at three time points — edges appear and disappear

**2. Snapshot vs Event Representation**
- Snapshots: sequence of static graphs at fixed intervals
- Events: timestamped edge list (t, u, v, type)
- Code: build both representations from the same dataset
- Visual: timeline with snapshots overlaid vs event stream
- Tech explainer: "Snapshots lose precision. Events are exact but harder to query."

**3. Temporal Metrics**
- Temporal degree: contacts per unit time
- Burstiness: are contacts regular or clustered?
- Code: compute temporal degree and burstiness for a communication network
- Visual: temporal degree over time (line plot) + burstiness histogram

**4. Temporal Paths**
- Plain English: "A path where each edge happens AFTER the previous one — you can only walk forward in time"
- Code: find temporal shortest paths (earliest arrival, fastest, shortest)
- Visual: graph with edge timestamps, valid temporal path highlighted vs invalid one
- Dev explainer: "A can reach C via B only if (A→B) happens before (B→C). Static shortest path ignores this."

**5. Temporal Community Detection**
- Code: detect communities at each snapshot, track community evolution
- Visual: alluvial/Sankey diagram showing community membership over 5 time steps

**6. Application: Patient Flow Over Time**
- Code: model patient transfers between wards as a temporal graph
- Visual: temporal graph of 20 patients over 48 hours, edge colour = transfer type
- Military context: "CASEVAC chains are inherently temporal — a stretcher-bearer reaches the casualty at T+5, ambulance at T+20, Role 2 at T+45"

**7. Feynman Debrief**
- "Explain temporal paths to someone using a bus timetable analogy"
- Self-test: given 10 timestamped edges, find all valid temporal paths from node A to node E
- Prompt: "What information do you lose if you collapse a temporal CASEVAC graph into a static one?"

### Visuals Summary
| # | Type | Description |
|---|------|-------------|
| 1 | matplotlib x3 | Same graph at 3 time points |
| 2 | matplotlib | Snapshot vs event timeline |
| 3 | line plot + histogram | Temporal degree and burstiness |
| 4 | matplotlib | Valid vs invalid temporal paths |
| 5 | Sankey/alluvial | Community evolution over time |
| 6 | matplotlib | Patient transfer temporal graph |

---

## NB-A08 — Hypergraphs & Higher-Order

### Learning Objective
Understand when pairwise edges aren't enough. Model group interactions with hyperedges. Connect to military multi-entity events.

### Sections

**1. Not Everything Is Pairwise (Feynman Opening)**
- "Three people have a meeting. That's not three separate conversations — it's ONE event involving THREE people. A hyperedge captures that."
- Visual: triangle of 3 pairwise edges vs a single hyperedge blob encompassing all three

**2. Hypergraph Basics**
- Nodes + hyperedges (sets of nodes)
- Incidence matrix representation
- Code: build a hypergraph using a simple dict-of-sets, compute incidence matrix
- Visual: hypergraph with coloured blobs for hyperedges

**3. Why Standard Graphs Lose Information**
- Code: project a hypergraph to a standard graph via clique expansion — show what's lost
- Visual: original hypergraph vs clique expansion (more edges, less meaning)
- Tech explainer: "Clique expansion creates edges between all members of a hyperedge. A 10-person meeting becomes 45 edges. You can't tell it was ONE meeting."

**4. Higher-Order Structures**
- Simplicial complexes: hyperedges with inclusion (if {A,B,C} is a face, so are {A,B}, {A,C}, {B,C})
- Code: build a simplicial complex, check the inclusion property
- Visual: 2-simplex (triangle) with faces and edges labelled
- Tech explainer: "Topological Data Analysis (TDA) lives here. Out of scope but know it exists."

**5. Application: Multi-Entity Military Events**
- A MASCAL event involves: multiple casualties, multiple responders, one location, one time
- Code: model a MASCAL as a hypergraph — hyperedge = event, nodes = all involved entities
- Visual: MASCAL hypergraph with entity types colour-coded
- Dev explainer: "This is why FAER(MIL) needs richer-than-pairwise relationships for some events"

**6. Feynman Debrief**
- "Explain hyperedges using a group WhatsApp chat analogy"
- Self-test: given a list of committee memberships, build the hypergraph and identify nodes in the most hyperedges
- Prompt: "When is clique expansion acceptable, and when does it destroy the meaning?"

### Visuals Summary
| # | Type | Description |
|---|------|-------------|
| 1 | matplotlib x2 | Pairwise edges vs hyperedge |
| 2 | matplotlib | Hypergraph with coloured blobs |
| 3 | matplotlib x2 | Hypergraph vs clique expansion |
| 4 | matplotlib | Simplicial complex with faces |
| 5 | matplotlib | MASCAL event hypergraph |

---

## NB-A09 — Graph Data Models Compared

### Learning Objective
Choose the right graph data model for the task. Understand trade-offs between property graphs, RDF, and labelled property graphs.

### Sections

**1. Three Languages for the Same Idea (Feynman Opening)**
- "Property graphs, RDF, and labelled property graphs all represent knowledge as graphs. They differ in what they make easy and what they make painful."
- Visual: same fact ("Major Smith commands 3 Platoon") in all three representations

**2. Property Graphs**
- Nodes and edges both carry key-value properties
- Neo4j, NetworkX model
- Code: build in NetworkX with node/edge attributes
- Visual: property graph diagram with attribute boxes
- Dev explainer: "Most flexible. No schema enforcement. Great for exploration."

**3. RDF (Resource Description Framework)**
- Subject-predicate-object triples; everything is a URI
- Code: build same fact in RDFLib, serialise as Turtle
- Visual: triple diagram with URI labels
- Tech explainer: "RDF forces you to think in triples. Verbose but globally unambiguous."

**4. Labelled Property Graphs**
- Typed nodes and edges + properties
- Code: build with typed nodes (Person, Unit) and typed edges (COMMANDS)
- Visual: labelled property graph with type badges

**5. Comparison Matrix**
- Table: schema flexibility, query language, scalability, interoperability, tooling
- Visual: comparison radar chart across 5 dimensions
- Dev explainer: "Use property graphs for exploration, RDF for interoperability, LPG for typed domain models"

**6. Choosing for Defence/Medical Domains**
- RDF for interoperability across NATO systems (STANAG alignment)
- Property graphs for rapid prototyping and simulation coupling
- Plain English: "Start with property graphs. Graduate to RDF when you need to share with other organisations."

**7. Feynman Debrief**
- "Explain the RDF triple model using subject-verb-object sentences from primary school"
- Self-test: take a paragraph from a clinical report and model it in all three representations
- Prompt: "Your KG needs to integrate UK and US medical terminology. Which model do you pick and why?"

### Visuals Summary
| # | Type | Description |
|---|------|-------------|
| 1 | matplotlib x3 | Same fact in 3 data models |
| 2 | matplotlib | Property graph with attribute boxes |
| 3 | matplotlib | RDF triple diagram |
| 4 | matplotlib | Labelled property graph |
| 5 | radar chart | 5-dimension comparison |

---

## NB-A10 — Scaling Considerations

### Learning Objective
Understand when in-memory graphs break, what graph databases offer, and how to think about graph problems at scale.

### Sections

**1. When NetworkX Breaks (Feynman Opening)**
- "NetworkX is brilliant for learning and prototyping. It stores everything in Python dicts. At 10M edges, your laptop starts sweating."
- Visual: memory usage curve — NetworkX vs sparse scipy vs graph DB as node count increases

**2. Sparse Representations**
- scipy.sparse adjacency matrices
- Code: convert a 100K-node graph from NetworkX to scipy sparse, compare memory
- Visual: memory comparison bar chart
- Tech explainer: "CSR format: O(V + E) memory vs O(V²) for dense. Know the difference."

**3. Graph Databases Overview**
- Neo4j, Amazon Neptune, TigerGraph — what they offer
- Plain English: "A graph DB is to NetworkX what PostgreSQL is to a Python dict"
- Visual: architecture diagram — application → query → graph DB → storage
- Dev explainer: "Graph DBs give you persistence, concurrent access, indexing, and query optimisation. You trade simplicity."

**4. When to Move from In-Memory to DB**
- Decision tree: data size, persistence needs, concurrent users, query complexity
- Visual: decision flowchart — "< 1M edges + single user → NetworkX" etc.

**5. Approximate Algorithms**
- Approximate betweenness (sampling), approximate community detection
- Code: exact vs approximate betweenness on a 10K-node graph, compare time and accuracy
- Visual: scatter plot — exact vs approximate centrality scores (should be strongly correlated)
- Tech explainer: "Approximate betweenness with k=100 samples: 50x faster, r² > 0.95"

**6. Partitioning & Distributed Graphs**
- Plain English: "Graph too big for one machine? Split it. But splitting graphs is NP-hard to do well."
- Visual: graph partitioned across 3 machines with cut edges highlighted
- Tech explainer: "METIS, balanced partitioning. Minimise cut edges. Know this conceptually — you won't need it until millions of nodes."

**7. Feynman Debrief**
- "Explain to a junior developer why they shouldn't put 50M edges in a Python dict"
- Self-test: estimate the memory for a 1M-node, 10M-edge graph in NetworkX vs scipy sparse
- Prompt: "At what scale does your CASEVAC simulation need a graph database instead of NetworkX?"

### Visuals Summary
| # | Type | Description |
|---|------|-------------|
| 1 | line plot | Memory scaling: NetworkX vs sparse vs graph DB |
| 2 | bar chart | Memory comparison for 100K nodes |
| 3 | diagram | Graph DB architecture |
| 4 | flowchart | In-memory vs DB decision tree |
| 5 | scatter plot | Exact vs approximate centrality |
| 6 | matplotlib | Partitioned graph across machines |
