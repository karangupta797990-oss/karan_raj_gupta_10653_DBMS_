-- Name            : Karan Raj Gupta
-- Roll Number     : RU-25-10653
-- Unit Number     : 1
-- Question Number : 1.2
-- Practical Title : Relational Database Design for a Clinic

DROP SCHEMA IF EXISTS q1_2 CASCADE;
CREATE SCHEMA q1_2;
SET search_path TO q1_2;

CREATE TABLE patient (
    patient_id SERIAL PRIMARY KEY,
    name       VARCHAR(60) NOT NULL,
    dob        DATE NOT NULL,
    gender     CHAR(1) CHECK (gender IN ('M','F','O')),
    phone      VARCHAR(15) NOT NULL UNIQUE
);
CREATE TABLE doctor (
    doctor_id  SERIAL PRIMARY KEY,
    name       VARCHAR(60) NOT NULL,
    speciality VARCHAR(40) NOT NULL,
    fee        NUMERIC(8,2) NOT NULL CHECK (fee >= 0)
);
CREATE TABLE appointment (
    appt_id    SERIAL PRIMARY KEY,
    patient_id INT NOT NULL REFERENCES patient,
    doctor_id  INT NOT NULL REFERENCES doctor,
    appt_time  TIMESTAMP NOT NULL,
    status     VARCHAR(10) NOT NULL DEFAULT 'BOOKED'
               CHECK (status IN ('BOOKED','COMPLETED','CANCELLED')),
    UNIQUE (doctor_id, appt_time)          -- prevents double booking
);
CREATE TABLE prescription (
    prescription_id SERIAL PRIMARY KEY,
    appt_id  INT NOT NULL REFERENCES appointment,
    medicine VARCHAR(60) NOT NULL,
    dosage   VARCHAR(40) NOT NULL,
    days     INT NOT NULL CHECK (days > 0)
);
CREATE TABLE bill (
    bill_id  SERIAL PRIMARY KEY,
    appt_id  INT NOT NULL UNIQUE REFERENCES appointment,
    amount   NUMERIC(10,2) NOT NULL CHECK (amount >= 0),
    paid     BOOLEAN NOT NULL DEFAULT FALSE,
    bill_date DATE NOT NULL
);

-- DATABASE INSTANCE: the data present at one moment
INSERT INTO patient (name,dob,gender,phone) VALUES
 ('Riya Verma','1998-04-10','F','9000000001'),
 ('Arjun Nair','1985-09-23','M','9000000002'),
 ('Sara Ali','2001-01-05','F','9000000003');
INSERT INTO doctor (name,speciality,fee) VALUES
 ('Dr. Mehta','General Medicine',500), ('Dr. Iyer','Dermatology',700);
INSERT INTO appointment (patient_id,doctor_id,appt_time,status) VALUES
 (1,1,'2026-12-01 10:00','COMPLETED'),
 (2,2,'2026-12-01 11:00','COMPLETED'),
 (3,1,'2026-12-02 10:30','BOOKED');
INSERT INTO prescription (appt_id,medicine,dosage,days) VALUES
 (1,'Paracetamol 500mg','1-0-1',3), (2,'Cetirizine 10mg','0-0-1',5);
INSERT INTO bill (appt_id,amount,paid,bill_date) VALUES
 (1,500,TRUE,'2026-12-01'), (2,700,FALSE,'2026-12-01');

\echo '--- Database schema (structure) ---'
SELECT table_name, column_name, data_type, is_nullable
FROM information_schema.columns WHERE table_schema = 'q1_2'
ORDER BY table_name, ordinal_position;

\echo '--- Database instance (current data) ---'
SELECT a.appt_id, p.name AS patient, d.name AS doctor, a.appt_time, a.status, b.amount, b.paid
FROM appointment a
JOIN patient p USING (patient_id)
JOIN doctor d USING (doctor_id)
LEFT JOIN bill b USING (appt_id)
ORDER BY a.appt_id;

\echo '--- EXPECTED ERROR: double booking the same doctor and time ---'
INSERT INTO appointment (patient_id,doctor_id,appt_time) VALUES (2,1,'2026-12-02 10:30');
