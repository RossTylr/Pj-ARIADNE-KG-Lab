# Phase 3 — Embeddings & Learning: Feynman Answers & Explainers

> Model answers for every Feynman Debrief component across NB-C01 → NB-C10

---

## NB-C01 — Why Embed Graphs?

### Feynman Q1: "Explain graph embeddings to a geographer — projecting a 3D globe onto a 2D map"

**Model Answer:**
"You know how Mercator projection distorts Greenland to look bigger than Africa? That's the trade-off of embedding: you're projecting complex structure into a simpler space, and something ALWAYS gets distorted. A graph embedding does the same thing — takes a network with hundreds of complex relationships and squishes it into, say, 128 numbers per node. Nodes that are 'close' in the graph should be 'close' in the 128-dimensional space. But just like Mercator preserves angles but distorts area, different embedding methods preserve different things — some keep communities together, others keep structurally similar nodes together, and none preserve everything perfectly."

**Why this works:**
Geographers live the projection trade-off daily. The Mercator example is specific and well-known. The "something always gets distorted" principle transfers perfectly — all embeddings are lossy. The "different methods preserve different things" point sets up the entire rest of Phase 3.

**Common misconception to avoid:**
Don't say embeddings are "a compressed version of the graph." Compression implies lossless recovery. Embeddings are PROJECTIONS — you can't reconstruct the original graph from its embeddings. Information is permanently lost, by design.

---

### Feynman Q2: "Given a 10-node graph, manually place nodes in 2D trying to preserve adjacency"

**Model Answer:**
Draw the graph first. Then try to place nodes on a 2D plane so connected nodes are close and unconnected nodes are far. You'll immediately discover: if A connects to B and C, but B and C aren't connected, you can't satisfy all constraints — placing B and C near A puts them near each other (implying a connection that doesn't exist). That tension IS what embedding algorithms optimise — minimising the total violation of distance-preserving constraints.

You'll also discover that some graphs embed naturally in 2D (chains, grids) while others don't (complete graphs, highly connected clusters). This is intrinsic dimensionality — some graphs need more dimensions to represent faithfully.

**Why this works:**
The manual exercise reveals the optimisation problem intuitively. The B-C tension is the fundamental constraint conflict. The discovery that some graphs need more dimensions motivates the choice of embedding dimensionality (128, 256, etc.) — it's not arbitrary, it's determined by the graph's complexity.

**Common misconception to avoid:**
Don't assume 2D is enough for any graph. Most real graphs need 64-256 dimensions to embed faithfully. The 2D exercise is pedagogical — it shows the NATURE of the problem, not the solution.

---

### Feynman Q3: "When would you NOT embed a graph and just work with the raw structure?"

**Model Answer:**
"Three cases:

1. **Exact answers needed**: shortest path, max flow, graph isomorphism — these have exact algorithms on the raw graph. Embeddings give approximate answers. If you need 'the definitively shortest evacuation route,' use Dijkstra, not embedding similarity.

2. **Graph is small and queries are structural**: for a 500-node military comms network where you need betweenness centrality and community detection, NetworkX algorithms are fast and exact. Embeddings add complexity without benefit.

3. **Interpretability is critical**: a raw graph path (Smith → commands → 3Plt → locatedAt → Kabul) is a human-readable explanation. An embedding similarity score (0.87) is not. When the CO asks 'why did you recommend this?', the graph path wins.

Embed when: you need ML-based prediction (link prediction, classification), the graph is large (>100K nodes where exact algorithms are slow), or you need to combine graph structure with other features (node text, attributes)."

**Why this works:**
Each case is a genuine scenario where embeddings are strictly worse than raw structure. The exactness point is fundamental — embeddings approximate, raw algorithms compute exactly. The interpretability point connects to C09 (explainability). The "when to embed" counterpoint prevents black-and-white thinking.

**Common misconception to avoid:**
Don't embed just because it's trendy. Embeddings are a tool for specific tasks (prediction, similarity), not a universal upgrade. If your task has an exact algorithm, use it.

---

## NB-C02 — TransE & Translational Models

### Feynman Q1: "Explain TransE to someone who understands word2vec"

**Model Answer:**
"Word2vec learned that 'king' - 'man' + 'woman' ≈ 'queen' — vector arithmetic captures semantic relationships. TransE does the same for knowledge graph triples. If (Paris, capitalOf, France) is a true triple, then the vector for Paris + the vector for 'capitalOf' should land near the vector for France. The relation IS the translation vector between entities.

The training is similar too: positive examples (real triples) should satisfy h + r ≈ t. Negative examples (corrupted triples like 'Paris capitalOf Germany') should NOT. The model learns entity and relation vectors that make true triples have small ||h + r - t|| and false triples have large values."

**Why this works:**
The word2vec bridge is perfect because the audience already understands vector arithmetic on semantic objects. The king-queen analogy maps directly to the h + r ≈ t formulation. The training description (positive vs negative examples) parallels skip-gram with negative sampling.

**Common misconception to avoid:**
Don't say TransE "learns word vectors for entities." Entities aren't words. TransE operates on structured triples, not sequential text. The analogy with word2vec is about the VECTOR ARITHMETIC idea, not the training data or model architecture.

---

### Feynman Q2: "Manually compute TransE scores for 5 candidate tails given h and r"

**Model Answer:**
Given: h = [1.0, 2.0], r = [0.5, -1.0]. Target: h + r = [1.5, 1.0].

Candidate tails and scores (L2 distance from [1.5, 1.0]):
- t1 = [1.4, 0.9]: ||[0.1, 0.1]|| = 0.14 → **best match**
- t2 = [2.0, 1.5]: ||[-0.5, -0.5]|| = 0.71
- t3 = [0.0, 0.0]: ||[1.5, 1.0]|| = 1.80
- t4 = [1.6, 1.1]: ||[-0.1, -0.1]|| = 0.14 → **tied with t1**
- t5 = [3.0, 3.0]: ||[-1.5, -2.0]|| = 2.50 → **worst match**

Ranking: t1 ≈ t4 > t2 > t3 > t5. In evaluation, if the true tail is t1, its rank is 1, MRR contribution = 1.0, and it's a Hit@1.

**Why this works:**
Manual computation demystifies the scoring function. Students see that TransE is literally "which candidate vector is closest to h + r?" — nothing more complex than distance calculation. The tie between t1 and t4 illustrates that multiple entities can score similarly, which is why we use ranking metrics rather than exact match.

**Common misconception to avoid:**
Don't forget to compute FILTERED metrics. If t4 is ALSO a true tail (e.g., France and French Republic are both valid objects for capitalOf), it should be removed from the ranking when evaluating t1. Unfiltered metrics penalise models for correctly ranking other true answers highly.

---

### Feynman Q3: "Your TransE model gets great Hits@10 but terrible Hits@1. What does that tell you?"

**Model Answer:**
"The correct entity is in the top 10 candidates but not at position 1. This means: the model has learned the NEIGHBOURHOOD (which entities are plausible) but can't distinguish the CORRECT one from 9 other plausible alternatives.

Three likely causes:

1. **1-to-N relations**: 'locatedIn' has many valid tails (London locatedIn UK, locatedIn Europe, locatedIn Northern Hemisphere). TransE pushes all valid tails toward h + r, so they cluster together. The model can't separate them because TransE uses a single r vector for all instances of a relation.

2. **Low embedding dimensionality**: too few dimensions to separate similar entities. Two similar facilities have nearly identical embeddings.

3. **Type confusion**: the top 10 are all the right TYPE (facilities) but the model can't distinguish between specific facilities. Adding type-specific features or switching to RotatE (which handles 1-to-N better) would help.

The fix: either use a model that handles 1-to-N relations (RotatE, TransR), increase dimensionality, or add auxiliary information (entity types, attributes) to the scoring function."

**Why this works:**
It correctly diagnoses the Hits@10 vs Hits@1 gap as a DISCRIMINATION problem, not a representation problem. The 1-to-N explanation is the canonical TransE limitation. The three causes are distinct and each has a different fix. The student learns that metric patterns diagnose model failures.

**Common misconception to avoid:**
Don't just say "the model needs more training." If the correct entity is already in the top 10, more training on the same architecture might not separate it further. The limitation is architectural (TransE's single r vector for 1-to-N), not optimisation-related.

---

## NB-C03 — Node2Vec & DeepWalk

### Feynman Q1: "Explain p, q parameters using a tourist analogy"

**Model Answer:**
"You're a tourist walking around a new city. The p parameter controls whether you revisit where you just came from — low p means 'I keep circling back to the same streets' (BFS-like, local exploration). High p means 'I never retrace my steps' (pushes you outward).

The q parameter controls whether you explore the neighbourhood or venture far — low q means 'I wander into completely new areas' (DFS-like, explores distant structure). High q means 'I stay on streets near where I started' (local, BFS-like).

So (low p, low q) = a tourist who keeps revisiting AND also wanders far — a weird combination. (low p, high q) = stays very local, circling back often — captures tight community structure. (high p, low q) = never retraces, always exploring new areas — captures global structural patterns."

**Why this works:**
The tourist analogy makes the parameters physical. The directional meaning of each parameter is clear: p = backward tendency, q = outward tendency. The combination analysis shows that p and q interact — understanding each alone isn't sufficient.

**Common misconception to avoid:**
Don't remember p as "exploration" and q as "exploitation" — that's backwards and ambiguous. p controls RETURN probability (high p = unlikely to return). q controls OUTWARD probability (high q = unlikely to go far). Get the direction right.

---

### Feynman Q2: "Predict what (p,q) settings would work best for a military comms network where you want to find structural roles"

**Model Answer:**
"For structural role detection (hubs, bridges, leaf nodes), you want embeddings that capture a node's POSITION in the network topology, not its community membership.

Recommended: high p (avoid revisiting — don't get trapped in local structure), low q (explore far from start — sample diverse neighbourhoods). This produces DFS-like walks that traverse ACROSS communities rather than staying within them.

Why: two hub nodes in different communities have the same structural role (high degree, bridge between groups) even though they're in different communities. BFS-like walks (low p, high q) would embed them differently because they'd sample different local neighbourhoods. DFS-like walks (high p, low q) would sample similar PATTERNS of connectivity — both hubs connect diverse areas — and embed them similarly.

Specifically: try p=2.0, q=0.5 as a starting point. Compare embeddings against known structural roles (if labelled) or cluster and see if role-equivalent nodes co-cluster."

**Why this works:**
It distinguishes between community-preserving and role-preserving embeddings — the fundamental Node2Vec design choice. The two-hub example makes the distinction concrete. The specific parameter recommendation (p=2.0, q=0.5) is actionable, not just theoretical.

**Common misconception to avoid:**
Don't confuse "structural equivalence" with "same community." Two nodes in the same community may have different structural roles (one is a hub, one is a leaf). Two nodes in different communities may have the same structural role (both are bridges). The (p,q) settings control which similarity the embedding preserves.

---

### Feynman Q3: "Your Node2Vec embeddings perfectly separate communities but can't distinguish hub nodes from leaf nodes. Which parameter do you adjust?"

**Model Answer:**
"You need to decrease q (currently too high, keeping walks local). High q produces BFS-like walks that thoroughly sample each community — great for community separation, terrible for structural role detection.

Decrease q to 0.25-0.5: walks will venture further from the start node, crossing community boundaries. This means a hub node (which connects to multiple communities) will have walks that visit diverse neighbourhoods, while a leaf node (connected to one community only) will have walks that keep returning to the same neighbourhood. The walks will now DIFFER between hubs and leaves.

You might also need to increase p slightly: this discourages backtracking, which forces walks to explore new territory rather than oscillating between a hub and its neighbours.

Expected outcome: communities will blur slightly (some cross-community mixing in embeddings) but hubs and leaves will separate. It's a trade-off — you can't perfectly separate both communities AND structural roles with a single embedding. If you need both, concatenate two embeddings: one with (low p, high q) for communities, one with (high p, low q) for roles."

**Why this works:**
It directly maps the observed failure (can't distinguish hubs from leaves) to the parameter cause (q too high) and the fix (decrease q). The trade-off acknowledgment (communities blur when roles sharpen) is critical — students need to know they can't have both from one embedding. The concatenation solution is practical and sophisticated.

**Common misconception to avoid:**
Don't increase embedding dimensionality as the fix. The problem isn't capacity — it's that the walks don't GENERATE the information needed to distinguish roles. No amount of dimensions fixes walks that never leave the local community.

---

## NB-C04 — GNNs from Scratch

### Feynman Q1: "Explain message passing to someone who understands email"

**Model Answer:**
"Every node has an inbox and a profile. Each round: every node reads all emails in its inbox (messages from neighbours), summarises them (aggregation — maybe averages all the messages), and updates its own profile based on the summary (update step). Then it sends its UPDATED profile to all its neighbours (message step for the next round).

After 1 round, your profile reflects your immediate neighbours' information. After 2 rounds, it reflects your neighbours' neighbours. After K rounds, you've incorporated information from everyone K hops away — without ever directly reading their emails. The information PROPAGATED through the network hop by hop."

**Why this works:**
The inbox/profile/send metaphor maps precisely to receive/aggregate/update/message. The K-round expansion naturally explains receptive fields. The "never directly reading their emails" point captures the locality of message passing — each node only communicates with direct neighbours.

**Common misconception to avoid:**
Don't say "nodes talk to all other nodes." That's a fully connected architecture, not a GNN. The power of GNNs is that nodes only communicate with NEIGHBOURS, and information propagates through the graph structure. This is what makes them graph-aware.

---

### Feynman Q2: "Manually compute one GCN forward pass for a 4-node graph with 2D features"

**Model Answer:**
Graph: A↔B, B↔C, B↔D. Features: A=[1,0], B=[0,1], C=[1,1], D=[0,0].

Step 1: Add self-loops. Adjacency à (with self-loops):
A connects to: A, B
B connects to: A, B, C, D
C connects to: B, C
D connects to: B, D

Step 2: Degree matrix D̃ (self-loop included): A=2, B=4, C=2, D=2

Step 3: Normalise. For each node, new features = sum(neighbour features / √(deg_i × deg_j)) for each neighbour j.

Node A: (1/√(2×2))×[1,0] + (1/√(2×4))×[0,1] = [0.5, 0] + [0, 0.354] = [0.5, 0.354]
Node B: (1/√(4×2))×[1,0] + (1/√(4×4))×[0,1] + (1/√(4×2))×[1,1] + (1/√(4×2))×[0,0] = [0.354, 0] + [0, 0.25] + [0.354, 0.354] + [0, 0] = [0.708, 0.604]

Step 4: Multiply by weight matrix W and apply activation (ReLU).

The manual computation reveals: B gets the richest representation because it has the most neighbours. A and C/D get information from B but less from each other (they're 2 hops apart).

**Why this works:**
Doing it by hand shows that GCN is literally a normalised neighbourhood average followed by a linear transformation. There's nothing mysterious — it's weighted averaging with learnable weights. The observation about B getting the richest representation motivates discussions about over-smoothing and degree bias.

**Common misconception to avoid:**
Don't forget the self-loop. Without it, a node's own features are ignored — it only sees its neighbours. The self-loop ensures the node keeps its own information while incorporating neighbourhood information. This is critical and easy to forget.

---

### Feynman Q3: "Your 2-layer GCN gets 85% accuracy. Your 6-layer GCN gets 72%. Explain."

**Model Answer:**
"Over-smoothing. Each GCN layer averages a node's representation with its neighbours'. After 2 layers, each node's representation incorporates its 2-hop neighbourhood — local enough to preserve distinctive features. After 6 layers, each node incorporates its 6-hop neighbourhood — in most graphs, that's nearly the entire graph. All nodes now have similar representations because they've averaged over similar (overlapping) neighbourhoods.

It's like asking 100 people for their opinion, then averaging. One person's average is similar to another's because they're averaging over the same population. The individual signal is lost in the aggregate.

Evidence: plot the cosine similarity between all node representations at each layer. Layer 1: low similarity (nodes are distinctive). Layer 6: high similarity (nodes are nearly identical). The optimal depth is where the accuracy peaks — typically 2-3 layers for most graphs.

Fixes: residual connections (skip connections that preserve original features), JKNet (concatenate representations from ALL layers), or dropout/DropEdge (randomly remove edges during training to slow smoothing)."

**Why this works:**
The opinion-averaging analogy makes over-smoothing intuitive — averaging over everyone gives the same result for everyone. The cosine similarity evidence is a concrete diagnostic. The fixes (residual, JKNet, DropEdge) are the actual solutions used in practice. The "optimal depth" framing gives a practical design principle.

**Common misconception to avoid:**
Don't think more layers = more power. In CNNs, depth generally helps (with residual connections). In GNNs, depth hurts after 2-3 layers because the graph is small enough that deep networks average over the entire graph. GNNs are NOT CNNs with irregular grids — they have a fundamentally different depth-performance relationship.

---

## NB-C05 — GNN Variants

### Feynman Q1: "Explain GCN vs GAT using a classroom"

**Model Answer:**
"In a classroom discussion, GCN is a teacher who says 'everyone gets equal speaking time.' Whether you're the class genius or sleeping in the back, your contribution to the group summary is weighted equally (just normalised by how many people are in the discussion).

GAT is a teacher who says 'I'll listen to everyone, but I'll pay MORE attention to the students whose points are relevant to the current topic.' The attention mechanism LEARNS who to listen to — for a maths question, the maths whiz gets more weight; for a history question, the history buff gets more weight. The weights change depending on the query.

The result: GCN gives you the average opinion of the class (good for general consensus). GAT gives you a weighted opinion where domain experts count more (good when some neighbours are more relevant than others)."

**Why this works:**
The equal-time vs attention-weighted distinction is exactly the GCN-GAT difference. The query-dependent attention (maths question vs history question) captures that attention weights change based on the current node's features — not static importance. This is the key feature of attention mechanisms.

**Common misconception to avoid:**
Don't say GAT "ignores" low-attention neighbours. It doesn't — it WEIGHTS them lower. Every neighbour contributes, just not equally. The attention scores are a soft weighting, not a hard filter.

---

### Feynman Q2: "Given a task description, select the appropriate GNN variant and justify"

**Model Answer:**
Task: "Classify military units by operational readiness based on their equipment holdings and personnel qualifications. The unit graph has 50K nodes, many different equipment types, and some equipment matters much more for readiness than others."

Selection: **GAT (Graph Attention Network)**

Justification:
1. **Heterogeneous importance**: a unit's main battle tank matters more for combat readiness than its office furniture. Attention learns these importance weights from data — critical equipment gets higher attention.
2. **Scale**: 50K nodes is medium-sized. GraphSAGE would be better at 500K+, but GAT handles 50K fine.
3. **Not graph classification**: we're classifying NODES (individual units), not entire graphs. So GIN's graph-level power isn't needed.
4. **Not just structure**: the FEATURES (equipment types, personnel qualifications) carry critical information. GCN would ignore feature-dependent importance; GAT captures it.

I would NOT use: GCN (equal weighting of all equipment is wrong), GIN (overkill, designed for graph-level isomorphism testing), or GraphSAGE (no scale benefit at 50K nodes and loses the attention mechanism).

**Why this works:**
It systematically evaluates each variant against the task requirements and eliminates alternatives with specific reasoning. The equipment importance argument for GAT is compelling and domain-specific. The "NOT use" section prevents the common error of picking a method without considering alternatives.

**Common misconception to avoid:**
Don't pick the newest/most complex variant by default. GCN is often sufficient and more stable to train. Choose complexity only when simpler methods provably fail — attention when importance varies, SAGE when scale demands sampling, GIN when graph-level discrimination matters.

---

### Feynman Q3: "You're classifying military units by capability based on equipment and personnel graphs. Which GNN variant and why?"

**Model Answer:**
"GraphSAGE with mean aggregator, with a strong case for GAT if interpretability matters.

GraphSAGE because: (1) the graph likely has variable node degrees (some units have 200 equipment items, some have 20) — SAGE's sampling handles this gracefully, (2) we probably need inductive capability (classify NEW units not seen during training), and SAGE generalises to unseen nodes.

GAT if: the CO asks 'WHY was this unit classified as limited readiness?' — attention weights show which equipment/personnel connections drove the classification.

NOT GIN: this is node-level classification, and GIN's advantage is graph-level isomorphism detection. NOT basic GCN: the degree variance (20 vs 200 items) would cause high-degree units to dominate the representation without proper normalisation.

Hybrid approach: use SAGE for the base model, then add a GAT attention head for the final layer to get interpretable importance weights. Best of both worlds."

**Why this works:**
It considers practical factors (variable degree, inductive needs, interpretability) beyond just accuracy. The hybrid recommendation shows sophistication. The connection to the CO's question makes the interpretability consideration operational, not academic.

---

## NB-C06 — Link Prediction with GNNs

### Feynman Q1: "Explain link prediction to a matchmaker"

**Model Answer:**
"You look at two people's social circles, interests, backgrounds, and mutual friends. You assess: 'these two would get along.' That's link prediction — using everything you know about two entities (their features, their connections, the overall network structure) to predict whether a connection SHOULD exist.

The GNN version: each person gets a 'profile vector' that summarises their network position and features. The matchmaker's 'gut feeling' is replaced by a mathematical score — dot product, or a learned function — on the two profile vectors. High score = likely connection.

The training data is your track record: successful matches (real edges) and failed introductions (non-edges). You learn what patterns predict successful connections."

**Why this works:**
Matchmaking is a perfect real-world link prediction task. The progression from intuition ("gut feeling") to computation (dot product) shows what the model formalises. The training data framing (successful matches vs failed introductions) maps to positive and negative edges.

**Common misconception to avoid:**
Don't assume link prediction only works for social networks. It predicts ANY missing edge: patient→facility, drug→target, person→skill. The "matchmaker" is domain-agnostic — it just needs a graph with edges to learn from.

---

### Feynman Q2: "Compute dot-product scores for 5 node pairs by hand"

**Model Answer:**
Embeddings: A=[1,2,3], B=[3,2,1], C=[1,1,1], D=[0,0,0], E=[2,2,2]

Dot product scores:
- (A,B): 1×3 + 2×2 + 3×1 = 3+4+3 = **10**
- (A,C): 1×1 + 2×1 + 3×1 = 1+2+3 = **6**
- (A,D): 1×0 + 2×0 + 3×0 = **0**
- (B,C): 3×1 + 2×1 + 1×1 = **6**
- (C,E): 1×2 + 1×2 + 1×2 = **6**

Ranking: (A,B)=10 > (A,C)=(B,C)=(C,E)=6 > (A,D)=0

A-B is predicted as the most likely edge. A-D is predicted as the least likely. Note: D=[0,0,0] has zero dot product with everything — a node with a zero embedding is effectively invisible to the link predictor. This is a pathological case that indicates D wasn't well-trained.

**Why this works:**
Manual computation shows that dot product literally measures "how much do these vectors point in the same direction?" The zero-vector pathological case (D is invisible) is a real failure mode that catches poorly trained embeddings. The tied scores show that dot product has limited discrimination — motivating more complex decoders (bilinear, MLP).

**Common misconception to avoid:**
Don't interpret dot product scores as probabilities. Score 10 doesn't mean "10x more likely than score 1." To get probabilities, apply sigmoid: σ(10) ≈ 1.0, σ(0) = 0.5. The raw score is a logit, not a probability.

---

### Feynman Q3: "Your model predicts high probability for an edge between a patient and a facility that can't treat their injury. What's gone wrong?"

**Model Answer:**
"The model has learned a STRUCTURAL pattern (patients connect to nearby facilities) without the SEMANTIC constraint (the facility must have matching capability). Three specific failures:

1. **Missing type constraints**: the model treats all patient→facility edges equally. It doesn't know that a GSW patient needs surgical capability while a fracture patient needs orthopaedic capability. The link predictor learned 'patients go to facilities' but not 'patients go to CAPABLE facilities.'

2. **Embedding collapse for facilities**: if all facilities have similar embeddings (because they connect to similar types of patients), the model can't distinguish between them. Facility-specific capabilities aren't reflected in the embedding.

3. **Training data bias**: if most training examples are patients correctly matched to capable facilities, the model learns 'patients go to facilities' without learning the exceptions. The negative examples (patients NOT going to incapable facilities) may not emphasise the capability mismatch.

Fixes: add capability matching as a hard constraint in the decoder (score = embedding_similarity × capability_match), use heterogeneous GNNs (R-GCN) that learn different relationship patterns for different facility types, or add capability features to the facility node features."

**Why this works:**
It identifies the root cause: structural pattern without semantic constraint. The three failures (missing types, embedding collapse, training bias) are distinct and each has a different fix. The hard constraint fix (multiply by capability match) is practical and deployable immediately.

**Common misconception to avoid:**
Don't blame this on "the model isn't powerful enough." The model perfectly learned the structural pattern it was shown. The problem is that the TASK requires semantic information that wasn't in the training signal. More capacity won't fix missing information.

---

## NB-C07 — Node & Graph Classification

### Feynman Q1: "Explain graph readout using a book review"

**Model Answer:**
"You read a 300-page book. Each page (node) has content. The readout is your one-paragraph review that captures the essence of the whole book. Mean readout averages all pages — gives you the 'average mood' of the book. Sum readout adds all pages — if a book has more pages of action than romance, the sum reflects that imbalance. Max readout picks the most extreme page — the climax scene defines the book.

Each loses something: mean loses intensity (a book with 5 amazing and 295 boring pages averages to mediocre). Sum is sensitive to book length (a 600-page mediocre book outscores a 100-page masterpiece). Max ignores everything except the peak. There's no perfect readout — you choose based on what matters for the downstream task."

**Why this works:**
The book review is universally relatable. The mean/sum/max distinction maps to real trade-offs readers make: average quality vs total impact vs peak moment. The "loses something" analysis prevents blind default to any single method.

**Common misconception to avoid:**
Don't default to mean pooling without thinking. For tasks where graph SIZE carries information (a 50-node event subgraph is more complex than a 5-node one), sum pooling is better. Mean pooling normalises away size information.

---

### Feynman Q2: "Manually compute mean and sum readout for a 5-node graph with 3D embeddings"

**Model Answer:**
Node embeddings after GNN: A=[1,2,3], B=[4,5,6], C=[7,8,9], D=[10,11,12], E=[13,14,15]

Mean readout: [(1+4+7+10+13)/5, (2+5+8+11+14)/5, (3+6+9+12+15)/5] = **[7, 8, 9]**
Sum readout: [1+4+7+10+13, 2+5+8+11+14, 3+6+9+12+15] = **[35, 40, 45]**

Notice: mean readout = sum readout / 5. They're proportional here because all node embeddings are evenly spaced. In practice, they diverge when embeddings are irregularly distributed.

Key observation: if I have a SECOND graph with the same 5 embeddings PLUS a 6th node F=[7,8,9] (equal to the first graph's mean), the mean readout stays [7, 8, 9] but the sum readout becomes [42, 48, 54]. Mean says the graphs are identical; sum says the second is "bigger." Which is right depends on whether graph size is informative.

**Why this works:**
The second graph comparison is the insight that distinguishes mean from sum. It forces the student to decide: does adding a node that matches the average change the graph's identity? For "is this event critical?" — probably yes (more entities involved). For "what type of event is this?" — probably no. The readout choice encodes your assumption about size.

---

### Feynman Q3: "Mean pooling treats a 5-node critical event the same as a 50-node one. Is that a problem?"

**Model Answer:**
"Yes, for CASEVAC event classification, this is a serious problem. A 50-node event subgraph involving 20 casualties, 10 responders, 15 pieces of equipment, and 5 facilities is fundamentally different from a 5-node event with 2 casualties and 3 responders — even if the average node embedding is similar.

Mean pooling normalises away the SCALE of the event. In military medical contexts, scale IS information — a 50-node event is a MASCAL, a 5-node event is routine. The classification should distinguish these.

Solution: use sum pooling (scale-sensitive) or concatenate mean AND sum AND max readouts to give the classifier all three signals. Or add graph-level features explicitly: node count, edge count, diameter. These capture scale without relying on the readout to preserve it.

Exception: if you're classifying event TYPE (ambush vs IED vs contact) and type is independent of scale, mean pooling is fine — a 2-casualty IED and a 20-casualty IED are both IEDs."

**Why this works:**
It distinguishes between tasks where scale matters (severity classification) and where it doesn't (type classification). The MASCAL example is operationally grounded. The concatenation solution is the standard practice. The exception prevents over-applying the principle.

---

## NB-C08 — Heterogeneous Graph Learning

### Feynman Q1: "Explain R-GCN using a multilingual translator"

**Model Answer:**
"Imagine you're translating a message that's written in 5 different languages (English, French, Arabic, Pashto, Dari). You wouldn't use the same translation rules for all 5 — each language has its own grammar, vocabulary, and structure. R-GCN does the same for relation types: 'commands,' 'treatedAt,' 'locatedIn,' and 'suppliedBy' are different 'languages,' each needing its own weight matrix to transform the message correctly.

A standard GCN uses one translation rule for all languages — it works if everyone speaks English, but fails in a multilingual environment. R-GCN uses relation-specific weight matrices, like having a specialised translator for each language."

**Why this works:**
The multilingual metaphor captures R-GCN's core innovation: relation-type-specific transformations. The failure case (one translator for all languages) explains why vanilla GCN fails on heterogeneous graphs. The military context (five languages) makes it concrete.

**Common misconception to avoid:**
Don't say R-GCN has separate MODELS for each relation. It has separate WEIGHT MATRICES within a single model — shared across the graph but specialised per relation. The entity embeddings are still shared; only the transformation differs.

---

### Feynman Q2: "List all meta-paths of length 3 in the CASEVAC KG schema"

**Model Answer:**
From R01 schema (Patient, Facility, Transport, Personnel, Supply):

1. Patient → treatedAt → Facility → hasCapability → Capability
2. Patient → evacuatedBy → Transport → assignedTo → Personnel
3. Patient → treatedBy → Personnel → assignedTo → Facility
4. Facility → suppliedBy → Supply → locatedAt → Facility (different facility)
5. Personnel → assignedTo → Facility → hasCapability → Capability
6. Transport → locatedAt → Facility → treatedAt ← Patient (reverse edge)
7. Patient → hasInjury → Injury → requires → Capability

Each meta-path captures different semantics: (1) connects patients to facility capabilities, (2) connects patients to evacuation crews, (3) connects patients to their medic's facility, (7) connects patient injuries to required capabilities.

**Why this works:**
Enumerating meta-paths forces understanding of the schema's relational structure. Each path answers a different operational question. The reverse edge in (6) shows that meta-paths can traverse edges in both directions. The semantic interpretation shows that meta-paths aren't just structural — they encode MEANING.

**Common misconception to avoid:**
Not all meta-paths are equally useful. Patient→treatedAt→Facility→locatedAt→Location is semantically clear. Patient→treatedBy→Personnel→assignedTo→Facility→suppliedBy→Supply is length 5 and increasingly diluted. Longer meta-paths are usually less informative. Focus on length 2-3.

---

### Feynman Q3: "Your R-GCN has 15 relation types and struggles to train. What regularisation do you apply?"

**Model Answer:**
"15 relation types means 15 separate weight matrices, each of size d×d. If d=128, that's 15 × 128 × 128 = 245,760 parameters JUST for the relation transforms — and that's per layer. With scarce training data, each relation-specific matrix is estimated from few examples.

Two standard regularisations:

1. **Basis decomposition**: instead of 15 independent matrices, express each as a linear combination of B shared basis matrices: W_r = Σ a_rb × V_b. If B=3, you have 3 basis matrices (3 × 128 × 128 = 49,152) plus 15 × 3 = 45 mixing coefficients. Total: 49,197 parameters instead of 245,760. 5x reduction.

2. **Block-diagonal decomposition**: each W_r is a block-diagonal matrix with smaller blocks. This assumes relations transform independent subspaces of the embedding. Reduces parameters by the number of blocks.

Additionally: weight regularisation (L2 on relation matrices), dropout on messages (randomly zero some messages during training), and edge dropout (randomly remove some edges per training step).

Start with basis decomposition, B = number_of_relations / 3. If still overfitting, add dropout. If still overfitting, reduce embedding dimension."

**Why this works:**
It quantifies the parameter explosion (245K per layer) and provides two principled solutions with concrete parameter counts. The B = R/3 heuristic is practical. The escalation strategy (basis → dropout → reduce d) gives a systematic debugging approach.

**Common misconception to avoid:**
Don't just add dropout without reducing the parameter count. The fundamental problem is too many parameters for the data — dropout helps but doesn't fix the structural issue. Basis decomposition addresses the root cause.

---

## NB-C09 — Explainability on Graphs

### Feynman Q1: "Explain GNNExplainer using 'process of elimination'"

**Model Answer:**
"The GNN predicts 'evacuate to Facility B.' GNNExplainer asks: what's the MINIMUM information needed to maintain that prediction? It starts with the full graph and progressively masks out nodes and edges. If removing an edge doesn't change the prediction — it wasn't important. If removing an edge FLIPS the prediction — it's critical.

The result is a subgraph: the smallest set of nodes and edges that still produces the same prediction. Everything else is noise. It's Sherlock Holmes: 'When you have eliminated the impossible, whatever remains, however improbable, must be the truth.' GNNExplainer eliminates the irrelevant."

**Why this works:**
Process of elimination is intuitive. The progressive masking description is accurate. The "minimum information" framing captures GNNExplainer's optimisation objective (maximise prediction confidence while minimising subgraph size). The Sherlock Holmes quote is memorable and precise.

**Common misconception to avoid:**
Don't say GNNExplainer finds what the model "looks at." It finds what the model NEEDS. A model might "look at" many nodes during the forward pass but only NEED a small subset for a specific prediction. The explanation is the minimal sufficient subgraph, not the receptive field.

---

### Feynman Q2: "Given a prediction and its explanation subgraph, verify the explanation makes domain sense"

**Model Answer:**
Prediction: "Patient Cpl Jones (GSW right arm, T2) should be evacuated to Role 2 Facility Alpha."

Explanation subgraph highlighted by GNNExplainer:
- Cpl_Jones → hasInjury → GSW_Right_Arm
- GSW_Right_Arm → requires → SurgicalCapability
- Facility_Alpha → hasCapability → SurgicalCapability
- Facility_Alpha → within → 30km_radius
- Facility_Alpha → hasCapacity → available_beds

Domain verification: this explanation MAKES SENSE. The chain is: patient has injury → injury requires surgery → this facility has surgery → it's close enough → it has space. Each link in the chain is operationally justified. A medic would make the same reasoning.

Red flag to watch for: if the explanation included (Facility_Alpha → colour → blue) — irrelevant. Or if it included (Cpl_Jones → rank → Corporal) — rank shouldn't affect evacuation unless it's a VIP scenario. Irrelevant features in the explanation indicate the model learned spurious correlations.

**Why this works:**
Domain verification is the ultimate test of explanation quality. A correct prediction with an wrong explanation (right answer, wrong reasoning) is dangerous — it will fail on novel cases where the spurious correlation doesn't hold. The red flag examples teach what to look for.

**Common misconception to avoid:**
Don't assume a correct prediction means a correct explanation. Models can arrive at right answers through wrong reasoning (Clever Hans effect). Explanation verification catches this.

---

### Feynman Q3: "Your explanation says the patient's age was the most important feature for facility selection. Is that a good or bad explanation?"

**Model Answer:**
"Bad, almost certainly. Facility selection should be driven by injury type, required capabilities, distance, and capacity — not age. If the model uses age as the top feature, it's likely learned a spurious correlation: perhaps in the training data, older patients happened to go to better-equipped facilities (because they had more complex injuries), so the model learned 'old → Role 3' instead of 'complex injury → Role 3.'

This is a Clever Hans situation — the model is using a proxy (age) for the real decision factor (injury complexity). It will fail when a young patient has a complex injury or an old patient has a simple one.

Action: (1) check if age correlates with injury severity in the training data — if so, the correlation is real but the model has learned the PROXY, not the CAUSE, (2) retrain with age removed or decorrelated from injury severity, (3) add injury-capability matching as an explicit feature, (4) re-check explanation — surgical capability should now dominate.

Exception: paediatric patients DO require age-specific facilities (paediatric surgical capability). If the model learned this for patients under 16, the age explanation might be partially correct — but it should be 'patient is paediatric' (binary), not 'patient age is 67' (continuous)."

**Why this works:**
It correctly identifies the spurious correlation and the Clever Hans problem. The training data investigation (does age correlate with severity?) is the right diagnostic step. The paediatric exception shows nuanced thinking — age CAN matter, but only in a specific, categorical way, not as a continuous predictor for all patients.

**Common misconception to avoid:**
Don't dismiss age as ALWAYS irrelevant. The key question is: is age important because of a CAUSAL mechanism (paediatric care requirements) or a CORRELATIONAL artifact (older patients happen to have worse injuries in the dataset)? Explanations should reflect causal relationships, not statistical artifacts.

---

## NB-C10 — Temporal Graph Networks

### Feynman Q1: "Explain TGN memory using a diary analogy"

**Model Answer:**
"Each node keeps a diary. After every interaction (an edge event), the node writes a diary entry: 'At 0930, I was connected to Node B, and the context was [features].' The diary IS the memory — a vector that's updated after each event.

When the node needs to make a decision (prediction), it reads its diary to remember what happened to it and WHEN. A node with a recent diary entry about a high-severity interaction will behave differently from one whose last entry was a routine event 3 days ago.

The diary is NOT a complete transcript — it's a compressed summary (fixed-size vector) that gets updated (overwritten with a blend of old and new). Recent entries influence the summary more than old ones, like your memory of yesterday is sharper than your memory of last month."

**Why this works:**
The diary analogy captures: (1) per-node state (each node has its own diary), (2) event-driven updates (diary entries written after interactions), (3) temporal decay (recent entries more influential), (4) fixed-size compression (diary is a summary, not a transcript). All four are core TGN properties.

**Common misconception to avoid:**
Don't say TGN "remembers everything." The memory is a fixed-size vector — it compresses, it doesn't store. Old information is gradually overwritten. The memory has a finite capacity and an implicit forgetting curve.

---

### Feynman Q2: "Trace through one event in TGN — message generation, memory update, embedding computation"

**Model Answer:**
Event: at T=100, Patient_A (memory m_A) is connected to Facility_B (memory m_B) via edge type "evacuatedTo" with features [severity=high, transport=helicopter].

Step 1 — Message generation: For Patient_A: msg_A = MLP([m_A || m_B || edge_features || Δt_A]) where Δt_A is time since A's last interaction. Similarly for Facility_B. The message captures: who I am (my memory), who I interacted with (their memory), the nature of the interaction (edge features), and how long since my last interaction (temporal gap).

Step 2 — Memory update: m_A_new = GRU(m_A_old, msg_A). The GRU blends old memory with the new message — like updating a running estimate. Facility_B's memory updates similarly.

Step 3 — Embedding computation: When we need a prediction at time T=105, the embedding for Patient_A is: z_A = MLP([m_A_new || time_encoding(T=105 - T_last_A)]). The temporal encoding captures how stale the memory is — a fresh memory is more reliable than an old one.

Key: memory updates are EVENT-DRIVEN (only happen when edges appear), but embeddings can be computed at ANY time (using the most recent memory plus time encoding).

**Why this works:**
The step-by-step trace makes the architecture concrete. The distinction between event-driven memory updates and on-demand embedding computation is TGN's key design insight. The GRU choice (update gate blending old and new) shows WHY memory selectively retains information.

**Common misconception to avoid:**
Don't confuse memory and embedding. Memory is stored persistently and updated at events. Embedding is computed on-demand from memory plus temporal context. A node has one memory but can have different embeddings at different query times (because the temporal encoding changes).

---

### Feynman Q3: "Your TGN is great at predicting 5 minutes ahead but terrible at 2 hours. What's happening?"

**Model Answer:**
"The model's memory decays too quickly — its 'diary entries' become stale. Three specific mechanisms:

1. **Distribution shift**: the graph at T+5min looks similar to T (same patients, mostly same state). At T+2hrs, new patients have arrived, some have been evacuated, facility states have changed. The model was trained on short-horizon patterns that don't generalise to longer horizons.

2. **Memory staleness**: if a node hasn't interacted in 2 hours, its memory reflects its state 2 hours ago. The time encoding says 'this memory is old' but doesn't predict how the node's state has CHANGED. The model has no mechanism for modelling UNOBSERVED evolution.

3. **Compounding errors**: for multi-step prediction, each step's error feeds into the next. At 5 minutes, there's 1 step of error. At 2 hours, errors have compounded through many steps.

Fixes: (1) train with a mix of short and long horizons (not just next-event prediction), (2) add a temporal decay function that explicitly models state evolution during unobserved periods, (3) use periodic 'heartbeat' events that update memory even without interactions (like regular status reports in a military system)."

**Why this works:**
Three distinct mechanisms rather than a vague "it's harder." Distribution shift, memory staleness, and error compounding are each addressable independently. The "heartbeat" fix connects to military doctrine (regular status reports) — showing that domain knowledge can fix model limitations.

**Common misconception to avoid:**
Don't say "train on longer horizons" as the sole fix. If the model architecture can't represent long-range dependencies (because memory decays), more training data won't help. The architecture needs to accommodate long gaps — that's a design change, not a training change.
