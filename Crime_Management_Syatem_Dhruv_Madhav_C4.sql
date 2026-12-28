-- CRIME MANAGEMENT SYSTEM


DROP DATABASE IF EXISTS crime_records;
CREATE DATABASE crime_records;
USE crime_records;

-- ============================================================
--  DDL, data types, primary keys, foreign keys,
-- NOT NULL, UNIQUE, DEFAULT, and CHECK constraints
-- ============================================================

CREATE TABLE Officers (
    officer_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    rank_name VARCHAR(50) NOT NULL,
    department VARCHAR(100) NOT NULL,
    contact_number VARCHAR(15) NOT NULL UNIQUE,
    active BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE Victims (
    victim_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    age INT,
    gender VARCHAR(20),
    address VARCHAR(200),
    contact_number VARCHAR(15),
    CONSTRAINT chk_victim_age CHECK (age IS NULL OR age > 0)
);

CREATE TABLE Suspects (
    suspect_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    age INT,
    gender VARCHAR(20),
    address VARCHAR(200),
    criminal_record TEXT,
    CONSTRAINT chk_suspect_age CHECK (age IS NULL OR age > 0)
);

CREATE TABLE Crimes (
    crime_id INT AUTO_INCREMENT PRIMARY KEY,
    case_number VARCHAR(30) NOT NULL UNIQUE,
    crime_type VARCHAR(100) NOT NULL,
    crime_date DATE NOT NULL,
    crime_location VARCHAR(200) NOT NULL,
    description TEXT,
    status ENUM('Reported','Under Investigation','Pending Trial','Solved','Closed')
        NOT NULL DEFAULT 'Reported',
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Bridge tables allow one crime to have multiple victims/suspects and vice versa.
CREATE TABLE CrimeVictims (
    crime_id INT NOT NULL,
    victim_id INT NOT NULL,
    PRIMARY KEY (crime_id, victim_id),
    FOREIGN KEY (crime_id) REFERENCES Crimes(crime_id) ON DELETE CASCADE,
    FOREIGN KEY (victim_id) REFERENCES Victims(victim_id) ON DELETE RESTRICT
);

CREATE TABLE CrimeSuspects (
    crime_id INT NOT NULL,
    suspect_id INT NOT NULL,
    PRIMARY KEY (crime_id, suspect_id),
    FOREIGN KEY (crime_id) REFERENCES Crimes(crime_id) ON DELETE CASCADE,
    FOREIGN KEY (suspect_id) REFERENCES Suspects(suspect_id) ON DELETE RESTRICT
);

-- Officer assignments are kept here so each crime can have a team.
CREATE TABLE CaseAssignments (
    assignment_id INT AUTO_INCREMENT PRIMARY KEY,
    crime_id INT NOT NULL,
    officer_id INT NOT NULL,
    role VARCHAR(50) NOT NULL DEFAULT 'Investigator',
    assigned_on DATE NOT NULL DEFAULT (CURRENT_DATE),
    UNIQUE (crime_id, officer_id),
    FOREIGN KEY (crime_id) REFERENCES Crimes(crime_id) ON DELETE CASCADE,
    FOREIGN KEY (officer_id) REFERENCES Officers(officer_id) ON DELETE RESTRICT
);

CREATE TABLE Reports (
    report_id INT AUTO_INCREMENT PRIMARY KEY,
    crime_id INT NOT NULL,
    officer_id INT NOT NULL,
    report_date DATE NOT NULL DEFAULT (CURRENT_DATE),
    details TEXT NOT NULL,
    FOREIGN KEY (crime_id) REFERENCES Crimes(crime_id) ON DELETE CASCADE,
    FOREIGN KEY (officer_id) REFERENCES Officers(officer_id) ON DELETE RESTRICT
);

CREATE TABLE Trials (
    trial_id INT AUTO_INCREMENT PRIMARY KEY,
    crime_id INT NOT NULL,
    trial_date DATE,
    judge_name VARCHAR(100),
    verdict ENUM('Pending','Guilty','Not Guilty','Dismissed') NOT NULL DEFAULT 'Pending',
    sentence TEXT,
    FOREIGN KEY (crime_id) REFERENCES Crimes(crime_id) ON DELETE CASCADE
);



ALTER TABLE Officers ADD COLUMN email VARCHAR(150) UNIQUE;
DESCRIBE Crimes;
SHOW TABLES;

-- ============================================================
--  INSERT, UPDATE, DELETE, DEFAULT, UPSERT
-- ============================================================

INSERT INTO Officers (name, rank_name, department, contact_number) VALUES
('Inspector Sharma', 'Inspector', 'Homicide', '9876543210'),
('Constable Verma', 'Constable', 'Patrol', '9123456780'),
('Sub-Inspector Joshi', 'Sub-Inspector', 'Cyber Crime', '9811122233'),
('Inspector Malhotra', 'Inspector', 'Narcotics', '9797979797'),
('Head Constable Singh', 'Head Constable', 'Traffic', '9001123456');

INSERT INTO Victims (name, age, gender, address, contact_number) VALUES
('Aditi Singh', 28, 'Female', 'Jaipur', '9988776655'),
('Rohan Mehta', 35, 'Male', 'Delhi', '8877665544'),
('Priya Nair', 42, 'Female', 'Kochi', '9123456789'),
('Karan Kapoor', 19, 'Male', 'Chandigarh', '9345678123'),
('Sunita Devi', 55, 'Female', 'Lucknow', '9456123789');

INSERT INTO Suspects (name, age, gender, address, criminal_record) VALUES
('Arjun Rao', 40, 'Male', 'Mumbai', 'Prior burglary conviction'),
('Sara Khan', 30, 'Female', 'Pune', 'Prior fraud conviction'),
('Vikram Yadav', 27, 'Male', 'Agra', 'Prior theft conviction'),
('Meena Rathi', 33, 'Female', 'Indore', 'Prior forgery conviction'),
('Rakesh Patel', 45, 'Male', 'Ahmedabad', 'Prior drug trafficking conviction');

INSERT INTO Crimes (case_number, crime_type, crime_date, crime_location, description, status) VALUES
('CR-2026-001', 'Robbery', '2026-10-10', 'Jaipur Market', 'Armed robbery at jewelry shop', 'Under Investigation'),
('CR-2026-002', 'Fraud', '2026-10-12', 'Delhi Bank', 'Bank fraud case', 'Pending Trial'),
('CR-2026-003', 'Cyber Crime', '2026-09-25', 'Online Portal', 'Phishing scam targeting students', 'Under Investigation'),
('CR-2026-004', 'Drug Possession', '2026-08-15', 'Mumbai Dockyard', 'Seizure of illegal substances', 'Solved'),
('CR-2026-005', 'Hit and Run', '2026-07-20', 'Lucknow Highway', 'Vehicle struck a pedestrian and left the scene', 'Closed');

INSERT INTO CrimeVictims (crime_id, victim_id) VALUES
(1,1), (2,2), (3,3), (4,4), (5,5);

INSERT INTO CrimeSuspects (crime_id, suspect_id) VALUES
(1,1), (2,2), (3,3), (4,5), (5,4);

INSERT INTO CaseAssignments (crime_id, officer_id, role) VALUES
(1,1,'Lead Investigator'), (1,2,'Supporting Officer'),
(2,3,'Lead Investigator'), (3,3,'Lead Investigator'),
(4,4,'Lead Investigator'), (5,5,'Lead Investigator'), (5,2,'Supporting Officer');

INSERT INTO Reports (crime_id, officer_id, report_date, details) VALUES
(1,1,'2026-10-11','Initial investigation started'),
(2,3,'2026-10-13','Suspect identified; evidence submitted'),
(3,3,'2026-09-26','Digital evidence collected'),
(4,4,'2026-08-16','Contraband seized'),
(5,5,'2026-07-21','Witness statements recorded');

INSERT INTO Trials (crime_id, trial_date, judge_name, verdict, sentence) VALUES
(1,'2026-11-05','Justice Rao','Pending',NULL),
(2,'2026-11-10','Justice Mehta','Pending',NULL),
(3,'2026-10-01','Justice Kapoor','Guilty','Fine of INR 50,000'),
(4,'2026-08-20','Justice Nair','Guilty','10 years imprisonment'),
(5,'2026-07-25','Justice Sharma','Not Guilty',NULL);

-
DELETE an incorrect assignment without deleting the crime.
DELETE FROM CaseAssignments WHERE crime_id = 1 AND officer_id = 2;


-- Here contact_number is the unique key used by ON DUPLICATE KEY UPDATE.
INSERT INTO Officers (name, rank_name, department, contact_number)
VALUES ('Inspector Sharma', 'Inspector', 'Cyber Crime', '9876543210')
ON DUPLICATE KEY UPDATE department = VALUES(department), rank_name = VALUES(rank_name);

-- ============================================================
--  SELECT, WHERE, DISTINCT, LIMIT, operators, NULL, LIKE
-- ============================================================

-- Choose columns and sort newest first.
SELECT case_number, crime_type, crime_date, status
FROM Crimes
ORDER BY crime_date DESC
LIMIT 5;

-- DISTINCT values, comparison, BETWEEN, IN, AND/OR, LIKE.
SELECT DISTINCT crime_type FROM Crimes ORDER BY crime_type;

SELECT case_number, crime_type, crime_date
FROM Crimes
WHERE crime_date BETWEEN '2026-08-01' AND '2026-10-31'
  AND status IN ('Reported','Under Investigation','Pending Trial')
  AND (crime_type LIKE '%Crime%' OR crime_type LIKE 'Rob%');

-- NULL checks must use IS NULL / IS NOT NULL.
SELECT case_number, crime_type FROM Crimes WHERE description IS NOT NULL;
SELECT trial_id, crime_id FROM Trials WHERE sentence IS NULL;


SELECT case_number, crime_type, status
FROM Crimes
WHERE (status = 'Solved' OR status = 'Closed')
  AND crime_date >= '2026-01-01';

-- ============================================================
-- LAB 07: ORDER BY, scalar functions, GROUP BY, HAVING
-- ============================================================

SELECT case_number,
       UPPER(crime_type) AS crime_type_upper,
       DATE_FORMAT(crime_date, '%d-%b-%Y') AS formatted_date,
       LENGTH(description) AS description_length
FROM Crimes
ORDER BY crime_date DESC;

-- Aggregate functions and grouping.
SELECT status, COUNT(*) AS crime_count
FROM Crimes
GROUP BY status
ORDER BY crime_count DESC;

SELECT crime_type, COUNT(*) AS crime_count
FROM Crimes
GROUP BY crime_type
HAVING COUNT(*) >= 1
ORDER BY crime_count DESC, crime_type;

SELECT YEAR(crime_date) AS crime_year, MONTH(crime_date) AS crime_month,
       COUNT(*) AS crimes_reported
FROM Crimes
GROUP BY YEAR(crime_date), MONTH(crime_date)
ORDER BY crime_year DESC, crime_month DESC;

-- ============================================================
--  JOINs — inner, left outer, self join, cartesian example
-- ============================================================

-- INNER JOIN: assigned officers for each crime.
SELECT c.case_number, c.crime_type, o.name AS officer_name, ca.role
FROM CaseAssignments ca
JOIN Crimes c ON c.crime_id = ca.crime_id
JOIN Officers o ON o.officer_id = ca.officer_id
ORDER BY c.crime_id, ca.role;

-- LEFT JOIN: include crimes even when no suspect is linked.
SELECT c.case_number, c.crime_type, s.name AS suspect_name
FROM Crimes c
LEFT JOIN CrimeSuspects cs ON cs.crime_id = c.crime_id
LEFT JOIN Suspects s ON s.suspect_id = cs.suspect_id
ORDER BY c.crime_id;

-- Join crimes, victims, and suspects.
SELECT c.case_number, c.crime_type, v.name AS victim_name, s.name AS suspect_name
FROM Crimes c
LEFT JOIN CrimeVictims cv ON cv.crime_id = c.crime_id
LEFT JOIN Victims v ON v.victim_id = cv.victim_id
LEFT JOIN CrimeSuspects cs ON cs.crime_id = c.crime_id
LEFT JOIN Suspects s ON s.suspect_id = cs.suspect_id
ORDER BY c.crime_id;

-- Self join: compare officers in the same department (each pair once).
SELECT a.name AS officer_one, b.name AS officer_two, a.department
FROM Officers a
JOIN Officers b ON a.department = b.department AND a.officer_id < b.officer_id;

-- Cartesian product demonstration only; use LIMIT to keep output small.
SELECT o.name, c.case_number FROM Officers o CROSS JOIN Crimes c LIMIT 10;

-- ============================================================
-- SUBQUERIES — IN, EXISTS, correlated, ANY / ALL
-- ============================================================

-- Crimes assigned to officers in the Cyber Crime department (IN).
SELECT case_number, crime_type
FROM Crimes
WHERE crime_id IN (
    SELECT crime_id
    FROM CaseAssignments
    WHERE officer_id IN (SELECT officer_id FROM Officers WHERE department = 'Cyber Crime')
);

-- Crimes that have at least one linked victim (EXISTS).
SELECT c.case_number, c.crime_type
FROM Crimes c
WHERE EXISTS (SELECT 1 FROM CrimeVictims cv WHERE cv.crime_id = c.crime_id);

-- Correlated subquery: each officer with their assignment count.
SELECT o.name,
       (SELECT COUNT(*) FROM CaseAssignments ca WHERE ca.officer_id = o.officer_id) AS assigned_cases
FROM Officers o;

-- Crimes dated earlier than every recorded trial date (ALL).
SELECT case_number, crime_date
FROM Crimes
WHERE crime_date < ALL (SELECT trial_date FROM Trials WHERE trial_date IS NOT NULL);

-- Crime(s) assigned to at least one officer in a department (ANY).
SELECT case_number, crime_type
FROM Crimes
WHERE crime_id = ANY (
    SELECT ca.crime_id
    FROM CaseAssignments ca
    JOIN Officers o ON o.officer_id = ca.officer_id
    WHERE o.department = 'Patrol'
);

-- ============================================================
--  VIEWS — create, query, remove
-- ============================================================

CREATE VIEW CrimeCaseSummary AS
SELECT c.crime_id, c.case_number, c.crime_type, c.crime_date,
       c.crime_location, c.status,
       GROUP_CONCAT(DISTINCT o.name ORDER BY o.name SEPARATOR ', ') AS assigned_officers
FROM Crimes c
LEFT JOIN CaseAssignments ca ON ca.crime_id = c.crime_id
LEFT JOIN Officers o ON o.officer_id = ca.officer_id
GROUP BY c.crime_id, c.case_number, c.crime_type, c.crime_date,
         c.crime_location, c.status;

SELECT * FROM CrimeCaseSummary ORDER BY crime_date DESC;


-- ============================================================
--  DCL — user privileges (requires database admin privileges)
-- Replace the example username/password before running.
-- ============================================================

CREATE USER 'crime_reader'@'localhost' IDENTIFIED BY 'ReplaceWithStrongPassword';
GRANT SELECT ON crime_records.* TO 'crime_reader'@'localhost';
SHOW GRANTS FOR 'crime_reader'@'localhost';
REVOKE SELECT ON crime_records.* FROM 'crime_reader'@'localhost';
DROP USER 'crime_reader'@'localhost';

-- ============================================================
--  TCL — transactions, savepoints, rollback
-- Run as one block when practicing; COMMIT makes changes permanent.
-- ============================================================

START TRANSACTION;
INSERT INTO Crimes (case_number, crime_type, crime_date, crime_location)
VALUES ('CR-2026-TEST', 'Test Record', CURRENT_DATE, 'Training Location');
SAVEPOINT after_crime;
INSERT INTO CaseAssignments (crime_id, officer_id, role)
SELECT crime_id, 1, 'Lead Investigator' FROM Crimes WHERE case_number = 'CR-2026-TEST';
ROLLBACK TO SAVEPOINT after_crime; 
ROLLBACK; 

