# Domain model — entity and relationship catalog
2026-12-11 | v1.0 logical concepts, not physical tables. E01–E65 are concept groups; some group entities with versions/lines or value objects for readability. Decompose into exact normalized entities in OLTP design and separate dimensional facts/dimensions in warehouse design. Cardinalities describe business relationships, not FK/nullability choices. 0..* means zero or many; 1..* means one or many; optional only where legitimate. Stable IDs, scope, version/time, evidence and owner as defined in boundaries.md. Source FR references use inclusive ranges; permissions remain in policy.

## DM01 Identity and participation
| ID | Concept | Identity / essential meaning | Relationships and cardinality | FR trace |
|---|---|---|---|---|
| E01 | Account | Stable department-scoped participant identity; lifecycle, verified contact references, profile | 1 account -> 0..* E02 grants, E04 challenges, E05 sessions; customer or supplier relationship only after authorized scope | FR-01–10; D01–D10 |
| E02 | Participation grant / delegation to role | Role type, scope, effective interval, issuer and restrictions; staff commercial authority separate E55 | Each grant -> 1 account; role type fixed catalog; 0..* historical grants per account | FR-02–06,FR-HQ07 |
| E03 | Invitation | Recipient scope, invited role, issue/expiry, acceptance/revocation/decline and delivery evidence | 1 invitation -> 0..1 resulting grant; 0..* delivery attempts; recipient account may exist already | FR-03,FR-24 |
| E04 | Verification/recovery challenge | Purpose, scoped account/contact or invite, expiry, consumed/replaced state; secret only protected auth context | 0..* challenges for relevant account/invite; 1 challenge authorizes at most intended action | FR-02–03,FR-07–08 |
| E05 | Session | Scoped authenticated context, assurance, expiry/revocation; never warehouse credential | 1 account -> 0..* sessions; current role/grant revalidated for protected action | FR-06–07 |
| E06 | Supplier counterparty and relationship | Actual person or organization, department relationship, authorized representatives and eligibility; legal identity distinct from display name | 1 counterparty -> 0..* department relationships; relationship -> 1..* authorized representatives when active; account may represent only verified scope | FR-03–04,FR-12 |
| E07 | Eligibility application / decision | Author application or invite prerequisite, required evidence, version, outcome and effective scope | 1 applicant/relationship -> 0..* applications and decisions; approval not E19 publication acceptance | FR-04,FR-ML02 |
| E08 | Privacy / account lifecycle request | Verified requester, purpose, assessed scope, outcome, lawful retention/restriction and actual action evidence | 1 account -> 0..* requests; request -> 0..* affected records across domains, scoped references not unrestricted joins | FR-09–10 |

## DM02 Commercial acquisition
| ID | Concept | Identity / essential meaning | Relationships and cardinality | FR trace |
|---|---|---|---|---|
| E09 | Commercial inquiry / conversation | Contextual commercial purpose, participants, messages/evidence; optional nonbinding inquiry | 1 relationship -> 0..* inquiries; inquiry -> 0..* proposals; proposal may originate directly without inquiry | FR-12,FR-24 |
| E10 | Supplier offering | Optional reusable nonbinding title/product/supply scope and current offered details | 1 relationship -> 0..* offerings; offer -> 0..* proposal lines; no inventory or obligation created | FR-12,FR-ML04,FR-AN02,FR-ME02 |
| E11 | Proposal and revision | Negotiated version, proposer, expiry, exact requested lines, terms and counteroffer lineage | 1 proposal -> 1..* versions, each 1..* proposed lines; acceptance references exact version and selected scope | FR-12–13 |
| E12 | Commercial commitment | Accepted agreement/license/PO/commission type, counterparty, authority, effective scope and binding status | 1 commitment -> 1..* accepted versions; each version -> 1..* E13 lines; 0..1 originating proposal (direct authorized standing agreement permitted) | FR-13,FR-28 |
| E13 | Commitment line / authorized delivery scope | Stable line identity, expected item/work/asset scope, quantity/unit or standing installment rules, due condition, compensation/rights references | 1 commitment version -> 1..* lines; line -> 0..* delivery items, obligation triggers; lineage across amendments; unbounded authorized installments only per explicit terms | FR-13–15,FR-21 |
| E14 | Compensation term | Versioned fixed/per-unit or specifically approved usage/revenue-share formula, trigger, currency and adjustment terms | 1 accepted commitment version -> 1..* applicable terms when compensated; one term -> 0..* calculated obligations; agreed advances independent money allocations | FR-21,FR-ML05,FR-AN05,FR-ME04 |
| E15 | Amendment / termination decision | Requested change, accepted replacement version, authority, actual surviving obligations and effective time | 1 commitment -> 0..* changes; amendment may supersede version, never duplicate current exposure; cancellation preserves surviving line obligations | FR-13,FR-28,FR-HQ03 |

## DM03 Supply and acceptance
| ID | Concept | Identity / essential meaning | Relationships and cardinality | FR trace |
|---|---|---|---|---|
| E16 | Supply submission / delivery | Actual submitted or dispatched scope, supplier, status, timestamps and source references; initial Author proposal distinct from binding supply | 1 submission -> 1..* items; linked commitment where required; initial Author proposal may have no commitment | FR-14,FR-ML02–04,FR-AN03–04,FR-ME02–03 |
| E17 | Delivery item / revision | Exact expected line or initial proposal item, actual asset/version or declared physical qty/unit, corrections and lineage | 1 submission -> 1..* items; 1 item -> 1..* revisions; 0..1 commitment line per item (split multi-line evidence explicitly) | FR-14–15 |
| E18 | Receipt / inspection evidence | Actual observed physical receipt and condition or verified electronic transfer/technical validation, actor and dates | 1 delivery item -> 0..* receipt/inspection events; each actual observed quantity/asset scoped; transfer not accepted stock | FR-15,FR-PH01 |
| E19 | Acceptance / correction decision | Reviewed item/version, accepted/rejected qty or assets, reason, reviewer, effective outcome and targeted requested correction | 1 item revision -> 0..* decisions with nonoverlapping effective accepted units; prior accepted unaffected parts retained; actual correction new version | FR-15,FR-17 |

## DM04 Catalog and rights
| ID | Concept | Identity / essential meaning | Relationships and cardinality | FR trace |
|---|---|---|---|---|
| E20 | Work | Stable publication or anime identity, canonical title, format/type, verified aliases and creator references, classification | 1 work -> 0..* editions or seasons/episodes; source relationships many-to-many via verified provenance; not one work per supplier | FR-16,FR-ML06,FR-AN07 |
| E21 | Publication edition / reading installment | Edition identity, format, medium, actual chapter/volume/installment identity and membership; stable exact reading unit for entitlement | 1 publication work -> 0..* editions; edition -> 0..* reading units; volumes may group overlapping chapters via explicit membership, no forced strict hierarchy | FR-ML01,FR-ML06–09 |
| E22 | Anime season / episode | Stable season where meaningful, exact episode identity and ordering including specials or standalone films | 1 anime work -> 0..* seasons/episodes; episode belongs to one work, optional season; no invented season for film | FR-AN01,FR-AN06–09 |
| E23 | Product / physical sellable variant | Stable merchandise product and exact SKU; physical book edition mapped to eligible stock item; specs, unit and variant attributes | 1 product -> 1..* variants if sold; physical book edition -> eligible SKU identity; same SKU can have multiple supplier sources | FR-16,FR-ME05–07,FR-ML08 |
| E24 | Asset and asset version | Actual cover, image, pages/text, playable master, audio/caption/thumbnail; version, readiness, private scope and accepted provenance | 1 content unit/product -> 0..* asset associations; 1 asset -> 1..* versions; accepted supply links exact version; no public access from upload alone | FR-14–17,FR-AN03,FR-AN06 |
| E25 | Rights grant / scope | Actual holder/evidence, authorized purpose, territory, work/version/medium and time interval; restrictions and contract reference | 1 grant -> 1..* scoped items; work/item may have 0..* independent grants; union eligible coverage without multiplying facts | FR-13,FR-17,FR-AN01–02 |
| E26 | Offer and effective version | Actual saleable digital coverage or physical SKU, exact price/currency/terms, validity, approved access promise | 1 offer -> 1..* versions; version -> exact nonempty digital unit set or exact physical SKU; at most one applicable active version per offer/scope | FR-16–19,FR-ML07,FR-ME07 |
| E27 | Plan and effective version | Subscription name, configured amount/currency, interval, catalog benefits, terms, approval and effective window | 1 plan -> 1..* versions; one active paid plan in initial baseline; accepted billing references exact version; price never code constant | FR-18,FR-AN08 |
| E28 | Release / availability decision | Actual authorized scope, release window, readiness and withdrawal reason; eligible availability derived from rights and state | 1 item/version -> 0..* release decisions; rights independent; no forced scheduled date for every record | FR-17,FR-AN06 |
| E29 | Provenance / source mapping | Verified link from accepted supply item/version to catalog item/asset/edition; classification/alias context; cross-media source reference | Many-to-many scoped links as actual supply requires; not automatically attribute all sales to every source or inherit IP rights | FR-16,FR-HQ02,FR-BI03 |

## DM05 Customer commerce
| ID | Concept | Identity / essential meaning | Relationships and cardinality | FR trace |
|---|---|---|---|---|
| E30 | Cart / checkout intent | Scoped customer, selected SKU/offer and quantity, current quote and recoverable intent; no commitment from cart alone | 1 customer -> 0..* intents; checkout -> 0..1 accepted order; pending operation identity durable | FR-19,FR-25,FR-ME07 |
| E31 | Customer order | Customer scope, accepted order identity, terms snapshot, charges and delivery address snapshot when relevant, cancellation and fulfillment summaries derived from lines | 1 order -> 1..* lines; 1 customer -> 0..* orders; actual payments linked via allocation, not assumed one payment per order | FR-19–20,FR-ML07–08,FR-ME07 |
| E32 | Customer order line | Exact accepted offer version, unit set or SKU, qty, original amount/discount, currency, actual scope; immutable accepted values | 1 line -> 1 order; 0..* fulfillment/return/adjustment records; digital line -> exact acquired unit set; physical line -> exact SKU qty | FR-19,FR-ML07,FR-ME07 |
| E33 | Cancellation request / decision | Affected lines/quantity, actual state, reason, authority and effective result | 1 order -> 0..* cancellation decisions; affected quantities cannot exceed eligible unfulfilled scope; refund separate E48 | FR-22,FR-ME08,FR-PH05 |

## DM06 Digital fulfillment
| ID | Concept | Identity / essential meaning | Relationships and cardinality | FR trace |
|---|---|---|---|---|
| E34 | Reading entitlement grant | Reader, exact acquired unit, accepted promise/term, actual activation/restriction and provenance | 1 digital order line -> 1..* eligible grants when fulfilled; reader/unit can have historical grants, no unintended overlapping acquisition; effective access derived | FR-ML07,FR-17 |
| E35 | Subscription account / paid service interval | Subscriber and exact accepted plan version per interval; anchor day, actual activation, paid start/end, renewal lineage and restriction/termination | 1 subscriber -> 0..* intervals, nonoverlap baseline; 1 verified renewal obligation -> at most one effective extension; multiple historical versions retained | FR-AN08 |
| E36 | Digital fulfillment outcome | Actual usable grant/activation, affected order/period, success/failure and recovery evidence | 1 acquired line/billing obligation -> 0..* attempts, at most intended effective fulfillment; access eligibility also checks current rights/readiness | FR-20,FR-ML07,FR-AN09 |
| E37 | Personal state | Scoped saved membership, reading semantic position or playback progress and revision/reset; device sync as supported | 1 account/item -> 0..1 current state per purpose; history only needed for conflict/legitimate user activity; saved ≠ ownership | FR-25,FR-ML09–10,FR-AN10 |
| E38 | Observed consumption session / evidence | Authorized user, exact content/asset version, stable session and observed intervals, qualification version/time and completion coverage | 1 customer -> 0..* sessions; each session exact reading unit or episode version; observed events dedup; no fabricated physical reading | FR-BI18,FR-ML09,FR-AN09 |

## DM07 Physical fulfillment
| ID | Concept | Identity / essential meaning | Relationships and cardinality | FR trace |
|---|---|---|---|---|
| E39 | Stock position / scope | Exact SKU or edition, actual stock location only if needed, units and disposition; free/reserved/allocated quantities derived from authoritative movements and commitments | 1 SKU -> 0..* justified stock scopes; each scope -> 0..* movements/reservations; incoming PO separate | FR-PH01–03 |
| E40 | Reservation / allocation | Exact stock scope, checkout/order line, quantity, expiry and conversion/release outcome | 1 order line -> 0..* reservation/allocations (split only actual scope); no double allocation of same units; cart alone not reservation | FR-PH02 |
| E41 | Inventory movement / count adjustment | Actual received accepted, dispatched, inspected returned, disposition or verified count delta; signed base units, source and effective cutoff, documented cost | 1 stock scope -> 0..* movements; source line may produce several distinct movements; duplicate source effect prohibited | FR-PH01,FR-PH03–05 |
| E42 | Shipment and shipment line | Actual picked/packed/dispatched quantities, destination snapshot, carrier/reference if real, confirmed delivery and exceptions | 1 physical order -> 0..* shipments (one normal baseline, exceptions separately); each shipment -> 1..* lines linked exact order lines | FR-PH04,FR-ME08 |
| E43 | Return and disposition | Affected delivered line/qty, requested/authorized return, actual receipt/inspection/condition, eligible restock or other disposition | 1 delivered line -> 0..* returns within eligible qty; refund may exist without physical return under policy; restock only actual accepted disposition | FR-PH05 |

## DM08 Finance
| ID | Concept | Identity / essential meaning | Relationships and cardinality | FR trace |
|---|---|---|---|---|
| E44 | Payment operation / attempt | Durable business command key, accepted obligation, requested amount/currency, provider/account and pending/unknown outcome | 1 obligation -> 0..* attempts; one intended operation may have retries; external actual money events separate | FR-19–20,NFR-06 |
| E45 | Verified money event | Authoritative charge/capture, refund, payout, reversal or approved verified external outcome, exact amount/currency, provider object and effective time | 1 event -> 0..* allocations; delivery notices may be many per event; business effect unique per verified object/action | FR-20–21,FR-23 |
| E46 | Financial obligation / adjustment | Actual receivable/payable trigger, accepted term/line, due amount, credit/adjustment, due scope; outstanding computed from allocations | 1 commercial line/trigger -> 0..* obligations; 1 obligation -> 0..* allocations; no unsupported payable from upload alone | FR-21,FR-28 |
| E47 | Money allocation | Exact amount of a verified event applied to obligation/line, scope/currency and reversal lineage | Many-to-many event ↔ obligation via allocations; total applied cannot exceed eligible event/obligation; unresolved remainder explicit | FR-20–21,FR-BI19 |
| E48 | Refund / settlement execution | Authorized remedy or due obligation, approved scope/amount and actual execution reference; pending/confirmed/failed/unknown separate | 1 refund/settlement execution -> 0..* attempts and verified outcomes; cumulative eligible refund cap; authorization not cash event | FR-21,FR-23,FR-PH05 |
| E49 | Subscription billing obligation | Accepted plan version, exact consideration, intended service interval/renewal linkage, actual billing and fulfillment reference | 1 subscriber -> 0..* billing obligations; one paid service interval/extension per intended confirmed obligation; cash allocations separate | FR-AN08,FR-BI12 |

## DM09 Support and communication
| ID | Concept | Identity / essential meaning | Relationships and cardinality | FR trace |
|---|---|---|---|---|
| E50 | Support / exception case | Affected record/line or safe general issue, owner, reason, current action, evidence, actual remedy and closure | 1 case -> 0..* scoped affected obligations; one common defect may link multiple cases; no mandatory case for ordinary success | FR-22–23 |
| E51 | Notification / communication delivery | Recipient scope, actual business event/action, delivery status and idempotent delivery identity | 1 event/action -> 0..* notices; notice -> 0..* attempts; delivery not business outcome | FR-24 |
| E52 | Material audit record | Actual actor/scope/action/effective time, affected record/version and evidence reference; protected retention | 1 business entity -> 0..* relevant audit events; no credentials or all-click surveillance | FR-26,NFR-23 |

## DM10 Governance
| ID | Concept | Identity / essential meaning | Relationships and cardinality | FR trace |
|---|---|---|---|---|
| E53 | Enterprise initiative | Objective, source work/evidence, executing department, feasibility and decision state; actual outcome link | 1 initiative -> 0..* departmental commitments; each linked commitment retains own authority/rights; one source work -> many initiatives | FR-HQ02–04 |
| E54 | Budget / exposure | Approved scope/period/currency, limit and actual authorized commitments/amendments; remaining authority derived | 1 budget -> 0..* delegations and commitments via explicit scope; no double deduction of payout from committed exposure | FR-HQ03 |
| E55 | Delegated authority / authorization | Actor scope, limit, version, effective window, purpose, approved exact decision/evidence; distinct delegation and individual approval | 1 budget -> 0..* delegated scopes; authorization -> exact target/version; one target may need several decisions per policy; no stale approval reuse | FR-13,FR-23,FR-HQ03 |
| E56 | Independent assessment | Exception evidence version, initiator, qualified reviewer, actual recommendation, decision time and conflict check | 1 exceptional case -> 0..* assessment revisions; active recommendation -> 0..1 applicable Executive authorization; reviewer distinct per P10 | FR-23 |
| E57 | Evaluation / business decision | Source report version, chosen action, actual authority, baseline, expected outcome/horizon and evaluation evidence | 1 initiative -> 0..* evaluations/decisions; nonbinding BI recommendation not authorization | FR-HQ01–04,FR-BI23 |

## DM11 Technical operations
| ID | Concept | Identity / essential meaning | Relationships and cardinality | FR trace |
|---|---|---|---|---|
| E58 | Service / environment and observation | Actual system/component, environment, probe/request/resource observation with timestamp and outcome | 1 service/environment -> 0..* observations; missing expected probe unknown; test data isolated | FR-HQ05,FR-BI15 |
| E59 | Incident and affected reference | Actual fault/root investigation, affected journey/records, technical recovery state | 1 incident -> 0..* affected refs/support cases; distinct failed requests not incidents; business closure separate | FR-HQ06 |
| E60 | Change / recovery execution | Authorized deployment, rollback, backup/restore or replay execution, actual version/environment, validation and reconciliation evidence | 1 service/environment -> 0..* executions; recovery evidence linked actual incident and affected obligations | FR-HQ07–08 |

## DM12 Analytical evidence
| ID | Concept | Identity / essential meaning | Relationships and cardinality | FR trace |
|---|---|---|---|---|
| E61 | Source event / capture identity | Stable source namespace, business event/reference/version, actual outcome and effective/recorded time; recoverable evidence | 1 business entity -> 0..* meaningful events; duplicate transport not new business event; no full clickstream required | FR-BI01,NFR-08 |
| E62 | Ingestion run / checkpoint / issue | Actual source scope, extraction boundary, durable load status, validation and unresolved discrepancy | 1 source stream -> 0..* runs/checkpoints/issues; checkpoint only after durable sink; corrections trace lineage | FR-BI02,NFR-09 |
| E63 | Analytical fact / dimension version | Conceptual grain-specific measurement and applicable historical dimensional context; detailed dimensional structures next phase | Each fact has declared grain and actual lineage, 0..* applicable dimension references per fact design; distinct fact types not one generic fact table | FR-BI03–19 |
| E64 | Metric definition / report revision | Versioned scope, grain, aggregation, time role, cutoff, coverage and report evidence | 1 metric -> 1..* versions; report -> 1..* selected metric versions and filters; corrections reproducible per retention | FR-BI05–10,FR-BI20–24 |
| E65 | Forecast / recommendation | Defined target, as-of inputs, horizon, method, validation/uncertainty, constraints and actual decision link | 1 analytical scope -> 0..* forecasts/recommendations; one recommendation may inform decision, never automatically binding | FR-BI22–23 |

## Modeling cautions
Do not create tables for every concept blindly. Work/edition/installment, product/SKU, plan/version, money/obligation/allocation and physical movement vs reservation must remain semantically distinct. E63 is a placeholder family, not generic EAV/fact schema. No stock, cash, entitlement or authority derived from unsupported proxy. Derived summaries are reproducible; exact FK constraints, indexes, data types, transaction boundaries and source-to-fact mappings follow next stage.

## Derived business views and remaining FR trace
These are deliberately not additional authoritative entities; they derive from the concept groups and inherit current scope.
| Requirement | Domain model realization | Verification |
|---|---|---|
| FR-11 | Discovery projection over E20–E29 and eligible E39–E40 availability, or scoped operational search over actual records. Search results are work/product-level, with predicates on the same eligible offer/SKU. | No mismatched size/price/availability, stale response cannot replace latest query; authoritative checkout revalidates. |
| FR-27 | Action queue projection over E03,E07,E11–E19,E28,E31–E36,E40–E50,E55–E56. Action is derived from current lifecycle, ownership and effective authority, not a second independent status. | Eligible routine digital fulfillment automatic; pending independent assessment only shown to qualified actor; closed actions do not remain pending. |
| FR-ME01 | Merchandise procurement uses E06,E09–E15,E23,E25,E39,E53–E55,E65. Compare actual stock position, expected receipts and outstanding demand with accepted supplier terms and authority; commitment type wholesale or commission. | No automatic binding order, no duplicate stock from incoming supply; valid approved rights where required. |
| FR-PH06 | Replenishment decision derives from E39–E41, E13, E32, E54–E55 and E65; predicted demand and lead time inform proposed target and quantity, then E11–E12 creates actual procurement only after authorization. | Incoming/allocated/reserved quantities treated consistently; budget and effective terms revalidated; recommendation does not change stock. |
