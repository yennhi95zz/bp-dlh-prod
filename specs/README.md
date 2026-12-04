# BytePilot lakehouse specifications

**Status: Proposed — pending owner review. Updated 4 December 2026.** This change supplies design documents and illustrative SQL only. No GCP resources, ingestion jobs, access policies, or paid products are implemented or deployed.

## Review recommendation

Use a private GCS Bronze archive, native BigQuery Silver tables and Gold views, and one manually invoked Cloud Run Job. Propose us-central1 for all three, subject to data residency review. Add one Cloud Scheduler job only when a recurring refresh is useful. Forecast **$0–$2/month for the initial pilot**, excluding research/LLM subscriptions and labor; this is a planning allowance, not a guaranteed free bill.

Preserve the workbook's existing identities and relationships. Track accepted warehouse states with SCD Type 2; retain unknown business-effective dates as unknown. Separate research confidence, review approval, and redistribution rights.

| Specification | Contents |
|---|---|
| [01-requirements.md](01-requirements.md) | Business scope, observed baseline, requirements and acceptance criteria |
| [02-architecture.md](02-architecture.md) | Architecture diagram, service choices, boundaries and data flows |
| [03-data-model.md](03-data-model.md) | ERD, table grains, typed schemas and source mapping |
| [04-scd-type-2.md](04-scd-type-2.md) | Identity, history semantics, incremental MERGE and edge cases |
| [05-ingestion.md](05-ingestion.md) | Research contract, Sheets adapter, validation and recovery |
| [06-cost-optimization.md](06-cost-optimization.md) | Verified rates, reproducible monthly scenarios and controls |
| [07-security-governance.md](07-security-governance.md) | Access, provenance, licensing and commercial readiness |
| [08-implementation-roadmap.md](08-implementation-roadmap.md) | Phase 1 work packages and later decision gates |
| [Source assessment](appendices/source-assessment.md) | All 39 inspected tabs, counts, headers and measured quality findings |
| [Illustrative SQL](examples/scd2-company.sql) | Proposed GoogleSQL reference; never executed against GCP |
| [ADRs](decisions/README.md) | Proposed architecture decisions |

## Evidence and conventions

The [input workbook](https://docs.google.com/spreadsheets/d/1gvZMlP0BfqMfcd_2bpoJh_C-FvV4wOgKhKPd02FGdTk/edit?gid=260401#gid=260401) was inspected read-only, including all tabs and populated value ranges. The second bounded read pass returned identical values with an unchanged modification marker. Detailed limitations are in the source assessment. The workbook's PostgreSQL-oriented dictionary describes a seed design, not a deployed database.

The remote repository initially contained only the root README and an index under specs with links to absent documents. This proposal replaces that index with the requested names and leaves the root README unchanged. Research rows, contacts, exports and credentials are excluded from this public repository.

- **Observed** means measured in the workbook or repository; it does not mean externally fact-checked.
- **Proposed** means recommended, unapproved design; ADRs remain Proposed until approval.
- **Assumption** means an input to sizing or delivery planning, not an observed workload.
- UTC for ingestion/history timestamps; DATE and explicit precision for date-only evidence.
- snake_case names; stable STRING identity keys; NUMERIC for reported decimal measures.
- Documentation and example SQL use synthetic examples and no real contact values.
- External service facts and prices link to primary documentation, checked on 4 December 2026.

## Decisions for owner review before implementation

1. Approve the single-region GCS + BigQuery + Cloud Run batch architecture.
2. Confirm us-central1 and whether any source, customer or personal data requires another location.
3. Confirm the intended GCP project, billing-account free-tier availability and a proposed $5/month pilot alert budget.
4. Approve processing-time SCD2 semantics and source-of-truth mappings; confirm the workbook remains a review surface during Phase 1.
5. Name the data steward and select the first sources eligible for commercial rights review.

Implementation begins only after that review. Infrastructure provisioning and pipeline deployment are outside this documentation change.
