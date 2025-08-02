create database librarybook_db;
use librarybook_db;


CREATE TABLE members (
    member_id INT PRIMARY KEY,
    member_name VARCHAR(100),
    is_active BOOLEAN
);


INSERT INTO members (member_id, member_name, is_active) VALUES
(1, 'Alice Johnson', TRUE),
(2, 'Bob Williams', TRUE),
(3, 'Charlie Davis', FALSE),
(4, 'Diana Evans', TRUE);


CREATE TABLE books (
    book_id INT PRIMARY KEY,
    title VARCHAR(200),
    author VARCHAR(100),
    genre VARCHAR(50)
);


INSERT INTO books (book_id, title, author, genre) VALUES
(101, 'The Catcher in the Rye', 'J.D. Salinger', 'Fiction'),
(102, 'The Hobbit', 'J.R.R. Tolkien', 'Fiction'),
(103, 'Sapiens', 'Yuval Noah Harari', 'Non-Fiction'),
(104, 'The Da Vinci Code', 'Dan Brown', 'Fiction'),
(105, 'Cosmos', 'Carl Sagan', 'Non-Fiction');


CREATE TABLE loans (
    loan_id INT PRIMARY KEY,
    member_id INT,
    book_id INT,
    loan_date DATE,
    FOREIGN KEY (member_id) REFERENCES members(member_id),
    FOREIGN KEY (book_id) REFERENCES books(book_id)
);


INSERT INTO loans (loan_id, member_id, book_id, loan_date) VALUES
(201, 1, 101, '2025-06-20'),
(202, 2, 103, '2025-05-15'),
(203, 1, 102, '2025-07-01'),
(204, 4, 104, '2025-07-25'),
(205, 1, 103, '2025-07-10'),
(206, 2, 101, '2025-07-30'), 
(207, 4, 104, '2025-07-05'),
(208, 1, 101, '2025-06-05');


CREATE TABLE returns (
    return_id INT PRIMARY KEY,
    loan_id INT,
    return_date DATE,
    FOREIGN KEY (loan_id) REFERENCES loans(loan_id)
);


INSERT INTO returns (return_id, loan_id, return_date) VALUES
(301, 201, '2025-07-10'),
(302, 202, '2025-06-15'),
(303, 207, '2025-07-20');


SELECT
    b.title,
    COUNT(l.loan_id) AS total_loans
FROM
    books b
JOIN
    loans l ON b.book_id = l.book_id
GROUP BY
    b.title
HAVING
    COUNT(l.loan_id) > (
        SELECT AVG(loan_count)
        FROM (
            SELECT book_id, COUNT(loan_id) AS loan_count
            FROM loans
            GROUP BY book_id
        ) AS book_loan_counts
    )
ORDER BY
    total_loans DESC;
    
    
SELECT
    m.member_name,
    COUNT(l.loan_id) AS total_borrowings,
    CASE
        WHEN COUNT(l.loan_id) >= 3 THEN 'Heavy Reader'
        WHEN COUNT(l.loan_id) = 2 THEN 'Regular Reader'
        ELSE 'Infrequent Reader'
    END AS member_category
FROM
    members m
JOIN
    loans l ON m.member_id = l.member_id
GROUP BY
    m.member_name
ORDER BY
    total_borrowings DESC;
    
    
SELECT
    b.genre,
    COUNT(l.loan_id) AS total_loans
FROM
    books b
JOIN
    loans l ON b.book_id = l.book_id
GROUP BY
    b.genre
ORDER BY
    total_loans DESC;
    
    

SELECT
    member_name,
    'Active' AS status
FROM
    members
WHERE
    is_active = TRUE

UNION

SELECT
    member_name,
    'Inactive' AS status
FROM
    members
WHERE
    is_active = FALSE
ORDER BY
    member_name;
    
    
SELECT
    l.loan_id,
    m.member_name,
    b.title,
    l.loan_date
FROM
    loans l
JOIN
    members m ON l.member_id = m.member_id
JOIN
    books b ON l.book_id = b.book_id
WHERE
    DATEDIFF('2025-08-02', l.loan_date) <= 90
ORDER BY
    l.loan_date DESC;
    
    

    
    

