# Data

The data is not included. It is a real Breaking Games export shared for the externship only.

Six tables in one SQLite database (`breaking_games.db`), January 1 to July 29, 2025 unless noted:

| Table | Rows | What it holds |
|---|---|---|
| shopify_sales | 99 | Sales per product: units, gross and net sales, discounts, returns, taxes, total sales |
| shopify_orders | 254 order lines | Every order line, July 2025 only |
| shopify_checkouts | 1,062 carts | Unfinished checkouts from 2016 to 2025. Customer names and emails were already replaced with synthetic values |
| referrals | 8,712 | Traffic by referrer and landing page: sessions, pageviews, checkout sessions |
| meta_campaigns | 35 | Meta ad campaigns: spend, impressions, clicks, results, CTR, CPC |
| meta_ad_sets | 8 | Meta ad sets: reach, frequency, targeting, spend |

The SQL in `sql/` runs in order (01 to 06) against this database in DB Browser for SQLite.
