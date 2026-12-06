USE stg;
GO

IF OBJECT_ID('dbo.stg_dim_date', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.stg_dim_date
    (
        date_key INT NOT NULL PRIMARY KEY,
        full_date DATE NOT NULL UNIQUE,
        day INT,
        month INT,
        month_name VARCHAR(20),
        quarter INT,
        year INT,
        day_of_week INT,
        day_name VARCHAR(20),
        week_number INT,
        is_weekend BIT
    );
END;
GO