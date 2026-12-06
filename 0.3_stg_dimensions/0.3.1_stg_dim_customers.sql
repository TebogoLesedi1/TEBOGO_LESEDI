  /*SELECT  TOP (1000)     
       [customer_first_name]
      ,[customer_last_name]
      ,[customer_email]
      ,[customer_phone]
      ,[customer_city]
      ,[customer_province]
      ,[customer_loyalty_tier]
      ,[customer_since]
   FROM [stg].[dbo].[BrightLearn_Raw_Data]*/

   USE stg;
GO

IF OBJECT_ID('stg_dim_customers', 'U') IS NULL
BEGIN
    CREATE TABLE stg_dim_customers
    (
        customer_id INT IDENTITY(1,1) PRIMARY KEY,
        customer_first_name VARCHAR(100),
        customer_last_name VARCHAR(100),
        customer_email VARCHAR(255),
        customer_phone VARCHAR(20),
        customer_city VARCHAR(100),
        customer_province VARCHAR(100),
        customer_loyalty_tier VARCHAR(50),
        customer_since DATE
    );
END;
GO
