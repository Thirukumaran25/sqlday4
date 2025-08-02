create database gymmembership_db;
use gymmembership_db;


CREATE TABLE trainers (
    trainer_id INT PRIMARY KEY,
    trainer_name VARCHAR(100),
    specialty VARCHAR(50)
);


INSERT INTO trainers (trainer_id, trainer_name, specialty) VALUES
(101, 'Alex Johnson', 'Strength Training'),
(102, 'Maria Rodriguez', 'Yoga'),
(103, 'David Lee', 'Cardio');


CREATE TABLE members (
    member_id INT PRIMARY KEY,
    member_name VARCHAR(100),
    membership_start_date DATE,
    membership_end_date DATE,
    status VARCHAR(20),
    goal_completion_status VARCHAR(50) 
);


INSERT INTO members (member_id, member_name, membership_start_date, membership_end_date, status, goal_completion_status) VALUES
(201, 'Alice Smith', '2025-01-01', '2025-08-15', 'Active', 'Achieved'),
(202, 'Bob Williams', '2024-10-01', '2025-10-01', 'Active', 'In Progress'),
(203, 'Charlie Davis', '2024-05-01', '2025-05-01', 'Expired', 'Not Started'),
(204, 'Diana Evans', '2025-03-20', '2025-08-30', 'Active', 'In Progress');


CREATE TABLE sessions (
    session_id INT PRIMARY KEY,
    member_id INT,
    trainer_id INT,
    session_date DATE,
    FOREIGN KEY (member_id) REFERENCES members(member_id),
    FOREIGN KEY (trainer_id) REFERENCES trainers(trainer_id)
);


INSERT INTO sessions (session_id, member_id, trainer_id, session_date) VALUES
(301, 201, 101, '2025-07-05'),
(302, 201, 101, '2025-07-10'),
(303, 202, 102, '2025-07-12'),
(304, 204, 101, '2025-07-15'),
(305, 201, 101, '2025-07-20'), 
(306, 204, 101, '2025-07-25'),
(307, 202, 102, '2025-07-30'),
(308, 204, 103, '2025-08-01');


CREATE TABLE payments (
    payment_id INT PRIMARY KEY,
    member_id INT,
    payment_date DATE,
    amount DECIMAL(10, 2),
    FOREIGN KEY (member_id) REFERENCES members(member_id)
);


INSERT INTO payments (payment_id, member_id, payment_date, amount) VALUES
(401, 201, '2025-01-01', 500.00),
(402, 202, '2024-10-01', 600.00),
(403, 204, '2025-03-20', 450.00);


SELECT
    m.member_name,
    COUNT(s.session_id) AS total_sessions,
    (
        SELECT AVG(sessions_count)
        FROM (
            SELECT member_id, COUNT(session_id) AS sessions_count
            FROM sessions
            GROUP BY member_id
        ) AS member_sessions
    ) AS average_sessions_per_member
FROM
    members m
JOIN
    sessions s ON m.member_id = s.member_id
GROUP BY
    m.member_name
ORDER BY
    total_sessions DESC;
    
    
    
SELECT
    member_name,
    CASE
        WHEN goal_completion_status = 'Achieved' THEN 'Goal Achieved'
        WHEN goal_completion_status = 'In Progress' THEN 'Still Working on it'
        WHEN goal_completion_status = 'Not Started' THEN 'Needs Motivation'
        ELSE 'Status Unknown'
    END AS goal_status_category
FROM
    members
ORDER BY
    member_name;
    
    
SELECT
    t.trainer_name,
    m.member_name,
    COUNT(s.session_id) AS sessions_with_trainer
FROM
    trainers t
JOIN
    sessions s ON t.trainer_id = s.trainer_id
JOIN
    members m ON s.member_id = m.member_id
GROUP BY
    t.trainer_name, m.member_name
HAVING
    COUNT(s.session_id) = (
        SELECT MAX(sub_sessions)
        FROM (
            SELECT
                member_id,
                COUNT(session_id) AS sub_sessions
            FROM
                sessions
            WHERE
                trainer_id = t.trainer_id
            GROUP BY
                member_id
        ) AS trainer_member_sessions
    )
ORDER BY
    t.trainer_name;
    
    
SELECT
    t.trainer_name,
    t.specialty,
    COUNT(s.session_id) AS total_sessions
FROM
    trainers t
JOIN
    sessions s ON t.trainer_id = s.trainer_id
GROUP BY
    t.trainer_name, t.specialty
ORDER BY
    total_sessions DESC;
    
    

SELECT
    member_name,
    membership_end_date,
    'Active' AS membership_status
FROM
    members
WHERE
    status = 'Active'

UNION ALL


SELECT
    member_name,
    membership_end_date,
    'Expired' AS membership_status
FROM
    members
WHERE
    status = 'Expired'
ORDER BY
    membership_status DESC, membership_end_date;
    
    
SELECT
    member_name,
    membership_end_date
FROM
    members
WHERE
    YEAR(membership_end_date) = YEAR('2025-08-02')
    AND MONTH(membership_end_date) = MONTH('2025-08-02')
    AND status = 'Active'
ORDER BY
    membership_end_date;
    
    
