# Phase 4 & Research Track: Feynman Answers & Explainers

> Model answers for NB-D01 → NB-D08 and NB-R01 → NB-R13

---

## NB-D01 — GraphRAG

### Feynman Q1: "Explain GraphRAG vs flat RAG using a library analogy"

**Model Answer:**
"Flat RAG is like searching a library catalogue by keyword — you get back the most relevant PAGES, but they're disconnected fragments. If your question spans multiple topics that are connected, you get fragments of each but no thread linking them.

GraphRAG is like following the REFERENCES between books. You start with a relevant book, follow its bibliography to related works, and those works reference others. The trail of references IS the answer — not just individual pages, but the STRUCTURE of how the knowledge connects. 'What surgeon is closest to the casualty?' requires following: casualty → location → nearby facilities → facility capabilities → includes surgeon. No single page contains this answer — it's assembled by traversal."

**Why this works:**
The catalogue vs references distinction captures flat (similarity-based) vs graph (structure-based) retrieval. The surgeon example shows a query that REQUIRES multi-hop reasoning through relationships — no amount of keyword matching can assemble this answer from disconnected fragments.

**Common misconception to avoid:**
Don't say GraphRAG replaces flat RAG. They're complementary. Flat RAG excels at "tell me about topic X" (find relevant passages). GraphRAG excels at "how does X relate to Y through Z?" (follow relationships). Use both.

---

### Feynman Q2: "Given a question and a KG, manually extract the optimal subgraph context"

**Model Answer:**
Question: "Can Patient Cpl Jones be treated at Role 2 Alpha?"

Step 1 — Entity extraction: identify "Cpl Jones" and "Role 2 Alpha" as seed entities.

Step 2 — Expand from Cpl Jones: (Jones → hasInjury → GSW_Thigh), (GSW_Thigh → requires → SurgicalCapability), (GSW_Thigh → requires → BloodProducts).

Step 3 — Expand from Role 2 Alpha: (Alpha → hasCapability → SurgicalCapability), (Alpha → hasCapability → XRay), (Alpha → currentCapacity → 3_beds).

Step 4 — Connect: the shared node SurgicalCapability connects both expansions. BloodProducts requirement is NOT matched by Alpha's capabilities — this is a gap the answer must address.

Optimal subgraph: the 7 triples above. Not the entire KG, not just the two seed nodes — the minimum connected subgraph that contains all information needed to answer the question, including the GAP (missing blood products).

**Why this works:**
The manual extraction reveals that "optimal" isn't just "relevant" — it must include both SUPPORTING evidence (Alpha has surgery) and CONTRADICTING evidence (Alpha may lack blood products). A subgraph that only shows the match gives an incomplete answer. The gap detection is the hard part.

**Common misconception to avoid:**
Don't expand too many hops. 1-2 hops from each seed is usually sufficient. At 3+ hops, you include too much noise. The art is knowing when to STOP expanding.

---

### Feynman Q3: "Your GraphRAG returns great context but the LLM still hallucinates. Where in the pipeline do you intervene?"

**Model Answer:**
"The problem is in the GENERATION stage, not retrieval. The LLM has correct context but generates beyond it. Three interventions:

1. **Constrain the prompt**: explicitly instruct 'Answer ONLY based on the provided context. If the context doesn't contain the answer, say so.' Add 'Do not infer facts not present in the context.'

2. **Add citation requirements**: require the LLM to cite which triple supports each claim. Claims without triple citations are likely hallucinations. This makes hallucination detectable.

3. **Post-generation verification**: for each claim in the answer, check if a supporting path exists in the KG. If the answer says 'Facility B has 50 beds' and no triple supports this, flag it. Automated fact-checking against the source KG.

The root cause: LLMs fill gaps with plausible-sounding completions. When the KG context has gaps (missing triples), the LLM invents. The fix is either closing the gaps (better KG) or constraining the output (better prompting + verification)."

**Why this works:**
It correctly localises the problem (generation, not retrieval) and provides three interventions at different stages (input constraint, output format, post-processing). The root cause analysis (LLMs fill gaps) explains WHY hallucination persists even with good retrieval.

---

## NB-D02 — LLM-Based KG Construction

### Feynman Q1: "Explain schema-constrained extraction using a form-filling analogy"

**Model Answer:**
"You give someone a blank form with specific fields: Patient Name, Injury Type (pick from list), Treatment Applied (pick from list), Treating Medic, Time. They read a paragraph and fill in the form. They can't invent new fields, they can't write free text in the dropdown fields, and they must leave fields blank rather than guessing.

Schema-constrained LLM extraction is the same: the ontology is the form, the entity types are the field labels, the allowed values are the dropdowns, and the instruction 'do not invent entities not in the text' means 'leave it blank rather than guess.' The LLM fills in the structured form from unstructured text."

**Why this works:**
Forms are universally understood. The dropdown constraint captures schema adherence. The "leave blank rather than guess" instruction is the single most important constraint for reducing hallucinated triples. The analogy makes it obvious why schema matters — without the form, the LLM writes free text (unstructured, inconsistent, non-queryable).

**Common misconception to avoid:**
Don't assume the LLM will follow schema constraints perfectly. It won't — it will occasionally invent entity types, assign wrong relation types, or hallucinate entities not in the text. Post-processing validation (SHACL) is essential, not optional.

---

### Feynman Q2: "Write an extraction prompt for a new relation type not in the examples"

**Model Answer:**
New relation: `commandsUnit` (Person → Unit)

Addition to prompt: "Also extract the following relation: commandsUnit — connects a Person entity to a Unit entity when the text indicates the person is the commander, officer commanding, or in charge of the unit. Examples: 'Major Smith commands A Company' → (Major_Smith, commandsUnit, A_Company). 'Lt Col Harris, OC 1 RIFLES' → (Lt_Col_Harris, commandsUnit, 1_RIFLES). 'The battalion, led by Col Peters' → (Col_Peters, commandsUnit, [battalion entity from context]). Do NOT extract commandsUnit for temporary or acting appointments unless explicitly stated as such."

**Why this works:**
Three examples cover different phrasings (explicit 'commands', abbreviated 'OC', passive 'led by'). The negative instruction (not temporary appointments) prevents over-extraction. The [battalion entity from context] example shows coreference awareness. A good extraction prompt covers positive examples, negative constraints, and edge cases.

**Common misconception to avoid:**
Don't provide only one example. LLMs over-fit to single examples — they'll only extract relations phrased exactly like the example. Three diverse examples with different surface forms produce much better recall.

---

### Feynman Q3: "Your LLM keeps extracting a 'treats' relation between injuries and facilities instead of between medics and patients. How do you fix the prompt?"

**Model Answer:**
"The domain/range constraint is wrong in the LLM's interpretation. Three fixes, in order of reliability:

1. **Explicit domain/range in the prompt**: add 'The "treats" relation ALWAYS has a Person (medic/doctor) as the subject and a Patient as the object. Never use a Facility or Injury as subject or object of "treats." Facilities do not treat — clinicians do. Facilities PROVIDE CAPABILITY, clinicians PERFORM TREATMENT.'

2. **Negative examples**: add 'INCORRECT: (GSW, treats, Role2). CORRECT: (Cpl_Davis, treats, Cpl_Jones). INCORRECT: (Role2, treats, GSW). CORRECT: (Dr_Khan, treats, Pte_Williams).'

3. **Post-processing filter**: if fixes 1-2 reduce but don't eliminate the error, add a validation rule: reject any 'treats' triple where subject is not type Person or object is not type Patient.

Root cause: the training text probably contains phrases like 'the injury was treated at Role 2' — the LLM is correctly extracting the surface relation but assigning wrong entity roles. It needs explicit instruction that 'treated at' means (clinician, treats, patient) + (patient, treatedAt, facility), not (injury, treats, facility)."

**Why this works:**
It diagnoses the root cause (ambiguous surface form) and provides three escalating fixes. The explicit domain/range instruction is the most important. The negative examples directly counter the observed error pattern. The post-processing filter catches residual errors. The root cause analysis explains WHY the LLM makes this mistake.

---

## NB-D03 — Reasoning Over KGs

### Feynman Q1: "Explain rule mining using 'pattern spotting'"

**Model Answer:**
"Every time it rains, the café across the road gets crowded. You notice this pattern after 20 rainy days. That's rule mining: observing that when condition A is true (rain), condition B frequently follows (crowded café). The confidence is 20/20 = 100% — it ALWAYS happens. The support is 20/365 — it happens on 5.5% of all days.

In a KG: 'every time entity X has relation commands-unit AND that unit has relation locatedAt-place, entity X also has relation operatesIn-place.' You find this pattern holds for 95 out of 100 matching cases. Confidence = 0.95. Support = 100 out of 50,000 total facts. That's a mined rule: commands(X,Y) ∧ locatedAt(Y,Z) → operatesIn(X,Z)."

**Why this works:**
The café analogy makes rule mining tangible — everyone pattern-spots in daily life. The confidence/support definitions map precisely to the statistical measures. The KG example translates the analogy into formal logic without losing the intuition.

**Common misconception to avoid:**
Don't trust high confidence alone. A rule with 100% confidence and support=2 (it happened twice) is unreliable. You need BOTH high confidence AND sufficient support. Similarly, 50% confidence with support=10,000 is more useful than 100% confidence with support=3.

---

### Feynman Q2: "Given 5 rules with confidence scores, decide which to deploy"

**Model Answer:**
1. commands(X,Y) ∧ locatedAt(Y,Z) → operatesIn(X,Z) | conf=0.95, support=487 → **DEPLOY**: high confidence, strong support, semantically sound
2. hasInjury(X,Y) ∧ requires(Y,Z) → needsCapability(X,Z) | conf=0.99, support=1,203 → **DEPLOY**: near-perfect, strong support, critical for matching
3. treatedBy(X,Y) → locatedAt(X, locatedAt(Y)) | conf=0.72, support=89 → **DEPLOY WITH CAUTION**: reasonable but 28% of the time patient and medic aren't co-located (helicopter medics treat patients at a different location). Add as suggested inference, not fact.
4. hasRank(X, Officer) → commands(X, ???) | conf=0.41, support=234 → **DO NOT DEPLOY**: not all officers command units. This rule has too many exceptions (staff officers, liaison officers, etc.)
5. evacuatedTo(X,Y) ∧ hasCapability(Y,Z) → treatedWith(X,Z) | conf=0.15, support=2,891 → **DO NOT DEPLOY**: being evacuated to a facility with capability Z doesn't mean you were treated with Z. A patient evacuated to a surgical facility might just need observation.

**Why this works:**
Each decision combines statistical criteria (confidence, support) with DOMAIN reasoning. Rule 3 is instructive: 0.72 confidence is borderline statistically but understandable when you know about helicopter medics. Rule 5 has high support but terrible confidence — showing that support alone doesn't validate a rule.

**Common misconception to avoid:**
Don't apply a blanket confidence threshold. 0.72 might be deployable for a low-stakes inference (operatesIn) but dangerous for a high-stakes one (treatedWith). The deployment threshold should reflect the CONSEQUENCE of a false positive.

---

### Feynman Q3: "Your mined rule has 0.95 confidence but the 5% exception would be catastrophic in CASEVAC. Do you use it?"

**Model Answer:**
"Not as an automated decision — but as a flagged suggestion with human verification.

The 5% exception rate means 1 in 20 applications of this rule generates a false inference. In a MASCAL with 40 patients, that's 2 wrong inferences. If the wrong inference is 'Facility X can treat this patient' when it can't, you've potentially sent a patient to a facility that can't help them — wasting the golden hour.

Deployment strategy: use the rule to GENERATE candidates (suggest facilities), not to DECIDE (assign patients). Present the top 3 rule-derived suggestions to the operator, flagged with the rule's confidence. The operator makes the final decision.

Additionally: identify WHAT the 5% exception cases look like. If the failures cluster around a specific facility type or injury type, you can add a guard condition: 'apply rule EXCEPT when facility type = X.' That might raise confidence to 0.99 with the guard."

**Why this works:**
It refuses the binary "use it / don't use it" framing and proposes a nuanced deployment: suggestions, not decisions. The MASCAL quantification (2 errors in 40 patients) makes the risk concrete. The guard condition suggestion shows how to IMPROVE the rule rather than discard it.

---

## NB-D04 — KGs for Decision Support

### Feynman Q1: "Explain query templates to an operations officer"

**Model Answer:**
"Sir, you know the standard questions asked at every morning brief: 'What's the current strength?' 'Which units are combat effective?' 'What are the logistics critical items?' Those questions are asked EVERY DAY, in the same format, with different answers.

A query template is that standard question, pre-written, connected to the knowledge graph. Instead of someone manually pulling data from 5 spreadsheets to answer 'which units are below 80% strength?', the template runs against the KG and gives you the answer in seconds. Same question you'd ask anyway — just answered faster and more reliably."

**Why this works:**
It grounds templates in EXISTING military practice (morning briefs, standard questions). The officer doesn't need to learn a new concept — they already USE templates, just manually. The 5-spreadsheets comparison makes the efficiency gain tangible.

**Common misconception to avoid:**
Don't over-engineer templates. The most valuable templates answer questions that are asked DAILY. Start with the morning brief questions, not exotic analytical queries. If nobody asks the question regularly, don't template it.

---

### Feynman Q2: "Design 3 query templates for a Role 1 facility commander"

**Model Answer:**
1. **"What's my current patient load by triage category?"**
   SELECT ?category (COUNT(?patient) AS ?count) WHERE { ?patient mil:treatedAt mil:THIS_FACILITY . ?patient mil:triageCategory ?category } GROUP BY ?category
   Output: T1: 3, T2: 7, T3: 12, T4: 2

2. **"Which patients need evacuation and to where?"**
   SELECT ?patient ?injury ?facility WHERE { ?patient mil:treatedAt mil:THIS_FACILITY . ?patient mil:needsEvacuation true . ?patient mil:hasInjury ?injury . ?injury mil:requires ?cap . ?facility mil:hasCapability ?cap . ?facility mil:within mil:evacuation_range }
   Output: Cpl Jones / GSW / Role 2 Alpha; Pte Williams / Burns / Role 3 Bastion

3. **"What supplies am I critically low on?"**
   SELECT ?item ?quantity ?threshold WHERE { mil:THIS_FACILITY mil:hasSupply ?supply . ?supply mil:itemType ?item . ?supply mil:quantity ?quantity . ?supply mil:criticalThreshold ?threshold . FILTER(?quantity < ?threshold) }
   Output: O-neg blood: 2 units (threshold: 5); Morphine: 3 doses (threshold: 10)

**Why this works:**
Each template answers a real question a Role 1 commander asks multiple times per day. The outputs are in the format they'd want: counts by category, named patients with destinations, items with quantities and thresholds. The templates are simple (2-5 triple patterns) and fast.

---

### Feynman Q3: "Your alert system fires 50 alerts per hour. Nobody reads them. What's wrong?"

**Model Answer:**
"Alert fatigue — too many alerts drowns the signal. Three root causes:

1. **Thresholds too sensitive**: if you alert when ANY supply drops below 90% capacity, you'll alert constantly on normal consumption. Reset thresholds to operationally meaningful levels — alert at 24 hours of supply remaining, not 90% capacity.

2. **No priority tiers**: a blood shortage and a paper shortage both fire the same alert. Implement CRITICAL (immediate action needed), WARNING (plan needed within 4 hours), and INFO (awareness only). Only push CRITICALs as interrupts.

3. **No deduplication**: the same condition triggers repeatedly until resolved. Alert ONCE per condition change, with an escalation if unresolved after a time window. 'Blood below threshold' fires once, then 'blood below threshold — UNRESOLVED 2 hours' fires as an escalation.

Target: fewer than 5 critical alerts per hour. If an operator can't act on all alerts within their decision cycle, the system is counter-productive."

**Why this works:**
Alert fatigue is a genuine human factors problem in both military and clinical systems. The three causes are distinct and each has a concrete fix. The "5 per hour" target gives a measurable design goal. The escalation pattern is a proven operations management technique.

---

## NB-D05 — KGs & Simulation Coupling

### Feynman Q1: "Explain coupling using a war game analogy"

**Model Answer:**
"The map (KG) sets up the game — where the units are, what terrain looks like, what each side has. The dice rolls (simulation) determine what happens — who shoots, who moves, who gets hit. After each turn, you update the map with the results — units have moved, some are destroyed, terrain might be changed.

The map without dice is just planning. Dice without a map is random chaos. Together, the map grounds the randomness and the randomness tests the plan. That's KG-simulation coupling: the KG provides the structured context, the simulation generates events within that context, and the events update the KG."

**Why this works:**
War games are deeply familiar in military contexts. The map/dice separation maps perfectly to KG/simulation. The bidirectional relationship (map informs dice, dice update map) captures the coupling. The "planning without testing / chaos without structure" framing justifies why coupling matters.

---

### Feynman Q2: "Design the data contract between a KG and a simulation for a hospital ward"

**Model Answer:**
**KG → Simulation (initialisation):**
- Ward.bedCount: int — total beds available
- Ward.staffOnDuty: List[Person] with qualifications
- Ward.currentPatients: List[Patient] with acuity scores
- Ward.equipmentAvailable: Dict[type → count]
- Ward.protocols: List[Protocol] — treatment pathways as DAGs

**Simulation → KG (event-driven updates):**
- PatientAdmitted(patient_id, time, bed_id, admitting_staff)
- PatientDischarged(patient_id, time, outcome)
- StaffShiftChange(outgoing_staff, incoming_staff, time)
- EquipmentUsed(equipment_id, patient_id, time, duration)
- SupplyConsumed(supply_type, quantity, time)
- BedStatusChanged(bed_id, status, time)

**Contract rules:**
- Simulation NEVER modifies KG structure (no new entity types)
- Simulation ONLY adds temporal triples (event records)
- KG validates all updates against SHACL shapes before accepting
- Timestamps must be monotonically increasing within a run

**Why this works:**
The contract clearly separates read (KG → Sim) from write (Sim → KG). Event types are explicit and typed. The validation rule (SHACL check) ensures the simulation can't corrupt the KG. The monotonic timestamp constraint prevents temporal paradoxes.

---

### Feynman Q3: "Your simulation runs 1000 times. Do you update the KG after each run? Why or why not?"

**Model Answer:**
"No. Each run is a HYPOTHETICAL — it explores one possible future. Updating the KG with hypothetical outcomes would corrupt the 'ground truth' knowledge with fictional events.

Instead: (1) the KG provides the INITIAL STATE for all 1000 runs (read-only), (2) each run produces a RESULTS object stored separately (not in the KG), (3) after all runs, you compute AGGREGATE statistics (mean time to treatment, probability of facility overload, etc.), (4) only VALIDATED insights go back to the KG — e.g., 'simulation analysis indicates Facility X has >70% probability of overload within 6 hours given current patient arrival rate.'

The KG stores FACTS and ASSESSED CONCLUSIONS, not raw simulation outputs. It's the difference between a staff officer's estimate ('we assess the bridge will hold') and the full operational research report. The KG is the estimate; the simulation archive is the report."

**Why this works:**
It correctly distinguishes between ground truth (KG) and hypothetical exploration (simulation runs). The assessment framing is operationally natural — staff officers don't put simulation outputs directly into the Recognised Ground Picture; they assess and then update. The 70% probability example shows WHAT kind of insight goes back.

---

## NB-D06 — Geospatial Knowledge Graphs

### Feynman Q1: "Explain GeoSPARQL using 'find my nearest pizza'"

**Model Answer:**
"Your phone does this: takes your GPS coordinates, searches a database for pizza restaurants, computes the distance to each one, and returns the nearest. GeoSPARQL does the same thing but for ANY spatial query on a knowledge graph: 'find all facilities within 50km of grid reference X that have surgical capability.' The spatial part (within 50km) is a GeoSPARQL filter. The semantic part (surgical capability) is a standard SPARQL triple pattern. Together, they answer questions that need BOTH location and knowledge."

**Why this works:**
Everyone has used "find my nearest" on their phone. The extension to military use is obvious. The spatial + semantic combination is the key value proposition of geospatial KGs — neither a pure map nor a pure KG can answer the combined query.

---

### Feynman Q2: "Write a spatial query for 'all helicopters within 30 minutes flight time of the casualty'"

**Model Answer:**
"This requires converting time to distance: at helicopter cruise speed of ~250km/h, 30 minutes = ~125km radius.

SELECT ?helo ?location WHERE {
  ?helo rdf:type mil:Helicopter .
  ?helo mil:currentLocation ?helo_loc .
  ?helo mil:status mil:Available .
  mil:Casualty_001 mil:location ?cas_loc .
  FILTER(geof:distance(?helo_loc, ?cas_loc, uom:kilometre) < 125)
}

BUT this is naive — it assumes direct flight. Real constraints: weather ceiling (if <500ft, no flight), terrain (mountains), threat zones (enemy air defence). A production query would add: FILTER for weather minima, MINUS for threat zones (spatial exclusion), and adjust effective speed for headwind.

The honest answer: a circle on a map is a starting point, but helicopter accessibility is a complex spatial problem requiring 3D route analysis, not just Euclidean distance."

**Why this works:**
It starts with the simple version (Euclidean distance) then immediately identifies why it's insufficient (weather, terrain, threats). This progression from naive to realistic mirrors how operational planning actually works. The speed conversion (250km/h × 0.5h = 125km) shows the dimensional analysis needed for spatial-temporal queries.

---

### Feynman Q3: "Your spatial query returns a facility 10km away, but the road is blocked. How does your KG handle this?"

**Model Answer:**
"The KG needs NETWORK distance, not Euclidean distance. Three approaches:

1. **Road network in the KG**: model roads as edges with length and status properties. (Road_A, connects, Location_X, Location_Y), (Road_A, status, blocked). Spatial queries traverse the road network, skipping blocked edges. Dijkstra on the road graph gives true travel distance.

2. **Temporal road status**: (Road_A, status, blocked, validFrom: T1, validTo: T2). The road might reopen. Temporal queries can answer 'what's the nearest facility I can reach by 1400?'

3. **Hybrid**: use Euclidean distance as a fast FILTER (exclude everything >50km), then compute network distance on the remaining candidates. This avoids computing network distance to 1000 facilities when only 20 are close enough to matter.

The blocked road should be a KG fact, not an external lookup. If road status lives outside the KG, your spatial queries are always potentially wrong. Integrate engineering reconnaissance and route status reports INTO the KG as temporal triples."

**Why this works:**
It identifies the fundamental problem (Euclidean ≠ network distance) and provides three progressively sophisticated solutions. The hybrid approach is the practical one. The integration argument (road status IN the KG) is an architectural principle that applies to all dynamic knowledge, not just roads.

---

## NB-D07 — Operational KG Deployment *(Optional)*

### Feynman Q1: "Explain why a production KG needs indexing using a library with no catalogue"

**Model Answer:**
"Imagine a library with 10 million books but no catalogue, no shelf labels, no Dewey Decimal. To find a specific book, you walk every shelf until you find it. That's a full graph scan. With an index on book title, you look up the catalogue → get the shelf location → walk straight there. A Neo4j index on entity type means 'find all Facility nodes' is a catalogue lookup, not a scan of 10 million nodes."

**Why this works:**
Libraries and catalogues are universally understood. The scale (10M books) makes the cost of scanning concrete. The index = catalogue mapping is precise.

---

### Feynman Q3: "Your Neo4j instance is getting slow. Queries that took 50ms now take 2s. First three things you check?"

**Model Answer:**
"1. **Index coverage**: run EXPLAIN on the slow queries. If you see 'NodeByLabelScan' or 'AllNodesScan', you're missing an index. Add indexes on frequently queried properties (entity type, name, location).

2. **Data growth**: check node/edge count. If the graph has grown 10x since the indexes were created, the query planner may be using suboptimal strategies. Run `CALL db.stats.retrieve('GRAPH COUNTS')` and compare to last known baseline.

3. **Memory configuration**: Neo4j uses a page cache for frequently accessed graph data. If the graph has outgrown the page cache (`dbms.memory.pagecache.size`), queries hit disk instead of RAM. Increase page cache to fit the graph's hot data.

If none of these fix it: profile the specific slow queries. Long-running queries often have Cartesian products (two unconnected MATCH patterns) that cause combinatorial explosion. Rewrite them with connected patterns or LIMIT intermediate results."

**Why this works:**
Three checks ordered by likelihood and diagnostic ease: indexes (most common, easiest to check), data growth (next most common), memory (requires config change). The Cartesian product warning catches the most common query anti-pattern.

---

## NB-D08 — Capstone

### Feynman Q1: "Walk through the pipeline using a single patient's journey"

**Model Answer:**
"Field report comes in: 'Cpl Jones sustained GSW left thigh at Grid 123456, 0930. Tourniquet applied by LCpl Adams at 0933. CASEVAC requested.'

**Ingest**: report text enters the pipeline as a document chunk.

**Extract**: NER identifies 'Cpl Jones' (Patient), 'GSW left thigh' (Injury), 'Grid 123456' (Location), 'LCpl Adams' (Personnel), 'tourniquet' (Treatment). Relation extraction: (Jones, hasInjury, GSW_Thigh), (Adams, appliedTreatment, Tourniquet), (Tourniquet, onPatient, Jones).

**Link**: 'Cpl Jones' resolves to existing entity mil:CplJones_3Plt_ACoy. 'Grid 123456' resolves to geospatial point.

**Validate**: SHACL checks — Jones has triageCategory? Missing. Flag for completion. Tourniquet has timestamp? Yes, 0933. Valid.

**Embed**: Jones' entity embedding updates with new injury information. Nearest facility embeddings computed.

**Reason**: Rule: hasInjury(X,GSW) ∧ requires(GSW, Surgery) → needsCapability(X, Surgery). Inferred: (Jones, needsCapability, Surgery). Spatial + capability query: nearest surgical facility within helicopter range = Role 2 Alpha, 45km, ETA 18 minutes.

**Serve**: query 'where should Jones go?' returns: Role 2 Alpha, because: GSW requires surgery, Alpha has surgery, Alpha is within range, Alpha has capacity. Explanation path provided."

**Why this works:**
Tracing one patient through every pipeline stage makes the abstract architecture concrete. Each stage transforms the information: text → triples → linked entities → validated triples → embeddings → inferred knowledge → actionable answer. The missing triage category catch shows validation working in practice.

---

### Feynman Q2: "Identify the weakest stage in your pipeline and propose an improvement"

**Model Answer:**
"Entity resolution (link stage) is weakest. Here's why: every upstream error PASSES THROUGH entity resolution, and every downstream stage DEPENDS on it. If 'Cpl Jones' doesn't resolve to the right entity, the embedding is wrong, the reasoning applies to the wrong person, and the recommendation is for the wrong patient.

Current weakness: string matching works for exact names but fails for abbreviations ('CJ' for Cpl Jones), radio transcription errors ('Jones' vs 'Johns'), and multiple people with the same name.

Proposed improvement: context-aware entity resolution that uses the surrounding triples, not just the name string. If the text says 'Cpl Jones, 3 Platoon, A Company' and the KG has exactly one Jones in 3 Plt A Coy, resolve with high confidence even if the name is slightly misspelled. Use the entity's GRAPH NEIGHBOURHOOD as the resolution signal, not just the name."

**Why this works:**
Entity resolution IS typically the weakest stage in KG pipelines. The cascading failure argument is compelling — it's a single point of failure. The context-aware improvement is a real and impactful technique that uses graph structure for disambiguation.

---

### Feynman Q3: "You have budget to improve one stage by 20%. Which gives the biggest downstream impact?"

**Model Answer:**
"Entity extraction (the extract stage). Here's the reasoning:

Extraction sets the CEILING for everything downstream. If extraction misses 40% of entities, no amount of perfect linking, validation, or reasoning can recover them. A 20% improvement in extraction recall (from 0.60 to 0.72) means 30% more entities entering the pipeline.

Compare: 20% better linking means the entities you DID extract are linked 20% more accurately — improvement on an already-decent stage. 20% better reasoning means the inferences on your existing graph are 20% better — but you're still reasoning over a graph with 40% missing entities.

The math: extraction is a MULTIPLICATIVE bottleneck. Every downstream stage multiplies by the extraction rate. Improving a 0.6 multiplier to 0.72 improves the entire pipeline output by 20%. Improving a 0.9 multiplier (linking) to 0.92 improves it by 2%.

Invest in the stage with the lowest current quality AND the highest downstream dependency. That's almost always extraction."

**Why this works:**
The multiplicative bottleneck argument is precise and quantified. It applies the chain-of-processing principle: the weakest link constrains the chain. The comparison with linking (improving 0.9 to 0.92) shows diminishing returns on already-good stages. This is a general principle for pipeline optimisation.

---

## Research Track — Selected Feynman Answers

### NB-R01: "Walk through a CASEVAC scenario and trace every entity and relationship the KG must capture"

**Model Answer:**
Scenario: IED strike on patrol, 3 casualties.

Entities: Patrol_Alpha (unit), Grid_567890 (location), IED_Event_001 (event), Pte_Williams (T1, bilateral leg amputation), Cpl_Brown (T2, shrapnel chest), Pte_Singh (T3, concussion), LCpl_Adams (team medic), Sgt_Fox (patrol commander), Helo_Viper_6 (helicopter), Ambulance_23 (vehicle), Role1_FOB (facility), Role2_Bastion (facility), Tourniquet_001 (treatment event), ChestSeal_001 (treatment event).

Relationships:
IED_Event_001 → atLocation → Grid_567890, atTime → 0930, involvedUnit → Patrol_Alpha
Pte_Williams → hasInjury → BilateralLegAmp, triageCategory → T1, treatedBy → LCpl_Adams
Tourniquet_001 → onPatient → Williams, atTime → 0932, performedBy → Adams
Williams → evacuatedBy → Helo_Viper_6, evacuatedTo → Role2_Bastion
Role2_Bastion → hasCapability → Surgery, hasCapability → BloodBank
Helo_Viper_6 → departedFrom → Role1_FOB, arrivedAt → Grid_567890, atTime → 0955

Missing from initial ATMIST but inferrable: time from injury to tourniquet (2 min), time from injury to surgical facility (ETA from helo arrival + transit), whether Role2 has capacity.

**Why this works:**
A single scenario generates 30+ entities and 50+ relationships across all entity types. It reveals what the schema MUST capture and what's inferrable. The "missing but inferrable" section shows where KG completion and reasoning add value.

---

### NB-R04: "Design a degradation scenario where the KG matcher finds a solution the rule-based one misses" (H1)

**Model Answer:**
"Scenario: Role 2 Alpha's only surgeon is evacuated (medical emergency). Alpha still has anaesthetist, nursing staff, surgical equipment, and blood. Role 2 Bravo has a surgeon but no ventilator (equipment failure).

Rule-based matcher: 'Patient needs surgery → find facility with surgicalCapable=true.' Alpha.surgicalCapable flips to false (no surgeon). Bravo.surgicalCapable = true but no ventilator. Rule-based: no match (neither facility meets all requirements).

KG matcher: traverses capabilities at COMPONENT level. Alpha has everything except the surgeon. Bravo has everything except the ventilator. KG suggests: evacuate the patient to Bravo for surgery (surgeon available) and cross-deck the ventilator from Alpha to Bravo, OR request surgeon replacement at Alpha.

The KG finds the solution because it reasons about COMPONENT capabilities and their combinations, not binary facility flags. The rule-based system sees two incomplete facilities; the KG sees two facilities whose components COMPLEMENT each other."

**Why this works:**
This is a genuine H1 test case where the KG's graph-based reasoning finds a solution invisible to rule-based lookup. The cross-decking insight requires reasoning across two facility subgraphs — exactly what graph traversal enables. It also demonstrates the operational reality that degraded scenarios require creative resource combination.

---

### NB-R05: "Your constraint propagation predicts surgical capability loss in 6 hours. What information does the CO need?" (H4)

**Model Answer:**
"The CO needs FOUR things, in this order:

1. **The headline**: 'Sir, at current consumption rates, we lose surgical capability at Facility Alpha in approximately 6 hours. This is driven by blood product depletion.'

2. **The cascade**: 'Without blood products, surgery cannot proceed safely. This means T1 casualties requiring surgical intervention must be routed to Facility Bravo, which adds 45 minutes to evacuation time.'

3. **The options**: (a) Emergency resupply — request blood via logistics chain, ETA 4 hours, (b) Reduce consumption — implement conservative blood management protocol, extends window to 9 hours, (c) Pre-position — begin routing T1 cases to Bravo now, before the capability loss occurs.

4. **The decision point**: 'If resupply is not confirmed within 2 hours, recommend implementing option (c) to avoid a gap in surgical coverage.'

Format: 1-page brief with a timeline visualisation showing current state → capability loss → impact on patient routing. NOT a graph output — translate the KG analysis into the language of operational planning."

**Why this works:**
It translates a KG/simulation output into military decision-support format: headline, cascade, options, decision point. The CO doesn't need to see the constraint propagation graph — they need to understand the CONSEQUENCE and the CHOICES. The 2-hour decision point creates urgency without panic.

---

### NB-R13: "Reviewer 2 says your synthetic data invalidates all results. How do you respond?"

**Model Answer:**
"Respectfully but firmly:

'We acknowledge that synthetic data is a limitation and have been transparent about this (Section X, Limitations). However, we disagree that it invalidates all results, for three reasons:

1. **Distributional fidelity**: our synthetic data is generated from MnemosyneGenerator, which uses published clinical distributions for injury types, severity, and treatment times (references). We validated distributional match using Kolmogorov-Smirnov tests (Section Y, all p > 0.05). The synthetic data has the right STATISTICAL properties even if individual instances are fictional.

2. **Relative comparison validity**: our hypotheses compare METHOD A vs METHOD B on the SAME synthetic data. Even if the data differs from reality, the relative performance comparison is valid — unless the reviewer can articulate a specific mechanism by which synthetic data would favour one method over the other. We invite this clarification.

3. **Precedent**: synthetic medical data is standard practice in health informatics research where real data is classified or privacy-restricted (references to 5 published papers using synthetic clinical data).

We additionally note that the methods are designed for deployment on real data once available. We welcome validation on operational datasets as future work and have designed the pipeline to accept real data with no architectural changes.'"

**Why this works:**
It's structured as a journal rebuttal — respectful, evidence-based, with specific section references. The three arguments are distinct: distributional fidelity, relative comparison validity, and published precedent. The invitation for the reviewer to specify HOW synthetic data biases the comparison is a strong defensive move. The future work framing is gracious without conceding the point.
