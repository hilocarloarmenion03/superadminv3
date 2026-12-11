# Frontend acceptance and What–Why Puksaan
2026-12-11 | Design-level acceptance specification; no UI, browser QA, field performance or user tests executed. All 730 prior scenarios, 24 composite gates and 20 analytical fixtures remain regression inputs. Backend BV01–12, physical PV01–15, academic AC01–11 remain applicable. Frontend can represent/enforce interaction rules but is not authority for financial, stock, access or analytical invariants.

## Requirement crosswalk (family-level, not proof of semantic completeness)
| Requirement family | Frontend realization | Backend contract |
|---|---|---|
| FR-01–10 | FE01/07/08/09/16/18, UX11/12; registration, login/recovery, invite, eligibility, scoped account/privilege/privacy actions | Q02/Q18, CMD01–07 |
| FR-11 | FE03/04/05, UX01; catalog and staff scope, actual filters and search | Q01 |
| FR-12–15 | FE05–10/15, UX03/04; actual supplier agreement, delivery and review | Q03–04, CMD09–13 |
| FR-16–18 | FE04/06–08/10/17, actual catalog version, rights/release and price/plan configuration | Q05, CMD14–16 |
| FR-19–20 | FE07–09/13, UX05/06; accepted quote, recoverable order/payment | Q06–09, CMD17–23 |
| FR-21–24 | FE06/08/09/15/16, UX09/12; actual settlement, support, independent remedy and notification | Q12–14/Q18, CMD30–31/40 |
| FR-25–28 | FE01/05–09/13/15/16; draft, scope, audit, actual actionable queue, agreement closure | Q03/Q13/Q18, CMD07–10/40 |
| FR-HQ01–04 | RUX01, FE14/15; enterprise insight and initiative/authorization/evaluation | Q14/Q16–17 |
| FR-HQ05–08 | RUX02, FE05/09/14/15; actual technical health/incident/security/recovery | Q15/Q16–17 |
| FR-ML01–05 | RUX03–05; publication acquisition, original work, publisher, own finance | Q03–05/Q12 |
| FR-ML06–10 | RUX06; browse, digital/physical acquisition, reader/library/support | Q01/Q06–08 |
| FR-AN01–06 | RUX07–09; license/commission, actual media review/release and own finance | Q03–05/Q12 |
| FR-AN07–10 | RUX10; discovery/plan/playback/continuity | Q01/Q09–10 |
| FR-ME01–05 | RUX11–13; procurement, goods, supplier payments and catalog | Q03–05/Q11–12 |
| FR-ME06–08 | RUX14; discovery, checkout and aftersales | Q01/Q06–07 |
| FR-PH01–06 | UX08/09, RUX03/11/14; receipt/reservation actual status, stock, shipments, returns, replenishment | Q06–07/Q11–14 |
| FR-BI01–04 | actual warehouse results and scoped quality/coverage technical views; no UI-generated facts | Q15–17/Q20, CMD38 |
| FR-BI05–10 | FE14, OLAP model/measure/group/filter, drill/roll/pivot/rank | Q16/AQ01–06 |
| FR-BI11–19 | role-specific analytical models and scoped personal history/actual metrics | CU01–11/Q16, AQ07–10 |
| FR-BI20–24 | meaningful reports, four types, configured scorecards, forecasts, recommendations, export/corrections | Q17/CMD38–39 |
| NFR-01–04 | current scope guard and cache invalidation, accessible secure auth, minimum DTO, no client secrets | API authorization, actual DB enforcement and security tests |
| NFR-05–11 | exact version/key, safe pending/unknown, no optimistic commercial outcome, authoritative BI and coverage | TX01–18, AQ01–10; backend/DB test mandatory |
| NFR-12–16 | partial navigation, measurable readiness, bounded payload/cache, recoverable status and operational feedback | performance.md, runtime; actual workload/recovery tests |
| NFR-17–18 | WCAG 2.2 AA candidate, responsive component and task efficiency | application.md and role journeys; user/browser tests |
| NFR-19–24 | versioned typed DTO and configuration, adapter status, isolated data, source coverage, evidence, test gates | backend/physical/academic gates and U01/AD01–16 |

## Frontend test register
| ID | Test / pass condition |
|---|---|
| FV01 | Role shell and permissions: all 14 actual logins, correct primary destinations and action scope, direct route/API denial, account switch clears caches/inflight/private data, no old account flash |
| FV02 | Naming/IA: representative users find intended task, predict labels before click, record first-click success, confusion and recovery; revise failing terms; no internal/developer labels |
| FV03 | Navigation: internal transitions preserve shell, back/forward/deep links and filters/scroll, no routine full reload, no duplicate/unrelated workspace content |
| FV04 | Loading: screenshot matching destination skeleton vs ready across role/routes/mobile/desktop; no invented component, major jump, fake content or infinite loader; actual failure/empty distinction |
| FV05 | Actual speed: production build, cold/warm meaningful route readiness, p75 Web Vitals and custom timing, bundle/network traces, device/network profiles; compare proposed performance budgets, disclose misses |
| FV06 | Search/filter: actual backend results PC/mobile, auto-fire facet/typing, OR/AND and same eligible variant, no stale response overwrite, applied chips/reset/back, pagination, empty/failure/retry |
| FV07 | Forms: required fields only, no repeated entry, accessible labels/autofill/focus/errors, draft persistence and revision conflict; exact commitment confirmation |
| FV08 | Transaction UI: duplicate click/network loss/redirect, stable operation key and actual status, changed price re-consent and quantity preservation; paid/fulfilled/approved never optimistic |
| FV09 | Supplier/admin flow: all supplier paths, exact proposal/version, actual receipt/upload, accepted metadata reused, targeted correction, authority and settlement; only relevant next actions |
| FV10 | Consumer digital: actual eligible purchase/activation and usable media, owned/saved/history, resume/reset, actual tracks/next unit, revoked/expired/unavailable and interrupted playback, no fabricated views |
| FV11 | Physical: actual SKU variant/stock, cart, reservation/payment, pick/dispatch/delivery, return/refund independently represented; race outcomes clear, actual order visible to appropriate parties |
| FV12 | HQ: initiative/authority and technical incident/recovery/evaluation; correct role limits, changed evidence, separate actual business reconciliation |
| FV13 | BI: all five Admin scopes and four analytics types, actual slice/dice/drill/roll/pivot/rank, ties, coverage, correct SQL totals, authorized drill/export, no unsupported combinations/fake KPIs; AC06–09 |
| FV14 | Responsive: narrow/mobile/desktop/landscape/zoom, min/max card dimensions, no hidden required controls or whole-page horizontal overflow, appropriate table region |
| FV15 | Accessibility: keyboard, focus, screen reader, contrast, target size, reflow, reduced motion, accessible authentication, actual media captions and data table alternatives; no claim until WCAG review |
| FV16 | Authenticity: U01/AD01–16, actual correct images/media, linked source records, no demo/placeholder/academic notes in ordinary screens, actual actionable terms/errors retained |
| FV17 | Task efficiency: measure success, time, first-click, re-entry, errors and unnecessary transitions for each RUX; compare against prior or first implemented baseline, preserve legal/financial consent |
| FV18 | Resilience/release: production build, slow/offline/reconnect, stale query and role revocation, failed upload, provider/ETL unavailable, scoped error boundaries; no misleading success or silent data loss |

Each test record: actual build/environment/device/network/role/fixture, linked FR/NFR/RUX/FE/BV/PV/AC, task input and expected actual source/result, observed timings/screenshots/logs, pass/fail and defect/retest. Automate deterministic browser/regression/visual/performance checks where appropriate, manually test real users and accessibility; no synthetic Lighthouse score or UI mockup treated as proof. 
## Element-level Puksaan template
For every text, label, field, icon, action, card, panel, filter, route, state and design choice record in design/QA (not ordinary UI): actor, actual task/decision, reason, authoritative source, visibility timing, next action and failure state, responsive/a11y behavior, cost/alternative, decision retain/merge/remove/relocate/conditional. Default reject if no legitimate use. Apply to loading shapes as well as ready/error states. 
- Reject decorative hero when task is browse/worklist; reject universal dashboard and all-role shell; reject redundant labels and public counts; reject irrelevant sample entries.
- Retain necessary concise price, terms, status, evidence, accessible name and action, not redundant explanatory notes.
- Retain direct task flow, exact accepted terms, independent review and permission boundaries; reject "fewer clicks" if it bypasses actual consent.
- Conditional chart, modal, drawer, table virtualization, global state, prefetch, cache, animation, bulk actions and advanced filters only if actual user/task or performance evidence supports.
- No fake UI success, arbitrary seeded metric, broken image or generic skeleton. Role-specific visual architecture and actual source evidence mandatory.
## Remaining decisions
Actual frontend stack/version, design tokens/visual specification, complete route-to-component DTO implementation, actual provider capabilities, final device/network and workload targets, formal usability tests, accessibility compliance, actual BI tool, 730 detailed semantic case mapping and final QA pending. No Figma/UI code, frontend deployment, new data or production changes in this design phase. 
