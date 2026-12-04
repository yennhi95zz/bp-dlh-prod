# 06 — Cost optimization and verified pricing

**Status: Proposed estimates, not measured bills. Prices checked 4 December 2026.** USD list rates for us-central1, on-demand usage, no commitments or trial credits. Confirm billing-account eligibility, region, currency and current SKUs immediately before provisioning.

## Verified rate assumptions

| Component | Price used | Monthly free allowance / condition | Primary source |
|---|---|---|---|
| BigQuery on-demand analysis | $6.25/TiB scanned | First 1 TiB | [BigQuery pricing](https://cloud.google.com/bigquery/pricing) |
| BigQuery active logical storage | $0.000031507/GiB-hour, approximately $0.023/GiB-month at 730 hours | First 10 GiB | [BigQuery storage pricing](https://cloud.google.com/bigquery/pricing#storage) |
| GCS regional Standard | $0.000027397/GiB-hour, approximately $0.020/GiB-month | 5 GB-months in eligible US regions | [GCS pricing](https://cloud.google.com/storage/pricing) |
| GCS flat-namespace Standard operations | Class A $0.005/1,000; B $0.0004/1,000 | 5,000 A and 50,000 B in eligible regions | [GCS operations/free usage](https://cloud.google.com/storage/pricing#operations-pricing) |
| Cloud Run Jobs | $0.000018/vCPU-second and $0.000002/GiB-second | 240,000 vCPU-seconds and 450,000 GiB-seconds; billing-account aggregate | [Cloud Run pricing](https://cloud.google.com/run/pricing) |
| Cloud Scheduler | $0.10/job/31 days | Three jobs per billing account | [Scheduler pricing](https://cloud.google.com/scheduler/pricing) |
| Artifact Registry | Approximately $0.10/GiB-month | First 0.5 GiB across billing account | [Artifact Registry pricing](https://cloud.google.com/artifact-registry/pricing) |
| Cloud Logging | $0.50/GiB ingested; additional retention priced separately | First 50 GiB/project/month; normal default retention | [Observability pricing](https://cloud.google.com/products/observability/pricing) |
| Secret Manager, only when needed | $0.06/active version/month; $0.03/10,000 accesses | Six active versions, 10,000 accesses/month, account aggregate | [Secret Manager pricing](https://cloud.google.com/secret-manager/pricing) |
| Sheets API | No additional API usage charge | Rate quotas still apply | [Sheets limits](https://developers.google.com/workspace/sheets/api/limits) |
| Optional self-service dashboard | No charge for the self-service reporting product; warehouse queries remain chargeable | Pro subscriptions excluded | [Google Data Studio pricing](https://cloud.google.com/data-studio) |

The reporting product is currently labeled Data Studio on Google's official page; the older Looker Studio URL redirects there. This proposal uses the no-charge self-service option only if a dashboard is needed.

Free allowances are not an allocation reserved for this repository. Many apply across a billing account, and other workloads may consume them. Cloud Run Jobs have a one-minute minimum per instance; include startup, retries and allocated CPU/memory, not just useful Python processing. Shared-pool BigQuery batch loads are free of ingestion compute charges, while transformation and validation SQL consume analysis bytes. Long-term storage discounts are not assumed.

GCS's free table labels its storage allowance in GB-months while its rate table uses GiB-hours. For conservative arithmetic below, convert 5 GB to **4.6566 GiB**; an allowance-unit difference changes these scenarios by less than one cent monthly. GiB = 2^30 bytes and TiB = 2^40 bytes; do not mix TB and TiB.

## Reproducible monthly scenarios

These are workload assumptions, not estimates derived from entity count alone. BigQuery storage includes all staging, evidence, history and Gold materializations present on average. GCS includes live, retained, soft-deleted and any noncurrent versions. Scanned TiB includes ingestion transformations, MERGE, assertions, analyst queries and dashboard refreshes.

| Input per month | Pilot | Growing research team | Larger internal catalog | Large analytics scenario |
|---|---:|---:|---:|---:|
| Illustrative entity scale, not a pricing driver | Current seed | 100k | 1m | 10m |
| Average GCS retained GiB | 2 | 20 | 100 | 1,024 |
| Average BigQuery active logical GiB | 1 | 25 | 100 | 1,024 |
| Analysis TiB scanned | 0.1 | 2 | 10 | 100 |
| Job instances × billed seconds | 30 × 60 | 60 × 600 | 600 × 500 | 3,600 × 1,000 |
| Allocated CPU/memory per instance | 1 vCPU / 1 GiB | Same | Same | Same |
| Total vCPU-seconds / GiB-seconds | 1,800 / 1,800 | 36,000 / 36,000 | 300,000 / 300,000 | 3,600,000 / 3,600,000 |
| GCS Class A / Class B operations | 1k / 10k | 10k / 100k | 100k / 1m | 1m / 10m |
| Registry image GiB | 0.3 | 0.5 | 1 | 2 |
| Logs GiB | 0.05 | 1 | 5 | 20 |
| Scheduler jobs | 0 | 1 | 1 | 1 |
| External paid API / secret versions | 0 | 0 | 0 | 0 |
| Internet delivery / cross-region transfer | 0 | 0 | 0 | 0 |

Modeled service charges, assuming the allowances above are fully available:

| Cost line, USD/month | Pilot | Growing team | Larger catalog | Large analytics |
|---|---:|---:|---:|---:|
| BigQuery storage | 0.00 | 0.35 | 2.07 | 23.32 |
| BigQuery analysis | 0.00 | 6.25 | 56.25 | 618.75 |
| GCS retained storage | 0.00 | 0.31 | 1.91 | 20.39 |
| Cloud Run Jobs | 0.00 | 0.00 | 1.08 | 66.78 |
| GCS operations | 0.00 | 0.05 | 0.86 | 8.96 |
| Artifact Registry | 0.00 | 0.00 | 0.05 | 0.15 |
| Logs, Scheduler, secrets under these assumptions | 0.00 | 0.00 | 0.00 | 0.00 |
| **Unrounded-model total, rounded once** | **0.00** | **6.95** | **62.21** | **738.34** |
| **Suggested planning allowance** | **0–2** | **7–20** | **62–90** | **738–900** |

Individual lines round separately, so their displayed sum can differ by a cent. Planning allowances provide modest headroom only; exceeding assumed scans, retention or egress can exceed the band.

~~~text
BQ analysis = max(scanned_TiB - 1, 0) * 6.25
BQ storage  = max(logical_GiB - 10, 0) * 0.023
GCS storage = max(retained_GiB - 5e9 / 2^30, 0) * 0.020
Run CPU     = max(vCPU_seconds - 240000, 0) * 0.000018
Run memory  = max(GiB_seconds - 450000, 0) * 0.000002
Class A     = max(A_operations - 5000, 0) / 1000 * 0.005
Class B     = max(B_operations - 50000, 0) / 1000 * 0.0004
Registry    = max(image_GiB - 0.5, 0) * 0.10
~~~

Use exact hourly SKUs for a final calculator estimate; 730 hours is a monthly planning approximation. A pilot with no available billing-account free allowances is approximately $0.80/month under the stated workload, before omitted items. A daily full snapshot can grow Bronze faster than Silver: compress, deduplicate unchanged snapshots and measure actual retained bytes.

## Exclusions and sensitivity

Exclude ChatGPT/Claude subscriptions, token inference, research labor, data-source licenses, crawler proxies/browser rendering, paid connectors, customer API hosting/delivery, sales taxes, currency conversion, paid support, CI/build minutes and artifact vulnerability scans. Build pricing must be added when a build process is selected; Phase 1 assumes infrequent builds within whatever allowance is actually available. No third-party paid services are silently included.

The larger scenarios are warehouse/ingestion estimates, not fully costed subscription businesses. Customer downloads and API delivery require separate traffic, latency, authentication and support assumptions.

At these rates, each extra TiB scanned above free usage adds $6.25; 100 additional retained GCS GiB adds about $2; 100 additional active logical BigQuery GiB adds about $2.30. Query behavior and retained raw evidence matter more than company count. Avoid repeatedly scanning all history for each dashboard tile.

For a download illustration only, 200 GiB of GCS delivery to an eligible Asian destination could cost approximately $12 if a full 100-unit North America allowance is available, or $24 without it, using the first $0.12/GiB tier. Destination exceptions, allowance units and service-specific transfer rules must be checked for actual customer traffic ([GCS network pricing](https://cloud.google.com/storage/pricing#network-pricing)). This example is excluded from the zero-delivery scenarios.

## Controls to configure only after approval

| Control | Proposed pilot setting / purpose |
|---|---|
| Billing alert | $5/month; alerts at 50%, 80%, 100% and forecast threshold; identify recipient/owner |
| Cloud Run spend cap | Consider $2/month service-specific cap after confirming eligibility; reporting latency can allow overages |
| BigQuery query bytes | Explicit dry run; maximum_bytes_billed = 1 GiB for routine pilot queries, reviewed override for larger migrations |
| Daily custom query quota | Initial project allowance 10 GiB/day; review separately from user quotas and dashboard behavior |
| Query permissions | Only approved identities can create jobs; Gold readers have no raw dataset access |
| Job bounds | One task, one writer, 1 vCPU/1 GiB, timeout 1,800 seconds, max_retries = 1; daily manual/scheduled request budget |
| Snapshot/storage | Compressed grouped files, hashes, unchanged-snapshot dedupe and approved retention schedule |
| Staging | Two-day expiry, no permanent full raw duplicate |
| Container retention | Keep currently deployed image and a small rollback set; delete unused versions after review |
| SQL design | Select needed columns; cluster by common identity predicates; validate scan costs before adding partitions |
| Logs | Run summaries and bounded failures; no row-level payload logs; default application log retention |
| Commercial access | Versioned extracts/precomputed marts; per-customer quotas before any API release |

A daily quota limits query throughput, not all charges; custom quota accounting can lag. maximum_bytes_billed is per query/job statement behavior, so account for the total of multiple statements in a script. For a ten-GiB/day project, a simple 31-day analysis allowance is well below 1 TiB, but it does not cover unrelated billing-account workloads or storage charges. See [BigQuery cost controls](https://docs.cloud.google.com/bigquery/docs/best-practices-costs).

**Budget alerts are not hard caps.** Current spend-cap budgets apply only to listed eligible services, including Cloud Run; BigQuery and GCS are not on that list. Caps cover one project and one service and use estimated usage with enforcement delay, so they are not a guaranteed total-project ceiling ([spend-cap eligibility and limits](https://docs.cloud.google.com/billing/docs/how-to/budgets-spend-caps), [budget alerts](https://docs.cloud.google.com/billing/docs/how-to/budgets)).

Do not automatically disable project billing as a normal cost-control mechanism; it can interrupt data availability. On an alert, first pause future ingestion, inspect job scan/runtime metrics, stop runaway executions if appropriate, and review the cause.

## Storage retention and evolution

Start with Standard storage, no Autoclass or cold tier. Proposed retention: Bronze research snapshots 90 days, essential manifests and permitted normalized evidence at least 365 days and while referenced, failed/quarantine payloads 30 days, staging two days, accepted Silver history retained subject to source rights and privacy policy. See governance for replay implications. Immutable content-addressed archives do not require unlimited object versions; count soft-delete storage and choose the recovery window deliberately.

Reprice after two weeks of real usage and after any new source, dashboard or product. Track bytes scanned per run, logical bytes per table, retained object bytes, operations, runtime, retry rate and research/inference spend separately. Revisit a more complex engine only when measurement demonstrates a need.
