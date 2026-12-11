# LOXADA Third — Core Business Process (CBP)
Baseline v0.1 | 2026-12-11 | Enterprise-wide | Reviewed conceptual baseline, not verified production behavior.

## 1. Scope and methodology
CBP = what the business must accomplish. BPO = how to perform it efficiently, correctly and intuitively. Conceptual information requirements may be noted concurrently; physical schema and backend/frontend architecture follow BPO and policy validation. Existing implementation is a reference only: retain, redesign or discard after requirements are established. No automatic inheritance of existing migrations, data, features, UI or business logic. This document supersedes earlier overly broad supplier process maps.

Loxada comprises four independent operating systems, 14 account types, six supplier types, three consumer types. Headquarters governs, departments acquire/manage/distribute, suppliers supply, consumers consume. No advertising or independent-seller marketplace. Supplier internal operations are outside scope. MangaLightNovel sells digital and physical publications; Anime is subscription streaming; Merchandise sells physical goods. Specific commercial terms remain open.

## 2. Roles and core processes
### HQ-EX Executive
Analyze enterprise financial, operational, customer and supplier performance; identify opportunities and risks; establish strategy, policy, budget and delegated authority; initiate investments; assess and authorize significant commitments and exceptional financial resolutions; assign responsible department; monitor execution; compare outcomes with objectives; close or revise decisions. Do not micromanage ordinary orders, routine supplier acquisitions, account support or infrastructure. No separate Owner account or automatic extra permission implied by business ownership.

### HQ-TA Technical Administrator
Maintain technical availability, infrastructure, security, privileged access, integrations, changes/releases, data integrity, backup/recovery and incident response; assess business impact, report risks/cost and coordinate technical remediation with business owners. Technical recovery does not settle business transactions. Technical access confers no commercial authorization. Corrections to business records require accountable authorization and verification.

### Department administrator common operating responsibility (ML-AD, AN-AD, ME-AD)
Four primary human responsibilities: accounts (invite/approve/maintain eligibility/restrict); analytics (interpret performance, decide); supply acquisition (contact, assess, negotiate, procure/commission, obtain authority); content/product management (accept, classify, price, release and maintain offerings). Departments additionally own operational fulfillment, financial obligations, compliance and exceptions. Routine predictable work is automated where policy allows; humans make commercial decisions, perform/verify physical work and resolve exceptions. Physical operations apply to MangaLightNovel and Merchandise. No need to invent separate account types for every duty; sensitive decisions require appropriate separation within authorized staff. Each department coordinates HQ initiatives, budgets, exceptions and reporting.

### ML-AD MangaLightNovel Administrator
Analyze demand and publication performance; establish Author/Publisher relationships; assess original works and rights; negotiate publication agreements and digital licenses; procure finished physical books; receive/verify/accept supplied content or goods; maintain title, edition and installment identity, catalog, offers, prices, release/withdrawal; enforce rights; manage physical inventory/replenishment/disposition; fulfill digital entitlements and physical orders; resolve reader/supplier issues; reconcile payments, costs and supplier obligations; maintain accounts; report to HQ. Outsourced printing of originals is a possible separate acquisition path, not an adopted policy.

### ML-AU Author
Self-register; apply for supplier eligibility; independently create original works outside Loxada; submit new work for consideration; establish ownership evidence; negotiate publication and compensation terms; supply approved work and subsequent authorized installments; correct defects; maintain contractual obligations; review own publication performance where relevant; receive and reconcile compensation. An initial unsolicited work submission is permitted. An ongoing agreement may authorize new chapters without individual orders. No drawing/word-processing suite required.

### ML-PU Publisher
Invitation-based relationship; present existing publications or respond to inquiry; establish rights or lawful physical supply authority; discuss and negotiate specific titles, media, quantity, terms; establish effective agreement/order; supply agreed titles, editions, installments, metadata, content assets or physical books; correct discrepancies; maintain/renew/conclude commitments; review relevant performance and receive compensation. Offering is not fulfillment. Publishing/distribution decisions remain with ML-AD.

### ML-RE Reader
Self-register; discover and evaluate works; acquire digital or physical publication units; obtain authorized reading access or receive physical books; read, continue and organize acquisitions; manage orders; resolve purchase/access/delivery concerns. Purchase promise (access duration and scope) must be clear. Distinguish work, title, format (manga/light novel), installment, edition, medium, commercial offer, entitlement and physical inventory.

### AN-AD Anime Administrator
Analyze audience demand; establish Licensor and Production Contractor relationships; negotiate rights acquisition and commission finished anime; evaluate cost, feasibility and rights; obtain applicable authority; issue orders; receive/inspect/accept completed anime and corrections; maintain rights, catalog, title/season/episode structure, assets and release availability; establish subscription terms; fulfill subscriber access; maintain content service; resolve concerns; reconcile payments, acquisition costs and compensation; maintain accounts; report to HQ. Does NOT manage animation production internally.

### AN-LI Licensor (formerly Licensed Supplier)
Invitation-based relationship; present available anime or respond to request; verify authority to license; negotiate scope (title/season/episode, territory, time, versions, promotional use, restrictions, compensation); establish effective licensing agreement; deliver agreed anime and supporting assets; resolve defects; renew/amend/conclude license; review relevant contractual performance; receive compensation. Does not publish to subscribers directly.

### AN-PC Production Contractor (replaces Middleman)
Invitation-based outsourced provider; receive production request; negotiate price, required finished anime, delivery deadline, acceptance and rights; accept authorized production order; produce externally (black box); submit completed anime and supporting assets; correct rejected deliverables; receive agreed compensation. Loxada has no interest in internal animator assignments, studios, subcontractor management, budgets, daily milestones or project management. Only contractually required deliveries and significant changes matter.

### AN-SU Subscriber
Self-register; discover and evaluate anime; acquire/manage subscription; watch authorized released anime; manage personal viewing; resume/continue viewing; resolve subscription, billing or playback issues. Subscription grants time/plan-limited access, not permanent title ownership. Cancellation of future renewal need not terminate already paid access. Rights, release, media readiness and subscriber eligibility are independent conditions.

### ME-AD Merchandise Administrator
Analyze demand and performance; establish Wholesale/Commission Supplier relationships; source authentic, suitable merchandise; negotiate and authorize procurement and commissions; issue orders; receive, inspect and reconcile quantities and quality; maintain inventory, availability, replenishment and disposition; manage product/variant information, prices, offers and discontinuation; fulfill customer orders (allocate, pick, pack, dispatch, deliver); resolve returns/replacements/refunds; reconcile revenue/cost/payment/settlement; maintain accounts; report to HQ. Loxada is the retailer; suppliers do not sell directly to Buyers.

### ME-WS Wholesale Supplier
Invitation-based relationship; present existing merchandise/specifications/variants or respond to inquiry; quote quantity, costs, lead time and conditions; accept purchase order; deliver agreed physical goods; resolve short, incorrect or defective supply; invoice and receive compensation; conclude remaining obligations. Supplier availability is not Loxada sellable stock.

### ME-CS Commission Supplier
Invitation-based relationship; receive commission request; negotiate requirements, quantities, rights, price, delivery and acceptance; accept authorized order; manufacture/create externally (black box); deliver agreed finished merchandise, images/specifications and applicable supporting assets; correct discrepancies; receive compensation. No internal factory, staffing or task management. Individual Buyer custom commissions are outside baseline.

### ME-BU Buyer
Self-register; discover and evaluate products and variants; select quantity; purchase; manage orders; receive and verify goods; resolve delivery, return, replacement, payment or product concerns. Receipt and financial resolution are distinct. Product use occurs outside Loxada.

## 3. Common supply transaction models
A. Author-initiated: create work -> submit for consideration -> assessment -> agreement -> authorized supply -> acceptance -> commercialization -> settlement.
B. Negotiated existing supply (Publisher, Licensor, Wholesale): offering/inquiry -> negotiation -> agreement or PO -> delivery -> acceptance -> commercialization -> settlement.
C. Commissioned supply (Production Contractor, Commission Supplier): request -> quote/negotiation -> authorized order -> external production -> finished delivery -> acceptance/correction -> commercialization -> settlement.
Offerings are nonbinding; accepted commitments establish rights and obligations; deliveries fulfill specified commitments. No unrestricted formal delivery. Standing agreement may authorize ongoing supply. Settlement may precede, follow or accompany delivery as contracted; diagram order is not universal. Partial delivery and acceptance allowed only where terms permit. Changes to commitments require authorized amendment.

## 4. Enterprise circulation and handoffs
- Demand and performance evidence -> department acquisition plan -> supplier relationship and terms -> required authority -> supply -> acceptance -> commercial availability -> consumer acquisition -> fulfillment -> consumption -> settlement/reconciliation -> performance and improvement.
- Executive BI -> initiative -> responsible department assessment -> required rights and authority -> negotiated acquisition/order -> delivery -> commercialization -> outcome evaluation. Example: successful manga -> anime adaptation request to Anime Admin -> rights clearance with relevant rights holder (Manga Admin provides evidence) -> authorized production order -> contractor delivers completed anime -> Anime Admin accepts/releases -> subscriber views -> Executive evaluates investment. Analogous merchandise initiative. Success in any department may justify opportunities elsewhere; no automatic purchase or transfer of IP rights.
- HQ governs aggregate performance, direction, budgets and exceptional authorizations; each department owns operational records and execution. Tech Admin owns technical recovery, department owns reconciliation of affected commercial operations.
- External parties (payment providers, carriers, printers, rights holders, infrastructure providers) may participate without new Loxada accounts.

## 5. Integrity and completion rules
1. Account lifecycle: self-registration for consumers and Author; invitation for other suppliers; controlled provisioning for staff; appropriate eligibility and verification; restriction/termination does not erase commercial obligations.
2. Rights: distribution, adaptation, manufacture, promotional use, media/version, territory and period are distinct; verify before binding unconditional commitment/distribution; renew/withdraw when required; retain history. Existing digital customer access must follow agreed terms.
3. Acquisition: preserve accepted scope/price/quantity/authority; offering changes never silently modify accepted terms; resolve outstanding quantities and defective deliveries. Acceptance is not automatic publication.
4. Commercialization: valid rights, accepted usable content/stock, accurate metadata, authorized offer and release readiness; announcement does not imply purchasability. No unauthorized playback.
5. Digital fulfillment: confirmed payment and eligible offer -> correct entitlement or subscription -> usable content; payment success alone is incomplete. Prevent unintended duplicate purchase, charge, access or settlement.
6. Physical fulfillment: valid order and inventory commitment -> allocate -> pick/check/pack -> dispatch -> delivery or valid alternative resolution. Inventory reservations and allocations must not overlap; on-hand vs incoming vs available vs unsellable vs dispatched distinct. Supplier receipt -> inspect -> accept/reject -> reconcile. Returns/refunds do not automatically restock; disposition and discontinuation resolve remaining stock and obligations.
7. Financial lifecycle: budget, commitment, actual payment, revenue, costs, payable/settlement and reconciliation distinct. Delegated routine authority, independent review for exceptional cases, Executive authorization as applicable; changed evidence or expired authority requires reassessment. No self-approval. Confirm actual financial outcome. Preserve records.
8. Exceptions: failed/unknown/duplicate payment; missing digital access; failed/delayed/partial delivery; shortage/damage/loss; rights disputes; rejected supply; cancellation/return/refund; settlement discrepancy; technical failure. Owner is relevant department, supported by supplier/provider/Tech Admin/HQ as needed. Closure requires valid business resolution, not merely a status change. Technical restoration alone is insufficient.
9. Lifecycle closure: end accounts, licenses, agreements, purchases, investments, products and incidents only with applicable outstanding obligations, access, stock, money, rights and evidence addressed.
10. BI: analyze performance and decide, then evaluate outcomes. Executive enterprise, Tech Admin technical, dept admins departmental, Authors/Publisher/Licensor own relevant work performance as permitted. Contractors need order/delivery/settlement info, not necessarily full BI. Consumers need personal progress/history, not commercial BI.

## 6. Conceptual information (not tables)
Identity/role/eligibility; department; supplier/customer relationship; works/rights/creator; title/season/episode/chapter/volume/edition; product/variant; assets; offer and commercial terms; proposal/agreement/order/authorization; delivery/acceptance/correction; inventory receipt/movement/reservation/allocation/disposition; purchase/subscription/entitlement; payment/settlement/reconciliation; fulfillment/return/refund; support/incident; consumption events/progress; business objectives, budget, decisions and evidence. Data ownership, retention, normalization, physical schemas and services remain deferred.

## 7. Baseline status
All 14 roles and principal cycles have first-pass mapping and conceptual Puksaan review. Core responsibilities are sufficiently coherent for BPO baseline; not proof of complete production implementation. Open policies in decisions.md must be resolved before affected workflows/schema are finalized. Update CBP explicitly if BPO uncovers genuine missing responsibilities. Do not equate process groups with navigation tabs.

## Digital-channel supplement
See [DBP](DBP.md) for the detailed digitally enabled participation, access, support and evidence lifecycle; account management and digital delivery remain legitimate core responsibilities. Do not interpret the documentation distinction as a new business department or remove core streaming/reading fulfillment. [Documentation map](documentation-map.md) clarifies ownership. Commercial policies in finalization/policies.md remain controlling.
