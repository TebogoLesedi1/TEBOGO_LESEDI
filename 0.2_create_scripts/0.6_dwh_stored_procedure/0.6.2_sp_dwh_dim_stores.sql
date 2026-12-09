CREATE PROCEDURE dbo.sp_create_clean_dim_store
AS
BEGIN

-- 1. Create the permanent production Dimension table
IF OBJECT_ID('dbo.dwh_dim_stores', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.dwh_dim_stores
    (
        store_key      INT IDENTITY(1,1) PRIMARY KEY, -- The true surrogate key for your DWH
        store_name     NVARCHAR(150) NOT NULL,        -- Expanded to prevent string truncation errors
        store_city     NVARCHAR(100) NOT NULL,
        store_province NVARCHAR(100) NOT NULL,
        store_region   NVARCHAR(100) NOT NULL,
        store_manager  NVARCHAR(150) NOT NULL,
        created_at     DATETIME2 DEFAULT SYSDATETIME(),
        updated_at     DATETIME2 DEFAULT SYSDATETIME()
    );
END;

-- 2. Truncate the table if you are re-running a full data load refresh
TRUNCATE TABLE dbo.dwh_dim_stores;

-- 3. Extract, clean, and insert only unique store records
INSERT INTO dbo.dwh_dim_stores (
    [store_name], 
    [store_city],
    [store_province],
    [store_region],
    [store_manager]
)
SELECT DISTINCT -- Deduplicates operational transaction-level rows
    ISNULL([Store_Name], 'Unknown Store'),
    ISNULL([Store_city], 'Unknown City'),
    ISNULL([Store_province], 'Unknown Province'),
    ISNULL([Store_region], 'Unknown Region'),
    ISNULL([Store_manager], 'Unknown Manager')
FROM [stg].[dbo].[stg_dim_stores]
-- FIX: Just like the customer table, this filters out entirely blank rows (all columns NULL)
WHERE [Store_Name] IS NOT NULL 
   OR [Store_city] IS NOT NULL 
   OR [Store_manager] IS NOT NULL;

-- 4. Verification Query
SELECT * FROM dbo.dwh_dim_stores;

END;