SELECT COUNT(*) AS inner_join_rows
FROM dbo.orders AS o
INNER JOIN (SELECT * FROM dbo.shipping_mode_lookup WHERE shipping_mode <> 'Same Day') AS l
    ON o.shipping_mode = l.shipping_mode;

    SELECT
     COUNT (*) AS inner_join_rows,
     SUM(CASE WHEN l.promise_label IS NULL THEN 1 ELSE 0 END) AS unmatched_orders
     FROM dbo.orders AS o
     LEFT JOIN (SELECT * FROM dbo.shipping_mode_lookup WHERE shipping_mode <> 'Same Day') AS l
       ON o.shipping_mode = l.shipping_mode; 