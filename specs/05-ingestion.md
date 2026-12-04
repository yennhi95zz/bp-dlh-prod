# 05 — Ingestion, research and validation

**Status: Proposed.** Phase 1 uses one manually invoked Cloud Run Job. ChatGPT and Claude produce research artifacts; they do not receive warehouse write credentials.

## Common observation contract

All producers emit UTF-8 JSONL, one typed entity observation or assertion per line. Keep raw model output as evidence when permitted; the normalized contract is a separate artifact. CSV can be accepted by an adapter, but embedded arrays, null semantics and field evidence make JSONL preferable.

Synthetic example (reserved example.com URLs are illustrative, not evidence):

~~~json
{
  "schema_version": "1.0",
  "producer": {
    "type": "assisted_research",
    "name": "claude",
    "model_id": "unknown",
    "researcher_id": "researcher-example"
  },
  "source_system": "research_upload",
  "namespace_version": "1",
  "record_id": "company-example-20261204-001",
  "entity_type": "company",
  "entity_id": null,
  "source_entity_key": "research-candidate-001",
  "operation": "patch",
  "observed_on": "2026-12-04",
  "observation_date_basis": "researcher_reported",
  "observed_at": null,
  "business_effective_from": null,
  "business_effective_to": null,
  "date_basis": "effective_date_unknown",
  "attributes": {
    "display_name": "Example Games",
    "website": "https://example.com"
  },
  "clear_fields": [],
  "evidence": [
    {
      "source_url": "https://example.com/about",
      "source_title": "About Example Games",
      "field_paths": ["display_name", "website"],
      "locator": "company overview",
      "evidence_basis": "official_company_page",
      "confidence_level": "medium"
    }
  ],
  "producer_notes": "Identity and source rights need steward review."
}
~~~

| Field group | Validation / interpretation |
|---|---|
| schema_version | Required supported version; unknown major versions quarantine |
| producer | Required type/name; record actual model identifier if supplied, otherwise unknown; never guess model versions |
| record_id | Required producer-stable ID for the submitted observation, immutable on retry |
| source_system, namespace_version, source_entity_key | Required namespaced producer identity; never use a row number as durable business identity |
| entity_type | Allowed entity/assertion type from the data model |
| entity_id | Existing canonical ID only if verified; absent identity becomes a review/match candidate |
| operation | snapshot, patch or retract; a research producer cannot authorize retraction |
| observed_on / observed_at | At least one for new researched claims; observed_on is DATE, observed_at timezone-qualified timestamp |
| observation_date_basis | Required; legacy missing dates are nullable with imported_missing, captured_at still records extraction |
| business effective dates | Optional, evidence-backed, explicit precision; unrelated to warehouse accepted_at |
| attributes | Explicit allowed field names and native JSON types; dates in ISO format; preserve multilingual strings |
| clear_fields | Explicit nullable-field clears; absent patch field means retain; reject simultaneous value and clear |
| evidence | Nonempty; each factual field maps to source URL, locator and evidence basis; source may support several fields |
| confidence_level | high / medium / low / unknown, evidence-based assessment, not a model's probability of truth |
| producer_notes | Untrusted context; cannot set rights_status, accepted_by or warehouse review approval |

The trusted ingest service adds run_id, input_sha256, captured_at, raw_uri, transform_version and review_status. The data steward or versioned acceptance policy creates accepted_by/accepted_at. Neither is accepted from an untrusted researcher.

A machine-readable JSON Schema is an implementation deliverable after approval. This contract defines required semantics now; the JSON example alone is not a complete validator.

## Sheets adapter and authority

Read by spreadsheet ID and stable sheetId; use the current exact title for API ranges. Store original headers and row coordinates for traceability, plus stable source IDs for reconciliation. Tab renames must not create new entity namespaces.

Choose canonical tabs from [the mapping](03-data-model.md#source-to-target-mapping). Retain all hidden/legacy tabs in the source archive; use only selected canonical tables for accepted facts. Legacy Sources still supplies the crosswalk needed by Events, Sessions and Session Speakers. Map SRC-* through exact source URL to SRCV-*, then review unmatched or ambiguous cases.

1. Read Drive modification metadata and sheet inventory.
2. Batch-read bounded populated rectangles using explicit mappings; include IDs and typed/unformatted values where appropriate. Preserve raw displayed date text separately.
3. Read the modification marker again. If changed, do not publish the mixed snapshot. Retry a bounded number of times or ask the steward for a frozen export.
4. Validate row counts, unique IDs and parent-child references, then finalize one manifest only after every required tab is captured.
5. Preserve returned nulls/blanks; convert legacy date text using known patterns and retain precision. Blank validity dates remain unknown.
6. Reconcile canonical counts and mappings; the inspected baseline is a reference, not a permanent assertion that future counts cannot grow.

The workbook's timezone is America/Los_Angeles even though event dates and session times span countries. Do not apply the workbook timezone to every event; retain event-local dates/times and only derive UTC when timezone and local date are known.

Use the Sheets API with a service account explicitly granted Viewer access to this file. No public-link requirement or domain-wide delegation. Quotas are 300 reads/minute/project and 60 reads/minute/user/project; recommended request payload is about 2 MB, and the API has no additional usage charge ([official limits](https://developers.google.com/workspace/sheets/api/limits)). Use batch requests, bounded chunk sizes, exponential backoff with jitter and finite retries; never scan allocated blank grids on every run if stable used bounds are available.

Phase 1 can resnapshot the small workbook and compare normalized row content. Workbook updated_at fields were migration-seeded and cannot be trusted as reliable CDC. Later APIs can use updated-since cursors/ETags, but checkpoints advance only after publication commits.

## Evidence selection and identity matching

Treat webpages, spreadsheet notes and AI outputs as untrusted data. A model assertion without a retrievable supporting source stays in review. Citation existence does not establish that the source supports the exact claim.

- Match an existing verified external ID or an approved source_record_map first.
- Existing Sheet IDs map exactly within the workbook namespace.
- Reviewed aliases plus corroborating country/domain/parent evidence can propose a match.
- Name-only and title-only similarity create candidates, never automatic merges.
- A source-listed employee or speaker affiliation is not proof of current employment.
- Do not convert portfolio_association to developer, forecast to actual, or source_location to headquarters.
- A newer crawl of an old page is not necessarily newer business evidence.

For each field, prefer direct relevant evidence over indirect listings, then consider source publication date, verification, specificity and independence. Conflicting strong sources go to review. Multiple copied directories are not independent corroboration. Persist selection_policy_version, selected claim, reviewer and reason. A source-quality score is separate from identity confidence, factual confidence and licensing status.

## Validation gates

| Gate | Blocking conditions | Warning / review examples |
|---|---|---|
| Transport/schema | Malformed JSON, unsupported version, oversized record, invalid encoding or type | Optional field missing |
| Identity | Empty ID, conflicting reuse, unresolved required parent, merge cycle | Name collision; provisional match |
| Semantic | Invalid date/precision, end before start, invalid status/code, impossible negative count | Unknown country mapping; unverified status |
| Provenance | No evidence for a researched field, broken typed target reference, content hash mismatch | Legacy missing observed_on, source title absent |
| Deduplication | Same record ID with conflicting payload; multiple accepted states per entity in one unit | Exact duplicate retry suppressed |
| History | Multiple current rows, overlap, invalid interval, nonmonotonic acceptance | Source business date unknown |
| Rights/privacy | Prohibited capture, unauthorized contact exposure or disallowed commercial field | Unknown rights can remain restricted for research |
| Publication | Missing required tab, failed reconciliation, unresolved blocking quality rule | Low completeness displayed explicitly |

Quarantine includes run/record/source IDs, error code, rule version and private evidence URI; no full contacts in logs. A syntactically valid row with unresolved truth belongs in the review queue rather than being called a technical ingestion failure.

Use atomic domain/table units. A blocking key/FK/history error blocks that unit and dependent Gold publication. Optional enrichment can be quarantined while independent units proceed; accepted + quarantined + suppressed exact duplicates must reconcile to expected records under the manifest's declared counting method.

## Idempotency and incremental loads

- Input identity: SHA-256 over immutable payload bytes plus a canonical manifest of source IDs/versions and schema/transform versions. Exclude attempt timestamps; retry the same finalized manifest.
- Logical run: a run_id and idempotency_key are assigned once. A forced reprocess under a new transform version is a new run linked to its predecessor.
- Bronze object paths: bronze/source_system=.../snapshot_id=.../table=.../part-00001.jsonl.gz. Group records into files; avoid one object per record.
- Upload with create-if-absent generation preconditions; verify an existing object's expected SHA-256. Write manifest last as the complete-input marker.
- Load job IDs: deterministic from run ID, table and shard. A timeout means inspect that job's status; do not create a fresh blind append job. Staging tables are per-run or immutable run-filtered rows.
- Record-level fingerprint: producer identity + record_id + payload hash. Preserve a changed observation as a new producer record; reject conflicting reuse.
- Warehouse writes: append-only evidence deduped by observation/claim identity; history changes compare tracked content hashes. Commit markers share the mutation transaction.
- Lock all Silver publications with the single-writer lease. Release by generation-match after the execution stops.
- Set run status committed only when all required units and validation pass. A unit already committed can be skipped on full-run retry.
- New evidence for unchanged business content is preserved without an SCD version. Absence in a batch never deletes a record.

Retries are at-least-once execution with idempotent effects, not a claim of universal exactly-once delivery. BigQuery job IDs and unenforced constraints alone do not prevent duplicate producer observations.

## Failure and recovery

| Failure | Recovery |
|---|---|
| Upload interrupted | Incomplete manifest is never processed; retry missing chunks |
| Workbook edits during read | Discard candidate manifest; bounded retry/frozen export |
| Validation failure | Keep Bronze and private quarantine report, no accepted-state overwrite |
| Worker timeout | Inspect deterministic load/query job IDs and unit ledger; replay same manifest |
| Transaction conflict | Roll back, verify lease owner, retry committed-safe unit with backoff |
| Credentials/API rate limits | Stop after bounded retries; preserve cursor and alert run failure |
| Bad accepted data discovered later | New correcting run; explicit suppression if needed; keep lineage |
| Rights revoked or source deletion request | Block new exports immediately; follow governed retention/removal workflow |

Start with a 30-minute task timeout, max_retries = 1, one task and one writer. Cloud Run defaults differ, so set them explicitly ([timeout](https://docs.cloud.google.com/run/docs/configuring/task-timeout), [retries](https://docs.cloud.google.com/run/docs/configuring/max-retries)). Avoid retrying a running query in parallel.

Future crawlers/APIs reuse the same contract, registry and manifest. Add per-host rate limits, allowed URL schemes/hosts, redirect and private-address checks, API terms, pagination checkpoints and producer request budgets before enabling network fetches. Honor applicable source permissions; do not make Phase 1 a general arbitrary-URL crawling service.
