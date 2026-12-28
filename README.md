# Olist E-commerce SQL & Business Analysis

An end-to-end portfolio project analysing the Brazilian E-Commerce Public Dataset by Olist using **MySQL, Python and data visualisation**.

## Dashboard overview

![Olist dashboard overview](images/olist_dashboard_overview.png)

## Project objectives

- Measure delivered-order sales and order value.
- Compare product category and seller performance.
- Understand payment method patterns.
- Analyse customer review scores.
- Measure delivery time and late-delivery rate.
- Compare review scores for late and on-time deliveries.
- Identify sellers with higher late-delivery rates, using a minimum sample threshold.
- Track monthly product sales.

## Key results

| KPI | Result |
|---|---:|
| Delivered orders | 96,478 |
| Product sales (freight excluded) | R$13,221,498.11 |
| Freight charges | R$2,198,275.64 |
| Product sales + freight | R$15,419,773.75 |
| Average product value per delivered order | R$137.04 |
| Average purchase-to-delivery time | 12.56 days |
| Late delivery rate (valid dates only) | 6.77% |
| Average review score | 4.09 / 5 |

## Visual analysis

### Monthly sales trend
![Monthly sales](images/monthly_sales.png)

### Top product categories
![Category sales](images/category_sales.png)

### Payment methods
![Payment analysis](images/payment_analysis.png)

### Customer review distribution
![Review distribution](images/review_distribution.png)

### Delivery performance
![Delivery performance](images/delivery_performance.png)

### Review score and delivery status
![Review vs delivery](images/review_vs_delivery.png)

### Seller late-delivery rate
![Seller late delivery](images/seller_late_delivery.png)

### Top sellers by delivered product sales
![Top sellers](images/top_sellers_sales.png)

## SQL analyses

The SQL file contains MySQL 8+ queries for overall sales, seller performance, product categories, payment methods, review distribution, review versus delivery, delivery performance, seller-wise late delivery and monthly sales.

See [`sql/olist_analysis.sql`](sql/olist_analysis.sql).

## Dataset

Source: [Brazilian E-Commerce Public Dataset by Olist on Kaggle](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce)

Raw CSV files are not included in this repository to keep it lightweight. Download the nine CSV files from Kaggle and place them in your local `data/` folder to reproduce the analysis.

Expected files:
- `olist_customers_dataset.csv`
- `olist_geolocation_dataset.csv`
- `olist_order_items_dataset.csv`
- `olist_order_payments_dataset.csv`
- `olist_order_reviews_dataset.csv`
- `olist_orders_dataset.csv`
- `olist_products_dataset.csv`
- `olist_sellers_dataset.csv`
- `product_category_name_translation.csv`

## How to run the SQL

1. Download the Olist CSV files from the Kaggle source.
2. Create a MySQL database.
3. Import the CSV files as tables using the exact table names above (without `.csv`).
4. Open `sql/olist_analysis.sql` in MySQL Workbench.
5. Select the correct schema and execute each analysis section.
6. Confirm that the imported dataset version matches the one used for the documented results.

## Business insights

- Health & Beauty is the highest-sales product category in the delivered-order analysis.
- Credit card has the largest recorded payment value.
- Average review score is 4.09/5; 14.69% of review records have 1- or 2-star scores.
- Late-delivery review records average 2.27/5, compared with 4.29/5 for on-time delivery review records.
- November 2017 is the highest-sales month.
- Delivery delays should be investigated across seller dispatch, courier handoff, route and destination factors.

More detail: [`docs/business_insights.md`](docs/business_insights.md).

## Definitions and limitations

- Product sales sum `price` for delivered orders; freight is excluded and reported separately.
- Product sales plus freight is not profit or platform revenue.
- AOV is product sales divided by unique delivered orders.
- An order-item line is one row in the order-items table, not a physical unit count.
- Payment analysis uses all recorded payment rows, not only delivered orders.
- Review records can be multiple per order.
- Late delivery means actual customer delivery calendar date is later than estimated delivery calendar date.
- Late-rate denominator excludes delivered orders missing either actual or estimated delivery dates.
- Seller delivery calculations use one row per seller-order. An order can involve multiple sellers.
- A seller's late rate does not prove that the seller caused the delay.
- The association between late delivery and low reviews does not prove causation.

## Repository structure

```text
olist-ecommerce-sql-analysis/
├── data/
│   └── README.md
├── docs/
│   ├── business_insights.md
│   └── dashboard_metrics.md
├── images/
│   ├── olist_dashboard_overview.png
│   ├── monthly_sales.png
│   ├── category_sales.png
│   ├── payment_analysis.png
│   ├── review_distribution.png
│   ├── delivery_performance.png
│   ├── review_vs_delivery.png
│   ├── seller_late_delivery.png
│   └── top_sellers_sales.png
├── sql/
│   └── olist_analysis.sql
└── README.md
```

## Tools

- MySQL 8+
- SQL
- Python (Pandas)
- Matplotlib
- GitHub

## Project status

SQL analysis and static visual assets are prepared. Dashboard images are static PNGs, not an interactive Power BI report.
