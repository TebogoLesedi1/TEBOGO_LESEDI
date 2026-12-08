USE stg;
GO

USE stg;
GO

-- 1. Clean up existing staging table safely
DROP TABLE IF EXISTS [stg].[dbo].[stg_dim_payment_method];
GO

-- 2. Create a lightweight, pure staging table
CREATE TABLE [stg].[dbo].[stg_dim_payment_method] (
    [payment_method] VARCHAR(50),
    [Load_date]      DATETIME DEFAULT GETDATE()
);
GO

-- 3. Direct, unmanipulated raw insert
INSERT INTO [stg].[dbo].[stg_dim_payment_method] ([payment_method])
SELECT [payment_method]
FROM [stg].[dbo].[BrightLearn_Raw_Data];
GO

-- 4. Verification Query
SELECT * FROM [stg].[dbo].[stg_dim_payment_method];
GO
