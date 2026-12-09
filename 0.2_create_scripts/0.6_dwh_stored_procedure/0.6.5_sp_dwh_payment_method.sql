CREATE PROCEDURE dbo.sp_dwh_dim_payment_method
AS
BEGIN
-- 1. Create the permanent production Dimension table
IF OBJECT_ID('dbo.dwh_dim_payment_method', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.dwh_dim_payment_method
    (
        payment_method_key INT IDENTITY(1,1) PRIMARY KEY, -- True surrogate key for your DWH
        payment_method     VARCHAR(50) NOT NULL UNIQUE,   -- Enforces data integrity
        created_at         DATETIME2 DEFAULT SYSDATETIME(),
        updated_at         DATETIME2 DEFAULT SYSDATETIME()
    );
END;

-- 2. Clear out existing data safely (Bypasses Foreign Key blocks)
DELETE FROM dbo.dwh_dim_payment_method;

-- 3. Extract, clean, and insert only unique records safely
INSERT INTO dbo.dwh_dim_payment_method (
    [payment_method]
)
SELECT DISTINCT 
    ISNULL(p.[payment_method], 'Unknown Method')
FROM [stg].[dbo].[stg_dim_payment_method] p
WHERE p.[payment_method] IS NOT NULL
  -- Safeguard check to protect the UNIQUE constraint from duplicate collisions
  AND NOT EXISTS (
      SELECT 1 
      FROM dbo.dwh_dim_payment_method target
      WHERE target.payment_method = ISNULL(p.[payment_method], 'Unknown Method')
  );


-- 4. Verification Query
SELECT * FROM dbo.dwh_dim_payment_method;


END;