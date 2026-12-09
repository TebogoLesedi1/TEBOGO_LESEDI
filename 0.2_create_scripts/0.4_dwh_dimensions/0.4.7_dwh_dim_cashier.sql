
-- 1. Create the permanent production Dimension table
IF OBJECT_ID('dbo.dwh_dim_cashiers', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.dwh_dim_cashiers
    (
        cashier_ID INT IDENTITY(1, 1) PRIMARY KEY,
        cashier_name VARCHAR(150) NOT NULL UNIQUE, 
        created_at   DATETIME2 DEFAULT SYSDATETIME(),
        updated_at   DATETIME2 DEFAULT SYSDATETIME()
    );
END;

-- 2. Clear out existing data safely (Allows execution even with Foreign Key links)
DELETE FROM dbo.dwh_dim_cashier;

-- 3. Extract, clean, and insert only unique records safely
INSERT INTO dbo.dwh_dim_cashiers (
    [cashier_name]
)
SELECT DISTINCT 
    ISNULL(c.[cashier_name], 'Unknown Cashier')
FROM [stg].[dbo].[stg_dim_cashier] c
WHERE c.[cashier_name] IS NOT NULL
  -- Safeguard constraint check to completely eliminate duplicate collisions
  AND NOT EXISTS (
      SELECT 1 
      FROM dbo.dwh_dim_cashiers target
      WHERE target.cashier_name = ISNULL(c.[cashier_name], 'Unknown Cashier')
  );

-- 4. Verification Query
SELECT * FROM dbo.dwh_dim_cashiers;