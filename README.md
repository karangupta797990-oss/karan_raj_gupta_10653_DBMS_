# DBMS Practical Assignment

- **Name:** Karan Raj Gupta
- **Roll Number (ERP ID):** RU-25-10653
- **Database:** PostgreSQL 16

## Questions attempted

| Unit | Questions | Topics |
|---|---|---|
| 1 | 1.1, 1.2 | University blueprint; Clinic database design |
| 2 | 2.1, 2.2 | Placement ER model; Keys and integrity constraints |
| 3 | 3.1, 3.2 | DDL, DML and constraints; Retail analytics |
| 4 | 4.2, 4.3 | Normalization; Transactions and concurrency |
| 5 | 5.1, 5.2 | PL/pgSQL payroll; Triggers, audit and roles |

## Structure

Each `Unit_N/` folder has two `.sql` scripts, written answers and diagrams in `.md` files where the question needs them, and execution evidence in `outputs/`.

## How to run

Create the database once:

```bash
createdb -U postgres dbms_practical
```

Run one practical:

```bash
psql -U postgres -d dbms_practical -f Unit_1/Unit_1_Q1_1.sql
```

Run all and regenerate the outputs (Linux, macOS or Git Bash):

```bash
PGUSER=postgres bash run_all.sh
```

## Notes

- Use `psql`. Some scripts use `psql` commands such as `\echo`, `\gset` and `\if`, so they will not run in the pgAdmin Query Tool.
- Each script creates its own schema (for example `q3_1`) and can be run again safely.
- `ERROR` messages after an `EXPECTED ERROR` label are intentional. They show constraints and permissions rejecting invalid operations.
- Q4.3 needs the `dblink` extension (included with standard PostgreSQL) and Q5.2 creates roles, so run these as a superuser. If a password is required for Q4.3, see the comment at the top of that script.
