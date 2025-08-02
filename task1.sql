create database customer_bd;
use customer_bd;


CREATE TABLE customers (
    customer_id INT PRIMARY KEY,
    name VARCHAR(100),
    email VARCHAR(100) UNIQUE,
    join_date DATE
);


INSERT INTO customers (customer_id, name, email, join_date) VALUES
(1, 'Alice Johnson', 'alice@example.com', '2024-01-15'),
(2, 'Bob Williams', 'bob@example.com', '2025-02-20'),
(3, 'Charlie Davis', 'charlie@example.com', '2024-05-10'),
(4, 'Diana Evans', 'diana@example.com', '2025-03-01'),
(5, 'Edward White', 'edward@example.com', '2024-08-25');


CREATE TABLE products (
    product_id INT PRIMARY KEY,
    product_name VARCHAR(100),
    category VARCHAR(50),
    price DECIMAL(10, 2)
);


INSERT INTO products (product_id, product_name, category, price) VALUES
(101, 'Laptop', 'Electronics', 1200.00),
(102, 'Keyboard', 'Accessories', 75.00),
(103, 'Mouse', 'Accessories', 30.00),
(104, 'Monitor', 'Electronics', 300.00),
(105, 'Coffee Maker', 'Home Appliances', 95.00);


CREATE TABLE orders (
    order_id INT PRIMARY KEY,
    customer_id INT,
    order_date DATE,
    total_amount DECIMAL(10, 2),
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);


INSERT INTO orders (order_id, customer_id, order_date, total_amount) VALUES
(1001, 1, '2024-02-01', 1275.00),
(1002, 3, '2024-06-15', 30.00),
(1003, 1, '2024-07-20', 300.00),
(1004, 2, '2025-04-10', 1200.00),
(1005, 5, '2024-09-05', 95.00),
(1006, 1, '2024-08-10', 75.00),
(1007, 3, '2025-06-25', 150.00),
(1008, 4, '2025-05-15', 30.00);


CREATE TABLE order_items (
    order_item_id INT PRIMARY KEY,
    order_id INT,
    product_id INT,
    quantity INT,
    price DECIMAL(10, 2),
    FOREIGN KEY (order_id) REFERENCES orders(order_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);


INSERT INTO order_items (order_item_id, order_id, product_id, quantity, price) VALUES
(2001, 1001, 101, 1, 1200.00),
(2002, 1001, 102, 1, 75.00),
(2003, 1002, 103, 1, 30.00),
(2004, 1003, 104, 1, 300.00),
(2005, 1004, 101, 1, 1200.00),
(2006, 1005, 105, 1, 95.00),
(2007, 1006, 102, 1, 75.00),
(2008, 1007, 103, 5, 30.00),
(2009, 1008, 103, 1, 30.00);


CREATE TABLE reviews (
    review_id INT PRIMARY KEY,
    customer_id INT,
    product_id INT,
    rating INT,
    review_date DATE,
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);


INSERT INTO reviews (review_id, customer_id, product_id, rating, review_date) VALUES
(3001, 1, 101, 5, '2024-02-05'),
(3002, 3, 103, 4, '2024-06-18'),
(3003, 2, 101, 5, '2025-04-12'),
(3004, 5, 105, 4, '2024-09-07'),
(3005, 1, 104, 3, '2024-07-22');


SELECT
    c.customer_id,
    c.name,
    SUM(o.total_amount) AS total_spending,
    (
        SELECT AVG(o2.total_amount)
        FROM orders o2
        WHERE o2.customer_id = c.customer_id
    ) AS average_order_value
FROM
    customers c
JOIN
    orders o ON c.customer_id = o.customer_id
GROUP BY
    c.customer_id, c.name
ORDER BY
    total_spending DESC;
    
    
SELECT
    p.product_name,
    product_revenue.total_revenue
FROM
    products p
JOIN
    (
        SELECT
            oi.product_id,
            SUM(oi.price * oi.quantity) AS total_revenue
        FROM
            order_items oi
        GROUP BY
            oi.product_id
    ) AS product_revenue ON p.product_id = product_revenue.product_id
ORDER BY
    total_revenue DESC;
    
    
    
SELECT
    o.order_id,
    o.customer_id,
    o.total_amount,
    (
        SELECT AVG(o2.total_amount)
        FROM orders o2
        WHERE o2.customer_id = o.customer_id
    ) AS customer_average_order_value
FROM
    orders o
WHERE
    o.total_amount > (
        SELECT AVG(o3.total_amount)
        FROM orders o3
        WHERE o3.customer_id = o.customer_id
    );
    
    
SELECT
    customer_id,
    name,
    'Old Customer' AS customer_type
FROM
    customers
WHERE
    join_date < '2025-01-01'

UNION

SELECT
    customer_id,
    name,
    'New Customer' AS customer_type
FROM
    customers
WHERE
    join_date >= '2025-01-01'
ORDER BY
    join_date DESC;
    


 SELECT
    c.customer_id,
    c.name,
    SUM(o.total_amount) AS total_spending,
    CASE
        WHEN SUM(o.total_amount) >= 1500 THEN 'High Spender'
        WHEN SUM(o.total_amount) >= 500 AND SUM(o.total_amount) < 1500 THEN 'Medium Spender'
        ELSE 'Low Spender'
    END AS spending_category
FROM
    customers c
JOIN
    orders o ON c.customer_id = o.customer_id
GROUP BY
    c.customer_id, c.name
ORDER BY
    total_spending DESC;
    

SELECT
    o.order_id,
    o.customer_id,
    o.order_date,
    o.total_amount
FROM
    orders o
WHERE
    YEAR(o.order_date) = YEAR(CURRENT_DATE());
    
