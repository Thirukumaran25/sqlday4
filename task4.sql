create database movieticket_db;
use movieticket_db;


CREATE TABLE theatres (
    theatre_id INT PRIMARY KEY,
    theatre_name VARCHAR(100),
    location VARCHAR(100)
);


INSERT INTO theatres (theatre_id, theatre_name, location) VALUES
(101, 'Galaxy Cinemas', 'Salem'),
(102, 'Starplex', 'Chennai'),
(103, 'Aura Theatres', 'Bangalore');


CREATE TABLE customers (
    customer_id INT PRIMARY KEY,
    customer_name VARCHAR(100),
    email VARCHAR(100) UNIQUE
);


INSERT INTO customers (customer_id, customer_name, email) VALUES
(1, 'Alice Smith', 'alice@example.com'),
(2, 'Bob Johnson', 'bob@example.com'),
(3, 'Charlie Brown', 'charlie@example.com'),
(4, 'Diana Prince', 'diana@example.com');


CREATE TABLE movies (
    movie_id INT PRIMARY KEY,
    movie_title VARCHAR(100),
    genre VARCHAR(50)
);


INSERT INTO movies (movie_id, movie_title, genre) VALUES
(501, 'Avengers', 'Action'),
(502, 'Batman', 'Action'),
(503, 'Interstellar', 'Sci-Fi'),
(504, 'Spirited Away', 'Animation');


CREATE TABLE bookings (
    booking_id INT PRIMARY KEY,
    customer_id INT,
    movie_id INT,
    theatre_id INT,
    booking_date DATE,
    booking_time TIME,
    number_of_tickets INT,
    total_price DECIMAL(10, 2),
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    FOREIGN KEY (movie_id) REFERENCES movies(movie_id),
    FOREIGN KEY (theatre_id) REFERENCES theatres(theatre_id)
);


INSERT INTO bookings (booking_id, customer_id, movie_id, theatre_id, booking_date, booking_time, number_of_tickets, total_price) VALUES
(1001, 1, 501, 101, '2025-07-26', '10:30:00', 2, 500.00), 
(1002, 2, 502, 101, '2025-07-27', '14:00:00', 3, 750.00), 
(1003, 3, 501, 102, '2025-07-28', '19:45:00', 1, 250.00), 
(1004, 4, 503, 103, '2025-07-29', '11:00:00', 4, 1000.00),
(1005, 1, 502, 101, '2025-07-26', '21:00:00', 2, 500.00), 
(1006, 2, 503, 102, '2025-07-30', '15:30:00', 1, 250.00), 
(1007, 3, 504, 102, '2025-07-28', '11:15:00', 2, 500.00), 
(1008, 1, 501, 101, '2025-07-27', '10:00:00', 3, 750.00); 


SELECT
    m.movie_title,
    COUNT(b.booking_id) AS total_bookings
FROM
    movies m
JOIN
    bookings b ON m.movie_id = b.movie_id
GROUP BY
    m.movie_title
HAVING
    COUNT(b.booking_id) > (
        SELECT AVG(booking_count)
        FROM (
            SELECT
                movie_id,
                COUNT(booking_id) AS booking_count
            FROM
                bookings
            GROUP BY
                movie_id
        ) AS movie_booking_counts
    )
ORDER BY
    total_bookings DESC;
    
    
    
SELECT
    b.booking_id,
    c.customer_name,
    m.movie_title,
    b.booking_date,
    b.number_of_tickets,
    b.total_price
FROM
    bookings b
JOIN
    customers c ON b.customer_id = c.customer_id
JOIN
    movies m ON b.movie_id = m.movie_id
ORDER BY
    b.booking_date, b.booking_time;
    
    


SELECT
    b.booking_id,
    b.booking_date,
    b.booking_time,
    CASE
        WHEN b.booking_time BETWEEN '06:00:00' AND '11:59:59' THEN 'Morning'
        WHEN b.booking_time BETWEEN '12:00:00' AND '17:59:59' THEN 'Afternoon'
        WHEN b.booking_time BETWEEN '18:00:00' AND '23:59:59' THEN 'Evening'
        ELSE 'Night'
    END AS time_of_day
FROM
    bookings b
ORDER BY
    b.booking_date, b.booking_time;
    
    
    
SELECT
    booking_date,
    SUM(number_of_tickets) AS tickets_sold,
    'Weekend' AS day_type
FROM
    bookings
WHERE
    DAYOFWEEK(booking_date) IN (1, 7) -- 1 = Sunday, 7 = Saturday
GROUP BY
    booking_date

UNION ALL

SELECT
    booking_date,
    SUM(number_of_tickets) AS tickets_sold,
    'Weekday' AS day_type
FROM
    bookings
WHERE
    DAYOFWEEK(booking_date) NOT IN (1, 7)
GROUP BY
    booking_date
ORDER BY
    booking_date;
    
    
    
SELECT
    c.customer_name,
    t.theatre_name,
    COUNT(b.booking_id) AS total_bookings
FROM
    bookings b
JOIN
    customers c ON b.customer_id = c.customer_id
JOIN
    theatres t ON b.theatre_id = t.theatre_id
GROUP BY
    c.customer_name, t.theatre_name, t.theatre_id
HAVING
    COUNT(b.booking_id) = (
        SELECT MAX(sub_booking_count)
        FROM (
            SELECT
                customer_id,
                COUNT(booking_id) AS sub_booking_count
            FROM
                bookings
            WHERE
                theatre_id = t.theatre_id
            GROUP BY
                customer_id
        ) AS customer_bookings_per_theatre
    )
ORDER BY
    t.theatre_name, total_bookings DESC;
    
    
