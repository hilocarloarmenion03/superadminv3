# Scenario lab — MangaLightNovel, round 2
2026-12-11 | Exploratory additions; not consolidated or implemented. Continues IDs in mangalightnovel.md. All scenarios hypothetical; policy gates P01–P03/P05–P12 apply. Candidate BPO must survive later Puksaan.

## ML-RE Reader
| ID | Scenario / intent | Candidate BPO | Acceptance condition |
|---|---|---|---|
| RE15 | Reader remembers a plot detail but not title | Search indexed synopsis and verified metadata with ranked relevance; don't invent matches | Relevant matching works shown and no false title certainty |
| RE16 | Reader wants to find a specific chapter in a 300-chapter work | Search or jump by installment number/name; distinguish actual numbering and specials | Reach requested installment without scrolling all chapters |
| RE17 | Reader wants only unread content in library | Filter acquired units by progress and sort by last activity; distinguish unread vs unavailable | Results reflect entitlement and progress, not entire catalog |
| RE18 | Reader purchases several digital volumes at once | Offer multi-unit selection and combined cost if policy permits; validate each unit and entitlement | Exact units and prices agreed; access granted for all valid purchases |
| RE19 | Reader opens bookmarked chapter after content correction | Resolve stable installment and approved version; map saved position where possible | Correct content opens; position safely recovered or explained |
| RE20 | Reader uses narrow mobile screen or landscape tablet | Adapt reader controls and page fit to screen without losing place; accessible controls | Reading remains usable in both orientations |
| RE21 | Reader wants to compare physical volume with digital equivalent | Expose contents, language, edition, delivery cost and exact prices at decision point | Reader understands what each purchase includes |
| RE22 | Reader has saved many works and wants to remove several | Support selective bulk removal from wishlist, distinguish saved vs acquired library | Removing saves never revokes purchases |
| RE23 | Reader loses access to account after changing email | Verified recovery and ownership preservation; avoid revealing purchase records before authentication | Valid recovery restores entitled library, no duplicate account required |
| RE24 | Reader tries to open unavailable chapter from old link | Resolve actual reason, offer available adjacent chapter or title details; preserve reading progress | No dead end or misleading payment request |

## ML-AU Author
| ID | Scenario / intent | Candidate BPO | Acceptance condition |
|---|---|---|---|
| AU11 | Author wants to prepare several chapters ahead of release | Separate private draft, submission and authorized release; allow ordered preparation | Drafts never become public or obligations merely by saving |
| AU12 | Author uploads light novel text with formatting and illustrations | Preview actual reader presentation; validate unsupported markup and embedded assets | Accepted material renders correctly without unsafe content |
| AU13 | Author discovers cover is wrong before submitting | Replace draft asset without losing entered metadata and chapter files | Only chosen asset changes; draft remains intact |
| AU14 | Author submits chapter 7 before chapter 6 | Check installment sequence against work structure and agreement; allow justified special numbering | No accidental wrong ordering; exceptions explicit |
| AU15 | Author and Admin disagree about revision feedback | Discuss against specific submission/version; record final accepted decision | Relevant feedback and corrected version remain identifiable |
| AU16 | Author changes pen name | Separate public credit from verified contractual identity; apply authorized update | Past settlements and ownership evidence remain traceable |
| AU17 | Author wants to know where readership drops in their work | Show permitted installment-level consumption and completion with sample/definition caveats | No unrelated reader identities; metric not confused with purchases |
| AU18 | Author abandons an unfinished draft | Confirm deletion of private unsubmitted draft; retain submitted/accepted evidence per policy | No accidental removal of published work or obligated content |
| AU19 | Author submits an installment not covered by current agreement | Allow proposal/clarification of scope, prevent formal delivery until authorized | No unauthorized publication or new payable |
| AU20 | Author needs to see what is still waiting for their response | Show correction requests, required deliveries and unanswered proposals by action | Completed items do not clutter current obligations |

## ML-PU Publisher
| ID | Scenario / intent | Candidate BPO | Acceptance condition |
|---|---|---|---|
| PU11 | Publisher offers different language editions of same manga | Represent each edition/language and its rights explicitly within work identity | Admin can negotiate exact version without duplicating work |
| PU12 | Publisher supplies licensed digital files through secure external transfer | Associate verified asset receipt with agreement; validate access, format and provenance | External transfer alone cannot mark deliverable accepted |
| PU13 | Publisher wants to propose renewal for only selected volumes | Create scoped renewal with unchanged and changed terms clearly separated | Expired scope remains unavailable unless authorized |
| PU14 | Publisher responds to two requests for same physical stock | Show committed quantities and outstanding requests in supplier context, without claiming full internal inventory knowledge | No double commitment within Loxada known orders |
| PU15 | Publisher supplies revised cover after catalog was prepared | Link asset correction to affected edition and usage rights; authorized update | No unrelated title image changes |
| PU16 | Publisher has a valid invoice before physical shipment under advance terms | Match request to approved advance conditions and preserve later receipt/balance reconciliation | Advance not confused with delivery or final settlement |
| PU17 | Publisher withdraws nonbinding offering after Admin bookmarked it | Preserve inquiry/proposal history and show current offering availability | No new acquisition based on stale offer without confirmation |
| PU18 | Publisher supplies a volume containing several previously supplied chapters | Record edition contents and relationship to chapter units | Entitlement and commercial scope not inferred solely from shared content |
| PU19 | Publisher sends a proposal with different prices per title | Negotiate and accept terms by title/edition line; display aggregate and exclusions | Accepted total matches exact selected lines |
| PU20 | Publisher needs proof that Admin received a physical shipment | Expose receipt and inspection outcomes separately from dispatch evidence | Supplier sees accepted/rejected quantities without customer data |

## ML-AD Department Administrator
| ID | Scenario / intent | Candidate BPO | Acceptance condition |
|---|---|---|---|
| MA15 | Admin reviews manga cover and novel synopsis while many submissions wait | Display format-specific preview and actionable missing fields; preserve review context | Correct asset/content reviewed without opening unrelated pages |
| MA16 | Different genres entered as synonyms by suppliers | Map to controlled discovery classification with human review of ambiguity | Filters return consistent results; original supplier input traceable where needed |
| MA17 | Admin corrects a typo in catalog metadata after release | Permit authorized metadata correction separately from content and agreement amendments | No entitlement, price or rights change from typo fix |
| MA18 | Admin wants to schedule multiple volumes on different dates | Set release conditions per unit with authorized schedule and readiness validation | Each unit becomes available only when all conditions satisfied |
| MA19 | A physical edition is out of stock but digital remains available | Compute availability independently per offer; keep work discoverable | Digital remains purchasable; physical not oversold |
| MA20 | Admin wants to stop future sale while resolving rights inquiry | Restrict relevant offers; assess existing access according to contract; preserve evidence | Only affected scope restricted and no record loss |
| MA21 | Supplier's content is acceptable but its synopsis is unsuitable for catalog | Allow authorized catalog editorial adjustment without altering supplier contract or work identity | Consumer metadata accurate; original supplied info traceable |
| MA22 | A popular manga has no physical sales because it is never stocked | Distinguish no availability from lack of demand; evaluate procurement without assuming demand magnitude | Analytics identifies stockout/coverage limitation |
| MA23 | Several reader support cases concern same chapter defect | Group common defect; retain individual paid-access cases and outcomes | Correction verified across affected entitlements |
| MA24 | Admin must reconcile physical books with different print editions | Receive and allocate by exact edition/condition rather than title alone | Buyer receives purchased edition; inventory quantities remain correct |
