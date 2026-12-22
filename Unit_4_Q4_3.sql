-- Name            : Karan Raj Gupta
-- Roll Number     : RU-25-10653
-- Unit Number     : 4
-- Question Number : 4.3
-- Practical Title : Transaction Schedule and Concurrency Control Simulator

-- Two real sessions (T1, T2) are opened with the dblink extension.
-- If your server needs a password, run with:
--   psql -v conn="host=localhost user=postgres password=YOURPASS" -d dbms_practical -f Unit_4_Q4_3.sql
\if :{?conn}
\else
  \set conn ''
\endif

DROP SCHEMA IF EXISTS q4_3 CASCADE;
CREATE SCHEMA q4_3;
SET search_path TO q4_3;
CREATE EXTENSION IF NOT EXISTS dblink WITH SCHEMA public;

CREATE TABLE account (
    acc_no  INT PRIMARY KEY,
    holder  VARCHAR(40) NOT NULL,
    balance NUMERIC(10,2) NOT NULL CHECK (balance >= 0)
);
INSERT INTO account VALUES (1,'Riya',1000), (2,'Arjun',500);

SELECT format('dbname=%s %s', current_database(), :'conn') AS dsn \gset
SELECT public.dblink_connect('t1', :'dsn');
SELECT public.dblink_connect('t2', :'dsn');

\echo '=== A. LOST UPDATE: T1 withdraws 100, T2 withdraws 200. Correct balance = 700 ==='
SELECT public.dblink_exec('t1','BEGIN');
SELECT public.dblink_exec('t2','BEGIN');
SELECT bal AS t1_reads FROM public.dblink('t1','SELECT balance FROM q4_3.account WHERE acc_no=1') AS r(bal NUMERIC) \gset
SELECT bal AS t2_reads FROM public.dblink('t2','SELECT balance FROM q4_3.account WHERE acc_no=1') AS r(bal NUMERIC) \gset
\echo 'T1 read' :t1_reads ', T2 read' :t2_reads
SELECT public.dblink_exec('t1', format('UPDATE q4_3.account SET balance=%s WHERE acc_no=1', :t1_reads - 100));
SELECT public.dblink_exec('t1','COMMIT');
SELECT public.dblink_exec('t2', format('UPDATE q4_3.account SET balance=%s WHERE acc_no=1', :t2_reads - 200));
SELECT public.dblink_exec('t2','COMMIT');
\echo 'Result (T1 update is lost):'
SELECT * FROM account WHERE acc_no = 1;

\echo '=== B. CORRECTED: row lock with SELECT ... FOR UPDATE ==='
UPDATE account SET balance = 1000 WHERE acc_no = 1;
SELECT public.dblink_exec('t1','BEGIN');
SELECT public.dblink_exec('t2','BEGIN');
SELECT bal AS t1_reads FROM public.dblink('t1','SELECT balance FROM q4_3.account WHERE acc_no=1 FOR UPDATE') AS r(bal NUMERIC) \gset
SELECT public.dblink_send_query('t2','SELECT balance FROM q4_3.account WHERE acc_no=1 FOR UPDATE');
SELECT pg_sleep(1);
\echo 'Is T2 still waiting for the lock? (1 = yes)'
SELECT public.dblink_is_busy('t2');
SELECT public.dblink_exec('t1', format('UPDATE q4_3.account SET balance=%s WHERE acc_no=1', :t1_reads - 100));
SELECT public.dblink_exec('t1','COMMIT');
SELECT bal AS t2_reads FROM public.dblink_get_result('t2') AS r(bal NUMERIC) \gset
SELECT * FROM public.dblink_get_result('t2') AS r(bal NUMERIC);   -- clear the async result
\echo 'T2 now reads' :t2_reads
SELECT public.dblink_exec('t2', format('UPDATE q4_3.account SET balance=%s WHERE acc_no=1', :t2_reads - 200));
SELECT public.dblink_exec('t2','COMMIT');
\echo 'Result (both withdrawals applied):'
SELECT * FROM account WHERE acc_no = 1;

SELECT public.dblink_disconnect('t1');
SELECT public.dblink_disconnect('t2');

\echo '=== C. COMMIT: transfer 100 from account 1 to account 2 ==='
BEGIN;
UPDATE account SET balance = balance - 100 WHERE acc_no = 1;
UPDATE account SET balance = balance + 100 WHERE acc_no = 2;
COMMIT;
SELECT * FROM account ORDER BY acc_no;

\echo '=== D. ROLLBACK: a transfer is cancelled ==='
BEGIN;
UPDATE account SET balance = balance + 5000 WHERE acc_no = 2;
\echo '--- EXPECTED ERROR: insufficient balance ---'
UPDATE account SET balance = balance - 5000 WHERE acc_no = 1;
ROLLBACK;
SELECT * FROM account ORDER BY acc_no;
