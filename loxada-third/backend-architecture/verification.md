# Backend architecture acceptance and What–Why Puksaan
2026-12-11 | v1.0 design verification, not software QA. All original scenarios remain governing regression inputs; mappings below at requirement/control family level. No claim of independent semantic review of all 730 scenario rows.

## Nonfunctional requirement enforcement crosswalk
| Requirement | Backend enforcement / references | Actual acceptance test still required |
|---|---|---|
| NFR-01 | API authorization; resource and property scope, DB grants/RLS, Q01–20 | all 14 roles: cross-account, cross-dept, revoked session/export, direct object and unauthorized property requests |
| NFR-02 | B01, TX01, identity adapter, scoped verification/recovery/session | invalid/replayed invite/reset, MFA and revocation, abuse controls, no enumeration |
| NFR-03 | CMD06, J14, analytics minimization and scoped customer key | privacy request, restore/replay restriction and export isolation |
| NFR-04 | adapter secret store, redaction, controlled transport/egress, restricted media | inspect code/log/client/warehouse artifacts, key rotation and network boundary |
| NFR-05 | TX02–06,08,10–15; invariant locks and constraints | concurrent final unit, budget, claim overlap, duplicate acceptance, refund cap, renewal, cancellation/dispatch |
| NFR-06 | durable command receipt and input hash, TX07–08, J01–05 | duplicate/reordered webhook, timeout after provider success, retry after commit |
| NFR-07 | immutable accepted terms, version/date semantics TX04–06,18, AQ07 | price change/refund, late dimension, historical as-of and report revision |
| NFR-08 | committed outbox, consumer receipt, J11 | crash before/after commit, publish/ack/consume, no lost or phantom event |
| NFR-09 | B12, J11–12, AQ10 | checkpoint crash, replay, source mismatch, quarantine, late records, source reconciliation |
| NFR-10 | governed semantic query, AQ01–10 | star/snowflake comparison, distinct, rates, rank ties, nonadditive snapshots, no fact fanout |
| NFR-11 | CMD39, forecast/report version, as-of holdout, decision loop | original vs restated results, insufficient data, no leakage, actual forecast error |
| NFR-12 | runtime dependency isolation, pending/unknown outcomes and recoverable intent | dependency unavailable, unaffected eligible work, actual critical journey availability |
| NFR-13 | scoped query/paging, bounded requests, DTO and revision, cache rules | latency by journey and network profile, stale filter response, no false loading result |
| NFR-14 | separate worker/BI budgets, bounded queue, backpressure and jitter | burst/soak, backlog drain and BI contention vs checkout |
| NFR-15 | J15, recovery/restore verification and reconciliation | isolated restore, provider/obligation/DW reconcile, RPO/RTO measured |
| NFR-16 | structured logs, trace and actionable scoped metrics, B11 | healthy homepage but broken checkout, missing probe, root issue vs business obligations |
| NFR-17 | typed safe accessible error/action metadata, actual media tracks, semantic report structure | frontend keyboard/screen-reader and actual media control verification; backend alone cannot establish conformance |
| NFR-18 | role-focused DTO, query revisions, draft recovery, scoped bulk outcome | responsive workflow and partial failure tests; frontend architecture pending |
| NFR-19 | versioned contracts/config, domain boundaries, effective prices/targets | authorized price change without code deployment; schema/event compatibility |
| NFR-20 | typed provider adapters, authenticated inbox, capability checks | sandbox contract tests, mismatch, timeout, out-of-order, compensation |
| NFR-21 | environment guard, separate identities/credentials, historical seed only isolated | reject synthetic source in real environment, migration and restore drill |
| NFR-22 | ETL publication coverage/cutoff, AQ10, J12 | delayed source, incomplete report, corrected revision and lag alert |
| NFR-23 | scoped audit, TX14–15, immutable evidence version | independent review, expired authority, material evidence change, audit integrity |
| NFR-24 | test matrix below, requirement linkage, reproducible fixtures | actual test execution, result/evidence and defect/retest record before launch |

## Integrity and physical control coverage
| Control | Physical / domain rules | Execution boundary |
|---|---|---|
| C01 | PD01–07,PD09–10; I01–07,I10–11,I15,I17–18 | TX01–06,08,10–15; DB enforcement |
| C02 | PD03,PD09–11; I04,I05,I09,I10,I21 | TX02,04–06,14–16,18 |
| C03 | PD06–08,PD13; I11–13,I15–16,I20 | command receipt, TX07–10,17, J01–05 |
| C04 | PD05,PD08–10; I12–14,I18–19 | TX07–14, J01–05,J09–10 |
| C05 | PD13; I20 | committed outbox, consumer receipt, J11 |
| C06 | PD03,PD14,PD16; I10,I21 | effective dates, TX18, AQ07–10 |
| C07 | PD14; I08,I16,I21–22 | MAP/F grain contracts, dimension resolution, AQ01–04 |
| C08 | PD13–14,PD16; I20–23 | J11–12, TX18, reconciliation and source coverage |
| C09 | PD13,PD15–16; I19,I25 | runtime budgets, J09,J13,J15, recovery |
| C10 | PD14–15; I22–23 | AQ01–10, scoped semantic layer |
| C11 | I24 | CMD32,CMD35,CMD39, J13, approved method/decision |
| C12 | PD01–02,PD10–12,PD15–16; I01–03,I06,I09,I23,I25 | current API/worker/export scope, privacy and runtime restrictions |

## Test layers and gates
| ID | Layer | Required evidence |
|---|---|---|
| BV01 | Unit/domain | exact money rounding/allocation, legal transition guards, rights/offer period, renewal anchor, forecast calculations, no provider in pure tests |
| BV02 | PostgreSQL integration | actual migrations/constraints, scoped FKs, nonowner permissions, immutable terms, real concurrent synchronized transactions, rollback and retries; PV01–08 |
| BV03 | API contract | request/response schemas, idempotency same vs changed input, ETag conflict, validation/mass assignment, authorization every object/property, safe error and pagination; all Q groups |
| BV04 | Provider contract | sandbox/stub explicitly labeled; timeout, duplicate/reordered event, mismatch, unknown/late success, refund failure, signed webhook, actual confirmed effect once |
| BV05 | Workers and events | crash at claim/lease, after provider success, commit/publish/ack, duplicate worker, stale fencing, outbox replay, poison quarantine, scheduler overlap, bounded retries |
| BV06 | End-to-end role journey | all 14 roles and three department cycles, HQ initiative/budget and exception authority; actual minimal coherent data, actual login/media/physical simulated milestones |
| BV07 | Warehouse/OLAP | source to actual fact/dimension/SQL reconciliation, original price/cancel/refund, SCD, replay/late corrections, cube operations/customer ranking, distinct/ratio/snapshot, report revision; AC03–08 |
| BV08 | Analytics and decisions | all five admin scopes, adequate vs insufficient data, backtest/uncertainty, constrained nonbinding recommendation and actual authorized decision/outcome; AC09 |
| BV09 | Security/privacy | scope matrix, expired/revoked session, independent approval, protected media, provider authenticity, exports, secrets, approved privacy restore; AC10 |
| BV10 | Load/fault/recovery | measured agreed T01–14, concurrent OLAP/export vs checkout, outage backlog, isolated restore and source/provider reconciliation; no destructive production tests |
| BV11 | Authenticity and UI contract | U01/AD01–16, no orphan, chronology, actual assets, causal seed, no live side effects, role-specific minimal DTO; frontend copy validation later |
| BV12 | Academic vertical evidence | reproducible source transaction, actual ETL, star/snowflake/galaxy, SQL/cube/BI tool and interpretation, presentation AC01–11 |

First slice: actual isolated retail supplier/receipt, buyer/order/price change/cancel/refund, payment sandbox, outbox+ETL, SQL/OLAP rank and connected dashboard. Include real authorized users and actual data relationships, minimal historical fixtures. Complete physical DDL and commands before running. Expand Manga, Anime and HQ thereafter. Full three-year dataset after validated system, not now. Original 538 business cases map M -> FR -> backend module/commands; 160 warehouse/failure cases C -> TX/job/analytics; 32 digital D -> B01/B09/commands. Preserve 24 composite gates and 20 analytical fixtures. Detailed per-case executable test plans and semantic coverage still pending.

## Backend What–Why Puksaan
| Decision | Verdict and reason |
|---|---|
| Modular monolith | Candidate retain: clear domain boundaries and local transactions; split service only measured need/ownership/security |
| Typed use-case commands | Required: prevents arbitrary status mutation and enforces actual business state |
| Logical command/query separation | Retain: distinct write authority vs read model; no automatic separate database or CQRS infrastructure |
| Transactional outbox and durable jobs | Required behavior: recoverable local evidence and asynchronous effects; PostgreSQL queue candidate, no mandatory broker |
| PostgreSQL functions/transactions | Required appropriate enforcement; choice between application-controlled SQL transaction and reviewed function depends actual access/connection runtime |
| Provider adapters | Retain: external uncertainty, sandbox isolation and capability verification; avoid generic abstraction without actual integration |
| Redis/cache | Conditional: public discovery or proven query pressure, never authority for stock/rights/payment |
| Dedicated search/streaming/big-data platform | Conditional on actual workload and media capability; PostgreSQL search and approved storage initially |
| GraphQL/REST | HTTP typed REST-style commands/query candidate; GraphQL not required; no raw SQL endpoint |
| Microservices/event sourcing | Reject blanket adoption; meaningful immutable events not every UI click |
| Arbitrary generic CRUD admin/SQL console | Reject: violates owner/authority boundaries and audit |
| Fully automatic financial decisions | Reject: routine deterministic actions only within authority; exceptional independent assessment |
| AI everywhere | Reject: four analytics with actual validated methods, optional mining only justified |
| Hardcoded price/stock/metrics or random seed | Reject: authorized effective config and real source evidence |
| Shared frontend shells/backend business rules | Shared rules yes, unrelated role UI no; U01 remains mandatory |
| Full runtime/technology selection | Deferred to infrastructure review; actual capabilities, costs, repo suitability, SLO and isolated DB needed |

No actual backend source code, endpoints, worker, migrations, hosted database, provider integrations or dashboards implemented in this pass. Previous 14 SQLite proof checks remain separate. Backend architecture complete at design baseline only; production readiness not established.
