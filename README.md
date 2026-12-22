# E-commerce sales analysis with SQL + BI-style KPIs

[![Open In Colab](https://colab.research.google.com/assets/colab-badge.svg)](https://colab.research.google.com/github/florencia-delgado/ecommerce-sql-bi-analysis/blob/main/ecommerce_sql_bi_analysis.ipynb)

**Question:** How is this online retailer's revenue evolving, which products and customers drive it, how many customers come back, and which customer segments deserve attention?

## Data

[UCI Online Retail II](https://archive.ics.uci.edu/dataset/502/online+retail+ii) — real transactions of a UK-based online gift retailer, 1 Dec 2009 to 9 Dec 2011. Licence: CC BY 4.0. 1,067,371 raw rows. The notebook downloads the data automatically; the raw file and the SQLite database are regenerated locally and are not committed.

## Methods

- Cleaning: removed cancellations, non-positive quantity/price rows, duplicates, rows without customer ID, and administrative stock codes (POST, M, fees) so product rankings contain real products. **776,629 rows kept (72.8%)**: 36,644 orders, 5,861 customers, 4,625 products, 41 countries, **£17.07M revenue**.
- Loaded into SQLite as `fact_sales` + `dim_product` + `dim_customer`.
- Seven documented SQL queries in [`sql/queries.sql`](sql/queries.sql): monthly revenue with month-over-month growth (`LAG` window function), top products/customers (joins), repeat-customer rate (CTE), revenue share by country (`SUM() OVER ()`), RFM segmentation (`NTILE` scoring), and cohort analysis (CTE + join).
- KPI dashboard charts in `charts/`, a Power BI-ready cleaned CSV sample written to `data/` when the notebook runs (not committed to the repo), and DAX measure definitions in [`DAX_measures.md`](DAX_measures.md).

## Key results

- **Repeat-customer rate: 72.3%** (4,236 of 5,861 customers ordered more than once). Average order value: **£465.93**.
- **Seasonality:** November is the peak month both years (£1.16M in Nov 2010, £1.14M in Nov 2011) ahead of Christmas.
- **UK = 83.7% of revenue** (£14.29M), followed by Ireland (3.4%), Netherlands (3.2%), Germany (2.2%) and France (1.8%).
- **Top product:** REGENCY CAKESTAND 3 TIER (£277,656), then WHITE HANGING HEART T-LIGHT HOLDER (£247,203).
- **RFM:** "Champions" are 1,478 customers (25%) but **£11.90M — about 70% of revenue**. "At risk" customers (818) still represent £1.68M, a clear retention target.

## Business insights

Protect peak-season availability of top gift lines; retention offers to At-risk customers are likely cheaper than new acquisition given the 72% repeat rate; international growth should be tested market by market (Ireland/Netherlands first) rather than broadly.

## How to run

```bash
pip install -r requirements.txt
jupyter notebook ecommerce_sql_bi_analysis.ipynb
```

In Google Colab, open the badge above and run all cells (no install needed; the SQL file is fetched automatically if missing). Locally: run all cells; data downloads automatically, the SQLite database is built in `data/`, queries run from `sql/queries.sql`, and charts are written to `charts/`. For Power BI, run the notebook first to generate `data/powerbi_sales_clean_sample.csv` (100k-row sample), then import it and recreate the measures in `DAX_measures.md`.

## Limitations

Rows without a customer ID (~23% of raw data) were excluded, so revenue understates the true business and country shares may be biased. Cancellations/returns were removed rather than netted, so revenue is gross of returns. Data is from 2009–2011 for one UK gift wholesaler. RFM scores are quintiles within this dataset, not absolute thresholds, and segment labels are interpretive.
