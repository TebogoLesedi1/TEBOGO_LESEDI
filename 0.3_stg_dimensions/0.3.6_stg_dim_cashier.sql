USE stg;
GO

-- 1. Clean up existing staging table safely
DROP TABLE IF EXISTS [dbo].[stg_dim_cashier];
GO

-- 2. Create a lightweight, pure staging table
CREATE TABLE [dbo].[stg_dim_cashier] (
    [cashier_name] VARCHAR(150),
    [created_at]   DATETIME2 DEFAULT SYSUTCDATETIME(),
    [updated_at]   DATETIME2 DEFAULT SYSUTCDATETIME()
);
GO

-- 3. Direct, unmanipulated raw insert
INSERT INTO [dbo].[stg_dim_cashier] ([cashier_name])
SELECT [cashier_name]
FROM [stg].[dbo].[BrightLearn_Raw_Data];
GO

-- 4. Verification Query
SELECT * FROM [dbo].[stg_dim_cashier];
GO
