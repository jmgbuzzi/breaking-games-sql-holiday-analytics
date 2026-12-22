-- 01. Build dim_product: one clean ID per product, then link sales to it.

CREATE TABLE dim_product (
    product_id    INTEGER PRIMARY KEY AUTOINCREMENT,
    product_title TEXT NOT NULL,
    product_slug  TEXT,
    category      TEXT          -- planned, filled later
);

INSERT INTO dim_product (product_title)
SELECT DISTINCT product_title FROM shopify_sales;

-- Slug used to match a product to its store page in referrals.landing_page
UPDATE dim_product
SET product_slug = LOWER(
    REPLACE(REPLACE(REPLACE(product_title, ' ', '-'), ':', ''), '*', '')
);

ALTER TABLE shopify_sales ADD COLUMN product_id INTEGER;

UPDATE shopify_sales
SET product_id = (
    SELECT product_id FROM dim_product
    WHERE dim_product.product_title = shopify_sales.product_title
);

-- Check: top 5 products through the new key
SELECT ss.product_id, dp.product_title, ss.net_items_sold, ss.total_sales
FROM shopify_sales ss
INNER JOIN dim_product dp ON ss.product_id = dp.product_id
ORDER BY ss.total_sales DESC
LIMIT 5;
