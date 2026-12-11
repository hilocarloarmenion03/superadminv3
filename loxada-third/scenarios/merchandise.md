# Scenario lab — Merchandise
2026-12-11 | BPO refinement v0.2 | Desk simulation, not production QA.
Role IDs trace to ../CBP.md and ../BPO.md. E=existing BPO; R=refinement; N=new candidate, not verified missing from deployed software. Policies P05–P11/P12 apply.

## ME-BU Buyer (14)
| ID | Scenario / CBP | Coverage | Optimized behavior | Acceptance condition |
|---|---|---|---|---|
| BU01 | Wants figures from a specific anime below a budget | E | Combined category, franchise, actual price and availability filters; auto-apply | Every result meets criteria; no meaningless collection filter |
| BU02 | Same shirt has different sizes, colors and prices | E | Variant-specific image, price, sizing and availability; guide valid combination selection | Exact selected SKU and price shown before cart |
| BU03 | Searches using misspelled character name | R | Use verified aliases and relevant normalized search; do not invent associations | Relevant results, stable product identity |
| BU04 | Item sells out after adding to cart | E | Revalidate before commitment, identify affected line and offer correction without losing other items | No oversell or forced full cart restart |
| BU05 | Cart opened on another device | R | Persist eligible cart; reconcile changed offers and stock rather than silently restoring stale price | Current purchase terms confirmed before payment |
| BU06 | Buyer edits delivery address at checkout | R | Validate serviceability and recalculate delivery cost before commitment | Final payable amount and destination accurate |
| BU07 | Two buyers attempt final stock at same time | E | Atomic inventory commitment under policy; unsuccessful attempt gets valid recovery | At most eligible quantity committed; no unresolved charge |
| BU08 | Buyer double-clicks payment or refreshes | E | Idempotent purchase initiation, authoritative payment verification and retrievable order | No unintended duplicate order/charge |
| BU09 | Payment pending and browser closed | R | Account-linked checkout status; resume or reconcile, not blindly create new payment | Reopening reflects current confirmed/uncertain outcome |
| BU10 | Multi-item order ships in separate packages | R | If split fulfillment adopted, show shipment contents and item-level progress | Delivered quantities do not incorrectly complete entire order |
| BU11 | Delivery attempt fails while buyer unavailable | R | Show actual carrier outcome and applicable redelivery or resolution actions | No false delivered state |
| BU12 | Wrong size delivered | E | Start concern from exact order item and quantity; reuse evidence; request correction/replacement/refund per policy | Affected line linked to final outcome |
| BU13 | Buyer reorders old purchase after product changes | N | Resolve current SKU/offer, require confirmation of changed terms or unavailable variant | Historical order unchanged; new purchase reflects current terms |
| BU14 | Buyer saves out-of-stock item | R | Preserve saved item; optionally signal actual restock when justified, no misleading purchase button | Wishlist reflects real availability, no fake reservation |

## ME-WS Wholesale Supplier (10)
| ID | Scenario / CBP | Coverage | Optimized behavior | Acceptance condition |
|---|---|---|---|---|
| WS01 | Admin asks for 30 products from catalog | E | Reuse product and variant offerings in scoped quotation | No repeated entry of agreed specs |
| WS02 | Quantity discount applies only at minimum order | R | Structured quantity tiers, MOQ, quote validity and terms; human accepts | Accepted price corresponds to agreed quantity |
| WS03 | Supplier stock falls after quoting | R | Request revised quantity or decline before binding commitment; no silent change of accepted PO | Distinguish quote vs committed supply |
| WS04 | PO accepted, only 70 of 100 units available for first shipment | E | Record partial shipment against PO line and remaining quantity | Outstanding balance accurate; no duplicate shipment count |
| WS05 | Several products have near-identical variants | R | Stable SKU/variant mapping and shipment line verification | Correct variant received against intended line |
| WS06 | Supplier sends substitute product | N | Require explicit authorized substitution/amendment before acceptance; preserve original order | No unauthorized substitution treated as fulfilled |
| WS07 | Admin reports damaged supply | E | Line-specific evidence and response; agree replacement, credit or return as applicable | Accepted/rejected/replacement quantities reconcile |
| WS08 | Invoice covers more than accepted quantity | R | Match PO, receiving and invoice; allow contractual advances separately | Discrepancy surfaced without unsupported payment |
| WS09 | Supplier changes price for future offerings | E | Update nonbinding offering without altering past commitments | Old PO terms unchanged |
| WS10 | Supplier wants to see outstanding payments across orders | R | Scoped invoice/settlement summary with linked evidence and dispute action | Supplier can reconcile own balances only |

## ME-CS Commission Supplier (8)
| ID | Scenario / CBP | Coverage | Optimized behavior | Acceptance condition |
|---|---|---|---|---|
| CS01 | Receives request for 500 commissioned figures | E | Structured product requirements, quantity, quality, rights, deadline; supplier quotes | Request is nonbinding until authorized agreement |
| CS02 | Supplier cannot meet requested materials or date | R | Counterproposal with explicit changes, human reassessment | No silent change of specification |
| CS03 | Approved order requires finished merchandise | E | Supply order workspace with agreed deliverable and submission action; internal production abstracted | No factory/staff/task management |
| CS04 | Contractor tries to list unrelated finished products as delivery | E | Require linkage to authorized commission and scope | No orphan supply or automatic purchase |
| CS05 | Product sample required by agreement | R | Submit and accept/correct only agreed sample where required, not universal production tracking | Sample acceptance traceable; no new mandatory milestones |
| CS06 | Finished goods arrive short or defective | E | Expected vs accepted quantities; targeted correction or agreed commercial remedy | No automatic full settlement unless terms permit |
| CS07 | Commission uses protected character design | R | Verify applicable manufacturing/commercialization rights and evidence before commitment | No unauthorized production or resale |
| CS08 | Payment includes agreed advance and balance | R | Show advance and balance separately; calculate from accepted terms and actual outcome | No double payment; outstanding balance accurate |

## ME-AD Department Administrator (16)
| ID | Scenario / CBP | Coverage | Optimized behavior | Acceptance condition |
|---|---|---|---|---|
| DA01 | Demand rises quickly for one franchise | R | Analyze demand and stockout periods; compare lead times, costs and inventory position; suggest replenishment | Admin sees evidence and uncertainty; no autonomous binding PO |
| DA02 | Existing incoming shipment already covers shortage | E | Include on-order, available and committed quantities in replenishment calculation | No redundant procurement recommendation |
| DA03 | Two suppliers offer same item at different prices | R | Compare landed cost, minimum quantity, lead time, reliability and quality | Decision based on comparable actual terms |
| DA04 | HQ requests merchandise based on successful manga | E | Receive initiative/source identity, verify rights, acquire commission quote, authorize order | Trace to initiative without assuming rights |
| DA05 | Procurement goods arrive without clear PO reference | N | Quarantine unmatched receipt; identify valid obligation before inventory acceptance | No stock created from unidentified supply |
| DA06 | 100 ordered, 80 received, 10 defective | E | Record 70 accepted, 10 rejected, 20 not received; resolve remaining obligation | No sellable quantity inflation |
| DA07 | Same receipt confirmation submitted twice | E | Deduplicate receipt action and retain evidence | Inventory increases only once |
| DA08 | Physical stock count differs from system quantity | R | Record actual count, reason and authorized adjustment; reconcile related commitments | Stock correction traceable; no silent overwrite |
| DA09 | Product discontinued with unsold stock | R | Review remaining commitments and disposition; withdraw offer only as appropriate | Orders and stock not lost; valid disposition recorded |
| DA10 | Catalog product image or variant specs missing | E | Reuse supplier metadata, validate commercial readiness; block misleading listing | Customer can identify exact purchasable variant |
| DA11 | Picking finds wrong item or damaged unit | R | Verify exact SKU and quantity, reallocate if possible or resolve exception | No false packed/fulfilled state |
| DA12 | Carrier webhook arrives out of order | N | Preserve actual event history and reconcile current shipment state; do not regress valid delivered status on older event | Accurate shipment state without duplicates |
| DA13 | Order partially refunded for one product | R | Link refund to exact item/quantity and payment; retain other items' obligations | Financial and fulfillment balances consistent |
| DA14 | Returned item received damaged | E | Inspect and disposition; no automatic restock from refund or receipt | Unsellable inventory remains excluded |
| DA15 | Supplier offers credit instead of replacement | N | Reconcile agreed credit, original obligation and actual settlement separately | No fictitious goods receipt or double recovery |
| DA16 | Admin compares profit by product/month | R | Distinguish gross sales, returns, cost of goods, fees, fulfillment and contribution; show policy and incomplete costs | No conflating revenue and net profit |

## Puksaan
No independent-seller marketplace, buyer custom commission or supplier internal factory management unless CBP explicitly changes. No fake availability or public stock/catalog counts merely for display. Split shipments, COD, preorders, warranty and refund rules remain policy-dependent. Physical work must be verified, not simulated as completed. No auto purchase merely because forecasting suggests it.
