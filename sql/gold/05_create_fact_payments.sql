CREATE OR REPLACE TABLE
`project-2425d17e-9385-4676-aab.sears_gold.fact_payments`
AS
SELECT
    p.payment_id,
    p.order_id,
    o.customer_id,

    DATE(p.transaction_timestamp) AS payment_date,

    o.currency,
    o.order_status,

    p.attempt_number,
    p.payment_method,
    p.payment_amount,
    p.payment_status,

    CASE
        WHEN p.payment_status = 'SUCCESS'
        THEN p.payment_amount
        ELSE 0
    END AS collected_amount,

    p.transaction_timestamp,
    p.updated_at,

    CURRENT_TIMESTAMP() AS gold_created_at

FROM
`project-2425d17e-9385-4676-aab.sears_silver.payments_silver` p

INNER JOIN
`project-2425d17e-9385-4676-aab.sears_silver.orders_silver` o
    ON p.order_id = o.order_id;