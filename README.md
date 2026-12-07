# Dubai Real Estate Market Analysis 2026

**What should you know before you buy a home in Dubai?**
An end-to-end data analytics project on 123,294 home sales registered with the Dubai Land Department from 1 January to 7 December 2026, built with **Python, SQL and Power BI**.

![Market overview](screenshots/01_market_overview.png)

---

## Key findings

| Buyer question | What the data says |
|---|---|
| **Is the market crashing?** | No. Monthly sales fell 40% from January to November, but median price per sqft held between AED 1,639 and 1,822. The market is cooling, not crashing. |
| **What did the regional war do?** | After the war began in late February, sales fell 26% a month (14,065 → 10,443) while price per sqft fell only 4% (AED 1,772 → 1,695). |
| **Is it recovering?** | Prices have bottomed out: AED/sqft rose from 1,650 (Sep) to 1,674 (Nov). Ready-home sales recovered 72% from May to October. |
| **Off-plan or ready?** | Off-plan is 74% of sales and costs 24% more per sqft (AED 1,769 vs 1,432), but the total price is the same (~AED 1.3M) because off-plan homes are 15% smaller. |
| **Where are people buying?** | Budget off-plan hubs lead: Madinat Al Mataar, Jumeirah Village Circle, Dubai Land Residence Complex and Majan. |
| **What does AED 1M buy?** | 91% of studios sell for AED 1M or less, but only 23% of 1-beds and 4% of 2-beds. |
| **Cheapest vs most expensive?** | From AED 713/sqft (International City Ph 1) to AED 3,547/sqft (Business Park): a 5× range. |
| **Best value?** | Six areas are below the city median of AED 1,708/sqft **and** still rising: Down Town Jabal Ali (+16.9%), Dubai Production City, International City Ph 2 & 3, Dubai South, City of Arabia and Motor City. |

---

## Dashboard (Power BI, 3 pages)

| Market overview | Area explorer | Investor value map |
|---|---|---|
| ![](screenshots/01_market_overview.png) | ![](screenshots/02_area_explorer.png) | ![](screenshots/03_investor_value_map.png) |

- KPI cards: total sales, value, median price, median price per sqft, off-plan %
- Slicers for property type, bedrooms, price band, area and quarter, with a Clear filters button
- Custom theme (navy and teal) with a Dubai skyline background

---

## How it was built

| Stage | File | What it does |
|---|---|---|
| 1. Clean | `01_cleaning.ipynb` | Fixes types, removes duplicates, keeps flat and villa sales, adds price per sqft, removes the top and bottom 1% outliers |
| 2. Explore | `02_exploration.ipynb` | 7 charts (saved in `charts/`) on trends, areas and value |
| 3. Query | `03_sql_analysis.ipynb`, `analysis.sql` | SQL with CTEs, `LAG()`, `RANK()`, `CASE WHEN` and a median built with `ROW_NUMBER()` |
| 4. Model | `04_star_schema.ipynb`, `model/` | Star schema: `fact_sales` + 5 dimensions (date, area, project, property, sale type), tested in Python |
| 5. Visualise | `dubai_real_estate_dashboard.pbix` | Power BI dashboard with DAX measures (medians, H1 vs H2 growth, month-on-month change) |
| Present | `Dubai Real Estate Market Analysis 2026.pptx` | 18-slide presentation of the findings |

### Data cleaning
147,226 raw rows → **123,294 clean home sales** (AED 226.8 billion).

1. Renamed columns and converted dates and numbers
2. Removed duplicate transaction numbers
3. Kept sales of flats and villas only
4. Added size in sqft and price per sqft
5. Removed the top and bottom 1% of price per sqft per property type
6. Fixed line breaks hidden inside the parking column, which had broken the Power BI import

### Star schema
![Star schema in Power BI](screenshots/04_star_schema.ipynb.png)

| Table | Rows | What it holds |
|---|---|---|
| `fact_sales` | 123,294 | One row per sale: keys plus price, size and price per sqft |
| `dim_date` | 365 | Calendar for 2026, marked as the date table |
| `dim_area` | 1 per area | Area name, price band and a best-value flag |
| `dim_project` | 1 per project | Building or development name and nearest metro |
| `dim_property` | 1 per type + bedrooms | Flat or villa, and number of bedrooms |
| `dim_sale_type` | small | Off-plan or ready, freehold or not, procedure (a junk dimension) |

All relationships are one-to-many from each dimension to `fact_sales`, with single-direction filters and integer keys. The tables are in `model/`, built and tested in `04_star_schema.ipynb`.

```
                dim_date
                   │
dim_area ── fact_sales ── dim_project
              │        │
     dim_property   dim_sale_type
```

---

## Tools
Python (pandas, matplotlib) · SQL (SQLite) · Power BI (DAX, star schema) · Jupyter in VS Code

## Data
Dubai Land Department open data (Transactions), 1 Jan – 7 Dec 2026.
The raw and clean CSV files are not in this repo because of their size. Download the transactions file from the [Dubai Land Department open data portal](https://dubailand.gov.ae/en/open-data/real-estate-data/), save it in this folder and run the notebooks in order.

## Limits
- One year of data: growth compares two halves of 2026
- Registered sale prices only, no rents, so no rental yield yet
- December has only 7 days, so monthly trends stop at November
- This is a learning project, not financial advice

## Author
**Hudaif Ubaid**, Data Analyst · Dubai, UAE
