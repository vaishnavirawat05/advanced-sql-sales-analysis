
-- =========================================
-- 1. VIEW SAMPLE DATA
-- =========================================

SELECT *
FROM "superstore-raw"
LIMIT 10;


-- =========================================
-- 2. CREATE CUSTOMERS TABLE
-- =========================================

CREATE TABLE customers AS
SELECT DISTINCT
    "Customer ID",
    "Customer Name",
    Segment,
    Region
FROM "superstore-raw";


-- =========================================
-- 3. CREATE PRODUCTS TABLE
-- =========================================

CREATE TABLE products AS
SELECT DISTINCT
    "Product ID",
    "Product Name",
    Category,
    "Sub-Category"
FROM "superstore-raw";


-- =========================================
-- 4. CREATE ORDERS TABLE
-- =========================================

CREATE TABLE orders AS
SELECT DISTINCT
    "Order ID",
    "Order Date",
    Sales,
    Quantity,
    Profit,
    Discount,
    "Customer ID",
    "Product ID"
FROM "superstore-raw";


-- =========================================
-- 5. VERIFY CUSTOMERS TABLE
-- =========================================

SELECT *
FROM customers
LIMIT 5;


-- =========================================
-- 6. VERIFY PRODUCTS TABLE
-- =========================================

SELECT *
FROM products
LIMIT 5;


-- =========================================
-- 7. VERIFY ORDERS TABLE
-- =========================================

SELECT *
FROM orders
LIMIT 5;


-- =========================================
-- 8. SUBQUERY:
-- ORDERS ABOVE AVERAGE SALES
-- =========================================

SELECT *
FROM orders
WHERE Sales > (
    SELECT AVG(Sales)
    FROM orders
);


-- =========================================
-- 9. HIGHEST ORDER VALUE
-- PER CUSTOMER
-- =========================================

SELECT
    "Customer ID",
    MAX(Sales) AS Highest_Sales
FROM orders
GROUP BY "Customer ID";


-- =========================================
-- 10. CTE:
-- TOTAL SALES PER CUSTOMER
-- =========================================

WITH customer_sales AS (

    SELECT
        "Customer ID",
        SUM(Sales) AS Total_Sales

    FROM orders

    GROUP BY "Customer ID"
)

SELECT *
FROM customer_sales
ORDER BY Total_Sales DESC;


-- =========================================
-- 11. CUSTOMERS WITH
-- ABOVE AVERAGE SALES
-- =========================================

WITH customer_sales AS (

    SELECT
        "Customer ID",
        SUM(Sales) AS Total_Sales

    FROM orders

    GROUP BY "Customer ID"
)

SELECT *
FROM customer_sales

WHERE Total_Sales > (

    SELECT AVG(Total_Sales)
    FROM customer_sales
);


-- =========================================
-- 12. WINDOW FUNCTION:
-- CUSTOMER RANKING
-- =========================================

WITH customer_sales AS (

    SELECT
        "Customer ID",
        SUM(Sales) AS Total_Sales

    FROM orders

    GROUP BY "Customer ID"
)

SELECT
    "Customer ID",
    Total_Sales,

    RANK() OVER (
        ORDER BY Total_Sales DESC
    ) AS Sales_Rank

FROM customer_sales;


-- =========================================
-- 13. ROW_NUMBER +
-- PARTITION BY
-- =========================================

SELECT
    "Customer ID",
    "Order ID",
    Sales,

    ROW_NUMBER() OVER (

        PARTITION BY "Customer ID"
        ORDER BY Sales DESC

    ) AS Row_Num

FROM orders;


-- =========================================
-- 14. TOP 3 CUSTOMERS
-- =========================================

WITH customer_sales AS (

    SELECT
        "Customer ID",
        SUM(Sales) AS Total_Sales

    FROM orders

    GROUP BY "Customer ID"
)

SELECT *
FROM (

    SELECT
        "Customer ID",
        Total_Sales,

        RANK() OVER (
            ORDER BY Total_Sales DESC
        ) AS Customer_Rank

    FROM customer_sales
)

WHERE Customer_Rank <= 3;


-- =========================================
-- 15. FINAL COMBINED QUERY
-- JOIN + CTE + WINDOW FUNCTION
-- =========================================

WITH customer_total_sales AS (

    SELECT
        c."Customer ID",
        c."Customer Name",

        SUM(o.Sales) AS Total_Sales

    FROM customers c

    JOIN orders o
        ON c."Customer ID" = o."Customer ID"

    GROUP BY
        c."Customer ID",
        c."Customer Name"
)

SELECT
    "Customer Name",
    Total_Sales,

    RANK() OVER (
        ORDER BY Total_Sales DESC
    ) AS Customer_Rank

FROM customer_total_sales;


-- =========================================
-- 16. TOP 5 CUSTOMERS
-- =========================================

SELECT
    "Customer Name",
    SUM(Sales) AS Total_Sales

FROM "superstore-raw"

GROUP BY "Customer Name"

ORDER BY Total_Sales DESC

LIMIT 5;


-- =========================================
-- 17. BOTTOM 5 CUSTOMERS
-- =========================================

SELECT
    "Customer Name",
    SUM(Sales) AS Total_Sales

FROM "superstore-raw"

GROUP BY "Customer Name"

ORDER BY Total_Sales ASC

LIMIT 5;


-- =========================================
-- 18. CUSTOMERS WITH
-- ONLY ONE ORDER
-- =========================================

SELECT
    "Customer Name",
    COUNT("Order ID") AS Total_Orders

FROM "superstore-raw"

GROUP BY "Customer Name"

HAVING COUNT("Order ID") = 1;


-- =========================================
-- 19. CUSTOMERS WITH
-- ABOVE AVERAGE SALES
-- =========================================

WITH customer_sales AS (

    SELECT
        "Customer Name",
        SUM(Sales) AS Total_Sales

    FROM "superstore-raw"

    GROUP BY "Customer Name"
)

SELECT *
FROM customer_sales

WHERE Total_Sales > (

    SELECT AVG(Total_Sales)
    FROM customer_sales
);


-- =========================================
-- 20. HIGHEST ORDER VALUE
-- PER CUSTOMER
-- =========================================

SELECT
    "Customer Name",
    MAX(Sales) AS Highest_Order_Value

FROM "superstore-raw"

GROUP BY "Customer Name";