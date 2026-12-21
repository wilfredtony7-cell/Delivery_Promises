/* ============================================================================
   Delivery Promises — reconciliation & sensitivity checks
   File: 04_reconciliation.sql
   Database: SupplyChainBI, table: dbo.orders (one row per order)

   Purpose: prove every number quoted in the README ties back to the data.
   A senior analyst does not trust a grouped table until it reconciles to
   the headline. Run after 01_setup.sql.
   ============================================================================ */

USE SupplyChainBI;
GO

/* ----------------------------------------------------------------------------
   Check 1 — Headline vs grouped: shipping-mode groups must sum to the total
   Expected: 65,752 orders and 36,048 late on both sides.
   ---------------------------------------------------------------------------- */
SELECT
    (SELECT COUNT(*) FROM dbo.orders) AS headline_orders,
    (SELECT SUM(orders) FROM
        (SELECT COUNT(*) AS orders FROM dbo.orders GROUP BY shipping_mode) g)
        AS grouped_orders,
    (SELECT SUM(CAST(late_delivery AS INT)) FROM dbo.orders) AS headline_late,
    (SELECT SUM(late_orders) FROM
        (SELECT SUM(CAST(late_delivery AS INT)) AS late_orders
         FROM dbo.orders GROUP BY shipping_mode) g2)
        AS grouped_late;
GO

/* ----------------------------------------------------------------------------
   Check 2 — Market groups reconcile too, and markets barely differ
   Expected: Africa 54.1% · LATAM 54.4% · USCA 54.8% · Europe 55.0% ·
   Pacific Asia 55.3%. A ~1-point spread vs a ~57-point spread by mode is
   the evidence that lateness is mode-driven, not geography-driven.
   ---------------------------------------------------------------------------- */
SELECT
    market,
    COUNT(*) AS orders,
    SUM(CAST(late_delivery AS INT)) AS late_orders,
    CAST(100.0 * SUM(CAST(late_delivery AS INT)) / COUNT(*) AS DECIMAL(5,2))
        AS late_rate_pct
FROM dbo.orders
GROUP BY market
ORDER BY late_rate_pct DESC;
GO

/* ----------------------------------------------------------------------------
   Check 3 — First Class delivery-status breakdown (the zero finding)
   Expected: Late delivery 9,602 · Shipping canceled 477 · nothing else.
   First Class has no on-time or early orders at all.
   ---------------------------------------------------------------------------- */
SELECT
    delivery_status,
    COUNT(*) AS orders
FROM dbo.orders
WHERE shipping_mode = 'First Class'
GROUP BY delivery_status
ORDER BY orders DESC;
GO

/* ----------------------------------------------------------------------------
   Check 4 — Sensitivity: late rate excluding shipping-canceled orders
   The README keeps canceled orders in the denominator (matching the
   source dashboard). This check states the alternative plainly.
   Expected: overall 57.3% (36,048 of 62,897); First Class 100.0%
   (9,602 of 9,602); Second Class 80.0%; Same Day 48.4%; Standard 39.9%.
   ---------------------------------------------------------------------------- */
SELECT
    shipping_mode,
    COUNT(*) AS shipped_orders,
    SUM(CAST(late_delivery AS INT)) AS late_orders,
    CAST(100.0 * SUM(CAST(late_delivery AS INT)) / COUNT(*) AS DECIMAL(5,2))
        AS late_rate_pct_excl_canceled
FROM dbo.orders
WHERE delivery_status <> 'Shipping canceled'
GROUP BY shipping_mode
ORDER BY late_rate_pct_excl_canceled DESC;
GO

/* ----------------------------------------------------------------------------
   Check 5 — Market x mode with denominator discipline (Tuesday's query)
   Always show the order count beside the rate, and use HAVING to keep
   only groups large enough to act on (>= 1,000 orders).
   Expected leaders: Europe First Class 95.7% (2,753/2,878),
   Pacific Asia First Class 95.3%, USCA First Class 95.1%,
   LATAM First Class 94.7% — First Class fails everywhere.
   ---------------------------------------------------------------------------- */
SELECT
    market,
    shipping_mode,
    COUNT(*) AS orders,
    SUM(CAST(late_delivery AS INT)) AS late_orders,
    CAST(100.0 * SUM(CAST(late_delivery AS INT)) / COUNT(*) AS DECIMAL(5,2))
        AS late_rate_pct
FROM dbo.orders
GROUP BY market, shipping_mode
HAVING COUNT(*) >= 1000
ORDER BY late_rate_pct DESC;
GO
