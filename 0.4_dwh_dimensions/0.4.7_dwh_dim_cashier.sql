USE dwh;
GO

IF OBJECT_ID('dbo.dwh_dim_cashier', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.dwh_dim_cashier
    (
        cashier_key  INT IDENTITY(1,1) PRIMARY KEY,
        cashier_name VARCHAR(150) NOT NULL UNIQUE,
        created_at   DATETIME2 DEFAULT SYSUTCDATETIME(),
        updated_at   DATETIME2 DEFAULT SYSUTCDATETIME()
    );
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_LoadDimCashier
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        INSERT INTO dbo.dwh_dim_cashier
        (
            cashier_name
        )
        SELECT DISTINCT
            LTRIM(RTRIM(s.cashier_name)) AS cashier_name
        FROM stg.dbo.stg_dim_cashier AS s
        WHERE NULLIF(LTRIM(RTRIM(s.cashier_name)), '') IS NOT NULL
          AND NOT EXISTS
          (
              SELECT 1
              FROM dbo.dwh_dim_cashier AS d
              WHERE d.cashier_name = LTRIM(RTRIM(s.cashier_name))
          );
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END;
GO

EXEC dbo.usp_LoadDimCashier;
GO