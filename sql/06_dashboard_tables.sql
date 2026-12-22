-- 06. Tables the dashboard reads. Run after 01 to 05.

DROP TABLE IF EXISTS dashboard_metrics;
CREATE TABLE dashboard_metrics AS
SELECT
    (SELECT ROUND(SUM(total_sales), 2) FROM shopify_sales) AS total_revenue,
    (SELECT SUM(net_items_sold) FROM shopify_sales) AS total_units,
    (SELECT ROUND(SUM(spend_usd), 2) FROM meta_campaigns) AS total_meta_spend,
    ROUND(100.0 *
        (SELECT COUNT(DISTINCT name) FROM clean_checkouts WHERE substr(created_at, 1, 7) = '2025-07') /
        ((SELECT COUNT(DISTINCT name) FROM clean_checkouts WHERE substr(created_at, 1, 7) = '2025-07') +
         (SELECT COUNT(DISTINCT order_name) FROM shopify_orders)), 1) AS real_abandonment_pct,
    ROUND(
        (SELECT SUM(spend_usd) FROM meta_campaigns) /
        (SELECT SUM(r.checkout_sessions) FROM referrals r
         JOIN dim_referrer dr ON dr.referrer = COALESCE(NULLIF(r.referrer, ''), 'direct')
         WHERE dr.channel = 'Paid Social (Meta)'), 2) AS meta_cost_per_checkout;

DROP TABLE IF EXISTS dashboard_leaderboard;
CREATE TABLE dashboard_leaderboard AS
SELECT product_title, total_sales, net_items_sold,
       ROUND(total_sales / net_items_sold, 2) AS aov
FROM shopify_sales
ORDER BY total_sales DESC
LIMIT 10;

DROP VIEW IF EXISTS dashboard_channels;
CREATE VIEW dashboard_channels AS
SELECT dr.channel, SUM(r.pageviews) AS pageviews
FROM referrals r
JOIN dim_referrer dr ON COALESCE(NULLIF(r.referrer, ''), 'direct') = dr.referrer
GROUP BY dr.channel
ORDER BY pageviews DESC
LIMIT 6;
