-- 05. Bot filter and the real cart abandonment rate.

-- Rule: 6 or more copies of one item is not a normal shopper (28 carts)
DROP VIEW IF EXISTS clean_checkouts;
CREATE VIEW clean_checkouts AS
SELECT * FROM shopify_checkouts
WHERE name NOT IN (SELECT name FROM shopify_checkouts WHERE lineitem_quantity > 5);

SELECT (SELECT COUNT(DISTINCT name) FROM shopify_checkouts) AS raw_carts,
       (SELECT COUNT(DISTINCT name) FROM clean_checkouts)   AS clean_carts;

-- Naive rate (2016-2025 carts vs July 2025 orders) and adjusted rate (July 2025, clean carts).
-- The export only holds unfinished carts, so the adjusted rate is abandoned / (abandoned + completed).
SELECT 'Naive (mismatched windows)' AS metric,
       (SELECT COUNT(DISTINCT name) FROM shopify_checkouts) AS carts,
       (SELECT COUNT(DISTINCT order_name) FROM shopify_orders) AS orders,
       ROUND(100.0 * (1 - (SELECT COUNT(DISTINCT order_name) FROM shopify_orders) * 1.0 /
                          (SELECT COUNT(DISTINCT name) FROM shopify_checkouts)), 1) AS abandonment_pct
UNION ALL
SELECT 'Adjusted (July 2025, clean)',
       (SELECT COUNT(DISTINCT name) FROM clean_checkouts WHERE substr(created_at, 1, 7) = '2025-07'),
       (SELECT COUNT(DISTINCT order_name) FROM shopify_orders),
       ROUND(100.0 *
           (SELECT COUNT(DISTINCT name) FROM clean_checkouts WHERE substr(created_at, 1, 7) = '2025-07') /
           ((SELECT COUNT(DISTINCT name) FROM clean_checkouts WHERE substr(created_at, 1, 7) = '2025-07') +
            (SELECT COUNT(DISTINCT order_name) FROM shopify_orders)), 1);

-- Most abandoned products (carts 2016-2025 vs orders July 2025, not a conversion rate)
SELECT sc.lineitem_name,
       COUNT(DISTINCT sc.name) AS carts_with_product,
       (SELECT COUNT(DISTINCT order_name) FROM shopify_orders so
        WHERE so.product_title = sc.lineitem_name) AS orders_with_product
FROM shopify_checkouts sc
WHERE sc.lineitem_name IS NOT NULL
GROUP BY sc.lineitem_name
ORDER BY carts_with_product DESC
LIMIT 10;

-- Carts by hour of day
SELECT substr(created_at, 12, 2) AS hour, COUNT(DISTINCT name) AS carts
FROM shopify_checkouts GROUP BY hour ORDER BY hour;
