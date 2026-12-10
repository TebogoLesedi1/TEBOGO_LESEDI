
-- 1. dropping existing staging table safely
DROP TABLE IF EXISTS [stg].[dbo].[stg_dim_supplier];

-- 2. Create staging table
CREATE TABLE [stg].[dbo].[stg_dim_supplier] (
    [Supplier_ID] INT IDENTITY(1, 1) PRIMARY KEY,
    [Supplier]   VARCHAR(150),
    [created_at] DATETIME2 DEFAULT SYSDATETIME(),
    [updated_at] DATETIME2 DEFAULT SYSDATETIME()
);

-- 3. insert raw data
INSERT INTO [stg].[dbo].[stg_dim_supplier] ([Supplier])
SELECT [Supplier]
FROM [stg].[dbo].[BrightLearn_Raw_Data];

-- 4. Verification Query
SELECT * FROM [stg].[dbo].[stg_dim_supplier];
