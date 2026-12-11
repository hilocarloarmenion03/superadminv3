# Scenario lab — Anime
2026-12-11 | BPO refinement v0.2 | Desk simulation, not production QA.
Role IDs trace to ../CBP.md and ../BPO.md. E=existing BPO; R=refinement; N=new candidate, not verified missing from deployed software. Policy dependencies P04–P06/P09–P13.

## AN-SU Subscriber (14)
| ID | Scenario / CBP | Coverage | Optimized behavior | Acceptance condition |
|---|---|---|---|---|
| SU01 | Search Japanese or English alternative title | R | Match verified aliases and normalize input; retain actual title identity | Same work found without duplicate listings |
| SU02 | Wants completed action anime with subtitles | E | Combine relevant genre, format, completion, language and availability criteria | Results meet all selected filters |
| SU03 | Anime has a movie, specials and multiple seasons | R | Present actual installment organization; respect viewing order when established, not force everything into season 1 | Subscriber can find correct installment |
| SU04 | Subscriber opens title with episode 4 partially watched | E | Resume current eligible episode, expose episode list independently | Correct position and episode restored |
| SU05 | Subscriber watches on phone then computer | R | Synchronize progress across sessions; resolve conflicting updates so stale session does not overwrite newer progress | Resume correct recent position; deliberate rewatch remains possible |
| SU06 | Internet connection slows or drops | R | Adapt quality where supported; preserve position, retry playback and distinguish connectivity from entitlement issue | No lost progress or unnecessary subscription purchase |
| SU07 | Audio/subtitle options differ per episode | R | Show actual available tracks, carry preference when supported, use explicit fallback | No false language availability |
| SU08 | Episode finishes while next one is unreleased | E | Offer next available episode only; explain release or return to title | No broken autoplay or unauthorized playback |
| SU09 | Subscriber wants to rewatch from beginning | N | Separate resume from restart, preserve deliberate progress behavior | User can start over without misleading completion status |
| SU10 | Subscriber buys subscription and closes checkout | E | Retrieve pending billing state and activate after authoritative confirmation | Reopening does not require duplicate payment |
| SU11 | Subscriber cancels future renewal | E | Explain current paid access end and actual future billing result, retain watchlist/history | Renewal disabled without prematurely ending paid access, according to policy |
| SU12 | Subscription expires while viewing | R | Enforce explicit access cutoff/session policy; preserve position and show meaningful renewal option | Access and payment terms honored; history intact |
| SU13 | Anime unavailable because license expired despite active plan | E | Explain title-specific availability; do not offer renewal as remedy; preserve history and apply relevant customer policy | Unauthorized playback blocked without misleading billing prompt |
| SU14 | Subscriber reports broken subtitle in one episode | N | Report from playback context with title, episode, selected track, position and optional explanation; avoid excessive private data | Admin receives actionable content issue without manual retyping |

## AN-LI Licensor (10)
| ID | Scenario / CBP | Coverage | Optimized behavior | Acceptance condition |
|---|---|---|---|---|
| LI01 | Admin asks for 8 anime titles from existing catalog | E | Select offered titles into structured licensing proposal; negotiate scope and terms | Accepted titles and terms flow into agreement |
| LI02 | Only season 1 and specific territory are licensed | E | Explicit scope; deliveries and release eligibility respect season/territory/version | Season 2 does not become authorized |
| LI03 | Licensor uploads many episode files with similar names | R | Assign by episode identity with preview and validation; flag ambiguous mapping | Episodes play correct content, no silent wrong assignment |
| LI04 | Upload of large video stops at 80% | E | Resumable upload when supported, preserve metadata and completed assets | Retry does not restart all work or create duplicate episode |
| LI05 | Audio and subtitle assets arrive separately | R | Track expected assets per episode and language; distinguish incomplete vs accepted | Readiness accurately reflects contractual requirements |
| LI06 | Episode needs corrected audio after acceptance | R | Versioned targeted correction, review affected asset and preserve valid prior history | Corrected episode replaces only authorized asset |
| LI07 | Licensor wants to move episode release date | R | Request amendment or permitted schedule change, reconcile existing scheduled release | No silent breach of distribution window |
| LI08 | Same anime offered by two licensors | N | Resolve title identity separately from rights evidence and competing agreements; human assesses authority | No duplicate public title or assumed rights |
| LI09 | Licensor asks for November views of its anime | E | Provide scoped reporting only as permitted; define qualifying view, time period, unique viewers and freshness | No unrelated subscriber or competitor records disclosed |
| LI10 | License ends and final statement is due | R | Separate withdrawal, reporting, remaining delivery and settlement obligations | No loss of records or unauthorized ongoing distribution |

## AN-PC Production Contractor (8)
| ID | Scenario / CBP | Coverage | Optimized behavior | Acceptance condition |
|---|---|---|---|---|
| PC01 | Receives request to adapt successful manga | E | Show source work, deliverable requirements, requested deadline and commercial context | Contractor can respond without accessing unrelated Manga data |
| PC02 | Cannot deliver within proposed budget or deadline | E | Structured counterquotation or decline; preserve discussion and revised terms | No production commitment without agreement |
| PC03 | Receives authorized order for complete anime | E | Order includes agreed scope, price, deadline, rights and acceptance; deliver externally | No studio/task/employee management required |
| PC04 | Contractor attempts delivery without authorized order | E | Block formal fulfillment; permit relevant nonbinding communication only | No orphan delivery or payment obligation |
| PC05 | Completed anime and supporting assets are ready | R | Submit title/season/episodes/media against order; prefill known requirements, allow validated bulk input | Delivered assets linked to precise order scope |
| PC06 | Two episodes fail quality review | E | Targeted correction and resubmission; accepted portions remain intact if allowed | No unnecessary full delivery resubmission |
| PC07 | Contractor expects payment but acceptance is incomplete | R | Show actual contracted payment conditions, payable and acceptance status; reconcile advance payments separately | No fabricated payable or duplicate payment |
| PC08 | Contractor cannot fulfill accepted order | R | Communicate exception, negotiate authorized correction/cancellation; preserve remaining rights and obligations | Explicit commercial resolution; no internal production system |

## AN-AD Department Administrator (14)
| ID | Scenario / CBP | Coverage | Optimized behavior | Acceptance condition |
|---|---|---|---|---|
| AA01 | HQ directs adaptation based on manga performance | E | Receive linked initiative and source identity; assess rights, feasibility and quote before order | No unconditional commission without rights and authority |
| AA02 | Multiple licensors offer overlapping rights | N | Compare scope, effective windows, costs and evidence; detect overlap but allow justified combinations | Availability derived from valid authorization, not supplier count |
| AA03 | 12 episodes delivered but one is corrupt | E | Verify required assets, media readability and identity; targeted exception before release | No falsely playable episode; valid deliveries retained |
| AA04 | Title metadata has been supplied by licensor | E | Reuse accepted title/episode data; add only missing commercial information | Admin does not re-enter descriptions or media details |
| AA05 | Episode scheduled but processing not finished | R | Gate release on rights, asset readiness and scheduled time; expose blocker and safe retry | Release never falsely reported successful |
| AA06 | License expires but replacement agreement is effective | R | Recalculate eligibility from all applicable rights without disrupting legitimate access | No unauthorized playback or needless interruption |
| AA07 | Subscriber payment confirmation arrives twice | E | Deduplicate verified financial event; activate correct period only once | One financial event and valid entitlement |
| AA08 | Subscriber pays after previous payment status uncertain | R | Reconcile both attempts and prevent unintended duplicate charge/extension | Correct billing and access result, no second manual payment request |
| AA09 | Subscription plan changes after existing customer pays | R | Preserve accepted terms/effective dates; apply changes only according to policy | No unexplained benefit reduction or billing change |
| AA10 | Hundreds of users report one broken episode | N | Aggregate episode-specific reports and preserve affected user obligations; coordinate correction | One actionable content issue with relevant impact, not hundreds of duplicate investigations |
| AA11 | Admin analyzes title views during November | E | Title/time/episode dimensions, qualifying views and unique viewers, reporting freshness | Results reconcile to defined events; timezone explicit |
| AA12 | Views high but subscriber churn also high | R | Compare retention and acquisition cohorts, separate correlation from cause; suggest investigation | Analytics distinguishes evidence and inference |
| AA13 | User requests exceptional refund | E | Gather subscription/payment/access evidence, independent assessment and required HQ decision, execute and reconcile | No self-approval or refund marked complete before confirmation |
| AA14 | Anime removed from distribution | R | Withdraw availability, preserve watch history, agreements and financial obligations; retire media only under retention and rights policy | No accidental deletion of evidence or unauthorized access |

## Puksaan
No studio project management, mandatory internal milestones, user-uploaded anime marketplace, advertising, automatic binding AI decisions or unrestricted supplier publishing. Media capabilities depend on infrastructure and licenses; don't promise offline downloads or automatic renewals without policy. Subscriber report context, stale progress conflict and rights overlap are important refinements; not mandatory separate pages.
