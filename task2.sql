create database academic_result_db;
use academic_result_db;


CREATE TABLE courses (
    course_id INT PRIMARY KEY,
    course_name VARCHAR(100)
);

-- Insert sample data into courses
INSERT INTO courses (course_id, course_name) VALUES
(101, 'Computer Science'),
(102, 'Data Analytics'),
(103, 'Mechanical Engineering');

-- Create the subjects table
CREATE TABLE subjects (
    subject_id INT PRIMARY KEY,
    subject_name VARCHAR(100),
    course_id INT,
    FOREIGN KEY (course_id) REFERENCES courses(course_id)
);

-- Insert sample data into subjects
INSERT INTO subjects (subject_id, subject_name, course_id) VALUES
(1, 'Database Systems', 101),
(2, 'Machine Learning', 102),
(3, 'Thermodynamics', 103),
(4, 'Algorithms', 101),
(5, 'Statistics', 102);

-- Create the students table
CREATE TABLE students (
    student_id INT PRIMARY KEY,
    student_name VARCHAR(100),
    course_id INT,
    enrollment_date DATE,
    FOREIGN KEY (course_id) REFERENCES courses(course_id)
);

-- Insert sample data into students
INSERT INTO students (student_id, student_name, course_id, enrollment_date) VALUES
(1001, 'Alice Smith', 101, '2024-03-10'),
(1002, 'Bob Johnson', 101, '2025-01-20'),
(1003, 'Charlie Brown', 102, '2024-08-05'),
(1004, 'Diana Prince', 103, '2025-02-15'),
(1005, 'Edward Clark', 102, '2024-06-25'),
(1006, 'Fiona Glen', 101, '2025-07-30');

-- Create the results table
CREATE TABLE results (
    result_id INT PRIMARY KEY AUTO_INCREMENT,
    student_id INT,
    subject_id INT,
    score DECIMAL(5, 2),
    exam_type VARCHAR(50),
    FOREIGN KEY (student_id) REFERENCES students(student_id),
    FOREIGN KEY (subject_id) REFERENCES subjects(subject_id)
);

-- Insert sample data into results
INSERT INTO results (student_id, subject_id, score, exam_type) VALUES
(1001, 1, 88.5, 'Final'),
(1002, 1, 92.0, 'Final'),
(1003, 2, 75.0, 'Final'),
(1004, 3, 65.5, 'Final'),
(1005, 2, 85.0, 'Final'),
(1001, 4, 78.0, 'Final'),
(1002, 4, 85.5, 'Final'),
(1003, 5, 80.0, 'Final'),
(1005, 5, 95.0, 'Final'),
(1006, 1, 91.0, 'Final');


SELECT
    s.student_name,
    sub.subject_name,
    r.score
FROM
    students s
JOIN
    results r ON s.student_id = r.student_id
JOIN
    subjects sub ON r.subject_id = sub.subject_id
WHERE
    sub.subject_name = 'Database Systems'
    AND r.score > (
        SELECT AVG(score)
        FROM results
        WHERE subject_id = sub.subject_id
          AND exam_type = 'Final'
    );
    
    
SELECT
    sub.subject_name,
    subject_avg.average_score
FROM
    subjects sub
JOIN
    (
        SELECT
            subject_id,
            AVG(score) AS average_score
        FROM
            results
        GROUP BY
            subject_id
    ) AS subject_avg ON sub.subject_id = subject_avg.subject_id
ORDER BY
    sub.subject_name;
    

-- Assume these are midterm results
SELECT
    s.student_name,
    sub.subject_name,
    r.score,
    r.exam_type
FROM
    students s
JOIN
    results r ON s.student_id = r.student_id
JOIN
    subjects sub ON r.subject_id = sub.subject_id
WHERE
    r.exam_type = 'Final'

UNION ALL

-- Midterm results (for demonstration)
SELECT
    s.student_name,
    sub.subject_name,
    65.0 AS score,
    'Midterm' AS exam_type
FROM
    students s
JOIN
    subjects sub ON s.course_id = sub.course_id
WHERE
    s.student_id = 1001 AND sub.subject_name = 'Database Systems';
    
    
SELECT
    s.student_name,
    sub.subject_name,
    r.score,
    CASE
        WHEN r.score >= 90 THEN 'A'
        WHEN r.score >= 80 THEN 'B'
        WHEN r.score >= 70 THEN 'C'
        WHEN r.score >= 60 THEN 'D'
        ELSE 'F'
    END AS letter_grade
FROM
    students s
JOIN
    results r ON s.student_id = r.student_id
JOIN
    subjects sub ON r.subject_id = sub.subject_id
WHERE
    r.exam_type = 'Final'
ORDER BY
    s.student_name, sub.subject_name;
    


SELECT
    c.course_name,
    AVG(r.score) AS average_course_score
FROM
    students s
JOIN
    results r ON s.student_id = r.student_id
JOIN
    subjects sub ON r.subject_id = sub.subject_id
JOIN
    courses c ON s.course_id = c.course_id
GROUP BY
    c.course_name
ORDER BY
    average_course_score DESC;
    
    

SELECT
    student_id,
    student_name,
    enrollment_date
FROM
    students
WHERE
    enrollment_date >= DATE_SUB('2025-08-02', INTERVAL 1 YEAR)
ORDER BY
    enrollment_date DESC;
    
    
    
