<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>Candora RFM Customer Analytics - README</title>
<style>
body { font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, Oxygen, Ubuntu, sans-serif; line-height: 1.6; max-width: 900px; margin: 40px auto; padding: 0 20px; color: #222; }
h1 { border-bottom: 2px solid #333; padding-bottom: 8px; }
h2 { color: #1a365d; margin-top: 32px; border-bottom: 1px solid #ddd; padding-bottom: 4px; }
h3 { color: #2c5282; }
code, pre { background: #f6f8fa; border-radius: 6px; font-family: 'SFMono-Regular', Consolas, 'Liberation Mono', Menlo, monospace; font-size: 13px; }
pre { padding: 12px; overflow-x: auto; border: 1px solid #e1e4e8; }
ul { padding-left: 20px; }
.badge { display: inline-block; background: #edf2f7; color: #2d3748; padding: 2px 8px; border-radius: 12px; font-size: 12px; margin-right: 6px; }
table { border-collapse: collapse; width: 100%; margin: 16px 0; }
th, td { border: 1px solid #ddd; padding: 8px 12px; text-align: left; }
th { background: #edf2f7; }
</style>
</head>
<body>

<h1>Candora Confectionery Co. – RFM Customer Analytics</h1>

<p>
<span class="badge">SQL</span>
<span class="badge">Python</span>
<span class="badge">Pandas</span>
<span class="badge">Power BI</span>
<span class="badge">RFM Segmentation</span>
<span class="badge">Customer Analytics</span>
</p>

<p>
<strong>Live Dashboard:</strong> <a href="https://app.powerbi.com/groups/me/reports/5d4c9df0-6996-4a1d-827f-f8cdec6b8aaf/4400d65d177d276c579a">Power BI Report</a><br>
<strong>Source Dataset:</strong> <a href="https://mavenanalytics.io/data-playground/us-candy-distributor">Maven Analytics – US Candy Distributor</a>
</p>

<!-- ===================== DATA MODEL ===================== -->
<h2>Data Model</h2>
<p>
<em>(Upload your Power BI star-schema screenshot to the images folder and replace the placeholder below)</em>
</p>
<pre>
![Data Model](images/data_model.png)
</pre>
<p>
Star-schema design:
</p>
<ul>
  <li><strong>customers_rfm</strong> (dimension) – one row per customer with Recency, Frequency, Monetary scores and segment labels</li>
  <li><strong>transactions</strong> (fact) – cleaned order lines linked by <code>customer_id</code> (1-to-many)</li>
</ul>

<!-- ===================== EXECUTIVE SUMMARY ===================== -->
<h2>1. Executive Summary</h2>
<p>
Candora sold <strong>$138,284</strong> of candy to <strong>5,044 customers</strong> between 2021–2024.  
Almost every customer (99.4%) bought only once. As a result, <strong>66% of customers</strong> have not returned in over a year, putting <strong>$90,900 (66% of all revenue)</strong> at risk of being lost forever.
</p>
<p>
This project used SQL + Python to clean the data, build RFM scores, and create six clear customer segments.  
A Power BI dashboard then turns those segments into actionable views for marketing and sales teams.
</p>

<!-- ===================== BUSINESS PROBLEM ===================== -->
<h2>2. Business Problem</h2>
<p>
Candora’s growth is driven almost entirely by new customers. Very few people come back for a second purchase.  
The company needed answers to three simple questions:
</p>
<ul>
  <li>Which customers are most valuable right now?</li>
  <li>Which customers are about to leave (or have already left)?</li>
  <li>Where should marketing effort and budget go first?</li>
</ul>
<p>
Without clear segments, every customer looks the same and marketing money is wasted.
</p>

<!-- ===================== METHODOLOGY ===================== -->
<h2>3. Methodology</h2>
<ol>
  <li><strong>SQL cleaning</strong> – Checked for nulls, fixed date formats, and extracted a clean transaction table.</li>
  <li><strong>Python cleaning & RFM scoring</strong> – Removed 313 duplicate rows, calculated Recency / Frequency / Monetary values, and created segment labels.</li>
  <li><strong>Power BI modeling</strong> – Built a star schema, wrote key DAX measures, and designed an interactive two-page report.</li>
</ol>

<p><strong>Sample code – removing duplicates (from DA.ipynb):</strong></p>
<pre>
df.duplicated().sum()          # 313 duplicates found
df.drop_duplicates(inplace=True)
df.duplicated().sum()          # 0 remaining
</pre>

<p><strong>Sample code – rule-based frequency scoring (because 99.4% of customers bought only once):</strong></p>
<pre>
# Standard pd.qcut failed because almost everyone had frequency = 1
# Solution: business rules with np.select
conditions = [
    df['frequency'] >= 3,
    df['frequency'] == 2,
    df['frequency'] == 1
]
choices = [5, 3, 1]
df['f_score'] = np.select(conditions, choices, default=1)
</pre>

<p><strong>Sample code – core RFM aggregation:</strong></p>
<pre>
snapshot_date = pd.Timestamp('2024-12-31')

rfm = df.groupby('customer_id').agg(
    recency = ('order_date', lambda x: (snapshot_date - x.max()).days),
    frequency = ('order_date', 'nunique'),
    monetary = ('sales', 'sum'),
    profit = ('gross_profit', 'sum')
).reset_index()
</pre>

<!-- ===================== SKILLS ===================== -->
<h2>4. Skills Demonstrated</h2>
<ul>
  <li><strong>SQL Server (T-SQL)</strong> – null checks, date standardization with TRY_CONVERT, table extraction</li>
  <li><strong>Python (Pandas, NumPy)</strong> – deduplication, customer-level aggregation, custom scoring with np.select</li>
  <li><strong>Power BI</strong> – star-schema modeling, DAX measures, interactive slicers & bookmarks</li>
  <li><strong>Business Analytics</strong> – RFM segmentation, churn diagnosis, revenue-at-risk calculation</li>
</ul>

<!-- ===================== RESULTS & RECOMMENDATIONS ===================== -->
<h2>5. Results & Business Recommendations</h2>

<h3>Customer Segments (as of 31 Dec 2024)</h3>
<table>
  <tr>
    <th>Segment</th>
    <th>Customers</th>
    <th>% of Customers</th>
    <th>Total Sales</th>
    <th>% of Sales</th>
    <th>Avg Sales / Customer</th>
  </tr>
  <tr>
    <td><strong>Lost</strong></td>
    <td>3,331</td>
    <td>66.0%</td>
    <td>$90,904</td>
    <td>65.7%</td>
    <td>$27.29</td>
  </tr>
  <tr>
    <td><strong>At Risk</strong></td>
    <td>423</td>
    <td>8.4%</td>
    <td>$19,794</td>
    <td>14.3%</td>
    <td>$46.79</td>
  </tr>
  <tr>
    <td><strong>Champions</strong></td>
    <td>251</td>
    <td>5.0%</td>
    <td>$11,759</td>
    <td>8.5%</td>
    <td>$46.85</td>
  </tr>
  <tr>
    <td><strong>Needs Attention</strong></td>
    <td>636</td>
    <td>12.6%</td>
    <td>$8,181</td>
    <td>5.9%</td>
    <td>$12.86</td>
  </tr>
  <tr>
    <td><strong>New</strong></td>
    <td>376</td>
    <td>7.5%</td>
    <td>$4,825</td>
    <td>3.5%</td>
    <td>$12.83</td>
  </tr>
  <tr>
    <td><strong>Loyal</strong></td>
    <td>27</td>
    <td>0.5%</td>
    <td>$2,821</td>
    <td>2.0%</td>
    <td>$104.47</td>
  </tr>
</table>

<h3>Key Insights</h3>
<ul>
  <li><strong>99.4%</strong> of customers bought on only one date → almost no repeat business.</li>
  <li>The tiny <strong>Loyal</strong> group (27 people) spends nearly <strong>4×</strong> more than the average customer.</li>
  <li><strong>$90,900</strong> of historical revenue sits in the Lost segment and is at high risk of never returning.</li>
  <li>Chocolate products drive 93% of sales and have healthy margins; Sugar products are far below target.</li>
</ul>

<h3>Recommendations</h3>
<ol>
  <li><strong>Win-back campaign</strong> for the 3,331 Lost customers (especially those with high past monetary value).</li>
  <li><strong>Protect the At Risk group</strong> (423 customers) with a special offer before they slip into Lost.</li>
  <li><strong>Turn one-time buyers into Loyal</strong> – even a small increase in second purchases has huge revenue impact.</li>
  <li><strong>Focus marketing budget</strong> on Champions + At Risk first (highest spend and highest risk).</li>
  <li>Investigate why Sugar division is so far below its sales target.</li>
</ol>

<!-- ===================== NEXT STEPS ===================== -->
<h2>6. Next Steps</h2>
<ul>
  <li>Add a simple “next best action” column for each segment (e.g., “Send 15% coupon”, “Invite to loyalty program”).</li>
  <li>Track segment movement month-over-month to measure campaign success.</li>
  <li>Combine RFM scores with product affinity to create more personalized offers.</li>
  <li>Schedule the RFM calculation to refresh automatically every month.</li>
</ul>

<hr>
<p style="font-size: 14px; color: #666;">
<strong>Tools used:</strong> SQL Server • Python (Pandas, NumPy) • Power BI • Jupyter Notebook<br>
<strong>Dataset:</strong> <a href="https://mavenanalytics.io/data-playground/us-candy-distributor">Maven Analytics – US Candy Distributor</a>
</p>

</body>
</html>
