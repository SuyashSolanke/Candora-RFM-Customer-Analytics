# Candora Confectionery Co. – RFM Customer Analytics

![SQL](https://img.shields.io/badge/SQL-edf2f7?style=flat-square)
![Python](https://img.shields.io/badge/Python-edf2f7?style=flat-square)
![Pandas](https://img.shields.io/badge/Pandas-edf2f7?style=flat-square)
![Power BI](https://img.shields.io/badge/Power%20BI-edf2f7?style=flat-square)
![RFM Segmentation](https://img.shields.io/badge/RFM%20Segmentation-edf2f7?style=flat-square)
![Customer Analytics](https://img.shields.io/badge/Customer%20Analytics-edf2f7?style=flat-square)

**Live Dashboard:** [Power BI Report](https://app.powerbi.com/groups/me/reports/5d4c9df0-6996-4a1d-827f-f8cdec6b8aaf/4400d65d177d276c579a)
**Source Dataset:** [Maven Analytics – US Candy Distributor](https://mavenanalytics.io/data-playground/us-candy-distributor)

---

## Data Model

![Data Model](images/data_model.png)

Star-schema design:

- **customers_rfm** (dimension) – one row per customer with Recency, Frequency, Monetary scores and segment labels
- **transactions** (fact) – cleaned order lines linked by `customer_id` (1-to-many)

## 1. Executive Summary

Candora sold **$138,284** of candy to **5,044 customers** between 2021–2024. Almost every customer (99.4%) bought only once. As a result, **66% of customers** have not returned in over a year, putting **$90,900 (66% of all revenue)** at risk of being lost forever.

This project used SQL + Python to clean the data, build RFM scores, and create six clear customer segments. A Power BI dashboard then turns those segments into actionable views for marketing and sales teams.

## 2. Business Problem

Candora's growth is driven almost entirely by new customers. Very few people come back for a second purchase. The company needed answers to three simple questions:

- Which customers are most valuable right now?
- Which customers are about to leave (or have already left)?
- Where should marketing effort and budget go first?

Without clear segments, every customer looks the same and marketing money is wasted.

## 3. Methodology

1. **SQL cleaning** – Checked for nulls, fixed date formats, and extracted a clean transaction table.
2. **Python cleaning & RFM scoring** – Removed 313 duplicate rows, calculated Recency / Frequency / Monetary values, and created segment labels.
3. **Power BI modeling** – Built a star schema, wrote key DAX measures, and designed an interactive two-page report.

**Sample code – removing duplicates (from `DA.ipynb`):**

```python
df.duplicated().sum()          # 313 duplicates found
df.drop_duplicates(inplace=True)
df.duplicated().sum()          # 0 remaining
```

**Sample code – rule-based frequency scoring (because 99.4% of customers bought only once):**

```python
# Standard pd.qcut failed because almost everyone had frequency = 1
# Solution: business rules with np.select
conditions = [
    df['frequency'] >= 3,
    df['frequency'] == 2,
    df['frequency'] == 1
]
choices =[1][3][5]
df['f_score'] = np.select(conditions, choices, default=1)
```

**Sample code – core RFM aggregation:**

```python
snapshot_date = pd.Timestamp('2024-12-31')

rfm = df.groupby('customer_id').agg(
    recency = ('order_date', lambda x: (snapshot_date - x.max()).days),
    frequency = ('order_date', 'nunique'),
    monetary = ('sales', 'sum'),
    profit = ('gross_profit', 'sum')
).reset_index()
```

## 4. Skills Demonstrated

- **SQL Server (T-SQL)** – null checks, date standardization with `TRY_CONVERT`, table extraction
- **Python (Pandas, NumPy)** – deduplication, customer-level aggregation, custom scoring with `np.select`
- **Power BI** – star-schema modeling, DAX measures, interactive slicers & bookmarks
- **Business Analytics** – RFM segmentation, churn diagnosis, revenue-at-risk calculation

## 5. Results & Business Recommendations

### Customer Segments (as of 31 Dec 2024)

| Segment | Customers | % of Customers | Total Sales | % of Sales | Avg Sales / Customer |
|---|---:|---:|---:|---:|---:|
| **Lost** | 3,331 | 66.0% | $90,904 | 65.7% | $27.29 |
| **At Risk** | 423 | 8.4% | $19,794 | 14.3% | $46.79 |
| **Champions** | 251 | 5.0% | $11,759 | 8.5% | $46.85 |
| **Needs Attention** | 636 | 12.6% | $8,181 | 5.9% | $12.86 |
| **New** | 376 | 7.5% | $4,825 | 3.5% | $12.83 |
| **Loyal** | 27 | 0.5% | $2,821 | 2.0% | $104.47 |

### Key Insights

- **99.4%** of customers bought on only one date → almost no repeat business.
- The tiny **Loyal** group (27 people) spends nearly **4×** more than the average customer.
- **$90,900** of historical revenue sits in the Lost segment and is at high risk of never returning.
- Chocolate products drive 93% of sales and have healthy margins; Sugar products are far below target.

### Recommendations

1. **Win-back campaign** for the 3,331 Lost customers (especially those with high past monetary value).
2. **Protect the At Risk group** (423 customers) with a special offer before they slip into Lost.
3. **Turn one-time buyers into Loyal** – even a small increase in second purchases has huge revenue impact.
4. **Focus marketing budget** on Champions + At Risk first (highest spend and highest risk).
5. Investigate why Sugar division is so far below its sales target.

## 6. Next Steps

- Add a simple "next best action" column for each segment (e.g., "Send 15% coupon", "Invite to loyalty program").
- Track segment movement month-over-month to measure campaign success.
- Combine RFM scores with product affinity to create more personalized offers.
- Schedule the RFM calculation to refresh automatically every month.

---

**Tools used:** SQL Server • Python (Pandas, NumPy) • Power BI • Jupyter Notebook
**Dataset:** [Maven Analytics – US Candy Distributor](https://mavenanalytics.io/data-playground/us-candy-distributor)
