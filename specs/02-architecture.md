# 02 — GCP architecture

**Status: Proposed; no deployed resources.** Select the fewest services that satisfy a replayable, governed batch workload.

## Proposed Phase 1 flow

~~~mermaid
flowchart LR
  R["ChatGPT / Claude researcher"] --> F["Versioned JSONL research file"]
  S["Google Sheets: canonical tabs"] --> J
  F --> L["Private GCS landing inbox"]
  L --> J["One Cloud Run Job: read, archive, validate, load, transform"]
  M["Manual authenticated execution"] --> J
  C["Optional later: one Cloud Scheduler job"] -.-> J
  J --> B["Bronze: private GCS snapshots + manifests"]
  B --> T["BigQuery staging: expiring native tables"]
  T --> V["Schema, identity, FK, rights and quality gates"]
  V -->|invalid or uncertain| Q["Quarantine + steward review"]
  V -->|accepted| SI["Silver: identities, evidence, facts, SCD2 history"]
  SI --> G["Gold: current views, coverage and analysis"]
  G --> A["Private analyst SQL / dashboard"]
  G -. later .-> X["Approved versioned extracts or API serving projection"]
  B --> O["Run ledger, quality results, logs"]
  SI --> O
~~~

Stages are logical responsibilities inside one batch job and SQL scripts, not a fleet of independently deployed services. Invalid records never overwrite accepted state. Reviewing an item produces a new approved input with links to the original observation.

## Service choices

| Service | Phase 1 role | Reason and limit |
|---|---|---|
| GCS Standard, flat namespace | Landing, Bronze immutable objects and manifests | Inexpensive replay boundary; standard JSONL is portable |
| BigQuery on-demand, native tables | Staging, Silver, Gold and operations ledger | SQL analytics and transactional state changes; no server to idle |
| Cloud Run Job | One finite adapter/validator/loader/SQL runner | Runs only on demand; explicit task timeout and retries |
| IAM + attached service account | Authentication and least privilege | No service-account key files; human/manual invoker separate from runtime |
| Cloud Logging and built-in metrics | Failure/run visibility | Summary logs; never emit full payloads or contacts |
| Artifact Registry | Small versioned container image | Retain a small set of deployable versions; include its storage in costs |
| Cloud Scheduler | Optional daily trigger after manual runs pass | One trigger for the whole batch, not one job per tab |
| Secret Manager | Only if an external API actually needs a secret | Sheets reads use attached identity and explicit file sharing |
| Google reporting UI | Optional private dashboard on Gold | BigQuery query consumption still matters |

A BigQuery dataset is a security/organization boundary, not an always-on compute instance. Proposed datasets: bp_stage, bp_silver, bp_gold, bp_ops, and bp_restricted. Bronze lives primarily in GCS; do not keep a permanent duplicate raw warehouse unless query requirements justify it.

Native tables avoid external-table latency and reliance on live Sheets for accepted reports. Batch loading from GCS uses the shared load pool; transformation SQL consumes query capacity. See the [JSON load documentation](https://docs.cloud.google.com/bigquery/docs/loading-data-cloud-storage-json) and [cost model](06-cost-optimization.md).

## Location and topology

Propose us-central1 for the bucket, datasets, Cloud Run, and Artifact Registry. The justification is batch analytics with US free-tier eligible GCS storage, not an assumption about where the customers live. Confirm data residency, cross-border permissions and customer requirements before creation. If Singapore or another region is required, reprice and co-locate there; losing a small storage allowance is preferable to choosing an unsuitable data location.

Set every query/load job location explicitly. A BigQuery US multi-region dataset is different from us-central1; use the same region end to end to make transfers and operational behavior predictable. Location details: [BigQuery locations](https://docs.cloud.google.com/bigquery/docs/locations).

Use one project for the approved pilot. Resource names here are examples, not allocated project IDs or buckets. Separate development through synthetic fixtures, expiring staging and distinct service identities; add a separate production project when operational access or customer commitments justify it.

## Data flow and publication boundaries

1. A human uploads research JSONL to a private inbox, or the job reads the shared workbook. The producer has no Silver write access.
2. The job takes a stable snapshot and creates a manifest of object hashes, workbook/tab IDs, schema version, byte counts, rows and extraction timestamps.
3. Preserve the original payload as Bronze; normalize and validate a separate representation.
4. Load explicit schemas into per-run expiring native staging tables. Load parent identities and source crosswalks before dependent facts.
5. Apply evidence resolution and review policy to create full accepted entity snapshots. Unchanged attributes are carried forward deliberately for patch inputs.
6. Transactionally update identities, SCD2, accepted facts, observations and publication status. A failed publication leaves the previous accepted state available.
7. Gold views select current accepted state and approved facts. For a multi-table dataset release, publish only after all related tables pass checks; store a release_id and immutable artifact manifest. Partial cross-table refreshes are not commercial releases.
8. Record success and row reconciliation. Delete staging after its TTL; retain the raw replay boundary according to rights and retention rules.

An archived manifest is authoritative for replay, not the live workbook. If workbook mutation markers differ across reads, discard that candidate batch and retry or take an explicit frozen export. Missing entities in a snapshot do not mean deletion.

## Concurrency and recovery

Cloud Run task parallelism of one does not prevent multiple executions. Phase 1 serializes Silver writers with a GCS create-if-absent lease object, generation preconditions and a run ID. Do not automatically steal an expired lease while an older execution may still run: first cancel or verify it has stopped, then conditionally replace the lease. A failed concurrent BigQuery mutation is retried from its immutable manifest. The lease plus run ledger is the serialization design, not an unenforced primary key.

Within the warehouse, use a transaction for each accepted publication unit and a committed-run ledger for retries. BigQuery transactions support atomic multi-statement DML; conflicts may require retry ([transaction documentation](https://docs.cloud.google.com/bigquery/docs/transactions)). GCS object preconditions support conditional create/replace operations ([request preconditions](https://docs.cloud.google.com/storage/docs/request-preconditions)).

## Alternatives and triggers to reconsider

| Alternative | Decision now | Revisit when |
|---|---|---|
| GCS-only external queries | Keep archive portability, use native Silver | One-off archive analysis or a second engine needs access |
| BigLake / Iceberg | Defer | Multiple query engines require shared mutable tables |
| Dataflow / Dataproc / Spark | Defer | Measured batch size/runtime exceeds the single-job design |
| Composer / Airflow | Defer | Many dependent pipelines justify orchestration and its operating cost |
| Workflows / Pub/Sub / Eventarc | Defer | Multiple producers or asynchronous fan-out require explicit coordination |
| Cloud SQL / Firestore / other serving store | Defer | Paid API latency, transactional review or interactive edits require an operational store |
| Bigtable / Spanner / GKE | Defer | Proven access patterns and scale justify cost and complexity |
| Vertex AI enrichment | Defer | Approved use case, evaluation dataset, source rights and separate inference budget |

This is a pragmatic GCS + warehouse lakehouse. Phase 1 does not claim an open-table-format transactional lake or a low-latency operational API.
