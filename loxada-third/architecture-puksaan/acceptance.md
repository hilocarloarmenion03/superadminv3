# Cross-layer acceptance and implementation gates
2026-12-11 | Architecture review only. AP01–26 findings in findings.md; controlling decisions in decisions.md. These gates are explicit prerequisites for implementation/acceptance of related capabilities, not proof of passed runtime tests.

| Gate | Must demonstrate in isolated environment | Findings |
|---|---|---|
| AG01 | Actual separate scoped identities, issuer mapping, correct role provisioning, same email case, classroom gate and real nonowner DB authorization; no direct API/asset bypass or stale role action. | AP01–03,AP13 |
| AG02 | From blank PostgreSQL: complete retail schema, exact applicable terms, order+claim+obligation+outbox atomic; stock receipt before sale, synchronized final-unit race and partial dispatch/cancel, claim expiry and unknown charge. | AP04,AP06–08 |
| AG03 | Actual one provider sandbox charge across multiple item/fee obligations, exact allocation and refund hold cap, duplicate/late confirmation and partial correction; cash, sales, return and cost reconcile independently. | AP05,AP08–09 |
| AG04 | Scoped qualified independent reviewer, exact current authorization and atomic budget/exposure; changed evidence and concurrent authority checks; no role invented. | AP10 |
| AG05 | Overlapping digital offers and exact grants, paid interval and early cessation, rights expiry and real media playback, correct telemetry and progress reset. | AP11–14 |
| AG06 | Commit/rollback/publish/ack crash and out-of-order commit, durable per-consumer receipt, replay/correction/quarantine, no lost source or phantom fact. | AP15 |
| AG07 | Final homogeneous warehouse grains, work/edition vs reading unit, actual reconciliation, no fanout, SCD and report revision retained result and data boundary; typed measures and as-of scope. | AP16–18 |
| AG08 | Explicit effective simulation clock vs actual security/recorded clocks, authentic source-generated histories, actual participation cohort including zero/negative, forecasting adequacy and selected snapshot. | AP19–20,AP26 |
| AG09 | Actual user task, role navigation and naming, no duplicate work queue/record/status, responsive skeleton/route/filter tests, actual performance and bundle evidence. | AP21–22 |
| AG10 | Actual zero-cost eligibility, isolated hosted or local runtime, bounded scheduler and overload, SMTP/media limitations, actual backup+asset+identity restore/reconciliation; no paid resources or production changes. | AP23–24 |
| AG11 | Complete course SQL/ETL/OLAP and connected BI evidence, scoped access and actual decisions, three-year dataset only after validated system, no disconnected data or demo notes. | AP25–26 |

## Small executed reasoning checks
Six pure JavaScript checks executed during review; synthetic inputs only. They verify arithmetic and illustrate counterexamples, not PostgreSQL transactions or actual application behavior:
| Test | Observed |
|---|---|
| One charge 100,000 minor units allocated to three obligations | cash=100,000, sum allocations=100,000, naive three-way repetition=300,000 |
| Partial line allocation 1,000 minor units / 3 | 333,333,334; exact sum 1,000 |
| Original 30-day promise 30,000 minor units, 10 days served | earned 10,000, unearned 20,000 under proposed elapsed-time policy |
| Actual acquired units vs net spend | participants with 0 and -500 remain participants; nonparticipant with 0 excluded |
| Retained prior report result | original 500/Accessories preserved after source changed to 650/Collectibles (simple copied object, not actual versioned report engine) |
| ID allocated before transaction commit | committed ID 1 arriving after cursor 2 missed by id>2, found by pending committed scan (simulated, not actual concurrent DB test) |
All six assertions passed. No runtime test suite executed. Previous 14 SQLite proof checks are separate and still limited.

## Implementation sequence and scope
1. Read-only existing production repo/build/dependency/DDL/runtime reuse audit. Categorize reuse as verified/needs refactor/reject/unknown. No production changes. Review actual Third starter, lockfile and installed runtime capabilities. 
2. Isolated free environment capability and access, package compatibility, actual local PostgreSQL 17. Complete minimal physical schema, migrations, current grants, business command contracts and actual transaction routines. Do not use existing production for scratch or apply partial starter unchanged.
3. First retail vertical slice including real role authentication, coherent supplier commitment and receipt, offer, buyer order, sandbox money and allocation, cancel/refund and delivered sale, warehouse outbox/load and reconciled OLAP, local connected BI tool, actual UI. AG01–03,06–07,09–11 subset relevant. Run real negative/concurrency/fault tests; fix before expansion.
4. Extend Manga, Anime, HQ and remaining roles with actual rights/media/governance, all required FR/NFR and academic evidence. Test 730 prior scenario inputs by prioritized case and full critical coverage; detailed semantic mapping not claimed. Validate actual T01–14 targets for supported environment, not invented SLA.
5. Full final three-year population only once commands/invariants/assets/ETL work; verify all source relationships and actual analytics, then final QA and academic presentation. Exact historical period/current-state cutoff still to finalize. 

No approval to spend, provision, migrate, or modify production. All findings are design corrections or gates, not closed runtime defects.
