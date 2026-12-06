/*select  TOP (1000)
	  [store_name]
      ,[store_city]
      ,[store_province]
      ,[store_region]
      ,[store_manager]
FROM [stg].[dbo].[BrightLearn_Raw_Data]

 USE stg;
GO*/

IF OBJECT_ID('stg_dim_store', 'U') IS NULL
BEGIN
    CREATE TABLE stg_dim_store
     (
        store_key INT IDENTITY(1,1) PRIMARY KEY,
        store_name VARCHAR(150) NOT NULL UNIQUE,
        store_city VARCHAR(100),
        store_province VARCHAR(100),
        store_region VARCHAR(100),
        store_manager VARCHAR(150),
        created_at DATETIME2 DEFAULT SYSDATETIME(),
        updated_at DATETIME2 DEFAULT SYSDATETIME()
    );
END;
GO