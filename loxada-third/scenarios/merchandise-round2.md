# Scenario lab — Merchandise, round 2
2026-12-11 | Exploratory additions; not consolidated or implemented. Continues IDs in merchandise.md. All hypothetical; policy gates P05–P12 apply. Candidate BPO must survive later Puksaan.

## ME-BU Buyer
| ID | Scenario / intent | Candidate BPO | Acceptance condition |
|---|---|---|---|
| BU15 | Buyer wants to inspect figure details before buying | Provide relevant image angles, zoom and actual dimensions where supplied | Buyer can distinguish product details without misleading imagery |
| BU16 | Buyer wants shirt that fits existing measurements | Show variant-specific size chart and units; no guaranteed fit claim | Correct chart corresponds to selected product |
| BU17 | Buyer wants to compare two similar products | Keep key specifications, price, variant and availability comparable; comparison control only if useful | Differences identifiable without losing browsing context |
| BU18 | Buyer selects size before color and changes color | Retain valid variant choice or clearly request new selection if invalid | No silent change to unintended SKU |
| BU19 | Buyer wants to purchase one item from larger cart | Allow selected-line checkout if adopted; leave remaining selections intact | Only confirmed lines create order and commitment |
| BU20 | Buyer has two saved addresses with similar names | Show meaningful address labels and final delivery destination for confirmation | Correct destination used; no exposure of other accounts |
| BU21 | Buyer requests cancellation before shipment | Evaluate actual fulfillment stage and policy; prevent race with dispatch; explain result | Cancellation and stock/payment resolution consistent |
| BU22 | Buyer has many orders and needs last year's receipt | Search own orders by item, date or reference; authorized receipt retrieval | Correct historical purchase terms and receipt accessible |
| BU23 | Buyer receives three of four ordered items | Show actual order-line and shipment quantities; report missing item contextually | Remaining obligation stays open until resolved |
| BU24 | Buyer wants to know full cost before payment | Show item subtotal, applicable charges/discounts, shipping and payable total before confirmation | No unexpected charge at commitment |

## ME-WS Wholesale Supplier
| ID | Scenario / intent | Candidate BPO | Acceptance condition |
|---|---|---|---|
| WS11 | Supplier offers the same product in cases and individual units | Specify ordering unit, pack quantity and conversion; quote against explicit unit | Receiving does not confuse cases with individual units |
| WS12 | Supplier wants to revise a quotation before Admin accepts it | Version quotation and notify relevant buyer-side Admin; invalidate replaced offer as applicable | Accepted commitment references correct version |
| WS13 | Supplier needs to locate an old purchase order | Search own records by product, order reference, date and outstanding obligation | Relevant record found without unrelated data |
| WS14 | Supplier ships several POs in one consignment | Map shipment lines to each order obligation; avoid duplicate counts | Each PO reconciles independently |
| WS15 | Supplier adds freight charges after quotation | Require agreed terms or authorized amendment for new charge | No unsupported payable or silent price change |
| WS16 | Supplier sends invoice with discount for bulk quantity | Verify contractual quantity and discount basis, retain line totals | Invoice and agreed payable reconcile |
| WS17 | Admin asks supplier for updated availability of selected products | Structured inquiry on selected offering lines; supplier responds without recreating catalog | Updated nonbinding availability distinguished from commitments |
| WS18 | Supplier provides product safety or authenticity documents | Attach relevant evidence to offering/lot or purchase commitment, reviewed as needed | Evidence traceable to affected goods |
| WS19 | Supplier must replace five rejected units | Link replacement to original discrepancy and remaining obligation | Replacement does not create additional paid quantity without agreement |
| WS20 | Supplier has received payment for multiple invoices together | Reconcile payment allocation across invoices; surface unmatched amount | Each payable balance accurate; no double settlement |

## ME-CS Commission Supplier
| ID | Scenario / intent | Candidate BPO | Acceptance condition |
|---|---|---|---|
| CS09 | Commission request contains several product variants | Quote quantities and specifications per variant; carry accepted lines to delivery | Correct product mix and quantities agreed |
| CS10 | Supplier receives a reference design in the request | Provide agreed reference assets and access scope within order; do not expose unrelated files | Supplier has necessary inputs without extra access |
| CS11 | Supplier wants clarification about packaging requirements | Contextual question and authorized specification revision if required | Final accepted requirements are identifiable |
| CS12 | Final product has approved design but inaccurate color | Record exact affected variant and acceptance decision; correct only agreed issue | No silent acceptance of incorrect specification |
| CS13 | Supplier delivers completed goods in several cartons | Record shipment and ordered-line quantities, not internal factory progress | Each carton/line can be reconciled at receipt |
| CS14 | Supplier asks for extension before deadline | Request revised delivery date; Admin assesses effect and approves or rejects | Original deadline remains unless authorized change |
| CS15 | Supplier delivers finished merchandise with product photos | Reuse accepted images/specifications for retail preparation subject to usage rights | Admin does not recreate valid metadata; no automatic public release |
| CS16 | Supplier receives cancellation request after accepting order | Resolve contractual cancellation terms and outstanding financial obligation | No assumed free cancellation or erased history |
| CS17 | Admin requests repeat commission of previous design | Reuse permitted prior specifications and rights evidence, revalidate current cost and rights | New order has current accepted terms and valid authorization |
| CS18 | Supplier has completed orders and one awaiting correction | Action-focused order view with relevant history on demand | Outstanding correction distinguishable from completed deliveries |

## ME-AD Department Administrator
| ID | Scenario / intent | Candidate BPO | Acceptance condition |
|---|---|---|---|
| DA17 | Admin receives identical products from two suppliers | Resolve product identity and retain separate purchase cost, source and lot evidence as needed | No duplicate retail item solely from source; provenance retained |
| DA18 | A product is sold in a bundle as well as individual units | Define bundle composition and stock commitments if bundle policy adopted | Selling bundle does not overcommit constituent stock |
| DA19 | Admin wants to update selling prices for several variants | Validate and preview bulk changes, effective dates and affected offers; preserve existing order terms | Only selected offers change and historical prices remain intact |
| DA20 | A stock count happens while orders are being packed | Coordinate count cutoff and movements; reconcile concurrent changes | No double counting of moved or allocated inventory |
| DA21 | Admin wants to locate physical goods quickly | Provide location references where actual storage arrangement warrants; no mandatory warehouse complexity | Correct stock can be located using actual physical organization |
| DA22 | Admin needs to prepare 30 orders with overlapping SKUs | Group picking where practical, maintain per-order allocation and packing checks | Correct items reach each order; no cross-order mixing |
| DA23 | Shipment label contains corrected address after order confirmation | Authorize permitted change before carrier handover; regenerate label and reconcile old reference | Only correct active label is used; no duplicate dispatch |
| DA24 | Admin notices product safety issue after sales | Identify affected product/lot and orders; restrict future sale, assess applicable remedy and notification | Affected obligations traceable without exposing unrelated buyer records |
| DA25 | Return request includes multiple items with different eligibility | Assess each affected line independently, calculate authorized resolution | Eligible and ineligible lines not incorrectly grouped |
| DA26 | Admin wants to see why stock is unavailable despite on-hand quantity | Explain reserved, allocated, quarantined and other non-sellable quantities with linked evidence | Available stock calculation reconciles without ambiguous counts |
