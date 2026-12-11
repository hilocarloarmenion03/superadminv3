# Physical data architecture v1.0
2026-12-11 | PostgreSQL 17-compatible design baseline, partial DDL starter, not deployed.
Read [logical data architecture](../data-architecture/README.md), [academic scope](../academic-scope.md), [SRS](../requirements/README.md), [domain model](../domain-model/README.md) and policies first.

| File | Purpose |
|---|---|
| [architecture.md](architecture.md) | Physical type/namespace/storage/role/index/transaction/ETL and migration blueprint, PD01–16 enforcement requirements |
| [authenticity.md](authenticity.md) | User-directed permanent U01 clean UI and AD01–15 authentic connected data standards, isolation/provenance, seed order and quality gates |
| [sql/retail-starter.sql](sql/retail-starter.sql) | Partial PostgreSQL 17 retail + warehouse DDL starter, not applied or production ready |
| [verification.md](verification.md) | PV01–15 implementation and actual validation gates, explicit limitations |

Decisions: PostgreSQL 17 compatible baseline, one new isolated environment with logically private source/warehouse namespaces proposed for first vertical slice, no existing production DB merge. Runtime role and actual environment/provider/BI tool selection pending. Actual existing HQ PostgreSQL 17.11 confirmed read-only; no new isolated project provisioned. Current architecture accommodates all four systems, but executable draft covers partial retail slice only. No SQL migration applied, runtime PostgreSQL proof unavailable, existing SQLite proof remains separate. User's no-notes and authentic-data rules apply to every future UI and seed implementation. Fictional classroom dataset must be transparently documented in restricted academic provenance and isolated from live commerce; ordinary user-facing UI has only actionable business content. No new data, roles, prices or production changes. Next: provision isolated environment after actual provider/cost validation, complete and execute first vertical slice physical DDL, transactions, ETL, permissions, authentic data and cube/dashboard, then expand all domains. Application/backend/frontend architecture still needed.

## Backend execution handoff
[Backend architecture v1.0](../backend-architecture/README.md) specifies transaction protocols, authorization, recoverable operations and BI execution on this physical blueprint. Exact PostgreSQL migrations, routines, runtime grants and isolated tests remain pending. AD16 adds phased final three-year population.

## Cross-layer correction — mandatory before migration
[Architecture Puksaan decisions](../architecture-puksaan/decisions.md) supersede conflicting starter examples: explicit final quote acceptance is checkout initiation; canonical provider money event independent of line, typed allocations, stock movements/shipment evidence, current grant check and immutable accepted terms vs controlled effective interval. Do not execute retail-starter.sql as final schema. AG01–04 required.
