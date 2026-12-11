# LOXADA Third — Consolidated role workflows
2026-12-11 | v0.3 consolidation draft | All 14 account types
Read mechanisms.md (M01–M17), BI.md, ../CBP.md and ../decisions.md. These are business activities, not mandatory modules or menu items. Normal routine processing is automatic where rules/authority allow; human actions remain where judgment, consent, or physical evidence is necessary. Each role has traceability to source scenario IDs in traceability.md. Commercial policy gates remain open; this is not an implementation claim.

## Headquarters
### HQ-EX Executive — govern and develop
| Workflow (CBP) | Trigger / information | Optimized human and automatic actions | Outcome and exception |
|---|---|---|---|
| EX-W1 Enterprise BI (M15) | Business question, reporting period, department, actual warehouse measures | System presents authorized multidimensional reports with freshness/definitions, comparison, drill/roll/slice/dice/pivot and all four analytics; Executive interprets, investigates and selects relevant action | Evidence-backed decision; stale/incomplete data flagged; exports match scope |
| EX-W2 Strategy and initiative (M16) | Opportunity/risk discovered through BI or other evidence | Reference source finding, objective, alternatives and responsible department; assess feasibility/rights and expected results; assign and review proposal | Approved direction, revise/defer/close if infeasible; no premature binding order |
| EX-W3 Financial governance (M05/M12/M15) | Department request, budget and current commitments, independent assessment | Show actual exposure and remaining authority; compare options, authorize scope and terms where required; system enforces approved version and limits | Authorized commitment or rejection/revision; changed terms/expired authority require reassessment; routine delegated actions not sent to HQ |
| EX-W4 Outcome and policy (M16/M15/M13) | Actual delivery/release/results, risk or proposed policy change | Compare actuals to baseline and forecast; assess continuation or corrective action; version policy and effective date | Document decision and accountable owner; preserve existing obligations and revised report evidence |
### HQ-TA Technical Administrator — maintain technical continuity
| Workflow | Trigger / information | Optimized human and automatic actions | Outcome and exception |
|---|---|---|---|
| TA-W1 Service health and analytics (M17/M15) | Monitoring/technical events, journey results, usage and costs | Aggregate operational health across 4 systems; descriptive/diagnostic/predictive/prescriptive analysis for capacity, faults and risk; identify business impact | Actionable finding; missing probes not healthy; group repeat symptoms |
| TA-W2 Incidents and integrations (M17/M13) | Failure or alert, affected references, provider outcomes | Correlate underlying issue, triage, diagnose, contain, restore; controlled retries and scoped replay; department reconciles affected obligations | Verified technical and business recovery separately; no duplicate processing |
| TA-W3 Access/security (M01/M17) | Access change, suspicious activity, credential/security finding | Authorized review, least privilege, revocation/rotation, evidence and verification | Secure scope; permission denial not mistaken for outage; no raw secrets or arbitrary commercial edits |
| TA-W4 Changes, backup and recovery (M17/M14) | Planned/emergency change, backup or restore need | Assess dependencies and environment, authorized rollout/rollback, isolated restore checks, reconciliation handoff | Verified critical journeys; no production writes from isolated tests, no data loss claim without evidence |

## Common Department Administrator operating design
Four principal responsibilities: manage accounts, analytics, supply acquisition, content/products. Physical work (Manga and Merch) and exception handling remain legitimate supporting responsibilities. These are not necessarily navigation tabs.
| Workflow | Trigger and action | Outcome / boundary |
|---|---|---|
| D-W1 Accounts (M01) | Review eligibility or initiate scoped invitation, verify accepted role, restrict/manage access within authority | Eligible participation; no unauthorized self-approval, preserve obligations |
| D-W2 BI (M15) | Ask department business questions; OLAP and four analytics on actual facts, investigate exceptions and use findings in procurement, release, inventory and operations | Evidence-linked recommendation/decision; source freshness/definitions and scope visible |
| D-W3 Acquisition (M04/M05/M16) | Demand or HQ initiative; assess supplier/offer/rights, negotiate terms, obtain authority and issue agreement/order | Valid scoped commitment, proposal history, no redundant approval within delegated authority |
| D-W4 Review and commercialization (M06/M07/M08) | Supplier submits against commitment; validate technical requirements, review content/goods, accept/reject, reuse metadata, price and release eligible offers | Accurate available content/stock; targeted correction, automatic release/expiry when eligible |
| D-W5 Routine processing and physical work (M09/M10/M11/M12) | Customer acquisition or supply receipt; auto-verify/payable calculations/entitlements/stock and tracking where supported; record actual physical actions | Correct fulfillment and finances; no fabricated payment/physical work |
| D-W6 Exceptions (M13/M12/M17) | Failed or disputed obligation; contextual evidence, owner and specific remedy; independent assessment and HQ approval where applicable | Confirmed resolution or explicit remaining obligation; technical restoration alone not closure |

## MangaLightNovel
### ML-AD — apply D-W1–6 with publication-specific variations
Acquire original works, licenses and finished books separately; eligibility review != work review; verify ownership and media/territorial rights; distinguish work/edition/chapter/volume; assess supplied pages/text in actual reader presentation; retain source identity and accepted versions; correct missing assets/classification; publication offer and release scoped to edition/unit; digital access automated, physical books inspected, allocated and dispatched by actual edition; withdrawal resolves access and remaining obligations; analyze sales/readership/stock/supplier/rights and acquisition performance; coordinate adaptation/merchandising source evidence with HQ. Exceptions: duplicate identity/rights conflict, missing content, expired license, paid-unfulfilled, wrong edition or damaged books. Acceptance: verified digital purchase reads correct unit, physical order fulfills exact edition, no redundant metadata entry, BI reconciles by title/time/format/medium. P01–03/P05–12.
### ML-AU Author
| Workflow | Trigger / optimized flow | Outcome / exception |
|---|---|---|
| AU-W1 Participation and original work (M01/M04/M06) | Self-register/apply; prepare private work/metadata/cover and rights evidence, submit initial independent work for assessment | Eligible work proposal, not automatic publication; private drafts recoverable |
| AU-W2 Publication agreement (M04/M05) | Review Admin feedback, negotiate accepted rights/units/compensation, establish scope | Standing authorization for covered installments; new scope requires proposal/amendment |
| AU-W3 Supply and correction (M06/M07/M14) | Select work, reuse metadata, ordered/bulk page/text/asset entry, preview, validate and submit within authorization; respond to exact correction | Accepted version and remaining obligations; preserve draft/upload and prior valid content, no internal creative suite |
| AU-W4 Performance and settlement (M15/M12/M13) | Own work measures and contractual calculation/actual transfers; investigate discrepancy, negotiate end/renewal | Scoped analytics, payable and closure; no other Authors' private data |
### ML-PU Publisher
| Workflow | Trigger / optimized flow | Outcome / exception |
|---|---|---|
| PU-W1 Relationship and offering (M01/M02/M04) | Accept invitation; present reusable nonbinding title/edition offerings or respond to inquiry; reference actual records in negotiation | Scoped proposal, not supply obligation |
| PU-W2 Agreement and amendment (M04/M05/M08) | Agree selected title/medium/rights/price/physical quantity, current version and renewal | Valid acquisition/PO; preserve old scope, no silent changes |
| PU-W3 Supply (M06/M07/M11/M14) | Select authorized obligation, import/upload digital assets or record physical shipment/quantity, reuse metadata, targeted corrections | Accepted vs outstanding by exact edition/line; no direct public publishing |
| PU-W4 Settlement and relevant analytics (M12/M15/M13) | Review authorized publication performance, invoice/receipt/advance and actual payment; resolve discrepancy or expiry | Traceable statement and closure; no unnecessary customer identities |
### ML-RE Reader
| Workflow | Trigger / optimized flow | Outcome / exception |
|---|---|---|
| RE-W1 Discover/evaluate (M02/M08/M14) | Search title/alias/creator/synopsis; compact auto filters for genre/format/status/medium, relevant sorting, actual cover/synopsis/previews and offers | Select correct work/edition/unit; preserve filters/scroll; no fictitious from-price or mandatory genre |
| RE-W2 Acquire (M09/M10/M11) | Choose unowned digital unit or physical edition and quantity; clarify exact terms, delivery cost, payment; validate current offer, recover pending transaction | Correct entitlement or physical order; no duplicate charge, handle overlap per P01/P02 |
| RE-W3 Read/organize (M03/M10/M14) | Format-appropriate reader, page direction/zoom or text layout, semantic position, direct chapter jump, next eligible unit, library and wishlist as related but distinct activity | Resume correct work/position, accessible controls; no unauthorized access, progress retained |
| RE-W4 Own order and concerns (M13/M12/M01) | Track physical shipment and payment/purchase history; issue from affected line or entitlement, recover account if needed | Valid delivery/remedy or outstanding case; account change doesn't lose purchases |

## Anime
### AN-AD — apply D-W1–6 with streaming-specific variations
Acquire defined title/season/episode rights or commission finished anime against approved order; coordinate HQ initiative and rights evidence; compare rights/terms/alternative valid coverage; accept actual assets, language tracks, episode numbering and quality; validate playback as subscriber before release; distinguish production/series status vs Loxada release and actual playable state; maintain subscriptions and effective terms; automatic eligibility activation/expiry, rights enforcement, targeted release/correction; consolidate common playback incidents while preserving individual obligations; analyze viewing, subscription, retention, license effectiveness and contractor outcomes. Acceptance: valid payment enables actual playable episode, expiry enforced without needless interruption when other valid rights exist, contractor delivery/settlement traceable. P04–06/P09–13.
### AN-LI Licensor
| Workflow | Trigger / optimized flow | Outcome / exception |
|---|---|---|
| LI-W1 Relationship and offering (M01/M02/M04) | Accept invitation; present anime or respond to request; reuse offering data and negotiate scoped proposal | Nonbinding opportunity, selected title/version/season terms |
| LI-W2 License (M04/M05/M08) | Establish rights scope, distribution window/territory/version, promotional permissions, delivery and compensation; amend/renew explicitly | Valid authorization only for covered content; overlapping rights assessed |
| LI-W3 Deliver and correct (M06/M07/M14) | Agreement-linked bulk media, metadata, thumbnails and tracks; map numbering and assets; resumable upload; receive exact acceptance or correction | Accepted playable media or outstanding assets; transfer not acceptance; no direct publishing |
| LI-W4 Usage and settlement (M15/M12/M13) | Authorized title/episode measures by period and permitted contract scope; reconcile fixed/usage fees and actual payments | Relevant information and contract closure; no unrelated subscriber identity |
### AN-PC Production Contractor
| Workflow | Trigger / optimized flow | Outcome / exception |
|---|---|---|
| PC-W1 Request and order (M01/M04/M05/M16) | Invited provider receives production request, reference materials and requirements; respond quote/counter/decline; accept authorized current order | Binding order only when valid; no internal project management |
| PC-W2 Completed anime delivery (M06/M07/M14) | Produce externally; supply completed anime and contractually required assets within actual order; correct specific rejected items | Actual accepted deliverables and remaining obligations; preserve staged upload, no internal production tasks |
| PC-W3 Compensation/closure (M12/M13/M15) | Review accepted terms, due triggers, advances and payment; resolve change/dispute/cancellation | Confirmed settlement and contractual outcome, own-order analytics only as justified |
### AN-SU Subscriber
| Workflow | Trigger / optimized flow | Outcome / exception |
|---|---|---|
| SU-W1 Discover/evaluate (M02/M08/M14) | Search verified aliases; relevant auto filters, title/season/episode metadata and authorized previews, actual release and eligibility | Select suitable anime/episode without fake availability |
| SU-W2 Subscribe/manage (M09/M10/M12/M01) | Choose actual plan and accepted terms; verify payment, activate, renew/cancel under policy; show current paid period and price changes | Valid access interval; recover pending payment, no concealed billing |
| SU-W3 Watch/continue (M03/M10/M14) | Context-aware start/resume/next/restart, thumbnails/episode jump, audio/captions/quality, accessible controls, orientation and cross-device continuity; watchlist/history, optional autoplay/verified skip segments | Correct authorized playback with saved position; distinguish deliberate seeking/completion; no unsupported track/skip promise |
| SU-W4 Resolve concerns (M13/M17/M12) | Report specific playback/track/access/billing issue with minimal permitted context | Targeted recovery, rights vs subscription vs service reason; valid financial remedy when applicable |

## Merchandise
### ME-AD — apply D-W1–6 with retail-specific variations
Source existing goods or commission completed goods; compare real quoted costs/quantity/lead time/rights, approve orders; actual receiving and quality/condition by variant/unit conversion, reconcile partial deliveries; accepted stock, movement, reservation/allocation, incoming, unsellable and sellable availability; replenishment suggestions consider commitments and lead time; manage product/variant catalog and price offers, bulk edits with preview; human pick/pack/dispatch, optional batch aids and supported carrier integration; delivery, return, replacement and inventory disposition; financial reconciliation; sales/margin/stock/fulfillment and supplier BI; coordinate HQ merchandise initiative. Acceptance: valid customer order cannot oversell, actual shipment and refund/return reconcile independently, no duplicate products from multiple suppliers or fake stock, analytics trace to exact grain. P05–12.
### ME-WS Wholesale Supplier
| Workflow | Trigger / optimized flow | Outcome / exception |
|---|---|---|
| WS-W1 Relationship and quotation (M01/M02/M04) | Accept invite, present products/variants/specifications or respond to inquiry, reuse catalog, specify pack unit, quantity tiers, freight, validity and terms | Scoped proposal, not Loxada stock |
| WS-W2 PO and supply (M05/M06/M07/M11) | Accept authorized PO; prepare/dispatch actual goods, map shipment lines to PO, partial quantities and conversions; respond to discrepancy or substitute proposal | Accepted quantities and outstanding obligation; substitution only authorized |
| WS-W3 Settlement/performance (M12/M13/M15) | Match invoice/receipt/advance/credit, see own delivery and balance measures, request specific correction | Actual settlement traceable; no internal supplier inventory management assumed |
### ME-CS Commission Supplier
| Workflow | Trigger / optimized flow | Outcome / exception |
|---|---|---|
| CS-W1 Commission order (M01/M04/M05/M16) | Receive request/reference assets, quote specifications/variants/quantity/rights/cost/date; compare changes, accept authorized order | Valid agreed requirements; no unagreed internal milestones |
| CS-W2 Deliver completed merchandise (M06/M07/M11/M14) | Produce externally, draft supply info, submit actual finished products/photos/specs and dispatch details; correct rejected goods | Actual accepted items; photos not physical receipt; no factory/staff/task management |
| CS-W3 Compensation and closure (M12/M13/M15) | Reconcile agreed advance/balance, accepted delivery and disputes/changes, review own contractual performance | Valid settlement/remaining obligations; preserve history |
### ME-BU Buyer
| Workflow | Trigger / optimized flow | Outcome / exception |
|---|---|---|
| BU-W1 Discover/evaluate (M02/M08/M14) | Search actual products/aliases, auto combined category/franchise/price/variant filters; accurate photos/specs/size charts and variant-aware offers | Correct eligible SKU and price, context preserved, no public irrelevant counts |
| BU-W2 Purchase (M09/M11/M12) | Select variant/quantity, cart, supported checkout selection, address/serviceability and charges; validate stock/price and verify payment | Valid order/commitment; no oversell or duplicate payment; recover pending checkout |
| BU-W3 Receive/manage purchases (M11/M03/M14) | Own order search, historical receipt, actual shipment grouping/tracking, reorder with current terms, saved items/addresses where justified | Actual delivery outcome; historical terms unchanged, no unsupported delivery promise |
| BU-W4 After-sales (M13/M12/M11) | Select affected item and issue; request cancellation/return/replacement/refund under policy; actual receipt inspection and confirmed reimbursement | Valid remedy; unresolved quantity/financial obligation preserved |

## Validation and next stage
All roles have a clear purpose and actionable workflows; no additional roles proposed. Role-specific workflow and mechanism references define consolidation, not final UI. Review each scenario's acceptance condition in source files during final Puksaan, resolve relevant policy gates, and test normal/alternate/recovery paths. BI is mandatory first-class capability for the five administrative roles, with appropriate scoped analytical capabilities for suppliers and personal information for consumers. Do not force a full commercial cube into every consumer account or technical analytics into unrelated supplier roles. No physical schema or API design until logical requirements are validated.
