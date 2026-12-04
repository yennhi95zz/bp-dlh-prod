# 08 — Implementation roadmap

**Status: Proposed delivery plan. This change completes documentation for review only.** No infrastructure or pipeline work is authorized by the plan itself.

## Current status

| Item | Evidence / state |
|---|---|
| Repository inspection | Remote initially contains root README and specs index; no application, Terraform or pipeline code |
| Workbook inspection | 39 tabs and full configured value ranges inspected; measured assessment recorded |
| Proposed design | Architecture, ERD, typed models, ingestion contract, SCD2 SQL and cost scenarios documented |
| Pricing verification | Primary Google pricing and control documentation checked 4 December 2026 |
| GCP provisioning / deployment | Not performed |
| BigQuery SQL execution / runtime benchmark | Not performed |
| Source rights / product readiness | Pending source-specific review |
| ADR approval | All architecture choices remain Proposed |

## Phase 1 delivery slices

Durations are planning estimates for one experienced engineer with a responsive data steward, excluding source licensing delays. Reassess after the first vertical slice.

| Slice | Indicative effort | Concrete work after approval | Acceptance evidence |
|---|---|---|---|
| 1A — Review and decisions | 0.5–1 day | Confirm architecture, source authority, region, project, budget and owner roles; approve ADRs | Recorded sign-off; no unresolved location or source-permission blocker |
| 1B — Offline contracts and fixtures | 1–2 days | JSON Schema, mappings, source-ID crosswalk, synthetic fixtures, proposed DDL and canonical hash tests | Schema/patch/date/evidence/identity cases pass; no raw source data in Git |
| 1C — Minimal vertical slice | 2–3 days | Only then create approved project resources, private archive/restricted buckets, datasets, service accounts and small container; ingest companies, profiles and evidence manually | Counts/FKs reconcile; repeat run makes no duplicate facts; one changed profile generates correct history |
| 1D — Seed coverage | 2–3 days | Add people/appointments, locations/roles, games/credits, sparse releases, event editions/participation, sessions and metric facts | Source mapping complete; no legacy/v2 double count; uncertainty/precision preserved; contacts isolated |
| 1E — Quality and private Gold | 1–2 days | Current/as-of views, quality dashboard, review queue, rights registry and field lineage | Gold and restricted access checks; as-of boundary checks; rights gate blocks unknown commercial fields |
| 1F — Operations and optional scheduling | 1–2 days | Failure/replay exercise, writer lease, query caps/budget alerts, checkpoint/restore drill; add one scheduler only if needed | Timeout/retry/concurrency cases pass; restored data reconciles; two weeks of measured costs reviewed |

The logical model covers all requested domains. Phase 1C proves company SCD2 before expanding the same accepted-state pattern to person/game/event/relationship history in 1D–1E. Append-only facts and assertions preserve supersessions throughout. Do not add infrastructure for later phases during this work.

## Phase 1 definition of done

- Every selected authoritative tab has a versioned mapping and exact source namespace; SRC-to-SRCV and source-version mappings reconcile.
- Required parent references resolve and stable workbook entity IDs survive.
- Every ingested row is accounted for as accepted, quarantined or suppressed duplicate under manifest rules.
- New observations and claims retain source, capture/observation times, producer and transform/policy version.
- Research evidence is not confused with verified business status, delivered event participation or commercial permission.
- Changed company/release records use non-overlapping half-open intervals and one current row; no-change and retry cases produce no extra versions.
- Identical duplicate snapshots union evidence; conflicting accepted states cannot be silently discarded.
- The broader history pattern passes insert/change/reversion/null/tombstone/as-of/rollback/concurrency cases before each domain uses it.
- Gold contains current and accepted-as-of analytical contracts with clear unknown/provisional indicators.
- Restricted contacts and raw exports are absent from public Git and ordinary analyst access.
- Unknown/prohibited rights cannot pass a commercial release gate.
- Query limits, runtime/retry bounds, retention, audit and owner notification paths are verified.
- A restore from a retained checkpoint plus commits succeeds; observed RPO/RTO and any raw replay limits are recorded.
- Actual runtime, stored bytes and query scans are measured; the cost specification is updated before widening traffic.

Manual operation is acceptable at first. A 24-hour recovery point is only claimed once capture and tested recovery processes provide it.

## Later phases — decision gates only

| Later work | Trigger | Design direction, not a Phase 1 commitment |
|---|---|---|
| Controlled crawlers/API adapters | Reliable seed pipeline and source permissions | Same observation contract, bounded fetches, checkpoints and per-source budgets |
| Commercial dataset pilot | Identified buyer + cleared source rights | Small versioned extract and documented quality/coverage |
| Scheduled subscriptions | Buyers need repeat deliveries | Entitlements, delivery audit, schema change policy and refresh support |
| Paid API | Confirmed access patterns and viable unit economics | Prepared serving projections, auth, quotas and measured latency |
| More orchestration | Single job cannot manage dependencies reliably | Workflows/task queues before considering heavier platforms |
| Open table format / multiple engines | Demonstrated interoperability need | Reevaluate BigLake/Iceberg and storage governance |
| Business-time reconstruction | Customers require historical effective-state answers | Explicit effective-date resolution and interval splitting, independently tested |

No fixed “row threshold” mandates Spark, a graph database or an operational store. Use runtime, bytes scanned, latency, source count, concurrent writers and customer requirements as evidence.

## Review package and implementation gate

Review [the architecture](02-architecture.md), [cost estimates](06-cost-optimization.md), [source findings](appendices/source-assessment.md), [history semantics](04-scd-type-2.md) and [ADRs](decisions/README.md).

Owner decisions still needed: region/residency, intended project/billing account, available shared free allowances, proposed $5 alert budget and possible Cloud Run cap, assigned data steward, canonical workbook ownership and initial source-rights review list. The current proposal is sufficient to review before any provisioning; do not begin Phase 1B–1F until the owner approves implementation.
