"""Run the isolated SQLite architecture proof; no external services."""
import sqlite3
from pathlib import Path

sql = Path(__file__).with_name("demo.sql").read_text()
db = sqlite3.connect(":memory:")
db.executescript(sql)
load = sql.split("-- LOAD BEGIN:")[1].split("\n", 1)[1].split("-- LOAD END")[0]
checks = []
def query(q):
    return db.execute(q).fetchall()
def check(name, actual, expected):
    assert actual == expected, (name, actual, expected)
    checks.append(name)
    print("PASS", name, actual)

check("order vs fulfilled totals",query("SELECT (SELECT SUM(accepted) FROM fact_order),(SELECT SUM(net_minor) FROM fact_sale)"),[(725000,675000)])
check("cancelled L6 historical price and current price",query("SELECT accepted,(SELECT price FROM src_offer WHERE version='V2') FROM fact_order WHERE line='L6'"),[(50000,65000)])
check("cancelled line cash",query("SELECT SUM(signed_minor) FROM fact_cash WHERE line='L6'"),[(0,)])
check("cancelled line no fulfillment",query("SELECT COUNT(*) FROM fact_sale WHERE line='L6'"),[(0,)])
check("cash periods",query("SELECT * FROM cube_cash_month ORDER BY month"),[("2026-11",725000,0,725000),("2026-12",0,50000,-50000)])
check("customer ranks",query("SELECT bk,amount,RANK() OVER(ORDER BY amount DESC) FROM cube_customer ORDER BY 3,bk"),[("C1",350000,1),("C2",120000,2),("C5",120000,2),("C3",85000,4),("C4",0,5)])
check("lowest purchaser",query("SELECT bk,amount FROM cube_customer WHERE amount>0 ORDER BY amount LIMIT 1"),[("C3",85000)])
check("distinct viewers",query("SELECT COUNT(*),COUNT(DISTINCT customer) FROM fact_watch"),[(7,3)])
check("episode distinct viewers",query("SELECT episode,COUNT(DISTINCT customer) FROM fact_watch GROUP BY episode ORDER BY episode"),[("E1",3),("E2",2)])
check("star snowflake equality",query("SELECT s.category,SUM(net_minor) FROM fact_sale JOIN dim_sku s ON s.sk=fact_sale.sku_sk GROUP BY s.category ORDER BY s.category"),query("SELECT c.category,SUM(net_minor) FROM fact_sale JOIN snow_sku s ON s.sk=fact_sale.sku_sk JOIN dim_category c ON c.category=s.category GROUP BY c.category ORDER BY c.category"))
check("historical SCD classification",query("SELECT DISTINCT s.category FROM fact_sale f JOIN dim_sku s ON s.sk=f.sku_sk WHERE s.bk='FIG'"),[("Accessories",)])
db.executescript(load)
check("replay counts",query("SELECT (SELECT COUNT(*) FROM fact_order),(SELECT COUNT(*) FROM fact_sale),(SELECT COUNT(*) FROM fact_cash),(SELECT COUNT(*) FROM fact_cancel)"),[(6,5,7,1)])
db.execute("INSERT INTO src_line VALUES ('BAD','C1','V1','2026-11-10',1,99999)")
db.executescript(load)
check("quality reject",query("SELECT * FROM quality_issue"),[("BAD","accepted price mismatch")])
check("invalid line not loaded",query("SELECT COUNT(*) FROM fact_order WHERE line='BAD'"),[(0,)])
print("SQLite", sqlite3.sqlite_version, "PASS", len(checks))
