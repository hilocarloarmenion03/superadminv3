# Physical verification and implementation gates
2026-12-11 | Required test plan, not executed PostgreSQL tests.
The previous data-architecture/demo.sql SQLite proof passed 14 checks. It does not establish PostgreSQL compatibility, concurrency, RLS, actual provider behavior or complete ETL. This phase has checked the existing HQ project inventory (PostgreSQL 17.11), reviewed official PostgreSQL and Supabase guidance, and authored a PostgreSQL 17 retail starter DDL. No local PostgreSQL server executable or isolated hosted Third database was available in the current working context. No SQL was applied to existing production. The draft must be compiled and tested against a fresh isolated PostgreSQL 17 database before promotion to migration.

## Exact verification checklist
| Gate | Required execution/evidence |
|---|---|
| PV01 | Confirm new isolated DB identity/version, access controls, no real provider credentials, environment manifest, supported extensions; check current Supabase change log and API exposure if selected. |
| PV02 | Apply DDL from blank DB; inspect pg_catalog/constraints, indexes, foreign keys, RLS and grants. Validate SQL and rollback; generate actual migration only after review. |
| PV03 | FK/NOT NULL/typed scope negative cases: orphan order, wrong dept, missing SKU, wrong offer price, wrong account subtype, unauthorized supplier receipt. Confirm rejected operations leave no partial state. |
| PV04 | Implement and test actual current authority, immutable terms and nonoverlap of effective offer/plan/SCD versions; extension capability or lock-based equivalent. Verify old price and applicable historical dimension unchanged. |
| PV05 | Implement stock reserve/convert/release/dispatch in atomic command transactions and outbox; simultaneous final-unit buyers, partial shipment, expiry/payment and cancel/dispatch races; reconcile positions/claims/movements. |
| PV06 | Digital claim overlap and billing/interval uniqueness with actual transaction routines; late charge, exact grant scope, renewal anchor and retry. |
| PV07 | Payment operation and provider confirmation, refund caps and allocations under lock; duplicate delivery vs actual effect; uncertain external outcomes, independent HQ authorization and budget hold. |
| PV08 | Complete scoped database grants/RLS or verified trusted command boundary, role/department/resource checks, revoked auth, cross-account negative tests and no secret exposure. Test via actual nonowner runtime roles, not database owner. |
| PV09 | Capture committed outbox with versioned payload, rollback no event; durable ETL idempotent consumer/checkpoint, replay, late dimension, invalid event quarantine, corrected report. |
| PV10 | Implement complete warehouse stars and compare SQL to source by grain/date/currency/qty; customer ranks, distinct viewers, nonadditive snapshots, cross-period refunds, missing source; no unexplained discrepancy. |
| PV11 | Measure actual query/transaction plans, pool capacity, load/BI interference, retry recovery, vacuum/storage; approve T01–T14 values; add indexes/partition only when justified. |
| PV12 | Isolated restore, privacy restriction/deletion replay, provider reconciliation, staged compatible migration, verify actual critical business journeys and reports. |
| PV13 | Build versioned authentic dataset via valid source operations; all normal records linked, no orphan or incoherent histories, realistic assets and activity, no real side effects, all fixture provenance restricted. |
| PV14 | Verify every relevant role journey and actual UI copy against U01/AD01–15; no developer notes; actual required errors/terms/coverage preserved. |
| PV15 | Demonstrate course AC01–11, real SQL/ETL and actual cube/query/connected BI tool, role scope, interpretation and evaluated forecast/recommendation. |

## Starter scope and blockers
sql/retail-starter.sql is a partial DDL blueprint, not an entire migration set. It expresses typed composite foreign keys for account/order/offer/stock and exact accepted price arithmetic; primary/unique keys, row-local stock constraints, signed money events, isolated schemas, deny-by-default RLS, fact grains and index candidates. It deliberately lacks operational authorization/role provisioning, source receipt chain, stock/financial transition functions, immutable updates, nonoverlap constraints, outbox triggers, full dimension history/adjustment/ETL, grants/policies and seed. In particular, FK alone cannot establish eligibility at order time, stock conservation across rows, cumulative refund cap or actual provider verification. The starter's claim references an accepted order line rather than full checkout-before-order model; implement P08 correctly in final schema. Do not deploy or populate it as if it were complete. Complete each domain's physical DDL/routines in the implementation phase and execute PV01–15. No PostgreSQL runtime test claimed.
