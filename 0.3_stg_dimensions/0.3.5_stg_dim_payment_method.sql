IF OBJECT_ID('dbo.stg_dim_payment_method', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.stg_dim_payment_method
    (
        payment_method_key INT IDENTITY(1,1) PRIMARY KEY,
        payment_method VARCHAR(50) NOT NULL UNIQUE
    );
END;
GO