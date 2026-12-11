-- DBMS Module 3 Assignment - Question 1: Hospital Management
-- MySQL 8.0.31+ recommended (for INTERSECT and EXCEPT in Task 17)

-- Task 1: Create and select database
CREATE DATABASE IF NOT EXISTS hospital_db;
USE hospital_db;

-- Re-run safety: drop tables in child-to-parent order
DROP TABLE IF EXISTS doctor_camp;
DROP TABLE IF EXISTS camps;
DROP TABLE IF EXISTS doctors;
DROP TABLE IF EXISTS departments;

-- Task 2: Create the four tables with primary and foreign keys
CREATE TABLE departments (
    dept_id VARCHAR(3) PRIMARY KEY,
    dept_name VARCHAR(50) NOT NULL,
    floor_no INT NOT NULL
);

CREATE TABLE doctors (
    doc_id VARCHAR(4) PRIMARY KEY,
    doc_name VARCHAR(50) NOT NULL,
    dept_id VARCHAR(3),
    senior_id VARCHAR(4),
    consult_fee DECIMAL(8,2) NOT NULL,
    city VARCHAR(50),
    CONSTRAINT fk_doctor_department FOREIGN KEY (dept_id)
        REFERENCES departments(dept_id),
    CONSTRAINT fk_doctor_senior FOREIGN KEY (senior_id)
        REFERENCES doctors(doc_id)
);

CREATE TABLE camps (
    camp_id VARCHAR(4) PRIMARY KEY,
    camp_name VARCHAR(100) NOT NULL,
    dept_id VARCHAR(3) NOT NULL,
    CONSTRAINT fk_camp_department FOREIGN KEY (dept_id)
        REFERENCES departments(dept_id)
);

CREATE TABLE doctor_camp (
    doc_id VARCHAR(4),
    camp_id VARCHAR(4),
    hours INT NOT NULL,
    PRIMARY KEY (doc_id, camp_id),
    CONSTRAINT fk_dc_doctor FOREIGN KEY (doc_id)
        REFERENCES doctors(doc_id),
    CONSTRAINT fk_dc_camp FOREIGN KEY (camp_id)
        REFERENCES camps(camp_id)
);

-- Task 3: Insert all given records
INSERT INTO departments VALUES
('D01','Cardiology',1),
('D02','Orthopedics',2),
('D03','Pediatrics',3),
('D04','Radiology',4),
('D05','Neurology',5);

INSERT INTO doctors VALUES
('DR01','Meera','D01',NULL,900,'Kochi'),
('DR02','Rahul','D01','DR01',700,'Thrissur'),
('DR03','Sneha','D02',NULL,800,'Kottayam'),
('DR04','Arjun','D03','DR03',600,'Kochi'),
('DR05','Tina','D03','DR04',650,'Aluva'),
('DR06','Imran',NULL,'DR01',500,'Kochi');

INSERT INTO camps VALUES
('CP01','Cardiac Checkup Camp','D01'),
('CP02','Bone Density Camp','D02'),
('CP03','Child Vaccination Drive','D03'),
('CP04','Brain Health Study','D05');

INSERT INTO doctor_camp VALUES
('DR01','CP01',10),
('DR02','CP01',8),
('DR03','CP02',12),
('DR04','CP03',15),
('DR06','CP04',6);

-- Task 4: INNER JOIN - doctors with their department names
SELECT d.doc_name, dep.dept_name
FROM doctors d
INNER JOIN departments dep ON d.dept_id = dep.dept_id;

-- Task 5: LEFT JOIN - all doctors, including those without a department
SELECT d.doc_name, dep.dept_name
FROM doctors d
LEFT JOIN departments dep ON d.dept_id = dep.dept_id;

-- Task 6: RIGHT JOIN - all departments, including departments without doctors
SELECT dep.dept_name, d.doc_name
FROM doctors d
RIGHT JOIN departments dep ON d.dept_id = dep.dept_id;

-- Task 7: FULL OUTER JOIN equivalent in MySQL
SELECT d.doc_name, dep.dept_name
FROM doctors d
LEFT JOIN departments dep ON d.dept_id = dep.dept_id
UNION
SELECT d.doc_name, dep.dept_name
FROM doctors d
RIGHT JOIN departments dep ON d.dept_id = dep.dept_id;

-- Task 8: SELF JOIN - each doctor and their senior doctor
SELECT d.doc_name AS doctor_name, s.doc_name AS senior_name
FROM doctors d
LEFT JOIN doctors s ON d.senior_id = s.doc_id;

-- Task 9: CROSS JOIN - every department and camp combination
SELECT dep.dept_name, c.camp_name
FROM departments dep
CROSS JOIN camps c;

-- Task 10: Subquery in WHERE - doctors earning more than overall average fee
SELECT doc_name, consult_fee
FROM doctors
WHERE consult_fee > (SELECT AVG(consult_fee) FROM doctors);

-- Task 11: Subquery in FROM - departments with average doctor fee above 650
SELECT dep.dept_name, fee_avg.avg_fee
FROM departments dep
JOIN (
    SELECT dept_id, AVG(consult_fee) AS avg_fee
    FROM doctors
    WHERE dept_id IS NOT NULL
    GROUP BY dept_id
) AS fee_avg ON dep.dept_id = fee_avg.dept_id
WHERE fee_avg.avg_fee > 650;

-- Task 12: Subquery in SELECT - number of doctors in each department
SELECT dep.dept_name,
       (SELECT COUNT(*)
        FROM doctors d
        WHERE d.dept_id = dep.dept_id) AS doctor_count
FROM departments dep;

-- Task 13: Correlated subquery - doctors paid more than their own department average
SELECT d.doc_name, d.dept_id, d.consult_fee
FROM doctors d
WHERE d.dept_id IS NOT NULL
  AND d.consult_fee > (
      SELECT AVG(d2.consult_fee)
      FROM doctors d2
      WHERE d2.dept_id = d.dept_id
  );

-- Task 14A: EXISTS - departments having at least one doctor
SELECT dep.dept_id, dep.dept_name
FROM departments dep
WHERE EXISTS (
    SELECT 1 FROM doctors d WHERE d.dept_id = dep.dept_id
);

-- Task 14B: NOT EXISTS - departments having no doctors
SELECT dep.dept_id, dep.dept_name
FROM departments dep
WHERE NOT EXISTS (
    SELECT 1 FROM doctors d WHERE d.dept_id = dep.dept_id
);

-- Task 15: ANY - doctors earning more than at least one doctor in D02
SELECT doc_name, consult_fee
FROM doctors
WHERE consult_fee > ANY (
    SELECT consult_fee FROM doctors WHERE dept_id = 'D02'
);

-- Task 16: ALL - doctors earning more than every doctor in D02
SELECT doc_name, consult_fee
FROM doctors
WHERE consult_fee > ALL (
    SELECT consult_fee FROM doctors WHERE dept_id = 'D02'
);

-- Task 17A: UNION - distinct department IDs from doctors and camps
SELECT dept_id FROM doctors WHERE dept_id IS NOT NULL
UNION
SELECT dept_id FROM camps;

-- Task 17B: UNION ALL - department IDs, retaining duplicates
SELECT dept_id FROM doctors WHERE dept_id IS NOT NULL
UNION ALL
SELECT dept_id FROM camps;

-- Task 17C: INTERSECT - department IDs present in both sources (MySQL 8.0.31+)
SELECT dept_id FROM doctors WHERE dept_id IS NOT NULL
INTERSECT
SELECT dept_id FROM camps;

-- Task 17D: EXCEPT - department IDs in doctors but not in camps (MySQL 8.0.31+)
SELECT dept_id FROM doctors WHERE dept_id IS NOT NULL
EXCEPT
SELECT dept_id FROM camps;
