USE stg;
GO

TRUNCATE TABLE dbo.stg_dim_date;

;WITH src_dates AS
(
    SELECT DISTINCT
        TRY_CAST(transaction_date AS DATE) AS full_date
    FROM dbo.BrightLearn_Raw_Data
    WHERE TRY_CAST(transaction_date AS DATE) IS NOT NULL
)
INSERT INTO dbo.stg_dim_date
(
    date_key,
    full_date,
    day,
    month,
    month_name,
    quarter,
    year,
    day_of_week,
    day_name,
    week_number,
    is_weekend
)
SELECT
    CAST(CONVERT(CHAR(8), full_date, 112) AS INT) AS date_key,
    full_date,
    DAY(full_date)                                AS day,
    MONTH(full_date)                              AS month,
    DATENAME(MONTH, full_date)                    AS month_name,
    DATEPART(QUARTER, full_date)                  AS quarter,
    YEAR(full_date)                               AS year,
    DATEPART(WEEKDAY, full_date)                  AS day_of_week,
    DATENAME(WEEKDAY, full_date)                  AS day_name,
    DATEPART(ISO_WEEK, full_date)                 AS week_number,
    CASE
        WHEN DATENAME(WEEKDAY, full_date) IN ('Saturday', 'Sunday') THEN CAST(1 AS BIT)
        ELSE CAST(0 AS BIT)
    END                                           AS is_weekend
FROM src_dates;
GO

USE dwh;
GO

EXEC dbo.usp_LoadDimDate;
GO