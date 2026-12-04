# ADR 0005 — Traceable evidence and commercial rights gates

- Status: Proposed
- Date: 2026-12-04

## Context

The source has 25,930 observations and a separate Contacts tab, but no source-specific commercial rights registry. Research confidence and public availability do not establish permission to redistribute.

## Decision

Link accepted fields to claims, observations, source documents and ingestion runs. Keep confidence, review approval and rights as separate decisions. Store contacts and their raw payloads behind a separate restricted boundary. Block unknown, prohibited, expired or revoked rights from commercial products. Version releases with field/source lineage, hashes, attribution and explicit usage scope.

## Alternatives

A company-wide licensed flag loses mixed-source restrictions. Selling all public-source facts without per-source review creates unassessed rights and quality exposure. A billing/API platform before an approved dataset adds no source trust.

## Consequences

Initial products can be small approved extracts. Steward review and a source-rights inventory are necessary before monetization. Deletion/suppression procedures may override normal append-only retention.

## Reconsideration

New licensed sources, permitted product forms, customer contracts or privacy/rights obligations change the release rules.
