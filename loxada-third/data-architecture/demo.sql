-- Isolated SQLite educational proof; synthetic values in integer centavos.
-- Run on a NEW empty database. Not production DDL or a live payment integration.
PRAGMA foreign_keys=ON;
CREATE TABLE src_customer(id TEXT PRIMARY KEY, registered TEXT NOT NULL);
CREATE TABLE src_offer(version TEXT PRIMARY KEY, sku TEXT NOT NULL, price INTEGER NOT NULL, effective TEXT NOT NULL);
CREATE TABLE src_line(id TEXT PRIMARY KEY, customer TEXT NOT NULL REFERENCES src_customer, version TEXT NOT NULL REFERENCES src_offer, day TEXT NOT NULL, qty INTEGER NOT NULL CHECK(qty>0), accepted INTEGER NOT NULL);
CREATE TABLE src_delivery(id TEXT PRIMARY KEY, line TEXT NOT NULL UNIQUE REFERENCES src_line, day TEXT NOT NULL);
CREATE TABLE src_cancel(id TEXT PRIMARY KEY, line TEXT NOT NULL REFERENCES src_line, day TEXT NOT NULL);
CREATE TABLE src_money(id TEXT PRIMARY KEY, line TEXT NOT NULL REFERENCES src_line, day TEXT NOT NULL, kind TEXT NOT NULL, signed_minor INTEGER NOT NULL);
INSERT INTO src_customer VALUES ('C1','2026-10-01'),('C2','2026-10-01'),('C3','2026-10-01'),('C4','2026-10-01'),('C5','2026-10-01');
INSERT INTO src_offer VALUES ('V1','FIG',50000,'2026-11-01'),('V2','FIG',65000,'2026-11-12'),('V3','BOOK',120000,'2026-11-01'),('V4','PIN',85000,'2026-11-01');
INSERT INTO src_line VALUES ('L1','C1','V1','2026-11-10',4,200000),('L2','C1','V1','2026-11-10',3,150000),('L3','C2','V3','2026-11-11',1,120000),('L4','C3','V4','2026-11-11',1,85000),('L5','C5','V3','2026-11-11',1,120000),('L6','C4','V1','2026-11-10',1,50000);
INSERT INTO src_delivery VALUES ('D1','L1','2026-11-11'),('D2','L2','2026-11-11'),('D3','L3','2026-11-12'),('D4','L4','2026-11-12'),('D5','L5','2026-11-12');
INSERT INTO src_cancel VALUES ('X1','L6','2026-11-14');
INSERT INTO src_money SELECT 'P'||id,id,day,'charge',accepted FROM src_line;
INSERT INTO src_money VALUES ('R6','L6','2026-12-02','refund',-50000);
-- Dimensional warehouse subset. Fixed single-department PHP scope for this proof.
CREATE TABLE dim_customer(sk INTEGER PRIMARY KEY,bk TEXT NOT NULL UNIQUE,registered TEXT NOT NULL);
CREATE TABLE dim_date(day TEXT PRIMARY KEY,year INTEGER,quarter INTEGER,month INTEGER);
CREATE TABLE dim_sku(sk INTEGER PRIMARY KEY,bk TEXT NOT NULL,category TEXT NOT NULL,valid_from TEXT NOT NULL,valid_to TEXT NOT NULL,UNIQUE(bk,valid_from));
CREATE TABLE dim_offer(version TEXT PRIMARY KEY,price INTEGER NOT NULL);
CREATE TABLE fact_order(line TEXT PRIMARY KEY,customer_sk INTEGER REFERENCES dim_customer,sku_sk INTEGER REFERENCES dim_sku,version TEXT REFERENCES dim_offer,day TEXT REFERENCES dim_date,accepted INTEGER NOT NULL);
CREATE TABLE fact_sale(event TEXT PRIMARY KEY,line TEXT NOT NULL UNIQUE,customer_sk INTEGER REFERENCES dim_customer,sku_sk INTEGER REFERENCES dim_sku,version TEXT REFERENCES dim_offer,day TEXT REFERENCES dim_date,net_minor INTEGER NOT NULL);
CREATE TABLE fact_cash(event TEXT PRIMARY KEY,line TEXT NOT NULL,day TEXT REFERENCES dim_date,kind TEXT,signed_minor INTEGER);
CREATE TABLE fact_cancel(event TEXT PRIMARY KEY,line TEXT,day TEXT REFERENCES dim_date);
CREATE TABLE quality_issue(source_id TEXT PRIMARY KEY,reason TEXT NOT NULL);
INSERT INTO dim_sku VALUES (1,'FIG','Accessories','2026-11-01','2026-12-01'),(2,'FIG','Collectibles','2026-12-01','9999-12-31'),(3,'BOOK','Books','2026-11-01','9999-12-31'),(4,'PIN','Accessories','2026-11-01','9999-12-31');
INSERT INTO dim_customer(bk,registered) SELECT id,registered FROM src_customer;
INSERT INTO dim_offer SELECT version,price FROM src_offer;
WITH RECURSIVE days(d) AS (SELECT '2026-11-01' UNION ALL SELECT date(d,'+1 day') FROM days WHERE d<'2026-12-31') INSERT INTO dim_date SELECT d,CAST(strftime('%Y',d) AS INTEGER),(CAST(strftime('%m',d) AS INTEGER)-1)/3+1,CAST(strftime('%m',d) AS INTEGER) FROM days;
-- LOAD BEGIN: repeatable load of this immutable fixture, not a general correction pipeline.
INSERT INTO quality_issue SELECT l.id,'accepted price mismatch' FROM src_line l JOIN src_offer o ON o.version=l.version WHERE l.accepted<>l.qty*o.price ON CONFLICT(source_id) DO NOTHING;
INSERT INTO fact_order SELECT l.id,c.sk,s.sk,l.version,l.day,l.accepted FROM src_line l JOIN dim_customer c ON c.bk=l.customer JOIN src_offer o ON o.version=l.version JOIN dim_sku s ON s.bk=o.sku AND l.day>=s.valid_from AND l.day<s.valid_to WHERE l.accepted=l.qty*o.price ON CONFLICT(line) DO NOTHING;
INSERT INTO fact_sale SELECT d.id,f.line,f.customer_sk,s.sk,f.version,d.day,f.accepted FROM src_delivery d JOIN fact_order f ON f.line=d.line JOIN dim_sku prior ON prior.sk=f.sku_sk JOIN dim_sku s ON s.bk=prior.bk AND d.day>=s.valid_from AND d.day<s.valid_to WHERE NOT EXISTS(SELECT 1 FROM src_cancel x WHERE x.line=d.line) ON CONFLICT(event) DO NOTHING;
INSERT INTO fact_cash SELECT id,line,day,kind,signed_minor FROM src_money WHERE 1=1 ON CONFLICT(event) DO NOTHING;
INSERT INTO fact_cancel SELECT id,line,day FROM src_cancel WHERE 1=1 ON CONFLICT(event) DO NOTHING;
-- LOAD END
CREATE VIEW cube_customer AS SELECT c.bk,COALESCE(SUM(f.net_minor),0) AS amount FROM dim_customer c LEFT JOIN fact_sale f ON f.customer_sk=c.sk AND f.day>='2026-11-01' AND f.day<'2026-12-01' WHERE c.registered<'2026-12-01' GROUP BY c.bk;
CREATE VIEW cube_cash_month AS SELECT substr(day,1,7) month,SUM(CASE WHEN kind='charge' THEN signed_minor ELSE 0 END) collected,SUM(CASE WHEN kind='refund' THEN -signed_minor ELSE 0 END) refunded,SUM(signed_minor) net FROM fact_cash GROUP BY substr(day,1,7);
-- Snowflake equivalent of flattened category: strict one-parent classification.
CREATE TABLE dim_category(category TEXT PRIMARY KEY);
INSERT INTO dim_category SELECT DISTINCT category FROM dim_sku;
CREATE TABLE snow_sku(sk INTEGER PRIMARY KEY,bk TEXT,category TEXT REFERENCES dim_category);
INSERT INTO snow_sku SELECT sk,bk,category FROM dim_sku;
-- Anime qualified session fixture; unique viewers must roll up by stable customer.
CREATE TABLE fact_watch(session TEXT PRIMARY KEY,episode TEXT,title TEXT,customer TEXT,day TEXT);
INSERT INTO fact_watch VALUES ('S1','E1','T1','U1','2026-11-10'),('S2','E1','T1','U1','2026-11-11'),('S3','E1','T1','U2','2026-11-11'),('S4','E1','T1','U3','2026-11-11'),('S5','E2','T1','U1','2026-11-12'),('S6','E2','T1','U3','2026-11-12'),('S7','E2','T1','U3','2026-11-13');
-- Queries: slice/dice, rank (ties), roll-up, pivot and snowflake comparison.
SELECT * FROM cube_cash_month ORDER BY month;
SELECT bk,amount,RANK() OVER(ORDER BY amount DESC) AS rank FROM cube_customer ORDER BY rank,bk;
SELECT bk,amount FROM cube_customer WHERE amount>0 ORDER BY amount,bk LIMIT 1;
SELECT episode,COUNT(*) views,COUNT(DISTINCT customer) viewers FROM fact_watch GROUP BY episode;
SELECT title,COUNT(*) views,COUNT(DISTINCT customer) viewers FROM fact_watch GROUP BY title;
SELECT s.category,SUM(f.net_minor) FROM fact_sale f JOIN dim_sku s ON s.sk=f.sku_sk WHERE f.day>='2026-11-01' AND f.day<'2026-12-01' GROUP BY s.category;
SELECT c.category,SUM(f.net_minor) FROM fact_sale f JOIN snow_sku s ON s.sk=f.sku_sk JOIN dim_category c ON c.category=s.category WHERE f.day>='2026-11-01' AND f.day<'2026-12-01' GROUP BY c.category;
SELECT c.bk,SUM(CASE WHEN s.bk='FIG' THEN f.net_minor ELSE 0 END) figure,SUM(CASE WHEN s.bk='BOOK' THEN f.net_minor ELSE 0 END) book,SUM(CASE WHEN s.bk='PIN' THEN f.net_minor ELSE 0 END) pin FROM fact_sale f JOIN dim_customer c ON c.sk=f.customer_sk JOIN dim_sku s ON s.sk=f.sku_sk GROUP BY c.bk;
