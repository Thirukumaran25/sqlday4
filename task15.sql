create database shoppingcart_db;
use shoppingcart_db;


CREATE TABLE users (
    user_id INT PRIMARY KEY,
    username VARCHAR(100),
    email VARCHAR(100) UNIQUE
);


INSERT INTO users (user_id, username, email) VALUES
(1, 'Alice Johnson', 'alice@example.com'),
(2, 'Bob Williams', 'bob@example.com'),
(3, 'Charlie Davis', 'charlie@example.com');


CREATE TABLE products (
    product_id INT PRIMARY KEY,
    product_name VARCHAR(100),
    category VARCHAR(50),
    price DECIMAL(10, 2)
);


INSERT INTO products (product_id, product_name, category, price) VALUES
(101, 'Laptop', 'Electronics', 1200.00),
(102, 'Keyboard', 'Electronics', 75.00),
(103, 'T-Shirt', 'Apparel', 25.00),
(104, 'Coffee Mug', 'Home Goods', 15.00);


CREATE TABLE carts (
    cart_id INT PRIMARY KEY,
    user_id INT,
    creation_date DATE,
    cart_status VARCHAR(20),
    FOREIGN KEY (user_id) REFERENCES users(user_id)
);



INSERT INTO carts (cart_id, user_id, creation_date, cart_status) VALUES
(501, 1, '2025-07-25', 'Completed'),
(502, 2, '2025-07-28', 'Abandoned'),
(503, 1, '2025-07-29', 'Abandoned'),
(504, 3, '2025-07-30', 'Completed'),
(505, 2, '2025-07-31', 'Abandoned'),
(506, 1, '2025-08-01', 'Abandoned'),
(507, 2, '2025-08-01', 'Abandoned'),
(508, 1, '2025-08-02', 'Completed');



CREATE TABLE orders (
    order_id INT PRIMARY KEY,
    cart_id INT,
    order_date DATE,
    total_amount DECIMAL(10, 2),
    FOREIGN KEY (cart_id) REFERENCES carts(cart_id)
);



INSERT INTO orders (order_id, cart_id, order_date, total_amount) VALUES
(601, 501, '2025-07-26', 1275.00),
(602, 504, '2025-07-30', 25.00),
(603, 508, '2025-08-02', 15.00);



CREATE TABLE cart_items (
    cart_item_id INT PRIMARY KEY,
    cart_id INT,
    product_id INT,
    quantity INT,
    FOREIGN KEY (cart_id) REFERENCES carts(cart_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);



INSERT INTO cart_items (cart_item_id, cart_id, product_id, quantity) VALUES
(701, 501, 101, 1),
(702, 501, 102, 1),
(703, 502, 103, 1),
(704, 503, 104, 1), 
(705, 504, 103, 1),
(706, 505, 104, 1),
(707, 506, 104, 1), 
(708, 507, 104, 1), 
(709, 508, 104, 1);



SELECT
    u.username,
    COUNT(c.cart_id) AS total_abandoned_carts
FROM
    users u
JOIN
    carts c ON u.user_id = c.user_id
WHERE
    c.cart_status = 'Abandoned'
GROUP BY
    u.username
HAVING
    COUNT(c.cart_id) > 3
ORDER BY
    total_abandoned_carts DESC;
    
    
    
SELECT
    c.cart_id,
    c.creation_date,
    CASE
        WHEN o.order_id IS NOT NULL THEN 'Completed'
        ELSE 'Abandoned'
    END AS final_cart_status
FROM
    carts c
LEFT JOIN
    orders o ON c.cart_id = o.cart_id
ORDER BY
    c.cart_id;
    
    
    

SELECT
    p.product_name,
    ci.quantity AS items_added,
    'Added to Cart' AS status
FROM
    cart_items ci
JOIN
    products p ON ci.product_id = p.product_id

UNION

SELECT
    p.product_name,
    ci.quantity AS items_purchased,
    'Purchased' AS status
FROM
    cart_items ci
JOIN
    carts c ON ci.cart_id = c.cart_id
JOIN
    orders o ON c.cart_id = o.cart_id
JOIN
    products p ON ci.product_id = p.product_id
ORDER BY
    product_name, status;
    
    
    
SELECT
    u.username,
    p.product_name,
    COUNT(ci.product_id) AS abandoned_count
FROM
    users u
JOIN
    carts c ON u.user_id = c.user_id
JOIN
    cart_items ci ON c.cart_id = ci.cart_id
JOIN
    products p ON ci.product_id = p.product_id
WHERE
    c.cart_status = 'Abandoned'
GROUP BY
    u.username, p.product_name
HAVING
    COUNT(ci.product_id) = (
        SELECT MAX(sub_abandoned_count)
        FROM (
            SELECT
                product_id,
                COUNT(ci2.product_id) AS sub_abandoned_count
            FROM
                carts c2
            JOIN
                cart_items ci2 ON c2.cart_id = ci2.cart_id
            WHERE
                c2.user_id = u.user_id AND c2.cart_status = 'Abandoned'
            GROUP BY
                product_id
        ) AS most_abandoned_products
    )
ORDER BY
    u.username, abandoned_count DESC;
    
    
    
SELECT
    c.cart_id,
    c.user_id,
    c.creation_date
FROM
    carts c
WHERE
    c.cart_status = 'Abandoned'
    AND c.creation_date BETWEEN DATE_SUB('2025-08-02', INTERVAL 7 DAY) AND '2025-08-02'
ORDER BY
    c.creation_date DESC;
    
    
    
SELECT
    u.username,
    COUNT(c.cart_id) AS total_carts,
    COUNT(o.order_id) AS completed_carts,
    (COUNT(o.order_id) * 100.0 / COUNT(c.cart_id)) AS conversion_rate_percentage
FROM
    users u
LEFT JOIN
    carts c ON u.user_id = c.user_id
LEFT JOIN
    orders o ON c.cart_id = o.cart_id
GROUP BY
    u.username
ORDER BY
    conversion_rate_percentage DESC;
    
    
