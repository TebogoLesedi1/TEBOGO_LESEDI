CREATE PROCEDURE dbo.sp_stg_dim_date
AS
BEGIN

-- 1. Dropping any existing staging table safely
DROP TABLE IF EXISTS [dbo].[stg_dim_date];

-- 2. Create a pure staging table
CREATE TABLE [dbo].[stg_dim_date] (
    [Transaction_Date] VARCHAR(50), -- Match the raw data type exactly to prevent load failures
    [Load_date]        DATETIME DEFAULT GETDATE()
);

-- 3. raw data insert
INSERT INTO [dbo].[stg_dim_date] ([Transaction_Date])
SELECT [Transaction_Date]
FROM [dbo].[BrightLearn_Raw_Data];

-- 4. Verification Query
SELECT * FROM [dbo].[stg_dim_date];

END;