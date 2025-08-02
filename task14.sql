create database eventregister_db;
use eventregister_db;



CREATE TABLE attendees (
    attendee_id INT PRIMARY KEY,
    attendee_name VARCHAR(100),
    email VARCHAR(100) UNIQUE
);


INSERT INTO attendees (attendee_id, attendee_name, email) VALUES
(1, 'Alice Johnson', 'alice@example.com'),
(2, 'Bob Williams', 'bob@example.com'),
(3, 'Charlie Davis', 'charlie@example.com'),
(4, 'Diana Evans', 'diana@example.com');


CREATE TABLE events (
    event_id INT PRIMARY KEY,
    event_name VARCHAR(200),
    event_date DATE,
    event_type VARCHAR(20), -- 'Online', 'Offline'
    capacity INT,
    attendance_count INT
);


INSERT INTO events (event_id, event_name, event_date, event_type, capacity, attendance_count) VALUES
(101, 'Data Science Conference', '2025-07-15', 'Offline', 200, 180),
(102, 'Marketing Webinar', '2025-08-05', 'Online', 500, 450),
(103, 'AI Workshop', '2025-09-10', 'Offline', 50, 40),
(104, 'Product Launch', '2025-08-10', 'Online', 1000, 950);


CREATE TABLE registrations (
    registration_id INT PRIMARY KEY,
    attendee_id INT,
    event_id INT,
    registration_date DATE,
    FOREIGN KEY (attendee_id) REFERENCES attendees(attendee_id),
    FOREIGN KEY (event_id) REFERENCES events(event_id)
);


INSERT INTO registrations (registration_id, attendee_id, event_id, registration_date) VALUES
(201, 1, 101, '2025-06-10'),
(202, 2, 101, '2025-06-12'),
(203, 1, 102, '2025-07-20'),
(204, 3, 103, '2025-08-01'),
(205, 1, 104, '2025-08-02'),
(206, 4, 101, '2025-06-15');


CREATE TABLE feedback (
    feedback_id INT PRIMARY KEY,
    event_id INT,
    attendee_id INT,
    rating INT, -- 1-5
    FOREIGN KEY (event_id) REFERENCES events(event_id),
    FOREIGN KEY (attendee_id) REFERENCES attendees(attendee_id)
);


INSERT INTO feedback (feedback_id, event_id, attendee_id, rating) VALUES
(301, 101, 1, 4),
(302, 101, 2, 5),
(303, 101, 4, 4),
(304, 102, 1, 5),
(305, 103, 3, 3);


SELECT
    e.event_name,
    e.event_date,
    e.attendance_count,
    (
        SELECT AVG(rating) FROM feedback f WHERE f.event_id = e.event_id
    ) AS average_rating
FROM
    events e
ORDER BY
    average_rating DESC;
    
    
    
SELECT
    event_name,
    capacity,
    attendance_count,
    (attendance_count * 100.0 / capacity) AS turnout_percentage,
    CASE
        WHEN (attendance_count * 100.0 / capacity) >= 90 THEN 'High Turnout'
        WHEN (attendance_count * 100.0 / capacity) >= 70 THEN 'Average Turnout'
        ELSE 'Low Turnout'
    END AS turnout_status
FROM
    events
ORDER BY
    turnout_percentage DESC;
    
    
    

SELECT
    event_id,
    event_name,
    event_date,
    'Offline' AS event_location
FROM
    events
WHERE
    event_type = 'Offline'

UNION ALL

SELECT
    event_id,
    event_name,
    event_date,
    'Online' AS event_location
FROM
    events
WHERE
    event_type = 'Online'
ORDER BY
    event_date DESC;
    


SELECT
    e.event_name,
    a.attendee_name,
    COUNT(r.registration_id) AS total_registrations
FROM
    events e
JOIN
    registrations r ON e.event_id = r.event_id
JOIN
    attendees a ON r.attendee_id = a.attendee_id
GROUP BY
    e.event_name, a.attendee_name
HAVING
    COUNT(r.registration_id) = (
        SELECT MAX(sub_registrations)
        FROM (
            SELECT
                attendee_id,
                COUNT(registration_id) AS sub_registrations
            FROM
                registrations
            WHERE
                event_id = e.event_id
            GROUP BY
                attendee_id
        ) AS attendee_registrations
    )
ORDER BY
    e.event_name;
    
    

SELECT
    e.event_name,
    COUNT(r.registration_id) AS total_registrations,
    AVG(f.rating) AS average_feedback_rating
FROM
    events e
LEFT JOIN
    registrations r ON e.event_id = r.event_id
LEFT JOIN
    feedback f ON e.event_id = f.event_id
GROUP BY
    e.event_name
ORDER BY
    total_registrations DESC;
    
    
    
SELECT
    event_name,
    event_date,
    event_type
FROM
    events
WHERE
    event_date > '2025-08-02'
ORDER BY
    event_date;
    
    
    
