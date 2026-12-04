# 07 — Security, governance and commercial readiness

**Status: Proposed controls and policy decisions.** No permissions, licensing decisions or customer access have been configured.

## Access boundaries

The GitHub repository is public. Store specifications, synthetic examples and code only. Never commit source exports, raw profiles, personal contact values, secrets or operational credentials.

| Principal | Proposed minimum access | Exclusions |
|---|---|---|
| Researcher / uploader | Create files in private landing area; review assigned items | No Silver mutation, no rights self-approval |
| Ingestion runtime | Sheets Viewer for the specific workbook; GCS raw create/read; staging and required Silver/operations writes; project BigQuery Job User | No project Owner/Editor, IAM administration, billing administration or public sharing |
| Manual/scheduled invoker | Execute the approved Cloud Run Job | Cannot change runtime code, role grants or arbitrary SQL |
| Data steward | Review/match/rights decisions; controlled corrections | Broad cloud administration unnecessary |
| Analyst | Gold data viewer plus BigQuery job permission in approved query project | No raw, restricted contacts or Silver writes |
| Contact reviewer | Explicit bp_restricted access for defined purpose | No default export or commercial product inclusion |
| Future customer | Approved versioned product or bounded API projection | No direct Bronze/Silver access |
| Deployment administrator | Resource and IAM setup for approved configuration | Use separately from normal research identity |

Scope data roles to the relevant datasets/buckets; project Job User permits job creation and does not itself grant table read access. Grant only necessary BigQuery dataset roles and use authorized views if underlying dataset access is intentionally withheld ([BigQuery IAM guidance](https://docs.cloud.google.com/bigquery/docs/control-access-to-resources-iam)).

Use an attached runtime service account, local user application credentials for approved development, and workload federation if GitHub automation is added. Do not issue downloadable service-account keys for this design. Use Secret Manager only for external credentials; scope access to individual needed secrets.

GCS public access prevention and uniform bucket-level access are proposed defaults. Use a private ordinary archive for general research and a separate private restricted bucket for contact payloads; a second bucket adds an access boundary, not a running server. Archive per-tab payloads so the Contacts tab never lands in the ordinary archive. A whole-workbook export containing contacts belongs entirely in restricted storage. Prefix naming alone is not an access control.

The archive writer needs create/read but normally no overwrite/delete. Lease-object management uses a narrowly scoped control location with conditional update/delete permissions. A steward-controlled retention/removal path handles raw deletion when authorized.

## Provenance and quality

Every accepted field must resolve through attribute_selection → claim → source_observation → source and run. Preserve the original input hash, capture timestamp, evidence locator, transform/policy versions and reviewer. Do not claim a source was fetched or independently verified when it was only cited by a model.

Keep these separate: identity match status, factual confidence, evidence verification, current operating status, warehouse approval and commercial rights. High confidence does not grant a license; public visibility does not establish redistribution permission.

Record steward decisions, including overrides. Unverified company status, provisional games and missing dates remain visible as quality flags in internal products. Publish coverage as a count of researched/linked records and a known scope, not a claim to represent the whole games industry. Do not report event roster completeness as attendee coverage when the denominator is visits or forecast registrations.

## Rights registry and release rules

This is a proposed operating policy, not a finding that any supplied website is licensed. No source's commercial rights were established in the spreadsheet analysis. The owner must approve rights assessments and obtain appropriate review before sale.

| rights_status | Internal treatment | Commercial treatment |
|---|---|---|
| unknown / pending_review | Keep private only if capture/use is permitted; review source terms | Block |
| permitted_internal | Allowed only for recorded purpose | Block |
| permitted_commercial | Use within documented terms | Allow specified fields/products with attribution and restrictions |
| prohibited / revoked | Stop new capture/use as directed; suppression/removal review | Block and withdraw affected future releases |

Capture source owner, terms/license URL, permission evidence, allowed uses, redistribution status, attribution, restrictions, review date and expiry/review due date. A URL or AI-generated summary does not substitute for those decisions. A source API license may differ from website terms.

Apply rights at selected-field and derived-output level. A profile built from several sources cannot receive a blanket commercial flag from one permitted source. Unknown rights on an input can block derived analytics until the allowed use is assessed. Keep release_lineage so a revoked source can be traced to fields and releases. A source URL included in an extract does not automatically satisfy attribution or permission terms.

Source text snippets must be limited to what is permitted and needed for verification; full articles, images, logos and paid database exports are excluded from standard products unless separately authorized. Keep citations and data rights separate from code/repository licensing.

## Contact and personal data

The workbook has 235 contact rows, including professional profile links, emails and phones. Store them in bp_restricted, with documented purpose, access owner, retention and suppression process. Organization contact forms may have different exposure considerations from individual contact details, but neither is included in default commercial exports without review.

Use synthetic fixtures. Redact contact values from logs, exceptions, screenshots and public artifacts. Approval of data research is not authorization to send outreach; this system does not send messages to contacts. Record corrections, access restrictions, objections and authorized deletion requests in a controlled audit process.

## Retention, recovery and deletion

| Data class | Proposed initial policy | Recovery/rights consequence |
|---|---|---|
| Raw Bronze research | 90 days, compressed, immutable by default | Full raw replay guaranteed only within retained window and permitted use |
| Manifests and permitted normalized claim/provenance audit | At least 365 days and as long as referenced by retained accepted history or releases, subject to rights/removal requirements | Keep hashes/locators without unnecessary source text; never expire live lineage dependencies |
| Accepted Silver identity/facts/history | Retain while lawful/permitted and needed | Processing history is not a substitute for authorized deletion |
| Staging | Two days | Rebuild from immutable input |
| Failed/quarantine raw payloads | 30 days | Preserve rule/error summary longer if permitted |
| Contacts and restricted evidence | Purpose-specific owner-approved period | Default to minimization; no unlimited retention by habit |
| Application logs | Default 30-day retention | Redact and bound contents |
| Checkpoints / normalized commit journals | Monthly full checkpoint; retain latest three plus 90-day commit journal | Includes the full accepted history, allowing restore beyond raw-payload TTL |

These are proposed settings, not active schedules. Checkpoints live in private GCS and count toward storage estimates. Keep at least one tested checkpoint plus every committed delta since it; do not expire dependencies needed for replay. Include schema/transform versions and commit-ledger metadata. First implementation can use manual checkpointing, with recovery targets explicitly limited until daily capture is operational.

Silver restore uses the last validated full checkpoint and subsequent normalized committed inputs, preserving original acceptance boundaries. Older original web payloads may no longer be recoverable after Bronze expiry. Retaining selected facts and evidence also depends on rights; source revocation or personal-data removal can override normal append-only retention.

On a deletion/revocation, suspend affected future releases, identify lineage dependencies, remove or restrict data in live tables, raw objects, checkpoints and caches under the approved policy, and record a minimized suppression marker to prevent accidental reimport. Assess already-delivered datasets through contractual/support processes. Do not lock immutable bucket retention before confirming required deletion and recovery policies.

## Monetization sequence and product contracts

| Future product | Minimal delivery | Required gate |
|---|---|---|
| Private analytics dashboard | Gold views / precomputed marts | Verified interpretation, access control, query budget and rights for use |
| Paid research dataset | Versioned CSV/Parquet extract plus dictionary and manifest | Field-level rights, quality thresholds, suppression check, coverage/freshness statement |
| Subscription refresh | Dated snapshots and change feed, schema version and support policy | Reliable cadence, retention, contractual usage limits and change notices |
| API | Authenticated Cloud Run service backed by bounded projections/cache or a serving store | Measured latency/QPS, customer entitlements, request quotas, unit economics and abuse controls |

Prefer small approved extracts before building billing or an API platform. A release contains product/schema version, as_of timestamp, scope, row counts, hashes, quality report, known limitations, source/attribution obligations, usage terms and support contact. Do not publish customer-specific entitlements in the source dataset.

A future API should serve prepared projections and pagination, rather than issuing unrestricted analytical queries per HTTP request. Select its serving store only after access patterns and paid demand are measured. No API, billing platform, marketplace listing or sale is part of Phase 1.

## Release checklist and ownership

Owner: budget/region/product terms. Data steward: evidence, identity and rights decisions. Operator: run integrity, access, recovery and suppression execution.

Before an approved commercial release: all included fields have applicable rights review; all required references and SCD checks pass; provisional/uncertain data meets explicit product policy; contacts are excluded unless separately approved; lineage and artifact hashes reconcile; access and attribution are verified; removal dependencies are traceable. This is a release acceptance policy, not a claim that the current seed is ready to sell.
