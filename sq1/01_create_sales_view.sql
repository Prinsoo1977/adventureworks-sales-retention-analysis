USE AdventureWorks2019;
GO

CREATE OR ALTER VIEW dbo.vw_SalesAnalytics AS
SELECT 
    soh.SalesOrderID,
    CAST(soh.OrderDate AS DATE) AS OrderDate,
    YEAR(soh.OrderDate) AS OrderYear,
    MONTH(soh.OrderDate) AS OrderMonth,
    st.Name AS TerritoryName,
    st.[Group] AS RegionGroup,
    pc.Name AS ProductCategory,
    ps.Name AS ProductSubcategory,
    p.Name AS ProductName,
    sod.OrderQty,
    sod.UnitPrice,
    sod.LineTotal AS Revenue
FROM Sales.SalesOrderHeader AS soh
INNER JOIN Sales.SalesOrderDetail AS sod
    ON soh.SalesOrderID = sod.SalesOrderID
INNER JOIN Sales.SalesTerritory AS st
    ON soh.TerritoryID = st.TerritoryID
INNER JOIN Production.Product AS p
    ON sod.ProductID = p.ProductID
LEFT JOIN Production.ProductSubcategory AS ps
    ON p.ProductSubcategoryID = ps.ProductSubcategoryID
LEFT JOIN Production.ProductCategory AS pc
    ON ps.ProductCategoryID = pc.ProductCategoryID;
GO
 
