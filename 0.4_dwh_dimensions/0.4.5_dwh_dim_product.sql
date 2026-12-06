USE dwh;
GO

IF OBJECT_ID('dbo.dwh_dim_product', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.dwh_dim_product
    (
        product_key  INT IDENTITY(1,1) PRIMARY KEY,
        product_name VARCHAR(150),
        category     VARCHAR(100),
        sub_category VARCHAR(100),
        sku          VARCHAR(50) NOT NULL UNIQUE,
        supplier_key INT,
        created_at   DATETIME2 DEFAULT SYSUTCDATETIME(),
        updated_at   DATETIME2 DEFAULT SYSUTCDATETIME(),

        CONSTRAINT FK_dwh_dim_product_supplier
            FOREIGN KEY (supplier_key)
            REFERENCES dbo.dwh_dim_supplier(supplier_key)
    );
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_LoadDimProduct
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        -- Update existing products only when attributes change
        UPDATE d
        SET
            d.product_name = LTRIM(RTRIM(s.product_name)),
            d.category     = LTRIM(RTRIM(s.category)),
            d.sub_category = LTRIM(RTRIM(s.sub_category)),
            d.supplier_key = sup.supplier_key,
            d.updated_at   = SYSUTCDATETIME()
        FROM dbo.dwh_dim_product AS d
        INNER JOIN stg.dbo.stg_dim_product AS s
            ON d.sku = LTRIM(RTRIM(s.sku))
        LEFT JOIN dbo.dwh_dim_supplier AS sup
            ON sup.supplier_name = LTRIM(RTRIM(s.supplier))
        WHERE EXISTS
        (
            SELECT
                d.product_name,
                d.category,
                d.sub_category,
                d.supplier_key
            EXCEPT
            SELECT
                LTRIM(RTRIM(s.product_name)),
                LTRIM(RTRIM(s.category)),
                LTRIM(RTRIM(s.sub_category)),
                sup.supplier_key
        );

        -- Insert new products
        INSERT INTO dbo.dwh_dim_product
        (
            product_name,
            category,
            sub_category,
            sku,
            supplier_key
        )
        SELECT DISTINCT
            LTRIM(RTRIM(s.product_name)) AS product_name,
            LTRIM(RTRIM(s.category))     AS category,
            LTRIM(RTRIM(s.sub_category)) AS sub_category,
            LTRIM(RTRIM(s.sku))          AS sku,
            sup.supplier_key
        FROM stg.dbo.stg_dim_product AS s
        LEFT JOIN dbo.dwh_dim_supplier AS sup
            ON sup.supplier_name = LTRIM(RTRIM(s.supplier))
        WHERE NULLIF(LTRIM(RTRIM(s.sku)), '') IS NOT NULL
          AND NOT EXISTS
          (
              SELECT 1
              FROM dbo.dwh_dim_product AS d
              WHERE d.sku = LTRIM(RTRIM(s.sku))
          );
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END;
GO