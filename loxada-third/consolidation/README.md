# LOXADA Third — BPO Consolidation v0.3
2026-12-11 | Consolidation draft, refined by [Puksaan v0.4](../puksaan/README.md); policy resolution pending.

## Read in order
1. [Mechanisms](mechanisms.md): 17 reusable optimized business mechanisms, authority/automation boundaries, outcome and acceptance criteria.
2. [Role workflows](roles.md): all 14 account types and their department-specific activities; human vs system responsibilities, normal/exception outcomes.
3. [Data Warehousing, OLAP and Analytics](BI.md): first-class analytical business requirements, logical fact grains, conformed dimensions, candidate cubes, measure semantics, four analytics types, ETL/ELT requirements, access and validation.
4. [Traceability](traceability.md): all 538 unique scenario IDs routed once to a primary mechanism, by role and round, with source links. Additional dependencies are allowed and need final review.

## Status
- Consolidation of scenario inventory: first pass complete. 17 logical mechanisms do not represent pages, services or physical tables. All original scenario cases and their acceptance conditions retained.
- BI/DW: user-confirmed academic priority; core OLAP and all four analytical types are baseline for legitimate administrative roles. Instrumentation and metric integrity begin with operational design, not after implementation.
- CBP baseline retained. No new account types or supplier internal operations. No detailed commercial policy invented.
- Next: final BPO What–Why Puksaan; validate primary/secondary scenario routing, normal/alternate flows, eliminate unjustified elements, settle policy gates, targeted scenario discovery for real gaps. Then logical/physical dimensional and transactional data architecture and system architecture. See [decisions](../decisions.md).
- Not a production audit. No live QA, physical schema, database provisioning, deployment or application implementation changes.

## Subsequent review
[Comprehensive BPO Puksaan v0.4](../puksaan/README.md) is the current controlling refinement. All mechanisms and roles reviewed; DW/OLAP/analytics strengthened, all 538 scenario references verified structurally, targeted acceptance gates added. Remaining policy and semantic/secondary review before BPO finalization. Prior status above retained as historical consolidation checkpoint.

## Finalized baseline
See [logical BPO v1.0](../finalization/README.md) for controlling policy and analytical definitions, customer-level OLAP, pricing versions and gap walkthrough. This consolidation is retained as the source of mechanism and role traceability.
