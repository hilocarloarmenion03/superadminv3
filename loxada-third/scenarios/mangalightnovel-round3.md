# Scenario lab — MangaLightNovel, round 3
2026-12-11 | Exploratory candidates, not consolidated or implemented. Continues round 2 IDs. Focus: routine convenience, accessibility, bulk work, collaboration and analytics. Policies remain open where applicable.

## ML-RE Reader
| ID | Scenario / intent | Candidate BPO | Acceptance condition |
|---|---|---|---|
| RE25 | Reader searches while typing on a slow phone | Debounced search, cancel obsolete requests, keep input responsive | Older results never overwrite current query |
| RE26 | Reader selects romance and fantasy genres | Define whether multiple genres mean any or all, communicate selection and preserve other filters | Results consistently match stated semantics |
| RE27 | Reader filters by light novel and sees no results | Show actual no-match state and selectively remove restrictive criteria | No fabricated entries or automatic reset of search |
| RE28 | Reader wants to browse manga without deciding a genre | Do not force genre selection or meaningless All genres option when absence already means all | Unfiltered discovery works naturally |
| RE29 | Reader compares two similar titles with same name | Show distinguishing creator, cover, format and edition context in results | Correct work identifiable without clutter |
| RE30 | Reader wants chapter after last completed chapter | Use progress and available installments to propose next action, allow direct chapter selection | No forced rereading or skipped inaccessible content |
| RE31 | Reader uses left-handed or keyboard navigation | Support accessible next/previous and relevant reading direction, without forcing one gesture | Core reading tasks usable through supported input methods |
| RE32 | Reader opens library after hundreds of purchases | Search within own library and paginate or progressively load with stable ordering | No all-catalog query or lost scroll on returning |
| RE33 | Reader wants to compare price per individual chapter versus volume | Show exact unit scope and totals where both offers exist; distinguish bundle overlap | Purchase decision possible without misleading from-price |
| RE34 | Reader sees image loading slowly on a manga page | Load current and nearby authorized pages efficiently, retry affected image rather than reload all | Progress and access preserved; avoid uncontrolled downloads |
| RE35 | Reader changes text contrast for nighttime reading | Offer readable display preference and persist it where appropriate | Text remains legible and passage position unchanged |
| RE36 | Reader gets an error after selecting a physical edition | Preserve work, edition and quantity; explain exact availability or checkout issue | User can correct issue without restarting discovery |

## ML-AU Author
| ID | Scenario / intent | Candidate BPO | Acceptance condition |
|---|---|---|---|
| AU21 | Author creates a second volume with same basic work details | Reuse work metadata and existing agreement context; enter only new volume fields | No need to re-enter synopsis, cover or creator each time |
| AU22 | Author supplies 40 chapters with inconsistent numbering | Show sortable installment preview, detect gaps/duplicates and allow legitimate specials | Accepted order unambiguous; no forced renumbering |
| AU23 | Author imports chapter assets that contain duplicates | Identify duplicate files or page assignments and request review | No accidental repeated pages; intentional repeats permitted |
| AU24 | Author is editing draft on mobile when session expires | Preserve recoverable draft securely and reauthenticate before submission | No lost work or unauthorized submission |
| AU25 | Author wants to see precisely what Admin changed in catalog description | Show relevant submitted versus approved catalog version where permitted | Editorial differences understandable without exposing internal review notes |
| AU26 | Author has 20 works with different publication states | Search/filter own works by required action, state and format | Find relevant work without scanning unrelated completed records |
| AU27 | Author wants to send next chapters for several works | Support scoped batch preparation/submission; validate each against its own agreement | No chapter submitted under wrong title or agreement |
| AU28 | Author sees a confusing missing-field error | Identify affected field/asset, preserve valid entries and provide specific correction | Can fix without re-entering whole submission |
| AU29 | Author requests correction after submission but before Admin review | Withdraw or supersede pending submission where policy permits; retain version and notify reviewer | Reviewer cannot approve stale superseded material |
| AU30 | Author wants to understand earnings this quarter versus last | Provide permitted period comparisons and drill to payment calculation | Calculations and actual settlement distinguishable |
| AU31 | Author uses a screen reader to fill submission | Label fields, describe file status and validation, maintain focus | Submission possible without visual-only cues |
| AU32 | Author wants quick access to unfinished work from prior session | Resume exact draft/work context and relevant outstanding actions | No need to browse whole portfolio to resume |

## ML-PU Publisher
| ID | Scenario / intent | Candidate BPO | Acceptance condition |
|---|---|---|---|
| PU21 | Publisher negotiates with Admin while referencing five volumes | Select actual offering/edition records in conversation and proposal; no text-only identification | Both parties discuss same scope without manual copying |
| PU22 | Publisher receives request for several already-entered titles | Respond by selecting existing offerings and specifying changed terms | No redundant metadata entry |
| PU23 | Publisher wants to add one title to a pending proposal | Revise only affected proposal lines and recalculate total; preserve version history | Reviewer sees delta and current scope |
| PU24 | Publisher provides metadata for 500 titles | Validate mapping, show batch preview and paginate errors with row identifiers | Valid information imported safely without automatic purchase |
| PU25 | Publisher wants to see deliveries due this week | Action-oriented filter by actual agreed deadline and remaining supply | Only outstanding relevant obligations shown |
| PU26 | Publisher uploads identical file for two distinct editions accidentally | Detect possible asset mapping error; human verifies intentional reuse | Wrong edition cannot pass unnoticed |
| PU27 | Publisher receives correction request for synopsis rather than file | Allow metadata-only correction and retain accepted assets | No repeated file upload required |
| PU28 | Publisher wants to know which of five offered titles Admin accepted | Line-level acceptance and rejected/excluded scope, clear agreed price | No ambiguous all-or-nothing interpretation |
| PU29 | Publisher wants to compare settlement to agreed rates | Show contract terms, calculation units, adjustments and actual payments side by side | Discrepancy traceable without spreadsheet re-entry |
| PU30 | Publisher has several Admin contacts | Keep communication and authorization scoped to department/transaction rather than personal inbox dependency | Authorized staff can continue work with relevant context |
| PU31 | Publisher submits large batch with one invalid row | Preserve valid draft rows and offer targeted correction/retry | No need to upload all 500 rows again |
| PU32 | Publisher wants to export own delivery records | Export selected agreement/period/line data with explicit status and no unrelated customer information | Export reconciles to selected scope |

## ML-AD Department Administrator
| ID | Scenario / intent | Candidate BPO | Acceptance condition |
|---|---|---|---|
| MA25 | Admin reviews many titles and repeatedly opens same details | Provide compact review context with preview, missing requirements and next eligible item | Can review sequentially without returning to list each time |
| MA26 | Admin needs filter for digital manga not yet released | Combine actual work format, medium and release readiness; retain filter state | No mixing of print-only or already released offers |
| MA27 | Admin prepares 50 offers with common pricing rules | Bulk apply authorized rule to selected offers with preview and exceptions | Exact selected prices change; prior orders unaffected |
| MA28 | Admin wants to approve several structurally valid submissions | Batch acceptance only for items independently assessed and authorized; flag exceptions | No automatic editorial approval solely from valid format |
| MA29 | Admin wants to know which suppliers need response | Prioritize unanswered proposals, corrections, delivery and settlement tasks by accountable action | No need to check every inbox separately |
| MA30 | Admin searches title with inconsistent capitalization | Normalize search and link canonical identity across catalog and acquisition records | Correct work located without duplicate title creation |
| MA31 | Admin edits genre classification on many works | Validate selected taxonomy and preview affected discovery results; preserve audit history | Filters reflect revised classification consistently |
| MA32 | Admin wants sales by format, genre and medium across months | Slice/dice/pivot with explicit multi-genre attribution and non-additive measure behavior | Totals reconcile; no double count from multi-genre works |
| MA33 | Admin investigates readership versus purchase conversion | Define eligible exposures, purchases and readings by period/cohort, distinguish unmeasured events | No misleading conversion ratio with incompatible denominator |
| MA34 | Admin sees many customers abandoning checkout at one step | Aggregate process-stage failures with defined denominator and privacy-safe evidence | Specific friction identified without speculative individual tracking |
| MA35 | Admin corrects metadata from mobile during supplier discussion | Use contextual edit with validation, preserve conversation and unsaved changes | No forced separate navigation or accidental publication |
| MA36 | Admin sees title removed from public catalog but needs supplier agreement | Search historical/withdrawn work by stable reference, preserve commercial obligations | Authorized records available despite public withdrawal |
