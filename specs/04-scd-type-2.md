# 04 — SCD Type 2 and incremental history

**Status: Proposed.** The [GoogleSQL reference](examples/scd2-company.sql) is an unexecuted design example. It supplies DDL and an incremental transaction, not an installed pipeline.

## Three different timelines

1. **Observed/source time:** when a researcher saw a statement, or when its publisher dated it.
2. **Business-effective time:** when a real-world change took effect, only when supported by evidence.
3. **Warehouse acceptance time:** when BytePilot accepted a resolved state for analytical use.

Phase 1 SCD2 records the third timeline. valid_from/valid_to describe accepted warehouse knowledge, not proof that a company was operating or a person employed during that period. Business dates remain nullable with an explicit date_basis. Use separate source_effective_from/source_effective_to on company history; generic templates call them business_valid_from/business_valid_to.

The seed has 4,036 company profiles with blank effective dates. Import the first accepted state with the GCP run's acceptance timestamp. Preserve observed_on and legacy migration timestamps as source metadata. Do not manufacture a historical SCD interval from a Checked date, migration date, event date, founding year or first crawler encounter.

This is processing-time SCD2 plus source dates, not full bitemporal reconstruction. Historical claims discovered later remain claims; approved corrections change accepted state now. A business-as-of product requiring retroactive interval splitting is later work.

## Which records receive history

| Category | Strategy |
|---|---|
| Company profile, person profile, game description, event edition, release state | SCD2 on meaningful accepted attribute changes |
| Company roles, locations, appointments and company relationships | SCD2 per stable relationship identity; multi-valued members are independent |
| Credits, participation, session speakers, statistics | Append-only assertions with review status and explicit supersession/retraction |
| Source observations and claims | Append-only evidence, including conflicting and rejected claims |
| Rights assessments | Versioned policy decision history, independently enforced at release time |
| Identity registry, aliases, external IDs and merge redirects | Stable identities with audit trail; never reassign retired IDs |
| Run/quality/publication metadata | Operational audit and immutable commit markers |

Initial pipeline delivery implements the common pattern on company history and the small seeded release history first, then extends it through the Phase 1 slices in the roadmap.

## Keys and interval invariants

- Business identity is company_id, game_id, person_id, event_id or a stable relationship ID. Existing CO-/GAM-/PER-/EVT-/LOC-/ORL- IDs are preserved.
- A producer's business key is (source_system, namespace_version, source_entity_type, source_record_id), mapped to the canonical identity. Neither company domain nor person name nor game title is a universal business key.
- New entity IDs are generated once when accepted into the identity registry and reused on retries; namespace external IDs before matching.
- version_sk is deterministic SHA-256 of typed canonical identity and immutable accepting run ID. Including run identity distinguishes an A → B → A reversion.
- Intervals are [valid_from, valid_to); valid_to is NULL for the one current row. No timestamp subtraction or “minus one second”.
- Tombstones remain current but is_deleted = TRUE; ordinary current views filter them out.
- For every historical key: exactly one open row, positive closed interval length, unique version key and no overlaps.
- Referencing facts normally retain stable entity IDs. Freeze a version_sk or dataset release when a report must reproduce the accepted name/status at publication.

Business-effective date ranges are separate and can be unknown; overlap rules on accepted-state validity must not reject unknown source dates.

## Hashing and deduplication

Hash a fixed-order typed STRUCT serialized with TO_JSON_STRING; explicitly version the hash schema. Include tracked business attributes, source-effective dates, date_basis and is_deleted. Exclude run/ingestion timestamps, evidence IDs, confidence refreshes and last_seen metrics.

Normalize before hashing: trim accidental whitespace, normalize Unicode, validate status codes, preserve meaningful case in display names, standardize URLs conservatively and convert optional empty strings to NULL under the adapter contract. Use the exact same field order and null policy on every run. Hash-schema changes require a controlled migration to avoid marking the entire dataset changed.

Deduplicate exact payload retries by immutable record ID and payload hash. Then combine identical snapshots for the same company and union their evidence. If one batch contains two different accepted states for the same identity, fail that entity/batch for ordered replay or review. Do not pick the last row and silently lose a transition. If every intermediate transition must be retained, promote ordered micro-batches with distinct acceptance boundaries.

A new evidence item for unchanged content belongs in source_observation/claim and the decision audit; it does not generate an extra company history version. observation_ids stored on a version record its original creation evidence; current supporting evidence is queried from the append-only claim/decision tables.

## Incremental transaction

The reference SQL performs these steps:

1. Read immutable per-run accepted full snapshots from staging. Validate required values, evidence presence, source periods and parent identities.
2. Compute one content hash per accepted snapshot; reject conflicting record-ID reuse or multiple states per company.
3. Union evidence for identical snapshots and derive deterministic version keys.
4. Under the single-writer lease, begin a BigQuery transaction.
5. Verify a previous company-history commit for the run matches its input hash and acceptance boundary; return a no-op if already committed.
6. Require monotonically increasing acceptance timestamps relative to prior committed company units.
7. Materialize changed/new entities by comparing incoming content hashes with current versions.
8. First MERGE closes changed current rows; second MERGE inserts changed/new rows.
9. Assert current-row, version-key and interval integrity, then write the unit commit in the same transaction.

A simple MERGE that updates a matched current row does not also take its not-matched insert branch for that row. The two-MERGE transaction makes the close/open pair explicit. Read [MERGE semantics](https://docs.cloud.google.com/bigquery/docs/reference/standard-sql/dml-syntax) and [BigQuery transactions](https://docs.cloud.google.com/bigquery/docs/transactions) before implementing.

DDL runs before the transactional DML script. Permanent-table DDL is not included inside the multi-statement transaction. The unit ledger commits only company history; full-run publication status waits for all dependent table units and quality checks. New identities, evidence rows and selected-field lineage require the wider publication unit described in ingestion.

## As-of and current queries

~~~sql
-- Accepted warehouse state at an exact instant.
SELECT company_id, display_name, operating_status
FROM bp_silver.company_history
WHERE valid_from <= @as_of
  AND (valid_to IS NULL OR @as_of < valid_to)
  AND NOT is_deleted;

-- Current accepted profiles; identity-only companies need a left join from company.
SELECT company_id, display_name, operating_status
FROM bp_silver.company_history
WHERE is_current AND NOT is_deleted;
~~~

At the exact change timestamp, the old version is excluded and the new version included. An as-of date earlier than initial warehouse acceptance returns no accepted profile; it does not imply the company did not exist.

## Edge cases and operational decisions

| Case | Required behavior |
|---|---|
| Same run retried after successful commit | Same manifest hash and boundary: no-op |
| Client times out after commit | Query the deterministic job ID and commit ledger before resubmitting |
| Same run ID with different input | Reject; create a new correction run |
| New batch with unchanged content | Evidence retained, no new SCD row; commit run audit |
| Changed profile | Close/open atomically; source dates remain independent |
| A → B → A | Three versions with distinct run-derived surrogate keys |
| Sparse patch | Resolve only explicitly present fields; absent means retain, explicit clear means NULL; materialize a full snapshot before SCD |
| Older/stale source claim | Append evidence; hold if it would overwrite newer accepted evidence without justification |
| Late correction approved by steward | Create a new accepted state now; store original reported effective date, no silent retroactive rewrite |
| Same-time two different accepted states | Reject; assign separate monotonically ordered publication boundaries |
| Missing entity/field in a Sheet snapshot | Not a deletion or clear unless source contract and explicit review say so |
| Reported closure/acquisition | Change operating_status or relationship; do not set is_deleted |
| Approved record retraction | Tombstone with reason, permission and audit; suppress Gold |
| Entity merge | Keep both source histories, create an acyclic redirect; do not rewrite all historical keys |
| Privacy deletion/rights revocation | Dedicated governed removal/suppression process; retention overrides append-only conventions where required |
| Failure between close/open or in assertions | Transaction rolls back; retry the same manifest |
| Concurrent writers | Lease prevents routine overlap; abort/retry conflicts; BigQuery unenforced uniqueness is not a lock |

## Required implementation verification

These are acceptance cases, **not tests run by this documentation change**. Use synthetic identities in an isolated approved dataset: insert; no-change refresh; changed profile; A → B → A; boundary as-of; null→value→explicit clear; duplicate identical records with evidence union; conflicting duplicates; replay after unknown commit; changed payload under same run; stale run ordering; tombstone and resurrection; rollback on failed assertions; deliberate concurrent starts. Confirm zero overlapping intervals and exact row counts. Do not claim BigQuery execution validation until those checks run.
