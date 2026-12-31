# Gold Layer Design — SEARS E-commerce Data Engineering Platform

## 1. Purpose

The Gold layer transforms validated Silver datasets into business-ready analytical tables for reporting, business intelligence and decision-making.

The implementation follows dimensional modelling principles using fact and dimension tables.

## 2. Source

The Gold layer reads from the following BigQuery Silver tables:

- customers_silver
- products_silver
- orders_silver
- order_items_silver
- payments_silver
- shipments_silver
- refunds_silver
- order_events_silver

## 3. Gold Tables

### Dimension tables

- dim_customers: One record per customer.
- dim_products: One record per product.

### Fact tables

- fact_orders: One record per order, with independently aggregated item, payment, refund and shipment metrics.
- fact_order_items: One record per order item.
- fact_payments: One record per payment attempt.
- fact_refunds: One record per refund.
- fact_shipments: One record per shipment.

### Aggregation table

- agg_daily_sales: One record per business date and currency.

## 4. Business Rules

### Sales calculations

Gross sales = Quantity × Unit Price at Purchase

Discount Amount = Gross Sales × Discount Percentage / 100

Net Item Sales = Gross Sales − Discount Amount

Cancelled and soft-deleted orders are excluded from eligible sales.

### Payment calculations

Only SUCCESS payments contribute to collected revenue.

FAILED payment attempts are retained for operational analysis but excluded from collections.

### Refund calculations

Only SUCCESS refunds are deducted from collected revenue.

FAILED refunds remain available for analysis but are excluded from refund totals.

### Net collected revenue

Net Collected Revenue = Successful Payments − Successful Refunds

### Currency handling

Payment and refund source tables do not contain currency columns. Currency is inherited from the associated order.

Daily aggregation retains separate currency groups to prevent incorrect cross-currency totals.

## 5. One-to-Many Join Handling

Orders can have multiple order items, payment attempts, refunds and shipments.

Directly joining all child tables can multiply records and inflate financial metrics.

To avoid this, child datasets are independently aggregated by order_id before joining to the order-level fact table.

Detailed fact tables preserve the original child-level grain.

## 6. Data Quality and Validation

Gold validation includes:

- Record count checks.
- Financial reconciliation between order and detail facts.
- Primary-key uniqueness checks.
- Business metric verification.
- Currency-level aggregation checks.

## 7. Partitioning and Clustering

The initial dataset is small, with 95 source records.

Partitioning and clustering will be evaluated during larger-volume testing using actual query patterns and performance measurements.

Potential future candidates include order date, payment date, refund date and shipment date.

## 8. Known Design Limitations

- Payments and refunds inherit currency from their associated orders because their source schemas do not contain currency.
- Successful payment attempts are summed as collected amounts. Duplicate successful captures or repeated successful attempts require additional business-rule investigation before production use.
- Cumulative refunds against successful payment amounts will require additional financial controls.
- The current Gold SQL uses full table rebuilds. Incremental MERGE processing is planned for a later milestone.

## 9. Future Enhancements

- Incremental Gold processing.
- BigQuery MERGE operations.
- Late-arriving record handling.
- Audit and reconciliation framework.
- Partitioning and clustering based on volume.
- Airflow orchestration.
- Looker Studio dashboards.
