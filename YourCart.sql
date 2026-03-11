DROP TABLE IF EXISTS ratings;
DROP TABLE IF EXISTS payments;
DROP TABLE IF EXISTS order_items;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS customers;

-- Customers Table
CREATE TABLE customers (
    customer_id SERIAL PRIMARY KEY,
    customer_name VARCHAR(100),
    city VARCHAR(50),
    signup_date DATE
);

-- Products Table
CREATE TABLE products (
    product_id SERIAL PRIMARY KEY,
    product_name VARCHAR(100),
    brand VARCHAR(50),
    category VARCHAR(50),
    price DECIMAL(10,2)
);

-- Orders Table
CREATE TABLE orders (
    order_id SERIAL PRIMARY KEY,
    customer_id INT,
    order_date DATE,
    order_status VARCHAR(20),

    FOREIGN KEY (customer_id)
    REFERENCES customers(customer_id)
);

-- Order Items Table
CREATE TABLE order_items (
    order_item_id SERIAL PRIMARY KEY,
    order_id INT,
    product_id INT,
    quantity INT,
    item_price DECIMAL(10,2),

    FOREIGN KEY (order_id)
    REFERENCES orders(order_id),

    FOREIGN KEY (product_id)
    REFERENCES products(product_id)
);

-- Payments Table
CREATE TABLE payments (
    payment_id SERIAL PRIMARY KEY,
    order_id INT,
    payment_method VARCHAR(50),
    payment_status VARCHAR(20),
    amount DECIMAL(10,2),

    FOREIGN KEY (order_id)
    REFERENCES orders(order_id)
);

-- Ratings Table
CREATE TABLE ratings (
    rating_id SERIAL PRIMARY KEY,
    order_id INT,
    customer_id INT,
    rating INT,
    review_date DATE,

    FOREIGN KEY (order_id)
    REFERENCES orders(order_id),

    FOREIGN KEY (customer_id)
    REFERENCES customers(customer_id)
);




-- Total Sales (360.61M)
SELECT 
SUM(quantity * item_price) AS total_sales
FROM order_items;

-- Customers Purchased (50K)
SELECT 
COUNT(DISTINCT customer_id) AS customers_purchased
FROM orders;

-- Happy Customers (Ratings 4+)
SELECT 
COUNT(*) AS happy_customers
FROM ratings
WHERE rating >= 4;

-- Sales Comparison (Last Year vs Total Sales)
SELECT
SUM(CASE 
        WHEN EXTRACT(YEAR FROM order_date) = EXTRACT(YEAR FROM CURRENT_DATE)
        THEN quantity * item_price 
    END) AS total_sales,

SUM(CASE 
        WHEN EXTRACT(YEAR FROM order_date) = EXTRACT(YEAR FROM CURRENT_DATE)-1
        THEN quantity * item_price 
    END) AS sales_last_year

FROM orders o
JOIN order_items oi
ON o.order_id = oi.order_id;


-- Payment Status Chart
SELECT 
payment_status,
SUM(amount) AS total_amount
FROM payments
GROUP BY payment_status;

-- Last Year Sales by Category
SELECT 
p.category,
SUM(oi.quantity * oi.item_price) AS last_year_sales
FROM orders o
JOIN order_items oi 
ON o.order_id = oi.order_id
JOIN products p 
ON oi.product_id = p.product_id
WHERE EXTRACT(YEAR FROM o.order_date) = EXTRACT(YEAR FROM CURRENT_DATE)-1
GROUP BY p.category
ORDER BY last_year_sales DESC;

-- Top Customers
SELECT 
c.customer_name,
SUM(oi.quantity * oi.item_price) AS total_spending
FROM customers c
JOIN orders o 
ON c.customer_id = o.customer_id
JOIN order_items oi 
ON o.order_id = oi.order_id
GROUP BY c.customer_name
ORDER BY total_spending DESC
LIMIT 5;

-- Total Sales by Brand
SELECT 
p.brand,
SUM(oi.quantity * oi.item_price) AS total_sales
FROM order_items oi
JOIN products p
ON oi.product_id = p.product_id
GROUP BY p.brand
ORDER BY total_sales DESC;

-- Sales by Quarter (for slicer)
SELECT
EXTRACT(QUARTER FROM order_date) AS quarter,
SUM(oi.quantity * oi.item_price) AS sales
FROM orders o
JOIN order_items oi
ON o.order_id = oi.order_id
GROUP BY quarter
ORDER BY quarter;


-- Average Order Value (Advanced KPI)
SELECT 
SUM(oi.quantity * oi.item_price) / COUNT(DISTINCT o.order_id) AS avg_order_value
FROM orders o
JOIN order_items oi
ON o.order_id = oi.order_id;