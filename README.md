# 🛒 Walmart Sales Analytics: SQL & Excel Project

## 📌 Project Overview

This project analyzes Walmart retail sales data to uncover insights into overall business performance, payment behavior, product category profitability, branch and city performance, peak shopping times, basket size, seasonal sales patterns, and customer satisfaction.

The dataset is available on Kaggle dataset of about **10,000 invoices from 100 Walmart branches across 98 cities (Jan 2019 – Dec 2023)**. Using **SQL Server (T-SQL)** for data cleaning, transformation, KPI calculation and business analysis, and **Microsoft Excel** for the interactive-style dashboard, the project turns raw transaction records into meaningful business insights that can support data-driven decision-making.


## 🎯 Project Objectives

- Clean and prepare raw transaction data using SQL (duplicates, missing values, data types, date formats).
- Calculate key business KPIs: Gross Revenue, Gross Profit, Average Order Value, Transactions and Average Rating.
- Answer business questions using SQL (aggregations, CTEs, window functions, date functions).
- Understand which categories, branches, payment methods and time periods drive sales and profit.
- Analyze customer satisfaction (ratings) across categories, cities and basket sizes.
- Present the key results in an Excel dashboard.


## 📂 Dataset Description and Kaggle Source

- **Source:** [Walmart Sales Dataset on Kaggle](https://www.kaggle.com/datasets/najir0123/walmart-10k-sales-datasets)
- **Raw size:** 10,051 rows × 11 columns
- **After cleaning:** 9,969 rows × 12 columns (one calculated column added)
- **Time period:** 1 January 2019 – 31 December 2023
- **Coverage:** 100 branches, 98 cities, 6 product categories, 3 payment methods

| Column | Description |
|---|---|
| invoice_id | Unique invoice (transaction) number |
| Branch | Walmart branch code (e.g. WALM003) |
| City | City where the branch is located |
| category | Product category: Fashion accessories, Home and lifestyle, Electronic accessories, Food and beverages, Sports and travel, Health and beauty |
| unit_price | Price per unit |
| quantity | Number of units sold |
| date | Date of the transaction |
| time | Time of the transaction |
| payment_method | Credit card, Ewallet or Cash |
| rating | Customer rating of the purchase |
| profit_margin | Profit margin of the product sold |
| amount | Total sale value = quantity × unit_price |


## 🛠️ Tools and Technologies

- **SQL Server (T-SQL)**: Database creation, data cleaning, transformation, KPI calculation and all 19 business-question queries
- **SQL techniques used**: Aggregations, `GROUP BY`, CTEs, window functions (`RANK`, `ROW_NUMBER`), `CASE` logic, subqueries, date/time functions (`DATENAME`, `DATEPART`, `FORMAT`, `DATEDIFF`)
- **Microsoft Excel**: Storing cleaned data and query results, KPI cards, charts and the dashboard
- **Kaggle**: Source of the public dataset
- **GitHub**: Project documentation and version control

---

## ❓ Business Questions

These are the questions that our analysis answers

| # | Business Question | 
|---|---|
| 1 | Which payment methods drive the highest number of transactions and total quantities sold? 
| 2 | What are the top-rated categories driving customer satisfaction at each branch location?
| 3 | Which day of the week sees the highest transaction volume at each branch? 
| 4 | What is the total quantity of items sold per payment method?
| 5 | What is the spread of customer satisfaction (average, lowest and highest ratings) in each city and category? 
| 6 | How does total profit vary across different product categories?
| 7 | What is the dominant payment method driving checkout transactions across each branch? 
| 8 | How do sales vary across different times of the day (morning, afternoon, evening)? 
| 9 | Which branches experienced the steepest decline in revenue?
| 10 | Which branches and cities generate the highest gross revenue and average order value (AOV)? 
| 11 | How does average basket size (units per invoice) differ across categories? 
| 12 | How does average basket size differ across cities? 
| 13 | How does average basket size differ across payment methods?
| 14 | Are higher-margin categories actually driving higher total profit, or do high-volume/high-ticket categories win out? 
| 15 | How do monthly revenue and transaction counts trend across the dataset timeline? 
| 16 | Do customer preferences (popular categories, payment methods) shift between weekdays and weekends? 
| 17 | Which specific hours of the day see spikes in transactions or revenue?
| 18 | Which categories or branches have the widest gap between high and low ratings, or consistently below-average scores? 
| 19 | Does basket size (quantity) or ticket size (price × quantity) correlate with higher or lower customer ratings? 

---

## 🧹 Data Cleaning and Preparation

Cleaning was done in SQL Server. See [`sql/data_emploration_cleaning_transformation.sql`](https://github.com/devTech-codes/Walmart-Sales-Data-Analytics/blob/main/sql/data_emploration_cleaning_transformation.sql).

1. **Created the database** `walmart_sales_analytics` and imported the raw data into the table `Walmart_dataset`.
2. **Data checks:** row count, missing invoice IDs, zero or negative quantities, distinct payment methods, branches, cities and categories.
3. **Fixed data types:**
   - Removed `$` symbols and commas from `unit_price` and converted it to `float`.
   - Converted `date` to a proper `datetime` (the source mixed date formats; dates are parsed day-first).
   - Converted `profit_margin` to `float`.
   - Validated the conversion by checking that no rows failed.
4. **Removed duplicates:** found **51 exact duplicate rows** and removed them using `ROW_NUMBER()` (leaves 10,000 unique invoices).
5. **Removed incomplete rows:** deleted **31 rows** with missing `quantity` and `unit_price`.
6. **Created a new column** `amount = quantity × unit_price`.
7. **Standardized column names:** renamed `Branch` → `branch` and `City` → `city`.
8. **Rounded** `rating` to 2 decimal places.

**Result:** 10,051 raw rows → **9,969 clean rows**.

## 🔍 Exploratory Data Analysis

Before start answering the business questions, I explored the data with SQL to understand its structure:

| Aspect | What I found |
|---|---|
| Records | 9,969 transactions (after cleaning) |
| Branches / Cities | 100 branches in 98 cities |
| Categories | 6 (Fashion accessories and Home and lifestyle are by far the largest) |
| Payment methods | 3 (Credit card, Ewallet, Cash) |
| Quantity per invoice | 1 to 10 units |
| Ratings | 3 to 10 |
| Date range | Jan 2019 – Dec 2023 |

The exploration showed patterns in payments, categories, time of day, seasonality and ratings, which led to the business questions above. Analysis techniques used:

- Ranking the top result per group with window functions (best category, busiest day, top payment method per branch)
- Time-of-day grouping (morning, afternoon, evening) and hour-by-hour analysis
- Year-over-year comparison using CTEs (2022 vs 2023 revenue by branch)
- Monthly trend analysis and weekday vs weekend comparison
- Basket size (units per invoice) and ticket size (price × quantity) analysis
- Rating spread analysis (min, max, average) by category and city

---

## 📈 KPIs

Calculated in [`sql/KPIs.sql`](https://github.com/devTech-codes/Walmart-Sales-Data-Analytics/blob/main/sql/KPIs.sql):

| KPI | How it is calculated |
|---|---|
| Gross Revenue | Sum of `amount` |
| Gross Profit | Sum of `amount × profit_margin` |
| Profit Margin (weighted) | Gross Profit ÷ Gross Revenue |
| Average Order Value | Revenue ÷ distinct invoices |
| Transactions | Count of invoices |
| Average Rating | Average of `rating` |

---

## 💡 Key Findings and Insights

All figures come from the cleaned data.

**1. Payments: Credit card and Ewallet lead**
- Credit card: 4,256 transactions (43%), Ewallet: 3,881 (39%), Cash: 1,832 (18%).
- Ewallet is the top payment method in **75 of 100 branches**, credit card in 23 and cash in only 2.

**2. Two categories generate about 81% of revenue**
- Fashion accessories and Home and lifestyle each contribute about 40% of revenue and about $192K of profit each.
- The other four categories are small: Electronic accessories 6.5%, Food and beverages 4.4%, Sports and travel 4.3%, Health and beauty 3.9%.

**3. Volume, not margin, drives profit**
- Average margins are very similar across categories (about 38%–40%). Food and beverages and Health and beauty have the highest margins but rank 4th and 6th in total profit.
- Fashion accessories and Home and lifestyle rank 5th and 3rd on margin but 1st and 2nd on profit, because of high sales volume.

**4. Afternoons are the busiest, with a sharp jump at 3 PM**
- Afternoon (12–5 PM): 4,636 transactions, Evening: 3,246, Morning: 2,087.
- Transactions jump from about 400 per hour before 3 PM to about **1,190 at 3 PM**, and stay near 1,000 per hour until 8 PM, then drop sharply after 9 PM.
- 3 PM is also the highest-revenue hour (~$142K).

**5. Strong seasonality: November and December dominate**
- In 2022 and 2023, November–December each month had about **600+ transactions and about $59K–$66K revenue**, compared with about 60–80 transactions and $6K–$8K in January–July.
- August–October is a middle period (about 150–180 transactions per month).
- November and December together account for **about 56% of revenue in 2022–2023**.

**6. Revenue is spread across branches, but many are declining**
- The top branches by revenue are **WALM009 Plano ($25.7K)**, WALM074 Weslaco ($25.6K) and WALM003 San Antonio ($25.0K). The top 10 branches contribute only about 20% of total revenue.
- Highest average order value: **WALM017 McKinney ($182.73)**, but its total revenue is mid-level, so a high AOV does not mean top revenue.
- Total revenue grew from $217K (2022) to $232K (2023), yet **42 of 100 branches declined**. The steepest drops were WALM045 (−62.6%), WALM047 (−58.6%), WALM098 (−57.9%), WALM033 (−55.7%) and WALM081 (−50.7%).

**7. Basket size is very different by category**
- Overall average basket: 2.36 units per invoice.
- Health and beauty (5.62), Sports and travel (5.54) and Food and beverages (5.47) have the biggest baskets. The two largest categories, Fashion accessories and Home and lifestyle, have the smallest (2.13).
- By payment method: Cash 2.72, Ewallet 2.30, Credit card 2.25. By city: from 2.06 (Waco) to 3.09 (Bryan).

**8. No weekday vs weekend difference**
- Weekends account for 28.6% of transactions, which is exactly their share of the week (2 out of 7 days), so there is no clear weekend preference.
- The payment method mix is almost identical on weekdays and weekends (Ewallet 39% in both).
- No single day dominates at branch level; total transactions range from 1,322 (Monday) to 1,468 (Tuesday).

**9. Customer satisfaction is lowest in the biggest categories**
- Average rating is 5.83. Food and beverages (7.11), Health and beauty (7.00) and Sports and travel (6.92) are rated well above average.
- **Home and lifestyle (5.74) and Fashion accessories (5.78) are below average**, even though they generate most of the revenue.
- Every category has a wide rating spread (about 6–7 points between the lowest and highest rating).

**10. Larger baskets tend to have higher ratings**
- Invoices with 1–3 units average a rating of about 5.7–5.8, while invoices with 4–10 units average about 6.8–7.1.
- By ticket size: Low (<100) 5.76, Medium (100–300) 5.81, High (300–600) 7.05, Very High (>600) 6.72.
- This shows a pattern, not a cause.

---

## ✅ Business Recommendations

These suggestions are based only on the findings above.

- **Staff and stock for the 3 PM – 8 PM window.** Most transactions happen in this period, with a sharp rise at 3 PM.
- **Plan inventory and staffing for November–December.** These two months produce more than half of the 2022–2023 revenue. Lighter stock and staffing may be enough from January to July.
- **Investigate the declining branches.** 42 branches lost revenue in 2023; the 10 steepest declines (starting with WALM045, WALM047 and WALM098) should be reviewed for local causes.
- **Look into Fashion accessories and Home and lifestyle ratings.** They bring about 81% of revenue but have below-average ratings, so a small satisfaction improvement here could matter most.
- **Consider growing the small, high-rated categories.** Food and beverages, Health and beauty and Sports and travel have high ratings and large baskets, but only 4% of revenue each.
- **Focus on sales volume, not just margins.** Margins are similar across categories, so total profit follows sales volume.
- **Keep digital payments reliable.** Ewallet and credit card together account for 82% of transactions.

---

## 📊 Dashboard Preview

The Excel dashboard includes KPI cards (Gross Revenue, Gross Profit, Avg. Order Value, Transactions, Avg. Rating) and visuals:

** Visual ** 
1. Transactions and revenue by month 
2. Transactions by time of day 
3. Payment method split (transactions) 
4. Revenue and profit by category 
5. Average basket size by category 
6. Average basket size by city | 
7. Branches with steepest revenue decline  
8. Top branches by gross revenue and AOV 
9. Weekday vs weekend transactions by category 

![Walmart Sales Analytics Dashboard](https://github.com/devTech-codes/Walmart-Sales-Data-Analytics/blob/main/screenshots/Walmart%20Sales%20Analytics%20Dashboard.PNG)

📄 [View the dashboard as PDF](https://github.com/devTech-codes/Walmart-Sales-Data-Analytics/blob/main/dashboard/Walmart%20Sales%20Analytics%20Dashboard.pdf)


## 📁 Project Folder Structure

```
Walmart Sales Analytics/
│
├── data/
│   ├── raw/
│   │   └── Walmart Dataset.xlsx                      
│   └── cleaned/
│       └── Walmart.xlsx                             
│                                                    
│
├── sql/
│   ├── data_emploration_cleaning_transformation.sql  
│   ├── KPIs.sql                                      
│   └── Business Questions Query.sql                  
│
├── dashboard/
│   └── Walmart Sales Analytics Dashboard.pdf         
│
├── screenshots/
│   └── Walmart Sales Analytics Dashboard.PNG         
│
└── README.md
```


## ▶️ How to Run the Project

### SQL analysis

1. **Install** SQL Server and SQL Server Management Studio (SSMS). The queries use T-SQL syntax.
2. **Clone the repository**
   ```bash
   git clone [https://github.com/devTech>/<your-repo-name>.git](https://github.com/devTech-codes/Walmart-Sales-Data-Analytics.git)
   ```
3. **Create the database and import the data.** Run the first lines of `sql/data_emploration_cleaning_transformation.sql` to create `walmart_sales_analytics`. Then import `data/raw/Walmart Dataset.xlsx` into a table named `Walmart_dataset` using the SSMS *Import and Export Wizard*. Import `unit_price`, `date` and `profit_margin` as text, because the script converts them to proper data types.
4. **Run the scripts in this order:**
   1. `data_emploration_cleaning_transformation.sql`
   2. `KPIs.sql`
   3. `Business Questions Query.sql`

### Excel dashboard

1. Open `data/cleaned/Walmart.xlsx` in Microsoft Excel.
2. Go to the **dashboard** sheet to see the KPI cards and charts. The **cleaned_data**, **KPIs** and query result sheets feed the dashboard.
3. Or view the exported PDF in the `dashboard/` folder.


## 🏁 Conclusion

In this project I cleaned a retail transaction dataset in SQL Server (removing 51 duplicates and 31 incomplete rows, fixing data types and dates, and creating a revenue column), calculated 5 core KPIs, and answered 19 business questions that I formulated myself. I presented the key results in an Excel dashboard.

The main takeaways are that **Fashion accessories and Home and lifestyle drive about 81% of revenue and most profit** (but have below-average ratings), **3 PM–8 PM is the busiest period**, **November–December produce more than half of revenue**, and **42 of 100 branches saw revenue decline in 2023** even though total revenue grew.

**Skills demonstrated:** SQL (CTEs, window functions, date functions, aggregations), data cleaning and validation, KPI design, business question formulation, Excel dashboarding, and turning data into business insights.


## 🙋 About Me

**Ekta Ade**: Data Analyst  
📧 [ektaade407@gmail.com](mailto:ektaade407@gmail.com) | 💼 [LinkedIn](https://www.linkedin.com/in/ektaade27/) | 🐙 [GitHub](https://github.com/devTech-codes/)

⭐ If you found this project useful, feel free to star the repository!
