create database warehousestock_db;
use warehousestock_db;


CREATE TABLE suppliers (
    supplier_id INT PRIMARY KEY,
    supplier_name VARCHAR(100)
);


INSERT INTO suppliers (supplier_id, supplier_name) VALUES
(1, 'Tech Supplies Inc.'),
(2, 'Global Distributors Ltd.'),
(3, 'Local Goods Co.');


CREATE TABLE products (
    product_id INT PRIMARY KEY,
    product_name VARCHAR(100),
    supplier_id INT,
    reorder_level INT,
    FOREIGN KEY (supplier_id) REFERENCES suppliers(supplier_id)
);


INSERT INTO products (product_id, product_name, supplier_id, reorder_level) VALUES
(101, 'Wireless Mouse', 1, 50),
(102, 'USB-C Cable', 1, 100),
(103, 'Notebook', 2, 20),
(104, 'Pen Set', 3, 30);


CREATE TABLE inventory (
    inventory_id INT PRIMARY KEY,
    product_id INT,
    quantity INT,
    location_type VARCHAR(50), 
    expiry_date DATE,
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);


INSERT INTO inventory (inventory_id, product_id, quantity, location_type, expiry_date) VALUES
(501, 101, 45, 'Online', '2026-05-30'),
(502, 101, 60, 'Offline', '2026-05-30'),
(503, 102, 120, 'Online', '2027-01-01'),
(504, 103, 15, 'Offline', '2025-09-15'),
(505, 104, 35, 'Online', '2025-10-01'),
(506, 104, 25, 'Offline', '2025-10-01');


CREATE TABLE orders (
    order_id INT PRIMARY KEY,
    product_id INT,
    quantity INT,
    order_date DATE,
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);


INSERT INTO orders (order_id, product_id, quantity, order_date) VALUES
(1001, 101, 15, '2025-07-20'),
(1002, 102, 50, '2025-07-21'),
(1003, 104, 20, '2025-07-22'),
(1004, 101, 10, '2025-07-25'),
(1005, 103, 5, '2025-07-28');


CREATE TABLE deliveries (
    delivery_id INT PRIMARY KEY,
    supplier_id INT,
    product_id INT,
    expected_delivery_date DATE,
    actual_delivery_date DATE,
    FOREIGN KEY (supplier_id) REFERENCES suppliers(supplier_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);


INSERT INTO deliveries (delivery_id, supplier_id, product_id, expected_delivery_date, actual_delivery_date) VALUES
(2001, 1, 101, '2025-07-25', '2025-07-26'), 
(2002, 2, 103, '2025-08-01', '2025-08-01'), 
(2003, 1, 102, '2025-07-30', '2025-07-31'),
(2004, 3, 104, '2025-07-25', '2025-07-28'); 


SELECT
    p.product_name,
    SUM(i.quantity) AS current_stock,
    p.reorder_level
FROM
    products p
JOIN
    inventory i ON p.product_id = i.product_id
GROUP BY
    p.product_name, p.reorder_level
HAVING
    SUM(i.quantity) < p.reorder_level
ORDER BY
    p.product_name;
    
    
SELECT
    p.product_name,
    SUM(o.quantity) AS total_orders,
    CASE
        WHEN SUM(o.quantity) >= 30 THEN 'Fast Moving'
        WHEN SUM(o.quantity) >= 15 THEN 'Medium Moving'
        ELSE 'Slow Moving'
    END AS movement_category
FROM
    products p
JOIN
    orders o ON p.product_id = o.product_id
GROUP BY
    p.product_name
ORDER BY
    total_orders DESC;
    
    
SELECT
    s.supplier_name,
    COUNT(d.delivery_id) AS delayed_deliveries
FROM
    suppliers s
JOIN
    deliveries d ON s.supplier_id = d.supplier_id
WHERE
    d.actual_delivery_date > d.expected_delivery_date
GROUP BY
    s.supplier_name
HAVING
    COUNT(d.delivery_id) = (
        SELECT MIN(delayed_count)
        FROM (
            SELECT
                COUNT(d2.delivery_id) AS delayed_count
            FROM
                deliveries d2
            WHERE
                d2.actual_delivery_date > d2.expected_delivery_date
            GROUP BY
                d2.supplier_id
        ) AS supplier_delays
    )
ORDER BY
    delayed_deliveries ASC;
    
    

SELECT
    s.supplier_name,
    COUNT(DISTINCT o.order_id) AS total_orders,
    COUNT(d.delivery_id) AS total_deliveries,
    (COUNT(d.delivery_id) * 100.0 / COUNT(DISTINCT o.order_id)) AS fulfillment_rate_percentage
FROM
    suppliers s
JOIN
    products p ON s.supplier_id = p.supplier_id
JOIN
    orders o ON p.product_id = o.product_id
LEFT JOIN
    deliveries d ON s.supplier_id = d.supplier_id AND o.product_id = d.product_id
GROUP BY
    s.supplier_name
ORDER BY
    fulfillment_rate_percentage DESC;
    
    

SELECT
    p.product_name,
    i.quantity,
    i.location_type
FROM
    inventory i
JOIN
    products p ON i.product_id = p.product_id
WHERE
    i.location_type = 'Online'

UNION ALL

SELECT
    p.product_name,
    i.quantity,
    i.location_type
FROM
    inventory i
JOIN
    products p ON i.product_id = p.product_id
WHERE
    i.location_type = 'Offline'
ORDER BY
    product_name, location_type;
    
    
SELECT
    p.product_name,
    i.quantity,
    i.location_type,
    i.expiry_date,
    DATEDIFF(i.expiry_date, '2025-08-02') AS days_until_expiry
FROM
    inventory i
JOIN
    products p ON i.product_id = p.product_id
WHERE
    DATEDIFF(i.expiry_date, '2025-08-02') BETWEEN 0 AND 90
ORDER BY
    days_until_expiry;
    
    
