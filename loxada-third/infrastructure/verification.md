# Infrastructure acceptance and What–Why Puksaan
2026-12-11 | v1.0 design coverage, no infrastructure tests executed. Existing inventories are observations only. All prior business, physical, backend, frontend and academic gates remain governing.

## NFR crosswalk
| Requirement | Infrastructure contract and execution gate |
|---|---|
| NFR-01 | INF08–10,15: current scoped app/DB authorization, no cross-role/exposed private schema; test real runtime identities |
| NFR-02 | INF01,09–10: separate auth realms, recovery, MFA, callbacks and token expiry; verify actual provider |
| NFR-03 | INF10–12,15,17: minimized data, protected assets/exports/backup and approved restriction restore |
| NFR-04 | INF01,04,09–10: encrypted transport, scoped secrets, rotation and redaction; actual provider security verification |
| NFR-05 | INF04–07: actual DB constraints and short transactions, capacity/lock tests; infrastructure does not itself prove invariants |
| NFR-06 | INF06–07,14: durable operation, webhook/inbox, fencing, external unknown reconciliation |
| NFR-07 | INF15,17–18: historical source preservation, compatible migration and report reconstruction |
| NFR-08 | INF06,15: local committed outbox, recoverable transport and worker replay |
| NFR-09 | INF15–17: isolated source registry, ETL/reconciliation/checkpoint, restored coverage |
| NFR-10 | INF15: governed warehouse query, bounded and scoped BI, actual SQL tests |
| NFR-11 | INF15,17: preserve report/forecast inputs and versions, sufficient history, restore lineage |
| NFR-12 | INF03,06–08,16: critical journey availability, degraded dependency isolation and actual pending state |
| NFR-13 | INF02–05,11–13: CDN, region, pool, payload and media; actual FV05 measurement |
| NFR-14 | INF05–07,15: bounded workloads/queue drain, reserve interactive capacity, scale measured |
| NFR-15 | INF17–18: independent DB/object backup, tested restore and external reconciliation |
| NFR-16 | INF16: correlated critical journeys, alerts and safe scoped diagnostics |
| NFR-17 | INF02–03,11–13: deliver usable responsive accessible content/media and preserve controls; frontend WCAG tests mandatory |
| NFR-18 | INF02–03,11–13: route/asset readiness and real layout responsive tests; no infrastructure-only usability claim |
| NFR-19 | INF10,18: config/contract versioning, pinned builds, effective business policy independent of deployment |
| NFR-20 | INF06,12–14: verified provider capability and sandbox adapter, no assumed external effect |
| NFR-21 | INF01,10,14–18: environment guards, staged compatibility and no production seed |
| NFR-22 | INF15–16: lag/coverage/revision and actual ETL cutoff; alert on missing feed |
| NFR-23 | INF10,16–18: scoped audit, release/incident/recovery authority and protected evidence |
| NFR-24 | release CI/CD and IV01–15: isolated reproducible actual results and acceptance records |

## Verification gates
| ID | Required execution and evidence |
|---|---|
| IV01 | Verify target project/account/region/plan/quotas/cost and access, isolated DB/auth/storage namespace; approved spending only |
| IV02 | Test actual source branch, target deployment and secrets guard; preview URLs protected, existing main/live domains untouched |
| IV03 | Measure PH-client network, API/DB round trips, cold/warm usable route and Web Vitals, actual region; compare proposed targets |
| IV04 | PostgreSQL runtime migration and real nonowner scopes, connection pool compatibility, max connections, actual transaction races and DB limits |
| IV05 | Actual job scheduling and processing through provider interruption, crash/lease expiry, duplicate job and backlog; critical obligations preserved |
| IV06 | Verified sandbox provider timeout/duplicate/mismatch/late result, external callback signature and no actual financial/physical/email effect |
| IV07 | Real assets upload/verification, protected media grant/expiry/revocation limitations, CDN cache leakage and cost; actual reader/player |
| IV08 | Edge/WAF/TLS, origin bypass, abuse limits and false positives, role/session/revocation, secrets and privacy negative tests |
| IV09 | Operational + BI concurrent workload, capacity/queue and query budgets, source-to-warehouse reconciliation and missing coverage |
| IV10 | Backup DB and independent media/config manifest, isolated restore measured RPO/RTO, privacy restriction replay and money/stock/access/DW reconciliation |
| IV11 | CI build/test/approval and compatible migration; verify exact artifact/commit/environment, old/new consumer compatibility and staged rollback |
| IV12 | Actual alerts for broken checkout despite homepage healthy, stalled ETL, worker backlog and missing probes; incident closure by verified evidence |
| IV13 | Actual usage forecast, storage/index/telemetry sizing, cost cap and threshold behavior; no unapproved spend or dropped accepted obligations |
| IV14 | U01/AD01–16 and classroom gate, authentic connected minimal data, no public fictional commerce, final 3-year dataset only after system validated |
| IV15 | AC01–11 and BV/PV/FV gates: complete actual supplier -> retail -> payment/refund -> ETL -> SQL/cube/BI dashboard, role QA and academic evidence |

## Technology Puksaan
Retain needed behavior, not a vendor by default. CDN for actual static/media transfer and public read projection; WAF for abuse defense; PostgreSQL for relational invariants and genuine warehouse; durable workers for external uncertainty; separate backup for objects; connection pooling and workload limits; scoped analytics and actual monitoring. Reject Vercel-only perpetual background execution, serving large video through app functions, shared public cache for private data, unauthenticated DB access, automatic provider upgrade, one cron/day for critical payment recovery, quota evasion by account proliferation, synthetic public commerce, using prior production for tests.
Conditional: Redis when distributed cache/rate needs proven, Kafka when durable Postgres queue inadequate, dedicated warehouse when contention measured, multi-region read/failover only approved RPO/RTO and proven semantics, Kubernetes when deployment scale actually requires, managed video vs self-managed HLS based on rights, cost and capacity. No mandatory service mesh, API gateway product, multi-cloud, AI gateway, or giant observability stack. Metabase external BI candidate subject rubric and safe deployment. No commercial plan purchased.
## Architecture status
Infrastructure design complete at candidate/contract level; exact stack selection next. Actual provider plans, project/region availability, function regions, current domains/branch bindings, billing/quotas, underlying dependency compatibility, isolated DB and actual runtime remain unverified. Changelog markdown access failed; current official docs used. No production changes, no provisioned resources, no test results beyond prior SQLite proof. 
