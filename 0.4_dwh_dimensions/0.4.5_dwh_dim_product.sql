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

        created_at   DATETIME2 DEFAULT SYSUTCDATETIME(),
        updated_at   DATETIME2 DEFAULT SYSUTCDATETIME()
    );
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_LoadDimProduct
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY

        BEGIN TRANSACTION;

        -------------------------------------------------
        -- 1. Update existing products
        -------------------------------------------------

        UPDATE d
        SET
            d.product_name = NULLIF(LTRIM(RTRIM(s.product_name)), ''),
            d.category     = NULLIF(LTRIM(RTRIM(s.category)), ''),
            d.sub_category = NULLIF(LTRIM(RTRIM(s.sub_category)), ''),
            d.updated_at   = SYSUTCDATETIME()

        FROM dbo.dwh_dim_product AS d

        INNER JOIN stg.dbo.stg_dim_product AS s
            ON d.sku = LTRIM(RTRIM(s.sku))

        WHERE EXISTS
        (
            SELECT
                d.product_name,
                d.category,
                d.sub_category

            EXCEPT

            SELECT
                NULLIF(LTRIM(RTRIM(s.product_name)), ''),
                NULLIF(LTRIM(RTRIM(s.category)), ''),
                NULLIF(LTRIM(RTRIM(s.sub_category)), '')
        );

        -------------------------------------------------
        -- 2. Insert new products
        -------------------------------------------------

        INSERT INTO dbo.dwh_dim_product
        (
            product_name,
            category,
            sub_category,
            sku
        )

        SELECT
            NULLIF(LTRIM(RTRIM(s.product_name)), ''),
            NULLIF(LTRIM(RTRIM(s.category)), ''),
            NULLIF(LTRIM(RTRIM(s.sub_category)), ''),
            LTRIM(RTRIM(s.sku))

        FROM stg.dbo.stg_dim_product AS s

        WHERE NULLIF(LTRIM(RTRIM(s.sku)), '') IS NOT NULL

          AND NOT EXISTS
          (
              SELECT 1
              FROM dbo.dwh_dim_product AS d
              WHERE d.sku = LTRIM(RTRIM(s.sku))
          );

        COMMIT TRANSACTION;

    END TRY

    BEGIN CATCH

        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        THROW;

    END CATCH
END;
GO

USE dwh;
GO

EXEC dbo.usp_LoadDimProduct;
GO