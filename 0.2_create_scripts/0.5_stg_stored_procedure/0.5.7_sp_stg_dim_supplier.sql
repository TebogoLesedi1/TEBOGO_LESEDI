CREATE PROCEDURE dbo.sp_stg_dim_supplier
AS
BEGIN


-- 1. Dropping any existing staging table safely
DROP TABLE IF EXISTS [stg].[dbo].[stg_dim_supplier];

-- 2. Create a staging table
CREATE TABLE [stg].[dbo].[stg_dim_supplier] (
    [Supplier_ID] INT IDENTITY(1,1) PRIMARY KEY,
    [Supplier]   VARCHAR(150),
    [created_at] DATETIME2 DEFAULT SYSDATETIME(),
    [updated_at] DATETIME2 DEFAULT SYSDATETIME()
);

-- 3. raw data insert
INSERT INTO [stg].[dbo].[stg_dim_supplier] ([Supplier])
SELECT [Supplier]
FROM [stg].[dbo].[BrightLearn_Raw_Data];

END;