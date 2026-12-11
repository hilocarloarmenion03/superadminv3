# Loxada Third — Comprehensive Infrastructure and Deployment Architecture v1.0
2026-12-11 | Candidate architecture, not deployed. Governing SRS, business policies, domain model, data, backend, frontend, academic and authenticity specifications remain unchanged.

| File | Scope |
|---|---|
| [topology.md](topology.md) | Read-only four-account inventory, regions, environment boundaries, deployment topology and provider comparisons with current official sources |
| [runtime-security.md](runtime-security.md) | INF01–18 network, CDN, WAF, database/pooling, queues/workers, storage, security, observability and recovery |
| [release-operations.md](release-operations.md) | CI/CD, staged migrations, rollback, initial workload and operating goals, backup/RPO/RTO, incident and cost model |
| [verification.md](verification.md) | All 24 NFRs, IV01–15 actual validation gates and infrastructure Puksaan |

## Decisions for further review
- Existing four database projects all us-east-1, PG 17.11.0.018 active healthy inventory status. No Third DB found in the four connected account inventories. Candidate colocated Singapore web/API/worker + new isolated PG17 DB for initial integrated academic slice; measure actual latency and availability. No relocation or merge of existing production.
- Four independently served role-specific interfaces, modular application runtime, durable worker execution outside request lifecycle, private transactional and dimensional schemas with workload isolation; separate warehouse compute when warranted. Provider choices and account/plan allocation not final.
- GitHub + Vercel + Supabase baseline candidates, PostgreSQL durable jobs/managed scheduler, protected object storage (R2 candidate), secure video delivery, WAF/CDN, read-only Metabase candidate. No automatic Redis/Kafka/Kubernetes/multi-cloud or paid service; Vercel Hobby noncommercial limits and cron restrictions verified; actual hosted worker/scheduler and billing gates pending.
- Explicit classroom/local/CI/live separation, protected URLs, synthetic data and sandbox effects never enter public commerce. U01 clean ordinary UI and AD16 final three-year population only after validation; minimal authentic earlier fixtures. Actual costs and performance not measured. No code, database, deployments, data or cloud configuration changes.

## Next checkpoint
Technology Stack Selection and comprehensive cross-layer What–Why Puksaan: inspect actual repo/build/dependency and integration capabilities, compare reusable code only when justified, select exact supported runtimes/versions, approved environment and budget. Resolve numeric NFR targets and verify actual provider access, quotas/plan, regions, media and BI connector. Build and test isolated PostgreSQL vertical slice, all role flows and actual academic DW/BI evidence. Existing production remains untouched. No provisioning or purchase authorized in this planning pass.

## Controlling cost and region decision
[Technology Stack Selection v1.0](../technology-stack/README.md) implements the user's hard zero-cost constraint and Singapore preference. Paid candidates here are superseded for Third; free-hosted profile conditional on verified quotas/terms, full local fallback. No existing production migration or paid resources authorized. Previous production SLA and cost estimates are not commitments.
