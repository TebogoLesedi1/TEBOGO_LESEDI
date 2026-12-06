/*  select top(1000)  
      ,[product_name]
      ,[category]
      ,[sub_category]
      ,[sku]
      ,[supplier]
FROM [stg].[dbo].[BrightLearn_Raw_Data]
*/


IF OBJECT_ID('dbo.stg_dim_product', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.stg_dim_product
    (
        product_key INT IDENTITY(1,1) PRIMARY KEY,
        product_name VARCHAR(150),
        category VARCHAR(100),
        sub_category VARCHAR(100),
        sku VARCHAR(50) NOT NULL UNIQUE,
        supplier VARCHAR(150),
        created_at DATETIME2 DEFAULT SYSDATETIME(),
        updated_at DATETIME2 DEFAULT SYSDATETIME()
    );
END;
GO

