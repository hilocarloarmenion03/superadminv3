# Frontend application structure, design system and state contracts
2026-12-11 | v1.0 | Framework-neutral candidate; Next.js App Router if retained after actual repo/stack review. No implemented UI, framework version, Figma design, assets or final brand palette selected. Use existing B01–12, Q01–20, CMD01–40, TX01–18 and U01/AD01–16.

## Layout architecture
| Site | Consumer / supplier experience | Staff experience | Justification |
|---|---|---|---|
| Headquarters | none (staff only) | executive decision-oriented analytical workspace, technical incident/service-oriented workspace; distinct role navigation | governance and technical tasks differ; no common sales dashboard or hero |
| MangaLightNovel | editorial publication discovery with cover hierarchy, comfortable reading typography, immersive reader; supplier work/agreements | publication/content review, rights/editions and physical order workspace | actual reading and publication management, not generic shopping cards |
| Anime | poster-led discover/title/episode experience, immersive player, restrained dark viewing surface; supplier exact delivery workspace | media/rights/release and subscription work | watching and reviewing media; no autoplay background or internal studio board |
| Merchandise | product image/variant/price hierarchy, cart and physical delivery; supplier quote/order workspace | compact inventory/order/receipt tables, products and procurement | comparison and actual physical work rather than editorial layout |

Common interaction rules and accessible primitives are shared, not identical visual templates. Proposed typography/spacing/color tokens use semantic names (surface, text, accent, focus, warning, error, success), department-specific theme/density and media aspect. Do not encode statuses by color alone. Select actual brand palettes and typography in visual design after infrastructure/reuse review; no invented brand names. Responsive layout based on content and controls, not rigid desktop shrink; grid min/max card widths, maximum content widths for text and focused forms, table scroll region only when truly necessary. Use CSS Grid/flex, container queries if supported and justified; avoid layout-specific JS resize loops. Initial breakpoint test set 320/360/390/768/1280/1440 CSS px plus landscape and 200% zoom; actual supported matrix TBD. Dense staff tables can use prioritized columns, detail expansion and horizontal scroll region with labeled accessible controls, not page-wide overflow. Mobile sticky primary action only where it does not hide focused content or repeat controls.

## Component contract register
| ID | Primitive / pattern | Use and exclusion |
|---|---|---|
| FE01 | Scoped AppShell and workspace | persistent authorized navigation, active title, account/sign-out, one current workspace; no all-role links or stacked unrelated route contents |
| FE02 | Route / region boundary | destination-specific layout/skeleton, local error/reset, actual usable content, preserve shell and focus |
| FE03 | Search and filter toolbar | typed search, facets, selected chips, sort, latest-result handling; no Apply requirement for ordinary discovery; no redundant All values |
| FE04 | Catalog card / exact detail | real media, natural link, actual relevant attributes and exact offer/variant; no fake previews/counts |
| FE05 | Worklist / data table | real scoped actionable rows, stable sort/cursor, meaningful columns, contextual row action; bulk only justified and previewed |
| FE06 | Detail / related tabs | one record context, meaningful related views (e.g. agreement terms, deliveries, payments); deep link and preserve selection; no route stacking |
| FE07 | Form / field / error | accessible label/input, grouped logical fields, actual required/optional, autofill, field errors and error summary; no hidden required value |
| FE08 | Binding review / confirmation | exact affected scope/version/amount, explicit consequence, primary verb/object, safe cancel/back; no modal for every save |
| FE09 | Command status / recovery | pending/unknown/confirmed actual state, durable operation ref, relevant retry/check status, no false success |
| FE10 | Staged upload | actual asset type/size, progress, per-file failure, resume/retry as supported; no publish before verification |
| FE11 | Reader | actual manga pages or LN text, page/reading position, controls and navigation; no unrelated UI around content |
| FE12 | Player | actual episode asset, play/pause/seek/volume/fullscreen, supported captions/audio/quality, next eligible episode; no unsupported control or auto count |
| FE13 | Personal continuity | Owned/Saved/History or Watchlist/current progress, distinct ownership; explicit reset, no fake access |
| FE14 | Analytical workspace | measure/dimension/time and report scope, selected result, valid drill/pivot/rank; no decorative cube |
| FE15 | Evidence and decision | contextual actual source/evidence/version, target scope and authority, structured decision and outcome; no raw admin database view |
| FE16 | Notification / contextual support | actual actionable event, safe own record link, current status; separate unread vs pending work, no duplicate queue |
| FE17 | Media/image | responsive actual image, intrinsic aspect/size, alt text, error fallback when unavailable and authorized recovery; no fabricated substitute |
| FE18 | Accessible disclosure/dialog | menu, sheet, tabs, modal only when required, keyboard, focus return, escape, inert background if modal; no hidden task behind icons |

## Frontend state model
| State | Owner / persistence | Rules |
|---|---|---|
| Verified actor/session/scope | identity provider + authoritative backend; minimal client context | no client-granted roles; do not persist credential/token in arbitrary local storage; logout/switch invalidate cache, inflight request and object URLs; scope epoch prevents late render |
| Route/navigation | URL / router | meaningful route and record ID; search/filter/sort/cursor where shareable; avoid sensitive query values in URLs/logs; restore prior list/scroll |
| Server data | scoped query cache / server-first DTO | key environment+account+dept+role+resource+query+revision; no duplicated global canonical record store; invalidate precise affected query after confirmed change; current backend decides |
| Local UI | component state | disclosure, focus, input, selected row; no global store unless coordination justifies |
| Draft | scoped local/in-memory or server draft with expected revision per sensitivity | preserve across relevant navigation/reload where appropriate, explicit save/restore and conflict; never store sensitive financial/auth info in persistent browser storage |
| Command | scoped operation receipt + transient UI | stable idempotency key for same intent, immutable input fingerprint/version, pending/unknown/retryable/confirmed from actual status; don't replay changed input as same command |
| Reading/watch progress | server personal state + bounded in-session buffer | sync relevant progress with revision/generation; explicit reset wins over stale updates; telemetry separate; no progress from unauthenticated/unauthorized media |
| Analytical query | validated model/metric/filters/cutoff and selected result | query generation, preserve filters and drill history, current permission at result retrieval; export scoped, no browser raw SQL |

## Representative route/component data flow
Route guard resolves current scope -> request authorized DTO via Q contract -> render only relevant primary content -> user action validates local inputs -> call CMD with exact resource/version/operation key -> receive committed result or accepted operation -> reconcile using actual status -> invalidate/refetch affected DTO and scoped query -> show legitimate action/result. No client computes authoritative price/available stock/permission or updates status arbitrarily. Optimistic update only for reversible own preference/draft; reconcile server result and rollback conflict. No broad app reload. Server-authoritative order/paid state, history and BI are never optimistic.

Search race algorithm: increment generation on every committed facet or debounced text change; cancel previous request if possible; reset cursor; query key includes scope epoch+canonical filter; apply results only if matching latest generation AND scope, including error/finally state. Retain same-scope previous result until current response; don't label old results as new final match. Query failures maintain selections, offer retry of latest request. Scope switch first clears private content and cancels reads; don't carry user's cart/history into next account. No blind local filtering of one paginated page as whole catalog.

## Accessibility and interaction
WCAG 2.2 AA proposed: meaningful headings/landmarks, keyboard and visible focus, no focus obscured by sticky chrome, focus on destination heading on route change where appropriate (not every local filter keystroke), focus restore to trigger on dismissal/return, skip links for staff shell, labels and error messages associated with fields, text alternatives, color not sole status, contrast 4.5:1 normal text/3:1 large text and relevant nontext contrast, pointer target minimum 24 CSS px or applicable WCAG exception (prefer 44px for touch where practical), reduced-motion support, no forced drag-only actions, reflow at narrow/zoom (genuine two-dimensional tables exception limited to region), native password-manager/paste accessible auth. Media controls keyboard/touch, actual captions/audio options only supported and present, assess caption/accessibility obligations before release. BI chart accessible title/summary and actual table equivalent; no color-only encoding. Announce meaningful loading/result/error changes without excessive live-region spam. Do not assert WCAG conformance until manual/automated tests.

## Frontend folder proposal
apps/<department>/(public, auth, scoped-role routes), shared/ui/{primitives, form, status, media, table}, shared/contracts (generated typed API DTO/validation), shared/client/{auth scope, transport, query, command receipts, telemetry}, feature/<domain>/{routes, components, queries, mutations, state}, analytics-ui/{query controls, results, charts, accessible table, drill}, tests/{component, browser, accessibility, performance, journeys}. Exact tree depends on actual stack. Avoid universal screen component with dozens of role flags; explicit compositions and common primitives. Do not load all feature dependencies into root shell. No business authority in frontend. 
