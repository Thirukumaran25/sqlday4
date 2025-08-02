create database sales_chain_db;
use sales_chain_db;


CREATE TABLE stores (
    store_id INT PRIMARY KEY,
    store_name VARCHAR(100),
    region VARCHAR(50)
);


INSERT INTO stores (store_id, store_name, region) VALUES
(1, 'Store A', 'North'),
(2, 'Store B', 'South'),
(3, 'Store C', 'North'),
(4, 'Online Store', 'Online');


CREATE TABLE products (
    product_id INT PRIMARY KEY,
    product_name VARCHAR(100),
    category VARCHAR(50)
);


INSERT INTO products (product_id, product_name, category) VALUES
(101, 'Smartphone', 'Electronics'),
(102, 'Laptop', 'Electronics'),
(103, 'T-Shirt', 'Apparel'),
(104, 'Jeans', 'Apparel'),
(105, 'Headphones', 'Electronics');


CREATE TABLE employees (
    employee_id INT PRIMARY KEY,
    employee_name VARCHAR(100),
    store_id INT,
    region VARCHAR(50),
    FOREIGN KEY (store_id) REFERENCES stores(store_id)
);


INSERT INTO employees (employee_id, employee_name, store_id, region) VALUES
(201, 'Mark', 1, 'North'),
(202, 'Sara', 1, 'North'),
(203, 'John', 2, 'South'),
(204, 'Emily', 3, 'North'),
(205, 'David', 4, 'Online');


CREATE TABLE sales (
    sale_id INT PRIMARY KEY,
    employee_id INT,
    store_id INT,
    product_id INT,
    sale_date DATE,
    quantity INT,
    unit_price DECIMAL(10, 2),
    is_online BOOLEAN,
    FOREIGN KEY (employee_id) REFERENCES employees(employee_id),
    FOREIGN KEY (store_id) REFERENCES stores(store_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);


INSERT INTO sales (sale_id, employee_id, store_id, product_id, sale_date, quantity, unit_price, is_online) VALUES
(1001, 201, 1, 101, '2025-05-10', 5, 500.00, FALSE),
(1002, 203, 2, 102, '2025-06-15', 2, 1200.00, FALSE),
(1003, 202, 1, 103, '2025-07-20', 10, 25.00, FALSE),
(1004, 204, 3, 104, '2025-06-01', 8, 40.00, FALSE),
(1005, 205, 4, 101, '2025-05-25', 15, 500.00, TRUE), 
(1006, 201, 1, 105, '2025-07-05', 3, 75.00, FALSE),
(1007, 203, 2, 103, '2025-08-01', 20, 25.00, FALSE),
(1008, 205, 4, 102, '2025-07-15', 7, 1200.00, TRUE),
(1009, 204, 3, 105, '2025-08-01', 5, 75.00, FALSE);


SELECT
    s.store_name,
    SUM(sl.quantity * sl.unit_price) AS store_revenue,
    (
        SELECT SUM(quantity * unit_price) FROM sales
    ) AS total_revenue,
    (SUM(sl.quantity * sl.unit_price) * 100.0 / (
        SELECT SUM(quantity * unit_price) FROM sales
    )) AS percentage_of_total
FROM
    sales sl
JOIN
    stores s ON sl.store_id = s.store_id
GROUP BY
    s.store_name
ORDER BY
    store_revenue DESC;
    
    
SELECT
    e.region,
    e.employee_name,
    SUM(s.quantity * s.unit_price) AS total_sales
FROM
    employees e
JOIN
    sales s ON e.employee_id = s.employee_id
GROUP BY
    e.region, e.employee_name
HAVING
    SUM(s.quantity * s.unit_price) = (
        SELECT MAX(sub_sales)
        FROM (
            SELECT
                employee_id,
                SUM(quantity * unit_price) AS sub_sales
            FROM
                sales
            WHERE
                employee_id IN (
                    SELECT employee_id FROM employees WHERE region = e.region
                )
            GROUP BY
                employee_id
        ) AS regional_sales
    )
ORDER BY
    e.region;
    
    

SELECT
    sale_date,
    SUM(quantity * unit_price) AS daily_revenue,
    'Offline' AS sales_channel
FROM
    sales
WHERE
    is_online = FALSE
GROUP BY
    sale_date

UNION

SELECT
    sale_date,
    SUM(quantity * unit_price) AS daily_revenue,
    'Online' AS sales_channel
FROM
    sales
WHERE
    is_online = TRUE
GROUP BY
    sale_date
ORDER BY
    sale_date;
    
    
SELECT
    p.product_name,
    SUM(s.quantity * s.unit_price) AS total_product_revenue,
    CASE
        WHEN SUM(s.quantity * s.unit_price) >= 10000 THEN 'Top Seller'
        WHEN SUM(s.quantity * s.unit_price) >= 5000 THEN 'Medium Seller'
        ELSE 'Low Seller'
    END AS sales_category
FROM
    sales s
JOIN
    products p ON s.product_id = p.product_id
GROUP BY
    p.product_name
ORDER BY
    total_product_revenue DESC;
    
    

SELECT
    YEAR(sale_date) AS sales_year,
    MONTH(sale_date) AS sales_month,
    SUM(quantity * unit_price) AS monthly_revenue
FROM
    sales
GROUP BY
    sales_year, sales_month
ORDER BY
    sales_year, sales_month;
    

SELECT
    st.store_name,
    st.region,
    COUNT(DISTINCT e.employee_id) AS number_of_employees,
    SUM(s.quantity * s.unit_price) AS total_store_revenue,
    SUM(s.quantity) AS total_items_sold
FROM
    stores st
JOIN
    sales s ON st.store_id = s.store_id
JOIN
    employees e ON st.store_id = e.store_id
GROUP BY
    st.store_name, st.region
ORDER BY
    total_store_revenue DESC;
    
    
