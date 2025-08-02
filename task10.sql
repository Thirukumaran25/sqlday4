create database realestate_db;
use realestate_db;


CREATE TABLE agents (
    agent_id INT PRIMARY KEY,
    agent_name VARCHAR(100),
    city VARCHAR(50)
);


INSERT INTO agents (agent_id, agent_name, city) VALUES
(101, 'David Lee', 'Chennai'),
(102, 'Maria Garcia', 'Bangalore'),
(103, 'James Chen', 'Chennai'),
(104, 'Jessica Alba', 'Mumbai');


CREATE TABLE clients (
    client_id INT PRIMARY KEY,
    client_name VARCHAR(100)
);


INSERT INTO clients (client_id, client_name) VALUES
(201, 'Happy Home Buyers'),
(202, 'Commercial Inc.'),
(203, 'Residential Ventures');


CREATE TABLE properties (
    property_id INT PRIMARY KEY,
    agent_id INT,
    city VARCHAR(50),
    listing_date DATE,
    property_type VARCHAR(50), -- 'House', 'Apartment', 'Office'
    listing_status VARCHAR(20), -- 'Listed', 'Sold'
    FOREIGN KEY (agent_id) REFERENCES agents(agent_id)
);


INSERT INTO properties (property_id, agent_id, city, listing_date, property_type, listing_status) VALUES
(301, 101, 'Chennai', '2025-05-01', 'House', 'Sold'),
(302, 102, 'Bangalore', '2025-04-15', 'Apartment', 'Sold'),
(303, 103, 'Chennai', '2025-06-10', 'Office', 'Listed'),
(304, 101, 'Chennai', '2025-05-20', 'Apartment', 'Sold'),
(305, 104, 'Mumbai', '2025-07-01', 'House', 'Listed');


CREATE TABLE sales (
    sale_id INT PRIMARY KEY,
    property_id INT,
    client_id INT,
    sale_price DECIMAL(15, 2),
    sale_date DATE,
    FOREIGN KEY (property_id) REFERENCES properties(property_id),
    FOREIGN KEY (client_id) REFERENCES clients(client_id)
);


INSERT INTO sales (sale_id, property_id, client_id, sale_price, sale_date) VALUES
(401, 301, 201, 5500000.00, '2025-05-25'),
(402, 302, 202, 8000000.00, '2025-05-05'),
(403, 304, 203, 3200000.00, '2025-06-10');



SELECT
    a.agent_name,
    SUM(s.sale_price) AS total_sales
FROM
    agents a
JOIN
    properties p ON a.agent_id = p.agent_id
JOIN
    sales s ON p.property_id = s.property_id
GROUP BY
    a.agent_name
HAVING
    SUM(s.sale_price) > (
        SELECT AVG(total_agent_sales)
        FROM (
            SELECT SUM(sale_price) AS total_agent_sales
            FROM sales
            GROUP BY agent_id
        ) AS agent_sales
    )
ORDER BY
    total_sales DESC;
    
    
    
SELECT
    property_id,
    property_type,
    CASE
        WHEN property_type IN ('House', 'Apartment') THEN 'Residential'
        WHEN property_type IN ('Office') THEN 'Commercial'
        ELSE 'Other'
    END AS property_category
FROM
    properties
ORDER BY
    property_id;
    
    

SELECT
    p.property_id,
    p.city,
    p.property_type,
    p.listing_status,
    s.sale_price,
    s.sale_date
FROM
    properties p
JOIN
    sales s ON p.property_id = s.property_id
WHERE
    p.listing_status = 'Sold'

UNION ALL

SELECT
    p.property_id,
    p.city,
    p.property_type,
    p.listing_status,
    NULL AS sale_price,
    NULL AS sale_date
FROM
    properties p
WHERE
    p.listing_status = 'Listed'
ORDER BY
    listing_status, property_id;
    
    
SELECT
    a.agent_name,
    s.sale_price AS highest_sale_price
FROM
    agents a
JOIN
    properties p ON a.agent_id = p.agent_id
JOIN
    sales s ON p.property_id = s.property_id
WHERE
    s.sale_price = (
        SELECT MAX(s2.sale_price)
        FROM sales s2
        JOIN properties p2 ON s2.property_id = p2.property_id
        WHERE p2.agent_id = a.agent_id
    )
ORDER BY
    highest_sale_price DESC;
    
    
SELECT
    a.agent_name,
    a.city,
    SUM(s.sale_price) AS total_sales_amount
FROM
    agents a
JOIN
    properties p ON a.agent_id = p.agent_id
JOIN
    sales s ON p.property_id = s.property_id
GROUP BY
    a.agent_name, a.city
ORDER BY
    total_sales_amount DESC;
    
    
SELECT
    p.property_id,
    p.listing_date,
    s.sale_date,
    DATEDIFF(s.sale_date, p.listing_date) AS days_on_market
FROM
    properties p
JOIN
    sales s ON p.property_id = s.property_id
WHERE
    p.listing_status = 'Sold'
ORDER BY
    days_on_market DESC;
    
    
