IF OBJECT_ID('stg.dbo.dwh_dim_dates', 'U') IS NULL
BEGIN
    CREATE TABLE stg.dbo.dwh_dim_dates
    (
        Date_ID          INT IDENTITY(1,1) PRIMARY KEY,
        Transaction_Date DATE NOT NULL,
        Load_date        DATETIME NOT NULL DEFAULT GETDATE()
    );
END;

TRUNCATE TABLE stg.dbo.dwh_dim_dates;

INSERT INTO stg.dbo.dwh_dim_dates
(
    Transaction_Date
)
SELECT DISTINCT
    ISNULL(
        TRY_CONVERT(DATE, LTRIM(RTRIM(CAST(transaction_date AS VARCHAR(50)))), 103),
        '1900-01-01'
    ) AS Transaction_Date
FROM stg.dbo.BrightLearn_Raw_Data;

SELECT *
FROM stg.dbo.dwh_dim_dates;

SELECT COLUMN_NAME
FROM stg.INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = 'dbo'
  AND TABLE_NAME = 'dwh_dim_date';