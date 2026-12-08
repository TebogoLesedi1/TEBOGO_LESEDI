/*  select top(1000)  
      ,[product_name]
      ,[category]
      ,[sub_category]
      ,[sku]
FROM [stg].[dbo].[BrightLearn_Raw_Data]
*/
-- 1. Clean up existing staging table safely
DROP TABLE IF EXISTS [stg].[dbo].[stg_dim_product];
GO

--2. create staging table 
IF OBJECT_ID('dbo.stg_dim_product', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.stg_dim_product
    (
        product_key INT IDENTITY(1,1) PRIMARY KEY,
        product_name VARCHAR(150),
        category VARCHAR(100),
        sub_category VARCHAR(100),
        sku VARCHAR(50) NOT NULL,
        created_at DATETIME2 DEFAULT SYSDATETIME(),
        updated_at DATETIME2 DEFAULT SYSDATETIME()
    );
END;

--3. Insert Product records from raw data
INSERT INTO
  [stg].[dbo].[stg_dim_product](
   [Product_name],
   [Category],
  [Sub_category],
  [Sku] 
  )
SELECT  DISTINCT 
  [Product_name],
  [Category],
  [Sub_category] ,
  [Sku]
FROM [stg].[dbo].[BrightLearn_Raw_Data]

--3. Verification Query: Display loaded PC specification dimension records
SELECT
  *
FROM
   [stg].[dbo].[stg_dim_product] 


