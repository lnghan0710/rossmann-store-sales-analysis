**English** | [Tiếng Việt](README.md)

# Rossmann Store Sales - Store Performance Analysis with SQL & Power BI

An analysis of sales across **1,115 Rossmann stores (Jan 2013 - Jul 2015)** to identify the key drivers of revenue and recommend actions for store management.

📄 **Full write-up (Vietnamese):** [Notion](https://speckle-option-f51.notion.site/Rossmann-Store-Sales-Ph-n-t-ch-hi-u-qu-c-a-h-ng-b-ng-SQL-Power-BI-42a2111afe5d80779b48e487d91fd27e)

📊 **Dashboard (PDF):** [powerbi/rossmann_dashboard.pdf](powerbi/rossmann_dashboard.pdf)

**Tools:** SQL (DuckDB, DBeaver) · Power BI · DAX

![Dashboard – Overview](image/rossmann_1_tong_quan.png)

## Key Findings

- **Customer traffic drives revenue:** correlation of 0.83, while spend per customer shows almost no correlation (0.00).
- **Revenue is seasonal:** it peaks in December, 22–26% above the annual average.
- **Promotions lift revenue by 38.8%**, driven by both more customers (+19.8%) and higher spend per customer (+15.9%).
- **Type b stores** (already high-traffic) gain only 20% from promotions, about half the uplift of other store types.
- **The extended assortment level** delivers 3–16% more revenue than the basic level across every store type.

## Recommendations

- Increase staffing and inventory from early November to prepare for the December peak.
- On promotion days: add more cashiers and place add-on products near the checkout.
- Scale back promotions at type b stores and redirect the budget to type d stores (highest uplift).
- Pilot an expanded assortment at basic-level stores before rolling it out across the chain.

## Workflow

1. **Data cleaning (SQL):** 1,017,209 rows → 844,338 rows after removing closed days and open days with zero sales. Found 180 stores missing data for the second half of 2014, so average sales per store per day is used instead of total sales.
2. **Analysis (SQL):** 8 business questions: seasonality, day of week, promotions, store type, assortment level, competition, store ranking and store segmentation. Uses CTEs, window functions (`RANK`, `NTILE`), `FILTER`, `MEDIAN`, `CORR`.
3. **Data model (Power BI):** star schema with `fact_sales`, `dim_store` and `DimDate`.
4. **Dashboard (Power BI + DAX):** 3 pages: Overview, Promotions, Store Performance. All metrics were cross-checked against the SQL results.

## Dashboard

| Overview | Promotions | Store Performance |
| --- | --- | --- |
| ![](image/rossmann_1_tong_quan.png) | ![](image/rossmann_2_khuyen_mai.png) | ![](image/rossmann_3_hieu_qua_cua_hang.png) |

## Project Structure

```
rossmann-store-sales-analysis/
├── README.md                   # Vietnamese version
├── README_EN.md                # English version
├── sql/
│   ├── 02_load_and_check.sql   # Load data, run quality checks and clean
│   ├── 03_analysis.sql         # SQL queries answering the business questions
│   └── 04_export.sql           # Export fact/dimension tables for Power BI
├── powerbi/
│   ├── rossmann_dashboard.pbix
│   └── rossmann_dashboard.pdf
└── image/
    ├── rossmann_1_tong_quan.png
    ├── rossmann_2_khuyen_mai.png
    └── rossmann_3_hieu_qua_cua_hang.png
```

## Reproducing the Project

1. Download `train.csv` and `store.csv` from the [Rossmann Store Sales competition on Kaggle](https://www.kaggle.com/c/rossmann-store-sales/data). The data is not included in this repository.
2. Create a DuckDB connection in DBeaver, update the file paths in the scripts to match your machine, then run the files in the `sql/` folder in order.
3. Open `powerbi/rossmann_dashboard.pbix` in Power BI Desktop.

## Limitations

- No cost data is available, so the profitability of promotions cannot be calculated.
- The results are correlational; pilots are needed to confirm causation.
- Type b has only 17 stores; Promo2, public holidays and school holidays have not been analyzed yet.
