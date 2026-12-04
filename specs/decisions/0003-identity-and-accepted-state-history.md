# ADR 0003 — Stable identity and accepted-state history

- Status: Proposed
- Date: 2026-12-04

## Context

The workbook already has CO-/PER-/GAM-/EVT- keys and typed relationship/source records. All 4,036 company profiles have unknown business-effective boundaries; most game identities are provisional.

## Decision

Preserve namespaced source identities and canonical IDs. Use deterministic version keys per accepting run and processing-time SCD2 on mutable accepted profiles/relationships. Keep source/business dates separately nullable. Preserve observations and field claims append-only; resolve conflicts before producing full accepted snapshots. Close/open SCD rows with two MERGEs in one transaction, under a writer lease and committed-unit ledger.

## Alternatives

Name/title keys cause false merges. Type 1 overwrites lose accepted history. Backdating all profiles to migration or crawl dates fabricates effective history. Full bitemporal interval reconstruction is unnecessary for the current requirement.

## Consequences

Reliable accepted-as-of analytics without invented real-world dates. Source-version crosswalks, field-selection lineage and explicit patch/null semantics are required. An unchanged profile can gain new supporting evidence without another version.

## Reconsideration

Customers require business-effective as-of answers, multiple intermediate states per batch, or concurrent domain writers; design and test those semantics explicitly.
