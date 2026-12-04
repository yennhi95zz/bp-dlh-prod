# ADR 0002 — Native BigQuery and a single batch job

- Status: Proposed
- Date: 2026-12-04

## Context

The source has approximately 69,220 canonical data/provenance rows and a read-heavy periodic research workflow. No streaming or low-latency customer API requirement is established.

## Decision

Archive compressed immutable source objects/manifests in private GCS Standard. Use native BigQuery staging/Silver/Gold tables and views, on-demand analysis. Use one manually invoked Cloud Run Job for extraction, validation, loads and SQL; serialize all Silver publication. Add one Scheduler trigger only when refresh cadence warrants it.

## Alternatives

GCS-only external tables reduce native copies but complicate stable accepted state. BigLake/Iceberg support multiple engines but add unnecessary decisions now. Composer, Dataflow, Spark, managed OLTP and GKE are deferred.

## Consequences

Few running components, standard SQL and portable raw artifacts. BigQuery is the analytical warehouse; this is not a latency-optimized API backend or an open-table-format transaction lake. Explicit validation and single-writer control are required.

## Reconsideration

Multiple query engines, unreliable single-job dependencies, measured batch bottlenecks or customer-serving latency requirements.
