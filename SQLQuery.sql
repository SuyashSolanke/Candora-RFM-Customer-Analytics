CREATE DATABASE candy_sales_db;
USE candy_sales_db;

SELECT * FROM dbo.dim_factories;
SELECT * FROM dbo.dim_products;
SELECT * FROM dbo.fact_sales;
-- The Fact table already has dimension tables connections established, 
-- so we will directly apply operations on Fact Table

-- We will check for null Records
SELECT * FROM dbo.fact_sales
WHERE Order_ID IS NULL;

SELECT * FROM dbo.fact_sales
WHERE Order_Date IS NULL;

SELECT * FROM dbo.fact_sales
WHERE Customer_ID IS NULL;

SELECT * FROM dbo.fact_sales
WHERE Product_ID IS NULL;
-- No Null Values found

SELECT DISTINCT Country_Region FROM dbo.fact_sales;
-- We will Select necessary columns & store them into another table
SELECT 
    Order_ID AS order_id,
    COALESCE(
        TRY_CONVERT(DATETIME2, Order_Date, 105),
        TRY_CONVERT(DATETIME2, Order_Date, 120)
    ) AS order_date,
    Customer_ID AS customer_id,
    Country_Region AS country,
    City AS city,
    State_Province AS state,
    Division AS division,
    Region AS region,
    Product_ID AS product_id,
    Product_Name AS product_name,
    Sales AS sales,
    Units AS units,
    Gross_Profit AS gross_profit,
    Cost AS cost
INTO dbo.candy_sales
FROM dbo.fact_sales;

SELECT * FROM candy_sales;