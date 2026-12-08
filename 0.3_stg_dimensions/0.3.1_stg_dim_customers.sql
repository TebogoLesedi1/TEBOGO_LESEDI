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

-- Insert  customer records from raw data
INSERT INTO
    [stg].[dbo].[stg_dim_customers](
    [Customer_first_name],
    [Customer_last_name],
    [Customer_email],
    [Customer_phone] ,
    [Customer_city] ,
    [Customer_province] ,
    [Customer_loyalty_tier] ,
    [Customer_since]
    )
SELECT
    [Customer_first_name],
    [Customer_last_name],
    [Customer_email],
    [Customer_phone] ,
    [Customer_city] ,
    [Customer_province] ,
    [Customer_loyalty_tier] ,
    [Customer_since]
 FROM [stg].[dbo].[BrightLearn_Raw_Data]


-- Verification Query: Display loaded customer dimension records
SELECT
    *
FROM [stg].[dbo].[stg_dim_customers]
