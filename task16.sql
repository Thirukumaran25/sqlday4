create database insuranceclaim_db;
use insuranceclaim_db;


CREATE TABLE agents (
    agent_id INT PRIMARY KEY,
    agent_name VARCHAR(100),
    city VARCHAR(50)
);


INSERT INTO agents (agent_id, agent_name, city) VALUES
(101, 'David Lee', 'Chennai'),
(102, 'Maria Garcia', 'Bangalore'),
(103, 'James Chen', 'Chennai');


CREATE TABLE clients (
    client_id INT PRIMARY KEY,
    client_name VARCHAR(100)
);


INSERT INTO clients (client_id, client_name) VALUES
(201, 'John Doe'),
(202, 'Jane Smith'),
(203, 'Michael Brown');


CREATE TABLE claims (
    claim_id INT PRIMARY KEY,
    client_id INT,
    agent_id INT,
    insurance_type VARCHAR(50),
    claim_date DATE,
    claim_amount DECIMAL(15, 2),
    claim_status VARCHAR(20), 
    policy_start_date DATE,
    FOREIGN KEY (client_id) REFERENCES clients(client_id),
    FOREIGN KEY (agent_id) REFERENCES agents(agent_id)
);


INSERT INTO claims (claim_id, client_id, agent_id, insurance_type, claim_date, claim_amount, claim_status, policy_start_date) VALUES
(301, 201, 101, 'Auto', '2025-07-10', 5000.00, 'Approved', '2025-01-01'),
(302, 202, 102, 'Health', '2025-07-15', 15000.00, 'Pending', '2024-05-20'),
(303, 201, 101, 'Home', '2025-07-20', 25000.00, 'Approved', '2025-02-10'),
(304, 203, 103, 'Auto', '2025-07-25', 1000.00, 'Rejected', '2024-08-01'),
(305, 202, 102, 'Health', '2025-08-01', 50000.00, 'Pending', '2024-05-20');


CREATE TABLE payments (
    payment_id INT PRIMARY KEY,
    claim_id INT,
    payment_date DATE,
    payment_amount DECIMAL(15, 2),
    FOREIGN KEY (claim_id) REFERENCES claims(claim_id)
);


INSERT INTO payments (payment_id, claim_id, payment_date, payment_amount) VALUES
(401, 301, '2025-07-25', 5000.00),
(402, 303, '2025-07-30', 25000.00);


SELECT
    insurance_type,
    AVG(claim_amount) AS average_claim_amount,
    (
        SELECT COUNT(*)
        FROM claims c2
        WHERE c2.insurance_type = c.insurance_type
    ) AS total_claims_of_type
FROM
    claims c
GROUP BY
    insurance_type
ORDER BY
    average_claim_amount DESC;
    
  
  
SELECT
    claim_id,
    claim_amount,
    claim_date,
    CASE claim_status
        WHEN 'Approved' THEN 'Approved & Settled'
        WHEN 'Pending' THEN 'Under Review'
        WHEN 'Rejected' THEN 'Claim Denied'
        ELSE 'Status Not Found'
    END AS claim_status_label
FROM
    claims
ORDER BY
    claim_id;
    
    


SELECT
    claim_id,
    claim_date,
    claim_amount,
    'New Policy' AS policy_type
FROM
    claims
WHERE
    YEAR(policy_start_date) = 2025

UNION ALL

SELECT
    claim_id,
    claim_date,
    claim_amount,
    'Old Policy' AS policy_type
FROM
    claims
WHERE
    YEAR(policy_start_date) < 2025
ORDER BY
    claim_date DESC;
    
    
  

SELECT
    c.client_name,
    cl.claim_id,
    cl.claim_amount AS highest_claim_amount,
    cl.claim_date
FROM
    clients c
JOIN
    claims cl ON c.client_id = cl.client_id
WHERE
    cl.claim_amount = (
        SELECT MAX(cl2.claim_amount)
        FROM claims cl2
        WHERE cl2.client_id = c.client_id
    )
ORDER BY
    highest_claim_amount DESC;
    
    
    
SELECT
    a.agent_name,
    a.city,
    COUNT(cl.claim_id) AS total_claims_handled,
    AVG(cl.claim_amount) AS average_claim_amount
FROM
    agents a
JOIN
    claims cl ON a.agent_id = cl.agent_id
GROUP BY
    a.agent_name, a.city
ORDER BY
    total_claims_handled DESC;
    
 
 
 
SELECT
    claim_id,
    claim_date,
    claim_amount,
    claim_status
FROM
    claims
WHERE
    claim_date BETWEEN '2025-07-01' AND '2025-09-30'
ORDER BY
    claim_date DESC;
    
    

