-- 03. Product leaderboard, summary table and the three reorder lists.

-- Top 25 products by revenue (AOV = revenue per unit)
SELECT RANK() OVER (ORDER BY SUM(total_sales) DESC) AS revenue_rank,
       product_title,
       ROUND(SUM(total_sales), 2) AS total_sales,
       SUM(net_items_sold) AS net_items_sold,
       ROUND(SUM(total_sales) * 1.0 / NULLIF(SUM(net_items_sold), 0), 2) AS aov
FROM shopify_sales
GROUP BY product_title
HAVING SUM(net_items_sold) > 0 AND SUM(total_sales) > 0
ORDER BY total_sales DESC
LIMIT 25;

-- Summary table the reorder decision runs on (99 rows)
DROP TABLE IF EXISTS fact_product_performance;
CREATE TABLE fact_product_performance AS
SELECT dp.product_id,
       dp.product_title,
       COALESCE(ss.total_sales, 0)    AS total_sales,
       COALESCE(ss.net_items_sold, 0) AS net_items_sold,
       ROUND(COALESCE(ss.total_sales, 0) * 1.0 / NULLIF(ss.net_items_sold, 0), 2) AS aov,
       COALESCE((SELECT SUM(r.pageviews) FROM referrals r
                 WHERE r.landing_page = '/products/' || dp.product_slug), 0) AS total_pageviews,
       COALESCE((SELECT SUM(r.checkout_sessions) FROM referrals r
                 WHERE r.landing_page = '/products/' || dp.product_slug), 0) AS checkout_sessions
FROM dim_product dp
LEFT JOIN shopify_sales ss ON ss.product_id = dp.product_id;

-- Print heavy: top 10 by revenue
SELECT product_title, total_sales, net_items_sold, aov, total_pageviews
FROM fact_product_performance
WHERE total_sales > 0
ORDER BY total_sales DESC
LIMIT 10;

-- Print light: ranks 11 to 15
SELECT product_title, total_sales, net_items_sold, aov, total_pageviews
FROM fact_product_performance
WHERE total_sales > 0
ORDER BY total_sales DESC
LIMIT 5 OFFSET 10;

-- Don't print: weakest revenue lines
SELECT product_title, total_sales, net_items_sold, total_pageviews
FROM fact_product_performance
ORDER BY total_sales ASC
LIMIT 10;
