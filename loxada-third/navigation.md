# LOXADA Third — Planning entry point
Last updated: 2026-12-11.

This folder is the persistent planning reference for the entire Loxada enterprise, not just Headquarters. Read in order:
0. [Finalized logical BPO v1.0](finalization/README.md) — current controlling design policies, analytical contract and validation.
1. [CBP.md](CBP.md) — consolidated reviewed business baseline, all 14 account types, enterprise cycles, boundaries, integrity and conceptual information.
2. [BPO.md](BPO.md) — optimization inventory, role-specific requirements, automation, UI principles, stress scenarios and acceptance direction.
3. [BPO consolidation v0.3](consolidation/README.md) — current optimized mechanisms, role workflows, first-class warehouse/OLAP/analytics requirements and all 538 scenario assignments.
4. [Comprehensive BPO Puksaan v0.4](puksaan/README.md) — current review refinements, role/mechanism/BI verdicts and targeted acceptance gates.
5. [decisions.md](decisions.md) — established direction, proposed decisions, open commercial policies.
6. [Scenario lab](scenarios/README.md) — 538 scenario-driven BPO cases, role-specific optimizations and acceptance criteria.
7. [diary.md](diary.md) — checkpoint and continuation instructions.

## Mandatory implementation prerequisite

**Read the [documentation-first implementation gate](implementation/documentation-first.md) before every implementation task.** The governing documentation is authoritative; compare existing behavior to its requirements before coding. See the [current alignment audit](implementation/documentation-alignment-audit.md). This requirement applies to all four systems.

## Continuation protocol
Read these files before resuming planning. Do not rely on chat context alone. Keep documents synchronized whenever decisions change; distinguish established requirements from proposed design and open policies. If BPO exposes a missing CBP responsibility, explicitly revise CBP and record why. Do not blindly copy existing code/schema/data. First-pass CBP, broad BPO review, 538 scenario simulations and BPO consolidation v0.3 are documented. Data Warehousing/BI is a first-class academic focus. Comprehensive BPO Puksaan v0.4 completed at logical planning level; 538 primary references structurally verified and 24 targeted composite gates specified. Logical BPO v1.0 is finalized with design-policy defaults and targeted gap walkthrough; next: operational and dimensional data architecture and detailed acceptance-test planning. Then design logical and physical data architecture, backend/frontend/infrastructure, audit existing implementation for reuse, implement and verify. Keep existing production untouched during planning.

This is a clean Next.js/Tailwind/Supabase Auth starter code branch. Its starter does not establish business roles, RLS or business tables. A hosted database must be separately isolated and verified before any application migration. Never connect Third to production for writes; never commit credentials. No cloud database reset or migration implied by branching GitHub.

## Current checkpoint — finalized logical BPO v1.0
Start with [finalization/README.md](finalization/README.md), then [policies](finalization/policies.md), [analytical contract](finalization/analytics-contract.md) and [validation](finalization/validation.md). Earlier v0.3/v0.4 stage descriptions are historical. Next phase is operational + dimensional data architecture, not further broad exploration. Actual launch values, policy compliance, provider/staffing configuration, schema and QA remain pending. Keep production untouched.

## Data warehouse scenario exploration
Read [warehouse scenario lab](warehouse-scenarios/README.md) before transactional/dimensional schema design. 100 historical-data cases across all four systems and cross-system integration; price changes, cancellations, adjustments, SCD, source events, fact grain, time roles, ETL and correct OLAP outcomes. BPO v1.0 remains controlling; the lab supplements architecture requirements. No production changes.

## Warehouse integrity consolidation checkpoint
[Warehouse scenario lab](warehouse-scenarios/README.md) now contains 160 cases: 100 historical and 60 research-derived adversarial cases. Read [research](warehouse-scenarios/research.md), [consolidated controls](warehouse-scenarios/consolidation.md) and [traceability](warehouse-scenarios/traceability.md) before designing operational and dimensional schemas. This supplements finalized BPO v1.0, does not choose infrastructure or change production. Next: logical operational and dimensional architecture with enforceable invariants and source-to-warehouse contracts.

## Digital business process checkpoint
Read [documentation map](documentation-map.md) for classification and authority. [DBP.md](DBP.md) adds 20 logical digital lifecycle processes and [32 targeted scenarios](digital-processes/scenarios.md), covering account participation, verification/invitation, recovery, security, electronic interactions, privacy and continuity. CBP and finalized BPO v1.0 remain controlling; DBP supplements them. BPO applies to both core and digital processes; BI and integrity have separate canonical references. Next: operational and dimensional architecture, including digital account lifecycle/evidence and permissions. No code/schema/production changes.

## Current checkpoint — SRS v1.0
Start with [Requirements](requirements/README.md). Consolidated 94 functional requirements (28 shared, 42 role/physical, 24 BI) and 24 nonfunctional requirements, 14 measurable target areas, and crosswalk to all 17 mechanisms, 20 digital processes, 12 integrity controls and 14 roles. Existing scenario libraries remain acceptance inputs. This is a logical requirements baseline, not implementation or executed tests. Next: domain modeling (entities, identities, relationships, state machines, authority, invariants and evidence contracts), then parallel OLTP/dimensional architecture. Actual provider/workload/launch configuration remains pending. Keep production untouched.

## Current checkpoint — domain model v1.0
Start with [domain model](domain-model/README.md). 12 logical domains, 65 concept groups/cardinalities, 30 lifecycle families, 25 invariants, all 14 role authority scopes, 20 operational-to-warehouse evidence families. SRS and policy baseline remain controlling. Next: parallel logical OLTP and dimensional data architecture, field-level source mappings and test design. No physical schema/provider choice or production changes.

## Academic alignment checkpoint — supplied DW/BI course scope
Read [academic-scope.md](academic-scope.md) before data architecture. Maps all 10 CLOs, 8 course topics and 11 proposed academic evidence gates to Loxada. Explicitly adds academic deliverables for star/snowflake/galaxy design comparison, SQL, actual ETL and cube queries, connected BI tool demonstration, scorecards, dataset provenance, insights and presentation. Prediction remains core; classification/clustering/association rules are conditional academic extensions, not mandatory production features. Next: prioritize a reproducible vertical DW/BI slice while designing parallel OLTP and dimensional architecture. Existing SRS and commercial policies unchanged; teacher-specific rubric/tool not verified.

## Current checkpoint — data architecture v1.0
Start with [data architecture](data-architecture/README.md). Logical normalized OLTP relations and constraints, 24 dimension and 42 candidate fact-grain designs, 21 source mapping groups, 11 ROLAP subject models, star/snowflake/galaxy ERDs and isolated SQL proof with 14 observed checks. Academic scope governs. Next: physical architecture/engine, exact DDL/permissions/transaction and event contracts, connected BI tool and vertical implementation design. No production or hosted DB changes.

## Current checkpoint — physical data architecture v1.0
Read [physical data architecture](physical-data/README.md), especially [authenticity and clean UI](physical-data/authenticity.md). PostgreSQL 17-compatible blueprint (PD01–16), partial retail/warehouse DDL starter and PV01–15 verification gates. User explicitly requires no developer/demo notes in ordinary UI and authentic linked business histories generated via valid operations, with fictional academic data isolated and documented separately. Existing HQ project PostgreSQL 17.11 read-only inventory verified; no isolated project provisioned or PostgreSQL DDL applied. Next: isolated physical implementation and backend/application design, vertical SQL/ETL/OLAP proof. No production changes.

## Next checkpoint — backend architecture and phased population
User confirmed final population of three years of authentic coherent fictional business activity; minimal authentic test data earlier, permitted start in 2022. See AD16 in [authenticity](physical-data/authenticity.md). Proposed 2022–2024 period remains subject to final demonstration cutoff. Next design backend/application architecture (domain modules, authority, command/query contracts, transactions, workers, integrations, media, error/recovery and analytical query boundaries); review infrastructure and isolated runtime, then implement a complete retail-to-warehouse vertical slice before full expansion. No bulk data generation until final phase; no production changes.

## Current checkpoint — comprehensive backend architecture v1.0
Start [backend architecture](backend-architecture/README.md): 12 modules, 40 command families, 20 API capability groups, 18 transaction protocols, 16 job families, 10 analytical operators and 12 verification gates. Explicit current authorization, recoverable events/worker, query and BI contracts, U01/AD16, Puksaan. Next: frontend interaction architecture, infrastructure/stack/reuse review and isolated vertical implementation. No runtime/code/database/deployment changes.

## Current checkpoint — comprehensive frontend architecture v1.0
Read [frontend architecture](frontend-architecture/README.md). Researched performance/loading, naming/IA, ecommerce filters, task workflows, accessibility and BI. 14 role navigation and journey proposals, 12 UX patterns, 18 component contracts, 18 frontend verification gates; all 94 FR/24 NFR referenced at family level. Destination-matching skeletons, actual route readiness and Core Web Vitals, proposed local budgets, one primary workspace, distinct site designs, U01 and AD16. Next: infrastructure/deployment and stack/reuse review, cross-layer Puksaan, isolated implementation. No actual UI, data or deployment changes.

## Current checkpoint — Infrastructure and Deployment Architecture v1.0
Read [infrastructure](infrastructure/README.md): verified four existing DB inventories (all US East, PG17.11), isolated topology and Singapore candidate, 18 infrastructure contracts, CI/CD, workers/media/security/backup/capacity/cost, 15 verification gates and all 24 NFRs. No provider plan selected or resources provisioned. Next technology stack selection and cross-layer Puksaan, repo reuse assessment and isolated vertical implementation. No production changes.

## Current checkpoint — Technology Stack Selection v1.0
Read [technology stack](technology-stack/README.md). User confirmed zero incremental software/cloud costs and Singapore where possible. 23 selected components, 10 free-tier constraints, 12 acceptance gates; new isolated free Singapore DB if available and Vercel sin1, full local fallback. No paid R2/Stream/worker or plan upgrade; no quota circumvention. Next comprehensive cross-layer Puksaan and reuse audit, then isolated implementation. No production or resource changes.

## Current checkpoint — Comprehensive Architecture What–Why Puksaan v1.1
Read [cross-layer review](architecture-puksaan/README.md), then [controlling decisions](architecture-puksaan/decisions.md). 26 findings (19 P0, 7 P1), 11 acceptance gates, six passed synthetic reasoning checks, no runtime tests. Corrections cover scoped identity, classroom boundary, checkout timing, money grain, stock/rights/renewals, report revision, event capture, frontend scope and zero-cost execution. Next read-only actual prior repo reuse audit and isolated implementation; no bulk population or production changes.

## Current checkpoint — Existing Implementation and Reuse Audit v1.0
[Reuse audit and Singapore migration plan](reuse-audit/README.md): four legacy main trees and Third starter inspected, 30 reuse decisions, 8 region gates. All four existing Supabase orgs Free and databases US East; aggregate 101.23 MB, 70 auth accounts, 38 object records, 16 active cron jobs. Recommend fresh isolated Third Singapore DB first if free slot verified; legacy migration separately authorized, no in-place region switch. Next isolated runtime setup and actual vertical implementation. No production changes.

## Current checkpoint — clean-room HQ v3
User directed independent clean-room code, no copying previous implementations. New [HQ repository](https://github.com/hilocarloarmenion03/superadminv3) main cleaned (commit 1865a951cf3d4947a7b8d1cf92587e3a84402a76); separate superadminv3DB in Singapore verified. Original `superadmin/third/loxada-third` remains authoritative planning documentation. Three department deployments forthcoming. No new business features/schema/data. Reconcile separate deployment/database topology with earlier monorepo/single-DB assumption before implementation, preserve department scope and genuine DW/BI. Zero-cost constraint remains.

## Current checkpoint — clean-room MangaLightNovel v3
New [MangaLightNovel repository](https://github.com/lozadatech01/mangalightnovelv3) main cleaned (a9e369597d1505020037aa0e9a126c6975df3c16); separate mangalightnovelv3DB Singapore verified. HQ and MangaLightNovel foundation clean; Anime and Merchandise pending. No business implementation, schema/data or legacy import. Maintain clean-room and zero-cost constraint; resolve four-DB architecture before business implementation.

## Current checkpoint — clean-room Anime v3
New [Anime repository](https://github.com/hebratech01/animev3) main cleaned (da3d494afa08bafc5dc4dd0eb790f947db46edb1); separate animev3DB Singapore verified. HQ, MangaLightNovel and Anime foundations clean; Merchandise pending. No business implementation, schema/data or legacy import. Maintain clean-room and zero-cost constraint; resolve four-DB architecture before business implementation.

## Current checkpoint — Four-system integration v1.0
[Integration architecture](integration-architecture/README.md) is controlling for the actual four V3 repos/DBs; supersedes single DB and monorepo assumptions. Next actual implementation IX01–02, then HQ authority and central ETL/OLAP. Initial event contract code and 18 structural assertions; no deployed integration endpoints/schema. No further broad planning.

## Actual implementation checkpoint 01
[First execution checkpoint](implementation/checkpoint-01.md): three applied migrations in two V3 DBs; Merchandise private retail core, HQ warehouse and authority holds. Actual rollback SQL tests passed. Continue IX01–05 runtime auth, remote authority/source transport and real UI/BI; no more broad planning.

## Actual implementation checkpoint 02
[Authentication and database binding](implementation/checkpoint-02.md): four auth migrations, 14/14 SQL role tests, deployed sign-in and anonymous redirects, all four actual Data API readiness HTTP 200 in Singapore. Real positive login/enrollment, classroom boundary, lockfile and full runtime acceptance pending. Continue implementation, no broad planning.

## Actual implementation checkpoint 03
[Enrollment and authentication lifecycle](implementation/checkpoint-03.md): nine applied V3 migrations, 15 distinct SQL suite/system checks, 14 role regression checks, deployed enrollment/recovery routes and anonymous access denial. [Authorized staff bootstrap](implementation/bootstrap-auth.md) required for real account sessions; email/redirect configuration and positive login tests remain open. No persistent records or legacy changes.

## Initial account and classroom access QA

[Checkpoint 03 follow-up](implementation/checkpoint-03.md#classroom-access-and-initial-account-qa-follow-up) records all-deployment Vercel Authentication across the four V3 apps and the outstanding direct Supabase Auth boundary. Initial accounts and genuine session QA are pending.

## Initial accounts provisioned and verified

The [initial account and authentication QA results](implementation/checkpoint-03.md#initial-account-provisioning-and-live-auth-qa) supersede the earlier direct Auth network blocker. All 14 V3 accounts have local roles and genuine Supabase login verification. Hosted Auth policy configuration and email verification/recovery remain open.


## Current alignment checkpoint — routine and exceptional authority
Read [documentation-first gate](implementation/documentation-first.md), [alignment audit](implementation/documentation-alignment-audit.md), and [authority alignment checkpoint](implementation/authority-alignment.md) before any further implementation. P09/P10 standing procurement and routine paid cancellation baseline corrected, seven primary Merchandise Admin workspaces; remaining documented contradictions and integrated QA open. Do not advance to MangaLightNovel.


## Current checkpoint — second implementation alignment review
Read [second documentation-to-implementation review](implementation/documentation-alignment-review-02.md) alongside [mandatory gate](implementation/documentation-first.md) and [authority checkpoint](implementation/authority-alignment.md). 36 cross-layer findings, includes missing Executive/Technical Administrator CBP beyond Merchandise approval. Prioritize confirmed correctness contradictions, then missing HQ responsibilities, shared workflows, warehouse/OLAP and acceptance. No new implementation or commercial policy decision in audit.


## Current checkpoint — second review corrections
Read [documentation-first gate](implementation/documentation-first.md), [second review](implementation/documentation-alignment-review-02.md) and [corrections checkpoint](implementation/second-review-corrections.md). B12/B14/B15/B19 corrected in part, latest Merchandise production Ready, remaining acceptance and business process gaps open. Continue P09/P10 and P06/P08 alignment, HQ initiatives/technical responsibilities and BI; do not advance to MangaLightNovel.


## Current checkpoint — customer terms, remedies and inventory
Read [documentation-first gate](implementation/documentation-first.md), [second review](implementation/documentation-alignment-review-02.md), [latest alignment checkpoint](implementation/customer-remedy-inventory-alignment.md). B13/B16/B17 partial corrections deployed; B10/P06 compensation is next, then remaining physical exceptions, HQ core responsibilities and complete DW/OLAP, genuine acceptance. New checkout requires actual Executive-approved customer terms delivered to Merchandise. No invented approval or historical population; do not advance to MangaLightNovel.


## Current checkpoint — P06 advance and balance
Read [documentation-first gate](implementation/documentation-first.md), [prior alignment](implementation/customer-remedy-inventory-alignment.md), [supplier compensation checkpoint](implementation/supplier-compensation-advance.md). Complete P06 credit and fixed-fee/recovery, remaining physical exceptions, HQ core responsibilities, DW/OLAP/analytics, integrated acceptance. Do not advance to other departments yet.

## Current checkpoint — targeted supplier concerns, custody and technical health
Read [documentation-first gate](implementation/documentation-first.md), [P06 advance and balance checkpoint](implementation/supplier-compensation-advance.md), and [targeted alignment checkpoint](implementation/targeted-alignment-custody-health.md). Exact supplier payable concerns and quarantine removal and factual technical health implemented in part. Complete outstanding contract compensation, physical exceptions, HQ initiatives/technical lifecycle, DW/BI and genuine integrated acceptance. Do not advance to MangaLightNovel or Anime.

## Current checkpoint — supplier negotiation and completion
Read [documentation-first gate](implementation/documentation-first.md) and [supplier negotiation/completion checkpoint](implementation/supplier-negotiation-completion.md). Pre-binding quotation revision lineage and separate supply/financial reconciliation implemented with two structural rollback suites passed. Complete remaining P06 fixed fee, credit and recovery, physical exceptions, HQ core duties, DW/BI and genuine IX02–IX06 acceptance; no other-department expansion.

## Current checkpoint — normal supplier completion evidence
Read [documentation-first gate](implementation/documentation-first.md) and [supplier completion record](implementation/supplier-completion-record.md). Normal accepted-unit supply/settlement completion record is evidence-versioned and superseded when later concerns arise; structural regression passed. Finish P06 remaining compensation methods, physical exceptions, HQ responsibilities, DW/OLAP and genuine IX02–IX06 acceptance; hold other departments.

## Current checkpoint — P06 fixed-fee compensation
Read [documentation-first gate](implementation/documentation-first.md) and [fixed-fee checkpoint](implementation/fixed-fee-compensation.md). Exact fixed total with negotiated acceptance allocation implemented across both systems and DW, rollback tests and production builds passed. Complete credit/recovery and remaining P06 semantics, physical/HQ/DW responsibilities and genuine IX02–IX06 acceptance. Hold MangaLightNovel and Anime.

## Current checkpoint — P06 supplier credit application
Read [documentation-first gate](implementation/documentation-first.md) and [supplier credit checkpoint](implementation/supplier-credit-application.md). Negotiated credit scope, actual note and noncash/advance/cash allocation implemented across both systems and DW; four new and four prior rollback suites passed; production Ready. Next advance recovery and authorized amendment/termination, physical exceptions, HQ responsibilities and DW/OLAP, genuine IX02–IX06. Hold other departments.

## Current checkpoint — Merchandise first / advance recovery
Read [documentation-first gate](implementation/documentation-first.md) and [advance recovery checkpoint](implementation/supplier-advance-recovery.md). Owner prioritizes finishing Merchandise first. Exact agreed unused advance recovery implemented with separate warehouse fact; rollback regressions passed and production ready. Next authorized contract amendments/termination, remaining physical/customer/after-sales and BI processes, genuine acceptance; HQ only as necessary dependency. Hold MangaLightNovel and Anime.

## Current Merchandise checkpoint — parallel ownership and mixed inspection
This session: Merchandise first, then HQ. Anime separate session; MangaLightNovel may be separate. See [mixed inspection checkpoint](implementation/mixed-supplier-inspection.md). Previous hold is not a prohibition on separate owners implementing their own department; acceptance gates unchanged. Coordinate shared interfaces; use current main and preserve peer namespaces. Finish remaining Merchandise requirements and acceptance before independent HQ work.


## Current checkpoint — owner-authorized parallel Anime track
Owner authorizes Anime implementation in parallel with Merchandise, superseding the Anime hold in earlier checkpoints. See [diary](diary.md#2026-12-12--owner-authorized-parallel-anime-implementation). Keep Merchandise acceptance and all IX07 acceptance requirements; no change to MangaLightNovel authorization. Follow [documentation-first gate](implementation/documentation-first.md), use Anime main and its isolated database, coordinate shared HQ changes, and avoid unapproved prices/rights/financial activity.

## Current Merchandise checkpoint — supplier quarantine reinspection
See [reinspection checkpoint](implementation/supplier-quarantine-reinspection.md). Corrected supplier custody acceptance implemented; continue verified customer/recovered custody and count provenance, authorized contract changes, buyer/fulfillment/after-sales, BI and genuine acceptance. This session remains Merchandise-first; separate Anime/MangaLightNovel owners unaffected.

## Current Merchandise checkpoint — customer custody reinspection
See [customer custody checkpoint](implementation/customer-custody-reinspection.md). Verified original-cost return/recovered delivery restock implemented; rollback suites and production build passed. Next positive count provenance, authorized agreement changes, remaining buyer/fulfillment/after-sales/BI and genuine acceptance. This session remains Merchandise first then HQ.

## Current Merchandise checkpoint — verified count loss recovery
See [count recovery checkpoint](implementation/count-loss-recovery.md). Same-SKU prior loss recovery at original cost and distinct warehouse facts implemented; production ready, rollback tests passed. Next authorized supplier amendments/termination, remaining buyer/fulfillment/after-sales/BI and genuine acceptance. Merchandise first, HQ dependencies only; coordinate peer owners.

## Current Merchandise checkpoint — bounded supplier termination
See [supplier termination checkpoint](implementation/supplier-termination.md). Exact mutual remaining-unit termination and necessary HQ decision dependency implemented, rollback regressions and production build passed. Next commitment adjustment/exposure reconciliation and amendments/other compensation cases, customer/fulfillment/after-sales and BI, genuine acceptance. Merchandise first; coordinate other owners' shared interfaces.

## Current Merchandise checkpoint — termination exposure reconciliation
See [termination exposure checkpoint](implementation/termination-exposure-reconciliation.md). Bounded authorized termination releases exact unused exposure after verified outcome; original authority retained. Next contract amendments/other compensation cases, customer/fulfillment/after-sales, BI and genuine acceptance. Merchandise first; other owners separate.

## Current Merchandise checkpoint — shortfall replacement and shipping-review revisions

See [shortfall remedy checkpoint](implementation/merchandise-acceptance-corrections.md). Permanent missing delivery can now be reconciled by exact confirmed refund or a buyer-requested, Administrator-offered and buyer-accepted same-item replacement. Shipping policy reviews retain append-only correction history. Twenty-two focused Merchandise rollback suites pass; no test data remains. Protected browser acceptance and the real signed HQ authority business round-trip remain open.

## Current Merchandise checkpoint — linked supplier replacement
See [linked replacement checkpoint](implementation/linked-supplier-replacement.md). Prospective replacement after authorized termination supports new negotiated scope under fresh authority, preserving original obligations. Remaining contract edge cases explicit; prioritize buyer, fulfillment, after-sales, BI and genuine acceptance. Merchandise first, HQ dependencies only.

## Current Merchandise checkpoint — current cart and delivery review
See [checkout checkpoint](implementation/current-cart-review.md). Exact current-cart quote and delivery confirmation implemented; rollback evidence passed. Next buyer product discovery/detail/variant evaluation, order history, fulfillment/after-sales, BI and genuine acceptance. Merchandise first; other owners separate.

## Current Merchandise checkpoint — buyer variant detail
See [buyer variant checkpoint](implementation/buyer-variant-detail.md). Exact combination identity, reviewed specifications and focused buyer detail implemented; rollback evidence passed. Next order history/receipts and remaining buyer/fulfillment/after-sales, BI and genuine acceptance. Merchandise first; other owners separate.

## Current Merchandise checkpoint — buyer order history and receipts
See [order history checkpoint](implementation/buyer-order-history-receipts.md). Accepted metadata snapshot and confirmed classroom receipt, scoped cursor history and detail implemented; rollback verification passed. Latest frontend deployment and genuine acceptance pending. Next catalog readiness/public discovery, fulfillment/after-sales, compensation exceptions, BI and integrated acceptance. Merchandise first.

## Current Merchandise checkpoint — catalog readiness
See [catalog readiness checkpoint](implementation/catalog-readiness.md). Reviewed specs and applicable measurement gate and size comparison implemented for authenticated buyers, rollback evidence passed. Guest discovery, latest frontend and full earlier fixture/acceptance verification remain open. Next fulfillment/after-sales, compensation exceptions, BI and integrated acceptance. Merchandise first.

## Current Merchandise checkpoint — failed delivery attempts
See [failed delivery checkpoint](implementation/failed-delivery-attempts.md). Verified manual failure history, scoped projections and line-level completion guard implemented; rollback evidence passed. Stage 3 remains partial; next fulfillment/after-sales discrepancies, then supplier compensation, BI and integrated acceptance. Merchandise first.

## Current Merchandise checkpoint — connected normal core business cycle
See [core business cycle checkpoint](implementation/core-business-cycle.md). Connected normal local acquisition, sale, fulfillment and settlement commands verified; exact reviewed metadata bound to quote. Finish core after-sales/replenishment and BI, then real signed/authenticated acceptance. Guest admission/reviewer and latest UI verification remain open. Merchandise first.

## Current Merchandise checkpoint — connected core after-sales cycle
See [core after-sales checkpoint](implementation/core-after-sales-cycle.md). Normal acquisition/sale and inspected return/replacement with buyer closure locally verified; direct case closure guarded. Next replenishment and BI/DW/OLAP/four analytics, then genuine signed/authenticated acceptance. Refund reviewer coverage, guest boundary, latest UI and remaining acceptance gates open.

## Current Merchandise checkpoint — replenishment decision circulation
See [replenishment checkpoint](implementation/replenishment-decision-circulation.md). FR-PH06/CMD32 nonbinding recommendations and human decisions linked to existing quotation negotiation, rollback verification passed. Next documented FR-BI/P12 data warehouse, OLAP, four analytics and decision outcome evaluation, then integrated authenticated acceptance. Reviewer, guest boundary and latest UI deployment remain open.


## Current V3 integration implementation register

See [V3 integration implementation status](integration-architecture/implementation.md) for current IX01–IX08 evidence and remaining core-first acceptance gates.

## Current Merchandise checkpoint — replenishment decision-to-outcome lineage

See [replenishment outcome lineage checkpoint](implementation/replenishment-outcome-lineage.md). Human replenishment decisions now trace through the exact quote/revision and, after a separate review where needed, through HQ authority, binding commitment, accepted receipt, payable, invoice, settlement and completion record. Twenty Merchandise and eight HQ/transport rollback suites passed; no test data remained. Both signed transport workers are active, with two accepted ping receipts in each direction. The Merchandise production UI deployment is READY. Next core priority is a controlled, genuine signed Merchandise–HQ authority business round-trip and authenticated browser acceptance; no real authority request was created. Do not advance BI before those gates.
- [Four-system circulation status — operational checkpoint, worker health, regression results, deployment blocker and remaining live acceptance](implementation/four-system-circulation-status.md)
