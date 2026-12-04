--Repeat vs. One-time buyers
WITH CustomerOrdersCTE AS (
    SELECT 
        ctm.CustomerID,
        COUNT(soh.SalesOrderID) AS OrderCount,
        SUM(soh.TotalDue) AS CustomerSpend
    FROM Sales.SalesOrderHeader AS soh
    INNER JOIN Sales.Customer AS ctm
        ON soh.CustomerID = ctm.CustomerID
    WHERE ctm.PersonID IS NOT NULL
      AND ctm.StoreID IS NULL
    GROUP BY ctm.CustomerID
)
SELECT 
    CASE 
        WHEN OrderCount >= 2 THEN 'Repeat Buyer'
        ELSE 'One-Time Buyer'
    END AS CustomerSegment,
    COUNT(CustomerID) AS CustomerCount,
    ROUND(SUM(CustomerSpend),2) AS TotalRevenue
FROM CustomerOrdersCTE
GROUP BY 
    CASE 
        WHEN OrderCount >= 2 THEN 'Repeat Buyer'
        ELSE 'One-Time Buyer'
    END
ORDER BY TotalRevenue DESC;


--MoM Growth (LAG)
WITH MonthlySales2013 AS (
    SELECT 
        MONTH(OrderDate) AS OrderMonth,
        CAST(SUM(TotalDue) AS DECIMAL(18, 2)) AS MonthlyRevenue
    FROM Sales.SalesOrderHeader
    WHERE YEAR(OrderDate) = 2013
    GROUP BY MONTH(OrderDate)
)
SELECT 
    OrderMonth,
    MonthlyRevenue,
    LAG(MonthlyRevenue, 1) OVER (ORDER BY OrderMonth ASC) AS PreviousMonthRevenue,
    CAST(
        (MonthlyRevenue - LAG(MonthlyRevenue, 1) OVER (ORDER BY OrderMonth ASC))
        / LAG(MonthlyRevenue, 1) OVER (ORDER BY OrderMonth ASC) * 100 
    AS DECIMAL(18, 2)) AS MoM_Growth_Pct
FROM MonthlySales2013
ORDER BY OrderMonth ASC;


--YTD Running totals
WITH MonthlySales_2012_2013 AS(
     SELECT
         YEAR(OrderDate) AS OrderYear,
         MONTH(OrderDate) AS OrderMonth,
         CAST(SUM(TotalDue) AS DECIMAL(18,2)) AS MonthlyRevenue
     FROM Sales.SalesOrderHeader
     WHERE YEAR(OrderDate) = 2012 OR YEAR(OrderDate) = 2013
     GROUP BY YEAR(OrderDate), 
              MONTH(OrderDate)
    )
SELECT
      OrderYear,
      OrderMonth,
      MonthlyRevenue,
      CAST(
      SUM(MonthlyRevenue) OVER(PARTITION BY OrderYear ORDER BY OrderMonth) AS DECIMAL(18,2)) AS YTD_Revenue
FROM MonthlySales_2012_2013
ORDER BY OrderYear ASC, OrderMonth ASC;