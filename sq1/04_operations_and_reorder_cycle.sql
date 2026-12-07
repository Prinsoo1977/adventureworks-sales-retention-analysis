/*
    Project: AdventureWorks Sales & Customer Retention Analysis
    File: 04_operations_and_reorder_cycle.sql
    Description: Operations shipping performance, product margin audit, and B2C customer reorder cycle analysis.
*/

USE AdventureWorks2019;
GO

-- ============================================================================
-- 1. Shipping Delays & Fulfillment Performance by Territory (2013)
-- ============================================================================
SELECT 
    st.Name AS TerritoryName,
    COUNT(soh.SalesOrderID) AS TotalOrderCount,
    CAST(AVG(DATEDIFF(DAY, soh.OrderDate, soh.ShipDate) * 1.0) AS DECIMAL(18, 2)) AS AvgShippingDays,
    MAX(DATEDIFF(DAY, soh.OrderDate, soh.ShipDate)) AS MaxShippingDays
FROM Sales.SalesOrderHeader AS soh
INNER JOIN Sales.SalesTerritory AS st
    ON soh.TerritoryID = st.TerritoryID
WHERE YEAR(soh.OrderDate) = 2013
GROUP BY st.Name
ORDER BY AvgShippingDays DESC;
GO

-- ============================================================================
-- 2. Product Margin Audit & NULL Handling (Top 10 Highest-Margin SKUs)
-- ============================================================================
SELECT TOP 10
    Name AS ProductName,
    COALESCE(Color, 'No Color') AS Color,
    StandardCost,
    ListPrice,
    CAST((ListPrice - StandardCost) / ListPrice * 100 AS DECIMAL(18, 2)) AS ProfitMarginPct
FROM Production.Product
WHERE ListPrice > 0 
  AND StandardCost > 0
ORDER BY ProfitMarginPct DESC;
GO

-- ============================================================================
-- 3. Customer Time Between Repeat Orders (B2C Reorder Cycle Analysis)
-- ============================================================================
WITH ConsecutiveOrders AS (
    SELECT 
        soh.CustomerID,
        soh.OrderDate,
        LAG(soh.OrderDate, 1) OVER (
            PARTITION BY soh.CustomerID 
            ORDER BY soh.OrderDate ASC
        ) AS PreviousOrderDate
    FROM Sales.SalesOrderHeader AS soh
    INNER JOIN Sales.Customer AS st
        ON soh.CustomerID = st.CustomerID
    WHERE st.PersonID IS NOT NULL 
      AND st.StoreID IS NULL
)
SELECT 
    CAST(
        AVG(DATEDIFF(DAY, PreviousOrderDate, OrderDate) * 1.0) 
    AS DECIMAL(18, 1)) AS OverallAvgDaysBetweenOrders
FROM ConsecutiveOrders
WHERE PreviousOrderDate IS NOT NULL;
GO
