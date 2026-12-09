CREATE PROCEDURE dbo.sp_dwh_dim_customers
AS
BEGIN

-- 1. Truncate your target table first if you want to clear out the current messy data
TRUNCATE TABLE dbo.dwh_dim_customers;

-- 2. Repopulate while filtering out entirely empty source records
INSERT INTO dbo.dwh_dim_customers (
    [customer_first_name],
    [customer_last_name],
    [customer_email],
    [customer_phone],
    [customer_city],
    [customer_province],
    [customer_loyalty_tier],
    [customer_since]
)
SELECT DISTINCT 
    ISNULL([customer_first_name], 'Unknown First Name'),
    ISNULL([customer_last_name], 'Unknown Last Name'),
    ISNULL([customer_email], 'N/A'),
    ISNULL([customer_phone], 'Unknown'),
    ISNULL([customer_city], 'Unknown City'),
    ISNULL([customer_province], 'Unknown Province'),
    ISNULL([customer_loyalty_tier], 'Standard'),
    TRY_CONVERT(DATE, [customer_since]) 
FROM [stg].[dbo].[stg_dim_customers]
-- FIX: This condition drops any record that is completely blank in your source data
WHERE [customer_first_name] IS NOT NULL 
   OR [customer_last_name] IS NOT NULL 
   OR [customer_email] IS NOT NULL; 

-- 3. Verification Query (Row 78 will now be gone)
SELECT * FROM dbo.dwh_dim_customers;

END;