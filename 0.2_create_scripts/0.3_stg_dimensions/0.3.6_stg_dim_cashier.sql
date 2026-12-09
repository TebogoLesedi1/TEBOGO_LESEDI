
-- 1. Clean up existing staging table safely
DROP TABLE IF EXISTS [dbo].[stg_dim_cashier];

-- 2. Create a lightweight, pure staging table
CREATE TABLE [dbo].[stg_dim_cashier] (
    [cashier_ID] INT IDENTITY(1, 1) PRIMARY KEY,
    [cashier_name] VARCHAR(150),
    [created_at]   DATETIME2 DEFAULT SYSUTCDATETIME(),
    [updated_at]   DATETIME2 DEFAULT SYSUTCDATETIME()
);

-- 3. Direct, unmanipulated raw insert
INSERT INTO [dbo].[stg_dim_cashier] ([cashier_name])
SELECT [cashier_name]
FROM [stg].[dbo].[BrightLearn_Raw_Data];

-- 4. Verification Query
SELECT * FROM [dbo].[stg_dim_cashier];
