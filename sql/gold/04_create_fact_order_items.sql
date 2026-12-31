
CREATE OR REPLACE TABLE
`project-2425d17e-9385-4676-aab.sears_gold.fact_order_items`
AS

SELECT
    oi.order_item_id,
    oi.order_id,
    o.customer_id,
    oi.product_id,

    DATE(o.order_timestamp) AS order_date,
    o.currency,
    o.order_status,

    oi.quantity,
    oi.unit_price_at_purchase,
    oi.discount_percent,

    -- Gross sales before discount
    oi.quantity * oi.unit_price_at_purchase
        AS gross_sales,

    -- Discount amount
    oi.quantity * oi.unit_price_at_purchase
        * oi.discount_percent / 100
        AS discount_amount,

    -- Net item sales after discount
    oi.quantity * oi.unit_price_at_purchase
        * (1 - oi.discount_percent / 100)
        AS net_item_sales,

    -- Exclude cancelled and soft-deleted orders from eligible sales
    CASE
        WHEN o.order_status = 'CANCELLED'
             OR o.is_deleted = TRUE
        THEN 0
        ELSE
            oi.quantity * oi.unit_price_at_purchase
            * (1 - oi.discount_percent / 100)
    END AS sales_eligible_net_amount,

    oi.updated_at,

    CURRENT_TIMESTAMP() AS gold_created_at

FROM
`project-2425d17e-9385-4676-aab.sears_silver.order_items_silver` oi

INNER JOIN
`project-2425d17e-9385-4676-aab.sears_silver.orders_silver` o
    ON oi.order_id = o.order_id;
