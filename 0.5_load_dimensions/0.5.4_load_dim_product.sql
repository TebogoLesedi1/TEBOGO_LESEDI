USE stg;
GO

SET NOCOUNT ON;
SET XACT_ABORT ON;

TRUNCATE TABLE dbo.stg_dim_product;
GO

;WITH ranked_products AS
(
    SELECT
        LTRIM(RTRIM(sku))                      AS sku,
        NULLIF(LTRIM(RTRIM(product_name)), '') AS product_name,
        NULLIF(LTRIM(RTRIM(category)), '')     AS category,
        NULLIF(LTRIM(RTRIM(sub_category)), '') AS sub_category,
        ROW_NUMBER() OVER
        (
            PARTITION BY LTRIM(RTRIM(sku))
            ORDER BY
                CASE WHEN NULLIF(LTRIM(RTRIM(product_name)), '') IS NOT NULL THEN 0 ELSE 1 END,
                product_name,
                category,
                sub_category
        ) AS rn
    FROM dbo.BrightLearn_Raw_Data
    WHERE NULLIF(LTRIM(RTRIM(sku)), '') IS NOT NULL
)
INSERT INTO dbo.stg_dim_product
(
    sku,
    product_name,
    category,
    sub_category
)
SELECT
    sku,
    product_name,
    category,
    sub_category
FROM ranked_products
WHERE rn = 1;
GO

SELECT COUNT(*) AS staged_rows
FROM dbo.stg_dim_product;
GO

