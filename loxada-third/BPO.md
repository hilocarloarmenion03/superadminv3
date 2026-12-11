# LOXADA Third — Business Process Optimization (BPO)
v1.0 | 2026-12-11 | Finalized logical BPO and historical optimization inventory, not final UX or implementation.
**Current baseline:** Read [Finalization v1.0](finalization/README.md) first. Historical review: [Puksaan v0.4](puksaan/README.md) for controlling review refinements, then [consolidation/README.md](consolidation/README.md) for the v0.3 mechanisms, role workflows, BI/OLAP requirements and traceability. The following inventory preserves prior findings; where consolidation refines them, use the v0.3 design and applicable policy gates. Every optimization must trace to CBP.md. BPO does not create unjustified new business responsibilities. Refine all 14 role workflows before schema design. What–Why Puksaan applies to every element, interaction, data field, backend action and design choice: why exists, who needs it, what decision/action, right place/time, redundancy, remove/combine/simplify/relocate, actual business justification.

## 1. Enterprise optimization rules
- Automation first for predictable authorized routines; management by exception for human decisions, physical work and failures.
- Transaction-driven: supplier fulfillment within agreement/order, support within affected order/subscription, decisions linked to evidence. Offerings and initial Author submissions may initiate opportunities before commitment.
- Enter information once; reuse authorized information across offering -> proposal -> accepted agreement -> expected supply -> delivered assets -> acceptance -> catalog -> settlement. Preserve accepted versions and historical terms.
- Contextual communication: general messaging plus discussions tied to actual records; structured proposals/quotes/revisions/acceptance, not chat-only commercial arrangements.
- Standing authorization for covered ongoing installments/routine operations; no repetitive approval where no new decision exists.
- Bulk input, import, validation and partial acceptance where appropriate; correction only of affected deliverable; expected vs supplied vs accepted vs outstanding.
- Preserve draft, filters, scroll/context, cart, upload progress and consumption position; meaningful retry without duplicate obligations. Prevent duplicate payment/activation/order/receipt/settlement. Reconcile uncertain outcomes before asking for another payment.
- Relevant actionable notifications (request, correction, acceptance, due obligation, changed delivery, exception); avoid noise.
- Context-sensitive actions and reasons; do not show irrelevant controls. One relevant workspace/activity in app shell, not unrelated stacked sections.
- Immediate or debounced search; auto-applying combined filters; consistent classifications; relevant sorting and empty states; responsive min/max layout across mobile and desktop; preserve back navigation; partial updates not full page reload; skeleton must match actual destination role/layout/components/responsive shape.
- Authentic, complete metadata/images and real availability; no demo labels, arbitrary collection categories, public total catalog counts, generic price 'from' without commercial meaning or unsupported filters. Distinct department UX, shared mechanisms only where justified.
- Security, privacy, auditability, accessibility, recovery and authorization must be intrinsic. Never fabricate physical work, payments or approvals.

## 2. Department administrators — common
Human focus: account management, BI/decision-making, procurement/acquisition, content/product management. Physical work and exceptions are supporting duties, not mandatory extra tabs.
Account management: actionable invitation/application queue, context-specific eligibility/restriction and evidence, automatic activation after prerequisites, no unauthorized role escalation.
Acquisition: reusable supplier offerings, comparable proposals, structured negotiation, accepted terms -> authorized agreement/order, relevant supplier communications, item-specific requirements and delivery status. Review commercial feasibility and authority only when necessary.
Content/product: reuse accepted metadata; validate asset/metadata completeness, rights, pricing and stock; authorize release; automatically release eligible content at scheduled time and enforce rights expiry. Distinguish editorial/content acceptance, rights, release, actual access.
Operational oversight: exception queues organized by required action, not decorative dashboards; search/filter transaction histories where needed; show linked evidence and outstanding obligations. Routine processing happens automatically.
Financial: verified provider events, automatic totals/fees and obligations per established terms, reconciliation assistance, authorized settlement only; detect mismatches, stale approvals or uncertain payments; independent exceptional assessment -> HQ decision -> execute -> reconcile. No manual processing of every normal transaction.
BI: reliable descriptive, diagnostic, predictive and prescriptive capabilities when supported; drill/roll, slice/dice, pivot, time period and comparison; explain metric definitions, uncertainty and attribution; findings should connect to action. Avoid fabricated financial metrics.

## 3. MangaLightNovel
### ML-AU Author
Create/select work, draft preservation, format-aware metadata, covers and ordered chapters/volumes, bulk upload with progress/retry, initial work submission, ownership evidence; agreement-linked further installment delivery without new order if authorized; specific review feedback/versioned correction; own publication sales/readership and agreement-linked compensation. No creative suite.
### ML-PU Publisher
Present reusable nonbinding title offerings if useful; structured multi-title proposals and commercial terms, digital/physical scope, rights/quantity, agreement-linked title/edition/chapter/volume submission; bulk upload/import; accepted metadata flows to catalog without Admin retyping; track expected/accepted/outstanding; partial correction, rights expiry and renewals, delivery and compensation information.
### ML-AD
Author application and work assessment queue, distinguish supplier eligibility from work approval; acquisition and licensing evidence; multi-title review; accept digital/physical deliveries and identify missing assets; format/edition-aware catalog; automatic eligible release and access; physical procurement/replenishment/receiving/order fulfillment; inventory and rights exceptions; order-specific support; readership/sales and supplier analytics.
### ML-RE Reader
Discover by title/alternate name/creator, meaningful genre, format (manga vs light novel), publication status and medium/availability; place related compact controls together; accurate covers, synopsis, previews and edition/unit price; one work identity with available editions not redundant titles. Show acquired content and prevent unintended duplicate purchase. Streamlined checkout, preserve selection on failure, verified payment -> automatic library entitlement. Format-specific reader (page direction/zoom/fit vs text size/spacing/width), chapter navigation, automatic progress/resume, previous/next accessible installments, unread releases, library search and wishlist as related library view, order and delivery history, purchase-linked support. No unrelated sections or demo text.

## 4. Anime
### AN-LI Licensor
Reusable nonbinding anime offerings, negotiated title/season/episode and territory/window/version scope; structured agreement; deliver authorized cover, metadata, season/episode, thumbnail, video/audio/subtitle and other required assets in agreement; bulk/resumable upload, replace defective asset only; track outstanding accepted deliveries, renewals, relevant usage/settlement. No unrelated subscriber data.
### AN-PC Production Contractor
Order workspace: receive request, clarify requirements, quote cost/deadline, negotiate, accept authorized order, supply completed anime and supporting assets within that order, corrections only where rejected, compensation and settlement. Internal production black box; NO studio/staff/subcontractor/daily milestone tools. Contractually necessary delivery checkpoints only if actually agreed; do not create a production-management system.
### AN-AD
Licensing acquisition and order assessment; HQ initiative -> source work/rights evidence -> production request -> accepted quote/order; accepted title metadata reused; content/asset completeness, quality and episode organization; rights/release validation; automatically scheduled eligible release, enforce expiry and territory; automatic subscription activation/renewal/expiry under policy; identify failed playback and entitlement exceptions; consumption, churn/retention, acquisition and subscription analytics (title revenue attribution is not direct sales and must be labeled if estimated).
### AN-SU Subscriber
Search alternate titles, genres, format, release status, meaningful language/availability; cover/synopsis/trailer and clear actual availability; organized season and episode selection with thumbnails; subscription terms/price/billing; automatic verified access; accessible reliable playback, audio/subtitles/quality controls as available, saved progress, resume, previous/next available episode, continue watching, watchlist/history, new/unwatched episodes. Context-aware watch/resume/renew/release information; distinguish expired subscription vs not released vs rights unavailable vs technical failure. Retry playback preserving position; account/billing support linked to subscription. No advertising or social platform features.

## 5. Merchandise
### ME-WS Wholesale Supplier
Reusable product/variant offerings (nonbinding), structured quotation from procurement inquiry, ordered quantities and price terms; accepted PO-linked supply listing/images/specifications and shipment/quantity input; reconcile partial shipment and outstanding lines, item-specific rejected supply and correction, invoice-linked settlement.
### ME-CS Commission Supplier
Receive commission requirements, quote and negotiate cost/quantity/specifications/deadline/rights, accept order, input finished product details and deliver agreed merchandise against order, corrections and settlement. No internal manufacturing/project management. Sample only if contractual need.
### ME-AD
Compare supplier cost/quality/reliability; demand and lead-time based replenishment with incoming supply, commitments and uncertainty considered. Receive against actual PO/commission; inspect variant/quantity/condition; accepted stock only; reconcile shortages/rejections; stock movement history, reservation/allocation not double counted; automatic sellable availability; discontinued stock/disposition. Product/variant catalog accuracy and prices; operational queues for physical receiving, pick/pack and dispatch; item/quantity verification; carrier integration where supported; delivery exceptions; return inspection before restock, refund independent of physical return. Financial and supplier obligations, sales/inventory/fulfillment analytics.
### ME-BU Buyer
Search product name, category, franchise, meaningful price/availability/variant filters; real product images/specifications/sizing; variant-aware price and stock, quantity validation, persistent cart, immediate totals, saved addresses, clear final cost, revalidate availability and price before commitment, recover payment without losing cart, prevent duplicate order/charge, delivery tracking, order history/reorder where available, wishlist if justified, order-item-specific concern/return/replacement/refund. Do not publicly expose entire stock/catalog count without a business purpose.

## 6. Headquarters
### HQ-EX Executive
Consolidated enterprise BI, consistent periods/metrics and department comparisons; drill to relevant evidence within authorized scope; trend/anomaly and risk detection; initiate structured business opportunity directly from analytical finding (successful manga -> adaptation/merchandising initiative); delegate responsible department and preserve source identity/rights evidence; budget vs commitments; evidence-linked investment and exceptional approvals, conditions and independent assessment; monitor execution and compare actual outcomes with objective. No routine retail approvals or customer administration.
### HQ-TA Technical Administrator
Consolidated service health, errors and infrastructure consumption; correlate repeated alerts into underlying incidents while preserving affected transactions; prioritize by business impact, access reviews and audit trails; verified deployment/change history and rollback readiness; automated backups and restoration tests, integration health, incident containment and controlled recovery. Coordinate department reconciliation after service restoration; avoid direct arbitrary edits to business records.

## 7. BI specification candidates
Descriptive = what happened; diagnostic = why; predictive = what may happen (with uncertainty); prescriptive = possible actions (not autonomous binding decisions). OLAP roll-up/drill-down, slice, dice, pivot, period comparison. Example: CBP analyze anime performance -> BPO select title and November/year -> view count; define qualifying view, unique viewer vs playback event, reporting timezone, period, authorization and event deduplication before implementation. Executive enterprise/department; Admin department; Tech Admin technical; Author/Publisher/Licensor own works/contract scope as permitted. Contractors/wholesale/commission need relevant transaction status/settlement, not mandatory full BI. Consumer personal progress/history is not commercial BI.

## 8. Automation boundaries
Automatic when authorized: consumer registration, invitation activation after verification, transaction calculations, payment verification from authoritative source, entitlement/subscription activation, scheduled release and expiry enforcement, stock reservation/availability, reports, relevant notifications, calculated supplier obligations, retry/reconciliation assistance, carrier updates if supported. Human: supplier choice/negotiation, binding commitment approval where required, suitability/quality acceptance, physical receive/pick/pack/dispatch verification, independent exceptional review and commercial decisions. Actual payout/refund execution must follow authority and confirmed provider outcomes; automation is not proof of payment. Do not treat unverified data as fact.

## 9. Acceptance and stress scenarios
- Supplier submits 20 titles, 3 defective: accept eligible subset if terms permit, request affected corrections, preserve commitments and history.
- Contractor receives order and supplies completed anime without internal task tracking; order links all deliverables and settlement.
- Missing adaptation/manufacturing rights: prevent unconditional commitment/release until authorized.
- Payment succeeds and server fails: reconcile provider outcome and recover order/entitlement or valid remedy; no duplicate charge.
- Two buyers compete for final SKU: only valid commitments succeed; resolve losing attempt.
- Expired license at night: automatically restrict affected distribution; preserve history.
- Failed activation/renewal: correct access after verification, apply explicit policy.
- Refund without returned physical item: no automatic restock.
- Partial supplier delivery, incorrect variants: acceptance/stock/payable quantities reconcile.
- Return from title details: preserve prior search/filter context; filters combine correctly and data matches.
- Resume reading/watching after interruption: correct installment/position and authorized access.
- Payment outage recovery: controlled retry/backpressure, avoid stampede, reconcile outstanding business transactions.
- User cannot access unrelated supplier/customer/department information; privileged action checks actual authority.
- Skeleton resembles actual destination, mobile and desktop activities work without needless full reload.
- Executive initiative traceable to source finding, acquisition order, delivered output and measured outcome.

## 10. Priority and measures
P0 integrity (rights, payment, authorization, stock, supply, recoverability); P1 routine automation; P2 workflow continuity, bulk input, contextual actions/communication, exception work; P3 consumer usability (essential discovery/accessibility are baseline, not optional); P4 advanced analytics/forecasting/recommendations where justified.
Measure manual actions, duplicated input, time to submit/acquire/resume/resolve, incomplete/duplicate transactions, inventory discrepancies, fulfillment accuracy, search relevance, workload, traceability. No fabricated optimization percentages. Establish targets and acceptance criteria per process.

## 11. Next BPO work
For each CBP activity define trigger, actor, desired outcome, required inputs, human vs automated action, authority, normal/alternate/recovery paths, contextual interaction, output and measurable acceptance test. Review every feature and design decision with What–Why Puksaan. Maintain traceability to CBP role IDs. No finalized navigation, database tables, API endpoints or tech stack commitments yet. Open policies in decisions.md. Current production code was not audited in this planning conversation.

## 12. Scenario-driven refinement v0.2 (2026-12-11)
The [scenario lab](scenarios/README.md) supplements this inventory with 186 explicit business situations, all 14 roles, cross-role handoffs and observable acceptance conditions. 69 reinforce existing BPO, 91 refine it, 26 are new candidate scenarios relative to v0.1 (not 26 necessarily distinct features). This is desk simulation, not execution of deployed software. Treat these documents as linked BPO requirements for the next design pass, not optional disconnected feature lists.

Key cross-cutting additions/refinements:
- Business identity and provenance: detect duplicate works/products and overlapping rights across supplier sources; preserve distinct editions, supplier offers, contractual scope and versions. Normalize verified aliases for discovery. Never merge based solely on similar names.
- Negotiation/authority: compare pending/committed budget exposure; prevent concurrent commitments exceeding authority; compare proposed changes to approved version, detect concurrent edits and evaluate effective dates for policy changes. Explicitly close infeasible initiatives; no silent changes to accepted terms.
- Data quality and BI: report freshness, coverage and missing-vs-zero, consistent measurement/period definitions, stable event deduplication and drill to evidence. Distinguish causal evidence and inference; forecasts and revenue attribution carry limitations.
- Consumption: preserve semantic reading position across font/viewport changes; resolve stale cross-device playback progress; offer deliberate restart vs resume; display actual available tracks and authorized previews. Context-linked content defect reports with minimal necessary data.
- Acquisition continuity: account-linked pending checkout recovery after browser closure; preserve saved/previously purchased identity but revalidate current offer before reorder; distinguish ownership overlap and bundle scope; price/availability/serviceability revalidation before binding purchase.
- Supplier efficiency: validate batch import and media mapping, preserve item-level progress, targeted asset replacement, reconcile line-level quantity and accepted/remaining obligations; require authorized substitutions, isolate unmatched receiving; distinguish supplier credit from physical receipt.
- Technical sustainability: business-journey health rather than homepage-only checks, group root-cause incidents, scoped failed-job replay, controlled backlog recovery, credential rotation and recovery-point reconciliation; no destructive action merely to reduce infrastructure costs.
- Shared account and transaction safeguards: invitation scoped and single-use, distinct role eligibility (including consumer becoming Author), restrictions retain obligations, concurrent changes detected, out-of-order external events reconciled, no unauthorized cross-role or cross-department exposure. Respect established department-separated customer identity.
- Closure: separate completed physical/content operation from remaining contractual or financial obligation, actionable exceptions and valid final resolution.

These are proposed design requirements; adopt only when justified by CBP and confirmed policies. Do not add a separate interface or service for every scenario. Next design step: consolidate scenario rows into role/activity workflow specifications, information and acceptance contracts, with Puksaan and unresolved policy gates before physical schemas.

## 13. Consolidation checkpoint v0.3
All 538 source scenarios from three rounds have been routed into 17 shared mechanisms and all 14 account types have role-specific optimized workflows. See [consolidation](consolidation/README.md). Data Warehousing/BI is the academic subject; core OLAP cube operations and all four analytics types are first-class requirements for relevant roles, supported by accurate operational events and validated analytical facts. See [BI](consolidation/BI.md) for conceptual requirements, not physical schema. The prior priority listing is superseded insofar as it might imply core BI can be postponed or treated as optional. Next: BPO What–Why Puksaan, validate scenario-to-mechanism/secondary workflow coverage and open policy dependencies, then targeted gap scenarios and finalization. No live implementation changes.

## 14. Comprehensive What–Why Puksaan v0.4
See [review index](puksaan/README.md). All 17 mechanisms and 14 account workflows challenged; retain legitimate mechanisms but simplify/merge redundant interactions, make speculative/provider-dependent features conditional, reject irrelevant features. BI/DW/OLAP remains a core requirement; grain, conformed dimensions, metric semantics, source evidence and four analytics outputs reviewed in [BI review](puksaan/BI-review.md). All 538 source IDs and primary references structurally verified; 24 new composite gates and 13 BI fixtures proposed, not executed. Policies P01–P13 and full semantic/secondary routing validation still pending. No code/database modifications. Use v0.4 refinements over conflicting earlier proposals.

## Finalized logical BPO v1.0 — 2026-12-11
[Finalization index](finalization/README.md) is the controlling initial-release logical baseline. P01–P13 design defaults and launch gates are in [policies](finalization/policies.md); customer-level OLAP, configurable effective price/plan versions, metric definitions and BI acceptance requirements are in [analytical contract](finalization/analytics-contract.md) and policies; all 24 identified gaps reviewed in [validation](finalization/validation.md). Earlier proposals remain historical and are subordinate to these rules. No actual commercial prices or integration capabilities assumed. Next: operational and dimensional data architecture, then implementation and actual QA.

## Digital process optimization scope
BPO optimizes both CBP and [digital processes](DBP.md). Existing M01–M17 apply; see [digital scenarios](digital-processes/scenarios.md) for targeted acceptance cases. No mandatory separate module for every process. Integrity controls, BI metric requirements and governing policies have distinct references in [documentation map](documentation-map.md).
