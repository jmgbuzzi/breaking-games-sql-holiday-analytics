-- 02. Connect traffic to sales. A product's own page is '/products/' || product_slug.

-- Q1. Products with sales but no matching referral traffic
SELECT dp.product_id, dp.product_title, ss.net_items_sold, ss.total_sales
FROM dim_product dp
JOIN shopify_sales ss ON ss.product_id = dp.product_id
LEFT JOIN referrals r ON r.landing_page = '/products/' || dp.product_slug
WHERE r.landing_page IS NULL
ORDER BY ss.total_sales DESC;

-- Q2. Product pages with traffic, zero checkouts and no matching sale
SELECT r.landing_page,
       SUM(r.pageviews)         AS pageviews,
       SUM(r.checkout_sessions) AS checkout_sessions
FROM referrals r
LEFT JOIN dim_product dp ON r.landing_page = '/products/' || dp.product_slug
WHERE r.landing_page LIKE '/products/%'
  AND dp.product_id IS NULL
GROUP BY r.landing_page
HAVING SUM(r.checkout_sessions) = 0
ORDER BY pageviews DESC;

-- Q3. Sales, traffic and pageviews per unit sold
SELECT dp.product_title,
       ss.total_sales,
       ss.net_items_sold,
       COALESCE(t.total_pageviews, 0) AS total_pageviews,
       ROUND(COALESCE(t.total_pageviews, 0) * 1.0 / NULLIF(ss.net_items_sold, 0), 1) AS pageviews_per_unit
FROM dim_product dp
JOIN shopify_sales ss ON ss.product_id = dp.product_id
LEFT JOIN (SELECT landing_page, SUM(pageviews) AS total_pageviews
           FROM referrals GROUP BY landing_page) t
       ON t.landing_page = '/products/' || dp.product_slug
ORDER BY total_pageviews DESC, ss.total_sales DESC
LIMIT 10;
