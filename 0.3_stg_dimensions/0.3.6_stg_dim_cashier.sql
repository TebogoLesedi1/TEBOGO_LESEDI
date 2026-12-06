USE stg;
GO

IF OBJECT_ID('dbo.stg_dim_cashier', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.stg_dim_cashier
    (
        cashier_key  INT IDENTITY(1,1) PRIMARY KEY,
        cashier_name VARCHAR(150) NOT NULL UNIQUE,
        created_at   DATETIME2 DEFAULT SYSUTCDATETIME(),
        updated_at   DATETIME2 DEFAULT SYSUTCDATETIME()
    );
END;
GO