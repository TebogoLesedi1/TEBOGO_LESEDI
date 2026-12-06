-- Load from Raw Data into Staging

USE stg;
GO

TRUNCATE TABLE dbo.stg_dim_supplier;
GO

INSERT INTO dbo.stg_dim_supplier
(
    supplier_name
)
SELECT DISTINCT
    supplier
FROM dbo.BrightLearn_Raw_Data
WHERE NULLIF(LTRIM(RTRIM(supplier)), '') IS NOT NULL;
GO

SELECT COUNT(*) AS staged_rows
FROM dbo.stg_dim_supplier;
GO

-- Load from Staging into DWH

USE dwh;
GO

EXEC dbo.usp_LoadDimSupplier;
GO

SELECT TOP 20 *
FROM dbo.dwh_dim_supplier;
GO