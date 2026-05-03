Create database retail;
use retail;



-- =========================
-- 1. CREATE TABLES (DDL)
-- =========================

-- Product Dimension
CREATE TABLE IF NOT EXISTS Product_Dim (
    ProductID INT PRIMARY KEY,
    ProductName VARCHAR(255),
    Category VARCHAR(100),
    SubCategory VARCHAR(100),
    Brand VARCHAR(100),
    CostPrice NUMERIC(12,2),
    SellingPrice NUMERIC(12,2)
);

-- Customer Dimension
CREATE TABLE IF NOT EXISTS Customer_Dim (
    CustomerID INT PRIMARY KEY,
    Name VARCHAR(255),
    Gender VARCHAR(10),
    City VARCHAR(100),
    State VARCHAR(50),
    Age INT,
    JoinDate DATE,
    LoyaltyTier VARCHAR(50)
);

-- Store Dimension
CREATE TABLE IF NOT EXISTS Store_Dim (
    StoreID INT PRIMARY KEY,
    StoreName VARCHAR(255),
    City VARCHAR(100),
    Region VARCHAR(50),
    Manager VARCHAR(100)
);

-- Calendar Dimension
CREATE TABLE IF NOT EXISTS Calendar_Dim (
    Date DATE PRIMARY KEY,
    Month INT,
    Quarter INT,
    Year INT,
    FiscalMonth INT,
    FiscalYear INT
);

-- Sales Fact
CREATE TABLE IF NOT EXISTS Sales_Fact (
    SaleID INT PRIMARY KEY,
    Date DATE,
    ProductID INT,
    StoreID INT,
    CustomerID INT,
    Quantity INT,
    Discount NUMERIC(12,2),
    -- Revenue can be a persisted computed column in some DBs; calculated in views/measures generally
    FOREIGN KEY (ProductID) REFERENCES Product_Dim(ProductID),
    FOREIGN KEY (StoreID) REFERENCES Store_Dim(StoreID),
    FOREIGN KEY (CustomerID) REFERENCES Customer_Dim(CustomerID)
);

-- Inventory Fact
CREATE TABLE IF NOT EXISTS Inventory_Fact (
    InventoryID VARCHAR(100) PRIMARY KEY,
    Date DATE,
    ProductID INT,
    StoreID INT,
    OpeningStock INT,
    PurchaseQty INT,
    SalesQty INT,
    ClosingStock INT,
    FOREIGN KEY (ProductID) REFERENCES Product_Dim(ProductID),
    FOREIGN KEY (StoreID) REFERENCES Store_Dim(StoreID)
);

select * from store_dim;
select * from calendar_dim;
select * from customer_dim;
select * from fact_sales;
select * from inventory_fact;

select ProductID,ProductName, UPPER(trim(category)) as CleanCategory,
Brand, CostPrice, SellingPrice from product_dim;

Select  SaleID, ProductID, CustomerID, StoreID, cast(date as DATE) as SalesDate,
Quantity , Discount from Sales_fact;
select * from Sales_fact;
Select  SaleID, ProductID, CustomerID, StoreID, cast(date as DATE) as SalesDate,
Quantity , Discount from Sales_fact;
SELECT 
    SaleID, ProductID, CustomerID, StoreID,
    STR_TO_DATE(date, '%d-%m-%Y') AS SalesDate,
    Quantity, Discount
FROM Sales_fact;

select CustomerID , Name, Gender, City, State, Age, cast(joindate as Date) as joindate, LoyaltyTier 
from Customer_dim;

select CustomerID , initcap(trim(Name)) as CustomerName, Gender, City, State, Age, cast(joindate as Date) as joindate, LoyaltyTier 
from Customer_dim;

select InventoryID, Date, ProductID, StoreID, OpeningStock, PurchaseQty SalesQty,
coalesce(ClosingStock,0) as ClosingStock from Inventory_fact;

select CustomerID , Name, Gender, City, State, Age, cast(joindate as Date) as joindate, 
coalesce(LoyaltyTier,'Silver') as LoyaltyTier
from Customer_dim;

SELECT 
    s.SaleID,
    s.Date,
    s.Quantity,
    p.ProductName,
    p.Category,
    c.Name,
    c.City,
    st.Region,
    st.StoreName
FROM sales_fact AS s
JOIN product_dim AS p 
    ON s.productid = p.productid
JOIN customer_dim AS c 
    ON s.customerid = c.customerid
JOIN store_dim AS st 
    ON s.storeid = st.storeid;
    
  SELECT
    date,
    YEAR(date) AS Year,
    MONTH(date) AS Month,
    MONTHNAME(date) AS MonthName,
    DAY(date) AS Day,
    QUARTER(date) AS Quarter,
    WEEKOFYEAR(date) AS WeekOfYear,
    DATE_FORMAT(date, '%m-%Y') AS YearMonth
FROM Calendar_dim;

SELECT 
    date, 
    productid, 
    storeid, 
    SUM(quantity) AS TotalQty
FROM sales_fact
GROUP BY 
    date, 
    productid, 
    storeid
    order by Totalqty desc;
    
    SELECT 
    s.date, 
    p.productid, 
    p.productname, 
    s.storeid, 
    SUM(s.quantity) AS TotalQty
FROM sales_fact s
JOIN product_dim p 
    ON s.productid = p.productid
GROUP BY 
    s.date, 
    p.productid, 
    p.productname, 
    s.storeid
ORDER BY 
    TotalQty DESC;
    
   SELECT 
    YEAR(STR_TO_DATE(date, '%Y-%m-%d')) AS Year,
    MONTH(STR_TO_DATE(date, '%Y-%m-%d')) AS Month,
    productid,
    storeid,
    SUM(quantity) AS TotalQty
FROM sales_fact
WHERE date IS NOT NULL
GROUP BY 
    YEAR(STR_TO_DATE(date, '%Y-%m-%d')),
    MONTH(STR_TO_DATE(date, '%Y-%m-%d')),
    productid,
    storeid;
    
    SELECT 
    p.productid,
    p.productname,
    ROUND(SUM(p.sellingPrice) / SUM(s.quantity), 0) AS ASP
FROM sales_fact s
JOIN product_dim p 
    ON s.productid = p.productid
GROUP BY 
    p.productid,
    p.productname
    order by ASP desc;
    
    SELECT 
    p.category, 
    SUM(p.sellingprice) AS CategorySales,
    (SUM(p.sellingprice) * 100.0 / 
        (SELECT SUM(totalamount) FROM sales_fact)
    ) AS contribution_pct
FROM sales_fact s
JOIN product_dim p 
    ON s.productid = p.productid
GROUP BY 
    p.category;
    
    SELECT 
    customerid, 
    COUNT(*) AS PurchaseCount
FROM sales_fact
GROUP BY 
    customerid
HAVING 
    COUNT(*) > 1;
    
    INSERT INTO sales_fact
SELECT *
FROM sales_fact
WHERE date > (
    SELECT MAX(date) 
    FROM sales_fact
);

SELECT 
    p.productid, 
    p.productname, 
    s.date, 
    COALESCE(p.sellingprice, s.discount) AS EffectivePrice
FROM sales_fact s
JOIN product_dim p 
    ON s.productid = p.productid
WHERE 
    s.date BETWEEN '2024-06-09' AND '2024-06-24';
    
    SELECT 
    saleid, 
    COUNT(*) 
FROM sales_fact
GROUP BY 
    saleid
HAVING 
    COUNT(*) > 1;
    
  SELECT 
    s.productid
FROM sales_fact s
LEFT JOIN product_dim p 
    ON s.productid = p.productid
WHERE 
    p.productid IS NULL;
    
    
   CREATE TABLE fact_sales AS
SELECT 
    s.SaleId, 
    s.date AS SalesDate, 
    s.ProductID,
    p.Category, 
    p.Brand, 
    st.StoreID, 
    st.region AS StoreRegion,
    s.CustomerID, 
    s.Quantity, 
    p.SellingPrice AS TotalAmount
FROM sales_fact s
JOIN product_dim p 
    ON s.productid = p.productid
JOIN customer_dim c 
    ON s.customerid = c.customerid
JOIN store_dim st 
    ON s.storeid = st.storeid;
    
    
    select * from fact_sales;