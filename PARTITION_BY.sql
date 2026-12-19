
WITH market_rates AS (
    SELECT
        shipping_mode,
        market,
        COUNT(*) AS orders,
        ROUND(100.0 * SUM(CAST(late_delivery AS INT)) / COUNT(*), 2) AS late_pct
    FROM dbo.orders
    GROUP BY shipping_mode, market
),
ranked AS (
    SELECT *,
        ROW_NUMBER() OVER (PARTITION BY shipping_mode ORDER BY late_pct DESC) AS rn
    FROM market_rates
)
SELECT shipping_mode, market, orders, late_pct
FROM ranked
WHERE rn = 1
ORDER BY late_pct DESC;