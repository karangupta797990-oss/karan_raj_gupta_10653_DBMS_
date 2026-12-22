-- Name            : Karan Raj Gupta
-- Roll Number     : RU-25-10653
-- Unit Number     : 2
-- Question Number : 2.1
-- Practical Title : ER Model for a Campus Placement System

DROP SCHEMA IF EXISTS q2_1 CASCADE;
CREATE SCHEMA q2_1;
SET search_path TO q2_1;

CREATE TABLE department (
    dept_id   INT PRIMARY KEY,
    dept_name VARCHAR(60) NOT NULL UNIQUE
);
CREATE TABLE student (                 -- composite name is split; age is derived
    student_id INT PRIMARY KEY,
    first_name VARCHAR(30) NOT NULL,
    last_name  VARCHAR(30) NOT NULL,
    dob        DATE NOT NULL,
    cgpa       NUMERIC(4,2) NOT NULL CHECK (cgpa BETWEEN 0 AND 10),
    dept_id    INT NOT NULL REFERENCES department
);
CREATE TABLE student_skill (           -- multivalued attribute
    student_id INT REFERENCES student ON DELETE CASCADE,
    skill      VARCHAR(30),
    PRIMARY KEY (student_id, skill)
);
CREATE TABLE company (
    company_id INT PRIMARY KEY,
    name       VARCHAR(60) NOT NULL UNIQUE,
    city       VARCHAR(40) NOT NULL
);
CREATE TABLE job (
    job_id     INT PRIMARY KEY,
    company_id INT NOT NULL REFERENCES company,
    title      VARCHAR(60) NOT NULL,
    package_lpa NUMERIC(5,2) NOT NULL CHECK (package_lpa > 0),
    min_cgpa   NUMERIC(4,2) NOT NULL DEFAULT 0
);
CREATE TABLE application (             -- associative entity: Student M:N Job
    application_id INT PRIMARY KEY,
    student_id INT NOT NULL REFERENCES student,
    job_id     INT NOT NULL REFERENCES job,
    applied_on DATE NOT NULL,
    status     VARCHAR(12) NOT NULL DEFAULT 'APPLIED'
               CHECK (status IN ('APPLIED','SHORTLISTED','SELECTED','REJECTED')),
    UNIQUE (student_id, job_id)
);
CREATE TABLE interview (               -- weak entity of Application
    application_id INT REFERENCES application ON DELETE CASCADE,
    round_no       INT CHECK (round_no > 0),
    interview_date DATE NOT NULL,
    mode           VARCHAR(7) NOT NULL CHECK (mode IN ('ONLINE','OFFLINE')),
    result         VARCHAR(8) CHECK (result IN ('PASS','FAIL')),
    PRIMARY KEY (application_id, round_no)
);

INSERT INTO department VALUES (1,'CSE'), (2,'ECE');
INSERT INTO student VALUES
 (1,'Aarav','Sharma','2004-05-10',8.7,1),
 (2,'Diya','Patel','2005-02-18',9.1,1),
 (3,'Kabir','Khan','2004-12-30',7.4,2);
INSERT INTO student_skill VALUES (1,'SQL'), (1,'Python'), (2,'Java'), (3,'VLSI');
INSERT INTO company VALUES (1,'TechNova','Pune'), (2,'CircuitWorks','Bengaluru');
INSERT INTO job VALUES (1,1,'Software Engineer',12.0,8.0), (2,2,'Design Engineer',9.5,7.0);
INSERT INTO application VALUES
 (1,1,1,'2026-09-01','SELECTED'), (2,2,1,'2026-09-02','SHORTLISTED'), (3,3,2,'2026-09-05','APPLIED');
INSERT INTO interview VALUES
 (1,1,'2026-09-10','ONLINE','PASS'), (1,2,'2026-09-12','OFFLINE','PASS'),
 (2,1,'2026-09-10','ONLINE',NULL);

\echo '--- Students with derived age and multivalued skills ---'
SELECT s.student_id, s.first_name || ' ' || s.last_name AS name,
       EXTRACT(YEAR FROM age(DATE '2026-12-01', s.dob))::INT AS age_on_1_dec_2026,
       string_agg(k.skill, ', ' ORDER BY k.skill) AS skills
FROM student s LEFT JOIN student_skill k USING (student_id)
GROUP BY s.student_id ORDER BY s.student_id;

\echo '--- Applications with interview rounds ---'
SELECT s.first_name, c.name AS company, j.title, a.status, COUNT(i.round_no) AS rounds
FROM application a
JOIN student s USING (student_id)
JOIN job j USING (job_id)
JOIN company c USING (company_id)
LEFT JOIN interview i USING (application_id)
GROUP BY a.application_id, s.first_name, c.name, j.title, a.status
ORDER BY a.application_id;

\echo '--- EXPECTED ERROR: duplicate application ---'
INSERT INTO application VALUES (4,1,1,'2026-09-20','APPLIED');
\echo '--- EXPECTED ERROR: interview for a non-existent application ---'
INSERT INTO interview VALUES (99,1,'2026-09-20','ONLINE',NULL);
