# 01 — Requirements

**Status: Proposed.** Observations refer to the 4 December 2026 workbook inspection; all service and delivery choices below await approval.

## Business purpose

Build BytePilot's global games-industry intelligence asset for organization research, games and credits, decision-maker discovery, event research, and defensible industry analysis. The workflow is researcher or crawler → evidenced observations → validated accepted data → curated analytical products.

Early value comes from consistent identity, source traceability, accurate uncertainty and reproducible refreshes. Subscription billing, a public API and a customer portal are later work.

## Observed baseline

The workbook contains 39 tabs: three hidden legacy inputs, active research tables, normalized v2 tables, derived coverage and migration guidance. It is already substantially relational. The selected authoritative inventory plus retained event/session/contact tables contains **69,220 populated data rows**, including provenance and relationship rows; this is not a count of unique entities.

| Entity or record | Count |
|---|---:|
| Companies / people | 10,574 / 1,911 |
| Company profiles / locations / ecosystem roles | 4,036 / 3,870 / 4,518 |
| Organization appointments | 314 |
| Games / game credits | 3,854 / 3,859 |
| Event editions / participation records | 99 / 9,323 |
| Source documents / source observations | 555 / 25,930 |
| Releases / release history states | 10 / 10 |
| Sessions / session speakers / contacts | 23 / 47 / 235 |
| Parsed event metric values | 46 |

See the [complete assessment](appendices/source-assessment.md). Legacy and v2 copies must not both be counted as facts. The input dictionary refers to PostgreSQL controls which are not implemented in the workbook and are not proposed for Phase 1 GCP.

## Users and decisions

| User | Required journey | Result |
|---|---|---|
| Researcher | Find organizations by role/location; inspect evidence and unresolved matches | Current profile with provenance and uncertainty |
| Business development | Inspect event editions, participants, company relationships and key members | Evidence-backed research list; restricted contact access |
| Analyst | Compare reported event measures, releases and company status over time | Reproducible dated result with metric definitions |
| Data steward | Review conflicting/stale claims, merges and source rights | Audited accept/reject/hold decisions |
| Future buyer | Receive a versioned approved dataset or analysis | Defined coverage, freshness, rights and support terms |

## Functional requirements

| ID | Requirement | Phase 1 acceptance |
|---|---|---|
| FR-01 | Read canonical Sheets tabs and preserve raw source snapshots | Stable IDs/counts reconcile with a consistent manifest; hidden/legacy inputs archived without duplicate Silver facts |
| FR-02 | Accept ChatGPT/Claude structured research | Common versioned contract, source URLs, observation dates, producer details and idempotency key validated |
| FR-03 | Resolve identities conservatively | Existing IDs preserved; no automatic name-only company/person/game merges; alias and external-ID crosswalk |
| FR-04 | Support studios, publishers and service providers | One company identity with multiple ecosystem roles, locations, credits and appointments |
| FR-05 | Track accepted entity and relationship changes | One open SCD2 row per identity or relationship; non-overlapping intervals; same-input retry is a no-op |
| FR-06 | Preserve evidence and uncertainty | Every accepted research claim links to observation and source; missing evidence stays in review |
| FR-07 | Validate before publishing | Blocking failures quarantined; missing optional fields stay null; quality results tied to a run |
| FR-08 | Support current/as-of analytics | Gold current views and processing-time as-of SQL; unknown business dates are visible |
| FR-09 | Support statistics | Typed measures with unit, period, geography, actual/forecast/bound qualifiers and source |
| FR-10 | Prepare commercial release controls | Unknown or prohibited rights block commercial fields and derived products pending review |
| FR-11 | Recover failed ingestion | Immutable inputs, deterministic jobs, run ledger, checkpoints and replay procedure |
| FR-12 | Keep review and contacts separate | Restricted contact dataset; no contact fields or raw evidence in public Git or unrestricted Gold |

## Nonfunctional targets and assumptions

These are planning targets to validate after approval, not service commitments.

- Daily or weekly batch freshness; manually started pilot, no streaming requirement.
- Pilot workload: up to 10 internal readers, one Silver writer and approximately 25,000 new observations in a batch.
- First-run sizing allowance: 2 GiB GCS, 1 GiB BigQuery logical storage, 0.1 TiB scanned monthly; actual byte sizes have not been measured.
- Initial restore target: RPO 24 hours once daily capture is scheduled; RTO one business day from a retained, validated manifest. Manual-only ingestion has no automatic 24-hour RPO.
- Zero duplicate primary keys and zero unresolved required foreign keys in published tables.
- Every commercial release has complete rights review, lineage and a suppression check.
- Proposed service goal: initial batch completes within 30 minutes, to be benchmarked. Increase timeouts only after measuring a bottleneck.
- Pilot planning allowance $0–$2/month; alert at a proposed $5 budget. No zero-cost guarantee or project-wide hard cap.

## Explicit scope

Phase 1 includes this specification review, then (only if approved) minimal batch ingestion, accepted-state company history, linked event/game/people records, validation reports and private analytical views. Existing sparse releases and the statistics model are supported without requiring automated enrichment.

Later phases can add crawlers, more SCD dimensions, commercial extracts and eventually APIs. Exclude real-time feeds, streaming platforms, Spark, Kubernetes, graph databases, lake table-format infrastructure, a managed OLTP database, automated billing and large-scale AI enrichment from Phase 1.

## Sign-off and change control

The owner approves architecture, region, budget and source-of-truth ownership. The data steward approves matching and publication rules. A PR updates the relevant specification and ADR when a choice changes. Implemented status requires deployment evidence and acceptance checks; drafting an ADR does not implement it.
