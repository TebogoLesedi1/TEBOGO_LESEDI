USE dwh;
GO

IF OBJECT_ID('dbo.dwh_dim_store', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.dwh_dim_store
    (
        store_key      INT IDENTITY(1,1) PRIMARY KEY,
        store_name     VARCHAR(150) NOT NULL UNIQUE,
        store_city     VARCHAR(100),
        store_province VARCHAR(100),
        store_region   VARCHAR(100),
        store_manager  VARCHAR(150),
        created_at     DATETIME2 DEFAULT SYSUTCDATETIME(),
        updated_at     DATETIME2 DEFAULT SYSUTCDATETIME()
    );
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_LoadDimStore
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        -- Update existing stores only when attributes change
        UPDATE d
        SET
            d.store_city     = LTRIM(RTRIM(s.store_city)),
            d.store_province = LTRIM(RTRIM(s.store_province)),
            d.store_region   = LTRIM(RTRIM(s.store_region)),
            d.store_manager  = LTRIM(RTRIM(s.store_manager)),
            d.updated_at     = SYSUTCDATETIME()
        FROM dbo.dwh_dim_store AS d
        INNER JOIN stg.dbo.stg_dim_store AS s
            ON d.store_name = LTRIM(RTRIM(s.store_name))
        WHERE EXISTS
        (
            SELECT
                d.store_city,
                d.store_province,
                d.store_region,
                d.store_manager
            EXCEPT
            SELECT
                LTRIM(RTRIM(s.store_city)),
                LTRIM(RTRIM(s.store_province)),
                LTRIM(RTRIM(s.store_region)),
                LTRIM(RTRIM(s.store_manager))
        );

        -- Insert new stores
        INSERT INTO dbo.dwh_dim_store
        (
            store_name,
            store_city,
            store_province,
            store_region,
            store_manager
        )
        SELECT DISTINCT
            LTRIM(RTRIM(s.store_name))     AS store_name,
            LTRIM(RTRIM(s.store_city))     AS store_city,
            LTRIM(RTRIM(s.store_province)) AS store_province,
            LTRIM(RTRIM(s.store_region))   AS store_region,
            LTRIM(RTRIM(s.store_manager))  AS store_manager
        FROM stg.dbo.stg_dim_store AS s
        WHERE NULLIF(LTRIM(RTRIM(s.store_name)), '') IS NOT NULL
          AND NOT EXISTS
          (
              SELECT 1
              FROM dbo.dwh_dim_store AS d
              WHERE d.store_name = LTRIM(RTRIM(s.store_name))
          );
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END;
GO