# Loxada Third — Comprehensive backend architecture v1.0
2026-12-11 | Application architecture baseline, not implementation. All four systems and 14 roles. Governing references: [SRS](../requirements/README.md), [domain model](../domain-model/README.md), [policies](../finalization/policies.md), [logical data architecture](../data-architecture/README.md), [physical blueprint](../physical-data/README.md), [academic scope](../academic-scope.md), [authenticity U01/AD01–16](../physical-data/authenticity.md).

| File | Scope |
|---|---|
| [boundaries.md](boundaries.md) | 12 backend modules, layers, departmental ownership, dependency and source-of-truth rules |
| [commands.md](commands.md) | 40 typed command families with actors, guards, committed outcomes and source traces |
| [api-authorization.md](api-authorization.md) | 20 API capability groups, request/response, idempotency, revision, security and resource authorization |
| [workflows.md](workflows.md) | 18 transaction protocols, retail vertical slice, cross-department initiative and financial correctness |
| [runtime.md](runtime.md) | Durable outbox/consumer and job execution, 16 job families, provider adapters, retry/recovery/observability |
| [analytics.md](analytics.md) | Operational query/search, ETL/semantic compiler, 10 analytical operator contracts, four analytics and authentic import |
| [verification.md](verification.md) | 24 NFR crosswalk, 12 integrity controls, 12 backend verification gates, Puksaan and limitations |

## Architecture decisions
- Modular monolith candidate with separately runnable workers and analytical query workloads; logical modules not mandatory microservices. Four distinct departmental interfaces and scoped identities. Actual repository/deployable topology, framework, provider and runtime not selected.
- Business commands and queries distinct, current actor/role/resource/authority at execution. No raw client CRUD/status/amount writes. Database constraints and locked transactions protect invariants; local committed state, evidence and command receipt/outbox durable together. No external network under retryable transaction.
- Recoverable async jobs and verified provider adapters, operation identity distinct from delivery identity, bounded retries, fencing and reconciliation. PostgreSQL-backed queue candidate; dedicated broker/cache/search conditional. No global transaction, no exactly-once delivery claim.
- Actual DW/BI is first-class: source mapping, dimensional facts, governed SQL ROLAP, query/rank/coverage, reports/scorecards and validated prediction/prescription. Connected academic BI tool TBD.
- Preserve U01 no developer/demo/academic notes in ordinary UI, legitimate operational notices remain. AD16 three-year final population only; minimal coherent isolated testing may start 2022, exact full range/cutoff pending. No real external effects, no arbitrary facts or orphan transactions. Synthetic provenance separately documented.
- No new roles/commercial policies/actual prices. 94 FR and 24 NFR references are architecture coverage, not implementation status; previous 730 cases retained. Full semantic test mapping and actual test evidence pending.

## Next
Frontend/interaction architecture driven by role journeys and query/command DTOs, then infrastructure/deployment and actual provider/stack/reuse review (including existing production separation). Cross-layer What–Why Puksaan before implementation. Isolated PostgreSQL 17 setup and complete retail vertical slice, actual constraints/transaction routines/permissions/ETL/cube/dashboard and BV01–12/PV01–15/AC01–11 verification. Expand all domains, run real QA, only then populate three years and final academic evidence. No production code, schema, deployment or data changed.

## Frontend handoff completed at design level
[Frontend architecture v1.0](../frontend-architecture/README.md) derives task-specific navigation, query/command state, exact loading layouts, responsive interaction, media and BI from backend contracts. Framework, actual UI and runtime tests pending. Next: infrastructure/deployment architecture and cross-layer review.

## Infrastructure handoff
[Infrastructure architecture v1.0](../infrastructure/README.md) establishes candidate execution, worker, database/connection and analytical isolation, provider adapter boundaries, deployment and recovery contracts. Exact stack and actual runtime validation pending.

## Cross-layer clarification v1.1
[Architecture Puksaan decisions](../architecture-puksaan/decisions.md) resolve checkout timing, money-event/allocation grain, finite hold with unknown payment, local budget authority, current grant checks, earned allocation, consumer disposition and report revision. These supersede conflicting illustrative protocol wording; actual implementation and tests pending.
