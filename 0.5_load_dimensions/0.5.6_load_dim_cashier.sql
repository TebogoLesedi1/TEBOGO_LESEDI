-- Load from Raw Data into Staging

USE stg;
GO

TRUNCATE TABLE dbo.stg_dim_cashier;
GO

INSERT INTO dbo.stg_dim_cashier
(
    cashier_name
)
SELECT DISTINCT
    cashier_name
FROM dbo.BrightLearn_Raw_Data
WHERE NULLIF(LTRIM(RTRIM(cashier_name)), '') IS NOT NULL;
GO

SELECT COUNT(*) AS staged_rows
FROM dbo.stg_dim_cashier;
GO

-- Load from Staging into DWH

USE dwh;
GO

EXEC dbo.usp_LoadDimCashier;
GO

SELECT TOP 20 *
FROM dbo.dwh_dim_cashier;
GO