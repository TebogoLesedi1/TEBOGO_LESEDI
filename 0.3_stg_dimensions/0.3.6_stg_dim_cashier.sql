IF OBJECT_ID('dbo.stg_dim_cashier', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.stg_dim_cashier
    (
        supplier_key INT IDENTITY(1,1) PRIMARY KEY,
        supplier_name VARCHAR(150) NOT NULL UNIQUE,
        created_at DATETIME2 DEFAULT SYSDATETIME(),
        updated_at DATETIME2 DEFAULT SYSDATETIME()
    );
END;
GO