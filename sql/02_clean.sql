-- 02_clean.sql
-- Find the data problems, then build a clean customer table.

USE marketing;

-- 1. Blank incomes.
SELECT COUNT(*) AS blank_income FROM marketing_raw WHERE Income IS NULL;

-- 2. Impossible birth years (customers born before 1940 would be 75+ in 2014).
SELECT ID, Year_Birth FROM marketing_raw WHERE Year_Birth < 1940;

-- 3. Extreme incomes.
SELECT ID, Income FROM marketing_raw ORDER BY Income DESC LIMIT 3;

-- 4. Odd marital status values.
SELECT Marital_Status, COUNT(*) AS customers
FROM marketing_raw
GROUP BY Marital_Status
ORDER BY customers DESC;

-- 5. Duplicates: same customer entered twice with a different ID.
SELECT COUNT(*) - COUNT(DISTINCT CONCAT_WS('|', Year_Birth, Education, Marital_Status, Income,
       Kidhome, Teenhome, Dt_Customer, Recency, MntWines, MntFruits, MntMeatProducts,
       MntFishProducts, MntSweetProducts, MntGoldProds, NumDealsPurchases, NumWebPurchases,
       NumCatalogPurchases, NumStorePurchases, NumWebVisitsMonth, AcceptedCmp1, AcceptedCmp2,
       AcceptedCmp3, AcceptedCmp4, AcceptedCmp5, Complain, Response)) AS duplicate_rows
FROM marketing_raw;

-- 6. Clean table.
--    Keep one row per duplicate (lowest ID), drop blank incomes, birth years before 1940
--    and the 666,666 income. Add easy-to-use columns.
DROP TABLE IF EXISTS customers;

CREATE TABLE customers AS
SELECT
    ID                                                        AS customer_id,
    2014 - Year_Birth                                         AS age,
    Education                                                 AS education,
    CASE
        WHEN Marital_Status IN ('Married', 'Together')         THEN 'Couple'
        WHEN Marital_Status IN ('Single', 'Alone')             THEN 'Single'
        WHEN Marital_Status IN ('Divorced', 'Widow')           THEN 'Divorced/Widowed'
        ELSE 'Unknown'
    END                                                       AS marital_group,
    Income                                                    AS income,
    Kidhome + Teenhome                                        AS kids_at_home,
    STR_TO_DATE(Dt_Customer, '%d-%m-%Y')                      AS join_date,
    Recency                                                   AS days_since_purchase,
    MntWines                                                  AS spend_wine,
    MntFruits                                                 AS spend_fruit,
    MntMeatProducts                                           AS spend_meat,
    MntFishProducts                                           AS spend_fish,
    MntSweetProducts                                          AS spend_sweets,
    MntGoldProds                                              AS spend_gold,
    MntWines + MntFruits + MntMeatProducts + MntFishProducts
        + MntSweetProducts + MntGoldProds                     AS total_spend,
    NumDealsPurchases                                         AS deal_purchases,
    NumWebPurchases                                           AS web_purchases,
    NumCatalogPurchases                                       AS catalog_purchases,
    NumStorePurchases                                         AS store_purchases,
    AcceptedCmp1                                              AS cmp1,
    AcceptedCmp2                                              AS cmp2,
    AcceptedCmp3                                              AS cmp3,
    AcceptedCmp4                                              AS cmp4,
    AcceptedCmp5                                              AS cmp5,
    AcceptedCmp1 + AcceptedCmp2 + AcceptedCmp3
        + AcceptedCmp4 + AcceptedCmp5                         AS past_accepts,
    Response                                                  AS responded_last
FROM (
    SELECT r.*,
           ROW_NUMBER() OVER (
               PARTITION BY Year_Birth, Education, Marital_Status, Income, Kidhome, Teenhome,
                            Dt_Customer, Recency, MntWines, MntFruits, MntMeatProducts,
                            MntFishProducts, MntSweetProducts, MntGoldProds, NumDealsPurchases,
                            NumWebPurchases, NumCatalogPurchases, NumStorePurchases,
                            NumWebVisitsMonth, AcceptedCmp1, AcceptedCmp2, AcceptedCmp3,
                            AcceptedCmp4, AcceptedCmp5, Complain, Response
               ORDER BY ID) AS copy_num
    FROM marketing_raw r
) AS d
WHERE copy_num = 1
  AND Income IS NOT NULL
  AND Year_Birth >= 1940
  AND Income < 200000;

-- Expect 2,030 customers.
SELECT COUNT(*) AS clean_customers FROM customers;
