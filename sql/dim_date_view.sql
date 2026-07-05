-- dim_date_VIEW
-- Type-casts calendar attributes that arrived as text from the CSV source
-- (Spark's default CSV reader infers all columns as string without an
-- explicit schema). Casting here keeps sort order and aggregation correct
-- (e.g. Month as INT sorts 1..12, not "1","10","11",...).
--
-- Remember to also set in the semantic model:
--   - MonthName    -> Sort by Column -> Month
--   - WeekdayName  -> Sort by Column -> Weekday
--   - Mark as Date Table on the Date column

CREATE OR ALTER VIEW dim_date_VIEW AS
SELECT
    Date,
    CAST(Year AS INT) AS Year,
    CAST(Month AS INT) AS Month,
    MonthName,
    Quarter,
    CAST(Weekday AS INT) AS Weekday,
    WeekdayName,
    CAST(IsWeekend AS INT) AS IsWeekend
FROM lh_techsales.dbo.dim_date;
GO
