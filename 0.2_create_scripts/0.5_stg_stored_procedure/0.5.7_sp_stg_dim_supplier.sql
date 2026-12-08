CREATE PROCEDURE dbo.sp_stg_dim_supplier
AS
BEGIN


-- 1. Clean up existing staging table safely
DROP TABLE IF EXISTS [stg].[dbo].[stg_dim_supplier];

-- 2. Create a lightweight, pure staging table
CREATE TABLE [stg].[dbo].[stg_dim_supplier] (
    [Supplier]   VARCHAR(150),
    [created_at] DATETIME2 DEFAULT SYSDATETIME(),
    [updated_at] DATETIME2 DEFAULT SYSDATETIME()
);

-- 3. Direct, unmanipulated raw insert
INSERT INTO [stg].[dbo].[stg_dim_supplier] ([Supplier])
SELECT [Supplier]
FROM [stg].[dbo].[BrightLearn_Raw_Data];

END;