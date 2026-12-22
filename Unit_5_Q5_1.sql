-- Name            : Karan Raj Gupta
-- Roll Number     : RU-25-10653
-- Unit Number     : 5
-- Question Number : 5.1
-- Practical Title : PL/pgSQL Stored Procedure and Function Toolkit

DROP SCHEMA IF EXISTS q5_1 CASCADE;
CREATE SCHEMA q5_1;
SET search_path TO q5_1;

CREATE TABLE employee (
    emp_id     INT PRIMARY KEY,
    name       VARCHAR(60) NOT NULL,
    dept       VARCHAR(30) NOT NULL,
    basic_pay  NUMERIC(10,2) NOT NULL CHECK (basic_pay > 0),
    allowances NUMERIC(10,2) NOT NULL DEFAULT 0 CHECK (allowances >= 0),
    deductions NUMERIC(10,2) NOT NULL DEFAULT 0 CHECK (deductions >= 0)
);
CREATE TABLE salary_transaction (
    txn_id     SERIAL PRIMARY KEY,
    emp_id     INT NOT NULL REFERENCES employee,
    pay_month  DATE NOT NULL,
    net_salary NUMERIC(10,2) NOT NULL,
    band       VARCHAR(10) NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT now(),
    UNIQUE (emp_id, pay_month)
);
INSERT INTO employee VALUES
 (1,'Asha','IT',60000,12000,5000), (2,'Vikram','IT',40000,8000,3000),
 (3,'Neha','HR',35000,5000,2000), (4,'Imran','IT',80000,15000,9000);

CREATE FUNCTION net_salary(p_basic NUMERIC, p_allow NUMERIC, p_deduct NUMERIC)
RETURNS NUMERIC LANGUAGE plpgsql IMMUTABLE AS $$
BEGIN
    IF p_basic IS NULL OR p_allow IS NULL OR p_deduct IS NULL THEN
        RAISE EXCEPTION 'Salary components cannot be NULL';
    ELSIF p_basic < 0 OR p_allow < 0 OR p_deduct < 0 THEN
        RAISE EXCEPTION 'Salary components cannot be negative';
    ELSIF p_deduct > p_basic + p_allow THEN
        RAISE EXCEPTION 'Deductions exceed gross salary';
    END IF;
    RETURN p_basic + p_allow - p_deduct;
END $$;

CREATE PROCEDURE process_payroll(p_dept VARCHAR, p_month DATE)
LANGUAGE plpgsql AS $$
DECLARE
    cur CURSOR FOR SELECT * FROM q5_1.employee WHERE dept = p_dept ORDER BY emp_id;
    emp     q5_1.employee%ROWTYPE;
    v_net   NUMERIC;
    v_band  VARCHAR(10);
    v_count INT := 0;
BEGIN
    IF p_month IS NULL THEN
        RAISE EXCEPTION 'Pay month is required';
    END IF;

    OPEN cur;
    LOOP
        FETCH cur INTO emp;
        EXIT WHEN NOT FOUND;

        v_net := q5_1.net_salary(emp.basic_pay, emp.allowances, emp.deductions);
        IF v_net >= 70000 THEN
            v_band := 'HIGH';
        ELSE
            v_band := 'STANDARD';
        END IF;

        BEGIN
            INSERT INTO q5_1.salary_transaction (emp_id, pay_month, net_salary, band)
            VALUES (emp.emp_id, date_trunc('month', p_month), v_net, v_band);
            v_count := v_count + 1;
        EXCEPTION WHEN unique_violation THEN
            RAISE NOTICE 'Employee % is already paid for this month, skipped', emp.emp_id;
        END;
    END LOOP;
    CLOSE cur;

    IF v_count = 0 THEN
        RAISE NOTICE 'No new payments for department %', p_dept;
    ELSE
        RAISE NOTICE '% employee(s) paid in %', v_count, p_dept;
    END IF;
END $$;

\echo '--- Valid: function call ---'
SELECT net_salary(50000, 10000, 4000);
\echo '--- Valid: monthly payroll for IT ---'
CALL process_payroll('IT', DATE '2026-12-01');
SELECT emp_id, pay_month, net_salary, band FROM salary_transaction ORDER BY emp_id;
\echo '--- Running the same month again (handled exception) ---'
CALL process_payroll('IT', DATE '2026-12-01');
\echo '--- Unknown department ---'
CALL process_payroll('Sales', DATE '2026-12-01');
\echo '--- EXPECTED ERROR: negative basic pay ---'
SELECT net_salary(-1, 0, 0);
\echo '--- EXPECTED ERROR: deductions exceed gross ---'
SELECT net_salary(1000, 0, 5000);
\echo '--- EXPECTED ERROR: NULL month ---'
CALL process_payroll('IT', NULL);
