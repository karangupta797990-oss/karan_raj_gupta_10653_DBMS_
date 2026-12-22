-- Name            : Karan Raj Gupta
-- Roll Number     : RU-25-10653
-- Unit Number     : 3
-- Question Number : 3.1
-- Practical Title : Academic Records: DDL, DML and Constraints

DROP SCHEMA IF EXISTS q3_1 CASCADE;
CREATE SCHEMA q3_1;
SET search_path TO q3_1;

-- CREATE
CREATE TABLE department (
    dept_id   INT PRIMARY KEY,
    dept_name VARCHAR(50) NOT NULL UNIQUE
);
CREATE TABLE faculty (
    faculty_id INT PRIMARY KEY,
    name       VARCHAR(60) NOT NULL,
    email      VARCHAR(80) NOT NULL UNIQUE,
    salary     NUMERIC(10,2) NOT NULL CHECK (salary > 0),
    dept_id    INT NOT NULL REFERENCES department
);
CREATE TABLE student (
    student_id     INT PRIMARY KEY,
    name           VARCHAR(60) NOT NULL,
    email          VARCHAR(80) NOT NULL UNIQUE,
    admission_year INT NOT NULL CHECK (admission_year BETWEEN 2000 AND 2100),
    dept_id        INT NOT NULL REFERENCES department
);
CREATE TABLE course (
    course_id  VARCHAR(8) PRIMARY KEY,
    title      VARCHAR(60) NOT NULL,
    credits    INT NOT NULL CHECK (credits BETWEEN 1 AND 6),
    dept_id    INT NOT NULL REFERENCES department,
    faculty_id INT REFERENCES faculty
);
CREATE TABLE enrollment (
    student_id INT REFERENCES student ON DELETE CASCADE,
    course_id  VARCHAR(8) REFERENCES course,
    marks      INT CHECK (marks BETWEEN 0 AND 100),
    PRIMARY KEY (student_id, course_id)
);

-- INSERT
INSERT INTO department VALUES (1,'Computer Science'), (2,'Electronics'), (3,'Mechanical');
INSERT INTO faculty VALUES
 (1,'Dr. Rao','rao@uni.edu',90000,1),
 (2,'Dr. Sen','sen@uni.edu',85000,1),
 (3,'Dr. Das','das@uni.edu',80000,2),
 (4,'Dr. Roy','roy@uni.edu',78000,3);
INSERT INTO student VALUES
 (1,'Aarav','aarav@uni.edu',2024,1), (2,'Diya','diya@uni.edu',2024,1),
 (3,'Kabir','kabir@uni.edu',2024,2), (4,'Meera','meera@uni.edu',2025,2),
 (5,'Rohan','rohan@uni.edu',2025,3), (6,'Isha','isha@uni.edu',2025,3),
 (7,'Vivaan','vivaan@uni.edu',2024,1), (8,'Anaya','anaya@uni.edu',2025,1),
 (9,'Dev','dev@uni.edu',2025,2);
INSERT INTO course VALUES
 ('CS301','DBMS',4,1,1), ('CS302','Operating Systems',4,1,2),
 ('EC201','Digital Circuits',3,2,3), ('EC202','Signals',4,2,3),
 ('ME101','Thermodynamics',3,3,4), ('ME102','Fluid Mechanics',3,3,4);
INSERT INTO enrollment VALUES
 (1,'CS301',88), (1,'CS302',79), (2,'CS301',92), (2,'CS302',85),
 (3,'EC201',67), (3,'EC202',71), (4,'EC201',74), (5,'ME101',58),
 (6,'ME102',81), (7,'CS301',45), (8,'CS302',90), (9,'EC202',63),
 (9,'EC201',69), (5,'ME102',62);

-- ALTER
ALTER TABLE student ADD COLUMN phone VARCHAR(15);
ALTER TABLE course ALTER COLUMN title TYPE VARCHAR(100);
ALTER TABLE faculty ADD COLUMN joined_on DATE DEFAULT DATE '2020-07-01';
ALTER TABLE enrollment ADD COLUMN semester INT NOT NULL DEFAULT 5 CHECK (semester BETWEEN 1 AND 8);

-- UPDATE
UPDATE faculty SET salary = salary * 1.10 WHERE dept_id = 1;
UPDATE enrollment SET marks = marks + 5 WHERE student_id = 7 AND course_id = 'CS301';

-- DELETE safely: inside a transaction, check first
BEGIN;
SELECT * FROM student WHERE student_id = 9;
DELETE FROM student WHERE student_id = 9;     -- enrolments cascade
SELECT COUNT(*) AS enrolments_left_for_9 FROM enrollment WHERE student_id = 9;
COMMIT;

-- DROP (on a scratch table)
CREATE TABLE temp_notice (id INT, message TEXT);
DROP TABLE temp_notice;

\echo '--- Final row counts ---'
SELECT (SELECT COUNT(*) FROM department) AS departments,
       (SELECT COUNT(*) FROM faculty)    AS faculty,
       (SELECT COUNT(*) FROM student)    AS students,
       (SELECT COUNT(*) FROM course)     AS courses,
       (SELECT COUNT(*) FROM enrollment) AS enrolments;
SELECT * FROM faculty ORDER BY faculty_id;
SELECT * FROM enrollment ORDER BY student_id, course_id;

\echo '--- EXPECTED ERROR: CHECK (marks above 100) ---'
INSERT INTO enrollment (student_id,course_id,marks) VALUES (4,'CS301',120);
\echo '--- EXPECTED ERROR: UNIQUE (duplicate email) ---'
INSERT INTO student VALUES (10,'Fake','aarav@uni.edu',2025,1,NULL);
\echo '--- EXPECTED ERROR: NOT NULL (missing name) ---'
INSERT INTO student VALUES (11,NULL,'x@uni.edu',2025,1,NULL);
\echo '--- EXPECTED ERROR: FOREIGN KEY (unknown department) ---'
INSERT INTO student VALUES (12,'Nobody','n@uni.edu',2025,9,NULL);
