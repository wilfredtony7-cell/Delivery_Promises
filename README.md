Delivery Promises: Promise Design Drives Lateness
A SQL + Power BI supply chain analysis — why premium delivery
promises break, what it costs in late orders, and what to fix first.
Status: finished dashboard, reconciled end to end. Every number
below traces to a query in /sql and matches the Power BI cards:
65,752 orders · 36,048 late · 54.82% late.
Headline findings
The premium promise is the problem. First Class is late 95.27%
   of the time (9,602 of 10,079 orders) against 54.82% overall.
   First Class promises 1 day and averages 2.0; Second Class promises 2
   and averages 4.0 (76.72% late). Standard Class promises 4, averages
   4.0 — and is late only 38.13%. Lateness tracks how unrealistic the
   promise is, not how hard the network works.
First Class never delivers on time. Zero on-time or early orders:
   9,602 late and 477 shipping-canceled, nothing else. Excluding
   canceled orders, its late rate is 100%. The 1-day promise is not
   occasionally missed — it is never met, and it misses by exactly one
   day every time. That is a mis-set promise, not unreliable operations.
It is a shipping-mode problem, not a geography problem. Late rates
   by market sit in a narrow band (about 54–55% in every market, Pacific
   Asia highest at about 55.3%), while modes differ by about 57 points.
   The worst cell, Africa + First Class, is 96.23% late (536 of 557) —
   the same broken promise in a different place. Fixing one region would
   not move the headline; fixing the premium promise would.
Second Class is the operations problem. It is two or more days
   over promise on about 60% of orders, with varying severity — unlike
   First Class's exact one-day miss. Different cause, different fix,
   different owner.
Recommendation
Reset the First Class promise to a realistic 2 days (or stop selling it
as a 1-day service), fix Second Class operations, and treat lateness as
chronic — roughly 35–42 late orders a day — not as occasional bad weeks.
Full reasoning in docs/recommendations.md.
Evidence
Shipping mode
Orders
Late
Late rate
Avg days taken
Avg days promised
First Class
10,079
9,602
95.27%
2.0
1.0
Second Class
12,778
9,803
76.72%
4.0
2.0
Same Day
3,571
1,648
46.15%
0.5
0.0
Standard Class
39,324
14,995
38.13%
4.0
4.0
Total
65,752
36,048
54.82%


Reproduce every number: sql/02_week1_queries.sql, proved by
sql/04_reconciliation.sql. Grouped totals reconcile back to the
headline in SQL and in Power BI — same measure, no filter, same total.
<!-- SCREENSHOT: finished Power BI page, slicers cleared, cards reading
     65,752 / 36,048 / 54.82%. Colour rule: red/orange = promise breach
     (First/Second), blue = holding (Same Day/Standard, all markets).
     File: powerbi/screenshots/dashboard-final.png — added at upload. -->
How it was built
T-SQL in SQL Server (SSMS) — filtering, grouping, joins, CTEs,
  CASE bands, window functions, reconciliation (/sql)
Power BI — star-schema thinking, DAX measures built once
  (Late Orders, Late % via DIVIDE), filter context doing the slicing,
  market-by-mode matrix with heat formatting, design where colour
  means meaning: breach versus holding
Excel — the analyst's home tool; every SQL concept here maps to
  its Excel parallel (filter = WHERE, PivotTable = GROUP BY,
  PivotTable totals filter = HAVING)
Skills this project evidences
The UK BI market core — T-SQL, Power BI with DAX, data modelling,
Power Query, Excel — plus the habits that separate an analyst from a
report builder: starting from the business decision, reconciling every
grouped total back to the headline, stating the denominator, and
logging limitations instead of hiding them.
Reproduce it
Download the public DataCo Smart Supply Chain dataset (see
   data/README.md for source and build steps). The raw data is not
   committed — it is public, but it is not this project's to republish.
Run sql/01_setup.sql in SSMS and verify: 65,752 orders ·
   36,048 late (54.82%) · First Class 9,602 of 10,079 late (95.27%).
Run the queries in /sql in order; run
   sql/04_reconciliation.sql to prove the grouped numbers tie back.
Limitations (stated, not hidden)
Order-level grain: one row per order, aggregated from 180,519
  order-line rows; category fields show the primary line, so category
  analysis is approximate.
Canceled orders stay in the denominator (2,855 shipping-canceled),
  matching the source. Excluding them, the overall late rate is about
  57.3% and First Class is 100% — both numbers are always shown together.
Historical data (2015–2018): patterns are structural (promise
  versus achievable time); absolute rates describe that period, not a
  live operation.
Same Day promise is 0 days in the source data, so its days-over-
  promise reads differently from the other modes.
About
Anthony Wilfred Nwune — BI analyst building from Excel (Power Query,
VBA, Power Pivot, data modelling) into SQL and Power BI, with a
background in warehouse optimisation and root-cause analysis. This
project applies the same pattern used at work — find why a process
fails, measure it, fix the cause — to a public supply chain dataset.
Workplace projects are never published; methods are rebuilt on public
or synthetic data only.
*Insights log: docs/insights-log.md · Recommendations:
docs/recommendations.md · Data dictionary: data/data-dictionary.md*
