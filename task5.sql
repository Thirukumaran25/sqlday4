create database hospital_db;
use hospital_db;


CREATE TABLE doctors (
    doctor_id INT PRIMARY KEY,
    doctor_name VARCHAR(100),
    department VARCHAR(100)
);


INSERT INTO doctors (doctor_id, doctor_name, department) VALUES
(101, 'Dr. Sarah Connor', 'Cardiology'),
(102, 'Dr. Alex Lee', 'Oncology'),
(103, 'Dr. Jane Foster', 'Pediatrics'),
(104, 'Dr. Mark Evans', 'Cardiology');



CREATE TABLE patients (
    patient_id INT PRIMARY KEY,
    patient_name VARCHAR(100),
    patient_type VARCHAR(50), 
    admission_date DATE,
    discharge_date DATE
);


INSERT INTO patients (patient_id, patient_name, patient_type, admission_date, discharge_date) VALUES
(201, 'John Doe', 'Inpatient', '2025-07-01', '2025-07-10'),
(202, 'Jane Smith', 'Outpatient', '2025-07-28', NULL),
(203, 'Michael Johnson', 'Inpatient', '2025-06-15', '2025-07-15'),
(204, 'Emily Davis', 'Outpatient', '2025-07-29', NULL),
(205, 'Robert Brown', 'Inpatient', '2025-07-20', '2025-07-25'),
(206, 'Susan Wilson', 'Outpatient', '2025-08-01', NULL);



CREATE TABLE treatments (
    treatment_id INT PRIMARY KEY,
    patient_id INT,
    doctor_id INT,
    treatment_date DATE,
    treatment_count INT,
    bill_amount DECIMAL(10, 2),
    FOREIGN KEY (patient_id) REFERENCES patients(patient_id),
    FOREIGN KEY (doctor_id) REFERENCES doctors(doctor_id)
);


INSERT INTO treatments (treatment_id, patient_id, doctor_id, treatment_date, treatment_count, bill_amount) VALUES
(301, 201, 101, '2025-07-01', 1, 5000.00),
(302, 201, 101, '2025-07-05', 1, 2000.00),
(303, 202, 102, '2025-07-28', 1, 1500.00),
(304, 203, 103, '2025-06-16', 1, 3000.00),
(305, 203, 103, '2025-06-25', 1, 2500.00),
(306, 203, 103, '2025-07-05', 1, 1000.00),
(307, 203, 103, '2025-07-10', 1, 500.00),
(308, 204, 104, '2025-07-29', 1, 1800.00),
(309, 205, 101, '2025-07-20', 1, 1000.00),
(310, 206, 102, '2025-08-01', 1, 1200.00);



SELECT
    d.doctor_name,
    patient_counts.total_patients
FROM
    doctors d
JOIN
    (
        SELECT
            doctor_id,
            COUNT(DISTINCT patient_id) AS total_patients
        FROM
            treatments
        GROUP BY
            doctor_id
    ) AS patient_counts ON d.doctor_id = patient_counts.doctor_id
ORDER BY
    patient_counts.total_patients DESC;
    
    
    
SELECT
    patient_name
FROM
    patients
WHERE
    patient_id IN (
        SELECT
            patient_id
        FROM
            treatments
        GROUP BY
            patient_id
        HAVING
            COUNT(*) > 3
    );
    
    
    
SELECT
    p.patient_name,
    COUNT(t.treatment_id) AS treatment_count,
    SUM(t.bill_amount) AS total_bill_amount,
    CASE
        WHEN COUNT(t.treatment_id) > 1 THEN 'Critical'
        WHEN SUM(t.bill_amount) > 5000 THEN 'Critical'
        ELSE 'Stable'
    END AS patient_status
FROM
    patients p
JOIN
    treatments t ON p.patient_id = t.patient_id
GROUP BY
    p.patient_name
ORDER BY
    patient_status DESC, total_bill_amount DESC;
    
    
    
SELECT
    p.patient_name,
    d.department,
    DATEDIFF(p.discharge_date, p.admission_date) AS hospital_stay_days
FROM
    patients p
JOIN
    doctors d ON p.patient_id IN (SELECT patient_id FROM treatments WHERE doctor_id = d.doctor_id)
WHERE
    DATEDIFF(p.discharge_date, p.admission_date) = (
        SELECT MAX(DATEDIFF(p2.discharge_date, p2.admission_date))
        FROM patients p2
        JOIN treatments t ON p2.patient_id = t.patient_id
        WHERE t.doctor_id IN (SELECT doctor_id FROM doctors d2 WHERE d2.department = d.department)
    )
ORDER BY
    d.department;
    
    
    
SELECT
    DISTINCT p.patient_name,
    t.treatment_date
FROM
    patients p
JOIN
    treatments t ON p.patient_id = t.patient_id
WHERE
    t.treatment_date >= DATE_SUB('2025-08-02', INTERVAL 30 DAY)
ORDER BY
    t.treatment_date DESC;
    
    
    
    
SELECT
    patient_id,
    patient_name,
    patient_type,
    admission_date AS start_date,
    discharge_date AS end_date
FROM
    patients
WHERE
    patient_type = 'Inpatient'

UNION

SELECT
    p.patient_id,
    p.patient_name,
    p.patient_type,
    t.treatment_date AS start_date,
    NULL AS end_date
FROM
    patients p
JOIN
    treatments t ON p.patient_id = t.patient_id
WHERE
    p.patient_type = 'Outpatient'
ORDER BY
    start_date DESC;
    
    
    