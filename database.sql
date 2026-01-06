-- E-COMMERCE DATABASE SYSTEM
-- Author: [Your Name]
-- Date: January 6, 2026

DROP DATABASE IF EXISTS ecommerce;
CREATE DATABASE ecommerce;
USE ecommerce;

-- CREATE TABLES

CREATE TABLE customers (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    address VARCHAR(255),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE products (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    price DECIMAL(10, 2) NOT NULL,
    description TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE orders (
    id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT NOT NULL,
    order_date DATE NOT NULL,
    total_amount DECIMAL(10, 2) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (customer_id) REFERENCES customers(id) ON DELETE CASCADE
);

-- INSERT SAMPLE DATA

INSERT INTO customers (name, email, address) VALUES
('John Doe', 'john.doe@email.com', '123 Main St, New York, NY 10001'),
('Jane Smith', 'jane.smith@email.com', '456 Oak Ave, Los Angeles, CA 90001'),
('Bob Johnson', 'bob.johnson@email.com', '789 Pine Rd, Chicago, IL 60601'),
('Alice Williams', 'alice.williams@email.com', '321 Elm St, Houston, TX 77001'),
('Charlie Brown', 'charlie.brown@email.com', '654 Maple Dr, Phoenix, AZ 85001');

INSERT INTO products (name, price, description) VALUES
('Product A', 29.99, 'High-quality wireless headphones with noise cancellation'),
('Product B', 149.99, 'Smart fitness tracker with heart rate monitor'),
('Product C', 39.99, 'Portable bluetooth speaker with premium sound'),
('Product D', 199.99, 'Professional camera tripod with remote control'),
('Product E', 79.99, 'Ergonomic wireless keyboard and mouse combo');

INSERT INTO orders (customer_id, order_date, total_amount) VALUES
(1, DATE_SUB(CURDATE(), INTERVAL 5 DAY), 179.98),
(2, DATE_SUB(CURDATE(), INTERVAL 10 DAY), 149.99),
(1, DATE_SUB(CURDATE(), INTERVAL 15 DAY), 109.98),
(3, DATE_SUB(CURDATE(), INTERVAL 45 DAY), 199.99),
(4, DATE_SUB(CURDATE(), INTERVAL 20 DAY), 79.99),
(2, DATE_SUB(CURDATE(), INTERVAL 8 DAY), 29.99),
(5, DATE_SUB(CURDATE(), INTERVAL 2 DAY), 229.98),
(3, DATE_SUB(CURDATE(), INTERVAL 60 DAY), 39.99);

-- QUERY 1: Retrieve all customers who have placed an order in the last 30 days
SELECT DISTINCT c.id, c.name, c.email, c.address
FROM customers c
INNER JOIN orders o ON c.id = o.customer_id
WHERE o.order_date >= DATE_SUB(CURDATE(), INTERVAL 30 DAY)
ORDER BY c.name;

-- QUERY 2: Get the total amount of all orders placed by each customer
SELECT 
    c.id,
    c.name,
    c.email,
    COUNT(o.id) AS total_orders,
    COALESCE(SUM(o.total_amount), 0) AS total_spent
FROM customers c
LEFT JOIN orders o ON c.id = o.customer_id
GROUP BY c.id, c.name, c.email
ORDER BY total_spent DESC;

-- QUERY 3: Update the price of Product C to 45.00
UPDATE products
SET price = 45.00
WHERE name = 'Product C';

-- QUERY 4: Add a new column discount to the products table
ALTER TABLE products
ADD COLUMN discount DECIMAL(5, 2) DEFAULT 0.00;

-- QUERY 5: Retrieve the top 3 products with the highest price
SELECT id, name, price, description
FROM products
ORDER BY price DESC
LIMIT 3;

-- QUERY 6: Get the names of customers who have ordered Product A (requires order_items table)
SELECT DISTINCT c.id, c.name, c.email
FROM customers c
INNER JOIN orders o ON c.id = o.customer_id
INNER JOIN order_items oi ON o.id = oi.order_id
INNER JOIN products p ON oi.product_id = p.id
WHERE p.name = 'Product A'
ORDER BY c.name;

-- QUERY 7: Join orders and customers tables to retrieve customer name and order date
SELECT 
    o.id AS order_id,
    c.name AS customer_name,
    o.order_date,
    o.total_amount
FROM orders o
INNER JOIN customers c ON o.customer_id = c.id
ORDER BY o.order_date DESC;

-- QUERY 8: Retrieve orders with total amount greater than 150.00
SELECT 
    o.id AS order_id,
    c.name AS customer_name,
    o.order_date,
    o.total_amount
FROM orders o
INNER JOIN customers c ON o.customer_id = c.id
WHERE o.total_amount > 150.00
ORDER BY o.total_amount DESC;

-- QUERY 9: Normalize the database - Create order_items table
CREATE TABLE order_items (
    id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT NOT NULL,
    product_id INT NOT NULL,
    quantity INT NOT NULL DEFAULT 1,
    price_at_purchase DECIMAL(10, 2) NOT NULL,
    FOREIGN KEY (order_id) REFERENCES orders(id) ON DELETE CASCADE,
    FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE
);

INSERT INTO order_items (order_id, product_id, quantity, price_at_purchase) VALUES
(1, 2, 1, 149.99),
(1, 1, 1, 29.99),
(2, 2, 1, 149.99),
(3, 5, 1, 79.99),
(3, 1, 1, 29.99),
(4, 4, 1, 199.99),
(5, 5, 1, 79.99),
(6, 1, 1, 29.99),
(7, 2, 1, 149.99),
(7, 5, 1, 79.99),
(8, 3, 1, 39.99);

-- QUERY 10: Retrieve the average total of all orders
SELECT 
    COUNT(id) AS total_orders,
    AVG(total_amount) AS average_order_total,
    MIN(total_amount) AS minimum_order,
    MAX(total_amount) AS maximum_order,
    SUM(total_amount) AS total_revenue
FROM orders;

-- ADDITIONAL QUERY: Verify normalization - Show order details with products
SELECT 
    o.id AS order_id,
    c.name AS customer_name,
    o.order_date,
    p.name AS product_name,
    oi.quantity,
    oi.price_at_purchase,
    (oi.quantity * oi.price_at_purchase) AS line_total,
    o.total_amount AS order_total
FROM orders o
INNER JOIN customers c ON o.customer_id = c.id
INNER JOIN order_items oi ON o.id = oi.order_id
INNER JOIN products p ON oi.product_id = p.id
ORDER BY o.id, oi.id;