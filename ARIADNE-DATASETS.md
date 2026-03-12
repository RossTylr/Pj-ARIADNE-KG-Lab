# ARIADNE Datasets

This file defines the canonical recurring datasets for the repo. The intent is
to reuse the same synthetic examples across notebooks so each concept is learned
from a familiar graph rather than a new one every time.

All datasets should remain synthetic and unclassified.

## Storage Layout

Use `data/` with the following subdirectories:

- `data/raw/` for author-maintained source tables
- `data/processed/` for derived tables and cached transforms
- `data/text/` for synthetic corpora and extraction inputs
- `data/graphs/` for GraphML, Turtle, or GeoJSON exports
- `data/exports/` for notebook-generated outputs that do not need to be tracked

## Canonical Datasets

### 1. `comms_net_v1`

Purpose:
synthetic military communications network used across early graph notebooks.

Core files:

- `data/raw/comms_net_v1_nodes.csv`
- `data/raw/comms_net_v1_edges.csv`
- `data/graphs/comms_net_v1.graphml`

Suggested size:
15-30 nodes, 25-60 edges.

Key fields:

- nodes: `node_id`, `label`, `node_type`, `unit`, `role`, `status`, `lon`, `lat`
- edges: `source`, `target`, `link_type`, `weight`, `latency_ms`, `time_step`

Primary reuse:

- `NB-A01` through `NB-A07`
- `NB-C03`
- `NB-R08`

### 2. `casevac_kg_v1`

Purpose:
small knowledge graph around patients, assets, facilities, roles, and
constraints.

Core files:

- `data/raw/casevac_kg_v1_entities.csv`
- `data/raw/casevac_kg_v1_relations.csv`
- `data/raw/casevac_kg_v1_triples.csv`
- `data/graphs/casevac_kg_v1.ttl`

Suggested size:
40-80 entities, 120-250 triples.

Key fields:

- entities: `entity_id`, `label`, `entity_type`, `description`
- relations: `relation_id`, `predicate`, `domain`, `range`
- triples: `subject`, `predicate`, `object`, `source_note`, `confidence`

Primary reuse:

- `NB-B01` through `NB-B09`
- `NB-D03`
- `NB-R01`
- `NB-R06`

### 3. `clinical_reports_mini_v1`

Purpose:
synthetic short clinical or doctrine-style reports for entity extraction,
linking, and provenance exercises.

Core files:

- `data/text/clinical_reports_mini_v1.jsonl`
- `data/processed/clinical_reports_mini_v1_annotations.jsonl`

Suggested size:
20-30 short reports.

Key fields:

- reports: `doc_id`, `source_type`, `timestamp`, `text`
- annotations: `doc_id`, `entity`, `entity_type`, `span_start`, `span_end`

Primary reuse:

- `NB-B05`
- `NB-B06`
- `NB-D02`
- `NB-R02`
- `NB-R03`

Pre-build note:
this dataset depends on authoring synthetic, unclassified doctrine-style text.
That content should be written before the research-track extraction notebooks are
built.

### 4. `facility_match_v1`

Purpose:
bipartite capability-matching dataset for facilities, patients, and requirements.

Core files:

- `data/raw/facility_match_v1_requests.csv`
- `data/raw/facility_match_v1_facilities.csv`
- `data/processed/facility_match_v1_compatibility.csv`

Suggested size:
10-20 requests and 8-12 facilities.

Key fields:

- requests: `request_id`, `priority`, `required_capability`, `location`
- facilities: `facility_id`, `capability`, `capacity`, `location`
- compatibility: `request_id`, `facility_id`, `score`, `blocking_reason`

Primary reuse:

- `NB-A05`
- `NB-D04`
- `NB-R04`

### 5. `supply_chain_v1`

Purpose:
temporal dependency graph for disruption propagation, DAGs, and multi-echelon
logistics reasoning.

Core files:

- `data/raw/supply_chain_v1_nodes.csv`
- `data/raw/supply_chain_v1_edges.csv`
- `data/raw/supply_chain_v1_events.csv`

Suggested size:
20-40 nodes, 30-70 edges, 10-20 events.

Key fields:

- nodes: `node_id`, `node_type`, `echelon`, `capacity`
- edges: `source`, `target`, `dependency_type`, `lead_time_hours`
- events: `event_id`, `node_id`, `time_step`, `severity`, `description`

Primary reuse:

- `NB-A06`
- `NB-A07`
- `NB-D05`
- `NB-R05`
- `NB-R07`

### 6. `geospatial_corridors_v1`

Purpose:
facility and route network with coordinates for geospatial and decision-support
notebooks.

Core files:

- `data/raw/geospatial_corridors_v1_nodes.csv`
- `data/raw/geospatial_corridors_v1_edges.csv`
- `data/graphs/geospatial_corridors_v1.geojson`

Suggested size:
12-20 facilities and 20-35 corridors.

Key fields:

- nodes: `node_id`, `label`, `facility_type`, `lon`, `lat`, `status`
- edges: `source`, `target`, `route_type`, `travel_time_hours`, `risk_score`

Primary reuse:

- `NB-D06`
- `NB-R10`
- `NB-R11`
- `NB-R12`

## Build Order

Create the first three datasets before authoring more notebooks:

1. `comms_net_v1`
2. `casevac_kg_v1`
3. `clinical_reports_mini_v1`

The other datasets can be introduced as derivative views or follow-on synthetic
corpora once the foundational notebooks are underway.
