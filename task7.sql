create database onlinecourse_db;
use onlinecourse_db;


CREATE TABLE courses (
    course_id INT PRIMARY KEY,
    course_name VARCHAR(100)
);


INSERT INTO courses (course_id, course_name) VALUES
(101, 'SQL for Data Analysis'),
(102, 'Python Programming'),
(103, 'Data Structures'),
(104, 'Web Development');


CREATE TABLE students (
    student_id INT PRIMARY KEY,
    student_name VARCHAR(100),
    email VARCHAR(100) UNIQUE
);


INSERT INTO students (student_id, student_name, email) VALUES
(1, 'Alice Johnson', 'alice@example.com'),
(2, 'Bob Williams', 'bob@example.com'),
(3, 'Charlie Davis', 'charlie@example.com'),
(4, 'Diana Evans', 'diana@example.com'),
(5, 'Edward White', 'edward@example.com');


CREATE TABLE enrollments (
    enrollment_id INT PRIMARY KEY,
    student_id INT,
    course_id INT,
    enrollment_date DATE,
    batch VARCHAR(50),
    FOREIGN KEY (student_id) REFERENCES students(student_id),
    FOREIGN KEY (course_id) REFERENCES courses(course_id)
);


INSERT INTO enrollments (enrollment_id, student_id, course_id, enrollment_date, batch) VALUES
(1001, 1, 101, '2024-01-10', '2024-Batch'),
(1002, 2, 102, '2024-02-15', '2024-Batch'),
(1003, 3, 101, '2025-01-20', '2025-Batch'),
(1004, 4, 102, '2025-02-25', '2025-Batch'),
(1005, 1, 102, '2024-03-05', '2024-Batch'),
(1006, 5, 103, '2025-03-10', '2025-Batch'),
(1007, 3, 103, '2025-04-15', '2025-Batch');


CREATE TABLE completion (
    completion_id INT PRIMARY KEY,
    enrollment_id INT,
    score DECIMAL(5, 2),
    completion_date DATE,
    FOREIGN KEY (enrollment_id) REFERENCES enrollments(enrollment_id)
);


INSERT INTO completion (completion_id, enrollment_id, score, completion_date) VALUES
(2001, 1001, 92.5, '2024-03-20'),
(2002, 1002, 85.0, '2024-04-30'),
(2003, 1003, 75.0, '2025-04-10'),
(2004, 1004, 95.5, '2025-05-15'),
(2005, 1005, 88.0, '2024-05-20'),
(2006, 1006, 60.0, '2025-06-05'),
(2007, 1007, 78.5, '2025-07-01');



SELECT
    c.course_name,
    completions.completed_students,
    total_enrollments.total_students,
    (completions.completed_students * 100.0 / total_enrollments.total_students) AS completion_rate_percentage
FROM
    courses c
JOIN
    (
        SELECT e.course_id, COUNT(*) AS completed_students
        FROM completion cm
        JOIN enrollments e ON cm.enrollment_id = e.enrollment_id
        GROUP BY e.course_id
    ) AS completions ON c.course_id = completions.course_id
JOIN
    (
        SELECT course_id, COUNT(*) AS total_students
        FROM enrollments
        GROUP BY course_id
    ) AS total_enrollments ON c.course_id = total_enrollments.course_id
ORDER BY
    completion_rate_percentage DESC;
    
    
    

SELECT
    s.student_name,
    e.batch
FROM
    students s
JOIN
    enrollments e ON s.student_id = e.student_id
WHERE
    e.batch = '2024-Batch'

UNION

SELECT
    s.student_name,
    e.batch
FROM
    students s
JOIN
    enrollments e ON s.student_id = e.student_id
WHERE
    e.batch = '2025-Batch'
ORDER BY
    batch, student_name;
    
    

SELECT
    s.student_name,
    c.course_name,
    cm.score,
    CASE
        WHEN cm.score >= 90 THEN 'A'
        WHEN cm.score >= 80 THEN 'B'
        WHEN cm.score >= 70 THEN 'C'
        ELSE 'F'
    END AS final_grade
FROM
    students s
JOIN
    enrollments e ON s.student_id = e.student_id
JOIN
    completion cm ON e.enrollment_id = cm.enrollment_id
JOIN
    courses c ON e.course_id = c.course_id
ORDER BY
    cm.score DESC;
    
    

SELECT
    s.student_name,
    c.course_name,
    cm.score
FROM
    students s
JOIN
    enrollments e ON s.student_id = e.student_id
JOIN
    completion cm ON e.enrollment_id = cm.enrollment_id
JOIN
    courses c ON e.course_id = c.course_id
WHERE
    cm.score = (
        SELECT MAX(cm2.score)
        FROM completion cm2
        JOIN enrollments e2 ON cm2.enrollment_id = e2.enrollment_id
        WHERE e2.course_id = e.course_id
    )
ORDER BY
    c.course_name;
    
    
SELECT
    YEAR(completion_date) AS completion_year,
    MONTH(completion_date) AS completion_month,
    COUNT(completion_id) AS courses_completed
FROM
    completion
GROUP BY
    completion_year, completion_month
ORDER BY
    completion_year, completion_month;
    
    

