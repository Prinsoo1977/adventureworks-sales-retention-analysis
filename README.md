# AdventureWorks Sales Performance & Customer Retention Analysis

## Project Overview
An end-to-end data analytics project built on the Microsoft **AdventureWorks2019** relational database. This project transforms raw transactional tables across `Sales`, `Production`, and `Person` schemas into a reusable SQL reporting layer, answers key stakeholder business questions using T-SQL, and delivers interactive KPI dashboards in both **Excel** and **Power BI**.

## Tools & Skills Demonstrated
* **SQL Server (T-SQL):** Complex multi-table `JOIN`s, Common Table Expressions (CTEs), Window Functions (`ROW_NUMBER`, `LAG`, `SUM OVER PARTITION BY`), `CASE WHEN` segmentation, `EXISTS` subqueries, and `CREATE VIEW`.
* **Microsoft Excel:** Live SQL Server connection, PivotTables, YoY `% Difference From` calculations, dynamic KPI cards, and cross-connected Slicers.
* **Power BI Desktop:** Data modeling, custom DAX measures (`Total Revenue`, `Total Orders`, `YoY Growth %`), and interactive cross-filtering visuals.

## Key Business Insights Discovered
* **Channel Dynamics:** Online orders drive significantly higher transaction volume, while B2B Reseller orders generate a substantially higher Average Order Value (AOV).
* **Customer Retention:** Repeat buyers (2+ orders) make up ~37% of individual B2C customers but generate more than double the total revenue of one-time buyers.
* **Inventory Optimization:** Identified unsold finished goods (`ListPrice > $0` with zero order history) to help reduce warehouse holding costs.
* **Category Leaders:** Isolated the #1 revenue-generating SKU across `Bikes`, `Components`, `Clothing`, and `Accessories` using `ROW_NUMBER()` partitioning.

## Interactive Dashboards

### Power BI Executive Dashboard
![Power BI Dashboard](images/powerbi_dashboard.png)

### Excel Pivot & Slicer Dashboard
![Excel Dashboard](images/excel_dashboard.png)

## Repository Structure
* `sql/01_create_sales_view.sql` — Production-ready SQL View (`dbo.vw_SalesAnalytics`) flattening 6 normalized tables for BI consumption.
* `sql/02_sales_channel_and_products.sql` — Channel performance, dead-stock audit (`LEFT JOIN` / `NOT EXISTS`), and top SKU per category.
* `sql/03_customer_retention_and_yoy.sql` — B2C customer retention segmentation, Month-over-Month growth (`LAG`), and YTD running totals.
* * `sql/04_operations_and_reorder_cycle.sql` — Territory shipping fulfillment times (`DATEDIFF`), product margin audit (`COALESCE`), and B2C repeat-order intervals (`LAG`).
* `dashboards/` — Native `.xlsx` and `.pbix` workbook files connected to local SQL Server.
