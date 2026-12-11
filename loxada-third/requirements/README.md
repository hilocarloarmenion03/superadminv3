# Loxada Third — System Requirements Specification (SRS) v1.0
2026-12-11 | Consolidated logical requirements baseline | All four systems and 14 roles
Derived from CBP, DBP, finalized BPO v1.0, analytical contract and warehouse integrity controls. No change to governing policies, commercial scope, roles, production or actual configuration. This is an implementable-behavior specification at requirements level, not a physical data schema, detailed API contract, permission matrix, UI design or executed test report.

## Read in order
| File | Scope | Count |
|---|---|---:|
| [FR-shared.md](FR-shared.md) | Digital participation, shared commercial and support requirements | 28 |
| [FR-roles.md](FR-roles.md) | HQ 8, MangaLightNovel 10, Anime 10, Merchandise 8, common physical operations 6 | 42 |
| [FR-BI.md](FR-BI.md) | DW, ETL/ELT, OLAP, ranking, measure and four analytics requirements | 24 |
| [NFR.md](NFR.md) | Security, integrity, history, quality, recovery, usability and other system qualities | 24 |
| Total | 94 FR + 24 NFR | 118 |
| [targets.md](targets.md) | Strict test gates and 14 measurable target areas requiring actual values | 14 target areas, not additional FR/NFR |
| [traceability.md](traceability.md) | 17 mechanisms, 20 digital processes, 12 controls, 14 roles; existing scenario mappings and acceptance strategy | crosswalk |

## Requirement rules
- FR = what the system shall do for actual actors/triggers; NFR = properties and safeguards the system shall satisfy. Functional and quality requirements are linked, not duplicate features. Every row includes actor/trigger or quality attribute, behavior, acceptance and source.
- Governing [policy baseline](../finalization/policies.md) and [analytical contract](../finalization/analytics-contract.md) retain authority. Required rows apply only where legitimate; conditional capability remains conditional. No new mandatory supplier catalog, internal production management, consumer commercial BI, auto-renewal, COD, preorders or other deferred scope.
- Core BI is mandatory: meaningful operational evidence, actual historical warehouse and dimensional facts, functional slice/dice/drill/roll/pivot, scoped customer top/bottom, legitimate drill-across/through, and four analytics types for all five Admin domains. Preserve historical accepted prices/terms and no hardcoded commercial amounts. Do not build BI as last-minute dashboard.
- Existing 538 BPO + 160 warehouse/failure + 32 digital cases remain source acceptance material (730 documented cases, potentially overlapping), as do 24 composite gates and 20 BI/pricing fixtures. The crosswalk links libraries at process/control level; detailed secondary semantic mapping and executable test design are pending. No scenario deleted. Test outcomes are not yet known.
- Test strict invariants and permission boundaries independently of performance targets. T01–T14 require actual workload/provider/staffing/privacy/commercial validation; proposed privileged MFA, WCAG 2.2 AA and cross-midnight analytics convention are architecture verification gates, not compliance certifications or live features.
- No requirement ID is a menu, database table, endpoint or microservice. Use What–Why Puksaan when deriving domain and interaction design; merge unnecessary interaction, not distinct facts.

## Next: domain modeling
1. Establish business entities and stable identity, bounded responsibilities/source of truth, relationship cardinalities, actor and authority boundaries.
2. Specify legal state transitions, triggers, prerequisites, immutable terms, monetary/stock/rights invariants, idempotent operations and alternative outcomes. Distinguish order/payment/fulfillment/cancellation/refund/settlement, agreement/delivery/acceptance/release, account/eligibility, subscription/rights/access.
3. Derive source evidence contracts and candidate operational entities alongside dimensional facts/grains, dimensions, conformed keys, history and analytical measure dependencies. Continue warehouse and technical controls into architecture.
4. Review original scenario acceptance and secondary dependencies, resolve design ambiguities and validate actual workload/launch values before relevant acceptance. Produce logical then physical OLTP and dimensional designs, ingestion and query contracts, application architecture, implementation and isolated tests.
5. Keep production untouched during Third planning. No hosted database provisioning, schema migrations, live payments, production code or deployment changes in this phase.

## Domain-model handoff
[Domain model v1.0](../domain-model/README.md) derives conceptual entities, ownership, relationships, lifecycle transitions, invariants and operational-to-warehouse evidence from this SRS. Requirements and policy baseline remain governing. Next: detailed logical transactional and dimensional schema design, then physical implementation and verification.

## Academic evidence supplement
[Course alignment](../academic-scope.md) maps all 10 CLOs and project instructions to AC01–AC11 proposed acceptance evidence. Existing 94 FR and 24 NFR remain product requirements. Include explicit dimensional schema comparison, executable SQL/ETL, cube and connected BI tool demonstration, dataset provenance, scorecards and actual insights in project acceptance. Teacher-specific grading/tool requirements unverified.

## Permanent user-directed supplement: authentic data and clean UI
[U01 and AD01–15](../physical-data/authenticity.md) apply to all FR/NFR and role workflows. No developer/demo/academic notes in ordinary UI; retain legitimate actionable state and required notices. Generate coherent realistic fictional histories through valid operational commands and relationships, not arbitrary isolated facts or charts. Isolate from public commerce and actual external effects; document provenance separately. Existing 118 requirements count unchanged; supplement adds acceptance gates.

## Backend handoff
[Backend architecture v1.0](../backend-architecture/README.md) maps functional behavior to business command/query families and all 24 NFRs to enforcement and test design. U01 and AD01–16 remain applicable; final three-year population after validated system. No runtime tests or code changes.

## Frontend handoff
[Frontend architecture v1.0](../frontend-architecture/README.md) maps FR/NFR families into role-specific journeys and component, performance, naming and verification contracts. U01/AD01–16 remain mandatory. Design coverage only, no actual user or browser tests yet.
