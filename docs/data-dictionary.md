# Data dictionary

Table `customers` (built in `sql/02_clean.sql`). One row = one customer.

| Field | Meaning |
|---|---|
| customer_id | Customer ID |
| age | Age in 2014 (2014 − birth year) |
| education | Education level: Basic, 2n Cycle, Graduation, Master, PhD |
| marital_group | Couple, Single, Divorced/Widowed or Unknown (cleaned from the raw marital status) |
| income | Yearly household income |
| kids_at_home | Kids plus teenagers at home |
| join_date | Date the customer signed up |
| days_since_purchase | Days since the last purchase |
| spend_wine, spend_meat, spend_fish, spend_fruit, spend_sweets, spend_gold | Amount spent on each product in the last 2 years |
| total_spend | Sum of all six spend columns |
| deal_purchases | Purchases made with a discount |
| web_purchases, catalog_purchases, store_purchases | Purchases through each channel |
| cmp1 … cmp5 | 1 if the customer accepted that campaign |
| past_accepts | Number of the first five campaigns accepted (0–5) |
| responded_last | 1 if the customer accepted the last campaign |

**Dropped from the raw file:** Z_CostContact and Z_Revenue (the same value in every row), Complain, and NumWebVisitsMonth (not used in this analysis).
