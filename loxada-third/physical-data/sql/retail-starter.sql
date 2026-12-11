-- PostgreSQL 17 physical starter: isolated database ONLY.
-- Partial vertical retail slice. No auth adapter, grants to runtime, production migration or live payments.
-- Execute only after review on new disposable DB; no DROP or seed of existing system.
BEGIN;
CREATE SCHEMA third_identity;
CREATE SCHEMA third_retail;
CREATE SCHEMA third_integration;
CREATE SCHEMA third_dw;
REVOKE ALL ON SCHEMA third_identity, third_retail, third_integration, third_dw FROM PUBLIC;
CREATE TABLE third_identity.account (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
 department text NOT NULL CHECK (department IN ('HQ','ML','AN','ME')),
 auth_principal uuid NOT NULL,
 created_at timestamptz NOT NULL,
 state text NOT NULL CHECK(state IN ('pending','active','restricted','closed')),
 UNIQUE(department,auth_principal), UNIQUE(department,id)
);
-- Actual customer subtype, not arbitrary account; provisioning command must verify role/grant.
CREATE TABLE third_identity.customer (
 department text NOT NULL CHECK(department IN ('ML','AN','ME')),
 account_id uuid NOT NULL, eligible_from timestamptz NOT NULL,
 PRIMARY KEY(department,account_id),
 FOREIGN KEY(department,account_id) REFERENCES third_identity.account(department,id) ON DELETE RESTRICT
);
CREATE TABLE third_retail.sku (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), department text NOT NULL CHECK(department IN ('ML','ME')),
 code text NOT NULL, label text NOT NULL CHECK(length(trim(label))>0),
 UNIQUE(department,id), UNIQUE(department,code)
);
CREATE TABLE third_retail.offer (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), department text NOT NULL,
 sku_id uuid NOT NULL, UNIQUE(department,id), UNIQUE(department,id,sku_id),
 FOREIGN KEY(department,sku_id) REFERENCES third_retail.sku(department,id)
);
CREATE TABLE third_retail.offer_version (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), department text NOT NULL,
 offer_id uuid NOT NULL, sku_id uuid NOT NULL, version integer NOT NULL CHECK(version>0),
 valid_from timestamptz NOT NULL, valid_to timestamptz,
 price_minor bigint NOT NULL CHECK(price_minor>=0), currency text NOT NULL CHECK(currency='PHP'),
 CHECK(valid_to IS NULL OR valid_to>valid_from), UNIQUE(offer_id,version),
 UNIQUE(department,id,sku_id,price_minor,currency),
 FOREIGN KEY(department,offer_id,sku_id) REFERENCES third_retail.offer(department,id,sku_id)
);
-- Nonoverlapping effective versions: serialize on offer row in authorized command;
-- add reviewed GiST exclusion if btree_gist available. This draft does not enforce it alone.
CREATE TABLE third_retail.customer_order (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), department text NOT NULL CHECK(department IN ('ME','ML')),
 customer_id uuid NOT NULL, operation_key uuid NOT NULL, accepted_at timestamptz NOT NULL,
 currency text NOT NULL CHECK(currency='PHP'),
 UNIQUE(department,id), UNIQUE(department,id,currency), UNIQUE(department,customer_id,operation_key),
 FOREIGN KEY(department,customer_id) REFERENCES third_identity.customer(department,account_id)
);
CREATE TABLE third_retail.order_line (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), department text NOT NULL,
 order_id uuid NOT NULL, sku_id uuid NOT NULL, offer_version_id uuid NOT NULL,
 quantity bigint NOT NULL CHECK(quantity>0),
 unit_price_minor bigint NOT NULL CHECK(unit_price_minor>=0),
 discount_minor bigint NOT NULL CHECK(discount_minor>=0),
 net_minor bigint NOT NULL CHECK(net_minor>=0),
 currency text NOT NULL CHECK(currency='PHP'),
 CHECK(net_minor::numeric=quantity::numeric*unit_price_minor::numeric-discount_minor::numeric),
 UNIQUE(department,id), UNIQUE(department,id,sku_id),
 FOREIGN KEY(department,order_id,currency) REFERENCES third_retail.customer_order(department,id,currency),
 FOREIGN KEY(department,offer_version_id,sku_id,unit_price_minor,currency)
 REFERENCES third_retail.offer_version(department,id,sku_id,price_minor,currency)
);
CREATE TABLE third_retail.stock_position (
 department text NOT NULL, sku_id uuid NOT NULL,
 eligible_on_hand bigint NOT NULL CHECK(eligible_on_hand>=0),
 reserved bigint NOT NULL CHECK(reserved>=0), allocated bigint NOT NULL CHECK(allocated>=0),
 CHECK(reserved::numeric+allocated::numeric<=eligible_on_hand),
 PRIMARY KEY(department,sku_id), FOREIGN KEY(department,sku_id) REFERENCES third_retail.sku(department,id)
);
CREATE TABLE third_retail.stock_claim (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), department text NOT NULL,
 order_line_id uuid NOT NULL, sku_id uuid NOT NULL, qty bigint NOT NULL CHECK(qty>0),
 state text NOT NULL CHECK(state IN ('reserved','allocated','released','dispatched')),
 expires_at timestamptz NOT NULL, UNIQUE(department,order_line_id),
 FOREIGN KEY(department,order_line_id,sku_id) REFERENCES third_retail.order_line(department,id,sku_id),
 FOREIGN KEY(department,sku_id) REFERENCES third_retail.stock_position(department,sku_id)
);
-- One order line/claim in this subset. Full model supports partial quantities, checkout-before-order claims.
-- Caller must authorize current account/offer and maintain claim/stock in same transaction.
-- Cross-row reconciliation of balances, movement and receipts remains implementation work.
CREATE TABLE third_retail.money_event (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), department text NOT NULL,
 order_line_id uuid NOT NULL, provider_namespace text NOT NULL,
 provider_effect_id text NOT NULL, occurred_at timestamptz NOT NULL,
 kind text NOT NULL CHECK(kind IN ('charge','refund')),
 signed_minor bigint NOT NULL, currency text NOT NULL CHECK(currency='PHP'),
 original_charge_id uuid,
 CHECK((kind='charge' AND signed_minor>0 AND original_charge_id IS NULL)
 OR (kind='refund' AND signed_minor<0 AND original_charge_id IS NOT NULL)),
 UNIQUE(provider_namespace,provider_effect_id), UNIQUE(department,order_line_id,id),
 FOREIGN KEY(department,order_line_id) REFERENCES third_retail.order_line(department,id),
 FOREIGN KEY(department,order_line_id,original_charge_id)
 REFERENCES third_retail.money_event(department,order_line_id,id)
);
-- Verified provider only, not client insert; refund cap/original charge type via locked command,
-- not enforced by FK alone. Full financial allocation model follows logical architecture.
CREATE TABLE third_retail.fulfillment_event (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), department text NOT NULL,
 order_line_id uuid NOT NULL, delivered_at timestamptz NOT NULL,
 delivered_qty bigint NOT NULL CHECK(delivered_qty>0), effect_key uuid NOT NULL UNIQUE,
 FOREIGN KEY(department,order_line_id) REFERENCES third_retail.order_line(department,id)
);
CREATE TABLE third_retail.cancellation_event (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), department text NOT NULL,
 order_line_id uuid NOT NULL, cancelled_qty bigint NOT NULL CHECK(cancelled_qty>0),
 cancelled_at timestamptz NOT NULL, effect_key uuid NOT NULL UNIQUE,
 FOREIGN KEY(department,order_line_id) REFERENCES third_retail.order_line(department,id)
);
-- Fulfillment/cancellation cumulative qty, stock claim, money, actor and actual timestamps
-- checked in transaction routines (not implemented in starter).
CREATE TABLE third_integration.outbox (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), source_namespace text NOT NULL,
 business_effect_key text NOT NULL, schema_version integer NOT NULL CHECK(schema_version>0),
 event_type text NOT NULL, occurred_at timestamptz NOT NULL,
 recorded_at timestamptz NOT NULL DEFAULT clock_timestamp(),
 payload jsonb NOT NULL CHECK(jsonb_typeof(payload)='object'),
 UNIQUE(source_namespace,business_effect_key)
);
CREATE TABLE third_integration.consumer_receipt (
 consumer_scope text NOT NULL, source_namespace text NOT NULL, event_id uuid NOT NULL,
 applied_at timestamptz NOT NULL DEFAULT clock_timestamp(),
 PRIMARY KEY(consumer_scope,source_namespace,event_id)
);
CREATE TABLE third_dw.dim_date (
 date_key integer PRIMARY KEY, calendar_date date NOT NULL UNIQUE,
 year integer NOT NULL, quarter smallint NOT NULL CHECK(quarter BETWEEN 1 AND 4),
 month smallint NOT NULL CHECK(month BETWEEN 1 AND 12), day smallint NOT NULL CHECK(day BETWEEN 1 AND 31)
);
CREATE TABLE third_dw.dim_customer (
 customer_sk bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 department text NOT NULL, customer_bk text NOT NULL,
 valid_from timestamptz NOT NULL, valid_to timestamptz,
 CHECK(valid_to IS NULL OR valid_to>valid_from), UNIQUE(department,customer_bk,valid_from),
 UNIQUE(department,customer_sk)
);
CREATE TABLE third_dw.dim_sku (
 sku_sk bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY, department text NOT NULL,
 sku_bk text NOT NULL, product_label text NOT NULL, category text,
 valid_from timestamptz NOT NULL, valid_to timestamptz,
 CHECK(valid_to IS NULL OR valid_to>valid_from), UNIQUE(department,sku_bk,valid_from),
 UNIQUE(department,sku_sk)
);
CREATE TABLE third_dw.dim_offer (
 offer_sk bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY, department text NOT NULL,
 source_namespace text NOT NULL, offer_version_bk text NOT NULL,
 price_minor bigint NOT NULL CHECK(price_minor>=0), currency text NOT NULL CHECK(currency='PHP'),
 UNIQUE(source_namespace,offer_version_bk), UNIQUE(department,offer_sk)
);
CREATE TABLE third_dw.fact_order_line (
 source_namespace text NOT NULL, source_line_id uuid NOT NULL,
 department text NOT NULL, order_date_key integer NOT NULL REFERENCES third_dw.dim_date,
 customer_sk bigint NOT NULL, sku_sk bigint NOT NULL, offer_sk bigint NOT NULL,
 accepted_qty bigint NOT NULL CHECK(accepted_qty>0), net_minor bigint NOT NULL CHECK(net_minor>=0),
 currency text NOT NULL CHECK(currency='PHP'),
 PRIMARY KEY(source_namespace,source_line_id),
 FOREIGN KEY(department,customer_sk) REFERENCES third_dw.dim_customer(department,customer_sk),
 FOREIGN KEY(department,sku_sk) REFERENCES third_dw.dim_sku(department,sku_sk),
 FOREIGN KEY(department,offer_sk) REFERENCES third_dw.dim_offer(department,offer_sk)
);
CREATE TABLE third_dw.fact_fulfilled_sale (
 source_namespace text NOT NULL, source_event_id uuid NOT NULL, source_line_id uuid NOT NULL,
 department text NOT NULL, fulfillment_date_key integer NOT NULL REFERENCES third_dw.dim_date,
 customer_sk bigint NOT NULL, sku_sk bigint NOT NULL, offer_sk bigint NOT NULL,
 delivered_qty bigint NOT NULL CHECK(delivered_qty>0), net_minor bigint NOT NULL CHECK(net_minor>=0),
 currency text NOT NULL CHECK(currency='PHP'), PRIMARY KEY(source_namespace,source_event_id),
 FOREIGN KEY(department,customer_sk) REFERENCES third_dw.dim_customer(department,customer_sk),
 FOREIGN KEY(department,sku_sk) REFERENCES third_dw.dim_sku(department,sku_sk),
 FOREIGN KEY(department,offer_sk) REFERENCES third_dw.dim_offer(department,offer_sk)
);
CREATE TABLE third_dw.fact_money_event (
 source_namespace text NOT NULL, source_event_id uuid NOT NULL,
 department text NOT NULL, effective_date_key integer NOT NULL REFERENCES third_dw.dim_date,
 source_line_id uuid NOT NULL, kind text NOT NULL CHECK(kind IN ('charge','refund')),
 signed_minor bigint NOT NULL, currency text NOT NULL CHECK(currency='PHP'),
 CHECK((kind='charge' AND signed_minor>0) OR (kind='refund' AND signed_minor<0)),
 PRIMARY KEY(source_namespace,source_event_id)
);
CREATE INDEX order_customer_time ON third_retail.customer_order(department,customer_id,accepted_at DESC);
CREATE INDEX order_line_parent ON third_retail.order_line(department,order_id,currency);
CREATE INDEX order_line_offer ON third_retail.order_line(department,offer_version_id);
CREATE INDEX offer_sku ON third_retail.offer(department,sku_id);
CREATE INDEX cash_line_time ON third_retail.money_event(department,order_line_id,occurred_at);
CREATE INDEX sale_date_customer ON third_dw.fact_fulfilled_sale(department,fulfillment_date_key,customer_sk);
CREATE INDEX sale_date_sku ON third_dw.fact_fulfilled_sale(department,fulfillment_date_key,sku_sk);
CREATE INDEX cash_date_scope ON third_dw.fact_money_event(department,effective_date_key);
-- Deny-by-default RLS; no policies/grants until authenticated server identities and tenant scope reviewed.
-- Owner/migrator can bypass RLS, never use owner as application identity.
DO $$ DECLARE r record; BEGIN
 FOR r IN SELECT schemaname,tablename FROM pg_tables
 WHERE schemaname IN ('third_identity','third_retail','third_integration','third_dw')
 LOOP
 EXECUTE format('ALTER TABLE %I.%I ENABLE ROW LEVEL SECURITY',r.schemaname,r.tablename);
 EXECUTE format('REVOKE ALL ON TABLE %I.%I FROM PUBLIC',r.schemaname,r.tablename);
 END LOOP;
END $$;
COMMIT;
-- Intentional limitations: no runtime grants, auth policies, supplier receipt chain, exact outbox triggers,
-- offer/SCD nonoverlap enforcement, transaction functions, role checks, timestamps/approval guards,
-- full DW adjustment facts, ETL or data seed. See architecture.md and verification.md.
