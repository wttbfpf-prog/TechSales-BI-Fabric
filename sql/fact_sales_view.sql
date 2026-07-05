-- Fact_sales_view
-- Business/semantic logic layer: Greek -> English localization + computed flag.
-- Type-fixing (currency parsing, date casting) is handled upstream in the
-- PySpark notebook, not here -- this view assumes fact_sales already has
-- correctly-typed numeric/date columns.
--
-- Note on Revenue/Cost/Profit sign: returned orders (Returned = 1) carry a
-- negative value at the source (raw CSV), mirroring standard accounting
-- practice for a contra-entry / credit memo. This view intentionally does
-- NOT re-flip or alter that sign -- it is correct as-is.

CREATE OR ALTER VIEW Fact_sales_view AS
SELECT
    OrderID,
    CAST(OrderDate AS DATE) AS OrderDate,
    CustomerID,
    ProductID,
    CASE City
        WHEN 'Αθήνα'        THEN 'Athens'
        WHEN 'Θεσσαλονίκη'  THEN 'Thessaloniki'
        WHEN 'Χανιά'        THEN 'Chania'
        WHEN 'Σέρρες'       THEN 'Serres'
        WHEN 'Πάτρα'        THEN 'Patras'
        WHEN 'Καβάλα'       THEN 'Kavala'
        WHEN 'Ηράκλειο'     THEN 'Heraklion'
        WHEN 'Ιωάννινα'     THEN 'Ioannina'
        WHEN 'Ρόδος'        THEN 'Rhodes'
        WHEN 'Βόλος'        THEN 'Volos'
        WHEN 'Λάρισα'       THEN 'Larissa'
        WHEN 'Τρίκαλα'      THEN 'Trikala'
        ELSE City
    END AS City,
    CASE Region
        WHEN 'Αττική' THEN 'Attica'
        WHEN 'Κεντρική Μακεδονία' THEN 'Central Macedonia'
        WHEN 'Θεσσαλία' THEN 'Thessaly'
        WHEN 'Δυτική Ελλάδα' THEN 'Western Greece'
        WHEN 'Ήπειρος' THEN 'Epirus'
        WHEN 'Νότιο Αιγαίο' THEN 'South Aegean'
        WHEN 'Ανατολική Μακεδονία & Θράκη' THEN 'Eastern Macedonia and Thrace'
        WHEN 'Βόρειο Αιγαίο' THEN 'North Aegean'
        WHEN 'Κρήτη' THEN 'Crete'
        -- TODO: confirm no remaining Greek regions via SELECT DISTINCT Region
        ELSE Region
    END AS Region,
    UnitPrice,
    UnitCost,
    Revenue,
    Units,
    Cost,
    DiscountPct,
    PaymentMethod,
    Profit,
    Returned,
    -- TODO: map 'Κατάστημα' -> 'Retail Store' (known open item)
    CASE Channel
        WHEN 'Κατάστημα' THEN 'Retail Store'
        ELSE Channel
    END AS Channel,
    CASE
        WHEN Profit < 0 THEN 'Loss'
        ELSE 'Profit'
    END AS IsLoss
FROM lh_techsales.dbo.fact_sales;
GO
