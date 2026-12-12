# LOXADA Third — Decisions and open policies
2026-12-11 | Planning baseline.

## Established direction (user-confirmed or longstanding project requirements)
- 2026-12-11: user confirmed subject is Data Warehousing/BI; OLAP cubes and analytics are especially important. Treat DW, multidimensional OLAP and four analytics types as first-class business requirements for legitimate analytical roles. See [BI consolidation](consolidation/BI.md). Physical warehouse/operational topology and metric policies remain open.
- Fully map CBP first; BPO based on CBP; conceptual information requirements may emerge in parallel, physical schema after business validation. Plan first, assess what existing implementation deserves reuse later. No blind carryover.
- Four systems and 14 account types. Headquarters Executive and Technical Administrator; MangaLightNovel Admin/Author/Publisher/Reader; Anime Admin/Licensor/Production Contractor/Subscriber; Merchandise Admin/Wholesale Supplier/Commission Supplier/Buyer.
- Anime production contractor receives order and supplies completed anime; internal production is abstracted. Executive may initiate anime adaptation based on MangaLightNovel success; Anime Admin executes acquisition. Same abstraction proposed and adopted as planning baseline for Commission Supplier.
- Suppliers supply structured content/product information and actual deliverables. Formal delivery should be transactional (Google Classroom analogy); Author initial submission and nonbinding supplier offerings are exceptions; standing agreements can authorize ongoing deliveries. Supplier does not directly publish to consumers.
- Dept Admin primary human responsibilities: manage accounts, analytics, procurement, content/products. Automate routine processes; physical work and exception responsibilities remain where necessary. Avoid new roles without justified need.
- No ads, demo labels, gratuitous collections, or unrelated features. Responsive and context-preserving interactions. Actual destination-matching skeletons. What–Why Puksaan questions every individual element and design choice.
- Production main remains untouched during Third planning. Third starts from cleaned starter, not existing operational code. No schema design/migration application or production data changes yet.

## Proposed decisions from review (validate before affected implementation)
- Digital and physical publication sales, subscription streaming, physical retail; distinguish rights/offer/order/delivery/acceptance and financial outcomes.
- Existing 14 roles retained; sensitive authority separation within roles rather than additional account types. Physical operations and exception management are supporting admin responsibilities. External parties do not automatically require accounts.
- Outsourced printing of original physical publications only if adopted and authorized.
- Cross-department opportunity/rights clearance before binding commitments; responsible executing department owns transaction, source department supplies evidence, HQ governs.
- Routine financial authority and exceptional independent assessment; no self-approval; exact thresholds and staff assignment remain open.
- BI scope limited to genuine decisions; supplier own-work/contract analysis where permitted; consumer personal progress/history only.

## Historical policy register (resolved at logical design level in v1.0; see below)
| ID | Policy | Decision needed |
|---|---|---|
| P01 | Digital purchase granularity | Chapter, volume, title, bundle or permitted combinations; pricing |
| P02 | Digital entitlement | Permanent contractual, time-limited or agreement-dependent access; expiry treatment |
| P03 | Physical original publications | Outsourced printing or finished-book procurement only |
| P04 | Subscription model | Plan count, price, billing period, benefits, renewal, grace, changes, concurrency and free access |
| P05 | Rights and territories | Target markets, classifications, permitted content, distribution/adaptation/manufacturing scope |
| P06 | Supplier compensation | Fixed, royalty, share, milestone/advance or negotiated combinations; tax/accounting treatment |
| P07 | Physical retail | In-stock only/preorders, payment methods (online/COD), delivery coverage, split shipment, fulfillment provider |
| P08 | Inventory | Reservation timing, valuation, replenishment policy, disposition |
| P09 | After-sales | Eligibility, timing, cancellations, returns, refunds, replacements and warranty; applicable obligations |
| P10 | Governance | Budget, delegated authority, approval thresholds, independent reviewer availability |
| P11 | Identity/privacy | Verification, access restrictions, retention/deletion, appropriate record preservation |
| P12 | BI | Qualifying events (views, reads, revenue), dimensions, attribution, timezone, retention and measurement targets |
| P13 | Operations | Backup/recovery objectives, provider capabilities, security and service continuity |

No invented numeric thresholds, supplier rates, prices or contractual terms. Resolve before implementing affected processes, not necessarily before unrelated planning.

## Puksaan v0.4 refinements (proposed until finalization)
See [review](puksaan/README.md) and [policy gates](puksaan/gaps.md). Supplier catalogs and advanced convenience features are conditional, standing authorization replaces redundant approval, accepted information is reused, and distinct facts/obligations are preserved. All five Admin roles require genuine OLAP and four analytics types, with scoped supplier measures. P10 must establish independent reviewer availability/escalation; P12 must establish qualifying engagement events, grain/aggregation, historical scope, dimensions, coverage, reconciliation, forecast evaluation and metric ownership. No open commercial policies silently adopted.

## Policy resolution v1.0 — 2026-12-11
The earlier open policy register is historical. All P01–P13 now have logical design defaults or explicit initial-release deferrals in [finalized policies](finalization/policies.md). Actual configurable values, contract/rights, customer terms, privacy/accounting/provider verification and independent reviewer staffing remain launch gates; no actual subscription price selected. [Customer OLAP and analytical contract](finalization/analytics-contract.md) specifies top/bottom ranking with customer scope, measure, period, ties, authorized lookup and no public or supplier customer leaderboard. Do not interpret policy defaults as deployed configuration or verified legal compliance.

## 2026-12-12 — Merchandise-first priority and bounded advance-return clause
Owner prioritizes finishing Merchandise before independent HQ work; necessary HQ authority/warehouse dependencies remain in scope, IX02–IX06 still required. Implementation decision under P06/P10: optional expressly negotiated clause to return full unused confirmed advance after accepted supply, payables and concerns are reconciled. Exact accepted clause included in authority; no universal rate or entitlement, no early termination or material adjustment bypass, no real transfer or automatic budget release. See [evidence checkpoint](implementation/supplier-advance-recovery.md). Other departments remain held.

## 2026-12-12 — Parallel department implementation ownership
Owner directs this session to finish Merchandise then Headquarters; Anime belongs to another session, MangaLightNovel may be assigned to another. Supersedes earlier sequential hold as applied to other sessions, not acceptance/security requirements. This session avoids changes in Anime/MangaLightNovel; no inferred completion or ownership of their work. Coordinate shared HQ contract changes and preserve existing peer scope. Merchandise-local mixed inspection implements actual accepted/quarantined/returned quantities; no new commercial policy. [Checkpoint](implementation/mixed-supplier-inspection.md).

## 2026-12-12 — Bounded positive stock count correction
P08/FR-PH03: verified recovered units can reconcile a current surplus only against a specific prior reconciled count loss of the same SKU and exact remaining original quantity/cost; administrator records actual condition and provenance, preserving original loss. No arbitrary stock gain or financial adjustment; surplus without sufficient single-source evidence remains held. [Checkpoint](implementation/count-loss-recovery.md).

## 2026-12-12 — Bounded mutually agreed termination
Initial supported P10/FR-28 path cancels remaining accepted-unit supply only with mutual exact acceptance and HQ authorization, no advance/credit/fixed fee/additional compensation; original earned obligations and history survive. Changed scope yields stale decision; no unilateral right implied. Retain original gross budget exposure conservatively until exact authorized exposure-adjustment and terminal reconciliation are implemented. Other contract changes remain open. [Evidence](implementation/supplier-termination.md).

## 2026-12-12 — Exact terminated commitment exposure release
Supersedes previous conservative exposure retention only for verified bounded Merchandise termination. Separate immutable release evidence; original hold unchanged; surviving gross remains consumed; manual and standing reservation share locked net exposure. No release on approval, timeout, stale/declined or uncertain outcome. No new financial effect or commercial term. [Evidence](implementation/termination-exposure-reconciliation.md).

## 2026-12-12 — Linked replacement agreement
Initial prospective amendment path is a separately negotiated and authorized replacement after effective bounded termination, same supplier/SKU, explicit predecessor lineage and reconciled original exposure before new authority. No atomic in-place amendment or guarantee of replacement; original termination and earned obligations survive. No automatic standing authority, one active replacement authorization per predecessor. [Evidence](implementation/linked-supplier-replacement.md).

## 2026-12-12 — Reviewed merchandise variant readiness
FR-ME05/06, FR-16/17 and DA10: require current reviewed specs; explicit sized variant requires actual reviewed measurements before offering. Incomplete correction holds future sales without altering historic obligations. Size comparison uses exact reviewed records, no invented values. Guest browsing remains gated by approved classroom boundary; do not grant anonymous fictional commerce access. [Checkpoint](implementation/catalog-readiness.md).


## 2026-12-12 — Anime bounded termination and distinct completion
Under owner core-first directive and FR-28/P06/P10, initial Anime termination path is mutual exact remaining unaccepted episode scope for per-accepted-episode, each-accepted, zero-advance agreement with no pending delivery/open supplier concern, requiring current signed HQ decision. Existing accepted rights and earned obligations survive, original gross retained until separately verified HQ exposure release. Supply/financial completion is distinct from formal closure after recorded rights windows expire; normal per-line advance is fully allocated within negotiated gross, no universal return right inferred. General amendments/advance-bearing termination/adjustments remain open. See [checkpoint](implementation/anime-contract-lifecycle.md).

## 2026-12-12 — Replenishment decision linkage
P08/P10/P12, FR-PH06, I24/L30: accepted nonbinding recommendation links current quote for matching quantity, otherwise requests a revision through existing negotiation on the same supply inquiry; no duplicate purchasing request, no automatic commitment or budget hold. Original evidence, rationale and selected alternative retained. Signed budget headroom remains indicative until actual authorization. [Checkpoint](implementation/replenishment-decision-circulation.md).
