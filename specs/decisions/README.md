# Architecture decision records

All decisions below are **Proposed**, dated 4 December 2026. They record recommendations, not deployed functionality. Approval changes status in a reviewed commit; superseding a choice adds a new ADR with a link to its predecessor.

| ADR | Decision |
|---|---|
| [0001](0001-spec-first.md) | Specification review before provisioning |
| [0002](0002-native-bigquery-batch-lakehouse.md) | GCS + native BigQuery with one batch Cloud Run Job |
| [0003](0003-identity-and-accepted-state-history.md) | Stable identity and processing-time SCD2 |
| [0004](0004-region-and-cost-controls.md) | Co-located us-central1 pilot with bounded consumption |
| [0005](0005-provenance-and-commercial-rights.md) | Evidence lineage and fail-closed commercial rights |

Each ADR states context, proposal, alternatives, consequences and reconsideration triggers. Implemented status requires infrastructure/code and verification evidence, not merely an approved proposal.
