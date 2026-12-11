# Role-specific information architecture and naming
2026-12-11 | v1.0 candidate routes and labels, not mandatory page count. Source CBP, BPO, puksaan/roles.md, FR, Q01–20 and CMD01–40. Scope and eligibility enforced by backend. Every route has a single primary task; related detail views may use tabs, contextual actions or a drawer only when appropriate. Menu names are proposed and must pass first-click/comprehension tests. Do not render internal route IDs or explanations in ordinary UI.

## 14 role navigation and primary destinations
| Role | Default landing and reason | Primary navigation candidates | Contextual only / not shown |
|---|---|---|---|
| HQ-EX Executive | Decisions: actual approvals requiring attention and initiative outcomes needing review | Decisions, Business Performance, Initiatives, Budgets | Scoped authorization evidence, evaluation detail, analytical drill-through; no consumer account management or supplier order issuance |
| HQ-TA Technical Administrator | System Health: actual affected critical journeys and active incidents | System Health, Incidents, Access & Security, Releases & Backups, Technical Analytics | Recovery action within incident/service, pipeline details; no raw secrets/arbitrary SQL or commercial finance |
| ML-AD Department Administrator | Work Queue: actionable supply reviews, rights/fulfillment exceptions, actual due work | Work Queue, Publications, Suppliers, Orders, Accounts, Analytics | Rights and offers inside publication; print stock/fulfillment within Orders or separate Inventory only if workload supports; settlement in supplier context |
| ML-AU Author | My Works: submissions and actual next action on owned work | My Works, Agreements, Earnings | Eligibility application until approved, correction/upload within work/agreement, scoped performance within work; no drawing/writing editor mandatory |
| ML-PU Publisher | Agreements: incoming requests, accepted obligations and supply due | Requests, Agreements, Payments | Optional offerings if real recurring need; delivery/correction inside agreement, own performance; no public release control |
| ML-RE Reader | Browse: find actual available manga/light novels; resume available from Library | Browse, Library, Orders | Library views Owned, Saved, History; read route immersive; checkout and support contextual; no BI dashboard |
| AN-AD Department Administrator | Work Queue: actual media/rights/contract reviews and exceptions | Work Queue, Anime, Suppliers, Subscriptions, Accounts, Analytics | Season/episode/release within title; plan versions within Subscriptions; no studio management |
| AN-LI Licensor | Agreements: license requests and supply due | Requests, Agreements, Payments | Own offers conditional, scoped usage/settlement inside contract; no individual viewer ranking |
| AN-PC Production Contractor | Orders: actual commissioned finished anime obligations | Requests, Orders, Payments | Quote and completed media submission/correction inside order; no internal staff/project board |
| AN-SU Subscriber | Browse or resume last meaningful viewing via Watchlist/history | Browse, Watchlist, Subscription | Watchlist saved and history views; player immersive, support and renewal context; no commercial cube |
| ME-AD Department Administrator | Work Queue: due receipt/fulfillment/exception tasks | Work Queue, Products, Suppliers, Inventory, Orders, Accounts, Analytics | Receipt and settlements in supplier context; order detail carries shipment/return actions; no independent generic financial dashboard unless evidence |
| ME-WS Wholesale Supplier | Orders: current requests and accepted supply obligations | Requests, Orders, Payments | Optional product offering list only if recurring need; supply/settlement details inside order |
| ME-CS Commission Supplier | Orders: accepted finished-goods commissions | Requests, Orders, Payments | Specs/quote/delivery/correction within order; no factory management |
| ME-BU Buyer | Shop: eligible physical products | Shop, Cart, Orders | Product details, checkout, tracking and aftersales contextual; saved products conditional only if justified; no unrelated dashboard |

Navigation rules: one primary route visible; actual selected navigation and page title correspond; deep-link record detail and meaningful Back action restore source list filter/scroll. On desktop use persistent role-relevant horizontal or sidebar navigation based on number/complexity of destinations. On phone use compact primary navigation (3–5 frequent items where appropriate; staff overflow accessible labeled menu, not arbitrary hiding); access account/profile/support/logout via consistent account control; no duplicate side/top/bottom navigation for same purpose. Notification indicator only real unread/actionable if useful. Cross-account switch conditional supported and secure; role switching only verified grants, not new role choice. Role home should not contain all other pages. Login/register/invite routes separate and centered on current task; invitation role fixed, create account wording unified, show/hide password accessible, password manager/paste allowed, no fake verification. Anonymous consumer discovery only authorized public catalog. No unrelated staff links on consumer shell.

## Controlled naming dictionary
| Internal / confusing label | Preferred UI wording | Reason / boundary |
|---|---|---|
| HQ / superadmin | Headquarters | business identity; show role Executive or Technical Administrator as appropriate |
| Manga / Ink | MangaLightNovel | actual department name; Manga / Light Novel content filter |
| Prime Producer / Middleman | Production Contractor | actual supplier delivers completed anime; not intermediary or studio |
| Licensed | Licensor | supplier grants actual license; distinguish Licensed content state |
| Wholesale / Commission as generic account | Wholesale Supplier / Commission Supplier | identifies relationship and actual role |
| Create reader/author/etc account | Create account | consistent verb; selected role only if allowed |
| Hollow account | Invitation / Invitation pending | recipient not yet activated account |
| Collection | remove; actual category or Saved when applicable | no invented entity |
| Story | Content type (Manga / Light Novel) | clear actual distinction; Format/Medium separate only where business data meaning distinct |
| From ₱X | exact eligible price, or choose edition/variant to see price | price not vague or mismatched |
| Proposed | Draft proposal / Awaiting response / Quotation requested | exact lifecycle, not generic state |
| Offer | Price and availability for consumers; Offer for commercial staff where useful | exact purchasable scope |
| Entitlement | Owned / Read / Access expires [date] | actual reading promise, not internal implementation |
| Asset | Cover, Chapter pages, Episode video, Product image | name actual thing |
| Supply submission | Submit chapter / Send files / Record delivery | exact actor/action, no generic upload flow |
| Accept | Accept quotation / Accept delivery / Approve release | clear consequence; never conflate |
| PO / commitment | Purchase order / Agreement / License agreement | real contract type; expand jargon as appropriate |
| Fulfillment | Orders / Prepare shipment / Delivery | familiar task; staff may use Fulfillment if tested |
| Reservation / allocation | Reserved for checkout / Allocated to paid orders | distinguish staff stock states, consumer see availability/pending payment |
| Payment success | Payment confirmed | actual verified outcome; pending and unknown not failure |
| Cancel / refund | Cancel order / Request refund / Refund pending / Refunded | actual scope and independent outcome |
| Net sales / cash / revenue | Fulfilled net sales / Cash collected / Earned subscription revenue | precise analytical definition; no vague Revenue |
| Cube | Explore data (OLAP) | familiar task plus course term for admins; not lecture copy |
| Dimension / measure | Group by / Measure | use business names and familiar analytical terms |
| Drill-down / roll-up | Show more detail / Show less detail (drill-down/roll-up) | actual hierarchy action, accessible label |
| KPI target | Target / Actual / Difference | only configured actual target |
| Error 500 / constraint failed | Could not complete [action]. Retry when safe / Check payment status | concise actual state, no stack/provider internals |
| Demo / test / sample / notes | omit ordinary UI | U01; truthful academic provenance separate, actual legal/actionable notices retained |
| Generic "Manage", "View", "Open" alone | Manage accounts / View order / Open agreement | meaningful destination; no label-only mystery |

Naming rules: noun for destination, specific verb + object for consequential action, concise status describing actual business condition. Use same term for same concept across shell/detail/filter, not forced synonyms. Distinguish planned release date vs actual release, title/episode vs plan availability, rights vs payment, digital/print. Avoid generic labels and redundant explanatory subtitles. Do not shorten essential financial/legal meaning. Screen reader names align visible text. Use contextual help only when necessary to decide or prevent error; no developer commentary. Use exact currency/date and units; Philippine locale and time per policy, date/time roles clear. Validate terminology by first-click test with realistic tasks across each role (find unpaid order, locate received goods, renew plan, inspect license expiry, compare sales), ask participants what they expect before click, log wrong destination or confusion and revise.
