create database onlinefood_db;
use onlinefood_db;


CREATE TABLE restaurants (
    restaurant_id INT PRIMARY KEY,
    restaurant_name VARCHAR(100),
    area VARCHAR(50)
);


INSERT INTO restaurants (restaurant_id, restaurant_name, area) VALUES
(101, 'Pizza Palace', 'Anna Nagar'),
(102, 'Spice Garden', 'T. Nagar'),
(103, 'Burger Barn', 'Anna Nagar'),
(104, 'Dosa Hut', 'T. Nagar');


CREATE TABLE customers (
    customer_id INT PRIMARY KEY,
    customer_name VARCHAR(100),
    area VARCHAR(50)
);


INSERT INTO customers (customer_id, customer_name, area) VALUES
(1, 'Alice Johnson', 'Anna Nagar'),
(2, 'Bob Williams', 'T. Nagar'),
(3, 'Charlie Davis', 'Anna Nagar'),
(4, 'Diana Evans', 'T. Nagar');


CREATE TABLE dishes (
    dish_id INT PRIMARY KEY,
    dish_name VARCHAR(100),
    price DECIMAL(10, 2)
);


INSERT INTO dishes (dish_id, dish_name, price) VALUES
(501, 'Margherita Pizza', 350.00),
(502, 'Veg Biryani', 250.00),
(503, 'Chicken Burger', 200.00),
(504, 'Plain Dosa', 80.00);


CREATE TABLE orders (
    order_id INT PRIMARY KEY,
    customer_id INT,
    restaurant_id INT,
    dish_id INT,
    quantity INT,
    total_amount DECIMAL(10, 2),
    order_type VARCHAR(50), -- 'Delivery' or 'Pickup'
    delivery_date DATE,
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    FOREIGN KEY (restaurant_id) REFERENCES restaurants(restaurant_id),
    FOREIGN KEY (dish_id) REFERENCES dishes(dish_id)
);


INSERT INTO orders (order_id, customer_id, restaurant_id, dish_id, quantity, total_amount, order_type, delivery_date) VALUES
(1001, 1, 101, 501, 2, 700.00, 'Delivery', '2025-07-28'),
(1002, 2, 102, 502, 3, 750.00, 'Pickup', '2025-07-29'),
(1003, 3, 103, 503, 1, 200.00, 'Delivery', '2025-07-29'),
(1004, 4, 104, 504, 2, 160.00, 'Pickup', '2025-07-30'),
(1005, 1, 101, 501, 1, 350.00, 'Delivery', '2025-07-30'),
(1006, 2, 102, 502, 1, 250.00, 'Delivery', '2025-08-01'),
(1007, 3, 103, 503, 5, 1000.00, 'Pickup', '2025-08-01'),
(1008, 4, 104, 504, 1, 80.00, 'Delivery', '2025-08-02');



SELECT
    d.dish_name,
    SUM(o.quantity) AS total_quantity_sold,
    (
        SELECT SUM(quantity) FROM orders
    ) AS grand_total_dishes_sold,
    (SUM(o.quantity) * 100.0 / (
        SELECT SUM(quantity) FROM orders
    )) AS popularity_percentage
FROM
    orders o
JOIN
    dishes d ON o.dish_id = d.dish_id
GROUP BY
    d.dish_name
ORDER BY
    popularity_percentage DESC;
    
    
    
SELECT
    r.area,
    SUM(orders_per_restaurant.total_orders) AS total_order_volume
FROM
    restaurants r
JOIN
    (
        SELECT
            restaurant_id,
            COUNT(order_id) AS total_orders
        FROM
            orders
        GROUP BY
            restaurant_id
    ) AS orders_per_restaurant ON r.restaurant_id = orders_per_restaurant.restaurant_id
GROUP BY
    r.area
ORDER BY
    total_order_volume DESC;
    
    

SELECT
    c.customer_name,
    COUNT(o.order_id) AS total_orders,
    CASE
        WHEN COUNT(o.order_id) >= 2 THEN 'High Volume'
        WHEN COUNT(o.order_id) = 1 THEN 'Medium Volume'
        ELSE 'Low Volume'
    END AS customer_category
FROM
    customers c
JOIN
    orders o ON c.customer_id = o.customer_id
GROUP BY
    c.customer_name
ORDER BY
    total_orders DESC;
    
    
    
SELECT
    c.customer_name,
    c.area,
    o.total_amount AS highest_order_amount
FROM
    customers c
JOIN
    orders o ON c.customer_id = o.customer_id
WHERE
    o.total_amount = (
        SELECT MAX(o2.total_amount)
        FROM orders o2
        JOIN customers c2 ON o2.customer_id = c2.customer_id
        WHERE c2.area = c.area
    )
ORDER BY
    highest_order_amount DESC;
    
    
    

SELECT
    'Delivery' AS order_type,
    COUNT(order_id) AS total_orders,
    SUM(total_amount) AS total_revenue
FROM
    orders
WHERE
    order_type = 'Delivery'

UNION ALL

SELECT
    'Pickup' AS order_type,
    COUNT(order_id) AS total_orders,
    SUM(total_amount) AS total_revenue
FROM
    orders
WHERE
    order_type = 'Pickup';
    
    
    
SELECT
    delivery_date,
    COUNT(order_id) AS total_orders,
    SUM(total_amount) AS daily_revenue
FROM
    orders
GROUP BY
    delivery_date
ORDER BY
    delivery_date DESC;
    
    
    
