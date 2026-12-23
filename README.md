# E-Commerce Sales & Customer Analytics | Oracle SQL

## Project overview

This portfolio project analyses a practice e-commerce dataset to answer business questions about completed sales, product profitability, customer purchasing patterns, customer retention, and data quality. The work uses Oracle SQL and demonstrates joins, common table expressions (CTEs), aggregations, window functions, conditional logic, views, and reconciliation checks.

**Tools:** Oracle SQL Developer, Oracle SQL  
**Analysis period:** 2025 transactions; customer recency assessed as of 31 December 2025.

## Business questions

1. What are the company's completed-order sales KPIs, and how does revenue vary by month and channel?
2. Which categories and products generate revenue, and which have comparatively low gross profit margins?
3. How does customer purchasing behavior differ across regions and customer segments?
4. Which historically valuable customers may warrant re-engagement?
5. Do data-quality problems or joins compromise the reliability of reported revenue?

## Dataset

| Source table | Rows | Description |
|---|---:|---|
| `PORT_CUSTOMERS` | 150 | Customer records and region/contact attributes |
| `PORT_ORDERS` | 700 | Order headers, status, date, channel and customer references |
| `PORT_ORDERITEMS` | 1,389 | Product lines, quantity, price and discount |
| `PORT_PRODUCTS` | 30 | Product names, category and unit cost |

**Grain:** One row in `PORT_ORDERS` represents an order; one row in `PORT_ORDERITEMS` represents an order line. A line with quantity greater than one does not automatically create multiple order-item IDs.

## SQL files

| File | Purpose |
|---|---|
| `01_data_quality.sql` | Missing fields, potential duplicates, unmatched customer references and order-item integrity |
| `02_CLEAN_VIEWS.SQL` | Cleaned transaction/customer views and reusable customer revenue and RFM scoring views |
| `03_sales_analysis.sql` | Completed-order KPIs, monthly trends and sales-channel comparisons |
| `04_product_profitability.sql` | Category/product revenue, discounts, gross profit and margins |
| `05_customer_analysis.sql` | Customer revenue, purchase behavior, regional performance and slipping-away customers |
| `06_rfm_segmentation.sql` | Recency, frequency and monetary analysis, scores and segment revenue shares |
| `07_data_validation.sql` | Independent financial and row-count reconciliation before and after joining customer data |

Run view definitions in dependency order before running queries that depend on them. This repository records the portfolio scripts; full end-to-end recreation on a fresh database has not yet been verified.

## Key findings

### Overall completed sales

| KPI | Result |
|---|---:|
| Completed orders | 426 |
| Units sold | 2,508 |
| Gross sales | 334,229.37 |
| Net sales | 309,043.1395 |
| Discounts | Approximately 25,186.23 |
| Average order value | Approximately 725.45 |

Values are in the dataset's working currency; currency metadata should be verified before making currency-specific claims.

### Sales by channel

| Channel | Completed orders | Net sales (rounded) |
|---|---:|---:|
| App | 161 | 111,753.34 |
| Marketplace | 141 | 107,973.77 |
| Website | 124 | 89,316.04 |

### Category gross profit margins

| Category | Gross profit margin |
|---|---:|
| Office | 39.25% |
| Accessories | 35.88% |
| Fitness | 31.67% |
| Home | 28.83% |
| Electronics | 28.54% |

Higher revenue does not automatically mean higher profitability. Discount rates, cost structure and product mix should be examined before changing pricing.

### Customer RFM segments

RFM analysis is a historical snapshot as of **31 December 2025**. Only customers with at least one completed order are scored.

| Segment | Customers | Revenue share |
|---|---:|---:|
| Champions | 21 | 26.02% |
| Loyal Customers | 37 | 31.99% |
| At Risk | 15 | 16.01% |
| Potential Loyalists | 17 | 6.24% |
| Needs Attention | 52 | 19.74% |
| **Total scored** | **142** | **100%** |

Additionally, 11 customer IDs in the revenue report have no completed purchases. The customer revenue analysis also accommodates customer IDs associated with sales but missing from the customer master.

## Data-quality and validation approach

- Identified suspicious repeated order-item attributes; these are **potential duplicates**, not confirmed erroneous transactions, and were not automatically removed.
- Investigated missing discounts, missing customer regions and emails, and customer references absent from the customer master.
- Found four customer IDs absent from the customer master across order statuses; three were associated with completed transactions.
- Reconciled completed-order revenue before and after a `LEFT JOIN` to customer data: **426 distinct completed orders**, **844 order-item rows**, and **309,043.1395 net sales** on both sides, with a zero difference.
- Checked that raw order-item identifiers were represented in the cleaned view.
**Data-quality improvement:** Separate `CASE` expressions are used to independently identify missing customer references, customer regions, email addresses, and transaction discounts. This allows multiple issues to be flagged for the same transaction, rather than returning only the first matching issue. Missing customer records are distinguished from missing customer attributes. Aggregate financial reconciliation is a validation control, not proof that every individual record is error-free.

## Business recommendations

1. Review low-margin, high-revenue products for potential cost, discount and pricing opportunities before making changes.
2. Investigate the 15 historically at-risk customers and test targeted retention actions; historical RFM scores alone do not establish current churn.
3. Maintain left-join/reconciliation controls so transactions with unmatched customer references are not silently excluded from sales reporting.
4. Investigate potential duplicate records with source documentation rather than deleting records automatically.

## Skills demonstrated

- Relational joins and the effect of filters in `ON` versus `WHERE`
- `COUNT(DISTINCT ...)` versus row counts at different data grains
- CTEs, `CASE`, `COALESCE`, `NULLIF`, date functions
- Analytic/window functions such as `COUNT(*) OVER`, `DENSE_RANK`, and `PERCENT_RANK`
- Reusable Oracle views and customer RFM segmentation
- Financial reconciliation and data-quality investigation

## Notes

This is a practice portfolio project using a sample dataset, not a claim of commercial client work. Figures are based on the SQL analyses performed and should be cross-checked when the scripts are published or rerun. No transaction records were deleted solely on the basis of duplicate flags.
