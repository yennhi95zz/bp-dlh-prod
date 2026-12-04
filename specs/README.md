# Specifications

This directory is the source of truth for the proposed Phase 1 design. Documents are **drafts pending review**, not assertions that GCP is deployed.

| Spec | Purpose |
|---|---|
| [01-product-scope.md](01-product-scope.md) | Goals, consumers, scope and acceptance criteria |
| [02-source-contract.md](02-source-contract.md) | Input inventory, provenance, validation and ingestion contract |
| [03-architecture.md](03-architecture.md) | Low-cost GCP lakehouse layers and data flow |
| [04-data-model.md](04-data-model.md) | Core games ecosystem entities and relationships |
| [05-scd2.md](05-scd2.md) | SCD Type 2 history and idempotent merge design |
| [06-operations-cost-security.md](06-operations-cost-security.md) | Operations, spend limits, privacy, rights, access |
| [07-roadmap.md](07-roadmap.md) | Deliverable phases and definition of done |
| [decisions/0001-spec-first.md](decisions/0001-spec-first.md) | Initial architectural decision record |

## Conventions

- Record confirmed facts separately from assumptions and design proposals.
- Every external fact should carry its source URL, collection timestamp and review status.
- Keep schema changes and architectural decisions versioned.
- Use UTC timestamps; store a source's original timezone where relevant.
- Never use an AI model's answer as the only evidence for a factual claim.

## Open decisions

1. Inspect the actual Google Sheets tabs, headers, sample rows and data permissions before finalizing schemas.
2. Confirm preferred GCP project, region, expected volumes and billing/free-tier eligibility.
3. Decide which entities require SCD2 vs append-only observations or simple current-state tables.
4. Validate commercial redistribution rights for each source before monetization.
