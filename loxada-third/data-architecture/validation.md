# Data architecture validation — isolated SQL proof
2026-12-11 | SQLite 3.46.1, in-memory database, synthetic data only. Run demo.sql on a NEW empty SQLite database. This is a pedagogical SQL subset, not deployment DDL, a full cube engine, or full ETL implementation. Local execution independently checked 14 results; the SQL fixture was saved in the third branch.

| Check | Observed result |
|---|---|
| Accepted order vs fulfilled sales | ₱7,250 accepted; ₱6,750 fulfilled |
| Cancelled L6 old vs current offer | ₱500 accepted; ₱650 current |
| Cancelled line lifetime cash | ₱0 |
| Cancelled line fulfillment | 0 sale facts |
| Cash periods | November +₱7,250; December -₱500; December refund ₱500 |
| Customer rankings | C1 ₱3,500 rank 1; C2/C5 ₱1,200 rank 2; C3 ₱850 rank 4; C4 ₱0 rank 5 |
| Lowest purchaser in fixture | C3 ₱850 |
| Anime roll-up | 7 views, 3 distinct viewers |
| Episode distinct viewers | E1=3, E2=2 |
| Star vs normalized category snowflake | Both Accessories ₱4,350 and Books ₱2,400 |
| Historical SCD classification | FIG remains Accessories for November fulfillment, not December Collectibles |
| Replay of load statements | 6 order facts, 5 sale facts, 7 cash events, 1 cancellation, unchanged |
| Invalid line | BAD quarantined: accepted price mismatch |
| Invalid line excluded | 0 order fact for BAD |

Fixture assumes complete known November customer population, positive fulfilled purchases, one delivery per line, no partial returns or discounts, date-only Manila fixtures, fixed PHP scope and prequalified viewing sessions. The positive-amount lowest purchaser query is valid only for this fixture; general population logic uses actual acquisition evidence, including zero-priced/negative adjustments where applicable. The simplified load uses immutable synthetic records and ON CONFLICT DO NOTHING; it does not implement general correction/upsert, full dimension coverage, duplicate mismatched payload detection, source checkpoint, concurrent operations or payment verification. The source_delivery filter is valid for fixture cancellation-before-fulfillment only, not a general cancellation/return rule. Anime fixture is directly inserted, not operational ETL. These limitations are not the production design. The 14 checks establish selected arithmetic/SQL behavior, not full test suite coverage. Actual provider and warehouse engine, permissions, operational writes, incremental correction, interactive cube, BI tool, production and full 730-scenario tests remain pending.

## Reproduce
Use Python standard-library sqlite3 (or SQLite CLI for manual query output). See verify_demo.py for assertions. Currency output from SQL is integer centavos. This demonstration illustrates CLO03/CLO05/CLO06 and a small part of CLO04; actual full academic project evidence AC01–AC11 remains to be completed.
