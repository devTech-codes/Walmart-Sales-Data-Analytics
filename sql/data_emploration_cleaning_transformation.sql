-- create database 
CREATE DATABASE walmart_sales_analytics;

-- use dataset
use walmart_sales_analytics

-- check 1 - data after importing in walmart_sales_analytics database
select count(*) as total_rows from Walmart_dataset;

SELECT TOP (10) *
FROM dbo.Walmart_dataset;

-- Check 2 - missing invoice_id 
select count(*) as missing_invoice_id 
from Walmart_dataset where invoice_id is null;

-- Check 3 - Negate or Zero Quantity 
select count(*) as negative_Qty
from Walmart_dataset where quantity <=0;

-- Check 4 - Check distinct payment menthods
select distinct payment_method from Walmart_dataset;

-- Check 5 - Check distinct invoice_id 
select count(distinct invoice_id) from Walmart_dataset; 

-- Check 6 - Check distinct Branch 
select count(distinct branch) from Walmart_dataset;

-- Check 7 - Check distinct city
select distinct city from Walmart_dataset;

-- Check 8 - Check distinct category
select distinct category from Walmart_dataset;

-- check datatype of columns of dataset
SELECT
    COLUMN_NAME,
    DATA_TYPE,
    CHARACTER_MAXIMUM_LENGTH,
    NUMERIC_PRECISION,
    NUMERIC_SCALE,
    IS_NULLABLE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = 'dbo'
  AND TABLE_NAME = 'Walmart_dataset'
ORDER BY ORDINAL_POSITION;


-- clean datatype of unit_price, date, and profit_margin column
SELECT TOP 20
    unit_price AS raw_unit_price,
    TRY_CONVERT(float, REPLACE(REPLACE(LTRIM(RTRIM(unit_price)), '$', ''), ',', '')) AS clean_unit_price,
    date AS raw_date,
    TRY_CONVERT(datetime, LTRIM(RTRIM(date)), 3) AS clean_date,
    profit_margin AS raw_profit_margin,
    TRY_CONVERT(float, LTRIM(RTRIM(profit_margin))) AS clean_profit_margin
FROM dbo.Walmart_dataset;


-- Check if any rows fail conversion
SELECT COUNT(*) AS failed_rows
FROM dbo.Walmart_dataset
WHERE (unit_price IS NOT NULL AND TRY_CONVERT(float, REPLACE(REPLACE(LTRIM(RTRIM(unit_price)), '$', ''), ',', '')) IS NULL)
   OR (date IS NOT NULL AND TRY_CONVERT(datetime, LTRIM(RTRIM(date)), 3) IS NULL)
   OR (profit_margin IS NOT NULL AND TRY_CONVERT(float, LTRIM(RTRIM(profit_margin))) IS NULL);



-- 1. Clean unit_price and date strings so that ALTER COLUMN succeeds
UPDATE dbo.Walmart_dataset
SET
    unit_price = CASE
        WHEN unit_price IS NULL OR LTRIM(RTRIM(unit_price)) = '' THEN NULL
        ELSE REPLACE(REPLACE(LTRIM(RTRIM(unit_price)), '$', ''), ',', '')
    END,
    date = CASE
        WHEN date IS NULL OR LTRIM(RTRIM(date)) = '' THEN NULL
        ELSE CONVERT(varchar(30), TRY_CONVERT(datetime, LTRIM(RTRIM(date)), 3), 120)
    END;


-- 2. Change column data types
ALTER TABLE dbo.Walmart_dataset
ALTER COLUMN unit_price float NULL;

ALTER TABLE dbo.Walmart_dataset
ALTER COLUMN profit_margin float NULL;

ALTER TABLE dbo.Walmart_dataset
ALTER COLUMN date datetime NULL;



-- check datatype of columns after alter 
SELECT
    COLUMN_NAME,
    DATA_TYPE,
    NUMERIC_PRECISION,
    IS_NULLABLE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = 'dbo'
  AND TABLE_NAME = 'Walmart_dataset'
  AND COLUMN_NAME IN ('unit_price', 'profit_margin', 'date');



-- confirm the conversion worked cleanly
select count(*) as total_rows from Walmart_dataset;
select count(*) as failed_dates from Walmart_dataset where date is null;
select count(*) as failed_unitp from Walmart_dataset where unit_price is null;
select count(*) as failed_profit_margin from Walmart_dataset where profit_margin is null;



-- Check 1 - missing invoice_id 
select count(*) as missing_invoice_id 
from Walmart_dataset where invoice_id is null;

-- Check 2 - Negate or Zero Quantity 
select count(*) as negative_Qty
from Walmart_dataset where quantity <=0;


-- Check exact duplicate rows
select invoice_id, Branch, City, category, unit_price, quantity, date, time, payment_method, rating, profit_margin, count(*) as total_duplicates 
from Walmart_dataset 
group by invoice_id, Branch, City, category, unit_price, quantity, date, time, payment_method, rating, profit_margin 
having count(*)>1;


-- remove all the duplicate rows
WITH Deduped AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY
                invoice_id,
                Branch,
                City,
                category,
                unit_price,
                quantity,
                date,
                time,
                payment_method,
                rating,
                profit_margin
            ORDER BY (SELECT NULL)
        ) AS RowNum
    FROM dbo.Walmart_dataset
)
DELETE FROM Deduped
WHERE RowNum > 1;



-- remove rows that have null values for quantity and unit_price
delete from Walmart_dataset where quantity is null;

-- add column amount 
ALTER TABLE dbo.Walmart_dataset
ADD amount float NULL;


UPDATE dbo.Walmart_dataset
SET amount = quantity * unit_price;



-- change the name of Branch and City column 
EXEC sp_rename 'dbo.Walmart_dataset.Branch', 'branch', 'COLUMN';
EXEC sp_rename 'dbo.Walmart_dataset.City', 'city', 'COLUMN';


-- round rating to 2 decimal places
UPDATE dbo.Walmart_dataset
SET rating = ROUND(rating, 2);


select * from Walmart_dataset;



