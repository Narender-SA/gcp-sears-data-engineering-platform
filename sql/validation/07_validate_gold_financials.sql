
-- 07_validate_gold_financials.sql
-- Purpose: Reconcile order-level Gold financials
-- against order-item, payment and refund detail tables.

WITH item_check AS (
    SELECT
        order_id,
        SUM(gross_sales) AS gross_sales,
        SUM(discount_amount) AS discount_amount,
        SUM(net_item_sales) AS net_item_sales,
        SUM(sales_eligible_net_amount) AS eligible_net_sales
    FROM `project-2425d17e-9385-4676-aab.sears_gold.fact_order_items`
    GROUP BY order_id
),

payment_check AS (
    SELECT
        order_id,
        SUM(collected_amount) AS collected_amount
    FROM `project-2425d17e-9385-4676-aab.sears_gold.fact_payments`
    GROUP BY order_id
),

refund_check AS (
    SELECT
        order_id,
        SUM(successful_refund_amount) AS refund_amount
    FROM `project-2425d17e-9385-4676-aab.sears_gold.fact_refunds`
    GROUP BY order_id
)

SELECT
    f.order_id,

    f.gross_sales,
    COALESCE(i.gross_sales, 0) AS detail_gross_sales,

    f.discount_amount,
    COALESCE(i.discount_amount, 0) AS detail_discount_amount,

    f.net_item_sales,
    COALESCE(i.net_item_sales, 0) AS detail_net_item_sales,

    f.sales_eligible_net_amount,
    COALESCE(i.eligible_net_sales, 0) AS detail_eligible_net_sales,

    f.successful_payment_amount,
    COALESCE(p.collected_amount, 0) AS detail_collected_amount,

    f.successful_refund_amount,
    COALESCE(r.refund_amount, 0) AS detail_refund_amount

FROM `project-2425d17e-9385-4676-aab.sears_gold.fact_orders` f

LEFT JOIN item_check i
    ON f.order_id = i.order_id

LEFT JOIN payment_check p
    ON f.order_id = p.order_id

LEFT JOIN refund_check r
    ON f.order_id = r.order_id

WHERE
       ABS(f.gross_sales - COALESCE(i.gross_sales, 0)) > 0.01
    OR ABS(f.discount_amount - COALESCE(i.discount_amount, 0)) > 0.01
    OR ABS(f.net_item_sales - COALESCE(i.net_item_sales, 0)) > 0.01
    OR ABS(f.sales_eligible_net_amount - COALESCE(i.eligible_net_sales, 0)) > 0.01
    OR ABS(f.successful_payment_amount - COALESCE(p.collected_amount, 0)) > 0.01
    OR ABS(f.successful_refund_amount - COALESCE(r.refund_amount, 0)) > 0.01;
