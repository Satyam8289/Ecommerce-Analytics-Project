
-- DATABASE SETUP
SELECT VERSION();
CREATE DATABASE project;
USE project;

-- CUSTOMERS TABLE
CREATE TABLE customers (
    cust_id INT PRIMARY KEY,
    name VARCHAR(100),
    city VARCHAR(50)
);

-- ORDERS TABLE
CREATE TABLE orders (
    order_id INT PRIMARY KEY,
    cust_id INT,
    order_date DATE,
    FOREIGN KEY (cust_id) REFERENCES customers (cust_id)
);

-- ORDER_ITEMS TABLE
CREATE TABLE order_items (
    item_id INT PRIMARY KEY,
    order_id INT,
    product_name VARCHAR(50),
    quantity INT,
    price DECIMAL(10,2),
    FOREIGN KEY (order_id) REFERENCES orders (order_id)
);

-- INSERT DATA
INSERT INTO customers (cust_id, name, city) VALUES
(1, 'Aakash', 'Delhi'),
(2, 'Priya', 'Mumbai'),
(3, 'Rohan', 'Bangalore'),
(4, 'Sneha', 'Pune');

INSERT INTO orders (order_id, cust_id, order_date) VALUES
(101, 1, '2024-07-01'),
(102, 2, '2024-07-02'),
(103, 1, '2024-07-03'),
(104, 3, '2024-07-04');

INSERT INTO order_items (item_id, order_id, product_name, quantity, price) VALUES
(1, 101, 'Laptop', 1, 55000.00),
(2, 101, 'Mouse', 2, 500.00),
(3, 102, 'Book', 3, 300.00),
(4, 103, 'Monitor', 1, 12000.00),
(5, 104, 'Headphones', 1, 2500.00);

-- CUSTOMER TOTAL SPEND
SELECT name, price, SUM(price*quantity) OVER(PARTITION BY name) AS total_spend
FROM customers
JOIN orders ON orders.cust_id = customers.cust_id
JOIN order_items ON order_items.order_id = orders.order_id;

-- CUSTOMER SPENDING RANK
SELECT name, SUM(price*quantity) AS total_spend, 
DENSE_RANK() OVER(ORDER BY SUM(price*quantity) DESC) AS ranks
FROM customers
JOIN orders ON orders.cust_id = customers.cust_id
JOIN order_items ON order_items.order_id = orders.order_id 
GROUP BY name;

-- PRODUCT DEMAND RANK
SELECT product_name, SUM(quantity) AS total_buy, 
DENSE_RANK() OVER(ORDER BY SUM(quantity) DESC) AS top_buy
FROM customers
JOIN orders ON orders.cust_id = customers.cust_id
JOIN order_items ON order_items.order_id = orders.order_id 
GROUP BY product_name;

-- PRODUCT PERFORMANCE
SELECT product_name, times_order, total_units_sold, total_revenue,
DENSE_RANK() OVER(ORDER BY total_revenue DESC) AS ranks
FROM (
  SELECT product_name, COUNT(*) AS times_order, SUM(quantity) AS total_units_sold,
         SUM(quantity*price) AS total_revenue
  FROM customers
  JOIN orders ON orders.cust_id = customers.cust_id
  JOIN order_items ON order_items.order_id = orders.order_id 
  GROUP BY product_name
) AS t;

-- CUSTOMER SEGMENTATION
SELECT name, SUM(price*quantity) AS total_spent,
CASE
    WHEN SUM(price*quantity) >= 30000 THEN 'high'
    WHEN SUM(price*quantity) BETWEEN 10000 AND 29999 THEN 'medium'
    ELSE 'low'
END AS segment
FROM customers
JOIN orders ON orders.cust_id = customers.cust_id
JOIN order_items ON order_items.order_id = orders.order_id
GROUP BY name;

-- CITY WISE REVENUE
SELECT city, revenue, Orders_times,
DENSE_RANK() OVER(ORDER BY revenue DESC) AS ranks
FROM (
  SELECT city, COUNT(DISTINCT orders.order_id) AS Orders_times,
         SUM(quantity*price) AS revenue
  FROM customers
  JOIN orders ON orders.cust_id = customers.cust_id
  JOIN order_items ON order_items.order_id = orders.order_id 
  GROUP BY city
) AS t;

-- CUSTOMER ORDER RANGE
SELECT name, MIN(order_date) AS first_order, MAX(order_date) AS last_order
FROM customers
JOIN orders ON orders.cust_id = customers.cust_id
JOIN order_items ON order_items.order_id = orders.order_id
GROUP BY name;

-- PRODUCT REVENUE RANK
SELECT product_name, revenue, RANK() OVER(ORDER BY revenue DESC) AS ranks
FROM (
  SELECT product_name, SUM(quantity*price) AS revenue
  FROM customers
  JOIN orders ON orders.cust_id = customers.cust_id
  JOIN order_items ON order_items.order_id = orders.order_id 
  GROUP BY product_name
) AS t;

-- TOP CUSTOMERS PER CITY
SELECT name, city, revenue, ranks
FROM (
  SELECT name, city, SUM(quantity*price) AS revenue,
         DENSE_RANK() OVER(PARTITION BY city ORDER BY SUM(quantity*price) DESC) AS ranks
  FROM customers
  JOIN orders ON customers.cust_id = orders.cust_id
  JOIN order_items ON orders.order_id = order_items.order_id
  GROUP BY name, city
) AS ranked_customers
WHERE ranks <= 2;
