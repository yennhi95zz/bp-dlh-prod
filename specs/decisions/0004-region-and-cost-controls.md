# ADR 0004 — Single-region pilot and bounded consumption

- Status: Proposed
- Date: 2026-12-04

## Context

Near-zero initial operating cost is a priority. Data residency requirements and shared billing-account allowances are not confirmed. Current rates support a very small batch workload at low cost.

## Decision

Propose us-central1 for storage, warehouse and batch runtime, subject to owner/residency approval. Use on-demand analysis, no reserved slots or idle servers. Target $0–$2/month pilot service spend; propose a $5 budget alert, query byte limits, daily custom quota, finite job retries, staging expiry and raw retention. Consider a Cloud Run service-specific spend cap where eligible.

## Alternatives

Singapore may be appropriate for residency or serving requirements; reprice if selected. Multi-region replication, capacity commitments and always-on compute add costs not justified by this workload.

## Consequences

Co-location simplifies transfers. The proposal does not guarantee zero spend or a project-wide hard ceiling. Query volume, shared free allowances, raw retention and customer egress can change the bill. The verified cost model is in 06-cost-optimization.md.

## Reconsideration

Residency restrictions, paid-customer latency, sustained consumption, or revised prices/free-tier eligibility.
