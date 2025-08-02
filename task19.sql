create database jobportal_db;
use jobportal_db;


CREATE TABLE companies (
    company_id INT PRIMARY KEY,
    company_name VARCHAR(100),
    city VARCHAR(50)
);


INSERT INTO companies (company_id, company_name, city) VALUES
(101, 'Tech Solutions Inc.', 'Chennai'),
(102, 'Marketing Pros', 'Bangalore'),
(103, 'Global Finance Corp.', 'Chennai');


CREATE TABLE jobs (
    job_id INT PRIMARY KEY,
    company_id INT,
    job_title VARCHAR(100),
    job_type VARCHAR(20), 
    FOREIGN KEY (company_id) REFERENCES companies(company_id)
);


INSERT INTO jobs (job_id, company_id, job_title, job_type) VALUES
(201, 101, 'Software Engineer', 'Full-time'),
(202, 101, 'Data Analyst Intern', 'Internship'),
(203, 102, 'Marketing Manager', 'Full-time'),
(204, 103, 'Financial Analyst', 'Full-time');


CREATE TABLE applicants (
    applicant_id INT PRIMARY KEY,
    applicant_name VARCHAR(100),
    email VARCHAR(100) UNIQUE
);


INSERT INTO applicants (applicant_id, applicant_name, email) VALUES
(301, 'Alice Johnson', 'alice@example.com'),
(302, 'Bob Williams', 'bob@example.com'),
(303, 'Charlie Davis', 'charlie@example.com');


CREATE TABLE applications (
    application_id INT PRIMARY KEY,
    job_id INT,
    applicant_id INT,
    application_date DATE,
    application_status VARCHAR(20), -- 'In Review', 'Shortlisted', 'Rejected'
    FOREIGN KEY (job_id) REFERENCES jobs(job_id),
    FOREIGN KEY (applicant_id) REFERENCES applicants(applicant_id)
);


INSERT INTO applications (application_id, job_id, applicant_id, application_date, application_status) VALUES
(401, 201, 301, '2025-07-28', 'In Review'),
(402, 202, 301, '2025-07-28', 'Shortlisted'),
(403, 203, 302, '2025-07-29', 'Rejected'),
(404, 204, 301, '2025-07-30', 'In Review'),
(405, 201, 302, '2025-07-31', 'In Review'),
(406, 202, 301, '2025-08-01', 'Shortlisted'),
(407, 201, 303, '2025-08-01', 'In Review'),
(408, 204, 302, '2025-08-02', 'In Review');


SELECT
    j.job_title
FROM
    jobs j
JOIN
    applications a ON j.job_id = a.job_id
WHERE
    a.applicant_id IN (
        SELECT applicant_id
        FROM applications
        GROUP BY applicant_id
        HAVING COUNT(application_id) > 3
    )
GROUP BY
    j.job_title
ORDER BY
    j.job_title;
    
    

SELECT
    a.application_id,
    j.job_title,
    app.applicant_name,
    CASE app.application_status
        WHEN 'Shortlisted' THEN 'Congratulations, you have been shortlisted!'
        WHEN 'Rejected' THEN 'Thank you for your interest. Unfortunately...'
        WHEN 'In Review' THEN 'Your application is currently being reviewed.'
        ELSE 'Status not available'
    END AS notification_status
FROM
    applications app
JOIN
    jobs j ON app.job_id = j.job_id
JOIN
    applicants a ON app.applicant_id = a.applicant_id
ORDER BY
    app.application_id;
    
    
    
SELECT
    j.job_title,
    j.job_type,
    COUNT(a.application_id) AS total_applications
FROM
    jobs j
JOIN
    applications a ON j.job_id = a.job_id
GROUP BY
    j.job_title, j.job_type
ORDER BY
    total_applications DESC;
    
    


SELECT
    job_id,
    job_title,
    job_type
FROM
    jobs
WHERE
    job_type = 'Full-time'

UNION

SELECT
    job_id,
    job_title,
    job_type
FROM
    jobs
WHERE
    job_type = 'Internship'
ORDER BY
    job_type, job_title;
    
    
SELECT
    a.applicant_name,
    j.job_title,
    COUNT(app.application_id) AS applications_for_job
FROM
    applicants a
JOIN
    applications app ON a.applicant_id = app.applicant_id
JOIN
    jobs j ON app.job_id = j.job_id
GROUP BY
    a.applicant_name, j.job_title
HAVING
    COUNT(app.application_id) = (
        SELECT MAX(sub_application_count)
        FROM (
            SELECT
                job_id,
                COUNT(application_id) AS sub_application_count
            FROM
                applications
            WHERE
                applicant_id = a.applicant_id
            GROUP BY
                job_id
        ) AS job_application_counts
    )
ORDER BY
    a.applicant_name, applications_for_job DESC;
    
    

SELECT
    app.application_id,
    a.applicant_name,
    j.job_title,
    app.application_date
FROM
    applications app
JOIN
    applicants a ON app.applicant_id = a.applicant_id
JOIN
    jobs j ON app.job_id = j.job_id
WHERE
    app.application_date BETWEEN DATE_SUB('2025-08-02', INTERVAL 7 DAY) AND '2025-08-02'
ORDER BY
    app.application_date DESC;
    
    
