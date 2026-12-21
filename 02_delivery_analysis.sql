/* ============================================================================
   Delivery Promises — T-SQL analysis
   File: 02_delivery_analysis.sql
   Database: SupplyChainBI, table: dbo.orders (one row per order)

   Business question:
   Why is First Class late 95.3% of the time when overall lateness is 54.8%?
   The answer helps decide where to intervene: carrier promises, cut-off
   times, or customer expectations.

   T-SQL dialect notes (SQL Server vs the SQL in many online lessons):
   - Use TOP (n) instead of LIMIT n.
   - Use single quotes for text: 'Late delivery'.
   - Integer division truncates: 1 / 2 = 0. Use 100.0 * ... for percentages.
   - Semicolons are optional in T-SQL, but using them is good habit.
   - Highlight one query and press F5 to run only that query.
   ============================================================================ */

USE SupplyChainBI;
GO

/* ----------------------------------------------------------------------------
   Query 1 — SELECT and FROM: look at the data before analysing it
   Business purpose: confirm the table loaded and see the fields available.
   Excel parallel: opening the sheet and choosing which columns to view.
   ---------------------------------------------------------------------------- */
SELECT TOP (10)
    order_id,
    order_date,
    shipping_mode,
    delivery_status,
    market,
    sales
FROM dbo.orders
ORDER BY order_date, order_id;
GO

/* ----------------------------------------------------------------------------
   Query 2 — WHERE: filter rows to late deliveries
   Business purpose: isolate the problem orders.
   Excel parallel: ticking "Late delivery" in a column filter.
   Senior check: the count should be 36,048, matching the dashboard.
   ---------------------------------------------------------------------------- */
SELECT COUNT(*) AS late_orders
FROM dbo.orders
WHERE delivery_status = 'Late delivery';

SELECT TOP (20)
    order_id,
    order_date,
    shipping_mode,
    market,
    region,
    sales,
    days_shipping_real,
    days_shipping_scheduled
FROM dbo.orders
WHERE late_delivery = 1
ORDER BY order_date, order_id;
GO

/* ----------------------------------------------------------------------------
   Query 3 — Variation: WHERE with two conditions (First Class and late)
   Business purpose: size the First Class problem before grouping.
   Excel parallel: two filter ticks at once.
   Expected: 9,602 orders.
   ---------------------------------------------------------------------------- */
SELECT COUNT(*) AS first_class_late_orders
FROM dbo.orders
WHERE shipping_mode = 'First Class'
  AND late_delivery = 1;
GO

/* ----------------------------------------------------------------------------
   Query 4 — GROUP BY: compare late rates by shipping mode
   Business purpose: find which shipping promise is failing most.
   Excel parallel: a PivotTable with shipping mode in Rows and a
   late-rate calculation in Values.
   Note: CAST(late_delivery AS INT) turns the 1/0 flag into a countable sum.
   ---------------------------------------------------------------------------- */
SELECT
    shipping_mode,
    COUNT(*) AS orders,
    SUM(CAST(late_delivery AS INT)) AS late_orders,
    100.0 * SUM(CAST(late_delivery AS INT)) / COUNT(*) AS late_rate_pct,
    AVG(CAST(days_shipping_real AS DECIMAL(10,2))) AS avg_days_real,
    AVG(CAST(days_shipping_scheduled AS DECIMAL(10,2))) AS avg_days_scheduled,
    SUM(sales) AS total_sales
FROM dbo.orders
GROUP BY shipping_mode
ORDER BY late_rate_pct DESC;
GO

/* ----------------------------------------------------------------------------
   Query 5 — HAVING: keep only groups worth investigating
   Business purpose: focus management attention on modes that are both
   large enough to matter and late more than half the time.
   Excel parallel: filtering PivotTable totals after the pivot is built.
   Key distinction: WHERE filters rows before grouping; HAVING filters
   group totals after grouping. A row cannot "have" a late rate — only a
   group can.
   ---------------------------------------------------------------------------- */
SELECT
    shipping_mode,
    COUNT(*) AS orders,
    SUM(CAST(late_delivery AS INT)) AS late_orders,
    100.0 * SUM(CAST(late_delivery AS INT)) / COUNT(*) AS late_rate_pct
FROM dbo.orders
GROUP BY shipping_mode
HAVING COUNT(*) >= 1000
   AND 100.0 * SUM(CAST(late_delivery AS INT)) / COUNT(*) > 50
ORDER BY late_rate_pct DESC;
GO

/* ----------------------------------------------------------------------------
   Query 6 — Variation: the same pattern by market
   Business purpose: check whether lateness is a shipping-mode problem,
   a geography problem, or both.
   Excel parallel: swapping the PivotTable row field from mode to market.
   ---------------------------------------------------------------------------- */
SELECT
    market,
    COUNT(*) AS orders,
    SUM(CAST(late_delivery AS INT)) AS late_orders,
    100.0 * SUM(CAST(late_delivery AS INT)) / COUNT(*) AS late_rate_pct,
    SUM(sales) AS total_sales,
    SUM(profit) AS total_profit
FROM dbo.orders
GROUP BY market
ORDER BY late_rate_pct DESC;
GO

/* ----------------------------------------------------------------------------
   Query 7 — Senior sanity check: do the groups reconcile to the total?
   Business purpose: prove the grouped numbers add back to the headline.
   Expected: group orders sum to 65,752 and group late orders to 36,048.
   Excel parallel: checking the PivotTable grand total against the source.
   ---------------------------------------------------------------------------- */
SELECT
    SUM(orders) AS grouped_orders,
    SUM(late_orders) AS grouped_late_orders
FROM
(
    SELECT
        shipping_mode,
        COUNT(*) AS orders,
        SUM(CAST(late_delivery AS INT)) AS late_orders
    FROM dbo.orders
    GROUP BY shipping_mode
) AS by_mode;

SELECT
    COUNT(*) AS headline_orders,
    SUM(CAST(late_delivery AS INT)) AS headline_late_orders
FROM dbo.orders;
GO

/* ----------------------------------------------------------------------------
   Query 8 — Headline late rate by shipping mode
   Business purpose: rank shipping modes by late rate with the promise gap
   (real days minus scheduled days) so the recommendation writes itself:
   First Class promises 1 day and averages 2 — the promise, not only the
   operation, needs fixing.
   Caveat to state in interviews: canceled orders (2,855) stay in the
   denominator, matching the dashboard. The sensitivity check in 04_reconciliation.sql tests excluding them.
   ---------------------------------------------------------------------------- */
SELECT
    shipping_mode,
    COUNT(*) AS orders,
    SUM(CAST(late_delivery AS INT)) AS late_orders,
    CAST(100.0 * SUM(CAST(late_delivery AS INT)) / COUNT(*) AS DECIMAL(5,2)) AS late_rate_pct,
    CAST(AVG(CAST(days_shipping_real AS DECIMAL(10,2))) AS DECIMAL(5,2)) AS avg_days_real,
    CAST(AVG(CAST(days_shipping_scheduled AS DECIMAL(10,2))) AS DECIMAL(5,2)) AS avg_days_scheduled,
    CAST(AVG(CAST(days_shipping_real - days_shipping_scheduled AS DECIMAL(10,2))) AS DECIMAL(5,2)) AS avg_days_over_promise,
    SUM(sales) AS total_sales
FROM dbo.orders
GROUP BY shipping_mode
ORDER BY late_rate_pct DESC;
GO

/* ----------------------------------------------------------------------------
   Try it yourself (write these before looking anything up):
   A. Late orders in the Europe market only. How many?
   B. Late rate by customer_segment. Which segment suffers most?
   C. Shipping modes with more than 5,000 orders (HAVING or WHERE?).
   D. The 10 highest-sales late orders (TOP with ORDER BY).
   ---------------------------------------------------------------------------- */
