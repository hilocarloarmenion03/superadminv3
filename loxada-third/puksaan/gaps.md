# What–Why Puksaan — handoffs, gap tests and finalization gates
2026-12-11 | v0.4 | Conceptual review, not live QA
Source inventory: 538 scenario IDs across 15 scenario files. Re-read files and checked against consolidation/traceability.md: 538 source IDs, 538 mapped IDs, zero missing, extra, duplicates or incorrect source paths. This verifies traceability structure, not individual semantic completeness or software behavior. Primary routing remains unchanged. Review all 17 mechanisms, all 14 role workflows and BI in companion documents. The selected cross-mechanism checks below refine high-risk cases; a complete independent secondary assignment for every one of 538 rows is still pending.

## 1. Cross-mechanism dependencies that cannot be ignored
| Source scenarios (existing IDs) | Joint mechanisms | Puksaan requirement |
|---|---|---|
| EX04, EX06, X18, X59 | M04/M05/M12/M14/M16 | Concurrent commitments, version changes and standing authorization: revalidate accepted version, approved scope and budget exposure. Remove redundant reviews, not authority. |
| EX08, EX20, EX24, EX34, X15, X52, X53 | M15/M14/M17 | Correct report time/scope, freshness, lineage, metric version, correction and export; not just visual controls. |
| EX09, X12, X13, X30, X31, X39 | M05/M09/M12/M13/M01 | Exceptional financial case requires verified evidence, independent assessment where required, changed payee verification, authorized actual execution and reconciliation. |
| TA02, TA05, TA16, TA20, X19 | M17/M05/M08/M09/M10/M11/M12/M13/M15 | Controlled technical recovery must revalidate business obligations, prevent duplication, isolate analytical workload and reconcile actual source state. |
| RE05, RE10, RE13, MA11 | M02/M08/M09/M10/M12/M13 | Correct ownership overlap/terms, access after paid transaction and rights expiry; no duplicate payment or broken promise without resolution. |
| RE26, BU26 | M02/M08/M11/M14 | Accurate combined filter semantics and offer-level predicate on same eligible variant; prevent misleading result. |
| AU06, AU19, PC04, PC08, X44 | M04/M05/M06/M07/M12/M13 | Standing authorized installment or valid order, no unauthorized delivery, correction/acceptance race and unresolved contractor obligation. |
| PU03, LI08, LI02, AA06, CS07 | M04/M05/M07/M08/M16 | Verified source identity and precise rights; distinct overlapping licenses; adaptation/manufacture rights separate. |
| PU09, WS08, DA15, CS24 | M06/M07/M11/M12/M13 | Invoice/advance/credit/receipt distinctions; images do not constitute goods receipt; payable follows terms and actual events. |
| MA32, LI09, AA11, AA20, AA30 | M08/M10/M15/M01 | Actual content availability, scope, time/genre aggregation, nonadditive viewers and permitted supplier drill-through. |
| SU05, SU12, SU13, SU17 | M03/M08/M10/M15 | Progress conflict, expiry and actual access reason; rewatch/reset vs analytical consumption events. |
| AA08, BU07, BU09, BU21, X11 | M09/M10/M11/M12/M13/M17 | Payment uncertainty, final stock, delayed success, cancellation/dispatch race, verified entitlement recovery. |
| WS06, DA06, DA12, DA20, DA26 | M05/M06/M07/M11/M12/M13 | Authorized substitution, partial receipt, state order and physical counts, nonoverlap available stock. |
| X01, X02, X40 | M15/M16/M04/M05/M06/M07/M08/M10/M11/M12/M13 | Cross-department evidence -> decision -> rights -> authorized supply -> acceptance -> commercialization -> outcome; downstream defect trace. |
| X16, X50, X51 | M01/M14 plus affected mechanism | Scope enforced for read/write/search/exports, explicit batch selection and item-level retry; no cross-role leakage or permission bypass. |
| X20 | M05/M08/M11/M12/M13 | Close completed operational portion without erasing outstanding commercial/financial obligation. |

These cases are intentionally cross-role. A single primary mechanism cannot alone deliver their expected behavior. Do not introduce duplicate workflow or data storage to represent dependencies.

## 2. Targeted gap tests discovered by Puksaan
These are new composite acceptance gates G01–G24, not additional broad scenario inventory, and not executed tests. They supplement the existing 538; preserve count separately. All are proposed requirements subject to applicable policy. Each test specifies actual business outcome, not just interface.
| ID | Test / why needed | Mechanisms | Expected outcome / policy dependency |
|---|---|---|---|
| G01 | Physical last-unit reservation expires while provider payment remains uncertain, then late success arrives | M09/M11/M12/M13/M17 | Reconcile late verified payment, never oversell or silently abandon paid obligation; fulfill only if valid stock/terms, otherwise authorized remedy. P07/P08/P09 |
| G02 | Consumer confirms order at ₱100 but offer becomes ₱120 before payment verification | M08/M09/M12 | Validate accepted offer version and payment amount; no retroactive price change, no grant against mismatched amount; resolve if changed before commitment. P01/P07/P09 |
| G03 | Two staff concurrently approve commitment against same remaining delegated budget | M05/M12/M16 | Only valid aggregate exposure commits; duplicate approvals not extra authorization; explicit conflict. P10 |
| G04 | Only one department Admin exists but exceptional refund requires independent assessment | M01/M05/M12/M13 | Do not self-approve or fabricate reviewer. Assign authorized independent reviewer/escalate if policy allows, otherwise hold with clear ownership and no false completion. P10 |
| G05 | Supplier direct request without catalog; Author ongoing installment without individual PO | M04/M05/M06 | Both legitimate routes work; expected scope identified without forced catalog/new order; no unauthorized extras. P01/P05/P06 |
| G06 | Supplier posts duplicate submission, then targeted correction while prior approval remains open | M06/M07/M08 | Dedup actual repeat, version replacement, prevent stale acceptance and release; retain unaffected approved items. P05/P06 |
| G07 | License expires after scheduled release was approved; another license partly covers assets | M05/M08/M10/M17 | Revalidate current rights at release/access, only covered version and interval available; unresolved prior promise escalated. P02/P04/P05 |
| G08 | Same work has two suppliers, distinct editions and overlapping rights; Admin renames title | M02/M04/M08/M15/M16 | Stable work identity and source provenance; no automatic merge of rights, no duplicate public entry solely from source, historical reporting preserved. P05/P12 |
| G09 | Buyer filters cheap price + size M + in-stock; only size S cheap and only M expensive | M02/M08/M11 | Same eligible SKU must meet all selected conditions; result excluded for incompatible price range; no misleading from-price. P07/P08 |
| G10 | Publisher supplies carton and individual units; 70 accepted, 10 rejected, 20 missing of 100 | M06/M07/M11/M12 | Unit conversion explicit, stock increases only accepted 70; outstanding 30 categorized correctly; actual payable per terms, no unagreed full payment. P06/P08 |
| G11 | Refund executed, physical goods not returned; supplier credit also received | M11/M12/M13 | Money, physical return, inventory disposition and supplier credit independent; no double remedy or phantom restock. P06/P08/P09 |
| G12 | Common media defect affects 100 paying subscribers | M07/M08/M10/M13/M17 | One root correction, preserve individual entitlement/payment obligations; corrected media and actual service verified, eligible remedies separately. P04/P05/P09 |
| G13 | Reader/Subscriber resets progress, rewatch occurs and delayed progress arrives from another device | M03/M10/M15 | Explicit reset respected; stale client does not override; authorized distinct qualifying event retained; user progress does not erase historical facts. P11/P12 |
| G14 | Two genre memberships and two supplier rights cover same view | M08/M15 | Title/period total counts unique qualifying fact once; category/rights attribution explicitly defined; not naive joins or unqualified rights-holder disclosure. P05/P12 |
| G15 | Subscriber cancels renewal with paid period remaining; payment retries and expiry cross reporting cutoff | M09/M10/M12/M15 | Active subscriber as-of cutoff matches actual eligibility; future cancellation, renewal failure and expiry separate; revenue/cash not conflated. P04/P12 |
| G16 | Department ETL feed delayed, later resends corrected fact | M15/M17/M12 | Missing vs zero explicit; late correction/reversal vs duplicate distinguished; source reconciliation and report revision; no silent history rewrite. P12/P13 |
| G17 | Multi-fact dashboard compares publication sales, views and inventory | M15 | Aggregate each fact at valid common dimensions before drill-across; no mixed-grain join, meaningless cross-unit total or inventory sum over time. P12 |
| G18 | Forecast has insufficient history; Executive requests automatic action anyway | M15/M16/M05 | Show honest insufficiency, alternative manual analysis; no fabricated prediction or automatic binding procurement. With adequate test history prove forecast and constrained decision workflow. P10/P12 |
| G19 | Tech Admin restores service with backlog of payments, releases and inventory updates | M17/M08/M09/M10/M11/M12/M13 | Controlled retries, revalidate current terms/rights/stock, process once, resolve remaining business discrepancies; no recovered label until technical and business scope separately verified. P13 |
| G20 | Role switch while upload/cart/report in progress; link or export opened under another identity | M01/M06/M09/M14/M15 | Scoped context, secure reauth, no data/permission leak; preserve authorized work safely. P11 |
| G21 | User cannot sign in and therefore cannot select an affected purchase record for support | M01/M13/M14 | Safe non-record-specific recovery/contact path with identity verification; no forced inaccessible record or disclosure. P11 |
| G22 | Old supplier offer expires during negotiation or policy changes after valid purchase | M04/M05/M08/M09 | Prevent stale binding terms; preserve historical agreed obligation; effective policy only applies as authorized. P05/P07/P10 |
| G23 | Executive initiates anime and merchandise from same successful manga; rights holder denies one | M15/M16/M04/M05/M08 | Separate adaptation/manufacture authority and budgets; denied initiative revised/deferred/closed; authorized one proceeds through department; no invented title revenue. P05/P10/P12 |
| G24 | User uses narrow mobile/keyboard with slow network and bulk operation partially fails | M14 plus actual affected mechanism | Same business task completes accessibly; correct destination loading, retained context, bounded result set, selected scope and item outcomes; retry failed eligible items only. P11/P13 |

## 3. Decisions needed before affected BPO becomes final
No invented commercial choices. P01–P13 remain in ../decisions.md. These questions are design gates, not excuses to stall unrelated work.
| Gate | Specific Puksaan resolution required | Blocked design |
|---|---|---|
| P01/P02 | Actual sellable units and bundle overlap, exact price presentation, what digital purchase promises after rights change, authorized access/remedy | Manga purchase and entitlement |
| P03 | Finished physical books only vs outsourced original printing; if adopted actual external provider workflow | Manga printing acquisition |
| P04 | Plans, paid intervals, renewal/cancel/expiry/grace, price changes, concurrency and approved free access | Subscription billing/access/churn |
| P05 | Rights types, scope, evidence, effective dates, territory, overlapping rights, permitted preview and adaptation/manufacture | Acquisitions/release/access |
| P06 | Agreed compensation components, due trigger, allocation/credits/advance, tax and accounting/recognition policy | Supplier settlement and financial BI |
| P07/P08 | Payment methods, stock reservation/expiration and allocation, actual delivery/return arrangements, base units, stock category non-overlap and valuation | Physical checkout/inventory/fulfillment |
| P09 | Cancellation, dispute, damage, return/replacement, refund eligibility and applicable remedies | After-sales and exception automation |
| P10 | Delegated routine authority, significant/exceptional threshold, material change, staff role/independent review availability and escalation | Approval/commitment/exception process |
| P11 | Verification, roles and privacy, account closure/retention, permission/identity isolation and supplier access scope | Identity, warehouse and evidence access |
| P12 | Fact grain and qualification (view/read/session), distinct measures, time role/timezone, currency, attribution and conformed definitions; historical scope/coverage, refresh/freshness, forecast validation and actual reporting targets | BI definitions and data architecture |
| P13 | Actual provider capabilities, monitoring, backup/restore, recovery targets, ingestion reliability and workload separation | Technical and integration automation |

Recommended approach: first agree P01–P13 business policies and scope with owner; if a decision is not yet possible, explicitly label affected feature conditional and avoid binding implementation assumptions. P12 and operational event capture must be handled early, not after OLTP architecture. P10 independent reviewer gap must be resolved before exceptional financial flow can execute. Detailed legal/commercial/accounting decisions require applicable verification, not assumptions.

## 4. Acceptance and finalization checklist
- Every mechanism has legitimate CBP, actor, necessary information, normal/alternate flow, automation/authority boundary, outcome, evidence and acceptance condition.
- Every role workflow has necessary actions only, no internal supplier operations, no new account types; all mandatory actions trace to actual business responsibility.
- No accidental requirement that every mechanism is a page or every logical stage is a manual step.
- All 538 scenario IDs preserved and primary mapping structurally verified; review semantic routing and secondary dependencies during finalization. G01–G24 cover prioritized cross-mechanism gaps, not exhaustive live validation.
- DW/OLAP and four analytics types are core for all five Admin roles, with scoped supplier analyses; define measures/facts/dimensions/aggregation and evidence before implementation.
- Establish policy decisions, then targeted missing scenarios, refine logical workflows and acceptance criteria; prepare dimensional and transactional architecture, later test actual implementation. Review every eventual UI field/control and design choice separately once actual UI exists.
- No actual production QA, application changes, migration or hosted database provisioning performed. This is a comprehensive planning Puksaan pass, not unconditional final approval.
