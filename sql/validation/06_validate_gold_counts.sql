SELECT 'dim_customers' AS table_name,
       COUNT(*) AS record_count
FROM `project-2425d17e-9385-4676-aab.sears_gold.dim_customers`

UNION ALL

SELECT 'dim_products', COUNT(*)
FROM `project-2425d17e-9385-4676-aab.sears_gold.dim_products`

UNION ALL

SELECT 'fact_orders', COUNT(*)
FROM `project-2425d17e-9385-4676-aab.sears_gold.fact_orders`

UNION ALL

SELECT 'fact_order_items', COUNT(*)
FROM `project-2425d17e-9385-4676-aab.sears_gold.fact_order_items`

UNION ALL

SELECT 'fact_payments', COUNT(*)
FROM `project-2425d17e-9385-4676-aab.sears_gold.fact_payments`

UNION ALL

SELECT 'fact_refunds', COUNT(*)
FROM `project-2425d17e-9385-4676-aab.sears_gold.fact_refunds`

UNION ALL

SELECT 'fact_shipments', COUNT(*)
FROM `project-2425d17e-9385-4676-aab.sears_gold.fact_shipments`

UNION ALL

SELECT 'agg_daily_sales', COUNT(*)
FROM `project-2425d17e-9385-4676-aab.sears_gold.agg_daily_sales`

ORDER BY table_name;