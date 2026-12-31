CREATE OR REPLACE TABLE
`project-2425d17e-9385-4676-aab.sears_gold.fact_refunds`
AS
SELECT
    r.refund_id,
    r.order_id,
    r.payment_id,

    o.customer_id,
    DATE(r.refund_timestamp) AS refund_date,

    o.currency,
    o.order_status,

    r.refund_amount,
    r.refund_reason,
    r.refund_status,

    CASE
        WHEN r.refund_status = 'SUCCESS'
        THEN r.refund_amount
        ELSE 0
    END AS successful_refund_amount,

    r.refund_timestamp,
    r.updated_at,

    CURRENT_TIMESTAMP() AS gold_created_at

FROM
`project-2425d17e-9385-4676-aab.sears_silver.refunds_silver` r

INNER JOIN
`project-2425d17e-9385-4676-aab.sears_silver.orders_silver` o
    ON r.order_id = o.order_id;