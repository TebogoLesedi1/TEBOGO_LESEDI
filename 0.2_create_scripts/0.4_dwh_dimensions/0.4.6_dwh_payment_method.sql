USE dwh;
GO

IF OBJECT_ID('dbo.dwh_dim_payment_method', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.dwh_dim_payment_method
    (
        payment_method_key INT IDENTITY(1,1) PRIMARY KEY,
        payment_method     VARCHAR(50) NOT NULL UNIQUE,
        created_at         DATETIME2 DEFAULT SYSUTCDATETIME()
    );
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_LoadDimPaymentMethod
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        INSERT INTO dbo.dwh_dim_payment_method
        (
            payment_method
        )
        SELECT DISTINCT
            LTRIM(RTRIM(s.payment_method)) AS payment_method
        FROM stg.dbo.stg_dim_payment_method AS s
        WHERE NULLIF(LTRIM(RTRIM(s.payment_method)), '') IS NOT NULL
          AND NOT EXISTS
          (
              SELECT 1
              FROM dbo.dwh_dim_payment_method AS d
              WHERE d.payment_method = LTRIM(RTRIM(s.payment_method))
          );
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END;
GO