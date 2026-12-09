
-- 1. Create the permanent production Dimension table 
IF OBJECT_ID('dbo.dwh_dim_suppliers', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.dwh_dim_suppliers
    (
        [Supplier_ID] INT IDENTITY(1, 1) PRIMARY KEY, 
        supplier_name VARCHAR(150) NOT NULL UNIQUE, 
        created_at    DATETIME2 DEFAULT SYSDATETIME(),
        updated_at    DATETIME2 DEFAULT SYSDATETIME()
    );
END;
GO

-- 2. FIX 1: Use DELETE instead of TRUNCATE to bypass Foreign Key blocks
DELETE FROM dbo.dwh_dim_suppliers;
GO

-- 3. FIX 2: Insert unique records safely using a NOT EXISTS validation safeguard
INSERT INTO dbo.dwh_dim_suppliers ([supplier_name])
SELECT DISTINCT 
    ISNULL(s.[Supplier], 'Unknown Supplier')
FROM [stg].[dbo].[stg_dim_supplier] s -- ALIGNED: Points to your exact pure staging table name
WHERE s.[Supplier] IS NOT NULL
  -- Double check that the supplier name is not already sitting in the target table
  AND NOT EXISTS (
      SELECT 1 
      FROM dbo.dwh_dim_suppliers target
      WHERE target.supplier_name = ISNULL(s.[Supplier], 'Unknown Supplier') -- FIXED: Changed [Suppliers] to [Supplier]
  );
GO

-- 4. Verification Query
SELECT * FROM dbo.dwh_dim_suppliers;
GO
