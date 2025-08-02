create database subscription_db;
use subscription_db;


CREATE TABLE plans (
    plan_id INT PRIMARY KEY,
    plan_name VARCHAR(50),
    price DECIMAL(10, 2)
);


INSERT INTO plans (plan_id, plan_name, price) VALUES
(1, 'Free Tier', 0.00),
(2, 'Basic Plan', 10.00),
(3, 'Pro Plan', 50.00);


CREATE TABLE users (
    user_id INT PRIMARY KEY,
    username VARCHAR(100),
    email VARCHAR(100) UNIQUE,
    user_status VARCHAR(20) 
);


INSERT INTO users (user_id, username, email, user_status) VALUES
(101, 'Alice Smith', 'alice@example.com', 'Active'),
(102, 'Bob Johnson', 'bob@example.com', 'Active'),
(103, 'Charlie Brown', 'charlie@example.com', 'Inactive'),
(104, 'Diana Prince', 'diana@example.com', 'Trial');


CREATE TABLE subscriptions (
    subscription_id INT PRIMARY KEY,
    user_id INT,
    plan_id INT,
    start_date DATE,
    end_date DATE,
    FOREIGN KEY (user_id) REFERENCES users(user_id),
    FOREIGN KEY (plan_id) REFERENCES plans(plan_id)
);


INSERT INTO subscriptions (subscription_id, user_id, plan_id, start_date, end_date) VALUES
(1001, 101, 2, '2024-06-01', '2025-06-01'), 
(1002, 102, 3, '2025-01-15', '2026-01-15'),
(1003, 103, 2, '2024-01-20', '2025-01-20'), 
(1004, 104, 1, '2025-07-01', '2025-08-30'), 
(1005, 101, 2, '2025-06-02', '2026-06-02'), 
(1006, 102, 3, '2025-07-25', '2026-07-25');


CREATE TABLE payments (
    payment_id INT PRIMARY KEY,
    subscription_id INT,
    payment_date DATE,
    amount DECIMAL(10, 2),
    FOREIGN KEY (subscription_id) REFERENCES subscriptions(subscription_id)
);


INSERT INTO payments (payment_id, subscription_id, payment_date, amount) VALUES
(2001, 1001, '2024-06-01', 10.00),
(2002, 1002, '2025-01-15', 50.00),
(2003, 1003, '2024-01-20', 10.00),
(2004, 1005, '2025-06-02', 10.00),
(2005, 1006, '2025-07-25', 50.00);


SELECT
    plan_name,
    total_revenue
FROM
    (
        SELECT
            p.plan_name,
            SUM(py.amount) AS total_revenue
        FROM
            plans p
        JOIN
            subscriptions s ON p.plan_id = s.plan_id
        JOIN
            payments py ON s.subscription_id = py.subscription_id
        GROUP BY
            p.plan_name
    ) AS plan_revenue
ORDER BY
    total_revenue DESC;
    
    
    
SELECT
    username,
    email,
    CASE
        WHEN user_status = 'Active' THEN 'Active User'
        WHEN user_status = 'Inactive' THEN 'Inactive User'
        WHEN user_status = 'Trial' THEN 'Trial User'
        ELSE 'Status Unknown'
    END AS user_activity_status
FROM
    users
ORDER BY
    user_activity_status, username;
    
    
    
SELECT
    u.username,
    p.plan_name,
    'Paid' AS user_type
FROM
    users u
JOIN
    subscriptions s ON u.user_id = s.user_id
JOIN
    plans p ON s.plan_id = p.plan_id
WHERE
    p.price > 0
GROUP BY
    u.username, p.plan_name

UNION


SELECT
    u.username,
    p.plan_name,
    'Free-Tier' AS user_type
FROM
    users u
JOIN
    subscriptions s ON u.user_id = s.user_id
JOIN
    plans p ON s.plan_id = p.plan_id
WHERE
    p.price = 0
GROUP BY
    u.username, p.plan_name
ORDER BY
    user_type, username;
    
    
SELECT
    YEAR(payment_date) AS payment_year,
    MONTH(payment_date) AS payment_month,
    SUM(amount) AS monthly_revenue
FROM
    payments
GROUP BY
    payment_year, payment_month
ORDER BY
    payment_year, payment_month;
    
    
SELECT
    u.username,
    p.plan_name,
    DATEDIFF(s.end_date, s.start_date) AS subscription_duration_days
FROM
    users u
JOIN
    subscriptions s ON u.user_id = s.user_id
JOIN
    plans p ON s.plan_id = p.plan_id
WHERE
    DATEDIFF(s.end_date, s.start_date) = (
        SELECT MAX(DATEDIFF(s2.end_date, s2.start_date))
        FROM subscriptions s2
        WHERE s2.plan_id = s.plan_id
    )
ORDER BY
    subscription_duration_days DESC;
    
    
SELECT
    u.username,
    u.email,
    s.end_date
FROM
    users u
JOIN
    subscriptions s ON u.user_id = s.user_id
WHERE
    DATEDIFF(s.end_date, '2025-08-02') BETWEEN 0 AND 30
    AND u.user_status = 'Active'
ORDER BY
    s.end_date;
    
    
