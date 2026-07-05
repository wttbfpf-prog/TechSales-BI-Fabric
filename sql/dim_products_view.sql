-- dim_Products_VIEW
-- UnitCost / ListPrice arrive as text with euro symbol + European
-- decimal/thousands format (e.g. "€ 45,99"). No value in this table exceeds
-- 1,000 (confirmed), so a two-step REPLACE is sufficient here -- for columns
-- where four-digit values are possible (e.g. Fact_sales.Cost), an additional
-- thousands-separator REPLACE step is required first, see notebook comments.

CREATE OR ALTER VIEW dim_Products_VIEW AS
SELECT
    ProductID,
    ProductName,
    Category,
    Brand,
    CAST(REPLACE(REPLACE(UnitCost, '€', ''), ',', '.') AS DECIMAL(10,2)) AS UnitCost,
    CAST(REPLACE(REPLACE(ListPrice, '€', ''), ',', '.') AS DECIMAL(10,2)) AS ListPrice
FROM lh_techsales.dbo.dim_products;
GO
