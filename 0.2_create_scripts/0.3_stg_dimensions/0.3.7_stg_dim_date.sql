
-- 1. Dropping any existing staging table safely
DROP TABLE IF EXISTS [dbo].[stg_dim_date];

-- 2. Create a staging table
CREATE TABLE [dbo].[stg_dim_date] (
    [Date_ID] INT IDENTITY(1, 1) PRIMARY KEY,
    [Transaction_Date] VARCHAR(50), 
    [Load_date]        DATETIME DEFAULT GETDATE()
);

-- 3. raw dtat insert
INSERT INTO [dbo].[stg_dim_date] ([Transaction_Date])
SELECT [Transaction_Date]
FROM [dbo].[BrightLearn_Raw_Data];

-- 4. Verification Query
SELECT * FROM [dbo].[stg_dim_date];
