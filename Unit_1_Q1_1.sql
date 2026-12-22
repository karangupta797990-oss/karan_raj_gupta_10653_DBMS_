-- Name            : Karan Raj Gupta
-- Roll Number     : RU-25-10653
-- Unit Number     : 1
-- Question Number : 1.1
-- Practical Title : University Database Blueprint

DROP SCHEMA IF EXISTS q1_1 CASCADE;
CREATE SCHEMA q1_1;
SET search_path TO q1_1;

-- CONCEPTUAL LEVEL (logical schema)
CREATE TABLE department (
    dept_id    INT PRIMARY KEY,
    dept_name  VARCHAR(60) NOT NULL UNIQUE,
    building   VARCHAR(40)
);

CREATE TABLE student (
    student_id INT PRIMARY KEY,
    name       VARCHAR(60)  NOT NULL,
    email      VARCHAR(80)  NOT NULL UNIQUE,
    dob        DATE         NOT NULL,
    dept_id    INT          NOT NULL REFERENCES department
);

CREATE TABLE course (
    course_id  VARCHAR(8) PRIMARY KEY,
    title      VARCHAR(80) NOT NULL,
    credits    INT NOT NULL CHECK (credits BETWEEN 1 AND 6),
    dept_id    INT NOT NULL REFERENCES department
);

CREATE TABLE enrollment (
    student_id INT        REFERENCES student,
    course_id  VARCHAR(8) REFERENCES course,
    semester   VARCHAR(10) NOT NULL,
    grade      CHAR(2),
    PRIMARY KEY (student_id, course_id, semester)
);

INSERT INTO department VALUES (1,'Computer Science','Block A'), (2,'Electronics','Block B');
INSERT INTO student VALUES
 (101,'Aarav Sharma','aarav@uni.edu','2005-03-14',1),
 (102,'Diya Patel','diya@uni.edu','2005-07-02',1),
 (103,'Kabir Khan','kabir@uni.edu','2004-11-21',2);
INSERT INTO course VALUES ('CS301','DBMS',4,1), ('EC201','Digital Circuits',3,2);
INSERT INTO enrollment VALUES
 (101,'CS301','2026-ODD','A'), (102,'CS301','2026-ODD','B+'), (103,'EC201','2026-ODD','A');

-- EXTERNAL LEVEL (one view per user group)
CREATE VIEW v_student_result AS
    SELECT s.student_id, s.name, c.title, e.semester, e.grade
    FROM student s JOIN enrollment e USING (student_id) JOIN course c USING (course_id);

CREATE VIEW v_faculty_classlist AS
    SELECT c.course_id, c.title, s.student_id, s.name
    FROM course c JOIN enrollment e USING (course_id) JOIN student s USING (student_id);

CREATE VIEW v_exam_cell AS
    SELECT student_id, course_id, semester, grade FROM enrollment;

\echo '--- Student view ---'
SELECT * FROM v_student_result WHERE student_id = 101;
\echo '--- Faculty view ---'
SELECT * FROM v_faculty_classlist WHERE course_id = 'CS301' ORDER BY student_id;

-- LOGICAL DATA INDEPENDENCE: change the conceptual schema; the view is unaffected
ALTER TABLE student ADD COLUMN phone VARCHAR(15);
\echo '--- Student view after adding a column (unchanged) ---'
SELECT * FROM v_student_result WHERE student_id = 101;

-- PHYSICAL DATA INDEPENDENCE: change storage/access paths; the query is unchanged
CREATE INDEX idx_enrollment_course ON enrollment(course_id);
\echo '--- Faculty view after adding an index (same result) ---'
SELECT * FROM v_faculty_classlist WHERE course_id = 'CS301' ORDER BY student_id;
