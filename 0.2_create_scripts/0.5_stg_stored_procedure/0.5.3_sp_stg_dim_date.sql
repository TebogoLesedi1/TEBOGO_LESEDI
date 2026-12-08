CREATE PROCEDURE dbo.sp_stg_dim_date
AS
BEGIN

-- 1. Clean up existing staging table safely
DROP TABLE IF EXISTS [dbo].[stg_dim_date];

-- 2. Create a lightweight, pure staging table
CREATE TABLE [dbo].[stg_dim_date] (
    [Transaction_Date] VARCHAR(50), -- Match the raw data type exactly to prevent load failures
    [Load_date]        DATETIME DEFAULT GETDATE()
);

-- 3. Direct, unmanipulated raw insert
INSERT INTO [dbo].[stg_dim_date] ([Transaction_Date])
SELECT [Transaction_Date]
FROM [dbo].[BrightLearn_Raw_Data];

-- 4. Verification Query
SELECT * FROM [dbo].[stg_dim_date];

END;