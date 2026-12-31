CREATE OR REPLACE TABLE
`project-2425d17e-9385-4676-aab.sears_gold.fact_shipments`
AS
SELECT
    s.shipment_id,
    s.order_id,
    o.customer_id,

    DATE(o.order_timestamp) AS order_date,
    DATE(s.shipped_at) AS shipment_date,
    DATE(s.delivered_at) AS delivery_date,

    o.currency,

    s.carrier,
    s.delivery_status,

    s.shipped_at,
    s.delivered_at,

    CASE
        WHEN s.shipped_at IS NOT NULL
         AND s.delivered_at IS NOT NULL
        THEN TIMESTAMP_DIFF(
            s.delivered_at,
            s.shipped_at,
            HOUR
        )
        ELSE NULL
    END AS delivery_duration_hours,

    s.updated_at,

    CURRENT_TIMESTAMP() AS gold_created_at

FROM
`project-2425d17e-9385-4676-aab.sears_silver.shipments_silver` s

INNER JOIN
`project-2425d17e-9385-4676-aab.sears_silver.orders_silver` o
    ON s.order_id = o.order_id;