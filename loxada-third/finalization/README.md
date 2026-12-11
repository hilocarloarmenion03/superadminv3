# LOXADA Third — Finalized logical BPO v1.0
2026-12-11 | Initial-release planning baseline
User requested customer-level OLAP Puksaan, non-hardcoded subscription price, remaining business and analytical policy resolution, gap validation and BPO finalization.

## Controlling documents
1. [Business policies](policies.md): P01–P13 design defaults, explicit initial-release scope, configuration and launch gates, versioned commercial pricing contract.
2. [Analytical contract](analytics-contract.md): justified customer-level OLAP, top/bottom ranking, scoped identities, qualifying event definitions, measure aggregation, four analytics and warehouse requirements.
3. [Design validation](validation.md): all 24 composite gaps reviewed against selected rules, 7 additional fixture specifications and prior 13 BI fixtures retained.
4. [Puksaan v0.4](../puksaan/README.md): mechanism/role/BI review, retained and rejected behaviors.
5. [Consolidation v0.3](../consolidation/README.md): 17 shared mechanisms, 14 role workflows, original 538 scenario references.
6. [CBP](../CBP.md): underlying business responsibilities, unchanged.

## Finalization verdict
The BPO is finalized at logical design level for the initial release. All P01–P13 have a selected logical policy or explicitly deferred capability, with actual configurable commercial values and launch gates separated from requirements. User-confirmed direction takes precedence. Planning defaults were selected on user's instruction; they are not real contracts, legal/accounting sign-off, actual prices or deployed configuration. Do not silently expand scope or hardcode business values. The four Admin responsibilities, automated routine operations, transactional supply, external contractor abstraction, legitimate role-specific BI and complete exception paths remain central.

Customer OLAP is a functional dimension/ranking capability in authorized commercial analytics, not a public leaderboard or universal customer surveillance. Actual teacher rubric not independently verified. Department-scoped stable pseudonymous identities, top/bottom metric and population selection, ties, period, aggregation and authorized operational lookup are required; suppliers do not see individual consumer ranks. Subscription begins with one configurable paid monthly plan and manual renewal; immutable accepted price/plan versions preserve history. Actual subscription amount remains unset.

## Next stage: operational and dimensional data architecture
- Start with logical entities, source of truth, business state transitions, ownership, authority and invariants; derive transaction schemas and evidence contracts.
- Declare fact grains, dimensions, keys, historical versions, conformed dimensions, compatible aggregation, lineage, ETL/ELT, customer scope and OLAP tests; design warehouse alongside operational data capture.
- Decide physical schema and implementation topology only after evaluating actual providers, security, performance, recovery, retention and cost. Do not require a separate physical cube for each role.
- Translate original 538 scenarios, G01–G24, 13 prior BI fixtures and 7 new analytical/pricing fixtures into acceptance tests; validate secondary dependencies during detailed design and QA.
- Launch gates: actual contract and pricing values, approval/delegation and qualified independent reviewer coverage, consumer terms/privacy/rights/accounting validation, actual integrations and recovery/refresh targets. No production writes, new DB, schema, code or deployments in this planning pass. No live software tests.

## Subsequent warehouse-specific scenario exploration
[Warehouse scenario lab](../warehouse-scenarios/README.md) adds 100 synthetic cases and expected analytical outcomes. Use for temporal, fact/dimension, lineage and ETL architecture. No change to selected commercial baseline. Cross-midnight engagement convention is proposed for validation. Prior BPO scenarios and acceptance fixtures remain intact.

## Warehouse integrity requirements
The [research and consolidated warehouse controls](../warehouse-scenarios/consolidation.md) supplement this baseline with 12 controls mapped to 160 synthetic cases. These cover operational transaction integrity, temporal history, reliable ingestion, correct OLAP, scoped access and recovery. Use them in architecture and acceptance testing. No new roles or commercial policy changes; no live implementation tested.

## Digital business processes supplement
[DBP](../DBP.md) clarifies 20 digital lifecycle processes and [32 targeted cases](../digital-processes/scenarios.md), linked to M01–M17 and C01–C12. [Documentation map](../documentation-map.md) distinguishes core business, digital processes, optimization, BI, integrity and policies. BPO v1.0 commercial rules unchanged. Proposed privileged staff MFA and detailed identity/privacy launch controls require architecture and compliance validation.

## Requirements handoff
[SRS v1.0](../requirements/README.md) translates this BPO, DBP and integrity/BI contracts into 94 functional and 24 nonfunctional requirements. This is the current requirements baseline before domain modeling; original commercial policies unchanged. No implementation tests or production changes.
