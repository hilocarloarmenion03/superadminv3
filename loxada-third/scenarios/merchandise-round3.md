# Scenario lab — Merchandise, round 3
2026-12-11 | Exploratory candidates, not consolidated or implemented. Continues round 2 IDs. Focus: routine convenience, accessibility, bulk work, collaboration and analytics. Applicable policies remain open.

## ME-BU Buyer
| ID | Scenario / intent | Candidate BPO | Acceptance condition |
|---|---|---|---|
| BU25 | Buyer searches for a specific character but spelling varies | Use verified character/franchise aliases and relevant product fields; debounce search | Relevant results remain accurate as query changes |
| BU26 | Buyer changes price range while size and category filters active | Apply independent filters without clearing unrelated choices; use actual eligible variant pricing | Every displayed product has a matching purchasable variant |
| BU27 | Buyer sorts by lowest price with variant-dependent offers | Sort by a clearly defined comparable eligible price; show relevant variant and exact selected price | No misleading ranking based on unavailable cheapest variant |
| BU28 | Buyer returns from product details to long results list | Restore query, filters, sorting and scroll position | No unnecessary restart of browsing |
| BU29 | Buyer wants several quantities of same shirt in different sizes | Allow distinct SKU lines and quantity changes with accurate stock validation | Each selected variant and quantity preserved independently |
| BU30 | Buyer removes item accidentally from cart | Offer reversible removal where appropriate; recalculate valid current offer | Undo restores eligible item without preserving obsolete price |
| BU31 | Buyer wants to find product already purchased | Link purchase item to current product where available; retain historical details if discontinued | No dead link or loss of original purchase evidence |
| BU32 | Buyer fills checkout on mobile with one hand | Use compact form, appropriate input types, accessible labels and inline validation; reuse saved data | Complete purchase without zooming or reentering valid fields |
| BU33 | Buyer has a slow connection when viewing product photos | Load appropriate image sizes with stable layout; allow retry and accessible alternative text | Product evaluation remains possible without page reload |
| BU34 | Buyer asks whether two items can arrive together | Show supported delivery grouping and estimated timing with uncertainty before commitment | No unsupported delivery guarantee or surprise split charge |
| BU35 | Buyer wants to track a package without searching orders | Provide direct authorized shipment link from relevant notification or order | Correct shipment opens without exposing others' orders |
| BU36 | Buyer wants to change saved delivery information without placing order | Allow verified profile updates independently of checkout and existing order snapshots | Current address updated; historical orders unchanged |

## ME-WS Wholesale Supplier
| ID | Scenario / intent | Candidate BPO | Acceptance condition |
|---|---|---|---|
| WS21 | Supplier receives request for 100 SKUs and has existing catalog data | Select existing offerings, batch enter quote quantities and terms; validate each line | No manual re-entry of product specs |
| WS22 | Supplier wants to reuse previous quotation for repeat order | Copy appropriate terms as draft, revalidate current pricing/availability and validity | No old commitment silently renewed |
| WS23 | Supplier sees mixed pending, accepted and closed orders | Filter by actual action needed, deadline, product or reference | Outstanding delivery easily found |
| WS24 | Supplier has a spreadsheet with package dimensions and case sizes | Map units and required fields with preview and row errors | Conversion and shipping-relevant dimensions accurate |
| WS25 | Supplier wants to add photo to one existing offering | Edit relevant asset without recreating variant or past accepted PO | Current offering updated, historical scope retained |
| WS26 | Supplier discusses replacement SKU after shortage | Reference original line and proposed substitute in discussion; require authorized amendment | Substitution scope and price unambiguous |
| WS27 | Supplier prepares shipment for 200 PO lines | Select eligible outstanding lines, batch enter quantities and validate overdelivery | Shipment reconciles to each valid commitment |
| WS28 | Supplier delivers items in different unit packs than ordered | Require explicit conversion and permitted specification check at receipt | Accepted count uses agreed base unit, not carton count |
| WS29 | Supplier has several invoices pending payment | Show action-oriented balances by due date, terms and actual settlement status | No false overdue status when trigger not met |
| WS30 | Supplier wants to report discrepancy on one settlement line | Start from payment allocation and affected invoice; preserve evidence | Issue linked to exact amount and obligation |
| WS31 | Supplier needs to send product documentation after offer accepted | Submit required document against affected commitment or lot without resubmitting all product data | Document review and supply acceptance remain distinct |
| WS32 | Supplier wants to withdraw incomplete shipment draft | Preserve accepted order and outstanding quantities; discard only draft with confirmation | No erroneous reduction of committed supply |

## ME-CS Commission Supplier
| ID | Scenario / intent | Candidate BPO | Acceptance condition |
|---|---|---|---|
| CS19 | Commission Supplier handles ten repeat design requests | Search and reuse approved reference specifications where permitted; quote separately | Each new order retains its own authorized terms |
| CS20 | Supplier wants to compare current and revised commission specification | Highlight material changes by affected variant, quantity, deadline and rights | Current accepted version unambiguous |
| CS21 | Supplier asks whether packaging design is included | Show exact accepted scope and structured clarification; amendment only if needed | No unagreed deliverable becomes mandatory |
| CS22 | Supplier receives multiple product references for same order | Present authorized assets grouped by required deliverable; clear version labels | Correct reference available without unrelated internal files |
| CS23 | Supplier wants to prepare delivery details before finished products ship | Save private delivery draft against order, validate quantities; confirm actual dispatch separately | Draft not counted as delivered goods |
| CS24 | Supplier sends finished merchandise photos before physical delivery | Accept preliminary catalog assets separately from physical inspection | Photos do not create inventory or fulfill goods obligation |
| CS25 | Supplier reports a shortage and proposes partial replacement | Link proposed remedy to rejected/missing line and actual remaining quantity | No duplicate payable or unsupported full acceptance |
| CS26 | Supplier wants to see due commissions without reviewing closed orders | Show actionable orders with real agreed deadline and remaining obligations | Only relevant work appears in current activity |
| CS27 | Supplier needs to correct one typo in delivery document | Permit authorized document revision with version history | Other delivery lines and accepted terms unaffected |
| CS28 | Supplier asks why settlement amount differs from quote | Compare accepted order, adjustments, advances and accepted goods; contextual discrepancy request | Difference attributable to documented terms/outcomes |
| CS29 | Supplier cannot upload large product images on mobile | Compress appropriate preview assets or offer resumable transfer without losing specification data | Valid required image assets retained; no fabricated delivery |
| CS30 | Supplier wants proof of final order completion | Provide scoped acceptance and confirmed settlement records, distinguish outstanding claims | Contract closure accurately reflects all relevant obligations |

## ME-AD Department Administrator
| ID | Scenario / intent | Candidate BPO | Acceptance condition |
|---|---|---|---|
| DA27 | Admin wants to find low stock items only in a franchise | Combine inventory availability, franchise and threshold filters with actual replenishment relevance | Results reflect available/committed/incoming definitions |
| DA28 | Admin changes product price for 200 variants | Use validated batch changes and preview conflicts, with effective date and selected scope | No unrelated variants or past orders altered |
| DA29 | Admin creates offer for accepted goods already cataloged | Reuse product/variant identity and inventory, create only new commercial offer if justified | No redundant duplicate product or invented stock |
| DA30 | Admin receives supplies while inspecting one carton at a time | Save receiving progress, capture actual inspected quantities and condition; finalize eligible stock only | Interrupted inspection resumes without duplicate receipt |
| DA31 | Admin has 500 pending orders but only 30 need manual action | Separate automatic processing, physical work and exceptions; filter by actionable status | Manual queue excludes routine completed transactions |
| DA32 | Admin picks many orders using a barcode if actual labeling supports it | Verify exact SKU and allocated quantity, provide alternative manual verification | Scanning aids accuracy but never assumes physical completion |
| DA33 | Admin needs to print multiple shipping labels | Batch prepare labels for eligible orders; validate destination and avoid duplicate carrier booking | Each package has correct active reference |
| DA34 | Admin wants to know sell-through rate for a specific product this month | Define opening/received stock and net sold measure, account for returns and stock availability | Metric is reproducible at product/variant and period scope |
| DA35 | Admin wants sales and margin by supplier | Use acquisition provenance and documented cost allocation; distinguish multi-source stock | No invented supplier-level revenue attribution |
| DA36 | Admin compares delivery performance of two carriers | Compare like service areas and promised windows; handle incomplete deliveries and sample size | No misleading average or unsupported causal conclusion |
| DA37 | Admin wants to find orders by buyer name while maintaining privacy | Scoped authorized search and minimal result fields; reference preferred where practical | Relevant order found without exposing unrelated customer records |
| DA38 | Admin updates stock and catalog on a small device during physical receipt | Use focused receiving workspace with accessible large controls and draft recovery | Actual inspection can be recorded reliably without unrelated UI |
