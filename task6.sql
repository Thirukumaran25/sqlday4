create database loanrepay_db;
use loanrepay_db;


CREATE TABLE customers (
    customer_id INT PRIMARY KEY,
    customer_name VARCHAR(100),
    email VARCHAR(100) UNIQUE
);


INSERT INTO customers (customer_id, customer_name, email) VALUES
(1, 'John Doe', 'john.doe@example.com'),
(2, 'Jane Smith', 'jane.smith@example.com'),
(3, 'Robert Johnson', 'robert.j@example.com');


CREATE TABLE loan_types (
    loan_type_id INT PRIMARY KEY,
    loan_type_name VARCHAR(50)
);


INSERT INTO loan_types (loan_type_id, loan_type_name) VALUES
(1, 'Personal Loan'),
(2, 'Home Loan'),
(3, 'Car Loan');


CREATE TABLE loans (
    loan_id INT PRIMARY KEY,
    customer_id INT,
    loan_type_id INT,
    loan_amount DECIMAL(15, 2),
    disbursement_date DATE,
    loan_status VARCHAR(20), 
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    FOREIGN KEY (loan_type_id) REFERENCES loan_types(loan_type_id)
);


INSERT INTO loans (loan_id, customer_id, loan_type_id, loan_amount, disbursement_date, loan_status) VALUES
(101, 1, 1, 10000.00, '2024-01-15', 'Active'),
(102, 2, 2, 250000.00, '2023-05-20', 'Active'),
(103, 3, 3, 50000.00, '2024-03-01', 'Closed'),
(104, 1, 1, 5000.00, '2024-08-01', 'Delayed');


CREATE TABLE payments (
    payment_id INT PRIMARY KEY,
    loan_id INT,
    payment_date DATE,
    due_date DATE,
    paid_amount DECIMAL(15, 2),
    FOREIGN KEY (loan_id) REFERENCES loans(loan_id)
);


INSERT INTO payments (payment_id, loan_id, payment_date, due_date, paid_amount) VALUES
(201, 101, '2024-02-15', '2024-02-15', 1000.00), 
(202, 101, '2024-03-15', '2024-03-15', 1000.00), 
(203, 102, '2023-06-20', '2023-06-20', 2500.00),
(204, 102, '2023-07-20', '2023-07-20', 2500.00), 
(205, 103, '2024-03-30', '2024-04-01', 20000.00), 
(206, 103, '2024-05-01', '2024-05-01', 30000.00), 
(207, 104, '2024-09-10', '2024-09-01', 500.00), 
(208, 104, '2024-10-15', '2024-10-01', 500.00); 



SELECT
    l.loan_id,
    c.customer_name,
    l.loan_amount,
    (
        SELECT SUM(paid_amount)
        FROM payments p
        WHERE p.loan_id = l.loan_id
    ) AS total_paid,
    l.loan_amount - (
        SELECT SUM(paid_amount)
        FROM payments p
        WHERE p.loan_id = l.loan_id
    ) AS outstanding_balance
FROM
    loans l
JOIN
    customers c ON l.customer_id = c.customer_id
ORDER BY
    l.loan_id;
    
    

SELECT
    lt.loan_type_name,
    SUM(p.paid_amount) AS total_repaid_amount
FROM
    payments p
JOIN
    loans l ON p.loan_id = l.loan_id
JOIN
    loan_types lt ON l.loan_type_id = lt.loan_type_id
GROUP BY
    lt.loan_type_name
ORDER BY
    total_repaid_amount DESC;
    
    
SELECT
    loan_id,
    loan_amount,
    disbursement_date,
    CASE
        WHEN loan_status = 'Closed' THEN 'Closed'
        WHEN loan_status = 'Delayed' THEN 'Delayed'
        ELSE 'On Track'
    END AS loan_category
FROM
    loans
ORDER BY
    loan_id;
    
    
    

SELECT
    l.loan_id,
    c.customer_name,
    lt.loan_type_name,
    l.loan_amount,
    l.disbursement_date,
    l.loan_status
FROM
    loans l
JOIN
    customers c ON l.customer_id = c.customer_id
JOIN
    loan_types lt ON l.loan_type_id = lt.loan_type_id
WHERE
    l.loan_status = 'Active'

UNION ALL

SELECT
    l.loan_id,
    c.customer_name,
    lt.loan_type_name,
    l.loan_amount,
    l.disbursement_date,
    l.loan_status
FROM
    loans l
JOIN
    customers c ON l.customer_id = c.customer_id
JOIN
    loan_types lt ON l.loan_type_id = lt.loan_type_id
WHERE
    l.loan_status = 'Closed'
ORDER BY
    loan_id;
    
    
    
SELECT
    p.payment_id,
    c.customer_name,
    p.loan_id,
    p.paid_amount,
    (
        SELECT AVG(paid_amount)
        FROM payments p2
        WHERE p2.loan_id = p.loan_id
    ) AS loan_average_payment
FROM
    payments p
JOIN
    loans l ON p.loan_id = l.loan_id
JOIN
    customers c ON l.customer_id = c.customer_id
WHERE
    p.paid_amount > (
        SELECT AVG(paid_amount)
        FROM payments p3
        WHERE p3.loan_id = p.loan_id
    )
ORDER BY
    p.loan_id, p.paid_amount DESC;
    
    
    
SELECT
    p.payment_id,
    l.loan_id,
    p.due_date,
    p.payment_date,
    CASE
        WHEN DATEDIFF(p.payment_date, p.due_date) > 0 THEN DATEDIFF(p.payment_date, p.due_date)
        ELSE 0
    END AS delay_in_days
FROM
    payments p
JOIN
    loans l ON p.loan_id = l.loan_id
ORDER BY
    delay_in_days DESC;
    
    
    
