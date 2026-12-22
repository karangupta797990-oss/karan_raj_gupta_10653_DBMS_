-- Name            : Karan Raj Gupta
-- Roll Number     : RU-25-10653
-- Unit Number     : 2
-- Question Number : 2.2
-- Practical Title : Relational Model, Keys and Integrity Constraints

DROP SCHEMA IF EXISTS q2_2 CASCADE;
CREATE SCHEMA q2_2;
SET search_path TO q2_2;

-- Candidate keys: {student_id}, {email}          Primary key: student_id
CREATE TABLE student (
    student_id INT PRIMARY KEY,
    name       VARCHAR(60) NOT NULL,
    email      VARCHAR(80) NOT NULL UNIQUE
);
-- Candidate keys: {subject_id}, {subject_code}   Primary key: subject_id
CREATE TABLE subject (
    subject_id   INT PRIMARY KEY,
    subject_code VARCHAR(8) NOT NULL UNIQUE,
    title        VARCHAR(60) NOT NULL
);
-- Candidate keys: {exam_id}, {subject_id, exam_date}
CREATE TABLE exam (
    exam_id      INT PRIMARY KEY,
    subject_id   INT NOT NULL REFERENCES subject,
    exam_date    DATE NOT NULL,
    duration_min INT NOT NULL CHECK (duration_min BETWEEN 15 AND 180),
    UNIQUE (subject_id, exam_date)
);
-- Candidate keys: {question_id}, {exam_id, question_no}
CREATE TABLE question (
    question_id    INT PRIMARY KEY,
    exam_id        INT NOT NULL REFERENCES exam ON DELETE CASCADE,
    question_no    INT NOT NULL CHECK (question_no > 0),
    question_text  TEXT NOT NULL,
    correct_option CHAR(1) NOT NULL CHECK (correct_option IN ('A','B','C','D')),
    marks          INT NOT NULL CHECK (marks > 0),
    UNIQUE (exam_id, question_no)
);
-- Candidate key and primary key: {student_id, question_id}
CREATE TABLE student_response (
    student_id      INT REFERENCES student,
    question_id     INT REFERENCES question,
    selected_option CHAR(1) CHECK (selected_option IN ('A','B','C','D')),
    PRIMARY KEY (student_id, question_id)
);

INSERT INTO student VALUES (1,'Aarav','aarav@uni.edu'), (2,'Diya','diya@uni.edu');
INSERT INTO subject VALUES (1,'CS301','DBMS');
INSERT INTO exam VALUES (1,1,'2026-12-10',60);
INSERT INTO question VALUES
 (1,1,1,'Which key uniquely identifies a row?','A',2),
 (2,1,2,'Which command removes a table?','C',2);
INSERT INTO student_response VALUES (1,1,'A'), (1,2,'C'), (2,1,'B'), (2,2,'C');

\echo '--- Scores ---'
SELECT s.name,
       SUM(CASE WHEN r.selected_option = q.correct_option THEN q.marks ELSE 0 END) AS score
FROM student s JOIN student_response r USING (student_id) JOIN question q USING (question_id)
GROUP BY s.student_id ORDER BY s.student_id;

\echo '--- EXPECTED ERROR 1 (entity integrity): NULL primary key ---'
INSERT INTO student VALUES (NULL,'Ghost','ghost@uni.edu');
\echo '--- EXPECTED ERROR 2 (key constraint): duplicate email ---'
INSERT INTO student VALUES (3,'Copy','aarav@uni.edu');
\echo '--- EXPECTED ERROR 3 (domain): option outside A-D ---'
UPDATE student_response SET selected_option = 'E' WHERE student_id = 1 AND question_id = 1;
\echo '--- EXPECTED ERROR 4 (referential): response from unknown student ---'
INSERT INTO student_response VALUES (99,1,'A');
\echo '--- EXPECTED ERROR 5 (referential): deleting a student who has responses ---'
DELETE FROM student WHERE student_id = 1;
