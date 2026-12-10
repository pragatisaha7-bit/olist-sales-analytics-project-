SELECT current_database();
-- 1. Customers
CREATE TABLE customers (
    customer_id VARCHAR(50),
    customer_unique_id VARCHAR(50),
    customer_zip_code_prefix INTEGER,
    customer_city VARCHAR(100),
    customer_state VARCHAR(10)
);

-- 2. Orders
CREATE TABLE orders (
    order_id VARCHAR(50),
    customer_id VARCHAR(50),
    order_status VARCHAR(30),
    order_purchase_timestamp TIMESTAMP,
    order_approved_at TIMESTAMP,
    order_delivered_carrier_date TIMESTAMP,
    order_delivered_customer_date TIMESTAMP,
    order_estimated_delivery_date TIMESTAMP
);

-- 3. Order Items
CREATE TABLE order_items (
    order_id VARCHAR(50),
    order_item_id INTEGER,
    product_id VARCHAR(50),
    seller_id VARCHAR(50),
    shipping_limit_date TIMESTAMP,
    price NUMERIC(12,2),
    freight_value NUMERIC(12,2)
);

-- 4. Payments
CREATE TABLE order_payments (
    order_id VARCHAR(50),
    payment_sequential INTEGER,
    payment_type VARCHAR(50),
    payment_installments INTEGER,
    payment_value NUMERIC(12,2)
);

-- 5. Reviews
CREATE TABLE order_reviews (
    review_id VARCHAR(50),
    order_id VARCHAR(50),
    review_score INTEGER,
    review_comment_title TEXT,
    review_comment_message TEXT,
    review_creation_date TIMESTAMP,
    review_answer_timestamp TIMESTAMP
);

-- 6. Products
CREATE TABLE products (
    product_id VARCHAR(50),
    product_category_name VARCHAR(150),
    product_name_lenght INTEGER,
    product_description_lenght INTEGER,
    product_photos_qty INTEGER,
    product_weight_g INTEGER,
    product_length_cm INTEGER,
    product_height_cm INTEGER,
    product_width_cm INTEGER
);

-- 7. Sellers
CREATE TABLE sellers (
    seller_id VARCHAR(50),
    seller_zip_code_prefix INTEGER,
    seller_city VARCHAR(100),
    seller_state VARCHAR(10)
);

-- 8. Geolocation
CREATE TABLE geolocation (
    geolocation_zip_code_prefix INTEGER,
    geolocation_lat DOUBLE PRECISION,
    geolocation_lng DOUBLE PRECISION,
    geolocation_city VARCHAR(100),
    geolocation_state VARCHAR(10)
);

-- 9. Category Translation
CREATE TABLE category_translation (
    product_category_name VARCHAR(150),
    product_category_name_english VARCHAR(150)
);

SELECT table_name
FROM information_schema.tables
WHERE table_schema = 'public'
ORDER BY table_name;

--Check Imported Data of customer table
SELECT * FROM customers
LIMIT 10;

--Total records check of customer table
SELECT COUNT(*) FROM customers;

--Total records check of category_translation
SELECT * FROM category_translation
LIMIT 10;

--Check All Table Records
SELECT 'customers' AS table_name,
       COUNT(*) AS total_records
FROM customers

UNION ALL

SELECT 'orders', COUNT(*) FROM orders

UNION ALL

SELECT 'order_items', COUNT(*) FROM order_items

UNION ALL

SELECT 'order_payments', COUNT(*) FROM order_payments

UNION ALL

SELECT 'order_reviews', COUNT(*) FROM order_reviews

UNION ALL

SELECT 'products', COUNT(*) FROM products

UNION ALL

SELECT 'sellers', COUNT(*) FROM sellers

UNION ALL

SELECT 'geolocation', COUNT(*) FROM geolocation

UNION ALL

SELECT 'category_translation',
       COUNT(*) FROM category_translation;

--Calculate Total Number of Orders
SELECT
    COUNT(DISTINCT order_id) AS total_orders
FROM orders;

-- STEP 3: Calculate Total Customer Records
-- and Total Unique Customers
SELECT
    -- Count total customer records
    COUNT(customer_id) AS total_customer_records,

    -- Count unique customers using customer_unique_id
    COUNT(DISTINCT customer_unique_id) AS total_unique_customers

-- Retrieve data from customers table
FROM customers;


-- STEP 4: Count orders by order status
-- This query shows the number of orders in each status.

SELECT

    -- Display each order status
    order_status,

    -- Count orders for each status
    COUNT(*) AS total_orders

-- Retrieve data from orders table
FROM orders

-- Group orders according to their status
GROUP BY order_status

-- Show the highest order count first
ORDER BY total_orders DESC;

SELECT COUNT(*) FROM orders;
SELECT COUNT(*) FROM customers;
SELECT COUNT(*) FROM order_items;

SELECT order_status, COUNT(*)
FROM orders
GROUP BY order_status
ORDER BY COUNT(*) DESC;

SELECT payment_type, COUNT(*)
FROM order_payments
GROUP BY payment_type
ORDER BY COUNT(*) DESC;

-- TASK 4: Calculate Total Product Sales
-- SUM(price) adds the prices of all product items.

SELECT
    SUM(price) AS total_product_sales
FROM order_items;

-- TASK 5: Calculate Total Freight Value
-- SUM(freight_value) adds all shipping charges.

SELECT
    SUM(freight_value) AS total_freight
FROM order_items;

-- TASK 6: Find Top 10 Product Categories by Sales
-- Join products, order_items and category_translation tables.
-- Calculate sales for each English product category.

SELECT
    ct.product_category_name_english AS category_name,

    -- Calculate total sales for each category
    SUM(oi.price) AS total_sales

FROM order_items oi

-- Connect order items with products
JOIN products p
    ON oi.product_id = p.product_id

-- Get English category names
LEFT JOIN category_translation ct
    ON p.product_category_name = ct.product_category_name

-- Group sales by product category
GROUP BY ct.product_category_name_english

-- Display highest sales categories first
ORDER BY total_sales DESC

-- Return only the top 10 categories
LIMIT 10;

-- TASK 7: Calculate Monthly Order Count
-- Group orders according to their purchase month.

SELECT
    -- Extract year and month from purchase timestamp
    DATE_TRUNC('month', order_purchase_timestamp) AS order_month,

    -- Count unique orders
    COUNT(DISTINCT order_id) AS total_orders

FROM orders

-- Group orders by month
GROUP BY DATE_TRUNC('month', order_purchase_timestamp)

-- Sort months chronologically
ORDER BY order_month;

-- TASK 8: Find the Most Frequently Used Payment Type
-- Count payment records for each payment method.

SELECT
    payment_type,

    -- Count payment records
    COUNT(*) AS total_usage

FROM order_payments

-- Group records by payment type
GROUP BY payment_type

-- Show the most frequently used method first
ORDER BY total_usage DESC

-- Display the top payment method
LIMIT 1;

-- TASK 9: Calculate Payment Value by Payment Type
-- Calculate total payment value for each payment method.

SELECT
    payment_type,

    -- Add payment values
    SUM(payment_value) AS total_payment_value

FROM order_payments

-- Group payments by payment type
GROUP BY payment_type

-- Display highest payment value first
ORDER BY total_payment_value DESC;

-- TASK 10: Calculate Average Review Score by Product Category
-- Connect reviews, orders, order items and products.
-- Count each review once per category within an order.

WITH review_category AS (

    SELECT DISTINCT
        r.review_id,
        r.order_id,
        r.review_score,
        ct.product_category_name_english AS category_name

    FROM order_reviews r

    JOIN order_items oi
        ON r.order_id = oi.order_id

    JOIN products p
        ON oi.product_id = p.product_id

    LEFT JOIN category_translation ct
        ON p.product_category_name = ct.product_category_name
)

SELECT
    category_name,

    -- Calculate average review score
    ROUND(AVG(review_score)::NUMERIC, 2) AS average_review_score

FROM review_category

-- Group reviews by category
GROUP BY category_name

-- Display highest average rating first
ORDER BY average_review_score DESC;


-- TASK 11: Find Customers with More Than One Order
-- Use customer_unique_id to identify the same person.

SELECT
    c.customer_unique_id,

    -- Count distinct orders placed by each customer
    COUNT(DISTINCT o.order_id) AS total_orders

FROM customers c

-- Connect customers with their orders
JOIN orders o
    ON c.customer_id = o.customer_id

-- Group records by unique customer
GROUP BY c.customer_unique_id

-- Select customers with more than one order
HAVING COUNT(DISTINCT o.order_id) > 1

-- Show customers with the highest order count first
ORDER BY total_orders DESC;

-- TASK 12: Calculate Average Delivery Time
-- Calculate the difference between purchase and delivery dates.
-- Consider only delivered orders.

SELECT

    -- Calculate average delivery time in days
    ROUND(
        AVG(
            EXTRACT(
                EPOCH FROM (
                    order_delivered_customer_date
                    - order_purchase_timestamp
                )
            ) / 86400.0
        )::NUMERIC,
        2
    ) AS average_delivery_days

FROM orders

-- Consider only delivered orders
WHERE order_status = 'delivered'

-- Exclude records with missing delivery dates
AND order_delivered_customer_date IS NOT NULL;

-- TASK 13: Count Orders Delivered Late
-- Compare actual delivery dates with estimated delivery dates.

SELECT

    -- Count orders delivered after the estimated date
    COUNT(*) AS late_delivered_orders

FROM orders

-- Consider delivered orders only
WHERE order_status = 'delivered'

-- Exclude missing delivery dates
AND order_delivered_customer_date IS NOT NULL

-- Exclude missing estimated dates
AND order_estimated_delivery_date IS NOT NULL

-- Identify late deliveries
AND order_delivered_customer_date > order_estimated_delivery_date;

-- TASK 14: Find Top 10 Sellers by Item Sales Value
-- Calculate total product sales for each seller.

SELECT
    oi.seller_id,

    -- Calculate total item sales for each seller
    SUM(oi.price) AS total_sales

FROM order_items oi

-- Connect order items with sellers
JOIN sellers s
    ON oi.seller_id = s.seller_id

-- Group sales by seller
GROUP BY oi.seller_id

-- Show highest-selling sellers first
ORDER BY total_sales DESC

-- Display top 10 sellers
LIMIT 10;

