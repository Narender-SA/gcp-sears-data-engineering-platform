
CREATE OR REPLACE TABLE
`project-2425d17e-9385-4676-aab.sears_gold.agg_daily_sales`
AS

-- 1. Aggregate sales independently
WITH sales AS (

    SELECT
        order_date AS business_date,
        currency,

        -- Exclude cancelled orders from sales metrics
        SUM(
            IF(order_status = 'CANCELLED', 0, gross_sales)
        ) AS gross_sales,

        SUM(
            IF(order_status = 'CANCELLED', 0, discount_amount)
        ) AS discount_amount,

        SUM(sales_eligible_net_amount)
            AS net_sales,

        COUNTIF(order_status != 'CANCELLED')
            AS order_count

    FROM
    `project-2425d17e-9385-4676-aab.sears_gold.fact_orders`

    WHERE is_deleted = FALSE

    GROUP BY
        business_date,
        currency
),

-- 2. Aggregate successful and failed payments
payments AS (

    SELECT
        payment_date AS business_date,
        currency,

        SUM(collected_amount) AS collected_revenue,

        COUNTIF(payment_status = 'SUCCESS')
            AS successful_payment_count,

        COUNTIF(payment_status = 'FAILED')
            AS failed_payment_count

    FROM
    `project-2425d17e-9385-4676-aab.sears_gold.fact_payments`

    GROUP BY
        business_date,
        currency
),

-- 3. Aggregate successful and failed refunds
refunds AS (

    SELECT
        refund_date AS business_date,
        currency,

        SUM(successful_refund_amount)
            AS refund_amount,

        COUNTIF(refund_status = 'SUCCESS')
            AS successful_refund_count,

        COUNTIF(refund_status = 'FAILED')
            AS failed_refund_count

    FROM
    `project-2425d17e-9385-4676-aab.sears_gold.fact_refunds`

    GROUP BY
        business_date,
        currency
),

-- 4. Combine independent daily aggregations
combined AS (

    SELECT

        COALESCE(
            s.business_date,
            p.business_date,
            r.business_date
        ) AS business_date,

        COALESCE(
            s.currency,
            p.currency,
            r.currency
        ) AS currency,

        COALESCE(s.gross_sales, 0)
            AS gross_sales,

        COALESCE(s.discount_amount, 0)
            AS discount_amount,

        COALESCE(s.net_sales, 0)
            AS net_sales,

        COALESCE(s.order_count, 0)
            AS order_count,

        COALESCE(p.collected_revenue, 0)
            AS collected_revenue,

        COALESCE(p.successful_payment_count, 0)
            AS successful_payment_count,

        COALESCE(p.failed_payment_count, 0)
            AS failed_payment_count,

        COALESCE(r.refund_amount, 0)
            AS refund_amount,

        COALESCE(r.successful_refund_count, 0)
            AS successful_refund_count,

        COALESCE(r.failed_refund_count, 0)
            AS failed_refund_count

    FROM sales s

    FULL OUTER JOIN payments p

        ON s.business_date = p.business_date
       AND s.currency = p.currency

    FULL OUTER JOIN refunds r

        ON COALESCE(s.business_date, p.business_date)
            = r.business_date

       AND COALESCE(s.currency, p.currency)
            = r.currency
)

-- 5. Final daily business metrics
SELECT

    business_date,
    currency,

    gross_sales,
    discount_amount,
    net_sales,
    order_count,

    collected_revenue,
    successful_payment_count,
    failed_payment_count,

    refund_amount,
    successful_refund_count,
    failed_refund_count,

    collected_revenue - refund_amount
        AS net_collected_revenue,

    CURRENT_TIMESTAMP() AS gold_created_at

FROM combined;
