# ADR 0001 — Specification review before provisioning

- Status: Proposed
- Date: 2026-12-04
- Scope: Repository and Phase 1 delivery

## Context

The owner requested spreadsheet-grounded specifications and architecture/cost review before implementation. The repository contains design placeholders; the workbook includes a relational seed and PostgreSQL-oriented guidance, but no deployed production controls were observed.

## Decision

Complete the requested specs structure and reviewable SQL examples first. Preserve observed source facts separately from proposals. Make documentation changes only; leave unrelated repository files untouched. Do not provision GCP or deploy pipelines.

## Alternatives

Direct provisioning would skip the requested review. A generic architecture without inspecting the source would miss existing keys, provenance and uncertainty.

## Consequences

The owner can approve a concrete architecture and cost envelope. Examples are not execution-tested against GCP. Deployment, benchmarking and source-rights approval remain explicit later work.

## Reconsideration

Upon owner approval, record the implementation scope and mark approved decisions Accepted. Never infer implementation approval from this ADR.
