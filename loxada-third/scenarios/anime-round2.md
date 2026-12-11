# Scenario lab — Anime, round 2
2026-12-11 | Exploratory additions; not consolidated or implemented. Continues IDs in anime.md. All hypothetical; policy gates P04–P06/P09–P13 apply. Candidate BPO must survive later Puksaan.

## AN-SU Subscriber
| ID | Scenario / intent | Candidate BPO | Acceptance condition |
|---|---|---|---|
| SU15 | Subscriber wants short anime to watch before leaving | Use available duration and episode-count information in discovery when meaningful | Results reflect actual duration and no invented completion times |
| SU16 | Subscriber wants to skip opening credits | Offer skip only if reliable segment metadata exists; allow ordinary seeking regardless | Skip lands on verified segment boundary; no accidental story skip |
| SU17 | Subscriber accidentally completes episode by seeking to end | Distinguish seek position from actual completion under defined progress policy; allow mark unwatched | Continue watching does not incorrectly skip required viewing |
| SU18 | Subscriber opens episode directly via old bookmark | Resolve title, installment and current entitlement; provide contextual recovery | No generic homepage redirect or unauthorized playback |
| SU19 | Subscriber wants to find an anime they watched months ago | Search and filter personal history by title and period | User finds own history without exposing others |
| SU20 | Subscriber wants to remove a title from continue watching | Allow dismiss/reset independently of watchlist or historical retention policy | Title disappears from continuation list without unintended subscription or wishlist changes |
| SU21 | Playback quality automatically drops on mobile data | Display current quality and allow supported data-saving preference | User can choose lower quality where supported without losing progress |
| SU22 | Subscriber relies on keyboard navigation or captions | Accessible player controls, focus and supported subtitle options | Essential viewing functions usable without pointer; no unsupported caption promise |
| SU23 | Renewal price differs from original subscription | Show new price, effective date and consent/notice requirements before applicable renewal | No concealed change in billing terms |
| SU24 | Subscriber changes account email while subscription active | Verified update preserves subscription identity and history; notify according to security policy | Existing paid access remains attached to authorized account |

## AN-LI Licensor
| ID | Scenario / intent | Candidate BPO | Acceptance condition |
|---|---|---|---|
| LI11 | Licensor has different episode numbering from local catalog | Map supplier numbering to canonical installment with explicit specials and versions | No wrong video mapped solely by sequence |
| LI12 | Licensor provides separate dubbed and subtitled editions | Represent permitted audio/video versions and scope rather than duplicate title unnecessarily | Only authorized version exposed in correct territory/window |
| LI13 | Licensor supplies trailer before full episodes | Associate promotional asset permission separately from streaming rights | Trailer may be shown only when authorized; no full playback implied |
| LI14 | Licensor delivers episode without a required subtitle track | Record incomplete deliverable and request specific missing track | Other eligible assets retained; release policy enforced |
| LI15 | Licensor negotiates different release windows per episode | Capture episode-specific terms and schedule; flag conflicts | No episode released earlier than permitted |
| LI16 | Licensor requests confirmation of accepted media after transfer | Show actual receipt, validation and acceptance separately | Supplier knows whether file is received, processing or accepted |
| LI17 | Licensor supplies a replacement master with longer runtime | Validate synchronization, duration and progress mapping; preserve prior accepted evidence | Replacement is not silently exposed with broken subtitles or progress |
| LI18 | Licensor reports third-party claim on one song in an episode | Escalate scoped rights issue and provide evidence; do not assume entire catalog invalid | Affected distribution reviewed and appropriately restricted |
| LI19 | Licensor's deal includes fixed fee and usage-based compensation | Separate fixed and calculated obligations, authorized usage reports and actual transfers | Supplier can reconcile components without double counting |
| LI20 | Licensor has no media ready for a requested title yet | Offer future availability or revised proposal rather than pretend delivery | Admin sees nonbinding scope/availability distinct from accepted delivery |

## AN-PC Production Contractor
| ID | Scenario / intent | Candidate BPO | Acceptance condition |
|---|---|---|---|
| PC09 | Contractor has several orders from Anime Admin | List orders by action due and agreed deadline; preserve separate deliverables | Correct anime delivered against correct order |
| PC10 | Contractor quotes a different episode runtime | Record deviation as counterproposal; Admin evaluates changed scope | No silent acceptance of incompatible runtime |
| PC11 | Contractor receives revised order before accepting original | Compare versions and require acceptance of current authorized terms | Stale version cannot become binding by mistake |
| PC12 | Contractor delivers finished anime through multiple large files | Allow upload drafts, resumable transfers and final submission of agreed package | Partial transfer is not represented as final delivery |
| PC13 | Completed anime has final title different from working title | Preserve production order reference and authorized public title/alias | No duplicate work or broken order link |
| PC14 | Contractor asks whether all deliveries were accepted | Show itemized receipt and acceptance result, corrections where applicable | No confusion between files uploaded and contract completed |
| PC15 | Contractor requests extra payment after delivery | Compare request against agreement and amendments; route discrepancy for assessment | No unauthorized change to agreed compensation |
| PC16 | Contractor wants to decline a proposed order | Record nonbinding decline and notify Admin; preserve commercial discussion | No obligation or pending delivery created |
| PC17 | Order requires source files or rights documentation as well as finished episodes | Only request contractually specified supporting deliverables; validate completeness | No unnecessary internal production reporting or unagreed requirements |
| PC18 | Contractor completes all obligations and wants to archive order | Provide completed order history with acceptance and settlement state | No erasure of outstanding financial or rights obligations |

## AN-AD Department Administrator
| ID | Scenario / intent | Candidate BPO | Acceptance condition |
|---|---|---|---|
| AA15 | Admin needs to verify actual episode quality before release | Preview accepted media as subscriber would, including tracks and seek behavior, without public exposure | Review can identify defects before release |
| AA16 | Anime title is ongoing but only some episodes available on Loxada | Distinguish original series status from Loxada release availability | Discovery labels do not imply all episodes watchable |
| AA17 | A new season is added to an existing anime | Reuse title identity; validate new season rights and assets independently | Season added without duplicate title or unauthorized inheritance |
| AA18 | Admin must change cover for one title | Authorized asset replacement with preview and propagation verification | Correct title cover updates without affecting episode assets |
| AA19 | Subscriber payments succeed but activation job backlog grows | Detect aged paid-unfulfilled cases; safely resume activation and surface exceptions | Each valid subscription activated once; unresolved cases visible |
| AA20 | Admin compares performance of newly released and older anime | Use comparable exposure windows and available episode counts; separate lifetime and period measures | No misleading comparison caused by release age |
| AA21 | A title has few views because it was unavailable for part of month | Report actual licensed/released/accessible periods alongside consumption | Admin can distinguish availability gap from weak demand |
| AA22 | Subscribers abandon playback at recurring timestamps | Analyze aggregated failures and completion patterns, distinguish seeking from failure | Actionable media investigation without unsupported causal claim |
| AA23 | Admin wants to unpublish one episode with a verified defect | Restrict affected episode and retain valid other releases; coordinate targeted correction | No entire-title withdrawal unless necessary |
| AA24 | A plan is discontinued while existing customers are active | Stop new acquisition, honor applicable existing terms and communicate renewal transition | No unexpected access loss or unapproved billing |
