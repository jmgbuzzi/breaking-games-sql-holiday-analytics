-- 04. Channel taxonomy (dim_referrer), channel breakdown and Meta campaigns.

DROP TABLE IF EXISTS dim_referrer;
CREATE TABLE dim_referrer (referrer TEXT PRIMARY KEY, channel TEXT, channel_type TEXT);
INSERT INTO dim_referrer (referrer) SELECT DISTINCT COALESCE(NULLIF(referrer, ''), 'direct') FROM referrals;
UPDATE dim_referrer SET channel='Direct', channel_type='Unpaid' WHERE referrer='direct';
UPDATE dim_referrer SET channel='Paid Social (Meta)', channel_type='Paid' WHERE referrer IN ('facebook','instagram','meta','fb','m.facebook','l.facebook','lm.facebook','threads');
UPDATE dim_referrer SET channel='Paid Display (Google)', channel_type='Paid' WHERE referrer IN ('googlesyndication','syndicatedsearch','admagic','doubleclick','googleadservices');
UPDATE dim_referrer SET channel='Organic Search', channel_type='Unpaid' WHERE channel IS NULL AND referrer IN ('google','bing','duckduckgo','brave','yahoo!','yandex','ecosia','baidu','naver','qwant','mojeek','startpage','seznam','aol','search','yahoo','presearch','kagi','sogou','daum','so','ask');
UPDATE dim_referrer SET channel='Email', channel_type='Owned' WHERE channel IS NULL AND (referrer IN ('gmail','klaviyo','yahoo! mail','outlook.com','mailchi','inbox','office','live','deref-gmx','mail','aol mail','proton','icloud','gmx','web') OR referrer LIKE '%mail%');
UPDATE dim_referrer SET channel='Community/Referral', channel_type='Unpaid' WHERE channel IS NULL AND referrer IN ('boardgamegeek','reddit','boardgamearena','boardlife','kickstarter','gencon','paxsite','mapyourshow','youtube','tiktok','pinterest','linkedin','nextdoor','chatgpt','perplexity','poopthegame','dwellingsofeldervaleshop','mixtapethegame','bigboxofmagic','nanobugs','fakenewsgame','breakinggamesdistribution','printplaygames','mensamindgames','rafalreyzer','discord','twitter','x','t','tabletop','spieletastisch','brettspiel-news','gamefound','backerkit','claude','gemini','copilot');
UPDATE dim_referrer SET channel='Other', channel_type='Other' WHERE channel IS NULL;

-- Channel breakdown. Spend only exists for Meta.
SELECT dr.channel,
       SUM(r.pageviews) AS pageviews,
       SUM(r.checkout_sessions) AS checkouts,
       ROUND(100.0 * SUM(r.checkout_sessions) / NULLIF(SUM(r.pageviews), 0), 3) AS conversion_rate_pct,
       CASE WHEN dr.channel = 'Paid Social (Meta)'
            THEN (SELECT ROUND(SUM(spend_usd), 2) FROM meta_campaigns) END AS spend,
       CASE WHEN dr.channel = 'Paid Social (Meta)'
            THEN ROUND((SELECT SUM(spend_usd) FROM meta_campaigns) / SUM(r.pageviews), 3) END AS cost_per_pageview,
       CASE WHEN dr.channel = 'Paid Social (Meta)'
            THEN ROUND((SELECT SUM(spend_usd) FROM meta_campaigns) / NULLIF(SUM(r.checkout_sessions), 0), 2) END AS cost_per_checkout_session
FROM referrals r
JOIN dim_referrer dr ON dr.referrer = COALESCE(NULLIF(r.referrer, ''), 'direct')
GROUP BY dr.channel
ORDER BY pageviews DESC;

-- Campaigns that spent money, cheapest result first
SELECT campaign_name, delivery_status, spend_usd, results, result_indicator,
       ROUND(cost_per_result, 2) AS cost_per_result_usd, ctr_link, cpc_usd
FROM meta_campaigns
WHERE spend_usd > 0
ORDER BY cost_per_result ASC;

-- Campaigns to question: real spend with no results, very expensive results or weak CTR at scale
SELECT campaign_name, delivery_status, spend_usd, impressions, link_clicks, results,
       ROUND(cost_per_result, 2) AS cost_per_result_usd
FROM meta_campaigns
WHERE spend_usd > 100
  AND ((results IS NULL OR results = 0)
       OR cost_per_result > 100
       OR (ctr_link < 0.1 AND impressions > 10000))
ORDER BY spend_usd DESC;
