# 03 — Data model

**Status: Proposed logical and physical schema, grounded in the inspected workbook.** No tables have been created. Existing workbook IDs survive migration.

## Modeling rules

A company is any organization, including a studio, publisher, association or service provider. Roles are many-to-many classifications; an organization can develop, publish and supply services simultaneously. A source-listed office is not automatically a headquarters. A person's appointment is a relationship, not a permanent attribute of that person. A portfolio association is not automatically a developer credit.

Stable identity keys and version keys have different jobs. Relationships reference stable identity keys. An analytical snapshot can additionally capture a version key when the warehouse state at publication matters. Source timestamps do not automatically locate a fact in historical business time.

## Domain ERD

The same model is shown in four smaller views so labels stay readable. Shared entities connect the views; splitting the diagrams does not change the schema or relationships.

**For zooming:** download the [full vector PDF](diagrams/domain-erd.pdf) and open it in a PDF viewer. The [SVG](diagrams/domain-erd.svg) also stays sharp when enlarged. The [editable Mermaid source](diagrams/domain-erd.mmd) contains the complete diagram.

Cardinality: one parent can have zero or many child records. Each child requires one parent unless its parent end is marked optional. An event participation record may identify a company, a person, or both; at least one is required.

### Organizations and people

~~~mermaid
erDiagram
  direction LR
  COMPANY ||--o{ COMPANY_HISTORY : accepted_states
  COMPANY ||--o{ COMPANY_LOCATION_HISTORY : has
  COMPANY ||--o{ COMPANY_ROLE_HISTORY : classified_as
  COMPANY ||--o{ ORGANIZATION_ROLE_HISTORY : appoints
  PERSON ||--o{ PERSON_HISTORY : accepted_states
  PERSON ||--o{ ORGANIZATION_ROLE_HISTORY : holds
  COMPANY ||--o{ COMPANY_RELATIONSHIP_HISTORY : from_company
  COMPANY ||--o{ COMPANY_RELATIONSHIP_HISTORY : to_company
~~~

### Games and releases

~~~mermaid
erDiagram
  direction TB
  COMPANY ||--o{ GAME_CREDIT : credited
  GAME ||--o{ GAME_HISTORY : accepted_states
  GAME ||--o{ GAME_CREDIT : credits
  GAME ||--o{ GAME_RELEASE : released_as
  GAME_RELEASE ||--o{ GAME_RELEASE_HISTORY : states
~~~

### Events and participation

~~~mermaid
erDiagram
  direction TB
  EVENT_SERIES ||--o{ EVENT_EDITION : editions
  EVENT_EDITION ||--o{ EVENT_EDITION_HISTORY : accepted_states
  EVENT_EDITION ||--o{ EVENT_PARTICIPATION : has
  COMPANY o|--o{ EVENT_PARTICIPATION : company_context
  PERSON o|--o{ EVENT_PARTICIPATION : person_context
  EVENT_EDITION ||--o{ SESSION : schedules
  SESSION ||--o{ SESSION_SPEAKER : lists
  PERSON ||--o{ SESSION_SPEAKER : speaks
~~~

### Industry metrics

~~~mermaid
erDiagram
  direction TB
  METRIC_DEFINITION ||--o{ METRIC_OBSERVATION : defines
  EVENT_EDITION o|--o{ METRIC_OBSERVATION : event_scope
~~~

## Evidence and identity ERD

~~~mermaid
erDiagram
  SOURCE ||--o{ SOURCE_OBSERVATION : supports
  INGESTION_RUN ||--o{ SOURCE_OBSERVATION : captures
  SOURCE ||--o{ SOURCE_RIGHTS_HISTORY : rights_decisions
  SOURCE_OBSERVATION ||--o{ CLAIM : contains
  ENTITY ||--o{ CLAIM : subject
  CLAIM ||--o{ ATTRIBUTE_SELECTION : selected_for
  ENTITY ||--o{ ENTITY_ALIAS : aliases
  ENTITY ||--o{ EXTERNAL_ID : identifies
  ENTITY ||--o{ SOURCE_RECORD_MAP : reconciles
  ENTITY ||--o{ ENTITY_MERGE : retired_or_survivor
  DATASET_RELEASE ||--o{ RELEASE_LINEAGE : includes
  SOURCE_OBSERVATION ||--o{ RELEASE_LINEAGE : traces
~~~

ENTITY is a logical typed reference union of company/person/game/event/etc., not a mandatory extra entity table. BigQuery cannot enforce polymorphic references; validation resolves each entity_type or target_type against its allowed parent table.

## Types, keys and common fields

STRING for stable IDs, version hashes, URLs, code lists and ISO market/country codes; INT64 for counts and years; NUMERIC for exact reported decimal values; BOOL for flags; DATE for date-only claims; TIME for local session clock time; TIMESTAMP for UTC warehouse events; JSON for raw structured evidence; ARRAY<STRING> for linked observation IDs. Preserve multilingual raw strings.

Unless explicitly indicated, a column is nullable. Primary identities, foreign keys called required, audit timestamps and acceptance metadata are NOT NULL in published tables. “Unique” below means a mandatory quality invariant, not an enforced database constraint. BigQuery primary/foreign keys are not enforced; inaccurate declarations can affect query correctness, so defer declarations until validated ([BigQuery key behavior](https://docs.cloud.google.com/bigquery/docs/primary-foreign-keys)).

All identity/record tables carry created_at TIMESTAMP and updated_at TIMESTAMP. created_at is warehouse creation, not a company's founding date. Imported source audit values live in Bronze or source_created_at/source_updated_at, never overwrite warehouse audit semantics.

**History H(K)** expands to:

| Column | Type | Meaning |
|---|---|---|
| version_sk | STRING required, unique | SHA-256 of typed stable key + immutable acceptance run identity |
| K | STRING required | Stable company_id, person_id, release_id, location_id, etc. |
| valid_from | TIMESTAMP required | Start of warehouse accepted state |
| valid_to | TIMESTAMP nullable | Exclusive end; null means open |
| is_current | BOOL required | Exactly equivalent to valid_to IS NULL |
| is_deleted | BOOL required | Accepted tombstone, not a reported company closure |
| business_valid_from / business_valid_to | DATE nullable | Source-supported business period, independent of warehouse interval |
| date_basis | STRING required | effective_date_unknown, reported_start_date, reported_end_date, etc. |
| attr_hash / hash_schema_version | STRING required | Canonical tracked-content hash and encoding version |
| run_id / accepted_by | STRING required | Accepting run and policy/steward |
| observation_ids | ARRAY<STRING> required | Evidence links; may be empty only for administrative tombstones with audit justification |

In the company SQL example the business-date columns use the explicit names source_effective_from/source_effective_to. Those names mean the same thing as business_valid_from/business_valid_to in the generic history template. All physical implementations must choose and document one consistent vocabulary per table.

Dates with year-only precision use an INT64 year plus date_precision = year and no invented January 1 date. Finer-grained business timestamps can be added with original timezone and precision when evidence requires them; Phase 1 does not infer them.

## Core typed schemas and grains

These are complete proposed domain column sets in addition to common audit fields and H(K) where indicated. Optional enrichments can remain null.

| Table | Grain / key | Domain columns |
|---|---|---|
| company | One stable organization; company_id STRING required | canonical_name STRING required (current identity label), identity_status STRING required (provisional/verified/merged), merged_into_id STRING |
| company_history | One accepted profile version; H(company_id) | display_name STRING required, website STRING, operating_status STRING required, operating_status_raw STRING, profile_summary STRING, founded_year INT64, founded_date_precision STRING |
| company_location_history | One version of a stable source-listed location; H(location_id) | company_id STRING required, country_label STRING required, country_code STRING, city STRING, address_summary STRING, location_type STRING required (source_location/hq/office/registered/unknown) |
| company_role_history | One version of a company-role membership; H(company_role_id) | company_id STRING required, role_code STRING required, role_status STRING required |
| person | One person identity; person_id STRING required | full_name STRING required (current identity label), identity_status STRING required, merged_into_id STRING |
| person_history | One accepted person profile version; H(person_id) | display_name STRING required, professional_summary STRING, public_profile_url STRING |
| organization_role_history | One version of a stable appointment; H(organization_role_id) | company_id/person_id STRING required, role_title STRING required, role_code STRING, role_status STRING required (source_listed/current_reported/former_reported/incoming/unknown), is_key_member BOOL |
| game | One stable title/product candidate; game_id STRING required | display_title STRING required (current identity label), identity_basis STRING required, identity_status STRING required, merged_into_id STRING |
| game_history | One accepted game description version; H(game_id) | display_title STRING required, game_summary STRING, genres ARRAY<STRING>, announced_on DATE |
| game_credit | One stable company-game-credit assertion; game_credit_id STRING required | game_id/company_id/credit_type STRING required, credit_status STRING required, observed_on DATE, observation_id STRING required, business_valid_from/business_valid_to DATE, supersedes_credit_id STRING |
| game_release | One product/platform/market/channel edition; release_id STRING required | game_id STRING required, platform_code STRING required, market_code STRING required, channel_code STRING required, edition_code STRING required |
| game_release_history | One accepted release state; H(release_id) | release_status STRING required, release_date DATE, release_year INT64, date_precision STRING required, date_basis STRING required through H |
| company_relationship_history | One version of a directed company relationship; H(company_relationship_id) | from_company_id/to_company_id/relationship_type STRING required, ownership_percent NUMERIC, relationship_status STRING required |
| event_series | One recurring event brand; event_series_id STRING required | canonical_name STRING required |
| event_edition | One specific occurrence; event_id STRING required | event_series_id STRING optional until verified, source_edition_key STRING |
| event_edition_history | One accepted event edition state; H(event_id) | event_name STRING required, edition_year INT64, start_date/end_date DATE, timezone STRING, status STRING required, region_label STRING, country_label STRING, country_code STRING, city STRING, venue STRING, audience_code STRING, focus_areas ARRAY<STRING> |
| event_participation | One sourced participation assertion; participation_id STRING required | event_id STRING required, company_id/person_id STRING at least one required, participation_type STRING required, event_detail STRING, evidence_basis STRING required, observation_id STRING required, assertion_status STRING required, supersedes_participation_id STRING |
| session | One published agenda item; session_id STRING required | event_id STRING required, agenda_session_id STRING, track STRING, local_date DATE, local_time TIME, timezone STRING, title STRING required, format STRING, topic_summary STRING, evidence_status STRING required, agenda_url/recording_url/slides_url STRING, observation_id STRING required |
| session_speaker | One sourced person-session link; session_speaker_id STRING required | session_id/person_id/observation_id STRING required, assertion_status STRING required |
| contact_point (bp_restricted) | One sourced contact channel; contact_id STRING required | company_id/person_id STRING at least one required, contact_type STRING required, contact_value STRING required, purpose STRING, source_url STRING, observation_id STRING required, access_class STRING required, suppression_status STRING required |

Identity labels are current convenience fields; historical reports use the corresponding history name. Relationships can be many-to-many. Ownership percentage is bounded 0–100 when present; no self-ownership relationship; no automatic parent aggregation. Studio brands and legal entities remain distinct until verified. Company acquisitions are relationships/status changes, not warehouse deletion.

Use append-only supersession for research assertions such as credits and participation. Keep revoked/conflicting assertions with status; Gold selects accepted, unsuperseded assertions. A changed booth or affiliation can create a correcting assertion without inventing an employment history.

All seeded releases with unknown platform or market retain “unknown”. A later storefront match refines identity through source_record_map and an approved resolution; changing a natural-key tuple must not silently duplicate or retire release IDs. Include channel and edition to avoid conflating storefront IDs, remasters and base games.

## Statistics and analytical facts

| Table | Grain / key | Domain columns |
|---|---|---|
| metric_definition | One semantic measure; metric_code STRING required | display_name STRING required, unit_code STRING required, aggregation_rule STRING required, description STRING required |
| metric_observation | One reported value of a measure in a scope/period/source; metric_observation_id STRING required | metric_code STRING required, subject_type/subject_id STRING, event_id STRING, geography_code STRING, period_start/period_end DATE, measurement_year INT64, metric_value NUMERIC, comparison_operator STRING required, figure_basis STRING required, unit_code STRING required, currency_code STRING, original_text STRING required, evidence_status STRING required, observation_id STRING required, supersedes_metric_id STRING |
| event_coverage (Gold view) | One event edition | participant_records INT64, distinct_companies INT64, distinct_people INT64, linked_source_count INT64, coverage_note STRING, refreshed_at TIMESTAMP |

Counts such as visitors, visits, registrations, companies, professionals and countries are distinct metric codes. comparison_operator supports =, >=, >, <=, < and approximately. figure_basis distinguishes actual, forecast, prior_edition, published_report and unknown. measurement_year is the year measured, not automatically event edition year. Preserve lower bounds and original text. Never sum overlapping audiences or repeated source reports. Industry revenue estimates additionally require geography, currency, period and methodology; unit_code and aggregation_rule prevent summing incompatible metrics.

The 46 parsed event metric rows seed metric_observation while the 26 legacy reports and Events size fields remain original evidence. Calendar size and post-event reports can coexist; a precedence/review decision chooses a canonical reported value for each defined analytical purpose.

## Evidence, operations and identity resolution schemas

| Table | Grain / key | Domain columns in addition to audit fields |
|---|---|---|
| source | One stable document/resource; source_id STRING required | source_url STRING required, normalized_url STRING, source_title STRING, source_kind STRING, publisher STRING |
| source_rights_history | One version of a source rights assessment; H(rights_id) | source_id STRING required, rights_status STRING required, license_identifier STRING, terms_url STRING, attribution_text STRING, redistribution_allowed BOOL, commercial_use_allowed BOOL, allowed_products ARRAY<STRING>, restrictions STRING, reviewed_by STRING, reviewed_at TIMESTAMP, review_due_at TIMESTAMP |
| source_observation | One captured source/target observation; observation_id STRING required | source_id/run_id STRING required, target_type/target_id STRING required, observed_on DATE, observed_at TIMESTAMP, observation_date_basis STRING required, captured_at TIMESTAMP required, evidence_basis STRING required, raw_uri STRING, raw_sha256 STRING, evidence_locator STRING, producer_type/producer_id/model_id STRING, retrieval_status STRING required |
| claim | One field assertion; claim_id STRING required | observation_id STRING required, entity_type/entity_id/field_path STRING required, value_json JSON, value_type STRING required, confidence_level STRING required, review_status STRING required, reviewer STRING, reviewed_at TIMESTAMP, resolution_reason STRING |
| attribute_selection | One selected field claim per accepted entity version | entity_type/entity_id/version_sk/field_path/claim_id STRING required, selection_policy_version STRING required, selected_at TIMESTAMP required |
| source_record_map | One producer identity to canonical identity mapping | source_system/source_entity_type/source_record_id/entity_type/entity_id STRING required, namespace_version STRING required, match_method STRING required, match_status STRING required |
| entity_alias | One sourced alias | alias_id/entity_type/entity_id/alias_name/observation_id STRING required, language_code STRING |
| external_id | One namespaced external ID | external_id/entity_type/entity_id/namespace/external_value/observation_id STRING required, platform_code/market_code STRING |
| entity_merge | One audited redirect | merge_id/entity_type/retired_entity_id/surviving_entity_id/reason/approved_by STRING required, merged_at TIMESTAMP required |
| ingestion_run | One immutable logical batch | run_id/idempotency_key/input_sha256/schema_version/transform_version/status STRING required, accepted_at TIMESTAMP required, started_at/completed_at TIMESTAMP, manifest_uri STRING, expected_rows/loaded_rows/accepted_rows/quarantined_rows INT64 |
| quality_result | One rule outcome per run/table | run_id/rule_id/table_name/severity/result STRING required, affected_rows INT64 required, details_uri STRING |
| review_item | One unresolved decision | review_id/run_id/reason_code/status STRING required, entity_type/entity_id/observation_id STRING, assigned_to STRING, resolved_by STRING, resolved_at TIMESTAMP |
| dataset_release | One immutable approved commercial or internal extract | release_id/product_id/schema_version/status STRING required, as_of TIMESTAMP required, manifest_uri STRING, row_count INT64, content_sha256 STRING, approved_by STRING, published_at TIMESTAMP |
| release_lineage | One release to included observation/field dependency | release_id/observation_id/entity_type/entity_id/field_path STRING required |

Natural uniqueness invariants: source_record_map(source_system, namespace_version, source_entity_type, source_record_id); external_id(namespace, external_value, applicable platform/market); attribute_selection(entity_type, version_sk, field_path); ingestion_run(idempotency_key); open history version(K); release_lineage(release_id, observation_id, entity_type, entity_id, field_path). Do not declare names unique.

Source rights attach to documents and selected field dependencies. A company-level “licensed” boolean cannot clear a mixed-rights profile. Raw source snapshots are not automatically redistributable. Quality/review metadata and rights assessments are BytePilot decisions, not assertions authored by a crawler.

## Source-to-target mapping

| Workbook input | Proposed target / migration action |
|---|---|
| companies_v2 / people_v2 | company / person; retain CO-/PER- stable IDs |
| company_profile_history | company_history; preserve CPH source record ID in source_record_map, keep source-effective dates nullable |
| company_locations / company_ecosystem_roles | location/role histories, retain LOC-/ECR- as stable relationship IDs |
| organization_roles | organization_role_history; preserve ORL- IDs and source-listed status |
| games / game_credits_v2 | game / game_history and game_credit; preserve GAM-/GCR- IDs and identity_basis |
| game_releases / game_release_history | game_release / history; preserve REL-/RSH- provenance, do not invent date precision |
| Events | event_edition / history; preserve EVT- IDs; series matching optional and reviewed |
| event_participation | event_participation; preserve PAR- IDs and both participant contexts |
| sources_v2 / source_observations | source / source_observation; preserve SRCV-/OBS- IDs and typed subject references |
| external_ids / entity_aliases / entity_merges / company_relationships | Corresponding identity/relationship tables; empty seeds stay empty |
| event_metric_values | metric_observation with MET-to-EMV mapping and original metric report text |
| Sessions / Session Speakers / Contacts | Corresponding tables; SRC-* references crosswalk through legacy Sources URL to SRCV-* |
| Events source columns | Same legacy SRC → SRCV crosswalk; retain both primary and supporting evidence |
| ingestion_runs | Imported run provenance; new GCP ingestion_run uses a distinct source_system namespace |
| Roster Coverage | Recompute Gold coverage; compare with legacy report, do not load as authoritative fact |
| Company Profiles / Game Credits / Key Members / Companies / People / Participants / Sources / Event Metrics | Bronze evidence and crosswalks; v2 tables drive Silver to avoid duplicate imports |
| Hidden 2026/2027 Games Events / Past Event Participants | Bronze-only legacy inputs |
| Database Guide / design_checklist / data_dictionary / migration_checks | Mapping guidance and observed seed metadata; no automatic execution of embedded instructions |

The source's company_profile_id and release_state_id are imported source-version references, not automatically globally unique warehouse version keys. Maintain explicit source_version_sk mapping so source_observations.target_id still resolves after creating warehouse versions.

## BigQuery physical layout and example DDL

At this scale, keep small identities and history tables unpartitioned, clustered by stable key where useful. Avoid daily partitions with tiny amounts of data. Staging expires after two days. For growing append-only source_observation, claim, metric_observation and quality_result tables, use captured/recorded date partitions only after measurement; cluster by entity/source IDs used in filters.

Do not expire Silver history partitions by default. A validity query spans old current versions; a filter restricting valid_from to the recent ingestion window would lose long-lived current records. Partition pruning for a large SCD table requires a separately designed current/history layout, not an arbitrary recent-date predicate.

~~~sql
-- Proposed example: use the default approved project and us-central1.
CREATE TABLE bp_silver.game_release (
  release_id STRING NOT NULL,
  game_id STRING NOT NULL,
  platform_code STRING NOT NULL,
  market_code STRING NOT NULL,
  channel_code STRING NOT NULL,
  edition_code STRING NOT NULL,
  created_at TIMESTAMP NOT NULL,
  updated_at TIMESTAMP NOT NULL
)
CLUSTER BY game_id, platform_code;

CREATE TABLE bp_silver.metric_observation (
  metric_observation_id STRING NOT NULL,
  metric_code STRING NOT NULL,
  subject_type STRING,
  subject_id STRING,
  event_id STRING,
  geography_code STRING,
  period_start DATE,
  period_end DATE,
  measurement_year INT64,
  metric_value NUMERIC,
  comparison_operator STRING NOT NULL,
  figure_basis STRING NOT NULL,
  unit_code STRING NOT NULL,
  currency_code STRING,
  original_text STRING NOT NULL,
  evidence_status STRING NOT NULL,
  observation_id STRING NOT NULL,
  supersedes_metric_id STRING,
  created_at TIMESTAMP NOT NULL,
  updated_at TIMESTAMP NOT NULL
)
CLUSTER BY metric_code, event_id;
~~~

Use [the complete company SQL reference](examples/scd2-company.sql) for compatible example staging, run-ledger and history DDL. A later implementation must generate and validate all table DDL from this specification; the two examples above are not a complete deployable schema.

## Gold contracts

- company_current: company identities left-joined to all current profiles, with has_profile, identity_status, quality flags and last_verified metadata. Exclude rows whose current profile is a tombstone after joining; identities with no profile remain visible. Filtering tombstones inside the join would incorrectly turn a retracted record into an identity-only result.
- game_catalog: current games, separate accepted credits, release coverage and identity confidence; no multiplying company-role/credit joins into a single count.
- event_intelligence: editions with distinct participation counts and evidence basis. Participation is not verified attendance unless evidence says so.
- organization_key_members: accepted appointment claims with source date, role status and review status.
- metric_catalog: typed reported statistics, period, units, bounds and methodology.
- quality_dashboard: null coverage, duplicate candidates, unsupported claims, stale evidence and unresolved rights.

Operational/internal views can include held or unverified flags for research. Commercial release views filter individual selected fields by rights and quality policy, then apply a final product-level release review. Dashboard access uses Gold permissions; contacts are excluded.
