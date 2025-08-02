create database digitalwallet_db;
use digitalwallet_db;



CREATE TABLE users (
    user_id INT PRIMARY KEY,
    username VARCHAR(100),
    city VARCHAR(50)
);


INSERT INTO users (user_id, username, city) VALUES
(1, 'Alice Smith', 'Chennai'),
(2, 'Bob Johnson', 'Bangalore'),
(3, 'Charlie Davis', 'Chennai'),
(4, 'Diana Evans', 'Mumbai');


CREATE TABLE accounts (
    account_id INT PRIMARY KEY,
    user_id INT,
    platform VARCHAR(50),
    balance DECIMAL(15, 2),
    FOREIGN KEY (user_id) REFERENCES users(user_id)
);


INSERT INTO accounts (account_id, user_id, platform, balance) VALUES
(101, 1, 'WalletA', 5000.00),
(102, 2, 'WalletA', 1500.00),
(103, 3, 'WalletB', 2500.00),
(104, 4, 'WalletB', 800.00),
(105, 1, 'WalletB', 1200.00);



CREATE TABLE transactions (
    transaction_id INT PRIMARY KEY,
    account_id INT,
    transaction_date DATE,
    transaction_time TIME,
    transaction_amount DECIMAL(15, 2),
    transaction_type VARCHAR(50), 
    FOREIGN KEY (account_id) REFERENCES accounts(account_id)
);



INSERT INTO transactions (transaction_id, account_id, transaction_date, transaction_time, transaction_amount, transaction_type) VALUES
(1001, 101, '2025-07-28', '10:00:00', 100.00, 'Debit'),
(1002, 102, '2025-07-29', '14:30:00', 50.00, 'Credit'),
(1003, 103, '2025-07-30', '18:15:00', 20.00, 'Debit'),
(1004, 101, '2025-08-01', '09:00:00', 150.00, 'Debit'),
(1005, 102, '2025-08-01', '11:00:00', 10.00, 'Refund'),
(1006, 103, '2025-08-02', '12:00:00', 50.00, 'Credit'),
(1007, 105, '2025-08-02', '13:00:00', 120.00, 'Debit');



SELECT
    u.username,
    u.city,
    (
        SELECT AVG(t.transaction_amount)
        FROM transactions t
        JOIN accounts a ON t.account_id = a.account_id
        WHERE a.user_id = u.user_id
    ) AS average_transaction_value
FROM
    users u
ORDER BY
    u.username;
    
    
    
SELECT
    u.city,
    COUNT(t.transaction_id) AS total_transactions,
    SUM(t.transaction_amount) AS total_transaction_amount
FROM
    users u
JOIN
    accounts a ON u.user_id = a.user_id
JOIN
    transactions t ON a.account_id = t.account_id
GROUP BY
    u.city
ORDER BY
    total_transaction_amount DESC;
    
    

SELECT
    t.transaction_id,
    t.transaction_date,
    t.transaction_amount,
    CASE t.transaction_type
        WHEN 'Credit' THEN 'Incoming'
        WHEN 'Debit' THEN 'Outgoing'
        WHEN 'Refund' THEN 'Reversal'
        ELSE 'Other'
    END AS transaction_category
FROM
    transactions t
ORDER BY
    t.transaction_id;
    


SELECT
    t.transaction_id,
    t.transaction_date,
    t.transaction_amount,
    'WalletA' AS platform
FROM
    transactions t
JOIN
    accounts a ON t.account_id = a.account_id
WHERE
    a.platform = 'WalletA'

UNION

SELECT
    t.transaction_id,
    t.transaction_date,
    t.transaction_amount,
    'WalletB' AS platform
FROM
    transactions t
JOIN
    accounts a ON t.account_id = a.account_id
WHERE
    a.platform = 'WalletB'
ORDER BY
    transaction_date, transaction_id;
    
    

SELECT
    t.transaction_id,
    t.transaction_date,
    t.transaction_amount,
    'This Month' AS time_frame
FROM
    transactions t
WHERE
    YEAR(t.transaction_date) = 2025 AND MONTH(t.transaction_date) = 8

UNION ALL

SELECT
    t.transaction_id,
    t.transaction_date,
    t.transaction_amount,
    'This Week' AS time_frame
FROM
    transactions t
WHERE
    t.transaction_date >= '2025-07-27' AND t.transaction_date <= '2025-08-02'
ORDER BY
    transaction_date DESC, transaction_id;
    
    
    
