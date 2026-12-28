-- Olist E-commerce SQL Analysis
-- Database: MySQL 8+
-- Dataset: Brazilian E-Commerce Public Dataset by Olist
-- Currency: Brazilian Real (R$)
--
-- Definitions:
-- 1) Sales use delivered orders unless explicitly stated otherwise.
-- 2) Product sales = SUM(price); freight is reported separately.
-- 3) One row in olist_order_items_dataset is an order-item line.
--    COUNT(*) therefore counts item lines, not necessarily physical units.
-- 4) Seller-order grain = one order_id + seller_id combination.
-- 5) Late = actual customer delivery calendar date > estimated delivery calendar date.
-- 6) Late-rate denominators exclude records with missing actual/estimated delivery dates.

-- =========================================================
-- ANALYSIS 1: OVERALL SALES PERFORMANCE
-- =========================================================
WITH order_summary AS (
    SELECT
        o.order_id,
        SUM(oi.price) AS product_sales,
        SUM(oi.freight_value) AS freight_charges,
        COUNT(*) AS order_item_lines
    FROM olist_orders_dataset AS o
    JOIN olist_order_items_dataset AS oi
        ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY o.order_id
)
SELECT
    COUNT(*) AS total_delivered_orders,
    SUM(order_item_lines) AS total_order_item_lines,
    ROUND(SUM(product_sales), 2) AS total_product_sales,
    ROUND(SUM(freight_charges), 2) AS total_freight_charges,
    ROUND(SUM(product_sales + freight_charges), 2) AS total_value_including_freight,
    ROUND(AVG(product_sales), 2) AS avg_order_value_excluding_freight,
    ROUND(AVG(product_sales + freight_charges), 2) AS avg_order_value_including_freight,
    ROUND(AVG(order_item_lines), 2) AS avg_order_item_lines_per_order
FROM order_summary;


-- =========================================================
-- ANALYSIS 2: SELLER PERFORMANCE (TOP 10 BY PRODUCT SALES)
-- =========================================================
WITH seller_order AS (
    SELECT
        order_id,
        seller_id,
        SUM(price) AS seller_order_sales
    FROM olist_order_items_dataset
    GROUP BY order_id, seller_id
),
seller_delivery AS (
    SELECT
        so.seller_id,
        so.order_id,
        so.seller_order_sales,
        o.order_status,
        o.order_delivered_customer_date,
        o.order_estimated_delivery_date
    FROM seller_order AS so
    JOIN olist_orders_dataset AS o
        ON so.order_id = o.order_id
    WHERE o.order_status = 'delivered'
)
SELECT
    sd.seller_id,
    s.seller_city,
    s.seller_state,
    COUNT(*) AS delivered_seller_orders,
    ROUND(SUM(sd.seller_order_sales), 2) AS delivered_product_sales,
    COUNT(
        CASE
            WHEN sd.order_delivered_customer_date IS NOT NULL
             AND sd.order_estimated_delivery_date IS NOT NULL
            THEN 1
        END
    ) AS orders_with_valid_delivery_dates,
    SUM(
        CASE
            WHEN sd.order_delivered_customer_date IS NOT NULL
             AND sd.order_estimated_delivery_date IS NOT NULL
             AND DATE(sd.order_delivered_customer_date) > DATE(sd.order_estimated_delivery_date)
            THEN 1 ELSE 0
        END
    ) AS late_orders,
    ROUND(
        100.0 * SUM(
            CASE
                WHEN sd.order_delivered_customer_date IS NOT NULL
                 AND sd.order_estimated_delivery_date IS NOT NULL
                 AND DATE(sd.order_delivered_customer_date) > DATE(sd.order_estimated_delivery_date)
                THEN 1 ELSE 0
            END
        ) / NULLIF(COUNT(
            CASE
                WHEN sd.order_delivered_customer_date IS NOT NULL
                 AND sd.order_estimated_delivery_date IS NOT NULL
                THEN 1
            END
        ), 0),
        2
    ) AS late_delivery_rate_pct
FROM seller_delivery AS sd
JOIN olist_sellers_dataset AS s
    ON sd.seller_id = s.seller_id
GROUP BY sd.seller_id, s.seller_city, s.seller_state
ORDER BY delivered_product_sales DESC
LIMIT 10;


-- =========================================================
-- ANALYSIS 3: PRODUCT CATEGORY PERFORMANCE (TOP 10)
-- =========================================================
SELECT
    COALESCE(t.product_category_name_english,
             p.product_category_name,
             'unknown') AS category,
    ROUND(SUM(oi.price), 2) AS total_product_sales,
    COUNT(DISTINCT oi.order_id) AS total_orders,
    COUNT(*) AS order_item_lines,
    ROUND(AVG(oi.price), 2) AS avg_item_line_price
FROM olist_order_items_dataset AS oi
JOIN olist_orders_dataset AS o
    ON oi.order_id = o.order_id
JOIN olist_products_dataset AS p
    ON oi.product_id = p.product_id
LEFT JOIN product_category_name_translation AS t
    ON p.product_category_name = t.product_category_name
WHERE o.order_status = 'delivered'
GROUP BY category
ORDER BY total_product_sales DESC
LIMIT 10;


-- =========================================================
-- ANALYSIS 4: PAYMENT METHOD ANALYSIS
-- Scope: all recorded payment rows, not only delivered orders.
-- One order can have multiple payment records.
-- =========================================================
SELECT
    payment_type,
    ROUND(SUM(payment_value), 2) AS total_payment_value,
    COUNT(DISTINCT order_id) AS unique_orders,
    COUNT(*) AS payment_records,
    ROUND(AVG(payment_installments), 2) AS avg_installments
FROM olist_order_payments_dataset
GROUP BY payment_type
ORDER BY total_payment_value DESC;


-- =========================================================
-- ANALYSIS 5: CUSTOMER REVIEW DISTRIBUTION
-- =========================================================
SELECT
    review_score,
    COUNT(*) AS total_review_records,
    COUNT(DISTINCT order_id) AS unique_orders,
    ROUND(
        100.0 * COUNT(*) / (SELECT COUNT(*) FROM olist_order_reviews_dataset),
        2
    ) AS review_share_pct
FROM olist_order_reviews_dataset
GROUP BY review_score
ORDER BY review_score;

-- Overall average review score
SELECT
    ROUND(AVG(review_score), 2) AS overall_average_review_score,
    COUNT(*) AS total_review_records,
    COUNT(DISTINCT order_id) AS unique_reviewed_orders
FROM olist_order_reviews_dataset;


-- =========================================================
-- ANALYSIS 5B: DELIVERY STATUS VS REVIEW SCORE
-- Reviews are joined to delivered orders with both dates available.
-- Multiple review records for an order remain separate review records.
-- =========================================================
SELECT
    CASE
        WHEN DATE(o.order_delivered_customer_date) > DATE(o.order_estimated_delivery_date)
        THEN 'Late Delivery'
        ELSE 'On-Time Delivery'
    END AS delivery_status,
    COUNT(*) AS review_records,
    ROUND(AVG(r.review_score), 2) AS avg_review_score,
    SUM(CASE WHEN r.review_score <= 2 THEN 1 ELSE 0 END) AS low_rating_reviews,
    ROUND(
        100.0 * SUM(CASE WHEN r.review_score <= 2 THEN 1 ELSE 0 END) / COUNT(*),
        2
    ) AS low_rating_share_pct
FROM olist_order_reviews_dataset AS r
JOIN olist_orders_dataset AS o
    ON r.order_id = o.order_id
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL
  AND o.order_estimated_delivery_date IS NOT NULL
GROUP BY delivery_status;


-- =========================================================
-- ANALYSIS 6: OVERALL DELIVERY PERFORMANCE
-- =========================================================
SELECT
    COUNT(*) AS total_delivered_orders,
    COUNT(
        CASE
            WHEN order_delivered_customer_date IS NOT NULL
             AND order_estimated_delivery_date IS NOT NULL
            THEN 1
        END
    ) AS orders_with_valid_delivery_dates,
    ROUND(
        AVG(
            TIMESTAMPDIFF(
                SECOND,
                order_purchase_timestamp,
                order_delivered_customer_date
            ) / 86400.0
        ),
        2
    ) AS avg_delivery_days,
    SUM(
        CASE
            WHEN order_delivered_customer_date IS NOT NULL
             AND order_estimated_delivery_date IS NOT NULL
             AND DATE(order_delivered_customer_date) > DATE(order_estimated_delivery_date)
            THEN 1 ELSE 0
        END
    ) AS late_orders,
    ROUND(
        100.0 * SUM(
            CASE
                WHEN order_delivered_customer_date IS NOT NULL
                 AND order_estimated_delivery_date IS NOT NULL
                 AND DATE(order_delivered_customer_date) > DATE(order_estimated_delivery_date)
                THEN 1 ELSE 0
            END
        ) / NULLIF(COUNT(
            CASE
                WHEN order_delivered_customer_date IS NOT NULL
                 AND order_estimated_delivery_date IS NOT NULL
                THEN 1
            END
        ), 0),
        2
    ) AS late_delivery_rate_pct
FROM olist_orders_dataset
WHERE order_status = 'delivered';


-- =========================================================
-- ANALYSIS 7: SELLER-WISE LATE DELIVERY RATE
-- Minimum 100 seller-orders with valid delivery dates.
-- =========================================================
WITH seller_orders AS (
    SELECT
        order_id,
        seller_id
    FROM olist_order_items_dataset
    GROUP BY order_id, seller_id
),
seller_delivery AS (
    SELECT
        so.seller_id,
        s.seller_city,
        s.seller_state,
        so.order_id,
        o.order_delivered_customer_date,
        o.order_estimated_delivery_date
    FROM seller_orders AS so
    JOIN olist_orders_dataset AS o
        ON so.order_id = o.order_id
    JOIN olist_sellers_dataset AS s
        ON so.seller_id = s.seller_id
    WHERE o.order_status = 'delivered'
      AND o.order_delivered_customer_date IS NOT NULL
      AND o.order_estimated_delivery_date IS NOT NULL
)
SELECT
    seller_id,
    seller_city,
    seller_state,
    COUNT(*) AS delivered_seller_orders,
    SUM(
        CASE
            WHEN DATE(order_delivered_customer_date) > DATE(order_estimated_delivery_date)
            THEN 1 ELSE 0
        END
    ) AS late_orders,
    ROUND(
        100.0 * SUM(
            CASE
                WHEN DATE(order_delivered_customer_date) > DATE(order_estimated_delivery_date)
                THEN 1 ELSE 0
            END
        ) / COUNT(*),
        2
    ) AS late_delivery_rate_pct
FROM seller_delivery
GROUP BY seller_id, seller_city, seller_state
HAVING COUNT(*) >= 100
ORDER BY late_delivery_rate_pct DESC, delivered_seller_orders DESC
LIMIT 10;


-- =========================================================
-- ANALYSIS 8: MONTHLY SALES TREND
-- =========================================================
SELECT
    DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS order_month,
    ROUND(SUM(oi.price), 2) AS total_product_sales,
    COUNT(DISTINCT o.order_id) AS total_delivered_orders,
    COUNT(*) AS order_item_lines,
    ROUND(
        SUM(oi.price) / COUNT(DISTINCT o.order_id),
        2
    ) AS avg_order_value_excluding_freight
FROM olist_orders_dataset AS o
JOIN olist_order_items_dataset AS oi
    ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered'
GROUP BY DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m')
ORDER BY order_month;


-- =========================================================
-- OPTIONAL EXPLORATORY CHECK: LOW-RATING REVIEW COMMENTS
-- Portuguese keyword search only; matches are NOT confirmed damage/defect cases.
-- Inspect matched comments manually before making a claim.
-- =========================================================
SELECT
    review_score,
    COUNT(*) AS keyword_matched_review_records
FROM olist_order_reviews_dataset
WHERE review_score <= 2
  AND review_comment_message IS NOT NULL
  AND (
       LOWER(review_comment_message) LIKE '%danificado%'
    OR LOWER(review_comment_message) LIKE '%avariado%'
    OR LOWER(review_comment_message) LIKE '%quebrado%'
    OR LOWER(review_comment_message) LIKE '%quebrada%'
    OR LOWER(review_comment_message) LIKE '%defeito%'
    OR LOWER(review_comment_message) LIKE '%defeituoso%'
    OR LOWER(review_comment_message) LIKE '%defeituosa%'
  )
GROUP BY review_score
ORDER BY review_score;
