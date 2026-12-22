# Breaking Games Holiday Game Plan: SQL Analytics

**An indie board game publisher had six messy exports and a holiday print deadline. I modeled them in SQLite to find what actually sells and what the ad money buys. Then I turned that into a reorder list, a Q4 ad plan and an executive dashboard.**

SQL & Database Architecture Externship · Extern × Breaking Games · Oct to Dec 2026 · Solo · Completed with Professional Award

![Holiday Game Plan dashboard](images/dashboard.png)

## The business question

Before Q4, Breaking Games had to decide three things:

- Which products to reprint for the holidays
- Whether the $37K spent on Meta ads was paying off and where Q4 ad money should go
- Whether checkout really loses 91% of carts

## Data

Six real exports from Shopify, Shopify referrals and Meta Ads, loaded into one SQLite database. January to July 2025, except orders (July 2025 only) and checkouts (2016 to 2025). 99 products, 35 Meta campaigns, 8,712 referral rows and 1,062 unfinished carts. The data stays private, so this repo only has the SQL, results and deliverables. See [data/README.md](data/README.md).

## Approach

1. **Data model.** The same game was written differently in every file. I built `dim_product` with one clean ID per product and linked sales to it with a foreign key.
2. **Traffic to sales.** Matched each product to its store page with a URL slug and used LEFT JOINs to find products with sales but no traceable traffic, and pages with traffic but no sales.
3. **Product performance.** Built `fact_product_performance` and ranked all 99 products by revenue, units and revenue per unit to sort them into print heavy, print light and don't print.
4. **Channels.** Grouped 422 messy referrer values into 7 channels in `dim_referrer` and compared pageviews, checkout sessions and cost.
5. **Meta campaigns.** Judged the 7 campaigns that spent money. This was the hardest part. Each campaign counts a different result (purchases, add to carts, landing page views or reach), so cost per result only compares within the same goal.
6. **Cart abandonment.** Wrote a bot rule first (6 or more copies of one item, 28 carts), built a `clean_checkouts` view and recalculated abandonment on matching time windows.
7. **Dashboard.** Built `dashboard_metrics`, `dashboard_leaderboard` and `dashboard_channels` so the HTML page only reads finished numbers.

## Key findings

| Metric | Value |
|---|---|
| Total revenue (Jan to Jul 2025) | $61,085 from 1,972 units |
| Dwellings of Eldervale share of revenue | 65% (top 10 products: 74.5%) |
| Meta ad spend | $37,201 |
| Meta share of traffic vs checkouts | 27% of pageviews, 12.7% of checkout sessions |
| Meta cost per checkout session | $329 |
| Biggest campaign (DA \| Sales) | $12.9K spent, no results recorded |
| Cart abandonment, naive vs real | 91.2% vs 50.8% |

- Organic search converts at 0.48% of pageviews, almost 4x Meta traffic (0.12%).
- The 91% abandonment compared nine years of carts with one month of orders. Matching the windows and removing 28 bot carts gives 50.8%.
- 37% of abandoned carts had shipping of 30% or more of the subtotal and 78% opted into marketing.

**Recommendations**

1. Print heavy on the top 10 products, print light on ranks 11 to 15 and cut the three weakest lines.
2. Pause DA | Sales and DA | Reach | Retargeting and move the $14.5K to Google Search, add to cart retargeting, BoardGameGeek and email.
3. Turn on abandoned cart emails and add a free shipping threshold.

## My role

Solo project. I built every table and query, the analysis, the dashboard and the Holiday Game Plan document. The program provided the data and the dashboard and document templates.

## What I learned

- Question the number before reacting to it. The 91% abandonment rate was a counting problem, not a checkout crisis.
- Marketing metrics like CTR, CPC and cost per result only make sense when you compare campaigns with the same goal.

## Files

```
sql/          queries, run in order 01 to 06 in DB Browser for SQLite
dashboard/    dashboard.html (open in a browser)
docs/         holiday-game-plan.pdf, the full write-up
images/       dashboard screenshot and the dim_product JOIN result
data/         description of the tables (data not included)
```

## Tools

SQL · SQLite · DB Browser for SQLite · Data modeling (dimension and fact tables, views) · HTML · Chart.js

---
Juan Martín González Buzzi · ESADE BBA · [LinkedIn](https://www.linkedin.com/in/jmgbuzzi/) · [Portfolio](https://jmgbuzzi.github.io)
