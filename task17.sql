create database ridesharing_db;
use ridesharing_db;


CREATE TABLE drivers (
    driver_id INT PRIMARY KEY,
    driver_name VARCHAR(100),
    city VARCHAR(50)
);


INSERT INTO drivers (driver_id, driver_name, city) VALUES
(101, 'Michael Scott', 'Salem'),
(102, 'Pam Beesly', 'Salem'),
(103, 'Dwight Schrute', 'Erode');


CREATE TABLE riders (
    rider_id INT PRIMARY KEY,
    rider_name VARCHAR(100),
    city VARCHAR(50)
);


INSERT INTO riders (rider_id, rider_name, city) VALUES
(201, 'Jim Halpert', 'Salem'),
(202, 'Angela Martin', 'Erode'),
(203, 'Andy Bernard', 'Salem'),
(204, 'Ryan Howard', 'Erode');


CREATE TABLE rides (
    ride_id INT PRIMARY KEY,
    driver_id INT,
    rider_id INT,
    ride_type VARCHAR(20), 
    ride_status VARCHAR(20), 
    city VARCHAR(50),
    start_time TIME,
    end_time TIME,
    FOREIGN KEY (driver_id) REFERENCES drivers(driver_id),
    FOREIGN KEY (rider_id) REFERENCES riders(rider_id)
);


INSERT INTO rides (ride_id, driver_id, rider_id, ride_type, ride_status, city, start_time, end_time) VALUES
(301, 101, 201, 'Economy', 'Completed', 'Salem', '09:00:00', '09:20:00'),
(302, 102, 203, 'Premium', 'Completed', 'Salem', '10:30:00', '11:00:00'),
(303, 103, 202, 'Shared', 'Completed', 'Erode', '17:00:00', '17:40:00'),
(304, 101, 201, 'Economy', 'Cancelled', 'Salem', '08:30:00', NULL),
(305, 101, 203, 'Economy', 'Completed', 'Salem', '09:15:00', '09:45:00'),
(306, 103, 204, 'Premium', 'Completed', 'Erode', '18:00:00', '18:15:00'),
(307, 102, 203, 'Premium', 'Completed', 'Salem', '09:40:00', '10:10:00');


CREATE TABLE payments (
    payment_id INT PRIMARY KEY,
    ride_id INT,
    amount DECIMAL(10, 2),
    FOREIGN KEY (ride_id) REFERENCES rides(ride_id)
);


INSERT INTO payments (payment_id, ride_id, amount) VALUES
(401, 301, 50.00),
(402, 302, 120.00),
(403, 303, 75.00),
(404, 305, 60.00),
(405, 306, 150.00),
(406, 307, 110.00);



SELECT
    d.driver_name,
    AVG(TIMESTAMPDIFF(MINUTE, r.start_time, r.end_time)) AS average_ride_duration_minutes
FROM
    drivers d
JOIN
    rides r ON d.driver_id = r.driver_id
WHERE
    r.ride_status = 'Completed'
GROUP BY
    d.driver_name
ORDER BY
    average_ride_duration_minutes DESC;
    
    
    
SELECT
    r.city,
    r.rider_name,
    COUNT(rd.ride_id) AS total_rides
FROM
    riders r
JOIN
    rides rd ON r.rider_id = rd.rider_id
WHERE
    rd.ride_status = 'Completed'
GROUP BY
    r.city, r.rider_name
HAVING
    COUNT(rd.ride_id) = (
        SELECT MAX(sub_ride_count)
        FROM (
            SELECT
                rider_id,
                COUNT(ride_id) AS sub_ride_count
            FROM
                rides
            WHERE
                city = r.city AND ride_status = 'Completed'
            GROUP BY
                rider_id
        ) AS rider_ride_counts
    )
ORDER BY
    r.city;
    
    

SELECT
    ride_id,
    ride_type,
    CASE ride_type
        WHEN 'Shared' THEN 'Shared Ride'
        WHEN 'Premium' THEN 'Premium Ride'
        WHEN 'Economy' THEN 'Economy Ride'
        ELSE 'Unknown'
    END AS ride_category
FROM
    rides
ORDER BY
    ride_id;
    
    


SELECT
    ride_id,
    ride_status,
    city,
    'Ride Completed' AS ride_summary
FROM
    rides
WHERE
    ride_status = 'Completed'

UNION

SELECT
    ride_id,
    ride_status,
    city,
    'Ride Cancelled' AS ride_summary
FROM
    rides
WHERE
    ride_status = 'Cancelled'
ORDER BY
    ride_id;
    
    
SELECT
    r.city,
    COUNT(r.ride_id) AS total_completed_rides,
    SUM(p.amount) AS total_earnings
FROM
    rides r
JOIN
    payments p ON r.ride_id = p.ride_id
WHERE
    r.ride_status = 'Completed'
GROUP BY
    r.city
ORDER BY
    total_earnings DESC;
    
    
SELECT
    ride_id,
    city,
    ride_type,
    start_time
FROM
    rides
WHERE
    start_time >= '09:00:00' AND start_time <= '10:00:00'
ORDER BY
    start_time;
    
    
