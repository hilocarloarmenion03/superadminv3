# Data architecture diagrams — logical ERDs
2026-12-11 | Read oltp.md and dimensional.md for full attributes, constraints and scope. These are selected relationship slices for academic explanation, not complete physical DDL. PK/FK markings show logical references; dimensions on separate facts retain independent grain. Cross-department references are verified namespaced references rather than cross-database FKs.

## OLTP: commerce and historical price
```mermaid
erDiagram
 ACCOUNT ||--o{ CUSTOMER_ORDER : places
 CUSTOMER_ORDER ||--|{ ORDER_LINE : contains
 OFFER ||--|{ OFFER_VERSION : versions
 OFFER_VERSION ||--o{ ORDER_LINE : accepted_as
 SKU ||--o{ OFFER_VERSION : sold_as
 ORDER_LINE ||--o{ SHIPMENT_LINE : fulfills
 ORDER_LINE ||--o{ FINANCIAL_OBLIGATION : establishes
 FINANCIAL_OBLIGATION ||--o{ MONEY_ALLOCATION : settled_by
 MONEY_EVENT ||--o{ MONEY_ALLOCATION : apportions
 ORDER_LINE ||--o{ CANCELLATION_LINE : cancels
 SHIPMENT_LINE ||--o{ RETURN_LINE : returned
 ACCOUNT {
  string account_id PK
  string department
 }
 CUSTOMER_ORDER {
  string order_id PK
  string account_id FK
  datetime accepted_at
 }
 ORDER_LINE {
  string line_id PK
  string order_id FK
  string offer_version_id FK
  int quantity
  bigint unit_price_minor
  bigint net_minor
 }
 OFFER_VERSION {
  string version_id PK
  string offer_id FK
  string sku_id FK
  bigint price_minor
  datetime effective_from
  datetime effective_to
 }
 MONEY_EVENT {
  string money_id PK
  bigint signed_minor
  datetime effective_at
 }
 MONEY_ALLOCATION {
  string allocation_id PK
  string money_id FK
  string obligation_id FK
  bigint applied_minor
 }
```
Physical-commerce slice only; digital offers instead use exact reading-unit membership. No current offer join to recalculate order amount.

## Star: fulfilled retail sales
```mermaid
erDiagram
 DIM_DATE ||--o{ FACT_FULFILLED_SALE : fulfillment_date
 DIM_CUSTOMER ||--o{ FACT_FULFILLED_SALE : customer
 DIM_SKU ||--o{ FACT_FULFILLED_SALE : variant
 DIM_OFFER_VERSION ||--o{ FACT_FULFILLED_SALE : historical_terms
 DIM_DEPARTMENT ||--o{ FACT_FULFILLED_SALE : department
 DIM_CURRENCY ||--o{ FACT_FULFILLED_SALE : currency
 DIM_SOURCE ||--o{ FACT_FULFILLED_SALE : lineage
 FACT_FULFILLED_SALE {
  string sale_event_key PK
  int fulfillment_date_key FK
  int customer_sk FK
  int sku_sk FK
  int offer_version_sk FK
  int department_sk FK
  int currency_sk FK
  int source_sk FK
  string order_line_id
  int fulfilled_qty
  bigint net_minor
  bigint cost_minor
 }
 DIM_DATE {
  int date_key PK
  int year
  int quarter
  int month
  int day
 }
 DIM_CUSTOMER {
  int customer_sk PK
  string scoped_customer_bk
 }
 DIM_SKU {
  int sku_sk PK
  string sku_bk
  string product_name
  string subtype
  string type
  datetime valid_from
  datetime valid_to
 }
```
Grain one actual eligible fulfillment event for line/quantity; order date also retained as separate date role in full model. Sales adjustments separate F10. Customer and SKU SK indicate applicable historical member; stable customer BK used for distinct ranking.

## Snowflake: strict product category alternative
```mermaid
erDiagram
 DIM_TYPE ||--o{ DIM_SUBTYPE : contains
 DIM_SUBTYPE ||--o{ DIM_PRODUCT_VERSION : classifies
 DIM_PRODUCT_VERSION ||--o{ DIM_SKU_VERSION : groups
 DIM_SKU_VERSION ||--o{ FACT_FULFILLED_SALE : variant
 DIM_DATE ||--o{ FACT_FULFILLED_SALE : date
 DIM_CUSTOMER ||--o{ FACT_FULFILLED_SALE : customer
 DIM_TYPE {
  int type_sk PK
  string label
 }
 DIM_SUBTYPE {
  int subtype_sk PK
  int type_sk FK
  string label
 }
 DIM_PRODUCT_VERSION {
  int product_sk PK
  string product_bk
  int subtype_sk FK
  datetime valid_from
  datetime valid_to
 }
 DIM_SKU_VERSION {
  int sku_sk PK
  string sku_bk
  int product_sk FK
 }
 FACT_FULFILLED_SALE {
  string sale_event_key PK
  int sku_sk FK
  int customer_sk FK
  int fulfillment_date_key FK
  bigint net_minor
 }
```
Only if each product version belongs to exactly one subtype and subtype to one type. Product historical version key retains historical category. Compare same fact rows and sums with flattened star; no duplicate production warehouse. If actual classification is multi-valued, use effective bridge instead, or demonstrate date snowflake.

## Galaxy / fact constellation
```mermaid
erDiagram
 DIM_DATE ||--o{ FACT_FULFILLED_SALE : fulfills
 DIM_DATE ||--o{ FACT_STOCK_SNAPSHOT : cutoff
 DIM_DATE ||--o{ FACT_STOCK_MOVEMENT : moves
 DIM_DATE ||--o{ FACT_MONEY_EVENT : confirmed
 DIM_DEPARTMENT ||--o{ FACT_FULFILLED_SALE : scope
 DIM_DEPARTMENT ||--o{ FACT_STOCK_SNAPSHOT : scope
 DIM_DEPARTMENT ||--o{ FACT_STOCK_MOVEMENT : scope
 DIM_DEPARTMENT ||--o{ FACT_MONEY_EVENT : scope
 DIM_SKU ||--o{ FACT_FULFILLED_SALE : variant
 DIM_SKU ||--o{ FACT_STOCK_SNAPSHOT : variant
 DIM_SKU ||--o{ FACT_STOCK_MOVEMENT : variant
 DIM_CUSTOMER ||--o{ FACT_FULFILLED_SALE : customer
 DIM_STOCK_SCOPE ||--o{ FACT_STOCK_SNAPSHOT : custody
 DIM_STOCK_SCOPE ||--o{ FACT_STOCK_MOVEMENT : custody
 DIM_CURRENCY ||--o{ FACT_MONEY_EVENT : currency
 DIM_CURRENCY ||--o{ FACT_FULFILLED_SALE : currency
```
Fact Sales = eligible fulfillment event; Fact Stock Snapshot = SKU/scope/cutoff; Fact Movement = actual movement; Fact Money = verified money event. No raw fact-to-fact joins. SKU not forced onto money event. Common date/department/currency must use compatible date roles and independent aggregates.

## Anime engagement star
```mermaid
erDiagram
 DIM_DATE ||--o{ FACT_WATCH_SESSION : qualifies_on
 DIM_CUSTOMER ||--o{ FACT_WATCH_SESSION : subscriber
 DIM_ANIME_EPISODE ||--o{ FACT_WATCH_SESSION : episode
 DIM_ASSET_VERSION ||--o{ FACT_WATCH_SESSION : media
 DIM_METRIC_RULE ||--o{ FACT_WATCH_SESSION : qualification
 DIM_DEPARTMENT ||--o{ FACT_WATCH_SESSION : scope
 FACT_WATCH_SESSION {
  string session_key PK
  int date_key FK
  int customer_sk FK
  int episode_sk FK
  int asset_version_sk FK
  int rule_sk FK
  int view_count
  int completion_eligible
  int completed
 }
 DIM_ANIME_EPISODE {
  int episode_sk PK
  string title_bk
  string title
  string season
  string episode
 }
```
Roll-up distinct stable customer keys, not sum child distinct counts. Actual watch duration F22 separate date segment grain. Plan billing/earned/cash facts separate, no title revenue inferred.
