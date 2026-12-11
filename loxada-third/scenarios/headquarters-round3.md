# Scenario lab — Headquarters, round 3
2026-12-11 | Exploratory candidates, not consolidated or implemented. Continues round 2 IDs. Focus: daily decisions, BI depth, high-volume tasks, accessibility and operational efficiency. Trace roles to ../CBP.md and applicable policies to ../decisions.md.

## HQ-EX Executive
| ID | Scenario / intent | Candidate BPO | Acceptance condition |
|---|---|---|---|
| EX23 | Executive routinely opens the same three monthly BI comparisons | Save report selection and period mode; distinguish fixed November from rolling last month | Reopening reproduces intended scope without repeated setup |
| EX24 | Executive wants views of anime A in November only, then all anime in December | Allow independent title and date dimensions, clear individual filters and drill from result | Combined and cleared filters return correct aggregate without resetting unrelated selections |
| EX25 | Executive wants to compare supplier cost per acquired title | Compare costs at compatible acquisition scope; distinguish title bundles and shared costs | No arbitrary per-title allocation presented as actual cost |
| EX26 | Executive asks which department generates most profit per peso invested | Use defined contribution and investment measure, aligned periods and disclosed allocations | Denominator and cost coverage visible; no false ROI precision |
| EX27 | Executive sees sales up 15% but wants absolute difference | Show absolute and percentage change with meaningful base and denominator | Zero baseline and missing data handled explicitly |
| EX28 | Executive changes chart dimension from department to month | Pivot same filtered dataset without losing relevant metric selection | Totals reconcile; chart type suits new dimensionality |
| EX29 | Executive wants to review only decisions requiring action | Prioritize pending decisions by actual authority, deadline and evidence readiness; history on demand | No routine completed items mixed into actionable queue |
| EX30 | Executive needs to understand a recommendation before approving | Expose assumptions, alternative courses and supporting evidence; preserve human decision | No black-box mandatory approval or binding automated recommendation |
| EX31 | Executive wants to compare forecasts against subsequent actuals | Preserve forecast version and horizon; compare realized values after period closes | No rewriting previous prediction to match actual outcome |
| EX32 | Executive opens enterprise BI on small phone during a meeting | Prioritize selected measure and context; expandable details and accessible tables | Same meaningful decisions possible without desktop-only horizontal clutter |
| EX33 | Executive wants to investigate unusually large supplier payment | Drill from financial aggregate to authorized commitment and settlement evidence within scope | Actual payment, contractual basis and adjustment identifiable |
| EX34 | Executive and department disagree about definition of active subscriber | Use versioned metric glossary and agreed effective date; flag noncomparable historical measures | Reports do not silently mix incompatible definitions |

## HQ-TA Technical Administrator
| ID | Scenario / intent | Candidate BPO | Acceptance condition |
|---|---|---|---|
| TA23 | Tech Admin checks four systems each morning | Consolidate relevant status, last check and actionable degradation; hide irrelevant healthy detail until requested | All four system conditions visible without four separate logins |
| TA24 | A recurring fault reappears after incident closure | Link recurrence to prior incident and remediation; distinguish new occurrence from reopened obligations | Root cause and repeated impact traceable |
| TA25 | Technical Admin needs to locate a failed transaction from customer reference | Scoped search by reference across permitted technical traces; redact unnecessary commercial/personal content | Relevant diagnostic evidence located without unrestricted customer data |
| TA26 | Admin receives a warning just before planned maintenance | Suppress or annotate expected alerts only within authorized maintenance scope and interval | Unexpected degradation remains visible; alert suppression expires |
| TA27 | One department requires urgent fix while other three are stable | Isolate affected release and integration scope; assess shared dependencies before deployment | Unrelated departments unaffected unless dependency requires coordination |
| TA28 | A feature works on desktop but fails on low-end mobile | Reproduce constrained viewport/network/browser journey; log actual failure and verify recovery | Critical business task succeeds under supported mobile conditions |
| TA29 | Thousands of successful jobs obscure ten failures | Filter by outcome, service, time and action required; aggregate routine successes | Failed jobs identifiable without reading success log stream |
| TA30 | A newly configured alert fires every few seconds | Deduplicate and apply meaningful threshold/cooldown, preserve underlying measurements | Operator receives actionable signal without suppressing real escalation |
| TA31 | A scheduled export of technical evidence is too large | Limit query scope, stream or chunk if appropriate; preserve filtering and authorization | Export completes without service disruption or private-data leakage |
| TA32 | Operator needs to verify backup restoration without production writes | Use isolated restore verification and representative integrity checks | Recovery evidence recorded without altering production |
| TA33 | Admin accidentally selects production instead of isolated environment | Clearly identify environment and require risk-proportionate confirmation for privileged changes | No unintended cross-environment mutation |
| TA34 | A defect is fixed but affected staff are unsure whether to retry | Publish scoped recovery status and explicit next action, coordinating department reconciliation | Participants avoid unnecessary duplicate transactions |
