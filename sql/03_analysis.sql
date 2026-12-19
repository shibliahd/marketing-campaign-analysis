-- 03_analysis.sql
-- Who responds to campaigns, what they buy, and where.

USE marketing;

-- Q1. How did each campaign do? (share of customers who accepted)
SELECT 'Campaign 1' AS campaign, ROUND(100 * AVG(cmp1), 1) AS accept_pct FROM customers
UNION ALL SELECT 'Campaign 2', ROUND(100 * AVG(cmp2), 1) FROM customers
UNION ALL SELECT 'Campaign 3', ROUND(100 * AVG(cmp3), 1) FROM customers
UNION ALL SELECT 'Campaign 4', ROUND(100 * AVG(cmp4), 1) FROM customers
UNION ALL SELECT 'Campaign 5', ROUND(100 * AVG(cmp5), 1) FROM customers
UNION ALL SELECT 'Last campaign', ROUND(100 * AVG(responded_last), 1) FROM customers;

-- Q2. Do past responders respond again?
SELECT
    CASE WHEN past_accepts >= 2 THEN '2 or more' ELSE CAST(past_accepts AS CHAR) END AS past_campaigns_accepted,
    COUNT(*)                                   AS customers,
    ROUND(100 * AVG(responded_last), 1)        AS response_pct
FROM customers
GROUP BY CASE WHEN past_accepts >= 2 THEN '2 or more' ELSE CAST(past_accepts AS CHAR) END
ORDER BY past_campaigns_accepted;

-- Q3. Does a recent purchase make a customer more likely to respond?
SELECT
    CASE
        WHEN days_since_purchase < 20 THEN '0-19 days'
        WHEN days_since_purchase < 40 THEN '20-39 days'
        WHEN days_since_purchase < 60 THEN '40-59 days'
        WHEN days_since_purchase < 80 THEN '60-79 days'
        ELSE '80-99 days'
    END                                        AS last_purchase,
    COUNT(*)                                   AS customers,
    ROUND(100 * AVG(responded_last), 1)        AS response_pct
FROM customers
GROUP BY last_purchase
ORDER BY last_purchase;

-- Q4. Income: response, spend and how people buy.
SELECT
    CASE
        WHEN income < 30000 THEN '1. Under 30K'
        WHEN income < 50000 THEN '2. 30K-50K'
        WHEN income < 70000 THEN '3. 50K-70K'
        WHEN income < 90000 THEN '4. 70K-90K'
        ELSE '5. 90K+'
    END                                        AS income_band,
    COUNT(*)                                   AS customers,
    ROUND(100 * AVG(responded_last), 1)        AS response_pct,
    ROUND(AVG(total_spend), 0)                 AS avg_spend,
    ROUND(AVG(deal_purchases), 1)              AS avg_deal_purchases
FROM customers
GROUP BY income_band
ORDER BY income_band;

-- Q5. Kids at home: response, spend and deal hunting.
SELECT
    kids_at_home,
    COUNT(*)                                   AS customers,
    ROUND(100 * AVG(responded_last), 1)        AS response_pct,
    ROUND(AVG(total_spend), 0)                 AS avg_spend,
    ROUND(AVG(deal_purchases), 1)              AS avg_deal_purchases
FROM customers
GROUP BY kids_at_home
ORDER BY kids_at_home;

-- Q6. What do customers spend on? (share of all spend over 2 years)
SELECT product, spend, ROUND(100.0 * spend / SUM(spend) OVER (), 1) AS pct_of_spend
FROM (
    SELECT 'Wine' AS product, SUM(spend_wine) AS spend FROM customers
    UNION ALL SELECT 'Meat',   SUM(spend_meat)   FROM customers
    UNION ALL SELECT 'Gold',   SUM(spend_gold)   FROM customers
    UNION ALL SELECT 'Fish',   SUM(spend_fish)   FROM customers
    UNION ALL SELECT 'Sweets', SUM(spend_sweets) FROM customers
    UNION ALL SELECT 'Fruit',  SUM(spend_fruit)  FROM customers
) AS p
ORDER BY spend DESC;

-- Q7. Where do they buy? (share of all purchases)
SELECT channel, purchases, ROUND(100.0 * purchases / SUM(purchases) OVER (), 1) AS pct_of_purchases
FROM (
    SELECT 'Store' AS channel, SUM(store_purchases) AS purchases FROM customers
    UNION ALL SELECT 'Web',     SUM(web_purchases)     FROM customers
    UNION ALL SELECT 'Catalog', SUM(catalog_purchases) FROM customers
) AS c
ORDER BY purchases DESC;

-- Q8. How much of total spend comes from the top 20% of customers?
SELECT
    spend_group,
    COUNT(*)                                                      AS customers,
    ROUND(100.0 * SUM(total_spend) / (SELECT SUM(total_spend) FROM customers), 1) AS pct_of_spend
FROM (
    SELECT total_spend, NTILE(5) OVER (ORDER BY total_spend DESC) AS spend_group
    FROM customers
) AS t
GROUP BY spend_group
ORDER BY spend_group;

-- Q9. Long-time customers: response by the year they joined.
SELECT
    YEAR(join_date)                            AS join_year,
    COUNT(*)                                   AS customers,
    ROUND(100 * AVG(responded_last), 1)        AS response_pct,
    ROUND(AVG(total_spend), 0)                 AS avg_spend
FROM customers
GROUP BY YEAR(join_date)
ORDER BY join_year;
