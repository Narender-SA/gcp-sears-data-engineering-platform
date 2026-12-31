CREATE OR REPLACE TABLE
`project-2425d17e-9385-4676-aab.sears_gold.fact_orders`
AS

WITH item_summary AS (
    SELECT
        order_id,

        SUM(
            quantity * unit_price_at_purchase
        ) AS gross_sales,

        SUM(
            quantity * unit_price_at_purchase
            * discount_percent / 100
        ) AS discount_amount,

        SUM(
            quantity * unit_price_at_purchase
            * (1 - discount_percent / 100)
        ) AS net_item_sales,

        COUNT(*) AS order_item_count,
        SUM(quantity) AS total_quantity

    FROM
    `project-2425d17e-9385-4676-aab.sears_silver.order_items_silver`

    GROUP BY order_id
),

payment_summary AS (
    SELECT
        order_id,

        SUM(
            IF(payment_status = 'SUCCESS',
               payment_amount, 0)
        ) AS successful_payment_amount,

        COUNTIF(payment_status = 'SUCCESS')
            AS successful_payment_attempts,

        COUNTIF(payment_status = 'FAILED')
            AS failed_payment_attempts

    FROM
    `project-2425d17e-9385-4676-aab.sears_silver.payments_silver`

    GROUP BY order_id
),

refund_summary AS (
    SELECT
        order_id,

        SUM(
            IF(refund_status = 'SUCCESS',
               refund_amount, 0)
        ) AS successful_refund_amount,

        COUNTIF(refund_status = 'SUCCESS')
            AS successful_refund_count,

        COUNTIF(refund_status = 'FAILED')
            AS failed_refund_count

    FROM
    `project-2425d17e-9385-4676-aab.sears_silver.refunds_silver`

    GROUP BY order_id
),

shipment_summary AS (
    SELECT
        order_id,
        COUNT(*) AS shipment_count,

        COUNTIF(delivery_status = 'SHIPPED')
            AS shipped_count,

        COUNTIF(delivery_status = 'IN_TRANSIT')
            AS in_transit_count,

        COUNTIF(delivery_status = 'DELIVERED')
            AS delivered_count,

        MAX(shipped_at) AS latest_shipped_at,
        MAX(delivered_at) AS latest_delivered_at

    FROM
    `project-2425d17e-9385-4676-aab.sears_silver.shipments_silver`

    GROUP BY order_id
)

SELECT
    o.order_id,
    o.customer_id,
    o.order_timestamp,
    DATE(o.order_timestamp) AS order_date,
    o.order_status,
    o.shipping_city,
    o.shipping_state,
    o.region,
    o.currency,
    o.is_deleted,

    COALESCE(i.gross_sales, 0) AS gross_sales,
    COALESCE(i.discount_amount, 0) AS discount_amount,
    COALESCE(i.net_item_sales, 0) AS net_item_sales,

    CASE
        WHEN o.order_status = 'CANCELLED' THEN 0
        ELSE COALESCE(i.net_item_sales, 0)
    END AS sales_eligible_net_amount,

    COALESCE(i.order_item_count, 0) AS order_item_count,
    COALESCE(i.total_quantity, 0) AS total_quantity,

    COALESCE(p.successful_payment_amount, 0)
        AS successful_payment_amount,

    COALESCE(p.successful_payment_attempts, 0)
        AS successful_payment_attempts,

    COALESCE(p.failed_payment_attempts, 0)
        AS failed_payment_attempts,

    COALESCE(r.successful_refund_amount, 0)
        AS successful_refund_amount,

    COALESCE(r.successful_refund_count, 0)
        AS successful_refund_count,

    COALESCE(r.failed_refund_count, 0)
        AS failed_refund_count,

    COALESCE(p.successful_payment_amount, 0)
      - COALESCE(r.successful_refund_amount, 0)
        AS net_collected_revenue,

    COALESCE(s.shipment_count, 0) AS shipment_count,
    COALESCE(s.shipped_count, 0) AS shipped_count,
    COALESCE(s.in_transit_count, 0) AS in_transit_count,
    COALESCE(s.delivered_count, 0) AS delivered_count,

    s.latest_shipped_at,
    s.latest_delivered_at,

    o.created_at,
    o.updated_at,

    CURRENT_TIMESTAMP() AS gold_created_at

FROM
`project-2425d17e-9385-4676-aab.sears_silver.orders_silver` o

LEFT JOIN item_summary i
    ON o.order_id = i.order_id

LEFT JOIN payment_summary p
    ON o.order_id = p.order_id

LEFT JOIN refund_summary r
    ON o.order_id = r.order_id

LEFT JOIN shipment_summary s
    ON o.order_id = s.order_id;