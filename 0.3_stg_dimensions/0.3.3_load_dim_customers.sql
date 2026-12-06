--Load from [stg].[dbo].[BrightLearn_Raw_Data] into Staging

USE stg;
GO

TRUNCATE TABLE [dbo].[stg_dim_customers];
GO

INSERT INTO [dbo].[stg_dim_customers]
(
    customer_email,
    customer_first_name,
    customer_last_name,
    customer_phone,
    customer_city,
    customer_province,
    customer_loyalty_tier,
    customer_since
)
SELECT DISTINCT
    customer_email,
    customer_first_name,
    customer_last_name,
    customer_phone,
    customer_city,
    customer_province,
    customer_loyalty_tier,
    TRY_CAST(customer_since AS DATE) AS customer_since
FROM [stg].[dbo].[BrightLearn_Raw_Data]
WHERE NULLIF(LTRIM(RTRIM(customer_email)), '') IS NOT NULL;
GO

SELECT COUNT(*) AS staged_rows
FROM [dbo].[stg_dim_customers];
GO

-- Load from Staging into the Data Warehouse (dwh)
USE dwh;
GO

EXEC dbo.usp_LoadDimCustomer;
GO

SELECT TOP 20 *
FROM [dbo].[dwh_dim_customer];
GO