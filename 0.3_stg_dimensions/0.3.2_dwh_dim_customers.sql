USE dwh;
GO

IF OBJECT_ID('dbo.dwh_dim_customer', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.dwh_dim_customer
    (
        customer_key          INT IDENTITY(1,1) PRIMARY KEY,
        customer_email        VARCHAR(255) NOT NULL UNIQUE,
        customer_first_name   VARCHAR(100),
        customer_last_name    VARCHAR(100),
        customer_phone        VARCHAR(20),
        customer_city         VARCHAR(100),
        customer_province     VARCHAR(100),
        customer_loyalty_tier VARCHAR(50),
        customer_since        DATE,
        created_at            DATETIME2 DEFAULT SYSUTCDATETIME(),
        updated_at            DATETIME2 DEFAULT SYSUTCDATETIME()
    );
END;
GO

USE dwh;
GO

CREATE OR ALTER PROCEDURE dbo.usp_LoadDimCustomer
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DROP TABLE IF EXISTS #CustomerData;

    BEGIN TRY
        BEGIN TRANSACTION;

        -- Clean staging data and deduplicate by normalized email
        WITH CustomerData AS
        (
            SELECT
                LOWER(LTRIM(RTRIM(customer_email)))             AS customer_email,
                NULLIF(LTRIM(RTRIM(customer_first_name)), '')   AS customer_first_name,
                NULLIF(LTRIM(RTRIM(customer_last_name)), '')    AS customer_last_name,
                NULLIF(LTRIM(RTRIM(customer_phone)), '')        AS customer_phone,
                NULLIF(LTRIM(RTRIM(customer_city)), '')         AS customer_city,
                NULLIF(LTRIM(RTRIM(customer_province)), '')     AS customer_province,
                NULLIF(LTRIM(RTRIM(customer_loyalty_tier)), '') AS customer_loyalty_tier,
                customer_since,
                ROW_NUMBER() OVER (
                    PARTITION BY LOWER(LTRIM(RTRIM(customer_email)))
                    ORDER BY customer_since DESC
                ) AS row_num
            FROM stg.dbo.stg_dim_customers
            WHERE NULLIF(LTRIM(RTRIM(customer_email)), '') IS NOT NULL
        )
        SELECT
            customer_email,
            customer_first_name,
            customer_last_name,
            customer_phone,
            customer_city,
            customer_province,
            customer_loyalty_tier,
            customer_since
        INTO #CustomerData
        FROM CustomerData
        WHERE row_num = 1;

        -- Update existing customers only when at least one attribute changed
        UPDATE target
        SET
            target.customer_first_name   = source.customer_first_name,
            target.customer_last_name    = source.customer_last_name,
            target.customer_phone        = source.customer_phone,
            target.customer_city         = source.customer_city,
            target.customer_province     = source.customer_province,
            target.customer_loyalty_tier = source.customer_loyalty_tier,
            target.customer_since        = source.customer_since,
            target.updated_at            = SYSUTCDATETIME()
        FROM dbo.dwh_dim_customer AS target
        INNER JOIN #CustomerData AS source
            ON target.customer_email = source.customer_email
        WHERE EXISTS
        (
            SELECT
                target.customer_first_name,
                target.customer_last_name,
                target.customer_phone,
                target.customer_city,
                target.customer_province,
                target.customer_loyalty_tier,
                target.customer_since
            EXCEPT
            SELECT
                source.customer_first_name,
                source.customer_last_name,
                source.customer_phone,
                source.customer_city,
                source.customer_province,
                source.customer_loyalty_tier,
                source.customer_since
        );

        DECLARE @UpdatedRows INT = @@ROWCOUNT;

        -- Insert new customers
        INSERT INTO dbo.dwh_dim_customer
        (
            customer_email,
            customer_first_name,
            customer_last_name,
            customer_phone,
            customer_city,
            customer_province,
            customer_loyalty_tier,
            customer_since
        )
        SELECT
            source.customer_email,
            source.customer_first_name,
            source.customer_last_name,
            source.customer_phone,
            source.customer_city,
            source.customer_province,
            source.customer_loyalty_tier,
            source.customer_since
        FROM #CustomerData AS source
        WHERE NOT EXISTS
        (
            SELECT 1
            FROM dbo.dwh_dim_customer AS target
            WHERE target.customer_email = source.customer_email
        );

        DECLARE @InsertedRows INT = @@ROWCOUNT;

        DROP TABLE #CustomerData;

        COMMIT TRANSACTION;

        SELECT
            @InsertedRows AS inserted_rows,
            @UpdatedRows  AS updated_rows,
            'Success'     AS load_status;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        THROW;
    END CATCH
END;
GO

EXEC dbo.usp_LoadDimCustomer;
GO