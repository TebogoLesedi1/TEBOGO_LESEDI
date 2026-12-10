
IF OBJECT_ID('stg.dbo.dwh_fact_brightmart', 'U') IS NULL
BEGIN
    CREATE TABLE stg.dbo.dwh_fact_brightmart
    (
        Sales_ID             INT IDENTITY(1,1) PRIMARY KEY,
        Date_ID              INT NOT NULL,
        Payment_ID           INT NOT NULL,
        Customer_ID          INT NOT NULL,
        Store_ID             INT NOT NULL,
        Product_ID           INT NOT NULL,
        cashier_id           INT NOT NULL,
        supplier_id          INT NOT NULL,
        Transaction_amount   DECIMAL(10,2) NOT NULL,
        Transaction_discount DECIMAL(10,2) NOT NULL,
        Unit_price           DECIMAL(10,2) NOT NULL,
        Cost_price           DECIMAL(10,2) NOT NULL,
        Qty                  DECIMAL(10,2) NOT NULL,
        Line_amount          DECIMAL(10,2) NOT NULL,
        Stock_on_hand        DECIMAL(10,2) NOT NULL,
        Reorder_threshold    INT NOT NULL,
        LoadDate             DATETIME DEFAULT GETDATE()
    );
END;

TRUNCATE TABLE stg.dbo.dwh_fact_brightmart;

INSERT INTO stg.dbo.dwh_fact_brightmart
(
    Date_ID,
    Payment_ID,
    Customer_ID,
    Store_ID,
    Product_ID,
    cashier_id,
    supplier_id,
    Transaction_amount,
    Transaction_discount,
    Unit_price,
    Cost_price,
    Qty,
    Line_amount,
    Stock_on_hand,
    Reorder_threshold
)
SELECT
    ISNULL(d.date_key, 19000101),
    ISNULL(p.payment_ID, 0),
    ISNULL(c.customer_key, 0),
    ISNULL(s.store_key, 0),
    ISNULL(pr.product_key, 0),
    ISNULL(ca.cashier_key, 0),
    ISNULL(su.supplier_key, 0),
    ISNULL(TRY_CONVERT(DECIMAL(10,2), src.Transaction_amount), 0.00),
    ISNULL(TRY_CONVERT(DECIMAL(10,2), src.Transaction_discount), 0.00),
    ISNULL(TRY_CONVERT(DECIMAL(10,2), src.Unit_price), 0.00),
    ISNULL(TRY_CONVERT(DECIMAL(10,2), src.Cost_price), 0.00),
    ISNULL(TRY_CONVERT(DECIMAL(10,2), src.Qty), 0.00),
    ISNULL(TRY_CONVERT(DECIMAL(10,2), src.Line_amount), 0.00),
    ISNULL(TRY_CONVERT(DECIMAL(10,2), src.Stock_on_hand), 0.00),
    ISNULL(TRY_CONVERT(INT, src.Reorder_threshold), 0)
FROM stg.dbo.BrightLearn_Raw_Data src
LEFT JOIN stg.dbo.dwh_dim_date d
    ON d.full_date = COALESCE(
        TRY_CONVERT(DATE, LTRIM(RTRIM(src.Transaction_Date)), 103),
        TRY_CONVERT(DATE, LTRIM(RTRIM(src.Transaction_Date)))
    )
LEFT JOIN stg.dbo.stg_dim_payment_method p
    ON LOWER(LTRIM(RTRIM(p.payment_method))) = LOWER(COALESCE(NULLIF(LTRIM(RTRIM(src.Payment_Method)), ''), 'unknown'))
LEFT JOIN stg.dbo.dwh_dim_customers c
    ON LOWER(LTRIM(RTRIM(c.customer_email))) = LOWER(COALESCE(NULLIF(LTRIM(RTRIM(src.Customer_email)), ''), 'unknown@brightmart.co.za'))
LEFT JOIN stg.dbo.dwh_dim_stores s
    ON LOWER(LTRIM(RTRIM(s.store_name))) = LOWER(COALESCE(NULLIF(LTRIM(RTRIM(src.Store_Name)), ''), 'unknown'))
LEFT JOIN stg.dbo.dwh_dim_product pr
    ON LOWER(LTRIM(RTRIM(pr.sku))) = LOWER(COALESCE(NULLIF(LTRIM(RTRIM(src.Sku)), ''), 'unknown'))
LEFT JOIN stg.dbo.dwh_dim_cashier ca
    ON LOWER(LTRIM(RTRIM(ca.cashier_name))) = LOWER(COALESCE(NULLIF(LTRIM(RTRIM(src.cashier_name)), ''), 'unknown'))
LEFT JOIN stg.dbo.dwh_dim_supplier su
    ON LOWER(LTRIM(RTRIM(su.supplier_name))) = LOWER(COALESCE(NULLIF(LTRIM(RTRIM(src.Supplier)), ''), 'unknown'));

SELECT COUNT(*) AS loaded_fact_rows
FROM stg.dbo.dwh_fact_brightmart;

SELECT TOP 20 *
FROM stg.dbo.dwh_fact_brightmart;

