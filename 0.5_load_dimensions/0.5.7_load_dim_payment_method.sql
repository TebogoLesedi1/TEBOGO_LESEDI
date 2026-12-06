-- Load from Raw Data into Staging

USE stg;
GO

TRUNCATE TABLE dbo.stg_dim_payment_method;
GO

INSERT INTO dbo.stg_dim_payment_method
(
    payment_method
)
SELECT DISTINCT
    payment_method
FROM dbo.BrightLearn_Raw_Data
WHERE NULLIF(LTRIM(RTRIM(payment_method)), '') IS NOT NULL;
GO

SELECT COUNT(*) AS staged_rows
FROM dbo.stg_dim_payment_method;
GO

-- Load from Staging into DWH

USE dwh;
GO

EXEC dbo.usp_LoadDimPaymentMethod;
GO

SELECT TOP 20 *
FROM dbo.dwh_dim_payment_method;
GO