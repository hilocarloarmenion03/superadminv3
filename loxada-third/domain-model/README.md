# Loxada Third — Logical domain model v1.0
2026-12-11 | Current design checkpoint | all four systems / 14 account types
Derived from SRS v1.0, CBP, DBP, BPO, policies, analytical contract and C01–C12. Conceptual business model, not normalized relational schema, physical star schema, API contract, infrastructure choice or production audit.

## Read in order
| File | Scope |
|---|---|
| [boundaries.md](boundaries.md) | 12 logical domains, authoritative ownership, stable identity and value semantics |
| [entities.md](entities.md) | 65 concept groups, business relationships/cardinality, derived discovery/action/replenishment views |
| [lifecycles.md](lifecycles.md) | 30 lifecycle families, legal transitions, guards and independent state axes |
| [invariants.md](invariants.md) | 25 invariants, 14-role logical authority matrix and consistency-boundary candidates |
| [evidence.md](evidence.md) | 20 source evidence families, candidate fact grains, dimensions, measures and integration contracts |

## Conceptual relationship examples
Cardinalities below are illustrative slices of the catalog, not exhaustive ERDs. Version/line concepts are expanded in next phase.
```mermaid
erDiagram
    SUPPLIER_RELATIONSHIP ||--o{ PROPOSAL : negotiates
    PROPOSAL o|--o{ COMMITMENT : informs
    COMMITMENT ||--|{ COMMITMENT_VERSION : has
    COMMITMENT_VERSION ||--|{ COMMITMENT_LINE : specifies
    COMMITMENT_LINE o|--o{ DELIVERY_ITEM : authorizes
    DELIVERY ||--|{ DELIVERY_ITEM : contains
    DELIVERY_ITEM ||--|{ ITEM_REVISION : versions
    ITEM_REVISION ||--o{ ACCEPTANCE : assessed
    ACCEPTANCE ||--o{ PROVENANCE_LINK : supports
```
Initial Author proposal permits delivery item without a binding line; agreement/rights and release prerequisites still required. Actual physical receipt/inspection distinct from submission.
```mermaid
erDiagram
    CUSTOMER ||--o{ CUSTOMER_ORDER : places
    CUSTOMER_ORDER ||--|{ ORDER_LINE : includes
    OFFER_VERSION ||--o{ ORDER_LINE : accepted_as
    ORDER_LINE ||--o{ STOCK_RESERVATION : reserves
    ORDER_LINE ||--o{ READING_GRANT : fulfills
    ORDER_LINE ||--o{ SHIPMENT_LINE : ships
    MONEY_EVENT ||--o{ MONEY_ALLOCATION : apportioned
    FINANCIAL_OBLIGATION ||--o{ MONEY_ALLOCATION : settles
    ORDER_LINE ||--o{ FINANCIAL_OBLIGATION : establishes
```
Physical or digital path depends on line type; allocations may also relate to subscription/supplier obligations. No inference that every order has all these relations.
```mermaid
erDiagram
    PLAN ||--|{ PLAN_VERSION : configures
    SUBSCRIBER ||--o{ BILLING_OBLIGATION : accepts
    PLAN_VERSION ||--o{ BILLING_OBLIGATION : priced_by
    BILLING_OBLIGATION ||--o| PAID_INTERVAL : fulfilled_by
    ANIME_WORK ||--o{ EPISODE : contains
    EPISODE ||--o{ ASSET_VERSION : represented_by
    SUBSCRIBER ||--o{ PLAYBACK_SESSION : watches
    ASSET_VERSION ||--o{ PLAYBACK_SESSION : observed_on
```
Rights, release and readiness separately determine actual access. Billing and cash are not views or title revenue.
```mermaid
flowchart LR
    A[Operational source] --> B[Durable evidence]
    B --> C[Validate and reconcile]
    C --> D[Grain-specific historical facts]
    D --> E[OLAP and analytics]
    E --> F[Nonbinding decision evidence]
    F --> G[Authorized operational action]
    G --> A
```

## What–Why Puksaan and design decisions
- Keep domain ownership logical; do not create 12 services, 65 tables or one status per concept. Split real entities/versions/lines and choose storage only when justified. Derived search, stock summaries, action queues and rankings are views/calculations, not independent authoritative truth.
- Separate business identities from display names and access roles; stable scoped customer identity, rights and cross-media source links. Do not unify separate departmental customers or automatically transfer intellectual property.
- Independent lifecycle axes for commercial, money, fulfillment, cancellation/refund, rights and actual access. The same order can be paid, partially fulfilled and refund-pending simultaneously.
- Selected design refinements: atomic scoped acquisition claim or equivalent for overlapping digital purchases before external charge; remote HQ authority requires enforceable bounded delegation or recoverable authoritative reservation, not stale cache. Precise protocol/topology deferred. Eligible stock defined separately from physical custody/quarantine. These clarify existing invariants, not new commercial policies.
- No new roles, no hardcoded prices, no automated binding recommendations or internal supplier management. Supplier offerings remain optional, baseline manual subscription renewal, no COD/preorders/outsourced printing.
- Existing 730 scenario cases, 24 composite gates, 20 BI/pricing fixtures and 118 requirements remain source acceptance material. Structural ID coverage is not proof of full semantic correctness. Actual test design/execution pending.

## Next phase: data architecture
1. Decompose concept groups into exact logical OLTP entities, ownership, keys, constraints and cardinalities; model independent state and event contracts. Produce per-domain normalized ERDs and transaction/authorization enforcement points.
2. Concurrently design actual dimensional fact grains, dimensions/SCD, role-playing dates, conformed bus matrix, customer ranking scope, measure definitions and star schemas. Do not create generic mixed-grain fact table from E63.
3. Map source fields/events to fact/dimension keys, ingestion boundary, replay/correction, reconciliation, query/OLAP and analytical acceptance fixtures. Resolve instrumentation, exact role permissions, policy configuration and workload target gates.
4. Decide physical schema and storage/provider architecture only after logical review. Plan implementation and isolated testing; production untouched. No code, schema, hosted database or deployment changes in this pass.

## Academic data architecture handoff
Read [academic-scope.md](../academic-scope.md) before designing schemas. Prioritize real star models, meaningful snowflake design/comparison, conformed fact constellation/bus matrix, SQL/ETL, functional cube and dashboard evidence, and a reproducible cross-layer demo. Do not add unnecessary production features merely to represent each syllabus topic.

## Data architecture handoff completed at logical level
[Data architecture v1.0](../data-architecture/README.md) derives normalized operational relation families and dimensional grains, conformed dimensions, ETL mappings and OLAP contracts from this domain model. Actual physical schema/engine/permissions and full implementation remain pending.
