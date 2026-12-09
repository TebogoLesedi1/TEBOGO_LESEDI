
-- Force a hard drop to remove the old schema and get rid of the supplier_key column permanently
DROP TABLE IF EXISTS dbo.dwh_dim_product;


-- Recreate the table 
CREATE TABLE dbo.dwh_dim_product
(
    product_key  INT IDENTITY(1,1) PRIMARY KEY, 
    product_name VARCHAR(150) NOT NULL,
    category     VARCHAR(100) NOT NULL,
    sub_category VARCHAR(100) NOT NULL,
    sku          VARCHAR(50) NOT NULL UNIQUE,   
    created_at   DATETIME2 DEFAULT SYSDATETIME(),
    updated_at   DATETIME2 DEFAULT SYSDATETIME()
);

-- Reload the unique product data cleanly
INSERT INTO dbo.dwh_dim_product (
    [product_name],
    [category],
    [sub_category],
    [sku]
)
SELECT DISTINCT
    ISNULL(MAX([product_name]), 'Unknown Product'),
    ISNULL(MAX([category]), 'Unknown Category'),
    ISNULL(MAX([sub_category]), 'Unknown Sub-Category'),
    [sku]
FROM [stg].[dbo].[stg_dim_product]
WHERE [sku] IS NOT NULL 
GROUP BY [sku];

-- Verify the new clean layout
SELECT * FROM dbo.dwh_dim_product;

