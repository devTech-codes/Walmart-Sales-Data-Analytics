use walmart_sales_analytics;

select * from Walmart_dataset;


-- Business Question 1
-- Which payment methods drive the highest number of transactions and total quantities sold?
-- Find different payment method and number of transactions, number of quantity sold
select 
    payment_method, 
    count(invoice_id) as no_transaction, 
    sum(quantity) as total_quantity
from Walmart_dataset 
group by payment_method;


-- Business Question 2
-- What are the top-rated categories driving customer satisfaction at each branch location?
-- Identify the highest-rated category in each branch, displaying the branch, category
select branch,category,highest_rating from 
( select 
    branch, 
    category, 
    round(avg(rating),2) as highest_rating, 
    rank() over(partition by branch order by avg(rating) desc) as rnk 
from Walmart_dataset 
group by category, branch ) as t
where rnk=1;


-- Business Question 3
-- Which day of the week sees the highest transaction volume at each branch?
-- Identify the busiest day for each branch based on the number of transactions
SELECT branch,day_name,no_transactions from 
(
SELECT 
    branch,
    DATENAME(WEEKDAY, CONVERT(DATE, [date], 3)) AS day_name,
    COUNT(*) AS no_transactions,
    rank() over(partition by branch order by count(*) DESC) as rnk
FROM Walmart_dataset
GROUP BY 
    branch, 
    DATENAME(WEEKDAY, CONVERT(DATE, [date], 3))
) as t
where rnk=1;




-- Business Question 4
-- Calculate the total quantity of items sold per payment method. List payment_method as total_quantity.
select 
    payment_method, 
    sum(quantity) as total_quantity
from Walmart_dataset 
group by payment_method;
 



-- Business Question 5
-- What is the spread of customer satisfaction (average, lowest, and highest product ratings) in each city and category?
-- Determine the average, minimum and maximum rating of products for each city
select 
     city,
     category, 
     avg(rating) as avg_rating, 
     min(rating) as min_rating, 
     max(rating) as max_rating 
from Walmart_dataset group by city,category;




-- Business Question 6
-- How does total profit vary across different product categories?
-- Calculate the total profit for each category by considering total profit as unit_price*quantity*profit_margin
SELECT 
    category,
    Round(sum(amount),2) as total_revenue,
    Round(SUM(amount * profit_margin),2) AS total_profit
FROM Walmart_dataset
GROUP BY category
order by total_profit desc;


-- Business Question 7
-- What is the dominant payment method driving checkout transactions across each branch?
-- Display the most common payment method for each branch
with result as (
select 
   branch, 
   payment_method, 
   count(*) as total_transaction, 
   rank() over(partition by branch order by count(*) desc) as rnk
   from Walmart_dataset
   group by payment_method, branch
)
select branch, payment_method, total_transaction from result where rnk=1;


-- Business Question 8
-- How do sales vary across different times of the day (morning, afternoon, and evening)?
-- Categorize sales  into 3 group morning, afternoon, and Evening
SELECT
    CASE
        WHEN DATEPART(HOUR, time) < 12 THEN 'Morning'
        WHEN DATEPART(HOUR, time) BETWEEN 12 AND 17 THEN 'Afternoon'
        ELSE 'Evening'
    END AS day_time,
    COUNT(*) AS txn_count
FROM Walmart_dataset
GROUP BY
    CASE
        WHEN DATEPART(HOUR, time) < 12 THEN 'Morning'
        WHEN DATEPART(HOUR, time) BETWEEN 12 AND 17 THEN 'Afternoon'
        ELSE 'Evening'
    END
    order by txn_count desc;



-- Business Question 9
-- Which branches experienced the steepest decline in revenue?
-- Identify five Branch with highest decrease Ratio.

--- Revenue Decrease Ration=Current Revenue -  Previous Revenue*100
with revenue_2022 as (
SELECT 
    branch,
    sum(amount) as revenue
FROM Walmart_dataset
where YEAR(date) =2022
group by branch
),

revenue_2023 as (
SELECT 
    branch,
    sum(amount) as revenue
FROM Walmart_dataset
where YEAR(date) =2023
group by branch
)

SELECT
top (10)
    r22.branch,
    r22.revenue AS last_year_revenue,
    r23.revenue AS curr_year_revenue,
    ROUND(((r22.revenue - r23.revenue) * 100.0) / NULLIF(r22.revenue, 0), 2) AS rev_decrease_pct
FROM revenue_2022 r22
JOIN revenue_2023 r23
    ON r22.branch = r23.branch
WHERE r22.revenue > r23.revenue
ORDER BY rev_decrease_pct DESC;


-- Business Question 10
-- Which branches and cities generate the highest gross revenue and average order value (AOV)?
SELECT 
    Branch,
    City,
    COUNT(DISTINCT invoice_id) AS total_orders,
    ROUND(SUM(unit_price * quantity), 2) AS gross_revenue,
    ROUND(SUM(unit_price * quantity) / COUNT(DISTINCT invoice_id), 2) AS avg_order_value
FROM dbo.Walmart_dataset
GROUP BY Branch, City
ORDER BY gross_revenue DESC;



-- Business Question 11
-- How does average basket size (units per invoice) differ across categories?
SELECT 
    category,
    COUNT(DISTINCT invoice_id) AS total_invoices,
    SUM(quantity) AS total_units,
    ROUND(CAST(SUM(quantity) AS FLOAT) / COUNT(DISTINCT invoice_id), 2) AS avg_basket_size
FROM dbo.Walmart_dataset
GROUP BY category
ORDER BY avg_basket_size DESC;




-- Business Question 12
-- How does average basket size (units per invoice) differ across cities?
SELECT 
    City,
    COUNT(DISTINCT invoice_id) AS total_invoices,
    SUM(quantity) AS total_units,
    ROUND(CAST(SUM(quantity) AS FLOAT) / COUNT(DISTINCT invoice_id), 2) AS avg_basket_size
FROM dbo.Walmart_dataset
GROUP BY City
ORDER BY avg_basket_size DESC;



-- Business Question 13
-- How does average basket size (units per invoice) differ across Payment Methods?
SELECT 
    payment_method,
    COUNT(DISTINCT invoice_id) AS total_invoices,
    SUM(quantity) AS total_units,
    ROUND(CAST(SUM(quantity) AS FLOAT) / COUNT(DISTINCT invoice_id), 2) AS avg_basket_size
FROM dbo.Walmart_dataset
GROUP BY payment_method
ORDER BY avg_basket_size DESC;



-- Business Question 14
-- Are higher-margin categories (profit_margin) actually driving higher total profit, or do high-volume/high-ticket categories (unit_price * quantity) win out?
WITH CategoryMetrics AS (
    SELECT 
        category,
        SUM(quantity) AS total_units,
        ROUND(AVG(CAST(profit_margin AS FLOAT)), 4) AS avg_profit_margin,
        ROUND(SUM(CAST(unit_price AS FLOAT) * quantity), 2) AS gross_revenue,
        ROUND(SUM(CAST(unit_price AS FLOAT) * quantity * CAST(profit_margin AS FLOAT)), 2) AS total_profit
    FROM dbo.Walmart_dataset
    GROUP BY category
)
SELECT 
    category,
    total_units,
    gross_revenue,
    avg_profit_margin,
    total_profit,
    RANK() OVER (ORDER BY avg_profit_margin DESC) AS margin_rank,
    RANK() OVER (ORDER BY total_profit DESC) AS profit_rank
FROM CategoryMetrics
ORDER BY total_profit DESC;


-- Business Question 15
-- How do monthly revenue and transaction counts trend across the dataset timeline?
SELECT 
    FORMAT(date, 'yyyy-MM') AS year_month,
    COUNT(DISTINCT invoice_id) AS total_transactions,
    ROUND(SUM(CAST(unit_price AS FLOAT) * quantity), 2) AS total_revenue
FROM dbo.Walmart_dataset
GROUP BY FORMAT(date, 'yyyy-MM')
having FORMAT(date, 'yyyy-MM')>'2021-12'
ORDER BY year_month;



-- Business Question 16
-- Do customer preferences—such as popular categories or payment methods—shift between weekdays and weekends?
WITH DayTypeData AS (
    SELECT
        category,
        invoice_id,
        CASE
            WHEN ((DATEDIFF(DAY, '19000101', CAST([date] AS DATE)) % 7 + 7) % 7) IN (5, 6)
                THEN 'Weekend'
            ELSE 'Weekday'
        END AS day_type
    FROM dbo.Walmart_dataset
    WHERE [date] IS NOT NULL
)
SELECT
    category,
    COUNT(DISTINCT CASE WHEN day_type = 'Weekday' THEN invoice_id END) AS weekday_transactions,
    COUNT(DISTINCT CASE WHEN day_type = 'Weekend' THEN invoice_id END) AS weekend_transactions,
    COUNT(DISTINCT invoice_id) AS total_transactions
FROM DayTypeData
GROUP BY category
ORDER BY total_transactions DESC;



-- Business Question 17
-- Which specific hours of the day see spikes in transactions or revenue within the morning, afternoon, and evening windows?
SELECT 
    DATEPART(HOUR, time) AS sale_hour,
    CASE 
        WHEN DATEPART(HOUR, time) < 12 THEN 'Morning'
        WHEN DATEPART(HOUR, time) BETWEEN 12 AND 17 THEN 'Afternoon'
        ELSE 'Evening'
    END AS shift_window,
    COUNT(DISTINCT invoice_id) AS total_transactions,
    ROUND(SUM(CAST(unit_price AS FLOAT) * quantity), 2) AS hourly_revenue
FROM dbo.Walmart_dataset
GROUP BY 
    DATEPART(HOUR, time),
    CASE 
        WHEN DATEPART(HOUR, time) < 12 THEN 'Morning'
        WHEN DATEPART(HOUR, time) BETWEEN 12 AND 17 THEN 'Afternoon'
        ELSE 'Evening'
    END
ORDER BY sale_hour;




-- Business Question 18
-- Which categories or branches have the widest gap between high and low ratings, or consistently below-average scores?
WITH OverallAvg AS (
    SELECT AVG(CAST(rating AS FLOAT)) AS global_avg_rating
    FROM dbo.Walmart_dataset
)
SELECT 
    category,
    ROUND(MIN(CAST(rating AS FLOAT)), 2) AS min_rating,
    ROUND(MAX(CAST(rating AS FLOAT)), 2) AS max_rating,
    ROUND(MAX(CAST(rating AS FLOAT)) - MIN(CAST(rating AS FLOAT)), 2) AS rating_gap,
    ROUND(AVG(CAST(rating AS FLOAT)), 2) AS avg_rating,
    CASE 
        WHEN AVG(CAST(rating AS FLOAT)) < (SELECT global_avg_rating FROM OverallAvg) 
        THEN 'Below Average' 
        ELSE 'At/Above Average' 
    END AS performance_flag
FROM dbo.Walmart_dataset
GROUP BY category
ORDER BY rating_gap DESC, avg_rating ASC;


-- Business Question 19
-- Does basket size (quantity) or ticket size (unit_price * quantity) correlate with higher or lower customer ratings?

-- Basket size (quantity) vs Rating
SELECT 
    quantity AS basket_size,
    COUNT(DISTINCT invoice_id) AS total_invoices,
    ROUND(AVG(CAST(rating AS FLOAT)), 2) AS avg_rating
FROM dbo.Walmart_dataset
GROUP BY quantity
ORDER BY quantity;



-- Ticket size buckets vs Rating
WITH TicketBuckets AS (
    SELECT 
        rating,
        (CAST(unit_price AS FLOAT) * quantity) AS ticket_size,
        CASE 
            WHEN (CAST(unit_price AS FLOAT) * quantity) < 100 THEN 'Low (<100)'
            WHEN (CAST(unit_price AS FLOAT) * quantity) BETWEEN 100 AND 300 THEN 'Medium (100-300)'
            WHEN (CAST(unit_price AS FLOAT) * quantity) BETWEEN 300.01 AND 600 THEN 'High (300-600)'
            ELSE 'Very High (>600)'
        END AS ticket_tier
    FROM dbo.Walmart_dataset
)
SELECT 
    ticket_tier,
    COUNT(*) AS total_invoices,
    ROUND(AVG(CAST(rating AS FLOAT)), 2) AS avg_rating
FROM TicketBuckets
GROUP BY ticket_tier
ORDER BY avg_rating DESC;