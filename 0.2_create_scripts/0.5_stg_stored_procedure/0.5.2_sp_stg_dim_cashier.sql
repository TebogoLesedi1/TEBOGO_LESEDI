CREATE PROCEDURE dbo.sp_stg_dim_cashier
AS
BEGIN

-- 1. dropping existing staging table safely
DROP TABLE IF EXISTS [dbo].[stg_dim_cashier];

-- 2. Create a pure staging table
CREATE TABLE [dbo].[stg_dim_cashier] (
    cashier_ID  INT  IDENTITY(1,1) PRIMARY KEY,
    [cashier_name] VARCHAR(150),
    [created_at]   DATETIME2 DEFAULT SYSUTCDATETIME(),
    [updated_at]   DATETIME2 DEFAULT SYSUTCDATETIME()
);

-- 3. raw data insert
INSERT INTO [dbo].[stg_dim_cashier] ([cashier_name])
SELECT [cashier_name]
FROM [stg].[dbo].[BrightLearn_Raw_Data];

END;
