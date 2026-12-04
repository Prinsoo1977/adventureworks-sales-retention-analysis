--Channel Comparison
SELECT 
    CASE 
        WHEN OnlineOrderFlag = 1 THEN 'Online'
        ELSE 'Reseller'
    END AS SalesChannel,
    YEAR(OrderDate) AS SalesYear,
    COUNT(SalesOrderID) AS OrderCount,
    ROUND(SUM(TotalDue),2) AS TotalRevenue,
    ROUND(AVG(TotalDue),2) AS AverageOrderValue
FROM Sales.SalesOrderHeader
WHERE YEAR(OrderDate) = 2013
GROUP BY 
    OnlineOrderFlag, 
    YEAR(OrderDate)
ORDER BY TotalRevenue DESC;


--Top Products per Category
WITH RankedCategoryProducts AS (
    SELECT 
        pc.Name AS CategoryName,
        pp.Name AS ProductName,
        SUM(sod.OrderQty) AS TotalUnitsSold,
        SUM(sod.LineTotal) AS TotalRevenue,
        ROW_NUMBER() OVER (
            PARTITION BY pc.Name 
            ORDER BY SUM(sod.LineTotal) DESC
        ) AS RevenueRank
    FROM Sales.SalesOrderDetail AS sod
    INNER JOIN Production.Product AS pp
        ON sod.ProductID = pp.ProductID
    INNER JOIN Production.ProductSubcategory AS psc
        ON pp.ProductSubcategoryID = psc.ProductSubcategoryID
    INNER JOIN Production.ProductCategory AS pc
        ON psc.ProductCategoryID = pc.ProductCategoryID
    GROUP BY 
        pc.Name,
        pp.Name
)
SELECT 
    CategoryName,
    ProductName,
    TotalUnitsSold,
    TotalRevenue
FROM RankedCategoryProducts
WHERE RevenueRank = 1
ORDER BY TotalRevenue DESC;


--Dead-Stock Audit
SELECT 
    pp.ProductID,
    pp.Name,
    pp.ListPrice
FROM Production.Product AS pp
WHERE pp.FinishedGoodsFlag = 1
  AND pp.ListPrice > 0
  AND NOT EXISTS (
      SELECT 1 
      FROM Sales.SalesOrderDetail AS sod
      WHERE sod.ProductID = pp.ProductID
  )
ORDER BY pp.ListPrice DESC;