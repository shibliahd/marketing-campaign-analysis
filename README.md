# Marketing Campaign Analysis

**📊 [Live interactive dashboard](https://shibliahd.github.io/dashboards/marketing/)**: filter the data and hover any chart.

Which customers say yes to a marketing campaign, what do they buy, and where do they buy it? This is the kind of question I worked on for years as a brand manager, answered here with SQL.

**Tools:** MySQL (CTEs, window functions: `ROW_NUMBER`, `NTILE`, `SUM() OVER`) · Python for charts

**Data:** 2,240 customers of a food and wine retailer (2,030 after cleaning), 6 marketing campaigns, 2 years of spending

---

## Key findings

1. **The best predictor is past behavior.** Customers who accepted 2 or more earlier campaigns said yes to the last one **64.0%** of the time. Customers who never accepted said yes **8.6%** of the time, a **7x** gap.
2. **Recent buyers respond more than 4x as often.** Customers who bought in the last 20 days responded at **29.3%**. Customers who hadn't bought in 80+ days responded at **6.5%**.
3. **Households without kids are the sweet spot.** They respond at **27.7%**, against 10–12% for homes with kids. They also spend **2.4–4.5x more** (1,119 vs 249–474). Homes with kids buy on deals 2–3x as often.
4. **Response jumps above 70K income.** It's **11–12%** below 70K, **25.8%** for 70K–90K, and **49.0%** for 90K+.
5. **Spending is concentrated.** The top 20% of customers make **52.3%** of all spend. **Wine (50.2%)** and **meat (27.6%)** make up almost 78% of it.
6. **The last campaign worked best.** It got **15.4%** acceptance, against **1.3–7.6%** for the five before it.

![Past responders](images/past_responders.png)

![Recency](images/recency.png)

![Kids at home](images/kids.png)

![Income](images/income.png)

## What I'd recommend

- **Target first:** past responders, recent buyers, and higher-income homes without kids. That's a small list with a much higher hit rate.
- **For families:** lead with deals and bundles, since they buy on deals 2–3x as often.
- **Lead with wine and meat offers,** which carry 78% of spend.
- **Keep stores in the mix.** Stores take **46.1%** of purchases, ahead of web (32.7%) and catalog (21.3%).

---

## Business questions

1. How did each campaign perform?
2. Do past responders respond again?
3. Does a recent purchase raise the chance of a yes?
4. How do income and kids change response, spend and deal use?
5. What do customers spend on, and through which channel?
6. How concentrated is spending?
7. Do longer-standing customers respond more?

## Data

| | |
|---|---|
| Source | [Customer Personality Analysis](https://www.kaggle.com/datasets/imakash3011/customer-personality-analysis) by Akash Patel, Kaggle |
| License | CC0: Public Domain |
| Rows | 2,240 raw, 2,030 after cleaning |
| Customers joined | Jul 2012 – Jun 2014 |
| One row is | One customer, with 2 years of spend and campaign results |

The source doesn't name a currency, so spend and income are shown as plain numbers.

## How I did it

1. **Load** – Loaded the tab-separated file into MySQL. Blank incomes load as NULL, not 0. ([sql/01_create_and_load.sql](sql/01_create_and_load.sql))
2. **Clean** – Found and fixed 5 kinds of problems ([sql/02_clean.sql](sql/02_clean.sql)):
   - **182 duplicate customers:** the same person entered twice under a different ID. I kept one using `ROW_NUMBER()`.
   - **24 blank incomes:** removed.
   - **3 impossible birth years** (1893, 1899, 1900): removed.
   - **1 income of 666,666:** a placeholder value, removed.
   - **Marital status values like "YOLO", "Absurd" and "Alone":** grouped into Couple, Single, Divorced/Widowed or Unknown.
3. **Analyze** – Answered each question with CASE bands, `NTILE(5)` for spend groups and `SUM() OVER` for shares. ([sql/03_analysis.sql](sql/03_analysis.sql))

## Things I noted

- Response rates for the 90K+ band come from only 51 customers, so treat that number as a direction, not a precise figure.
- Customers who joined in 2012 respond at **27.7%**, against **9.4%** for 2014 joiners. Loyalty builds over time.

## Project files

```
marketing-campaign-analysis/
├── data/raw/      original Kaggle file
├── sql/           load, clean and analysis queries (MySQL 8)
├── images/        charts used in this README
└── docs/          data dictionary
```

---

**About me:** I'm Shibli Ahmed. I spent 7+ years in brand and sales (KTM, Royal Enfield, JTI), and I'm finishing an MBA in MIS. See my other projects at [github.com/shibliahd](https://github.com/shibliahd).
