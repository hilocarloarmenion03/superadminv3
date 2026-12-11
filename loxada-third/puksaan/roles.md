# What–Why Puksaan — all 14 account types
2026-12-11 | v0.4 review draft | Apply mechanisms.md, BI-review.md, ../CBP.md and ../decisions.md.
This is the review of proposed business workflows and interaction requirements, not an audit of built screens. Retain the 14 roles. No new account type, page count, menu or permission implementation is implied. For each role, only show actions and information supporting its legitimate responsibilities. Data evidence listed below is conceptual, not a physical schema.

## Headquarters
### HQ-EX Executive — govern, decide, evaluate
| Proposed activity | Verdict and why | Revised optimized requirement / test |
|---|---|---|
| Enterprise BI | Retain: identify trends, compare departments and investigate business problems | Actual OLAP measure/dimension/time selection, four analytics types, consistent metrics and source freshness; drill across only compatible facts. Open one analytical question at a time, not mandatory cards for every department. |
| Separate dashboard for every decision type | Merge: same analytical and governance context | Begin with business question or decision requiring action; saved report/selection conditional on recurring need. Do not force every report through a dashboard builder. |
| Investment opportunity from BI | Retain: connect insight to business development | Record finding, source entity, objective, assigned department, baseline and evaluation horizon; reuse evidence. Executive issues initiative, not supplier order. |
| Authorization | Revise: bind only required decisions | Review budget/exposure, scope, evidence, approved version and conflicts. Routine delegated commitments proceed without HQ action; approval is not payment or order issuance. |
| Track execution | Revise: monitor outcome, not micromanage | Show actual meaningful milestones (authorized order, delivery, release, financial outcome); no internal studio/factory tracking or universal project-management system. |
| Compare results | Retain: complete decision cycle | Compare actual vs expected by comparable period and metric version; distinguish incomplete/estimated results; explicit revise/defer/close. |
| Manage all user accounts and ordinary customer orders | Reject: wrong responsibility | Only authorized governance and relevant staff/account aggregates; delegate operational work. |
Data evidence: decision/initiative version, owner/department, authorized scope, budget and commitment lineage, source report cutoff, baseline/forecast, actual outcome. Test: high-performing manga -> initiative -> independent rights/feasibility -> authorized Anime order -> accepted anime -> release/viewing -> evaluation. No direct supplier order from Executive.

### HQ-TA Technical Administrator — technical continuity
| Proposed activity | Verdict and why | Revised optimized requirement / test |
|---|---|---|
| Four-system health | Retain: business-critical availability | Consolidate actual journey health and service state; unknown vs healthy vs maintenance. Show affected component and action, not giant wall of logs or generic uptime. |
| Technical BI | Retain: capacity, security and recovery decisions | OLAP across system/service/environment/time/release/incident; four analytical types, accurate rates/percentiles and adequate history; technical scope only. |
| Incident and integration work | Merge: common failure resolution | Group symptoms under actionable incident, identify affected business references with minimum necessary data; diagnose, remediate, verify. Keep technical recovery and department reconciliation separate. |
| Deployment/backups/restore | Retain, conditional provider integration | Authorized environment-aware deployment or rollback, isolated restore checks, scope and result evidence; no duplicate provider console purely for display. |
| Access/security | Revise: technical permissions not commercial control | Scoped least privilege, revocation, credential rotation, audit; never show raw secrets or bypass business approvals. Staff provisioning separation to be settled in P10/P11. |
| Manual correction of commercial records | Reject: violates accountability | Work with department to reconcile actual external state; authorized correction, trace and no arbitrary DB edits. |
Data evidence: service probe/request metrics, incident and release lifecycle, recovery actions, environment and affected references. Test: payment service outage -> controlled recovery -> no duplicate transaction; department verifies remaining obligations.

## Common department administrator model (ML-AD, AN-AD, ME-AD)
Four principal human responsibilities remain: accounts; BI/decisions; acquisition; content/products. Physical operations and exceptions support those duties. Do not require separate modules for every financial or technical substep.
| Proposed activity | Verdict and why | Revised optimized requirement / test |
|---|---|---|
| Account lists, invite, approval | Retain scoped actions | Self-register consumers automatically; Author eligibility review separate from publication approval; invite other suppliers. Show required work, relevant status, safe search; no review of each consumer sign-up. |
| Analytics | Retain and strengthen | Full role-relevant OLAP and four analytics types; select measures/dimensions/time, meaningful export and evidence-linked decision. No public counts or invented forecasts. |
| Supplier catalog + communication + quote + order | Merge/contextualize | One relevant commercial transaction context; direct request or selected offerings; structured agreed scope, current terms, authority; no mandatory supplier catalog or repeated copy. |
| Supply review and catalog | Merge where justified | Accepted source metadata prepopulates catalog, Admin adds commercial information and authorized edits. No separate manual re-entry workflow; acceptance vs release remains distinct. |
| Payment and fulfillment | Automate | Verified payment activates eligible digital access; physical only actual receive/inspect/pick/pack/dispatch; system calculates and updates. No manually confirm every digital sale or recalculated quantity. |
| Financial reconciliation | Retain only necessary operations | Calculations from accepted terms/evidence, independent exceptional assessment and appropriate authority; no full accounting ERP. |
| Exceptions and notifications | Merge by actionable responsibility | Context-linked correction, support or dispute; group root cause and retain individual obligations. No standalone generic approval inbox for everything; route only actual decisions. |
| Bulk work and search | Conditional by volume | Scoped search/filters and validated batch operations, preview affected lines, item results; no mass approval bypass, no mandatory import for one item. |

### ML-AD MangaLightNovel Administrator
Retain distinct acquisition modes (original work, licensed digital publication, physical finished books). Outsourced printing only if P03 adopted. Why: rights and physical procurement different obligations. Reject same generic product form for manga/LN and unnecessary manual re-entry. Review manga pages/sequence and LN actual text presentation, accepted source and rights evidence. Offer medium/edition/unit and exact price; work identity not duplicated solely for medium. Digital entitlement automatic from verified acquisition; physical goods real stock/edition/order. Automatic eligible release and expiry; preserve existing promises. BI: sales/readership, acquisition and supplier performance, physical inventory/fulfillment and relevant financial measures. Test distinct manga/LN filters, multiple editions, same work offered by different suppliers, accepted metadata carries forward, paid correct unit actually reads, physical order correct edition, authorized rights withdrawal.

### AN-AD Anime Administrator
Retain licensing and commissioned finished anime as separate acquisition modes, same commercial mechanisms. Reject internal studio/project management, separate production dashboards for non-existent work. Review actual title/season/episode media, tracks, quality, thumbnail and readiness; automation verifies technical format, not editorial acceptance. Schedule and release only if authorized, actual asset ready and rights effective. Distinguish series completion from Loxada availability; subscription automatic verified activation, effective plan/renewal rules. Rights overlap does not imply automatic loss of access. BI: views/watch time/unique viewers/completion, subscription/cohort/renewal, licensing effectiveness and cost, delivery acceptance. No direct title revenue unless genuine transaction supports it; estimated allocation labeled. Test title November views -> investigate -> authorized license renewal or acquisition; paid subscriber playback; expired license with replacement coverage; failed episode correction only.

### ME-AD Merchandise Administrator
Retain two supply paths: wholesale existing goods and commissioned finished goods. Reject open marketplace/independent seller payout model and internal production. Reuse supplier product/variant metadata and accepted specs; verify physical quantity/condition and unit conversion. Show stock only as needed for operational decisions; no public total stock. Actual stock, reservations, allocations, incoming, quarantine and disposition are distinct. Automated inventory arithmetic, order payment and tracking where integrated; human verifies physical action. Batch picking/labels/barcodes conditional real volume/provider; location only actual storage arrangement. BI: SKU/product/variant sales, stock snapshots and movements, sell-through, margin, lead time and supplier/fulfillment performance. Test final unit concurrency, actual acceptance, partial order/shipment/return, no stock from photographs/refund/credit, historical offer prices preserved.

## Suppliers
### ML-AU Author
| Proposed activity | Verdict / purpose | Revision |
|---|---|---|
| Register/apply | Retain: author eligibility | One account, private preparation while pending if policy permits, no automatic commercial rights. |
| Create work | Retain only publication submission | Title, creator/rights, format, cover, actual chapters/volumes/assets. No in-app drawing/novel writing suite; drafts/imports for supplier input, not external creative production. |
| Initial submission | Retain: Author initiates | Work for consideration without prior order; assessment not approval/purchase. |
| Further supply | Revise: standing agreement | Choose authorized work, reuse title/metadata, add actual installment; no repetitive order for each chapter or same cover/synopsis entry. |
| Review/correction | Merge with affected submission | Specific feedback, target only affected page/text/metadata; preview proper reading format and retain valid accepted versions. |
| Own BI and compensation | Retain: commercial decisions | Own authorized works only, sales/readership and relevant period/edition drill, settlement per actual agreement. No unrelated user identities, mandatory full enterprise dashboard or arbitrary royalties. |
Test: Author applies, submits original, signs applicable agreement, supplies chapter without new order if covered, corrects one affected file, sees real scoped performance and financial result.

### ML-PU Publisher
Retain invitation/relationship, direct discussion or optional offering, selected work/edition proposal, agreement/PO, supply, correction and compensation. Reject mandatory full publisher catalog, automatic public publishing, duplicate title re-entry and arbitrary upload without commercial context. Support both digital assets and finished books where agreed; actual delivery lines and metadata reuse. Multi-title proposal and batch input conditional volume; no generic listing to consumers. BI: own authorized supplied publications and period-specific performance/settlement, delivery/acceptance and renewal; no other publishers' data. Test selected subset of proposed titles; versioned terms; agreed title/volume submission; missing volume corrected; payment reconciles and catalog only after Admin acceptance/release.

### AN-LI Licensor
Retain invitation, optional anime offerings or direct inquiry, scoped licensing terms, actual authorized title/episode/media delivery and corrections; compensation and renewal. Reject redundant catalog prerequisites or blanket permission inherited from title. Media assets mapped to precise title/season/episode/version, track and rights scope; resumable batch uploads if supported; transfer/processing/acceptance distinguish where useful. BI: own contract-permitted usage, time/title/episode analytics, delivery and financial settlement; no subscriber identifiers unless explicitly justified and lawful. Test partial media/track correction, correct numbered installment, competing rights and November usage under permitted scope.

### AN-PC Production Contractor
Retain only receive production request, respond/quote, accept authorized order, externally produce, deliver completed anime, correct rejected deliverable, receive compensation. Reject generic seller catalog, studio management, internal project/staff/milestones/tasks/subcontractor tools and unnecessary performance dashboards. Optional contractually required deliverable evidence (e.g. source files) only if agreed; no universal intermediate milestone. Order context provides source reference, accepted version, agreed scope/deadline/compensation, delivery/acceptance result. Own order/settlement history and scoped contractual measures are enough unless additional legitimate analytical decision proven. Test order -> completed anime delivery within order -> accepted or targeted correction -> settlement. No action needed to document external internal production.

### ME-WS Wholesale Supplier
Retain invitation, existing product/variant offering or inquiry, quotation, authorized PO, actual dispatch information and supply, discrepancy resolution and settlement. Reject internal warehouse management or mandatory catalog of entire supplier business; known offered availability not Loxada stock. Enter ordered unit/case conversion, exact agreed variants and actual shipped qty; partial delivery and substitution only permitted scope. BI: own commitments/delivery/acceptance and payment balances, relevant trends; no unrelated buyer identities. Test supplier ships 70 of 100, Admin verifies receipt, outstanding 30 retained; credit/replacement does not invent stock or duplicate payable.

### ME-CS Commission Supplier
Retain receive commission request, negotiate specifications/qty/price/deadline, accept authorized order, externally produce, deliver finished goods and relevant metadata/photos, correct and settle. Reject factory/staff/task management, mandatory samples or detailed progress tracking. Samples only when required by agreement; do not confuse reference images with actual receipt. Reuse authorized specifications for repeat commission, revalidate rights/terms. Own delivery/settlement analytics only as justified. Test complete product delivery -> actual quantity/quality inspection -> eligible stock/catalog -> payable; no stock from image uploads.

## Consumers
### ML-RE Reader
| Proposed interaction | Verdict / why | Revised requirement |
|---|---|---|
| Browse/search/filter | Retain: find work | Search title/alias/creator and synopsis only if data supports it; compact format beside story/genre and medium where useful. Auto-combined filters, no forced All genres choice, no result counts just for decoration; exact current offer and covers. |
| Title/edition details | Retain: evaluate purchase | Same work, distinct formats/editions/medium/units; synopsis, relevant authorized preview and exact price. Avoid unexplained 'from', demo labels or duplicated works. |
| Checkout | Revise: shortest valid purchase | Direct unit purchase for digital where useful, physical cart when needed; owned state, exact terms, confirmed payment, recover pending purchase. Bundle overlap depends P01/P02. |
| Library and wishlist | Merge navigation, retain semantics | Personal acquired and saved items available in related views, not unrelated blocks below; ownership/access never confused with wishlist. Search/filter acquired units and continue from correct version. |
| Manga/LN reader | Retain distinct consumption needs | Manga page/fit/zoom/direction, LN text size/spacing/contrast; direct chapter jump, resume/next, accessible controls and semantic progress. Only show applicable controls. |
| Order/concern | Retain in context | Actual own physical order tracking/receipt and affected order/unit support; no generic issue form requiring retyping known info. |
| Consumer BI | Reject full commercial analytics | Own history/progress and acquisition records satisfy personal use. |
Test: filters match the same actual offer; interrupted checkout or reading resumes; purchase unlocks correct unit; library shows ownership separately from save.

### AN-SU Subscriber
Retain discover via accurate title/alias, relevant genre/format/status/language filters, actual covers and thumbnails, episode navigation, authorized preview, subscription terms and billing, real playback, continue watching, watchlist/history and contextual support. Merge views by intent, not one long scroll of unrelated panels. Primary action changes by entitlement, availability and progress; no renewal button for rights failure, no fictional coming-soon or proposed labels. Episode jump and next/resume/restart, track/quality controls only actual support, responsive orientation, accessible controls. Autoplay user choice; skip segments only verified; offline download not assumed. Saved progress != historical views, explicit rewatch/dismiss allowed. No full commercial BI. Test paid playback, cross-device progress, seeking/completion, unavailable episode reason, correct plan interval and cancellation semantics.

### ME-BU Buyer
Retain relevant search/category/franchise/price/variant/availability filters, actual product images/specifications/size chart when relevant, exact eligible variant selection, cart/checkout, own order history/tracking, contextual after-sales. Reject generic collection navigation, public total products or stock, fictional concept previews, misleading discount or from-price. Same SKU satisfies selected price/size/stock filters. Compare products, selective cart checkout, undo removal, saved address and reorder conditional on real convenience and policies, no mandatory extra steps. Payment and shipment actual statuses; preserve valid cart on failure, revalidate current offer, no unintended duplicate. No commercial BI. Test multi-variant order, final unit race, changed address/price, physical fulfillment and affected item return.

## Cross-role action and terminology Puksaan
- Use direct actions that describe actual business outcome: propose, request, accept terms, submit delivery, inspect, accept supply, release, purchase, subscribe, dispatch, resolve. Avoid vague "manage", "process" or "from" as contextless UI labels.
- Distinct business states where needed: draft/proposed vs binding; received vs accepted; accepted vs released; paid vs fulfilled; shipped vs delivered; authorized refund vs confirmed refund; source feed missing vs zero. Show state only where it informs next action or history, not every internal status in every view.
- Do not duplicate the same data in supplier, Admin, HQ and consumer flows; reference scoped authoritative record and preserve accepted versions.
- No additional mandatory approvals merely because roles overlap. Exact permission matrix and staffing requirements P10/P11 remain open; cannot guarantee independent review with a single staff member.
- Preserve business boundaries when integrating all four systems. HQ governs/reporting/initiatives, department operational authority, supplier actual supply, consumer acquisition and consumption.
