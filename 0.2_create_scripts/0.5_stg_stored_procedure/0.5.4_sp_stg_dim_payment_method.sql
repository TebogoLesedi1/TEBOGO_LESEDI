USE stg;
GO

USE stg;
GO

-- 1. Dropping any existing staging table safely
DROP TABLE IF EXISTS [stg].[dbo].[stg_dim_payment_method];
GO

-- 2. Create a staging table
CREATE TABLE [stg].[dbo].[stg_dim_payment_method] (
    [payment_ID] INT IDENTITY(1,1) PRIMARY KEY,
    [payment_method] VARCHAR(50),
    [Load_date]      DATETIME DEFAULT GETDATE()
);
GO

-- 3. raw data insert
INSERT INTO [stg].[dbo].[stg_dim_payment_method] ([payment_method])
SELECT [payment_method]
FROM [stg].[dbo].[BrightLearn_Raw_Data];
GO

-- 4. Verification Query
SELECT * FROM [stg].[dbo].[stg_dim_payment_method];
GO
