# Loxada Third — Data architecture v1.0
2026-12-11 | Logical architecture baseline, with isolated SQL proof. Read [academic scope](../academic-scope.md), [domain model](../domain-model/README.md), [SRS](../requirements/README.md), [policies](../finalization/policies.md) and [analytical contract](../finalization/analytics-contract.md) first. All four systems and 14 roles remain in scope. No production schema, hosted database, deployment, actual price, or provider selected/modified.

## Design package
| File | Purpose |
|---|---|
| [oltp.md](oltp.md) | Normalized operational relation families, core attributes, PK/FK and business uniqueness, authority and transaction enforcement |
| [dimensional.md](dimensional.md) | 24 dimension designs, 42 candidate fact-grain designs, conformed bus matrix, SCD, time roles and star/snowflake/galaxy |
| [etl.md](etl.md) | Source/dataset inventory, 21 field mapping groups, event envelope, cleansing, transformation, loading, reconciliation and recovery |
| [olap.md](olap.md) | 11 logical ROLAP subject models, measure registry, query contract, four analytics types, dashboard/KPI/scorecard metadata |
| [diagrams.md](diagrams.md) | Selected logical ERDs with PK/FK and cardinalities: OLTP, star, snowflake, galaxy, anime |
| [demo.sql](demo.sql), [verify_demo.py](verify_demo.py), [validation.md](validation.md) | Isolated SQLite synthetic SQL proof, 14 observed checks, reproduction and limitations |

## Architectural decisions (proposed for Third, not actual provider commitments)
1. Logical OLTP/OLAP separation, departmental authoritative operational scopes and one governed enterprise analytical layer with subject marts/views. Physical topology deferred. Do not duplicate authoritative business records into HQ or create independent warehouse totals per role.
2. Normalized source relations and immutable accepted versions; separate order, money, fulfillment, refund, stock, rights and consumption. Exact integer minor-unit PHP amounts, explicit units, scoped stable identity, historical dates. No global customer identity merge or hardcoded commercial values.
3. Relational dimensional warehouse and ROLAP semantic/query model as baseline candidate; star default, normalized snowflake comparison for CLO03, galaxy with conformed dimensions. No arbitrary mandatory physical cube engine, duplicate snowflake production schema, or 42 required physical fact tables. Split or consolidate homogeneous grains only after review; multi-unit publication value allocation and heterogeneous observation families require explicit treatment.
4. Recoverable committed outbox or verified equivalent capture and incremental batch ETL baseline; source evidence, idempotent load, quality/quarantine, reconcile and coherent report coverage. CDC/brokers/caches conditional. Actual connector/schedule/physical storage choice follows workload and provider validation.
5. Logical bounded delegation or authoritative budget hold protocol to coordinate cross-owner commitments; atomic stock and digital acquisition claims; local transactional state and recoverable external effects. No global transaction or external call under retryable DB lock.
6. Actual plan/offer/KPI target versions configured by authorized actors; warehouse receives immutable accepted terms and actual outcomes. Subscription earned allocation proposal uses actual eligible elapsed service time, exact minor-unit deterministic rounding; finance owner approval remains launch gate. Cross-midnight engagement instrumentation remains validation gate.
7. BI prioritizes academic evidence: executable SQL, genuine multidimensional operations, highest/lowest customer ranking, proper measure aggregation, four analytics types for five Admin roles, connected industry-standard BI tool proposed companion. Tool choice/rubric and actual workload unresolved; optional mining extensions do not automatically become production features.

## Academic and implementation sequence
- First vertical slice: isolated Merchandise operational order, payment, price change, cancellation/refund; actual recoverable capture and ETL; dimensional warehouse, SQL reconciliation, cube operations and customer ranking; connected dashboard; evidence-based demand forecast and replenishment recommendation with sufficient validated history.
- Then extend Manga acquisition/readership, Anime billing/engagement/rights, Headquarters governance and technical analysis; integrate only compatible enterprise metrics. Cover all 14 role workflows and existing SRS, not just the demo.
- AC01–AC11: problem statement proposed, dataset manifest template and architecture logical design established; selected SQL proof executed. Actual collected/generated operational dataset, full warehouse DDL and ETL, interactive cube/dashboard, forecasts and validated project insights still require implementation. No claim of completed course project or teacher approval.
- Use original 538 business, 160 warehouse/failure, 32 digital cases, 24 composite gates and 20 analytical/pricing fixtures; structural design references do not certify all semantic cases. Build detailed regression and concurrency/fault tests in isolated environment.

## Next phase: physical architecture and implementation design
Choose actual DB/warehouse topology and supported engine, source connectors and BI tool after provider/cost/workload assessment (T01–T14). Review logical relational decomposition into exact DDL, data types/nullability, FK and unique/exclusion/check constraints, indexes/partitioning, privacy/RLS and service roles, transactional functions/authorization boundaries, versioned event schemas, migrations and backup/restore. Confirm actual grain, dimensions and source mappings, especially split mixed candidates; validate measure and query contracts and launch configuration. Then implement first vertical slice with real isolated operational and warehouse transactions; prove recovery and reconcile. Continue application/frontend/backend and infrastructure architecture without sacrificing BI. Keep existing production untouched.

## Physical design checkpoint
[Physical data architecture v1.0](../physical-data/README.md) selects PostgreSQL 17-compatible blueprint and partial retail DDL starter with explicit constraints and security/index strategy. [Authenticity standard](../physical-data/authenticity.md) requires coherent source records and clean UI. No PostgreSQL DDL deployed or verified in runtime; existing 14 SQLite checks separate. Full physical implementation and tests pending.

## Cross-layer dimensional correction v1.1
[Architecture Puksaan decisions](../architecture-puksaan/decisions.md) add work/edition context DWH-D25 candidate distinct from reading unit; finalize homogeneous F12/F18/F22/F31/F36 grains, provider event vs allocation, original promised interval denominator for earned subscription candidate, and retained report result/data revision. Physical dimension/fact count not fixed. AG07–08 pending.
