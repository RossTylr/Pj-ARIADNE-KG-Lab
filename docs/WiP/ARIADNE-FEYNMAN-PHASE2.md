# Phase 2 — Knowledge Representation & Ontology: Feynman Answers & Explainers

> Model answers for every Feynman Debrief component across NB-B01 → NB-B10

---

## NB-B01 — Triples & the Semantic Web

### Feynman Q1: "Explain triples to someone who only knows Excel — each triple is one row with three columns"

**Model Answer:**
"Open a spreadsheet. Create three columns: Subject, Relationship, Object. Each row is one fact. 'Major Smith | commands | 3 Platoon.' 'Major Smith | basedAt | Camp Bastion.' '3 Platoon | hasStrength | 30.' That's your knowledge graph — a long list of three-column rows. The magic is that any value in the Subject or Object column can appear in EITHER column in another row. '3 Platoon' is an object in row 1 but could be a subject in row 3. That's what makes it a GRAPH — the rows link to each other through shared values."

**Why this works:**
Excel is the universal data tool. Mapping triples to three columns strips all intimidation. The key insight — shared values between Subject and Object create the graph structure — is exactly right and reveals why triples are more powerful than flat tables. In a normal table, rows are independent. In a triple store, rows link to each other.

**Common misconception to avoid:**
Don't imply triples are JUST a three-column table. The relational structure (shared URIs across rows) creates a graph. A flat table with three columns is a triple store only if you TRAVERSE the connections between rows.

---

### Feynman Q2: "Take a military ORBAT and express 15 facts as triples on paper"

**Model Answer:**
1. (1_RIFLES, rdf:type, Battalion)
2. (1_RIFLES, hasCommander, Lt_Col_Harris)
3. (1_RIFLES, hasSubUnit, A_Coy)
4. (1_RIFLES, hasSubUnit, B_Coy)
5. (A_Coy, rdf:type, Company)
6. (A_Coy, hasCommander, Maj_Smith)
7. (A_Coy, hasSubUnit, 1_Platoon)
8. (1_Platoon, rdf:type, Platoon)
9. (1_Platoon, hasStrength, 30)
10. (1_Platoon, hasCommander, Lt_Brown)
11. (Lt_Col_Harris, rdf:type, Person)
12. (Lt_Col_Harris, hasRank, Lieutenant_Colonel)
13. (1_RIFLES, locatedAt, Catterick)
14. (Catterick, rdf:type, Garrison)
15. (A_Coy, hasCapability, Light_Role_Infantry)

**Why this works:**
An ORBAT is inherently hierarchical — perfect for showing how triples capture tree structures. The 15 triples include: type assertions (rdf:type), hierarchical relationships (hasSubUnit), property assignments (hasStrength), and location. This demonstrates that a single triple model handles multiple relationship types. The shared entities (A_Coy appears as both object in triple 3 and subject in triples 5-7) show graph connectivity.

**Common misconception to avoid:**
Don't try to cram multiple facts into one triple. "1_RIFLES has 4 companies" should be 4 separate hasSubUnit triples, not one triple with a list. Triples are atomic.

---

### Feynman Q3: "Why are URIs better than database IDs for knowledge graphs that need to cross organisational boundaries?"

**Model Answer:**
"A database ID like '42' is meaningless outside your database. If the US Army also has an entity '42', collision. A URI like 'http://mod.uk/units/1RIFLES' is globally unique by construction — the domain name prevents collisions. More importantly, URIs are SELF-DESCRIBING: you can dereference them (follow the link) to get more information. And they enable federation: a UK KG and a US KG can reference each other's entities by URI without any coordination beyond agreed namespaces."

**Why this works:**
It addresses three concrete problems: collision, self-description, and federation. Each maps to a real cross-organisational challenge. The mod.uk example makes the military context explicit. The comparison with database IDs makes the alternative concrete.

**Common misconception to avoid:**
Don't say URIs must be dereferenceable (clickable) URLs. URNs (like `urn:nato:stanag:2132:medevac`) are valid URIs that aren't clickable but are still globally unique. Dereferenceability is a bonus, not a requirement.

---

## NB-B02 — SPARQL Querying

### Feynman Q1: "Explain SPARQL triple patterns using a 'fill in the blank' sentence analogy"

**Model Answer:**
"SPARQL is Mad Libs for knowledge graphs. You write a sentence with blanks: '??? commands 3_Platoon.' SPARQL fills in the blank with every entity that makes the sentence true. Two blanks: '??? commands ???' gives you every commander-unit pair. The triple pattern IS the sentence with blanks — variables (the ???s) match anything, fixed values match exactly."

**Why this works:**
Mad Libs is universally known. The "fill in the blank" framing captures pattern matching perfectly. The progression from one blank to two blanks shows how queries get more general. This is genuinely how SPARQL works — triple patterns with variables are partial matches.

**Common misconception to avoid:**
Don't compare SPARQL to SQL WHERE clauses. SPARQL patterns are structurally different — they match GRAPH patterns, not row conditions. A SPARQL query with 3 triple patterns is finding a subgraph, not filtering rows.

---

### Feynman Q2: "Write 5 SPARQL queries from English questions without looking at syntax reference"

**Model Answer:**
1. "Who commands 1 Platoon?" → SELECT ?who WHERE { ?who mil:commands mil:1_Platoon }
2. "What units are at Catterick?" → SELECT ?unit WHERE { ?unit mil:locatedAt mil:Catterick }
3. "How many personnel in A Company?" → SELECT (SUM(?str) AS ?total) WHERE { mil:A_Coy mil:hasSubUnit ?plt . ?plt mil:hasStrength ?str }
4. "Which commanders are at Catterick?" → SELECT ?cmd WHERE { ?cmd mil:commands ?unit . ?unit mil:locatedAt mil:Catterick }
5. "All units and their capabilities" → SELECT ?unit ?cap WHERE { ?unit mil:hasCapability ?cap }

**Why this works:**
If you can write these without a reference, you understand SPARQL. Queries 1-2 are single-pattern. Query 3 requires aggregation across a join. Query 4 requires a two-hop traversal (commander → unit → location). Query 5 is an open-ended enumeration. Together they test: basic patterns, joins, aggregation, multi-hop, and enumeration.

**Common misconception to avoid:**
Don't over-engineer. Most operational SPARQL queries are 2-4 triple patterns. If your query has 10+ patterns, you're probably asking multiple questions disguised as one, or your schema needs restructuring.

---

### Feynman Q3: "When would you choose Cypher over SPARQL for a military knowledge graph?"

**Model Answer:**
"Choose Cypher when: (1) your team is small and most members know SQL but not RDF — Cypher's syntax is closer to SQL intuition, (2) you're prototyping and need to iterate fast without ontology formalism, (3) your KG doesn't need to federate with external systems, (4) you need strong graph pattern matching like variable-length paths — Cypher's `(a)-[:COMMANDS*1..5]->(b)` is cleaner than SPARQL property paths for most people.

Choose SPARQL when: (1) interoperability with NATO/coalition partners matters — SPARQL is a W3C standard, (2) you need to query across multiple KG endpoints (federated queries), (3) your data aligns with existing RDF vocabularies (SNOMED, UMLS, STANAGs), (4) formal reasoning and inference (OWL entailment) are required.

In practice: start with Cypher for rapid prototyping and unit-level KGs. Migrate to SPARQL when the KG needs to cross organisational boundaries."

**Why this works:**
It's a decision framework, not an opinion. Each criterion maps to a concrete situation. The "start with Cypher, graduate to SPARQL" recommendation is pragmatic and follows the same logic as the A09 Feynman ("start with property graphs, graduate to RDF").

**Common misconception to avoid:**
Don't pick based on which syntax you find prettier. The decision should be driven by interoperability requirements and team capability, not personal preference.

---

## NB-B03 — Ontology Engineering

### Feynman Q1: "Explain `rdfs:subClassOf` vs `rdf:type` using the animal kingdom"

**Model Answer:**
"'Dog subClassOf Animal' means: the CATEGORY of dogs is a subset of the CATEGORY of animals. It's about classes. 'Fido type Dog' means: the INDIVIDUAL Fido is a member of the dog category. It's about instances.

subClassOf links classes to classes: Dog → Animal → LivingThing. type links individuals to classes: Fido → Dog, Rex → Dog.

The test: can there be many of it? 'Dog' is a class (there are many dogs). 'Fido' is an instance (there's one Fido). subClassOf connects classes. type connects instances to classes. Mixing them up is like confusing the word 'chair' with a specific chair in your kitchen."

**Why this works:**
The animal kingdom is familiar to everyone. The class-vs-instance distinction is the most fundamental ontology concept, and the most commonly confused. The "can there be many of it?" test is a reliable heuristic. The chair analogy reinforces from a different angle.

**Common misconception to avoid:**
Don't say "(Fido, subClassOf, Animal)." Fido isn't a class — it's an instance. Similarly, don't say "(Dog, type, Animal)." Dog is a class, not an instance of Animal. The predicates are NOT interchangeable.

---

### Feynman Q2: "Design a 15-class ontology for a field hospital from scratch"

**Model Answer:**
1. Facility (root)
2. ClinicalArea (subClassOf Facility component)
3. Triage (subClassOf ClinicalArea)
4. Resuscitation (subClassOf ClinicalArea)
5. Surgery (subClassOf ClinicalArea)
6. Ward (subClassOf ClinicalArea)
7. Person (root)
8. Patient (subClassOf Person)
9. ClinicalStaff (subClassOf Person)
10. Surgeon (subClassOf ClinicalStaff)
11. Nurse (subClassOf ClinicalStaff)
12. Equipment (root)
13. VentilationEquipment (subClassOf Equipment)
14. SurgicalInstrument (subClassOf Equipment)
15. BloodProduct (root — not equipment, consumable)

Key design decisions: BloodProduct is NOT subClassOf Equipment because it's consumed, not reused. Patient and ClinicalStaff are both Persons but have different required properties. Surgery is a ClinicalArea, not an activity — activities would need a separate class hierarchy.

**Why this works:**
It forces real design decisions: where to split hierarchies, what NOT to subclass, where to draw the line between is-a and has-a. The BloodProduct decision (separate root, not Equipment) demonstrates that ontology design isn't just taxonomic — it's about the PROPERTIES and BEHAVIORS of classes.

**Common misconception to avoid:**
Don't make everything subClassOf one root. "Blood product is a kind of equipment" feels plausible but creates wrong inferences: equipment has a serial number, is reusable, and needs maintenance. Blood products have batch numbers, are consumed, and have expiry dates. Wrong inheritance = wrong reasoning.

---

### Feynman Q3: "Your ontology has 200 classes and nobody uses it. What went wrong?"

**Model Answer:**
"Three likely failures:

1. **Over-modelling**: You modelled the world, not the QUERIES. An ontology should be designed backward from the questions it needs to answer. If nobody asks 'what type of suture thread is in stock?', you don't need SubcutaneousSuture, AbsorbableSuture, and NonAbsorbableSuture as separate classes. Just Suture with a property.

2. **No adoption path**: You built the perfect ontology and expected people to populate it. But data entry into 200 classes is painful. You needed automated extraction (B05) or migration scripts from existing systems. The ontology was right but the data pipeline was missing.

3. **Expert-driven, not user-driven**: Domain experts love taxonomic completeness. Users love answerable questions. The ontology was designed by the person who knows the most about the domain, not the person who needs to QUERY it. The expert added 150 classes that distinguish things no query will ever differentiate."

**Why this works:**
It identifies three genuinely different failure modes: scope (too much modelled), process (no data pipeline), and stakeholder (wrong designer). Each has a different fix: reduce scope, build ETL, or redesign around user queries. The suture example makes over-modelling concrete. The "designed backward from queries" principle is the single most important ontology design rule.

**Common misconception to avoid:**
Don't assume the problem is the ontology quality. A technically perfect ontology that nobody populates with data is worth zero. Adoption is a design requirement, not an afterthought.

---

## NB-B04 — Schema Design for Domain KGs

### Feynman Q1: "Explain reification to someone who understands spreadsheets"

**Model Answer:**
"In a spreadsheet, you might have a row: Patient | TreatedBy | Medic. But you also want to record WHEN the treatment happened and WHAT treatment it was. You can't add columns to a three-column triple store. Reification is the workaround: you create a NEW row that represents the treatment EVENT itself, and then describe that event: (Treatment_001, treatedPatient, Cpl_Jones), (Treatment_001, treatedBy, LCpl_Adams), (Treatment_001, atTime, 0933), (Treatment_001, treatmentType, tourniquet). You've turned the relationship INTO an entity so you can attach properties to it."

**Why this works:**
The "you can't add columns" constraint is the genuine reason reification exists in RDF — triples are fixed at three columns. The solution (promote the relationship to an entity) is elegant and maps directly to how events are modelled in databases (event tables with foreign keys). The spreadsheet user will immediately recognise this as "adding a lookup table."

**Common misconception to avoid:**
Don't present reification as an ugly hack. It's a fundamental design pattern for event modelling. Most real-world facts are events with context (who, when, where, how). Reification is HOW you model rich events in a triple-based system.

---

### Feynman Q2: "Design a schema for a 9-liner MEDEVAC request"

**Model Answer:**
The 9-liner has 9 standardised fields. Each maps to the schema:

Line 1 (Location): → (Request, hasPickupLocation, GridRef)
Line 2 (Frequency/Callsign): → (Request, hasCallsign, "Valor 6")
Line 3 (Patients by precedence): → (Request, hasCasualty, Casualty_N), (Casualty_N, hasPrecedence, Urgent/Priority/Routine)
Line 4 (Special equipment): → (Request, requiresEquipment, Hoist/Ventilator/etc)
Line 5 (Patients by type): → (Casualty_N, hasType, Litter/Ambulatory)
Line 6 (Security at pickup): → (Request, hasSecurityStatus, Secure/Hostile/etc)
Line 7 (Marking method): → (Request, hasMarkingMethod, Smoke/Panel/etc)
Line 8 (Patient nationality): → (Casualty_N, hasNationality, UK/US/Coalition/Civilian)
Line 9 (Terrain/obstacles): → (Request, hasTerrainDescription, "Open field, no obstacles")

The Request entity is the reification node — it represents the event of requesting evacuation and connects to all 9 lines.

**Why this works:**
The 9-liner is already structured — mapping it to a schema reveals that military forms ARE implicit ontologies. The Request entity as reification node ties all 9 fields together. The mix of enumerations (precedence: Urgent/Priority/Routine) and free text (terrain description) reflects real data modelling challenges.

**Common misconception to avoid:**
Don't flatten the 9-liner into properties of the Patient. The request is about the EVACUATION EVENT, not the patient. Multiple patients can be in one 9-liner. The Request entity is the anchor, not the Patient.

---

### Feynman Q3: "You need to add 'Prolonged Field Care duration' to your CASEVAC KG. What's your migration plan?"

**Model Answer:**
"This is an ADDITIVE change — adding a new property to existing entities. That's the safest kind of schema evolution.

Step 1: Add the property definition to the ontology: (mil:pfcDuration, rdf:type, owl:DatatypeProperty), (mil:pfcDuration, rdfs:domain, mil:CasualtyEvent), (mil:pfcDuration, rdfs:range, xsd:duration).

Step 2: Update SHACL shapes — add pfcDuration as OPTIONAL (not required) to CasualtyEvent shapes. This means existing events without PFC duration remain valid.

Step 3: Backfill where possible — if existing events have timestamps that allow PFC duration to be computed (time from injury to facility arrival), generate the triples programmatically.

Step 4: Update query templates — any query about treatment timelines should now include pfcDuration.

I would NOT make it required immediately — that would invalidate all existing CasualtyEvents. Make it optional, backfill what you can, and transition to required once coverage exceeds 90%."

**Why this works:**
It demonstrates schema evolution best practice: additive changes first, backward compatibility preserved, gradual migration. The "optional → backfill → required" progression is how production schemas evolve. The SHACL update shows awareness of validation implications.

**Common misconception to avoid:**
Don't make new properties required on day one. That breaks all existing data. Additive + optional is always safe. Required comes later, once data completeness allows it.

---

## NB-B05 — KG Construction from Text

### Feynman Q1: "Explain NER using a highlighter pen analogy"

**Model Answer:**
"Imagine reading a clinical report with four different coloured highlighters. Every time you see a person's name, you highlight it in yellow. Every injury gets green. Every treatment gets blue. Every facility gets pink. When you're done, the page is a rainbow of highlighted entities. That's NER — the model is the highlighter, and the colours are entity types. The tricky part is: 'left thigh' is an anatomy term, not a location. 'Adams' is a person, not a city. The highlighter has to understand CONTEXT to pick the right colour."

**Why this works:**
The highlighter analogy is visual and tactile — you can imagine doing it. The multi-colour aspect captures entity typing. The "Adams" ambiguity example introduces the hardest part of NER (context-dependent disambiguation) without jargon. The analogy extends naturally: overlapping highlights = nested entities, missed highlights = recall errors, wrong colour = type errors.

**Common misconception to avoid:**
Don't describe NER as "finding important words." NER finds SPECIFIC entity types, not vaguely important content. "The" is important (it's the most common English word) but it's never an entity. NER is classification of text spans into predefined categories.

---

### Feynman Q2: "Take a paragraph from a field report and manually extract all triples before running the pipeline"

**Model Answer:**
Report: "At 0845, 2 Section came under effective enemy fire at Grid 123456. Pte Williams sustained shrapnel injuries to the right arm and torso. Cpl Davis applied a field dressing and requested CASEVAC via radio. The section withdrew to cover 200m south."

Manual extraction:
1. (2_Section, underFireAt, Grid_123456)
2. (Engagement_001, atTime, 0845)
3. (Engagement_001, involvedUnit, 2_Section)
4. (Pte_Williams, sustainedInjury, Shrapnel_RightArm)
5. (Pte_Williams, sustainedInjury, Shrapnel_Torso)
6. (Cpl_Davis, appliedTreatment, FieldDressing_001)
7. (FieldDressing_001, treatedPatient, Pte_Williams)
8. (Cpl_Davis, requestedCASEVAC, CASEVAC_Request_001)
9. (2_Section, withdrewTo, Grid_123456_200mS)

Triples I'm unsure about: Should "effective enemy fire" be an entity? Should "radio" be the method on the CASEVAC request? Manual extraction reveals ambiguities that automated pipelines will ALSO struggle with.

**Why this works:**
Extracting manually before running the pipeline calibrates your expectations. You discover the ambiguities and judgment calls that affect recall and precision. The "unsure" triples are the honest part — they mark exactly where extraction quality depends on design decisions, not algorithm quality.

**Common misconception to avoid:**
Don't extract only the "obvious" triples. The value of manual extraction is finding the HARD cases — implied entities ("enemy" is never named), spatial reasoning ("200m south"), and events that require reification (the engagement, the treatment). These are what pipelines miss.

---

### Feynman Q3: "Your LLM extraction pipeline has 0.92 precision but 0.61 recall. What do you do?"

**Model Answer:**
"High precision, low recall means: when the pipeline extracts a triple, it's almost always correct — but it misses 39% of the triples that are actually there. The pipeline is CAUTIOUS.

Three interventions, in order of effort:

1. **Lower the extraction threshold**: if the LLM is assigning confidence scores and you're filtering at 0.8, try 0.6. You'll extract more triples (higher recall) at the cost of some precision. Check if the precision drop is acceptable.

2. **Improve prompt coverage**: the LLM is probably missing entire CATEGORIES of triples. Compare missed triples to extracted ones — if all the misses are temporal triples ('at 0845'), add explicit temporal extraction examples to the prompt. Recall failures are usually systematic, not random.

3. **Add a second-pass extraction**: run a targeted prompt on text that the first pass flagged as entity-containing but didn't extract relations from. The first pass found the entities; the second pass finds relationships the first missed.

I would NOT try to extract everything in one pass. A two-pass approach (broad extraction → targeted gap-filling) typically outperforms a single aggressive prompt."

**Why this works:**
It correctly diagnoses the asymmetry (cautious pipeline) and proposes three interventions at different effort levels. The "systematic, not random" insight is key — recall failures cluster by type. The two-pass recommendation is practical and well-established in information extraction.

**Common misconception to avoid:**
Don't blindly lower the threshold. That's a precision-recall trade-off, not a free improvement. Instead, understand WHY recall is low (which triple types are missing?) and address the root cause.

---

## NB-B06 — Entity Resolution & Linking

### Feynman Q1: "Explain entity resolution to a librarian"

**Model Answer:**
"You receive the same book from three different donors. One has the dust jacket with the full title. One has a library stamp with a shortened title. One has a sticker with a different ISBN but it's clearly the same edition. Your job is to recognise these are the same book, merge the catalogue entries, and keep the best metadata from each copy. That's entity resolution: recognising that different records refer to the same real-world entity, and merging them intelligently."

**Why this works:**
Librarians deal with deduplication daily — duplicate catalogue entries, variant editions, and metadata conflicts. The three-donor scenario captures the three key challenges: different identifiers (ISBN vs title), different completeness (dust jacket vs stamp), and the merge decision (keep best metadata). It's a real problem they've already solved manually.

**Common misconception to avoid:**
Don't say entity resolution is just "finding duplicates." It's finding duplicates AND deciding how to merge them. The merge policy (which record's metadata wins?) is as important as the matching.

---

### Feynman Q2: "Given 30 messy entity names, cluster them into canonical entities by hand"

**Model Answer:**
Strategy: sort alphabetically first (brings similar strings together), then group by visual similarity and domain knowledge.

Example clusters from military medical data:
- {"Cpl J. Davis", "Corporal Davis", "Davis, J (Cpl)", "CPL DAVIS J"} → canonical: "Cpl J. Davis"
- {"Role 2 Afgh", "R2 Afghanistan", "Role 2 Medical Treatment Facility"} → canonical: "Role 2 MTF (Afghanistan)"
- {"tourniquet", "TQ", "CAT tourniquet", "combat application tourniquet"} → canonical: "Combat Application Tourniquet (CAT)"

Decision rules used:
- Rank/title abbreviations are standardised (Cpl, not CPL or Corporal)
- Most specific name wins (CAT tourniquet > tourniquet > TQ)
- Official designation preferred ("Role 2 MTF" is doctrine-correct)

**Why this works:**
Manual clustering reveals the judgment calls that automated systems must make. The decision rules (most specific, official designation) are exactly the policy decisions you need to encode in your resolution algorithm. Doing it by hand first means you can verify the automated system against YOUR decisions.

**Common misconception to avoid:**
Don't cluster purely by string similarity. "CAT" and "combat application tourniquet" have zero string overlap but are the same entity. Domain knowledge (acronym expansion) is essential. Purely algorithmic approaches miss these.

---

### Feynman Q3: "Two entities have 0.87 similarity but different UMLS codes. Merge or not?"

**Model Answer:**
"Do NOT merge automatically. Different UMLS codes means the medical terminology system considers them distinct concepts — even if the names are very similar. Examples where this matters:

- 'Myocardial infarction' and 'Myocardial ischemia' — similar names, different conditions, different treatment
- 'Left knee' and 'Left knee joint' — similar names, different anatomical specificity
- 'Tourniquet application' and 'Tourniquet removal' — similar names, opposite procedures

The 0.87 string similarity is a signal that they MIGHT be the same, but UMLS codes are a more authoritative source. I would: (1) flag these for manual review, (2) check if one UMLS code is a child of the other (hierarchical relationship, not identity), (3) check if they're `skos:relatedMatch` in UMLS — related but not identical.

Only merge if manual review confirms they're truly the same entity with misassigned UMLS codes (which does happen in messy extraction pipelines)."

**Why this works:**
It prioritises authoritative sources (UMLS) over string similarity — the right decision for medical terminology. The examples demonstrate that similar names ≠ same concept with life-or-death consequences. The hierarchical check (parent-child vs identity) shows sophisticated ontological thinking. The "flag for manual review" recommendation is pragmatic.

**Common misconception to avoid:**
Don't trust string similarity over domain-specific identifiers. In medical terminology, near-synonyms with different clinical meanings are common. The knowledge base is more reliable than surface-level matching.

---

## NB-B07 — Knowledge Graph Completion

### Feynman Q1: "Explain the open-world assumption using an address book"

**Model Answer:**
"Your address book doesn't have your dentist's phone number. Does that mean your dentist doesn't have a phone? Of course not — it means you haven't written it down yet. That's the open-world assumption: absence from the knowledge base means UNKNOWN, not FALSE.

A database uses the closed-world assumption: if the dentist's number isn't in the database, the system returns 'no phone number' — treated as fact. A knowledge graph uses the open-world assumption: 'no phone number recorded' — a gap to potentially fill.

This matters because KG completion EXPLOITS the open-world assumption. 'Facility X has no recorded surgical capability' might mean it genuinely lacks surgery, OR it might mean nobody recorded it yet. Completion models distinguish these cases using structural patterns."

**Why this works:**
The address book is familiar, the dentist example is concrete, and the distinction between "doesn't have" and "not written down" is immediately clear. The database comparison grounds the abstract assumption in familiar technology. The KG completion connection shows WHY the assumption matters practically.

**Common misconception to avoid:**
Don't say the OWA means "everything might be true." It means ABSENT facts are unknown. Facts that ARE in the graph are still taken as true (or as true as their provenance indicates). The OWA is about the MISSING data, not the present data.

---

### Feynman Q2: "Given a 30-triple KG with 5 removed triples, predict which are missing using only graph structure"

**Model Answer:**
Look for structural patterns:

1. **Symmetry**: if (A, friendOf, B) exists, look for (B, friendOf, A). If the reverse is missing, it's likely a gap.

2. **Transitivity**: if (A, locatedIn, B) and (B, locatedIn, C) exist, look for (A, locatedIn, C).

3. **Type completeness**: if all entities of type X have a 'locatedAt' property except one, that one probably has a missing location triple.

4. **Compositional patterns**: if (A, commands, B) and (A, locatedAt, C), look for (B, locatedAt, C) — units are typically co-located with their commanders.

5. **Degree anomalies**: if most facilities have 3-5 capability triples but one has only 1, it likely has missing capabilities.

**Why this works:**
Each prediction strategy corresponds to a real KG completion method: symmetry/transitivity → rule-based, type completeness → schema-guided, compositional → path-based, degree anomalies → statistical. Doing this by hand builds intuition for what automated completion actually does.

**Common misconception to avoid:**
Don't just look for "nodes with few edges." Not every low-degree node is incomplete — some genuinely have few relationships. Use typed expectations (all facilities SHOULD have capabilities) not global degree statistics.

---

### Feynman Q3: "Your completion model suggests that Facility X has surgical capability, but it doesn't. What went wrong?"

**Model Answer:**
"The model made a false positive. Three likely causes:

1. **Pattern generalisation**: most facilities with Facility X's other capabilities (blood products, ICU beds, CT scanner) DO have surgical capability. The model learned 'if these capabilities → probably surgical' — a reasonable but incorrect generalisation for this specific facility. It might be a diagnostic-only facility with no surgical theatre.

2. **Missing negative evidence**: the training data had no explicit 'does not have' triples. The model only saw presence/absence, and treated absence as unknown (OWA). If you had (Facility_X, lacksCapability, Surgery), the model would have evidence against the prediction.

3. **Embedding neighbourhood**: Facility X's embedding is close to surgical facilities because of shared structural patterns. The model can't distinguish 'similar to surgical facilities' from 'IS a surgical facility.'

Fix: add explicit negative triples for known capability gaps. Or add a validation layer that checks predictions against hard constraints (e.g., 'surgical capability requires registered surgeon on staff')."

**Why this works:**
It identifies three distinct failure modes with different fixes. The first is statistical (over-generalisation), the second is data (missing negatives), the third is representational (embedding similarity ≠ identity). The fix recommendations are concrete and complementary.

**Common misconception to avoid:**
Don't blame the model for making predictions consistent with the data. If the data says "facilities like X usually have surgery," the prediction is REASONABLE. The error is in the data (missing negative evidence) or the deployment (no validation layer), not necessarily the model.

---

## NB-B08 — Validation & Quality

### Feynman Q1: "Explain SHACL shapes using a form with required fields"

**Model Answer:**
"You know online forms with red asterisks on required fields? And dropdown menus that only let you pick valid options? SHACL shapes are the same thing for knowledge graphs. A shape says: 'Every Patient entity MUST have a triageCategory (required field), and the triageCategory MUST be one of T1, T2, T3, T4 (dropdown constraint), and there must be EXACTLY ONE triageCategory per patient (no duplicates).' When data enters the KG, SHACL checks every entity against its shape and flags violations."

**Why this works:**
Online forms are universal. The red asterisk = required property, dropdown = value constraint, exactly one = cardinality. The mapping is precise. The "flags violations" framing shows SHACL is a VALIDATOR, not a preventer — data can enter, but violations are caught.

**Common misconception to avoid:**
Don't say SHACL prevents bad data from entering. SHACL VALIDATES — it reports violations. Whether you reject or flag is your application logic. Some systems accept invalid data with warnings; others reject. SHACL provides the report, not the policy.

---

### Feynman Q2: "Write 5 SHACL shapes for the CASEVAC ontology from B04"

**Model Answer:**
1. **Patient shape**: must have exactly 1 triageCategory (value in {T1,T2,T3,T4}), at least 1 injuryType, at most 1 GCS score (integer 3-15)
2. **Facility shape**: must have exactly 1 role (value in {1,2,3,4}), at least 1 hasCapability, must have coordinates (lat/lon)
3. **Transport shape**: must have exactly 1 vehicleType, exactly 1 capacity (integer > 0), must have currentLocation
4. **CASEVAC Request shape**: must have exactly 1 pickupLocation, at least 1 hasCasualty (linking to Patient), exactly 1 requestTime
5. **Treatment shape**: must have exactly 1 treatmentType, exactly 1 treatedPatient (linking to Patient), exactly 1 performedBy (linking to Person)

**Why this works:**
Each shape encodes real operational constraints: a patient can't have 2 triage categories simultaneously, a facility without coordinates can't be used for route planning, a transport with 0 capacity is useless. The shapes aren't arbitrary validation — they encode DOMAIN INVARIANTS that, if violated, break downstream reasoning.

**Common misconception to avoid:**
Don't make all properties required. Some properties are genuinely optional (a patient may not have a GCS score if assessment wasn't possible). Over-constraining shapes means valid real-world scenarios fail validation.

---

### Feynman Q3: "Your KG passes all SHACL validation but gives wrong answers. What's missing?"

**Model Answer:**
"SHACL validates STRUCTURE, not TRUTH. Three things SHACL can't catch:

1. **Factually wrong but structurally valid**: (Facility_X, hasCapability, Surgery) passes the shape check — it has the right type, the right format. But if Facility X lost its surgical team last week, the triple is FALSE. SHACL can't check factual currency.

2. **Semantically inconsistent**: (Patient_A, triageCategory, T1) AND (Patient_A, triageCategory, T3) — if both are in the KG at different timestamps and your shape allows temporal triples, both pass individually. But they're contradictory at the same point in time. SHACL doesn't do temporal consistency checking.

3. **Incomplete but valid**: your KG has 100 facilities but is missing 20 that actually exist. Every recorded facility passes SHACL. But queries return incomplete results. SHACL validates what's PRESENT, not what's ABSENT.

You need: provenance checking (is the source current?), consistency rules (detect contradictions), and coverage metrics (what fraction of expected entities are present?) — in addition to SHACL."

**Why this works:**
It precisely delineates SHACL's scope: structural validation only. Each example is a different type of failure that SHACL can't catch: factual incorrectness, semantic inconsistency, and incompleteness. The three additional checks (provenance, consistency, coverage) map to B09, B03, and B08's own coverage metrics.

**Common misconception to avoid:**
Don't treat SHACL validation passing as "the KG is correct." SHACL is necessary but not sufficient. A structurally perfect, factually wrong KG is dangerous — it looks trustworthy.

---

## NB-B09 — Provenance & Lineage

### Feynman Q1: "Explain provenance using a news article — 'sources say' vs 'confirmed by' vs 'unverified reports'"

**Model Answer:**
"Every triple in your KG has a provenance equivalent to a news attribution. 'Two anonymous sources say Russia has moved troops' is low confidence — no named source, no verification. 'Pentagon spokesperson confirmed troop movements' is high confidence — named, official source. 'Unverified social media reports of troop movements' is lowest — unknown source, no verification, possible misinformation.

In KG terms: (troop_movement, reportedBy, anonymous) with confidence 0.3. (troop_movement, confirmedBy, pentagon_spokesperson) with confidence 0.9. (troop_movement, claimedIn, social_media_post) with confidence 0.1.

The SAME fact with different provenance should lead to different decisions. A CO acts on a Pentagon confirmation. They investigate an anonymous report. They ignore an unverified social media claim. Provenance isn't metadata — it's decision-relevant information."

**Why this works:**
News attribution is something everyone evaluates daily. The three-tier example (anonymous → confirmed → unverified) maps exactly to confidence scoring. The decision-relevance point — same fact, different action — shows WHY provenance matters operationally, not just academically.

**Common misconception to avoid:**
Don't store provenance and then ignore it in queries. If every query returns triples regardless of confidence, you've done the work of provenance tracking with none of the benefit. Queries should filter or rank by confidence.

---

### Feynman Q2: "Take 10 triples and assign provenance metadata — which would you trust for a CASEVAC decision?"

**Model Answer:**
1. (Role2, hasCapability, Surgery) — Source: official ORBAT, 7 days old, confidence 0.95 → **TRUST**
2. (Helo_01, currentLocation, Grid_789) — Source: BFT tracker, 5 min old, confidence 0.99 → **TRUST**
3. (Cpl_Jones, injuryType, GSW_Thigh) — Source: radio ATMIST, 15 min old, confidence 0.85 → **TRUST with caution** (radio reports can be inaccurate under fire)
4. (Route_Alpha, status, passable) — Source: patrol report, 6 hours old, confidence 0.70 → **VERIFY** (roads change rapidly)
5. (Role2, bloodStock, 20_units) — Source: daily return, 18 hours old, confidence 0.60 → **VERIFY** (blood is consumed constantly)
6. (Enemy, position, Grid_456) — Source: SIGINT, 2 hours old, confidence 0.75 → **USE but don't rely solely**
7. (Cpl_Jones, GCS, 14) — Source: paramedic assessment, 10 min old, confidence 0.90 → **TRUST**
8. (Weather, ceiling, 500ft) — Source: met report, 1 hour old, confidence 0.80 → **TRUST for planning** (weather changes)
9. (Role1, overwhelmed, true) — Source: unit SITREP, 30 min old, confidence 0.85 → **TRUST**
10. (Bridge_Alpha, capacity, 40_tonnes) — Source: engineer assessment, 3 months old, confidence 0.50 → **VERIFY** (may have been damaged)

Decision rule: for CASEVAC, trust anything above 0.80 confidence and less than 30 minutes old. Verify anything 0.60-0.80 or older than 1 hour. Reject anything below 0.50 for life-critical decisions.

**Why this works:**
It combines THREE provenance dimensions: source reliability, recency, and domain-specific decay rate. Blood stock decays faster than bridge capacity. Radio reports under fire are less reliable than BFT tracks. The decision rules are operationally realistic — you can't verify everything, so you triage the provenance itself.

**Common misconception to avoid:**
Don't use a single confidence number without considering recency. A triple with 0.95 confidence from 6 months ago may be less trustworthy than one with 0.75 confidence from 5 minutes ago. Confidence and recency are independent dimensions.

---

### Feynman Q3: "Your KG says a facility has O-negative blood. The triple is 72 hours old. Do you trust it?"

**Model Answer:**
"No, not for a CASEVAC decision. O-negative blood has a high consumption rate — it's the universal donor type, used first in emergencies. In 72 hours, a busy facility could have consumed its entire stock. The triple's AGE relative to the entity's RATE OF CHANGE is the key metric.

Compare: '72 hours old: facility has surgical capability' — probably still true (surgeons don't disappear overnight). '72 hours old: facility has O-neg blood' — probably stale (blood is consumed or expires).

My action: use the triple as a PRIOR (this facility probably has some O-neg) but verify via radio before routing a patient there. In KG terms: decay the confidence based on entity type's volatility. Stable properties (capabilities, location): slow decay. Consumable properties (blood, morphine, fuel): fast decay. The KG should enforce this as a temporal confidence model, not rely on users to remember which properties go stale."

**Why this works:**
It introduces the crucial concept of VOLATILITY-DEPENDENT trust decay. Not all triples age at the same rate. The surgical capability comparison makes this vivid. The practical recommendation (use as prior, verify before acting) is exactly how a competent operator would handle uncertain information. The system design recommendation (automated decay) shows engineering thinking.

**Common misconception to avoid:**
Don't apply uniform staleness rules to all triples. A 72-hour-old triple about a building's location is fine. A 72-hour-old triple about blood stock is dangerous. The entity's rate of change determines the decay function.

---

## NB-B10 — Multi-Modal Knowledge Graphs

### Feynman Q1: "Explain multi-modal KGs using a police investigation board"

**Model Answer:**
"Picture the board in a detective show. Photos of suspects, phone records, bank statements, a map with pins, handwritten notes on Post-its. String connects a photo to a phone record to a location. That board IS a multi-modal knowledge graph — photos (image modality), phone records (structured data), bank statements (tabular data), map pins (geospatial), notes (text). Each modality contributes different TYPES of evidence, but the strings (relationships) connect them into one picture.

Now imagine digitising that board. Each piece of evidence becomes nodes and triples. The photo → facial recognition → entity. The phone record → caller/callee → entities. The bank statement → transactions → entities. The map pin → location → spatial triple. The string → relationship. What was a physical board with string becomes a queryable knowledge graph: 'Show me all people connected to Location X through phone calls OR bank transactions OR photos.'"

**Why this works:**
The investigation board is visual, familiar, and perfectly captures multi-modality. Each evidence type is a different data modality. The string-as-relationship metaphor IS the knowledge graph. The digitisation step shows the transformation from physical to computational. The final query demonstrates why you'd bother — cross-modal queries are the payoff.

**Common misconception to avoid:**
Don't think multi-modal means "all data in one format." Each modality retains its native representation — images stay as images, tables stay as tables. The KG provides the LINKING layer that connects across modalities. You don't convert photos to text — you extract entities from photos and link them to the same entities found in text.

---

### Feynman Q2: "Given 4 heterogeneous data sources about the same operation, sketch the unified graph"

**Model Answer:**
Sources:
1. SITREP text: "A Coy engaged enemy at Grid 123456 at 0900"
2. BFT track data: Callsign VALOR-6 at Grid 123458 at 0855, Grid 123456 at 0900
3. Casualty spreadsheet: Pte Williams, GSW right arm, T2, assigned to Role 2
4. Facility GIS layer: Role 2 at Grid 789012, surgical capability

Unified graph sketch:
- A_Coy (from source 1) = VALOR-6 (from source 2) → entity resolution!
- Grid 123456 (from sources 1+2) links engagement to BFT position → temporal confirmation
- Pte_Williams (source 3) → injured at engagement location (inferred from Grid + time)
- Role 2 (source 3 assignment) = Role 2 at Grid 789012 (source 4) → entity resolution
- Evacuation route: Grid 123456 → Grid 789012 (derived from patient assignment + facility location)

The unified graph contains entities and relationships that NO SINGLE SOURCE had: the evacuation route, the temporal confirmation of the engagement, and the link between the casualty and the specific engagement event.

**Why this works:**
It demonstrates the emergent value of multi-modal fusion — the unified graph contains MORE information than the sum of its parts. The entity resolution across sources (A_Coy = VALOR-6) is the critical step that makes fusion work. The inferred evacuation route shows that cross-modal reasoning creates new knowledge.

**Common misconception to avoid:**
Don't just dump all four sources into one graph without entity resolution. Without resolving A_Coy = VALOR-6 and Role 2 (spreadsheet) = Role 2 (GIS), you have four disconnected subgraphs that happen to be in the same database. The resolution IS the fusion.

---

### Feynman Q3: "Which modality is most likely to introduce errors into your KG, and why?"

**Model Answer:**
"Text. By a significant margin. Three reasons:

1. **Ambiguity**: 'The patient was taken to the nearest facility' — which facility? Text requires interpretation. A GPS coordinate or spreadsheet cell is unambiguous.

2. **Extraction quality**: NER and relation extraction from text are 60-90% accurate. Tabular import is ~99% (just schema mapping). Geospatial import is ~99% (coordinate transformation). Text extraction is the weakest link in any multi-modal pipeline.

3. **Incompleteness**: text often implies rather than states. 'Tourniquet applied' doesn't say who applied it, when, or which limb (unless the surrounding context specifies). Tabular data has explicit fields that are either filled or empty — you know what's missing. Text hides its gaps in ambiguity.

Mitigation: validate text-derived triples against structured sources. If the text says 'patient taken to Role 2' and the spreadsheet confirms the same patient at Role 2, the text-derived triple is corroborated. Cross-modal validation is the best defense against text-introduced errors."

**Why this works:**
It quantifies the reliability difference (60-90% vs ~99%) and identifies three specific mechanisms: ambiguity, extraction quality, and incompleteness. The cross-modal validation recommendation turns the multi-modal setup from a liability (more error sources) into an asset (corroboration across sources).

**Common misconception to avoid:**
Don't assume text is unreliable and should be avoided. Text contains the RICHEST knowledge — clinical observations, tactical assessments, decision rationale — that no structured format captures. The answer isn't to exclude text; it's to validate it rigorously.
