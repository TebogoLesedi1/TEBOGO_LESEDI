USE DWH;
GO

IF OBJECT_ID('dbo.dwh_dim_date', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.dwh_dim_date
    (
        date_key     INT         NOT NULL PRIMARY KEY,
        full_date    DATE        NOT NULL UNIQUE,
        day          INT         NOT NULL,
        month        INT         NOT NULL,
        month_name   VARCHAR(20) NOT NULL,
        quarter      INT         NOT NULL,
        year         INT         NOT NULL,
        day_of_week  INT         NOT NULL,
        day_name     VARCHAR(20) NOT NULL,
        week_number  INT         NOT NULL,
        is_weekend   BIT         NOT NULL
    );
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_LoadDimDate
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        INSERT INTO dbo.dwh_dim_date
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
            CAST(s.date_key AS INT)     AS date_key,
            CAST(s.full_date AS DATE)   AS full_date,
            CAST(s.day AS INT)          AS day,
            CAST(s.month AS INT)        AS month,
            LTRIM(RTRIM(s.month_name))  AS month_name,
            CAST(s.quarter AS INT)      AS quarter,
            CAST(s.year AS INT)         AS year,
            CAST(s.day_of_week AS INT)  AS day_of_week,
            LTRIM(RTRIM(s.day_name))    AS day_name,
            CAST(s.week_number AS INT)  AS week_number,
            CAST(s.is_weekend AS BIT)   AS is_weekend
        FROM stg.dbo.stg_dim_date AS s
        WHERE s.date_key IS NOT NULL
          AND NOT EXISTS
          (
              SELECT 1
              FROM dbo.dwh_dim_date AS d
              WHERE d.date_key = s.date_key
          );
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END;
GO

EXEC dbo.usp_LoadDimDate;
GO