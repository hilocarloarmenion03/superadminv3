# Loxada Third — Documentation classification and authority map
2026-12-11 | Planning reference
Purpose: prevent CBP and BPO becoming catch-all files. Categories overlap by traceability, not by duplicating authoritative rules. Do not migrate/delete existing historical work simply to reorganize.

| Domain | Governing question | Current canonical reference |
|---|---|---|
| Core business | What value, responsibility and commercial outcome must exist? | [CBP](CBP.md) |
| Digital business processes | What digital participation, identity, interaction and service lifecycle must exist? | [DBP](DBP.md), [digital scenarios](digital-processes/scenarios.md) |
| Business process optimization | How can core and digital processes be completed correctly and with minimum unnecessary effort? | [BPO](BPO.md), [consolidation](consolidation/README.md), [Puksaan](puksaan/README.md), [finalized BPO](finalization/README.md) |
| Business rules and policies | What commercial, authority, privacy and measurement rules govern outcomes? | [Policy baseline](finalization/policies.md), [decision register](decisions.md) |
| Data Warehousing and BI | What facts, dimensions, measures, OLAP and four analytics capabilities support legitimate decisions? | [BI](consolidation/BI.md), [BI review](puksaan/BI-review.md), [analytical contract](finalization/analytics-contract.md) |
| System integrity and quality | What invariants, safeguards, recovery and nonfunctional constraints must hold? | [Warehouse and integrity controls](warehouse-scenarios/consolidation.md), [research](warehouse-scenarios/research.md) |
| Acceptance and scenarios | What outcomes must be tested? | [538 BPO cases](scenarios/README.md), [24 gates and BI fixtures](finalization/validation.md), [160 warehouse and failure cases](warehouse-scenarios/README.md), [32 digital cases](digital-processes/scenarios.md) |
| Functional and nonfunctional requirements | What behavior and quality must the system provide and how will it be accepted? | [SRS v1.0](requirements/README.md) |
| Domain modeling | What business identities, relationships, states and invariants underlie requirements? | [Domain model v1.0](domain-model/README.md) |
| Operational and dimensional data architecture | What entities, state, grain, keys, history and source mappings implement these contracts? | [Logical data architecture v1.0](data-architecture/README.md); physical design pending |
| Application and infrastructure architecture | How are services, APIs, UI, identity, storage, integrations and operational controls implemented? | [Backend v1.0](backend-architecture/README.md); frontend/infrastructure pending |
| Progress and decisions | What changed, why, what is next? | [Navigation](navigation.md), [diary](diary.md), [decisions](decisions.md) |

Example: Author account eligibility is a real Admin/Author responsibility in CBP; self-registration, verification and application lifecycle in DBP; draft reuse and automatic eligible activation in BPO; role checks and idempotency in controls; signup and eligibility measures in BI. Do not duplicate separate authoritative implementations or create five separate modules. Digital subscription and streaming remain core value delivery, with digital lifecycle cross-references. Technical maintenance remains HQ-TA business responsibility; retry algorithms and infrastructure design belong in controls/architecture. Policies v1.0 remain controlling; DBP adds lifecycle clarification and proposed privileged MFA, not a new commercial model. User did not specify a taxonomy name; DBP is selected as project-specific terminology. No live tests or changes.

## Requirements baseline
[Requirements/SRS v1.0](requirements/README.md) is the canonical functional and nonfunctional behavior specification, distinct from business process documents and future architecture. 94 FR, 24 NFR, measurable target register and source/role crosswalk. Next: domain modeling, then operational and dimensional data architecture. Policies and metric contract remain controlling.

## Domain model checkpoint
[Domain model v1.0](domain-model/README.md) is the canonical logical business identity, relationship, lifecycle, invariant, authority and source evidence model. Physical database and application architecture remain pending.

## Academic acceptance scope
[academic-scope.md](academic-scope.md) records user-supplied course outcomes and proposed academic acceptance evidence separately from core product requirements, policies and architecture. Course concepts do not automatically imply production features. Teacher-specific rubric and prescribed tools remain unverified.

## Data architecture checkpoint
[Data architecture v1.0](data-architecture/README.md) is the logical OLTP and dimensional warehouse specification with ETL, ROLAP and selected SQL proof. Physical database, security enforcement and application/infrastructure choices remain pending. Academic scope governs evidence; SRS and commercial policies unchanged.

## Physical architecture and data authenticity
[Physical data architecture v1.0](physical-data/README.md) records PostgreSQL physical blueprint, partial DDL and verification gates. [Authenticity and clean UI standard](physical-data/authenticity.md) is the canonical user-directed requirement supplement across all four systems. Do not confuse synthetic classroom provenance with ordinary UI copy; maintain isolation and truthful external context.

## Backend architecture checkpoint
[Backend architecture v1.0](backend-architecture/README.md) governs application execution, modules, typed API/authorization, transactions, runtime jobs/events, integrations, BI query and test design. Frontend and infrastructure remain pending. No implemented runtime inferred.

## Frontend architecture checkpoint
[Frontend architecture v1.0](frontend-architecture/README.md) governs role-based IA/naming, task workflows, loading/rendering and performance targets, state and accessibility, media and BI interaction and test gates. Research sources recorded. Infrastructure/deployment/stack and actual visual implementation pending.

## Infrastructure checkpoint
[Infrastructure architecture v1.0](infrastructure/README.md) governs candidate deployment/environment topology, regional placement, runtime/network/worker/storage/security, CI/CD, capacity, recovery and costs. Actual stack/provider and release validation pending.

## Technology stack checkpoint
[Technology Stack Selection v1.0](technology-stack/README.md) is controlling for zero-cost/Singapore decisions, selected component families, free-hosted and local execution profiles, and acceptance gates. Earlier paid infrastructure candidates are superseded for Third. Actual package/runtime and provider validation pending.

## Cross-layer review checkpoint
[Architecture Puksaan v1.1](architecture-puksaan/README.md) and its [decisions](architecture-puksaan/decisions.md) control technical clarifications where earlier illustrative examples conflict. Business policies and 94 FR/24 NFR remain normative; actual implementation and runtime validation pending.

## Existing implementation and region feasibility
[Reuse audit v1.0](reuse-audit/README.md) distinguishes source-based reuse candidates from verified implementation and actual read-only DB inventory from migration execution. [Region plan](reuse-audit/region-migration.md) controls any future authorized legacy move; fresh Third separate.
