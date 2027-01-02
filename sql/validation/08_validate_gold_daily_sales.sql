
-- 08_validate_gold_daily_sales.sql
-- Purpose: Reconcile daily Gold aggregates against Gold fact tables.

WITH daily_sales_check AS (
    SELECT
        order_date AS business_date,
        currency,

        SUM(
            CASE
                WHEN order_status != 'CANCELLED'
                     AND is_deleted = FALSE
                THEN gross_sales
                ELSE 0
            END
        ) AS gross_sales,

        SUM(
            CASE
                WHEN order_status != 'CANCELLED'
                     AND is_deleted = FALSE
                THEN discount_amount
                ELSE 0
            END
        ) AS discount_amount,

        SUM(sales_eligible_net_amount) AS net_sales,

        COUNTIF(
            order_status != 'CANCELLED'
            AND is_deleted = FALSE
        ) AS order_count

    FROM `project-2425d17e-9385-4676-aab.sears_gold.fact_orders`
    GROUP BY business_date, currency
),

daily_payment_check AS (
    SELECT
        payment_date AS business_date,
        currency,
        SUM(collected_amount) AS collected_revenue
    FROM `project-2425d17e-9385-4676-aab.sears_gold.fact_payments`
    GROUP BY business_date, currency
),

daily_refund_check AS (
    SELECT
        refund_date AS business_date,
        currency,
        SUM(successful_refund_amount) AS refund_amount
    FROM `project-2425d17e-9385-4676-aab.sears_gold.fact_refunds`
    GROUP BY business_date, currency
),

expected_daily_sales AS (
    SELECT
        COALESCE(s.business_date, p.business_date, r.business_date)
            AS business_date,
        COALESCE(s.currency, p.currency, r.currency) AS currency,

        COALESCE(s.gross_sales, 0) AS gross_sales,
        COALESCE(s.discount_amount, 0) AS discount_amount,
        COALESCE(s.net_sales, 0) AS net_sales,
        COALESCE(s.order_count, 0) AS order_count,

        COALESCE(p.collected_revenue, 0) AS collected_revenue,
        COALESCE(r.refund_amount, 0) AS refund_amount,

        COALESCE(p.collected_revenue, 0)
            - COALESCE(r.refund_amount, 0)
            AS net_collected_revenue

    FROM daily_sales_check s

    FULL OUTER JOIN daily_payment_check p
        ON s.business_date = p.business_date
       AND s.currency = p.currency

    FULL OUTER JOIN daily_refund_check r
        ON COALESCE(s.business_date, p.business_date) = r.business_date
       AND COALESCE(s.currency, p.currency) = r.currency
)

SELECT
    COALESCE(a.business_date, e.business_date) AS business_date,
    COALESCE(a.currency, e.currency) AS currency,

    a.gross_sales AS actual_gross_sales,
    e.gross_sales AS expected_gross_sales,

    a.discount_amount AS actual_discount_amount,
    e.discount_amount AS expected_discount_amount,

    a.net_sales AS actual_net_sales,
    e.net_sales AS expected_net_sales,

    a.order_count AS actual_order_count,
    e.order_count AS expected_order_count,

    a.collected_revenue AS actual_collected_revenue,
    e.collected_revenue AS expected_collected_revenue,

    a.refund_amount AS actual_refund_amount,
    e.refund_amount AS expected_refund_amount,

    a.net_collected_revenue AS actual_net_collected_revenue,
    e.net_collected_revenue AS expected_net_collected_revenue

FROM `project-2425d17e-9385-4676-aab.sears_gold.agg_daily_sales` a

FULL OUTER JOIN expected_daily_sales e
    ON a.business_date = e.business_date
   AND a.currency = e.currency

WHERE
       a.business_date IS NULL
    OR e.business_date IS NULL
    OR ABS(COALESCE(a.gross_sales, 0) - e.gross_sales) > 0.01
    OR ABS(COALESCE(a.discount_amount, 0) - e.discount_amount) > 0.01
    OR ABS(COALESCE(a.net_sales, 0) - e.net_sales) > 0.01
    OR COALESCE(a.order_count, 0) != e.order_count
    OR ABS(COALESCE(a.collected_revenue, 0) - e.collected_revenue) > 0.01
    OR ABS(COALESCE(a.refund_amount, 0) - e.refund_amount) > 0.01
    OR ABS(COALESCE(a.net_collected_revenue, 0) - e.net_collected_revenue) > 0.01;
