create database hotelreservation_db;
use hotelreservation_db;


CREATE TABLE rooms (
    room_id INT PRIMARY KEY,
    room_number VARCHAR(10),
    room_type VARCHAR(20),
    price_per_night DECIMAL(10, 2)
);


INSERT INTO rooms (room_id, room_number, room_type, price_per_night) VALUES
(101, '101A', 'Economy', 100.00),
(102, '201B', 'Deluxe', 250.00),
(103, '301C', 'Suite', 500.00),
(104, '102A', 'Economy', 100.00);


CREATE TABLE guests (
    guest_id INT PRIMARY KEY,
    guest_name VARCHAR(100),
    email VARCHAR(100) UNIQUE
);


INSERT INTO guests (guest_id, guest_name, email) VALUES
(201, 'Alice Johnson', 'alice@example.com'),
(202, 'Bob Williams', 'bob@example.com'),
(203, 'Charlie Davis', 'charlie@example.com');


CREATE TABLE bookings (
    booking_id INT PRIMARY KEY,
    guest_id INT,
    room_id INT,
    check_in_date DATE,
    check_out_date DATE,
    status VARCHAR(20),
    FOREIGN KEY (guest_id) REFERENCES guests(guest_id),
    FOREIGN KEY (room_id) REFERENCES rooms(room_id)
);


INSERT INTO bookings (booking_id, guest_id, room_id, check_in_date, check_out_date, status) VALUES
(301, 201, 101, '2025-07-25', '2025-07-27', 'Completed'),
(302, 202, 102, '2025-07-30', '2025-08-02', 'Completed'),
(303, 201, 103, '2025-08-05', '2025-08-07', 'Upcoming'),
(304, 203, 104, '2025-08-01', '2025-08-03', 'Completed'),
(305, 201, 101, '2025-06-10', '2025-06-12', 'Completed');



CREATE TABLE payments (
    payment_id INT PRIMARY KEY,
    booking_id INT,
    amount DECIMAL(10, 2),
    payment_date DATE,
    FOREIGN KEY (booking_id) REFERENCES bookings(booking_id)
);


INSERT INTO payments (payment_id, booking_id, amount, payment_date) VALUES
(401, 301, 200.00, '2025-07-27'),
(402, 302, 750.00, '2025-08-02'),
(403, 304, 200.00, '2025-08-03');



SELECT
    g.guest_name,
    g.email,
    (
        SELECT SUM(p.amount)
        FROM payments p
        JOIN bookings b ON p.booking_id = b.booking_id
        WHERE b.guest_id = g.guest_id
    ) AS total_bill_amount
FROM
    guests g
ORDER BY
    total_bill_amount DESC;
    
  

SELECT
    room_number,
    room_type,
    price_per_night,
    CASE room_type
        WHEN 'Economy' THEN 'Budget-friendly'
        WHEN 'Deluxe' THEN 'Comfort Class'
        WHEN 'Suite' THEN 'Premium Luxury'
        ELSE 'Uncategorized'
    END AS room_category
FROM
    rooms
ORDER BY
    price_per_night DESC;
    
    

SELECT
    booking_id,
    guest_id,
    room_id,
    check_in_date,
    check_out_date,
    'Completed' AS booking_status
FROM
    bookings
WHERE
    status = 'Completed'

UNION

SELECT
    booking_id,
    guest_id,
    room_id,
    check_in_date,
    check_out_date,
    'Upcoming' AS booking_status
FROM
    bookings
WHERE
    status = 'Upcoming'
ORDER BY
    check_in_date DESC;
    
    
SELECT
    r.room_type,
    g.guest_name,
    COUNT(b.booking_id) AS total_bookings
FROM
    rooms r
JOIN
    bookings b ON r.room_id = b.room_id
JOIN
    guests g ON b.guest_id = g.guest_id
GROUP BY
    r.room_type, g.guest_name
HAVING
    COUNT(b.booking_id) = (
        SELECT MAX(sub_booking_count)
        FROM (
            SELECT
                guest_id,
                COUNT(booking_id) AS sub_booking_count
            FROM
                bookings
            WHERE
                room_id IN (
                    SELECT room_id FROM rooms WHERE room_type = r.room_type
                )
            GROUP BY
                guest_id
        ) AS guest_booking_counts
    )
ORDER BY
    r.room_type, total_bookings DESC;
    
    

SELECT
    r.room_type,
    SUM(p.amount) AS total_revenue
FROM
    rooms r
JOIN
    bookings b ON r.room_id = b.room_id
JOIN
    payments p ON b.booking_id = p.booking_id
GROUP BY
    r.room_type
ORDER BY
    total_revenue DESC;
    


SELECT
    booking_id,
    guest_id,
    check_in_date,
    check_out_date
FROM
    bookings
WHERE
    check_in_date BETWEEN DATE_SUB('2025-08-02', INTERVAL 30 DAY) AND '2025-08-02'
    OR check_out_date BETWEEN DATE_SUB('2025-08-02', INTERVAL 30 DAY) AND '2025-08-02'
ORDER BY
    check_in_date DESC;
    
    
