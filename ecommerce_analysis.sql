DROP DATABASE IF EXISTS ecommerce_db;
CREATE DATABASE ecommerce_db;
USE ecommerce_db;
SELECT COUNT(*) FROM ecommerce_db.olist_customers_dataset;
SELECT COUNT(*) FROM ecommerce_db.olist_products_dataset;
SELECT COUNT(*) FROM ecommerce_db.olist_orders_dataset;
USE ecommerce_db;
DROP TABLE IF EXISTS olist_order_items_dataset;
SELECT COUNT(*) FROM ecommerce_db.olist_order_items_dataset;
USE ecommerce_db;

SELECT * FROM olist_customers_dataset LIMIT 10;

SELECT customer_id, customer_city, customer_state
FROM olist_customers_dataset
WHERE customer_state = 'SP'
LIMIT 10;

SELECT order_id, order_status, order_purchase_timestamp
FROM olist_orders_dataset
WHERE order_status = 'delivered'
LIMIT 10;

SELECT order_id, product_id, price
FROM olist_order_items_dataset
ORDER BY price DESC
LIMIT 10;

SELECT order_status, COUNT(*) AS total_orders
FROM olist_orders_dataset
GROUP BY order_status
ORDER BY total_orders DESC;

USE ecommerce_db;

CREATE TABLE customers_copy AS
SELECT * FROM olist_customers_dataset;

SELECT COUNT(*) FROM customers_copy;

UPDATE customers_copy
SET customer_city = 'sao paulo city'
WHERE customer_state = 'SP' AND customer_city = 'sao paulo'
LIMIT 5;

SELECT customer_id, customer_city, customer_state
FROM customers_copy
WHERE customer_city = 'sao paulo city';
SET SQL_SAFE_UPDATES = 0;
DELETE FROM customers_copy
WHERE customer_state = 'AC';

SELECT COUNT(*) FROM customers_copy;
USE ecommerce_db;

SELECT COUNT(*) AS total_orders FROM olist_orders_dataset;

SELECT SUM(price) AS total_revenue FROM olist_order_items_dataset;

SELECT AVG(price) AS avg_price, MAX(price) AS max_price, MIN(price) AS min_price
FROM olist_order_items_dataset;

SELECT customer_state, COUNT(*) AS total_customers
FROM olist_customers_dataset
GROUP BY customer_state
ORDER BY total_customers DESC;

SELECT customer_city, COUNT(*) AS total_customers
FROM olist_customers_dataset
GROUP BY customer_city
HAVING COUNT(*) > 500
ORDER BY total_customers DESC;
SELECT COUNT(*) FROM olist_order_items_dataset;

USE ecommerce_db;

SELECT o.order_id, c.customer_city, c.customer_state, o.order_status
FROM olist_orders_dataset o
JOIN olist_customers_dataset c ON o.customer_id = c.customer_id
LIMIT 10;

SELECT o.order_id, oi.product_id, oi.price
FROM olist_orders_dataset o
JOIN olist_order_items_dataset oi ON o.order_id = oi.order_id
LIMIT 10;

SELECT c.customer_state, ROUND(SUM(oi.price), 2) AS revenue
FROM olist_customers_dataset c
JOIN olist_orders_dataset o ON c.customer_id = o.customer_id
JOIN olist_order_items_dataset oi ON o.order_id = oi.order_id
GROUP BY c.customer_state
ORDER BY revenue DESC;

SELECT oi.product_id, COUNT(*) AS times_sold, ROUND(SUM(oi.price), 2) AS revenue
FROM olist_order_items_dataset oi
GROUP BY oi.product_id
ORDER BY times_sold DESC
LIMIT 5;

USE ecommerce_db;

SELECT customer_state, ROUND(SUM(oi.price), 2) AS revenue,
       RANK() OVER (ORDER BY SUM(oi.price) DESC) AS state_rank
FROM olist_customers_dataset c
JOIN olist_orders_dataset o ON c.customer_id = o.customer_id
JOIN olist_order_items_dataset oi ON o.order_id = oi.order_id
GROUP BY customer_state;

SELECT order_id, price,
       SUM(price) OVER (ORDER BY order_id, order_item_id) AS running_total
FROM olist_order_items_dataset
LIMIT 10;

SELECT month, revenue,
       LAG(revenue) OVER (ORDER BY month) AS prev_month,
       ROUND((revenue - LAG(revenue) OVER (ORDER BY month)) / LAG(revenue) OVER (ORDER BY month) * 100, 2) AS growth_pct
FROM (
  SELECT DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS month,
         ROUND(SUM(oi.price), 2) AS revenue
  FROM olist_orders_dataset o
  JOIN olist_order_items_dataset oi ON o.order_id = oi.order_id
  GROUP BY month
) t;

USE ecommerce_db;

DROP PROCEDURE IF EXISTS get_customer_orders;

DELIMITER $$

CREATE PROCEDURE get_customer_orders(IN cust_id VARCHAR(50))
BEGIN
    SELECT c.customer_id,
           c.customer_city,
           COUNT(DISTINCT o.order_id) AS total_orders,
           ROUND(SUM(oi.price), 2) AS total_spent
    FROM olist_customers_dataset c
    JOIN olist_orders_dataset o ON c.customer_id = o.customer_id
    JOIN olist_order_items_dataset oi ON o.order_id = oi.order_id
    WHERE c.customer_id = cust_id
    GROUP BY c.customer_id, c.customer_city;
END $$

DELIMITER ;

SELECT customer_id FROM olist_orders_dataset LIMIT 1;
CALL get_customer_orders('9ef432eb6251297304e76186b10a928d');