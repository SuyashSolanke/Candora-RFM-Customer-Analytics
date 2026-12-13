# Candora Confectionery Co. - Customer Analytics and RFM Segmentation

**Live Interactive Dashboard:** [Power BI Service Report](https://app.powerbi.com/groups/me/reports/5d4c9df0-6996-4a1d-827f-f8cdec6b8aaf/4400d65d177d276c579a?experience=power-bi&bookmarkGuid=51c576dffc9ee837d107)
**Source Dataset:** [Maven Analytics - US Candy Distributor](https://mavenanalytics.io/data-playground/us-candy-distributor)
**Design Reference:** [Power BI Dashboard Tutorial](https://youtu.be/LQa0SiuZfhA?si=iypdeo2uI4-U0ciw)

---

## 1. Executive Summary

### Business Problem
Candora Confectionery Co. generated **$138,284.12** in total sales across **5,044 unique customers** between 2021 and 2024, yet **99.4% of customers (5,015 out of 5,044)** placed orders on only a single purchase date. Consequently, **66.04% of the customer base (3,331 customers)** has not purchased within 365 days of the snapshot date (`2024-12-31`), putting **$90,903.57 (65.7% of historical revenue)** at risk of permanent attrition.

### Methodology
1. **SQL Data Preparation (`SQLQuery.sql`):** Inspected raw fact and dimension tables, verified zero nulls across primary keys, standardized date formats using `TRY_CONVERT`, and exported a clean transactional table (`dbo.candy_sales`).
2. **Python Deduplication and RFM Modeling (`DA.ipynb`):** Removed 313 duplicate line items (`10,194` to `9,881` rows), engineered Recency, Frequency, and Monetary metrics anchored to `2024-12-31`, resolved severe frequency skewness using rule-based frequency scoring (`np.select`), and classified customers into six behavioral segments.
3. **Power BI Star-Schema Modeling and Visualization (`RFM Customer Analytics.pbix`):** Built a 1-to-many star relationship (`customers_rfm` to `transactions`), authored core DAX measures, and designed a two-page interactive report with bookmark toggles and cross-filtering slicers.

### Skills Demonstrated
* **SQL Server (T-SQL):** Schema inspection, null auditing, data type casting (`TRY_CONVERT`), table extraction.
* **Python (`Pandas`, `NumPy`, `Matplotlib`, `Seaborn`):** Deduplication, customer-level aggregation, quintile ranking (`pd.qcut`), rule-based scoring (`np.select`), distribution diagnostics.
* **Power BI:** Star-schema data modeling, DAX measure development, bookmark-driven view switching, KPI card design, dynamic slicer filtering.
* **Business Analytics:** RFM customer segmentation, churn cohort diagnosis, product margin evaluation, geographic market sizing.

---

## 2. Repository Structure

```text
Candora-RFM-Customer-Analytics/
|-- Dataset/
|   |-- Candy_Factories.csv                  # Factory coordinates and names (5 rows)
|   |-- Candy_Products.csv                   # Product catalog, unit prices, and unit costs (15 rows)
|   |-- Candy_Sales.csv                      # Raw transactional sales data (10,194 rows)
|   |-- Candy_Targets.csv                    # Divisional sales targets (3 rows)
|   |-- candy_distributor_data_dictionary.csv # Official Maven Analytics field definitions
|-- images/
|   |-- home.png                             # Landing page and Key Metrics Glossary
|   |-- sales.png                            # Business Overview - Sales view
|   |-- customers.png                        # Business Overview - Customers view
|   |-- country.png                          # RFM Analysis - Country Performance Summary
|   |-- segment.png                          # RFM Analysis - Segment Performance Summary
|   |-- data_model.png                       # Power BI Star-Schema Data Model view
|-- SQLQuery.sql                             # SQL Server data cleaning and extraction script
|-- DA.ipynb                                 # Python deduplication, RFM scoring, and EDA notebook
|-- candora_rfm_dashboard_data.xlsx          # Cleaned multi-sheet workbook powering Power BI
|-- RFM Customer Analytics.pbix              # Interactive Power BI Desktop report
|-- README.md                                # Project documentation and case study
```

---

## 3. Data Dictionary

### Transactional and Product Tables (`transactions` / Raw CSVs)

| Field Name | Source Table | Data Type | Description |
| :--- | :--- | :--- | :--- |
| `order_id` | `Candy_Sales` | Text | Unique product-level order identifier (`US-YYYY-CustomerID-ProductCode`) |
| `order_date` | `Candy_Sales` | Date | Date the customer order was placed (2021-01-01 to 2024-12-30) |
| `customer_id` | `Candy_Sales` | Integer | Unique identifier for each purchasing customer (5,044 distinct) |
| `country` | `Candy_Sales` | Text | Customer country (`United States` or `Canada`) |
| `city` / `state` / `region` | `Candy_Sales` | Text | Customer city, state/province, and sales region (`Pacific`, `Atlantic`, `Interior`, `Gulf`) |
| `division` | `Candy_Sales` | Text | Product category (`Chocolate`, `Other`, `Sugar`) |
| `product_id` / `product_name` | `Candy_Products` | Text | Unique SKU code and commercial product name |
| `sales` | `Candy_Sales` | Float | Total line-item revenue in USD (`Unit Price * Units`) |
| `units` | `Candy_Sales` | Integer | Quantity of units sold in the transaction line |
| `gross_profit` / `cost` | `Candy_Sales` | Float | Gross profit (`Sales - Cost`) and product manufacturing cost in USD |

### Engineered Customer Table (`customers_rfm`)

| Field Name | Source | Data Type | Description |
| :--- | :--- | :--- | :--- |
| `recency` | `DA.ipynb` | Integer | Days elapsed between the customer's last purchase and `2024-12-31` |
| `frequency` | `DA.ipynb` | Integer | Count of distinct purchase dates (`order_date`) per customer |
| `monetary` | `DA.ipynb` | Float | Total cumulative revenue (`sales`) generated by the customer |
| `profit` | `DA.ipynb` | Float | Total cumulative gross profit generated by the customer |
| `r_score` | `DA.ipynb` | Integer | Recency quintile score (`5` = most recent, `1` = oldest) |
| `f_score` | `DA.ipynb` | Integer | Rule-based frequency score (`5` for 3+ dates, `3` for 2 dates, `1` for 1 date) |
| `m_score` | `DA.ipynb` | Integer | Monetary quintile score (`5` = highest spend, `1` = lowest spend) |
| `rfm_score` | `DA.ipynb` | Text | Concatenated 3-digit RFM score (`r_score` + `f_score` + `m_score`) |
| `segment` | `DA.ipynb` | Text | Assigned tier (`Champions`, `Loyal`, `New`, `At Risk`, `Needs Attention`, `Lost`) |
| `churn_flag` | `DA.ipynb` | Integer | Binary churn indicator (`1` if `recency > 365` days, else `0`) |

---

## 4. Data Cleaning and Frequency Distribution Challenge

### Step-by-Step Cleaning Summary
1. **Null and Schema Audit (`SQLQuery.sql`):** Checked `Order_ID`, `Order_Date`, `Customer_ID`, and `Product_ID` across 10,194 raw rows; zero null records were found. Standardized mixed date strings into `DATETIME2` using `COALESCE(TRY_CONVERT(..., 105), TRY_CONVERT(..., 120))` and dropped non-analytical shipping/postal fields (`Row ID`, `Ship Date`, `Ship Mode`, `Postal Code`).
2. **Duplicate Line-Item Removal (`DA.ipynb`):** Dropping row-level shipping identifiers exposed **313 exact duplicate product line items** (all within the `Chocolate` division, totaling **$3,499.51** in inflated revenue). Removing duplicates reduced the dataset to **9,881 clean transactions** while preserving all **5,044 unique customers**.

### Before vs. After Cleaning Comparison

| Metric | Raw Dataset (`Candy_Sales`) | Cleaned Dataset (`transactions`) | Change / Impact |
| :--- | :---: | :---: | :--- |
| **Total Rows** | 10,194 | 9,881 | -313 duplicate rows removed |
| **Unique Customers** | 5,044 | 5,044 | 100% customer coverage preserved |
| **Unique Product Order IDs** | 8,549 | 8,549 | 0 valid orders lost |
| **Total Sales** | $141,783.63 | $138,284.12 | -$3,499.51 duplicate inflation removed |
| **Total Gross Profit** | $93,442.80 | $91,076.41 | 65.86% clean gross margin |
| **Total Units Sold** | 38,654 | 37,667 | -987 duplicate units removed |

### How the Frequency Skewness Issue Was Solved
During RFM scoring in `DA.ipynb`, standard 5-bin quantile splitting (`pd.qcut`) failed on `frequency` because **5,015 out of 5,044 customers (99.4%) ordered on only 1 distinct date** (with only 22 customers having 2 dates and 7 customers having 3 to 5 dates). Identical bin edges prevented `qcut` from creating five distinct quintiles.
* **Resolution:** Replaced quantile binning on `frequency` with explicit business-rule thresholds via `np.select` (`frequency >= 3` scored `5`, `frequency == 2` scored `3`, and `frequency == 1` scored `1`), and isolated multi-visit buyers (`frequency >= 2` within 365 days) into a dedicated **Loyal** segment while segmenting single-visit buyers by **Recency** and **Monetary** scores.

---

## 5. SQL and Python Workflow Results

### SQL Preparation (`SQLQuery.sql`)
* **What was done:** Selected the 14 core business columns from `dbo.fact_sales`, standardized `Order_Date` formats, and materialized `dbo.candy_sales`.
* **Query Verification Result:** Confirmed `0` nulls in key columns and verified two distinct markets (`United States` and `Canada`).

### Python RFM Segmentation Output (`DA.ipynb`)
* **What was done:** Aggregated `transactions` at the `customer_id` grain using `2024-12-31` as the snapshot date, computed `r_score`, `f_score`, and `m_score`, and validated that zero customers remained `Unassigned`.

| RFM Segment | Definition Rule | Customers | Share of Customers | Total Sales | Share of Sales | Avg Sales / Customer | Avg Recency (Days) | Avg Freq |
| :--- | :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| **Lost** | `recency > 365` | 3,331 | 66.0% | $90,903.57 | 65.7% | $27.29 | 835 | 1.00 |
| **At Risk** | `91-365 days` and `M >= 4` | 423 | 8.4% | $19,793.76 | 14.3% | $46.79 | 206 | 1.00 |
| **Champions** | `<= 90 days` and `M >= 4` | 251 | 5.0% | $11,759.28 | 8.5% | $46.85 | 44 | 1.00 |
| **Needs Attention** | `91-365 days` and `M < 4` | 636 | 12.6% | $8,181.47 | 5.9% | $12.86 | 205 | 1.00 |
| **New** | `<= 90 days` and `M < 4` | 376 | 7.5% | $4,825.40 | 3.5% | $12.83 | 41 | 1.00 |
| **Loyal** | `<= 365 days` and `F >= 2` | 27 | 0.5% | $2,820.64 | 2.0% | $104.47 | 113 | 2.48 |

---

## 6. Data Model and Core DAX Measures

### Star-Schema Relationship
The Power BI model connects the customer-level dimension table (`customers_rfm`, 5,044 unique rows) to the transaction fact table (`transactions`, 9,881 rows) via a **1-to-Many (`1:*`)** single-direction filter on `customer_id`.

![Data Model Diagram](images/data_model.png)

### Core DAX Measures

```dax
// 1. Total Revenue
Total Sales = SUM ( transactions[sales] )

// 2. Distinct Purchasing Customers
Total Customers = DISTINCTCOUNT ( transactions[customer_id] )

// 3. Revenue per Active/Filtered Customer
Avg Sales per Customer = DIVIDE ( [Total Sales], [Total Customers] )

// 4. Customer Churn Rate (Anchored to Dec 31, 2024 Snapshot)
Churn Rate % =
DIVIDE (
    CALCULATE (
        DISTINCTCOUNT ( transactions[customer_id] ),
        customers_rfm[churn_flag] = 1
    ),
    [Total Customers]
)
```

---

## 7. Data Storytelling and Interactive Dashboard Walkthrough

1. **Home Page and Metrics Glossary (`images/home.png`):** Provides one-click navigation into **Business Overview** and **RFM Analysis**, paired with a **Key Metrics Glossary** defining `Churn Rate`, `Recency (R)`, `Frequency (F)`, `Monetary (M)`, and `Avg Sales per Customer` so stakeholders interpret every KPI consistently.
   ![Home Page](images/home.png)

2. **Business Overview - Sales and Customers Views (`images/sales.png` and `images/customers.png`):** Tracks top-level KPIs (**$138K Total Sales**, **5K Total Customers**, **66.0% Churn Rate %**, **$27.4 AOV**) with six dynamic slicers (`Year`, `Quarter`, `Month`, `Country`, `Segment`, `Is Churned`), a **Clear all slicers** reset button, and bookmark buttons toggling between **Sales** and **Customers** across segment retention bars and time-series trends.
   ![Business Overview - Sales](images/sales.png)
   ![Business Overview - Customers](images/customers.png)

3. **RFM Analysis - Country and Segment Views (`images/country.png` and `images/segment.png`):** Breaks down average RFM scores (`Avg F`, `Avg R`, `Avg M`), `Avg Sales per Customer`, and churn trajectories across geographies and customer segments using interactive **Segment** and **Country** bookmark toggles.
   ![RFM Analysis - Country](images/country.png)
   ![RFM Analysis - Segment](images/segment.png)

---

## 8. Key Analytical Insights

* **Strong YoY Top-Line Expansion:** Annual revenue grew from **$28,367 (2021)** and **$28,210 (2022)** to **$35,876 (2023, +27.2%)** and **$45,831 (2024, +27.7%)**, driven almost entirely by new customer acquisition (expanding from 991 customers in 2021 to 1,713 in 2024).
* **Late-Year Seasonal Concentration:** **38.2% of total revenue ($52,766)** occurs in **Q4**, peaking in **November ($20,151)** and **December ($20,673)** alongside a **September surge ($18,876)**, whereas **February ($3,862)** represents the annual trough.
* **Repeat Buyers Generate Nearly 4x Revenue:** The **27 Loyal customers** average **$104.47 in sales** compared to the overall average of **$27.42**, confirming that converting one-time buyers into second-time buyers is the single highest-leverage growth driver.
* **Product Division Imbalance vs. Targets:** **Chocolate** generates **$128,193 (92.7% of sales)** at a **67.4% margin** (far exceeding its $27,000 target), and **Other** achieves **$9,663** (beating its $3,000 target, led by *Lickable Wallpaper* at $7,860). Conversely, **Sugar** reached only **$427.48** against a **$15,000 target** (2.8% attainment), while *Kazookles* operates on a thin **7.7% gross margin** ($3.25 price vs. $3.00 cost).
* **High-Value Canadian Cohort:** While the **United States** accounts for **97.9% of sales ($135,413 across 5,009 customers)**, **Canada** (**63 customers, $2,871 sales**) delivers a **68.6% higher spend per customer ($45.57 vs. $27.03)**.
* **Methodological Note on Historical Year Churn:** Because `churn_flag` is anchored to `2024-12-31` (`recency > 365`), filtering `Churn Rate %` by historical purchase years (2021-2023) displays 98.2%-99.5% churn because any customer whose final purchase occurred prior to 2024 automatically exceeds the 365-day inactivity threshold.

---

## 9. Business Recommendations

1. **Launch a 90-to-180 Day Win-Back Campaign for `At Risk` Buyers:** Target the **423 At Risk customers** (who already spend **$46.79 on average**, totaling **$19,794**) with personalized replenishment reminders and time-limited bundle offers before they cross the 365-day mark into the `Lost` segment.
2. **Automate a Second-Purchase Onboarding Flow for `Champions` and `New` Customers:** Because **99.4% of customers buy only once**, trigger an automated post-purchase discount 21 to 30 days after a customer's first order (`251 Champions` and `376 New` buyers) to convert single-visit shoppers into high-value `Loyal` repeat buyers ($104.47 average spend).
3. **Capitalize on Q4 and September Seasonal Peaks:** Front-load inventory and paid acquisition ahead of **September** and **November-December** (38.2% of annual sales), while introducing Valentine's Day / Q1 promotional bundles to lift **February** revenue ($3,862).
4. **Rebalance Product Portfolio and Targets:** Re-evaluate the unrealistic **$15,000 Sugar division target** (or cross-merchandise *Sugar* items as checkout add-ons to *Wonka Bar* orders), and review pricing or supplier costs on **Kazookles** (7.7% margin) to protect profitability.
5. **Expand Acquisition in Canada and Top US Regions:** Replicate high-performing Pacific (**$45,165**) and Atlantic (**$40,153**) distribution playbooks in **Canada**, where average customer spend (**$45.57**) significantly outperforms the US (**$27.03**).

---

## 10. Next Steps

1. **Dynamic Rolling Churn Measure in DAX:** Add a dynamic `Rolling 365-Day Churn %` DAX measure evaluated relative to `MAX(transactions[order_date])` in the current filter context so historical year-over-year churn trends can be analyzed alongside the static `2024-12-31` snapshot.
2. **Cohort Retention Matrix:** Build a quarterly acquisition cohort heatmap in Python and Power BI to track repeat-purchase conversion rates across 2021-2024 cohorts.
3. **Automated ETL Pipeline:** Replace manual Excel exports between SQL Server and Power BI with a scheduled Python ETL script or Power Query direct SQL connection so RFM scores and segment assignments refresh automatically as new orders arrive.
