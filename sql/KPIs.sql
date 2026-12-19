use walmart_sales_analytics;

select * from Walmart_dataset;

-- First KPI Total Branch 
select count(distinct branch) as total_branch from Walmart_dataset;

-- Second KPI Gross Revenue
select sum(amount) as Gross_Revenue from Walmart_dataset;


-- Third KPI: Total Profit & Weighted Average Profit Margin
SELECT 
    ROUND(SUM(amount * profit_margin), 2) AS Total_Profit,
    ROUND((SUM(amount * profit_margin) / NULLIF(SUM(amount), 0)) * 100, 2) AS Avg_Profit_Margin_Pct
FROM Walmart_dataset;


-- Fourth KPI: Average Rating
SELECT 
    ROUND(AVG(rating), 2) AS Avg_Rating
FROM Walmart_dataset;

SELECT
    ROUND(SUM(unit_price * quantity)
          / COUNT(DISTINCT invoice_id), 2) AS avg_order_value
FROM Walmart_dataset;