CREATE OR REPLACE TABLE
`project-2425d17e-9385-4676-aab.sears_gold.dim_products`
AS
SELECT
    product_id,
    product_name,
    category,
    brand,
    list_price,
    is_active,
    updated_at,
    CURRENT_TIMESTAMP() AS gold_created_at
FROM
`project-2425d17e-9385-4676-aab.sears_silver.products_silver`;