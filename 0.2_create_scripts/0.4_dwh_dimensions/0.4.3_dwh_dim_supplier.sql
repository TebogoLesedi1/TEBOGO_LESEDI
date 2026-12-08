USE dwh;
GO

IF OBJECT_ID('dbo.dwh_dim_supplier', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.dwh_dim_supplier
    (
        supplier_key  INT IDENTITY(1,1) PRIMARY KEY,
        supplier_name VARCHAR(150) NOT NULL UNIQUE,
        created_at    DATETIME2 DEFAULT SYSUTCDATETIME(),
        updated_at    DATETIME2 DEFAULT SYSUTCDATETIME()
    );
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_LoadDimSupplier
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        -- Insert new suppliers from staging
        INSERT INTO dbo.dwh_dim_supplier
        (
            supplier_name
        )
        SELECT DISTINCT
            LTRIM(RTRIM(s.supplier_name)) AS supplier_name
        FROM stg.dbo.stg_dim_supplier AS s
        WHERE NULLIF(LTRIM(RTRIM(s.supplier_name)), '') IS NOT NULL
          AND NOT EXISTS
          (
              SELECT 1
              FROM dbo.dwh_dim_supplier AS d
              WHERE d.supplier_name = LTRIM(RTRIM(s.supplier_name))
          );
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END;
GO

EXEC dbo.usp_LoadDimSupplier;
GO