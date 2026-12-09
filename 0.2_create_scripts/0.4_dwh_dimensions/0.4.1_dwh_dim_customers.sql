-- Optional: switch to your warehouse database first if you have a separate one
-- USE dev_brightmart_dwh;
-- GO

IF OBJECT_ID('dbo.dwh_dim_customer', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.dwh_dim_customer
    (
        customer_id           INT IDENTITY(1,1) PRIMARY KEY,
        customer_first_name   VARCHAR(100) NOT NULL,
        customer_last_name    VARCHAR(100) NOT NULL,
        customer_email        VARCHAR(255) NOT NULL,
        customer_phone        VARCHAR(50) NOT NULL,
        customer_city         VARCHAR(100) NOT NULL,
        customer_province     VARCHAR(100) NOT NULL,
        customer_loyalty_tier VARCHAR(50) NOT NULL,
        customer_since        DATE,
        created_at            DATETIME2 DEFAULT SYSDATETIME(),
        updated_at            DATETIME2 DEFAULT SYSDATETIME()
    );
END;

TRUNCATE TABLE dbo.dwh_dim_customer;

INSERT INTO dbo.dwh_dim_customer (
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
WHERE [customer_first_name] IS NOT NULL
   OR [customer_last_name] IS NOT NULL
   OR [customer_email] IS NOT NULL;

SELECT * FROM dbo.dwh_dim_customer;