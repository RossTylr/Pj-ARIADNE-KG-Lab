# Phase 1 — Foundations: Feynman Answers & Explainers

> Model answers for every Feynman Debrief component across NB-A01 → NB-A10
> Each answer includes: the plain-language response, WHY that framing works, and common misconceptions to avoid

---

## NB-A01 — The Graph as Mental Model

### Feynman Q1: "Explain to a 10-year-old why a graph is better than a spreadsheet for understanding who knows who"

**Model Answer:**
"Imagine you have a class of 30 kids. In a spreadsheet, you'd have a row for each kid and columns for their friends — but some kids have 2 friends and some have 15, so most cells are empty. And if you want to know 'can Amy reach Tom through friends of friends?', you'd have to look back and forth between rows over and over. In a graph, you draw a dot for each kid and a line between friends. You can literally SEE the groups, the popular kids, and the loners. To find if Amy can reach Tom, you just follow the lines."

**Why this works:**
The 10-year-old framing forces you to strip away jargon (adjacency, traversal, sparsity) and focus on the core insight: graphs make RELATIONSHIPS visible and navigable. The spreadsheet comparison grounds it in something familiar. The "follow the lines" phrase captures traversal without naming it. If you can't explain it this simply, you're probably relying on memorised definitions rather than genuine understanding.

**Common misconception to avoid:**
Don't say "graphs are always better than tables." They're not. If you just need to look up one person's attributes, a table is faster. Graphs win when the RELATIONSHIPS are the thing you're querying.

---

### Feynman Q2: "Given a CSV of email exchanges, sketch the graph on paper before coding it"

**Model Answer:**
Start by identifying unique senders and receivers — those are your nodes. Each row in the CSV is an edge (sender → receiver). If the same pair appears multiple times, that's a weighted edge (count the occurrences). Draw the nodes as dots, draw arrows between them. Immediately you'll notice: some nodes have many arrows (high degree), some pairs communicate both ways (bidirectional), and some nodes are isolates (they only sent OR received, never both).

**Why this works:**
Sketching before coding builds spatial intuition. You'll notice structural properties (hubs, clusters, direction) that you'd miss staring at code output. It also forces you to make representation decisions (directed? weighted? multi-edge?) before you're locked into a NetworkX data structure.

**Common misconception to avoid:**
Don't make every CSV row a separate edge if the same pair appears multiple times. Decide up front: multi-edge graph, or weighted single edge? This is a design decision, not a default.

---

### Feynman Q3: "What real-world thing in your job would be better as a graph than a table?"

**Model Answer (military medical context):**
"The chain of evacuation. A table of patients and a table of facilities tells you WHAT exists. But the CASEVAC decision depends on: which facility can treat this injury AND is reachable within the golden hour AND has capacity AND has the right blood products. That's a traversal through relationships — patient needs → facility capabilities → transport routes → time constraints. As a graph, you query: 'from this casualty point, which facilities are reachable in <60 minutes with surgical capability?' In a table, that's a multi-join nightmare that breaks when you add helicopter routes."

**Why this works:**
Using your own domain makes the answer authentic and testable. The CASEVAC example hits all the reasons graphs beat tables: multi-hop reasoning, heterogeneous relationships, constraint-based traversal. The "multi-join nightmare" phrase connects back to Section 3's SQL comparison.

**Common misconception to avoid:**
Don't pick a trivially simple example ("my org chart"). Pick something where the RELATIONSHIPS carry information and where multi-hop queries matter. Org charts are technically graphs but don't demonstrate WHY you'd use graph algorithms.

---

## NB-A02 — Traversal & Pathfinding

### Feynman Q1: "You're briefing a Colonel who needs to understand why the convoy should take Route B not Route A. Explain Dijkstra without using the word 'algorithm'."

**Model Answer:**
"Sir, we evaluated every possible route from FOB Bastion to the resupply point. Starting from our location, we checked every road segment, always extending the route that has the lowest TOTAL travel time so far — not just the next shortest segment. Route A has a fast first leg but hits a bottleneck at the bridge. Route B looks slower initially but has consistent road quality throughout. When you add up the total travel time considering all segments, Route B is 23 minutes faster. We checked — there's no shortcut that beats it."

**Why this works:**
The Colonel doesn't need to know about priority queues. They need to know: (1) you checked all options, (2) you optimised for total time not local speed, (3) the result is provably optimal. The "always extending the lowest total" phrasing IS Dijkstra without the label. The bridge bottleneck illustrates why greedy local choices fail.

**Common misconception to avoid:**
Don't say "we found the shortest path." Dijkstra finds the lowest-COST path. If costs are distances, that's shortest. If costs are travel times, it's fastest. If costs are risk scores, it's safest. The Colonel cares about the cost metric, not the algorithm name.

---

### Feynman Q2: "Draw a 10-node weighted graph, run Dijkstra by hand"

**Model Answer:**
Draw 10 nodes in a rough circle. Add 15-20 edges with random weights (3, 7, 2, 11, etc.). Pick a source node. Create a table: | Node | Shortest Known Distance | Previous Node | Visited? |. Start: source = 0, all others = ∞. Visit source. Update all neighbours. Mark source as visited. Find the unvisited node with the smallest distance. Visit it. Update its neighbours (only if source→current→neighbour is shorter than current best for neighbour). Repeat until all visited or target reached.

The key moment is when you update a distance: "I previously thought D was 14 away, but going through C it's only 11. Update." That update IS the algorithm.

**Why this works:**
Running by hand reveals the mechanics that code hides: the priority queue is just "pick the smallest unvisited distance," the relaxation step is "compare and maybe update." Most people who can implement Dijkstra in code can't trace it by hand, which means they've memorised, not understood.

**Common misconception to avoid:**
Don't visit the nearest UNVISITED node by edge weight. Visit the unvisited node with the smallest TOTAL distance from source. This is the single most common Dijkstra error.

---

### Feynman Q3: "When would DFS give you a better answer than BFS for a military planning problem?"

**Model Answer:**
"When you need to check if a plan is FEASIBLE before optimising it. Example: can we establish a complete logistics chain from the port to the forward operating base? DFS explores one complete path first — if it reaches the FOB, you know a route exists. BFS would explore every location at distance 1, then distance 2, which is wasteful if you just need a yes/no feasibility check. DFS is also better for detecting circular dependencies — if your resupply plan has a loop (A supplies B, B supplies C, C supplies A), DFS finds cycles naturally."

**Why this works:**
It identifies the specific task properties that favour DFS: existence checks (not optimality), cycle detection, and deep exploration. It avoids the trap of saying DFS is "faster" (it's not necessarily — it just allocates effort differently). The logistics chain is concrete enough to visualise.

**Common misconception to avoid:**
Don't say "DFS when you don't care about shortest path." That's circular. Say WHY you don't care — feasibility checks, cycle detection, topological dependencies. That's the understanding.

---

## NB-A03 — Graph Metrics & Centrality

### Feynman Q1: "Explain betweenness centrality using a school playground analogy"

**Model Answer:**
"Imagine a school where kids can only pass notes to their direct friends. The kid with the highest betweenness centrality is the one whose hands the most notes pass through — not necessarily the most popular kid (that's degree centrality), but the one who sits between different friend groups. If that kid is absent, notes between the art kids and the football kids can't get through. They're the BRIDGE."

**Why this works:**
The note-passing analogy perfectly captures shortest-path routing through a network. The distinction from "popular kid" (degree centrality) directly addresses the most common confusion. The "absent" scenario illustrates why betweenness matters operationally — bridge removal disconnects groups. It's memorable because everyone has experienced being or knowing a social bridge.

**Common misconception to avoid:**
Don't conflate betweenness with degree. A node can have low degree (few connections) but high betweenness (the only connection between two clusters). That's the whole point — it measures POSITIONAL importance, not CONNECTION count.

---

### Feynman Q2: "Given a new graph, predict which centrality measure matters most before computing"

**Model Answer:**
Ask: what's the operational question?
- "Who has the most contacts?" → Degree centrality
- "Whose removal would disconnect the network?" → Betweenness centrality  
- "Who can reach everyone fastest?" → Closeness centrality
- "Who is connected to the most influential people?" → Eigenvector/PageRank

Then look at the graph structure:
- Highly clustered with clear bridges → betweenness will be most informative
- Star-like with a few hubs → degree centrality dominates
- Evenly connected mesh → closeness differentiates centre from periphery
- Multi-level hierarchy → eigenvector captures influence chains

**Why this works:**
It teaches question-first analysis instead of compute-everything-and-see. The operational question determines the metric, not the other way around. The structure-to-metric mapping builds intuition for skipping unnecessary computation.

**Common misconception to avoid:**
Don't compute all four centralities and pick the one that "looks right." Each centrality answers a DIFFERENT question. If you don't know which question you're asking, no metric will help.

---

### Feynman Q3: "Your CO asks 'who is the most important person in this network?' — which centrality do you report and why?"

**Model Answer:**
"It depends on what 'important' means to the CO, so I'd clarify before reporting. But if forced to pick ONE metric for a military comms network, I'd report betweenness centrality — because in an adversarial context, the most important person is the one whose removal does the most damage. That's the definition of a single point of failure. I'd show the CO the top 3 betweenness nodes and say: 'If the enemy takes out any of these three people, our comms degrade the most. We need redundancy plans for them.'"

**Why this works:**
It demonstrates the critical skill of translating a vague question ("most important") into a precise metric by considering the operational context. The adversarial framing (enemy targeting) is natural for a military audience and directly motivates betweenness over other centralities. The recommendation (redundancy plans) shows the metric leads to ACTION, not just a number.

**Common misconception to avoid:**
Don't present all four centralities and let the CO pick. That's abdicating your analytical responsibility. Your job is to recommend the RIGHT metric for the context and explain why.

---

## NB-A04 — Community Detection

### Feynman Q1: "Explain modularity to someone who understands percentages but not graph theory"

**Model Answer:**
"Imagine you divide people at a party into groups. Modularity measures how well your grouping captures the real social clusters. It compares two things: what percentage of friendships are WITHIN your groups, versus what percentage you'd EXPECT to be within groups if friendships were random. If your groups capture 65% of friendships, but random grouping would capture 40%, the modularity reflects that 25-percentage-point improvement. A modularity near 0 means your grouping is no better than random. Above 0.3 means you've found real structure."

**Why this works:**
The "percentage above random expectation" framing is the actual definition of modularity, just without the maths. The party metaphor makes it concrete. The 0.3 threshold gives a practical decision rule. Critically, it emphasises the COMPARISON to random — this is what most people miss about modularity.

**Common misconception to avoid:**
Don't say "modularity measures how many edges are inside communities." That's only half the formula. The random expectation term is what makes modularity meaningful — without it, you'd just put everyone in one big community and get maximum internal edges.

---

### Feynman Q2: "Sketch a graph where Louvain would fail without resolution tuning"

**Model Answer:**
Draw a large community of 50 nodes and embed two small, tightly connected communities of 5 nodes each within or adjacent to it. The two small communities are more densely connected internally than to the large community, but Louvain at default resolution will merge them into the large community because the modularity gain from separating them is smaller than the resolution limit allows.

This is the "resolution limit" problem: Louvain (and any modularity-based method) can't detect communities smaller than √(2E) where E is total edges. With 50+5+5 nodes, the small communities fall below this threshold.

**Why this works:**
Drawing it forces you to understand the resolution limit concretely, not just as a theorem. You can visually verify that the small communities are "real" (denser internally) but mathematically invisible to default Louvain. The fix (increase resolution parameter in Leiden) becomes obvious once you see the problem.

**Common misconception to avoid:**
Don't think the resolution limit means Louvain is "bad." It means ALL modularity-based methods have a structural blind spot. The fix isn't switching algorithms — it's tuning the resolution parameter or using hierarchical methods.

---

### Feynman Q3: "You've detected 6 communities in a patient transfer network. How do you validate they're clinically meaningful?"

**Model Answer:**
Three validation approaches:

1. **Internal validation**: Check if communities have higher internal edge density than expected by chance. Compare modularity against 100 random rewirings of the same network. If your modularity is in the top 5% of the null distribution, the structure is statistically significant.

2. **External validation**: Map communities to known clinical attributes — do they correspond to hospital departments, geographic regions, or patient diagnosis groups? If Community 3 is predominantly cardiac patients being transferred between cardiac-capable facilities, that's clinically meaningful. If Community 3 is a random mix of ortho, cardiac, and paediatric patients, it's probably an artifact of geography, not clinical practice.

3. **Stability validation**: Re-run community detection 50 times (for non-deterministic methods like label propagation). If the same 6 communities emerge consistently, they're robust. If you get 4 communities half the time and 8 the other half, the structure is unstable.

**Why this works:**
It distinguishes three fundamentally different types of validation: statistical (is this real?), semantic (does this make sense?), and stability (is this reproducible?). Most people only do one. All three together give you confidence. The cardiac example shows what "clinically meaningful" looks like in practice.

**Common misconception to avoid:**
Don't assume communities are meaningful just because an algorithm found them. Louvain will find communities in a completely random graph. Always validate.

---

## NB-A05 — Bipartite & Multipartite Graphs

### Feynman Q1: "Explain projection using a Venn diagram analogy — what's gained, what's lost"

**Model Answer:**
"Imagine two sets: patients and hospitals. The bipartite graph shows which patient went to which hospital — clean, complete, no information lost. Now project onto the patient side: two patients are connected if they share a hospital. You've gained a 'patient similarity' network you didn't have before — you can now find clusters of patients who use the same facilities. But you've lost the HOW: two patients sharing 1 hospital look identical to two patients sharing 5 hospitals (unless you weight the edges). And you've lost the hospitals entirely — you can't recover which specific hospital they shared from the projection alone."

**Why this works:**
The gain/loss framing makes projection feel like a trade-off (which it is), not a free transformation. The 1-vs-5 hospital example makes the information loss visceral. The "you can't recover" statement emphasises irreversibility — projection is lossy compression.

**Common misconception to avoid:**
Don't treat projection as lossless. It fundamentally discards one mode of the bipartite graph. If you weight the edges by shared connections, you reduce the loss but don't eliminate it — two patients sharing hospitals A and B looks identical to two patients sharing hospitals C and D.

---

### Feynman Q2: "Given a CSV of soldiers and their qualifications, sketch the bipartite graph and both projections"

**Model Answer:**
Left column: soldier names. Right column: qualifications (TCCC, Team Medic, Combat Lifesaver, etc.). Draw edges from each soldier to their qualifications.

Soldier projection: connect soldiers who share at least one qualification. Weight = number of shared qualifications. This tells you which soldiers could substitute for each other.

Qualification projection: connect qualifications that are held by at least one common soldier. Weight = number of soldiers with both. This tells you which qualifications tend to co-occur — e.g., if everyone with Team Medic also has TCCC, those qualifications are strongly linked.

**Why this works:**
Both projections answer DIFFERENT questions from the same data. The soldier projection is about personnel interchangeability. The qualification projection is about training pathways. Neither is "better" — they answer different questions. Sketching both builds the intuition that a single bipartite graph contains multiple analytical perspectives.

**Common misconception to avoid:**
Don't project to one side and forget the other exists. Both projections contain useful, different information. And don't forget: the original bipartite graph contains MORE information than either projection.

---

### Feynman Q3: "When would you NOT project a bipartite graph?"

**Model Answer:**
When the bipartite structure IS the information you need. Three specific cases:

1. **Matching problems**: assigning patients to facilities optimally. Projection destroys the assignment structure — you need both sides.

2. **When the two modes have different semantics**: patient-hospital connections mean something different from patient-patient or hospital-hospital connections. Projecting collapses qualitatively different relationships into one.

3. **When the projected graph would be too dense**: if every patient shares at least one hospital (common in a small region), the patient projection is nearly complete — every patient connected to every other patient. That's uninformative. The bipartite structure was more useful.

**Why this works:**
It identifies three distinct failure modes of projection: destroying assignment structure, collapsing heterogeneous semantics, and producing degenerate density. Each is a genuine scenario where projection is harmful, not just suboptimal.

**Common misconception to avoid:**
Don't assume projection is always a preprocessing step. Sometimes the bipartite graph is the final analytical object. Projection is a tool, not a requirement.

---

## NB-A06 — Directed Acyclic Graphs

### Feynman Q1: "Explain topological sort using a recipe analogy — you can't frost the cake before baking it"

**Model Answer:**
"A recipe has an order. You can't frost the cake before baking it, and you can't bake it before mixing the batter. But you CAN preheat the oven while mixing — those are independent. A topological sort takes all the steps and finds A valid order where every prerequisite comes first. There might be multiple valid orders (preheat first, then mix? Or mix first, then preheat? Both work). But there's NEVER a valid order where frosting comes before baking."

**Why this works:**
The recipe analogy is perfect because: (1) everyone understands it, (2) it naturally has dependencies AND parallelism, (3) it demonstrates that multiple valid orderings exist. The "preheat while mixing" example captures independent tasks elegantly. The frosting-before-baking impossibility illustrates the constraint that topological sort enforces.

**Common misconception to avoid:**
Don't say topological sort finds THE order. It finds A valid order. There are typically many. Kahn's algorithm with different tie-breaking produces different valid sorts. This matters in project planning — you have scheduling FLEXIBILITY for independent tasks.

---

### Feynman Q2: "Given a list of 8 tasks with prerequisites, draw the DAG and find the critical path by hand"

**Model Answer:**
Example tasks: A(2), B(3), C(4), D(1), E(5), F(2), G(3), H(1) — number is duration.
Prerequisites: B→A, C→A, D→B, D→C, E→C, F→D, F→E, G→F, H→G.

Draw the DAG. Now find the critical path: for each node, compute earliest start time (max of predecessors' earliest finish). Earliest finish = earliest start + duration. Work forward from sources to sinks.

Critical path = the sequence of tasks where EVERY task has zero slack (no room to delay without delaying the project). It's the longest path through the DAG by total duration.

To find slack: work backward from the sink. Latest finish = project deadline. Latest start = latest finish - duration. Slack = latest start - earliest start. Zero slack = critical path.

**Why this works:**
Running it by hand reveals that the critical path isn't about any single long task — it's about the longest CHAIN of dependencies. A 5-hour task with no dependents has more slack than a 2-hour task on the critical path. This is counterintuitive until you trace it.

**Common misconception to avoid:**
Don't confuse "longest task" with "critical path task." The critical path is about cumulative dependency chains, not individual task duration.

---

### Feynman Q3: "Why can't a feedback loop (like monitor → adjust → monitor) be modelled as a DAG? What do you use instead?"

**Model Answer:**
"Because a DAG has no cycles — edges only point forward. Monitor → adjust → monitor is a cycle. The 'A' in DAG literally means 'acyclic.' If you try to add monitor→adjust→monitor edges, NetworkX would no longer classify it as a DAG, and topological sort would fail (because there's no valid ordering — monitor has to come both before and after adjust).

Instead, you model this as: a finite state machine (states with transitions), a cyclic directed graph (allowing cycles), or — if you need both the acyclic dependencies AND the feedback — you UNROLL the loop in time: monitor_T1 → adjust_T1 → monitor_T2 → adjust_T2. Each iteration is a new set of DAG nodes. This is exactly how recurrent neural networks handle temporal feedback."

**Why this works:**
It directly addresses the definition (acyclic = no cycles), the practical failure mode (topological sort breaks), and three legitimate alternatives. The time-unrolling solution is sophisticated and connects to RNNs, demonstrating deep understanding. The answer doesn't just say "you can't" — it says "here's what you do instead."

**Common misconception to avoid:**
Don't say "just remove the back-edge." That changes the semantics of the system. If feedback is real, you need to model it — either with cycles or with temporal unrolling. Pretending it doesn't exist is worse than picking the wrong representation.

---

## NB-A07 — Temporal Graphs

### Feynman Q1: "Explain temporal paths to someone using a bus timetable analogy"

**Model Answer:**
"Imagine you want to get from Edinburgh to London by bus, changing in Manchester. There's a bus from Edinburgh to Manchester at 9am arriving 12pm. And a bus from Manchester to London at 11am arriving 3pm. Can you take both? No — the London bus leaves BEFORE your Edinburgh bus arrives. A temporal path only exists if each connection departs AFTER the previous one arrives. In a static graph, Edinburgh-Manchester-London looks like a valid path. In a temporal graph, it's not — because the timetable matters."

**Why this works:**
The bus timetable is universally understood and perfectly captures the temporal constraint: you can only use an edge AFTER arriving at the node. The Edinburgh-Manchester-London example demonstrates that static paths can be temporally invalid — this is the core insight of temporal graphs. The failed connection makes the constraint vivid.

**Common misconception to avoid:**
Don't say temporal paths are just "paths with timestamps." The constraint is directional: each edge must happen AFTER the previous one. Two simultaneous edges can't form a temporal path through an intermediate node — you need time to traverse.

---

### Feynman Q2: "Given 10 timestamped edges, find all valid temporal paths from node A to node E"

**Model Answer:**
List the edges sorted by timestamp. Starting from A, find all edges FROM A. For each, check: are there edges from that destination that happen LATER? Continue until you reach E or run out of options.

Key: you must track the ARRIVAL TIME at each node, not just which node you're at. If you arrive at B at T=5, you can only use edges from B that depart at T≥5 (or T>5, depending on whether instantaneous traversal is allowed).

Valid temporal paths may have different arrival times at E. The earliest-arrival path isn't necessarily the shortest (fewest hops) or fastest (shortest duration end-to-end).

**Why this works:**
It forces you to confront three different "optimal" temporal paths: earliest arrival, fewest hops, and shortest duration. In static graphs, shortest path is unambiguous. In temporal graphs, it fractures into multiple objectives. This is the fundamental complexity that temporal graphs introduce.

**Common misconception to avoid:**
Don't assume "shortest temporal path" has one definition. Earliest arrival, shortest duration, and fewest hops are three different optimisation targets that can give three different paths.

---

### Feynman Q3: "What information do you lose if you collapse a temporal CASEVAC graph into a static one?"

**Model Answer:**
You lose three critical things:

1. **Sequencing**: "The stretcher bearer reached the casualty BEFORE the ambulance" becomes "both the stretcher bearer and ambulance are connected to the casualty." You can't reconstruct the order of care.

2. **Concurrent capacity**: "Three casualties arrived at Role 2 simultaneously, overwhelming the single surgeon" becomes "three casualties are connected to Role 2." The temporal load spike — the thing that causes MASCAL — is invisible.

3. **Valid evacuation chains**: "Helicopter available at T+30 but Role 2 only open until T+25" means the helicopter can't deliver to Role 2. In the static graph, helicopter→Role2 looks like a valid edge. The temporal constraint that makes it INVALID is lost.

**Why this works:**
Each lost piece of information directly maps to an operational failure mode. Sequencing matters for clinical outcomes. Concurrent capacity matters for MASCAL detection. Temporal validity matters for route planning. These aren't abstract information-theoretic losses — they're failures that get people killed. The military context makes the consequences visceral.

**Common misconception to avoid:**
Don't say "you lose the timestamps." That's technically true but superficial. You lose the CONSEQUENCES of timestamps: sequencing, load dynamics, and temporal validity constraints. The timestamps are just numbers — what matters is the reasoning they enable.

---

## NB-A08 — Hypergraphs & Higher-Order

### Feynman Q1: "Explain hyperedges using a group WhatsApp chat analogy"

**Model Answer:**
"A normal graph edge is a private message — one person to one person. A hyperedge is a group chat — one message goes to multiple people simultaneously. In a pairwise graph, a 5-person group chat creates 10 edges (every pair). But those 10 edges don't tell you it was ONE conversation. Someone joining the graph later can't tell if those 5 people had one group chat or 10 separate private conversations. The hyperedge says: these 5 people, together, at once. That's different information."

**Why this works:**
The WhatsApp analogy is perfect because: (1) everyone uses group chats, (2) the "one group chat vs 10 private chats" distinction is immediately clear, (3) it demonstrates the information loss in clique expansion without using the technical term. The "someone joining later can't tell" phrase captures the irreversibility of projection.

**Common misconception to avoid:**
Don't say hyperedges are "just for convenience." They represent fundamentally different semantics. A 5-person meeting is NOT the same as 10 pairwise conversations. The distinction matters for event modelling, authorship attribution, and any domain where group dynamics differ from pairwise interactions.

---

### Feynman Q2: "Given a list of committee memberships, build the hypergraph and identify nodes in the most hyperedges"

**Model Answer:**
Each committee is a hyperedge. Each person is a node. Build the incidence matrix: rows = people, columns = committees, cell = 1 if person is on committee.

The node in the most hyperedges = the row with the most 1s. This person sits on the most committees — they're the "connector" across organisational units. But also check: do they connect DIFFERENT groups, or just sit on overlapping committees? High hyperedge count + low overlap between their committees = genuine bridge. High count + high overlap = just a specialist in one area with redundant committee memberships.

**Why this works:**
It goes beyond the simple "count memberships" answer to the more nuanced question of WHETHER those memberships provide genuine bridging. This mirrors betweenness centrality thinking applied to hypergraphs — membership count is like degree centrality, but the diversity of memberships is more like betweenness.

**Common misconception to avoid:**
Don't equate "member of many hyperedges" with "most influential." A person on 8 committees that all involve the same 5 people is less of a bridge than a person on 3 committees that involve completely different groups.

---

### Feynman Q3: "When is clique expansion acceptable, and when does it destroy the meaning?"

**Model Answer:**
**Acceptable when:**
- You only need pairwise metrics (centrality, shortest paths) and the group structure is supplementary
- All hyperedges are small (size 2-3), so clique expansion adds minimal spurious edges
- You're using it as a preprocessing step and you still have the original hypergraph for reference

**Destroys meaning when:**
- Hyperedge size varies widely (a 50-person event creates 1,225 edges, drowning out genuine pairwise relationships)
- Group dynamics are the analytical target (who meets with whom AS A GROUP)
- You need to distinguish "A and B met bilaterally" from "A and B were both in a 20-person briefing"
- Event detection depends on recognising group patterns

**Why this works:**
It gives concrete decision criteria rather than a vague "it depends." The 50-person event example quantifies the explosion (1,225 edges). The bilateral-vs-briefing distinction shows where meaning is destroyed. Having both acceptable and destructive cases prevents black-and-white thinking.

**Common misconception to avoid:**
Don't apply clique expansion by default and then wonder why your graph is too dense. Check the hyperedge size distribution first. If max hyperedge size > 10, clique expansion is almost certainly a bad idea.

---

## NB-A09 — Graph Data Models Compared

### Feynman Q1: "Explain the RDF triple model using subject-verb-object sentences from primary school"

**Model Answer:**
"Every fact is a sentence: 'The dog (subject) chases (verb) the cat (object).' RDF stores knowledge the same way: 'Major_Smith (subject) commands (predicate) 3_Platoon (object).' Every sentence has exactly three parts — no more, no less. If you want to say Major Smith commands 3 Platoon AND is based at Camp Bastion, that's TWO sentences: (Major_Smith, commands, 3_Platoon) and (Major_Smith, basedAt, Camp_Bastion). The whole knowledge graph is just a big collection of these three-word sentences."

**Why this works:**
Everyone learned subject-verb-object in school. Mapping it directly to subject-predicate-object removes all the intimidation of RDF. The "exactly three parts" constraint is the key design principle. The two-sentence example shows how complex facts decompose into atomic triples.

**Common misconception to avoid:**
Don't say RDF can only store simple facts. Complex knowledge decomposes into multiple triples. "Major Smith commanded 3 Platoon from January to June 2024" requires reification (an intermediate node), but it's still representable. The atomic triple is the BUILDING BLOCK, not the limit.

---

### Feynman Q2: "Take a paragraph from a clinical report and model it in all three representations"

**Model Answer:**
Paragraph: "Cpl Jones sustained a GSW to the left thigh at 0930. A tourniquet was applied by LCpl Adams at 0933. The patient was evacuated to Role 2 by helicopter."

**Property Graph (NetworkX):**
- Node: Cpl_Jones {type: Patient, injury: GSW, location: left_thigh}
- Node: LCpl_Adams {type: Medic}
- Node: Role2 {type: Facility, role: 2}
- Edge: (Adams, Jones) {type: treated, treatment: tourniquet, time: 0933}
- Edge: (Jones, Role2) {type: evacuatedTo, vehicle: helicopter}

**RDF Triples:**
- (mil:CplJones, rdf:type, mil:Patient)
- (mil:CplJones, mil:hasInjury, mil:GSW_LeftThigh)
- (mil:LCplAdams, mil:appliedTreatment, mil:Tourniquet_Event_001)
- (mil:Tourniquet_Event_001, mil:treatedPatient, mil:CplJones)
- (mil:Tourniquet_Event_001, mil:atTime, "0933"^^xsd:time)
- (mil:CplJones, mil:evacuatedTo, mil:Role2)

**Labelled Property Graph:**
- (:Patient {name: "Cpl Jones", injury: "GSW"})-[:TREATED_BY {treatment: "tourniquet", time: "0933"}]->(:Medic {name: "LCpl Adams"})
- (:Patient {name: "Cpl Jones"})-[:EVACUATED_TO {vehicle: "helicopter"}]->(:Facility {name: "Role 2", role: 2})

**Why this works:**
Same information, three different structures. The property graph is most flexible (attributes everywhere). RDF is most verbose (reification needed for the treatment event with timestamp). LPG is most readable (Cypher-like notation). Doing all three reveals each model's strengths and awkward spots.

**Common misconception to avoid:**
Don't assume one representation is "correct." Each makes different trade-offs. The timestamp on the tourniquet application is trivial in a property graph (edge attribute), awkward in RDF (requires reification), and clean in LPG (relationship property). But RDF is globally unambiguous (URIs), which the others aren't.

---

### Feynman Q3: "Your KG needs to integrate UK and US medical terminology. Which model do you pick and why?"

**Model Answer:**
"RDF. Three reasons:

1. **Global identifiers**: UK terminology and US terminology both map to URIs. 'Casualty Evacuation' (UK) and 'Medical Evacuation' (US) can both link to their respective definitions AND be connected via `skos:relatedMatch`. No ambiguity.

2. **Existing vocabularies**: SNOMED-CT, UMLS, and NATO STANAGs already have RDF representations or can be mapped to them. You'd be building on established infrastructure, not inventing from scratch.

3. **Federation**: if the US has their KG and the UK has theirs, SPARQL federated queries can join them without merging databases. Property graphs can't do this without a custom integration layer.

The cost: RDF is more verbose and the tooling has a steeper learning curve. But for cross-organisational interoperability, it's the only model with built-in standards for exactly this problem (OWL, SKOS, SPARQL federation)."

**Why this works:**
It's a specific, justified recommendation — not a fence-sitting "it depends." The three reasons are concrete (URIs, existing vocabularies, federation) and each addresses a real interoperability problem. The cost acknowledgment (verbose, steep learning) shows balanced thinking. The "built-in standards" point is the clincher — this is exactly what RDF was designed for.

**Common misconception to avoid:**
Don't pick the model you're most comfortable with. Pick the model that fits the PROBLEM. Property graphs are easier to learn and prototype, but they have no standard for cross-system interoperability. For a coalition integration problem, that disqualifies them.

---

## NB-A10 — Scaling Considerations

### Feynman Q1: "Explain to a junior developer why they shouldn't put 50M edges in a Python dict"

**Model Answer:**
"Each edge in NetworkX is stored as nested Python dictionaries. A Python dict entry takes roughly 100-150 bytes of overhead — the actual data plus hash table structure, pointers, and Python object headers. 50 million edges × ~150 bytes = ~7.5 GB just for edge storage. Add node storage, attributes, and Python's garbage collector overhead, and you're looking at 10-15 GB of RAM for data that would take ~400 MB in a scipy sparse matrix.

But it's worse than just memory. Python dicts have poor cache locality — data is scattered across memory. When you iterate over 50M edges for a graph algorithm, you're thrashing the CPU cache on every access. A scipy sparse CSR matrix stores everything in contiguous arrays — orders of magnitude faster for iteration.

Use NetworkX for graphs under 1M edges. Above that, you need sparse matrices (for computation) or a graph database (for persistence and querying)."

**Why this works:**
It gives concrete numbers (bytes per entry, total memory), explains WHY (Python object overhead), and identifies the hidden cost (cache locality). The comparison to scipy sparse quantifies the waste. The 1M-edge threshold gives a practical rule of thumb. Junior developers need concrete numbers, not vague "it doesn't scale."

**Common misconception to avoid:**
Don't say "just buy more RAM." Memory is only half the problem. Even with 128 GB of RAM, iterating over Python dict-stored edges is 10-100x slower than iterating over contiguous arrays due to cache misses. Scaling is about computation speed, not just capacity.

---

### Feynman Q2: "Estimate the memory for a 1M-node, 10M-edge graph in NetworkX vs scipy sparse"

**Model Answer:**
**NetworkX estimate:**
- 1M nodes × ~300 bytes (dict entry + attributes dict) = ~300 MB
- 10M edges × ~150 bytes (nested dict entries) = ~1.5 GB  
- Total: ~1.8 GB (plus Python overhead → realistically ~2.5 GB)

**Scipy CSR sparse matrix:**
- Data array: 10M × 8 bytes (float64) = 80 MB
- Column indices: 10M × 4 bytes (int32) = 40 MB
- Row pointers: 1M × 4 bytes (int32) = 4 MB
- Total: ~124 MB (plus negligible overhead → ~130 MB)

**Ratio: NetworkX uses roughly 20x more memory** for the same graph. And the scipy version will be 10-50x faster for matrix operations (PageRank, spectral analysis) due to contiguous memory access.

**Why this works:**
Back-of-envelope calculation with real byte sizes demonstrates quantitative thinking. The 20x memory ratio is memorable and actionable. Showing the scipy breakdown (data + indices + pointers) teaches HOW sparse matrices work, not just that they're better.

**Common misconception to avoid:**
Don't forget that scipy sparse matrices DON'T store node/edge attributes. If you need attributes, you need a separate data structure alongside the sparse matrix. The 20x memory saving only applies to the structural graph — attribute-heavy graphs close the gap.

---

### Feynman Q3: "At what scale does your CASEVAC simulation need a graph database instead of NetworkX?"

**Model Answer:**
"Almost never, for the simulation itself. Here's why:

A CASEVAC simulation typically models: 10-100 facilities, 50-500 transport assets, 100-1000 casualties per scenario. That's a few thousand nodes and maybe 10K edges — trivially small for NetworkX. Even running 10,000 Monte Carlo replications, each with a fresh graph, NetworkX handles it in seconds.

You need a graph database when:
1. **Persistence across runs**: you want to store and query results from 10,000 simulation runs — that's 10K graph snapshots, which needs persistent storage and indexing.
2. **Concurrent access**: multiple analysts querying the scenario knowledge graph simultaneously.
3. **Integration with the wider KG**: the simulation graph is a SUBSET of a larger operational KG with 100K+ entities from intelligence, logistics, and personnel systems.

So the simulation engine stays NetworkX. The knowledge graph that FEEDS and RECORDS the simulation graduates to Neo4j when it crosses ~100K entities or needs multi-user access."

**Why this works:**
It resists the temptation to give a single number threshold. Instead, it identifies the actual decision criteria: graph size, persistence, concurrency, and integration scope. The CASEVAC-specific sizing shows domain awareness. The split recommendation (NetworkX for simulation, Neo4j for persistent KG) is pragmatic and sophisticated.

**Common misconception to avoid:**
Don't assume "bigger is better" for databases. A graph database adds latency per query compared to in-memory NetworkX. If your graph fits in memory and you don't need persistence or concurrency, a database is SLOWER, not faster. Use the right tool for the actual scale.
