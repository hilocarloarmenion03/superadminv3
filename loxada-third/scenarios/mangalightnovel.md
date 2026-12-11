# Scenario lab — MangaLightNovel
2026-12-11 | BPO refinement v0.2 | Desk simulation, not production QA.
Role IDs trace to ../CBP.md and ../BPO.md. E=existing BPO; R=refinement; N=new candidate (not verified missing from deployed software). Open policies P01–P03/P05–P11/P12 apply. Examples do not adopt new commercial terms.

## ML-RE Reader (14)
| ID | Scenario / CBP | Coverage | Optimized behavior | Acceptance condition |
|---|---|---|---|---|
| RE01 | Reader remembers only an alternate spelling of a title | R | Search alternate titles, creator and normalized text; offer relevant matches without changing query silently | Known title found despite supported spelling/alias variation |
| RE02 | Wants completed fantasy light novels available digitally | E | Combined format, genre, status and medium filters; auto-apply, compact controls, accurate empty states | Every result meets all active criteria |
| RE03 | Opens a result then returns to browse | E | Preserve filters, query, position and pagination; use matching skeleton | Return to prior position and result set without restarting |
| RE04 | One title has digital and physical editions at different prices | E | Group by work, show exact selectable offers and acquired units | Reader can distinguish medium, price and content without duplicate title entries |
| RE05 | Reader owns volume 1 and wants volume 2 | R | Identify ownership at unit/edition scope; suggest next eligible offer; avoid charging again for overlapping units unless explicit valid policy | Owned and unowned units are accurate; bundle overlap handled transparently |
| RE06 | Preview is unavailable or only some pages permitted | N | Show only authorized preview, indicate limits, do not present full content as preview | No unauthorized access; evaluation remains possible with available metadata |
| RE07 | Reader is interrupted during manga reading | E | Save page and reading direction; resume correct edition/unit; preserve preferences | Resume correct position after new session |
| RE08 | Reader changes light novel font size | R | Preserve semantic text position rather than just pixel offset; adjust responsive text controls | Reader stays at same passage after layout change |
| RE09 | New chapter of followed title becomes available | R | Mark new/unread eligible installments; optional relevant notification, avoid generic marketing noise | Accurate unread/release distinction; no notification for unreleased content |
| RE10 | Payment succeeds but library still locked | E | Verify authoritative outcome, recover entitlement; show pending resolution with order reference | No second charge; valid access restored or proper remedy |
| RE11 | Digital purchase is pending and Reader closes browser | R | Retrieve outstanding acquisition from account, resolve payment state and resume appropriate action | Reopening shows authoritative status, not a new purchase |
| RE12 | Physical book arrives damaged | E | Start support from exact order item, reuse delivery/payment evidence; permit correction/replacement/refund subject to policy | Case linked to affected unit and confirmed resolution |
| RE13 | Licensed work is withdrawn after purchase | R | Distinguish sales withdrawal from existing contractual entitlement; show honest access outcome and remedy if promise cannot be fulfilled | No silent deletion of purchase or history; policy-consistent access |
| RE14 | Wishlist title has been renamed or is temporarily unavailable | N | Stable work identity, refresh commercial availability, preserve save; avoid misleading dead purchase action | Saved title resolves to valid identity and accurate current availability |

## ML-AU Author (10)
| ID | Scenario / CBP | Coverage | Optimized behavior | Acceptance condition |
|---|---|---|---|---|
| AU01 | New Author has a work but eligibility is pending | R | Allow private draft preparation while clearly blocking formal supply/publication until eligible; initial work proposal per policy | Draft saved; no unauthorized publication |
| AU02 | Author supplies 60 page images out of filename order | R | Bulk upload, ordered preview, manual reorder, completeness validation | Reader order matches accepted page sequence; no silent filename assumption |
| AU03 | Weak network interrupts upload | E | Resumable upload or per-file retry; preserve metadata and successful assets | Only failed files need retry; no duplicated pages |
| AU04 | Work has multiple creators or uncertain ownership | R | Capture relevant rights/credit evidence; review before agreement; restrict affected distribution | No approval based solely on account eligibility |
| AU05 | Admin requests correction to chapter 3 only | E | Specific feedback and revision of affected chapter/version, preserve accepted chapters | Unchanged accepted materials stay intact |
| AU06 | Author sends next chapter under standing agreement | E | Reuse work and installment context; validate covered scope; no redundant new order | Authorized installment accepted for review without new agreement |
| AU07 | Author wants to correct a published typo | R | Submit correction linked to published version; assess effect and preserve appropriate customer access | Correction is traceable; no silent overwrite of rights/terms |
| AU08 | Author sees sales but payout appears lower | R | Show agreement calculation, period, eligible units, adjustments and actual settlement; raise discrepancy against statement | Payable explains applicable deductions without revealing unrelated customer records |
| AU09 | Author has multiple drafts of similar title | N | Detect potential duplicate work identity; allow legitimate separate works or version distinctions | Avoid accidental duplicate publication while retaining distinct works |
| AU10 | Author wishes to end agreement | R | Show remaining supply/payment/rights obligations and effective termination process | No deletion of accepted obligations; outcome documented |

## ML-PU Publisher (10)
| ID | Scenario / CBP | Coverage | Optimized behavior | Acceptance condition |
|---|---|---|---|---|
| PU01 | Publisher discusses 30 titles with Admin | E | Reference reusable offerings or build structured proposal with multiple title/edition lines in discussion | Negotiated titles carry forward without retyping |
| PU02 | Admin wants only 6 of 30 offered titles | R | Select requested subset and create scoped proposal, preserve rejected/nonselected offerings as nonbinding | Agreement includes exactly accepted scope |
| PU03 | Same work already exists from another authorized source | N | Resolve work identity, distinguish editions and rights; avoid duplicate catalog entries or merging unrelated works | Source and contractual rights remain distinct |
| PU04 | Publisher grants digital rights but offers physical stock separately | E | Separate licensing from physical PO, reuse work/edition metadata | Agreement does not imply print rights or inventory |
| PU05 | Publisher changes offering price after agreement | E | Preserve agreed terms; route material changes through amendment | Accepted price not silently altered |
| PU06 | Publisher sends five volumes but two are missing | E | Expected vs delivered vs accepted, targeted correction and outstanding obligations | Accepted volumes not reuploaded; remaining obligation explicit |
| PU07 | Publisher has many metadata entries in spreadsheet | R | Validated batch import with preview, duplicate detection, field-specific errors and scoped mapping | Valid rows carry forward; rejected rows explain errors; no automatic public release |
| PU08 | Digital license ends next month | R | Relevant expiry/renewal alert; preserve existing access rules and negotiated amendment history | New sales stop as required; existing entitlements assessed separately |
| PU09 | Physical supply invoice includes undelivered stock | R | Match invoice against PO, receipt and contractual advance terms; surface discrepancy | No unsupported payable; accepted or authorized advance separately traceable |
| PU10 | Publisher receives settlement statement covering many titles | R | Aggregate and drill by agreed work/period, payment and adjustments; export where justified | Supplier can reconcile its own obligations without seeing unrelated data |

## ML-AD Department Administrator (14)
| ID | Scenario / CBP | Coverage | Optimized behavior | Acceptance condition |
|---|---|---|---|---|
| MA01 | Many Author applications and submissions arrive | R | Separate eligibility from content assessment; prioritize by required action, age and missing evidence | No approval of work solely from eligible account |
| MA02 | Publisher invitation is declined or expired | R | Close/renew invitation as appropriate; do not create duplicate active accounts | Accurate relationship outcome and no orphan access |
| MA03 | Author submission and Publisher offering name the same work | N | Flag potential identity/rights conflict, investigate evidence before publication | No unauthorized duplicate or overwrite |
| MA04 | Supplier supplies title metadata, cover and chapters | E | Reuse accepted data to prepare catalog; only fill genuinely missing commercial fields | No manual recreation of title/chapters |
| MA05 | Scheduled release is missing a cover or content asset | E | Readiness check identifies specific blocker; prevent invalid release, notify responsible party | Release not falsely marked available |
| MA06 | 20 supplied titles need review, three defective | E | Bulk completeness checks; accept eligible subset where allowed; targeted correction | Accurate item acceptance and remaining work |
| MA07 | Admin negotiates different digital/physical terms | R | Scope each agreement/PO to relevant rights and supply; distinguish stock from files | No accidental right or stock creation |
| MA08 | Physical inventory low while purchase order in transit | R | Forecast demand using current available, allocated and incoming quantities; recommend procurement, human decides | No double replenishment from ignoring incoming supply |
| MA09 | Paid order cannot be fulfilled because stock missing | R | Preserve paid obligation; reconcile actual inventory; arrange valid alternative or authorized refund | No silent cancellation or double allocation |
| MA10 | Reader paid twice for same digital unit | E | Identify duplicated transaction, verify actual provider outcome and resolve according to policy/authority | Entitlement not duplicated; financial discrepancy resolved |
| MA11 | License expires but many readers own units | R | Automatically block invalid new sales; evaluate existing entitlement terms separately; escalate unresolved promise | No indiscriminate lock or continued unauthorized sales |
| MA12 | Admin wants sales of one title during November | E | Title/time filters, edition and medium breakdown, definition of gross/net units and refunds | Reporting reconciles to relevant commercial events |
| MA13 | HQ requests rights evidence for manga adaptation | R | Return source work/rights evidence and gaps; coordinate with authorized rights holder, track initiative | Anime Admin gets verified scope, not assumed adaptation rights |
| MA14 | Admin handles return of damaged physical book | R | Separate order, refund and returned inventory; inspect and assign disposition | Refund alone never increases sellable stock |

## Puksaan and pending choices
No unconditional digital ownership promise or pricing invented. No mandatory approval for every ongoing installment if agreement already authorizes supply; editorial acceptance/release controls still apply as appropriate. No duplicated catalog entry merely for medium; no internal creative suite. Do not implement physical original printing unless P03 adopted. New candidates are identity matching, preview limits, stable saved work identity, and appropriate draft/eligibility separation; all need detailed acceptance and data requirements, not automatically separate modules.
