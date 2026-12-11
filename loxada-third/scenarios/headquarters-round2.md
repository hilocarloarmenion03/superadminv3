# Scenario lab — Headquarters, round 2
2026-12-11 | Exploratory additions; not consolidated or implemented. Continues IDs in headquarters.md. All scenarios are hypothetical. Trace roles to ../CBP.md; policy gates remain in ../decisions.md. Each candidate must survive later What–Why Puksaan.

## HQ-EX Executive
| ID | Scenario / intent | Candidate BPO | Acceptance condition |
|---|---|---|---|
| EX13 | Executive compares growth in a new department with an established one | Compare absolute and relative change with comparable operating periods; distinguish zero baseline and incomplete month | No misleading infinite growth or partial-vs-full period comparison |
| EX14 | Revenue rises but cash available falls | Distinguish recognized revenue, collections, supplier advances, unpaid commitments and cash movement | Executive can reconcile cash pressure without interpreting sales as cash |
| EX15 | Wants November views of one anime, then its episodes and previous month | Allow scoped title-to-episode drill, period comparison and retained selections; use common metric definition | Drill totals reconcile at compatible grain; unique viewers not summed across episodes |
| EX16 | Wants to know whether one title drives nearly all subscription viewing | Show concentration across titles using defined watch-time/view measure and coverage | Share uses valid denominator; no claim of title-specific revenue |
| EX17 | Department proposes investment with several commercial alternatives | Compare cost, expected benefit, rights, risk and uncertainty side by side; record chosen rationale | Alternatives remain traceable; no automatic binding selection |
| EX18 | An initiative is no longer useful after market conditions change | Review continuation versus pause/termination with outstanding commitments and cancellation costs | Decision cannot erase existing orders or obligations |
| EX19 | Executive wants monthly summary for offline review | Generate authorized period-specific export including definitions, timestamp, scope and incomplete-data caveats | Export matches selected report, excludes unauthorized details |
| EX20 | A department corrects last month's revenue after report was reviewed | Show revision and affected metrics; distinguish originally reviewed figures from corrected results | Prior decision evidence remains reproducible; new totals identified |
| EX21 | Executive seeks investment performance but acquisition not released yet | Distinguish committed/spent funds, delivered output, release and measurable results; avoid premature ROI | No performance conclusion from uncommercialized asset |
| EX22 | Executive receives routine low-risk procurement decisions | Route only approvals requiring HQ intervention; allow aggregate visibility without duplicating department work | Eligible delegated commitment proceeds without unnecessary Executive action |

## HQ-TA Technical Administrator
| ID | Scenario / intent | Candidate BPO | Acceptance condition |
|---|---|---|---|
| TA13 | Manga cover upload succeeds but public catalog image fails | Check asset availability, metadata linkage and access policy separately; identify broken references without changing rights | Public eligible image restored; private source assets not exposed |
| TA14 | Video playback fails only on one browser or network | Collect minimal reproducible diagnostic context; compare affected device/quality patterns | Can isolate affected environment without collecting unnecessary personal data |
| TA15 | Storage is full during supplier upload | Detect quota before or during upload, preserve draft and completed files, notify responsible operator | No corrupted accepted delivery or forced full re-entry |
| TA16 | Scheduled release worker misses intended time | Detect overdue jobs; recheck release authorization and readiness before scoped catch-up | Eligible release occurs once; expired rights never bypassed |
| TA17 | Staff reports inaccessible page but their role intentionally lacks permission | Distinguish authorization denial from outage; provide safe access-request path | No insecure permission expansion to fix intended denial |
| TA18 | Third-party carrier API changes its response format | Detect integration contract failures, isolate invalid responses and coordinate reconciliation | No false shipment states; valid unaffected operations continue |
| TA19 | A security update needs an urgent deployment | Classify emergency change, record authority and impact, verify critical journeys and rollback compatibility | Emergency path preserves accountability without ordinary approval delays |
| TA20 | Database queries slow during large BI export | Identify expensive workload, isolate or limit nonurgent work, preserve interactive transaction capacity | Checkout remains functional; report can resume or complete safely |
| TA21 | A backup includes sensitive data and someone requests download | Verify authorized purpose, restrict access and record handling; use minimum necessary recovery scope | No unauthorized backup exposure; audit trail retained |
| TA22 | Media asset appears orphaned after rejected submission | Check references, retention, active disputes and accepted versions before authorized cleanup | No deletion of assets needed for customer access or evidence |
