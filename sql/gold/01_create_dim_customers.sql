CREATE OR REPLACE TABLE
`project-2425d17e-9385-4676-aab.sears_gold.dim_customers`
AS
SELECT
    customer_id,
    customer_name,
    email,
    phone,
    city,
    state,
    region,
    registration_date,
    updated_at,
    is_deleted,
    CURRENT_TIMESTAMP() AS gold_created_at
FROM
`project-2425d17e-9385-4676-aab.sears_silver.customers_silver`;