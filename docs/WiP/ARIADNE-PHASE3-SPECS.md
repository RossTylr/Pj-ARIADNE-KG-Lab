# Phase 3 — Embeddings & Learning: Notebook Build Specs

> NB-C01 → NB-C10 | Stack: PyTorch Geometric (CPU), NetworkX, matplotlib, sklearn
> Each notebook: ~60–90 min (heavier theory), self-contained, Feynman throughout

---

## NB-C01 — Why Embed Graphs?

### Learning Objective
Understand the motivation for graph representation learning. Bridge from symbolic (nodes, edges) to geometric (vectors, distances) reasoning.

### Sections

**1. Symbols vs Vectors (Feynman Opening)**
- "Your KG says 'Smith commands 3 Platoon.' That's symbolic — a computer can store it but can't do maths with it. Embeddings turn 'Smith' into a vector like [0.23, -0.71, 0.42, ...]. Now you can compute similarity, cluster, predict."
- Visual: KG node → vector arrow in embedding space

**2. The Representation Learning Idea**
- Encode graph structure into a low-dimensional vector space
- Preserve: similar nodes → nearby vectors
- Code: show that one-hot encoding of nodes is useless (no structure preserved)
- Visual: one-hot matrix (sparse, meaningless distances) vs learned embeddings (clusters visible)

**3. What Gets Preserved?**
- Structural equivalence (same role in graph)
- Homophily (connected nodes are similar)
- Community structure
- Visual: 3-panel — original graph with communities → embedding space with same communities as clusters → distance matrix
- Tech explainer: "Different methods preserve different things. Node2Vec preserves homophily. Structural methods preserve roles."

**4. Downstream Tasks Unlocked**
- Node classification, link prediction, graph classification, clustering
- Code: train a simple logistic regression on random vs learned node features → show accuracy difference
- Visual: accuracy comparison bar chart — random features vs degree-based vs learned embeddings

**5. The Embedding Zoo**
- Taxonomy: shallow (Node2Vec, TransE) vs deep (GNN) vs spectral
- Visual: taxonomy tree diagram with methods placed on branches
- Dev explainer: "You don't need to know every method. Know one shallow (Node2Vec), one translational (TransE), one GNN (GCN), and one attention-based (GAT)."

**6. Feynman Debrief**
- "Explain graph embeddings to a geographer — it's like projecting a 3D globe onto a 2D map. Something is always distorted, but useful patterns emerge."
- Self-test: given a 10-node graph, manually place nodes in 2D trying to preserve adjacency
- Prompt: "When would you NOT embed a graph and just work with the raw structure?"

### Visuals Summary
| # | Type | Description |
|---|------|-------------|
| 1 | diagram | Node → vector transformation |
| 2 | matrix + scatter | One-hot vs learned embeddings |
| 3 | 3-panel | Graph → embedding space → distance matrix |
| 4 | bar chart | Accuracy: random vs degree vs learned |
| 5 | tree diagram | Embedding method taxonomy |

---

## NB-C02 — TransE & Translational Models

### Learning Objective
Understand knowledge graph embeddings via translational models. Implement TransE from scratch. Evaluate with ranking metrics.

### Sections

**1. Head + Relation ≈ Tail (Feynman Opening)**
- "TransE has one beautiful idea: if (Smith, commands, 3Platoon) is true, then the vector for Smith PLUS the vector for 'commands' should land near the vector for 3Platoon. h + r ≈ t."
- Visual: 2D vector diagram showing h + r → t geometric intuition

**2. TransE from Scratch**
- Score function: ||h + r - t|| (L1 or L2 norm)
- Margin-based loss with negative sampling
- Code: implement TransE in pure PyTorch (no libraries), train on FB15k-237 subset
- Visual: training loss curve
- Tech explainer: "TransE can't handle 1-to-N relations well. 'locatedIn' for multiple cities maps to the same r, but different tails should be at different points."

**3. Negative Sampling**
- Why you need corrupted triples
- Code: implement random head/tail corruption
- Visual: positive triple (solid arrow) vs corrupted negatives (dashed) in embedding space
- Dev explainer: "Uniform corruption is lazy. Type-constrained corruption is better — don't replace a Person with a Facility."

**4. TransR & RotatE — Fixing TransE's Limits**
- TransR: project into relation-specific space
- RotatE: relations as rotations in complex space
- Code: implement RotatE scoring function, compare with TransE on same data
- Visual: TransE (translation) vs RotatE (rotation) geometric comparison
- Tech explainer: "RotatE handles symmetric, antisymmetric, inverse, and compositional relations. TransE can't."

**5. Evaluation: MRR and Hits@K**
- Code: compute MRR, Hits@1, Hits@10 in filtered setting
- Visual: ranked candidate lists with correct entity highlighted at different ranks
- Dev explainer: "Always use filtered setting. Always report both MRR and Hits@10."

**6. Visualising Embeddings**
- Code: PCA/t-SNE projection of learned entity embeddings
- Visual: 2D scatter — entities coloured by type, relation vectors as arrows
- Exercise: "Do entities of the same type cluster? Do relation vectors point in consistent directions?"

**7. Feynman Debrief**
- "Explain TransE to someone who understands word2vec — it's the same idea but for triples instead of sentences"
- Self-test: manually compute TransE scores for 5 candidate tails given h and r
- Prompt: "Your TransE model gets great Hits@10 but terrible Hits@1. What does that tell you?"

### Visuals Summary
| # | Type | Description |
|---|------|-------------|
| 1 | vector diagram | h + r ≈ t geometric intuition |
| 2 | line plot | Training loss curve |
| 3 | scatter | Positive vs negative triples in space |
| 4 | diagram x2 | TransE translation vs RotatE rotation |
| 5 | ranked lists | MRR/Hits@K evaluation |
| 6 | scatter plot | t-SNE entity embeddings coloured by type |

---

## NB-C03 — Node2Vec & DeepWalk

### Learning Objective
Learn node embeddings via random walks. Understand the homophily-structural equivalence trade-off controlled by walk parameters.

### Sections

**1. Let a Drunk Walk Your Graph (Feynman Opening)**
- "DeepWalk has a hilariously simple idea: do random walks on your graph. Treat each walk as a 'sentence.' Feed the sentences to word2vec. Nodes that appear in similar contexts get similar vectors."
- Visual: random walk path highlighted on a graph, walk sequence as a 'sentence'

**2. DeepWalk**
- Random walk → skip-gram → embeddings
- Code: implement random walks in NetworkX, feed to gensim Word2Vec
- Visual: 5 random walks from the same starting node, overlaid on graph

**3. Node2Vec — Biased Walks**
- Parameters p (return) and q (in-out): control BFS-like vs DFS-like exploration
- Code: implement biased walks with p, q parameters
- Visual: walk distributions for (p=1,q=0.5) BFS-like vs (p=1,q=2) DFS-like — heat maps on graph
- Tech explainer: "Low q = explore far (structural equivalence). High q = stay local (homophily)."

**4. The p, q Trade-Off**
- Code: train Node2Vec with 4 different (p,q) settings, compare embeddings
- Visual: 4 t-SNE plots side by side — different cluster structures emerge
- Exercise: which (p,q) setting best separates communities? Which best identifies structural roles (hubs, bridges)?

**5. Comparison with Spectral Methods**
- Laplacian eigenmaps as the spectral baseline
- Code: compute spectral embeddings, compare with Node2Vec
- Visual: spectral vs Node2Vec embeddings on same graph

**6. Scalability**
- Walk generation is embarrassingly parallel
- Code: time comparison — 1K vs 10K vs 100K node graphs
- Visual: runtime scaling plot
- Dev explainer: "Node2Vec scales to millions. The bottleneck is Word2Vec training, not walk generation."

**7. Feynman Debrief**
- "Explain the p, q parameters using a tourist analogy — p controls how likely you are to revisit the last place, q controls whether you explore nearby streets or venture into new neighbourhoods"
- Self-test: predict what (p,q) settings would work best for a military comms network where you want to find structural roles
- Prompt: "Your Node2Vec embeddings perfectly separate communities but can't distinguish hub nodes from leaf nodes. Which parameter do you adjust?"

### Visuals Summary
| # | Type | Description |
|---|------|-------------|
| 1 | matplotlib | Random walk path as sentence |
| 2 | matplotlib | 5 walks from same start node |
| 3 | heat map x2 | BFS-like vs DFS-like walk distributions |
| 4 | t-SNE x4 | Different (p,q) embedding comparisons |
| 5 | scatter x2 | Spectral vs Node2Vec |
| 6 | line plot | Runtime scaling |

---

## NB-C04 — GNNs from Scratch

### Learning Objective
Build a Graph Convolutional Network layer from first principles. Understand message passing and neighbourhood aggregation.

### Sections

**1. Convolution on Irregular Data (Feynman Opening)**
- "CNNs slide a filter over a grid of pixels. Graphs don't have a grid. GNNs generalise convolution by aggregating information from neighbours — message passing."
- Visual: CNN grid convolution vs GNN neighbourhood aggregation side by side

**2. Message Passing Framework**
- Three steps: message, aggregate, update
- Plain English: "Each node collects messages from its neighbours, combines them, and updates itself."
- Visual: single node receiving messages from 4 neighbours, aggregation, update — step by step
- Tech explainer: "Every GNN is a message passing network. The variants differ in HOW they message, aggregate, and update."

**3. GCN Layer from Scratch**
- Kipf & Welling (2017): H^(l+1) = σ(D̃^(-½) Ã D̃^(-½) H^(l) W^(l))
- Code: implement one GCN layer in raw PyTorch (matrix multiplication, no PyG)
- Visual: matrix dimension diagram — adjacency × features × weights
- Dev explainer: "The symmetric normalisation D̃^(-½) Ã D̃^(-½) prevents high-degree nodes from dominating"

**4. Stacking Layers**
- Code: 2-layer GCN for node classification on Cora-like dataset
- Visual: layer 1 output vs layer 2 output — increasing smoothness of node representations
- Tech explainer: "Each layer expands the receptive field by 1 hop. 2 layers = 2-hop neighbourhood."

**5. Over-Smoothing**
- Plain English: "Too many layers and all nodes look the same — they've averaged over the entire graph"
- Code: train GCNs with 2, 4, 8, 16 layers — plot accuracy
- Visual: accuracy curve dropping after 4-5 layers + t-SNE showing representations converging
- Dev explainer: "Over-smoothing is the GNN equivalent of vanishing gradients. 2-3 layers is usually enough."

**6. Training Loop**
- Code: full training loop — forward, loss, backprop, evaluation
- Visual: train/val loss and accuracy curves
- Exercise: modify the layer to use mean vs sum aggregation, compare results

**7. Moving to PyTorch Geometric**
- Code: rewrite the same GCN using PyG's `GCNConv` — 5 lines vs 30
- Visual: code comparison — raw PyTorch vs PyG
- Dev explainer: "You now understand what PyG does under the hood. Use PyG from here on."

**8. Feynman Debrief**
- "Explain message passing to someone who understands email — each node reads its inbox, summarises, and sends a reply"
- Self-test: manually compute one GCN forward pass for a 4-node graph with 2D features
- Prompt: "Your 2-layer GCN gets 85% accuracy. Your 6-layer GCN gets 72%. Explain."

### Visuals Summary
| # | Type | Description |
|---|------|-------------|
| 1 | diagram x2 | CNN grid vs GNN neighbourhood |
| 2 | step diagram | Message → aggregate → update |
| 3 | matrix diagram | Adjacency × features × weights |
| 4 | t-SNE x2 | Layer 1 vs layer 2 representations |
| 5 | line plot + t-SNE | Over-smoothing accuracy drop + converging representations |
| 6 | line plots | Train/val loss and accuracy |
| 7 | code comparison | Raw PyTorch vs PyG |

---

## NB-C05 — GNN Variants

### Learning Objective
Understand GAT, GraphSAGE, and GIN. Know when to use which variant based on task requirements.

### Sections

**1. One Architecture Doesn't Fit All (Feynman Opening)**
- "GCN treats all neighbours equally. But sometimes the message from your commanding officer matters more than the message from the canteen. Attention-based GNNs learn this."
- Visual: GCN (equal weights) vs GAT (learned attention weights) on same node

**2. GAT — Graph Attention Networks**
- Attention coefficients between neighbours
- Code: implement GAT layer in PyG, visualise attention weights
- Visual: graph with edge thickness proportional to learned attention
- Tech explainer: "Multi-head attention: 4 heads, concatenate, then project. Same idea as Transformers."

**3. GraphSAGE — Sampling & Aggregation**
- Sample fixed-size neighbourhood instead of using all neighbours
- Code: GraphSAGE with mean, LSTM, and pool aggregators
- Visual: neighbourhood sampling diagram — full neighbourhood vs sampled
- Dev explainer: "GraphSAGE scales to large graphs because it doesn't need the full adjacency matrix at once"

**4. GIN — Graph Isomorphism Network**
- Maximally powerful within the 1-WL framework
- Code: implement GIN layer, compare with GCN on graph classification
- Visual: WL test illustration — two non-isomorphic graphs that GCN can't distinguish but GIN can
- Tech explainer: "GIN uses sum aggregation (not mean) + MLP. Provably as powerful as the 1-WL graph isomorphism test."

**5. Comparison Benchmark**
- Code: train GCN, GAT, GraphSAGE, GIN on same dataset, compare accuracy and runtime
- Visual: comparison table + radar chart across accuracy, runtime, memory, scalability
- Dev explainer: "GAT for heterogeneous importance. GraphSAGE for large graphs. GIN for graph-level tasks. GCN for everything else."

**6. Feynman Debrief**
- "Explain the difference between GCN and GAT using a classroom analogy — GCN averages all opinions, GAT weighs the expert's opinion more heavily"
- Self-test: given a task description, select the appropriate GNN variant and justify
- Prompt: "You're classifying military units by capability based on their equipment and personnel graphs. Which GNN variant and why?"

### Visuals Summary
| # | Type | Description |
|---|------|-------------|
| 1 | diagram x2 | Equal-weight vs attention-weight neighbours |
| 2 | matplotlib | Attention-weighted graph |
| 3 | diagram | Full vs sampled neighbourhood |
| 4 | diagram | WL test — non-isomorphic graphs |
| 5 | table + radar | GNN variant comparison |

---

## NB-C06 — Link Prediction with GNNs

### Learning Objective
Predict missing edges using GNN-based encoders. Understand evaluation protocols and negative sampling strategies.

### Sections

**1. Will They Connect? (Feynman Opening)**
- "Given everything you know about two nodes — their features, their neighbours, the graph structure — can you predict whether an edge SHOULD exist between them?"
- Visual: graph with one edge removed (dashed), GNN predicting its probability

**2. Encoder-Decoder Framework**
- Encoder: GNN produces node embeddings
- Decoder: score function (dot product, bilinear, MLP) on node pairs
- Code: build GCN encoder + dot product decoder
- Visual: architecture diagram — graph → GCN → embeddings → decoder → score

**3. Training with Negative Sampling**
- Positive edges (real) vs negative edges (sampled non-edges)
- Code: implement training loop with binary cross-entropy
- Visual: positive and negative edge examples on the graph
- Tech explainer: "Negative sampling ratio matters. 1:1 is standard. Higher ratios can help but slow training."

**4. Evaluation Protocol**
- Random split vs temporal split
- Metrics: AUC-ROC, AP, Hits@K
- Code: proper evaluation with held-out test edges
- Visual: ROC curve + PR curve
- Dev explainer: "Temporal split is more realistic for evolving graphs. Random split leaks future information."

**5. Advanced: Edge-Level Features**
- Adding edge attributes to the prediction
- Code: modify decoder to incorporate edge features
- Visual: feature importance for edge prediction

**6. Application: Predicting Missing CASEVAC Routes**
- Code: build a military medical evacuation network, remove 20% of edges, predict them back
- Visual: original graph vs predicted edges — true positives in green, false positives in red
- Military context: "If the model predicts an evacuation route that doesn't currently exist, it might be suggesting one that SHOULD."

**7. Feynman Debrief**
- "Explain link prediction to a matchmaker — you look at who someone's friends are, what they like, and predict who they'd get along with"
- Self-test: compute dot-product scores for 5 node pairs by hand given their embedding vectors
- Prompt: "Your model predicts high probability for an edge between a patient and a facility that can't treat their injury. What's gone wrong?"

### Visuals Summary
| # | Type | Description |
|---|------|-------------|
| 1 | matplotlib | Graph with predicted missing edge |
| 2 | architecture diagram | Encoder-decoder pipeline |
| 3 | matplotlib | Positive vs negative edges |
| 4 | ROC + PR curves | Evaluation metrics |
| 5 | bar chart | Feature importance |
| 6 | matplotlib x2 | Original vs predicted edges |

---

## NB-C07 — Node & Graph Classification

### Learning Objective
Classify individual nodes and entire graphs using GNNs. Understand readout functions and pooling strategies.

### Sections

**1. What Kind of Node? What Kind of Graph? (Feynman Opening)**
- "Node classification: is this person a medic or a signaller? Graph classification: is this molecule toxic or safe? Same tool (GNNs), different levels."
- Visual: node classification (coloured nodes) vs graph classification (coloured graph borders)

**2. Node Classification**
- Code: GCN for node classification on Cora (citation network)
- Visual: t-SNE of final layer embeddings, coloured by predicted class
- Dev explainer: "Semi-supervised: train on 20 labels per class, classify thousands. GNNs propagate labels through structure."

**3. Graph Classification — Readout Functions**
- How to get a graph-level vector from node-level vectors
- Mean pooling, sum pooling, max pooling
- Code: implement all three, compare on a graph classification dataset
- Visual: node embeddings → readout → graph-level vector diagram

**4. Hierarchical Pooling**
- DiffPool: learn to cluster nodes, pool clusters
- Code: DiffPool implementation in PyG
- Visual: original graph → coarsened graph → coarsened further → single vector
- Tech explainer: "DiffPool learns which nodes to group. Expensive but powerful for graph classification."

**5. Application: Classifying Medical Event Subgraphs**
- Code: extract subgraphs of CASEVAC events, classify as routine vs critical
- Visual: two example subgraphs — routine (simple chain) vs critical (complex, many entities)

**6. Feynman Debrief**
- "Explain graph readout using a book review analogy — you read every chapter (nodes), then write a one-paragraph summary (readout)"
- Self-test: manually compute mean and sum readout for a 5-node graph with 3D embeddings
- Prompt: "Mean pooling treats a 5-node critical event the same as a 50-node one. Is that a problem?"

### Visuals Summary
| # | Type | Description |
|---|------|-------------|
| 1 | diagram x2 | Node vs graph classification |
| 2 | t-SNE | Node embeddings by class |
| 3 | diagram | Readout function pipeline |
| 4 | 3-panel | Hierarchical pooling progression |
| 5 | matplotlib x2 | Routine vs critical event subgraphs |

---

## NB-C08 — Heterogeneous Graph Learning

### Learning Objective
Handle graphs with multiple node and edge types — the norm in real knowledge graphs. Implement R-GCN and HAN.

### Sections

**1. Not All Nodes Are Equal (Feynman Opening)**
- "Your CASEVAC KG has patients, medics, facilities, vehicles, and injuries. A GCN treats them all the same — that's insane. Heterogeneous GNNs give each type its own rules."
- Visual: heterogeneous graph with colour-coded node types and labelled edge types

**2. Relation-Specific Message Passing (R-GCN)**
- Different weight matrix per relation type
- Code: implement R-GCN in PyG using `RGCNConv`
- Visual: message passing diagram showing different weight matrices for 'commands', 'treatedAt', 'carriedBy'
- Tech explainer: "R-GCN has O(R × d²) parameters where R = number of relation types. Use basis decomposition for large R."

**3. Heterogeneous Attention (HAN)**
- Node-level attention + semantic-level attention (across meta-paths)
- Code: implement HAN-style attention on a heterogeneous graph
- Visual: meta-paths highlighted on graph + attention weights per meta-path
- Tech explainer: "A meta-path is a pattern like Patient → treatedAt → Facility → hasCapability → Capability. Different paths capture different semantics."

**4. Handling Type-Specific Features**
- Different feature spaces for different node types
- Code: type-specific linear projections before message passing
- Visual: feature alignment diagram — projecting all types into shared space

**5. Application: Military Medical KG**
- Code: build a heterogeneous CASEVAC KG with 5 node types, 8 edge types, train R-GCN for link prediction
- Visual: heterogeneous graph with predictions highlighted

**6. Feynman Debrief**
- "Explain R-GCN using a multilingual translator analogy — the same message needs different translation rules depending on the language (relation type)"
- Self-test: list all meta-paths of length 3 in the CASEVAC KG schema
- Prompt: "Your R-GCN has 15 relation types and struggles to train. What regularisation do you apply?"

### Visuals Summary
| # | Type | Description |
|---|------|-------------|
| 1 | matplotlib | Heterogeneous graph colour-coded |
| 2 | diagram | Relation-specific weight matrices |
| 3 | diagram | Meta-paths with attention weights |
| 4 | diagram | Type-specific feature projection |
| 5 | matplotlib | CASEVAC KG with predictions |

---

## NB-C09 — Explainability on Graphs

### Learning Objective
Understand WHY a GNN made a prediction. Identify important subgraphs and features using GNNExplainer and attention analysis.

### Sections

**1. The Black Box Problem (Feynman Opening)**
- "Your GNN says 'evacuate this patient to Facility B, not A.' The Colonel asks why. 'The model said so' is not an acceptable answer."
- Visual: GNN as black box → explainability methods opening the box

**2. GNNExplainer**
- Learn a subgraph mask that maximises prediction confidence
- Code: apply GNNExplainer to a trained GCN, extract important subgraph
- Visual: original graph with GNNExplainer mask — important nodes/edges highlighted, unimportant faded

**3. Attention as Explanation**
- GAT attention weights as proxy for importance
- Code: extract and visualise attention from a trained GAT
- Visual: graph with attention heat map on edges
- Tech explainer: "Attention ≠ explanation. High attention doesn't always mean 'because of this'. Treat with caution."

**4. Path-Based Explanations**
- "The prediction follows this path through the KG: Patient → injury type → requires capability → facility has capability"
- Code: extract top-K shortest paths that support a prediction
- Visual: KG with explanation path highlighted in a different colour

**5. Feature Attribution**
- Which node features mattered most?
- Code: integrated gradients on node features
- Visual: feature importance bar chart per node in the explanation subgraph

**6. Evaluation of Explanations**
- Fidelity: does masking the explanation change the prediction?
- Code: compute fidelity scores for GNNExplainer explanations
- Visual: fidelity distribution histogram
- Dev explainer: "A 'good' explanation removes most of the graph and the prediction doesn't change. A 'bad' one changes it."

**7. Feynman Debrief**
- "Explain GNNExplainer using a 'process of elimination' analogy — remove things until you find the minimum set that still gives the same answer"
- Self-test: given a prediction and its explanation subgraph, verify the explanation makes domain sense
- Prompt: "Your explanation says the patient's age was the most important feature for facility selection. Is that a good or bad explanation?"

### Visuals Summary
| # | Type | Description |
|---|------|-------------|
| 1 | diagram | Black box → explainability |
| 2 | matplotlib | GNNExplainer mask visualisation |
| 3 | heat map | GAT attention on edges |
| 4 | matplotlib | Path-based KG explanation |
| 5 | bar chart | Feature importance per node |
| 6 | histogram | Fidelity score distribution |

---

## NB-C10 — Temporal Graph Networks

### Learning Objective
Learn from dynamic graphs with timestamped interactions. Implement TGN-style models for temporal link prediction.

### Sections

**1. Graphs That Breathe (Feynman Opening)**
- "Static GNNs see a photograph. Temporal GNNs watch a video. Real KGs evolve — patients arrive, get treated, move on. The graph at T+1 is different from T."
- Visual: graph snapshots at 3 time points with edges appearing/disappearing

**2. Temporal Graph Representation**
- Continuous-time vs discrete-time
- Code: build a temporal graph from timestamped edge list
- Visual: event timeline with node activity bars

**3. TGN Architecture**
- Memory module + message function + aggregator + embedding module
- Code: implement simplified TGN components in PyTorch
- Visual: TGN architecture diagram — event → message → memory update → embedding
- Tech explainer: "TGN maintains a memory state per node that updates with each interaction. Like an RNN over graph events."

**4. Temporal Link Prediction**
- Given history up to time T, predict edges at T+1
- Code: train TGN for temporal link prediction on a dynamic graph
- Visual: known edges (solid) → predicted future edges (dashed) at next time step

**5. Temporal Node Classification**
- How a node's class evolves over time
- Code: predict patient triage category as it changes through the evacuation chain
- Visual: patient journey with predicted triage at each stage vs actual

**6. Comparison with Static Baselines**
- Code: static GCN (final snapshot) vs TGN on same task
- Visual: accuracy over time — TGN maintains accuracy during rapid change, static degrades
- Dev explainer: "Static models trained on snapshot T fail at T+10 if the graph has changed significantly."

**7. Feynman Debrief**
- "Explain TGN memory using a diary analogy — each node keeps a diary entry after every interaction, and uses the diary to decide future behaviour"
- Self-test: trace through one event in TGN — message generation, memory update, embedding computation
- Prompt: "Your TGN is great at predicting 5 minutes ahead but terrible at 2 hours. What's happening?"

### Visuals Summary
| # | Type | Description |
|---|------|-------------|
| 1 | matplotlib x3 | Graph snapshots over time |
| 2 | timeline | Event timeline with activity bars |
| 3 | architecture diagram | TGN components |
| 4 | matplotlib | Known + predicted future edges |
| 5 | journey diagram | Patient triage evolution |
| 6 | line plot | TGN vs static accuracy over time |
