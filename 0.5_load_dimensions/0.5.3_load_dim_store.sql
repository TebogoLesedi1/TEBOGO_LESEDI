-- Load from Raw Data into Staging

USE stg;
GO

TRUNCATE TABLE dbo.stg_dim_store;
GO

INSERT INTO dbo.stg_dim_store
(
    store_name,
    store_city,
    store_province,
    store_region,
    store_manager
)
SELECT DISTINCT
    store_name,
    store_city,
    store_province,
    store_region,
    store_manager
FROM dbo.BrightLearn_Raw_Data
WHERE NULLIF(LTRIM(RTRIM(store_name)), '') IS NOT NULL;
GO

SELECT COUNT(*) AS staged_rows
FROM dbo.stg_dim_store;
GO

-- Load from Staging into DWH

USE dwh;
GO

EXEC dbo.usp_LoadDimStore;
GO

SELECT TOP 20 *
FROM dbo.dwh_dim_store;
GO