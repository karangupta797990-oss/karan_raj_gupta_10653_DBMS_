# 1.2 Relational Database Design for a Clinic

## Entities and relationships

```mermaid
erDiagram
    PATIENT ||--o{ APPOINTMENT : books
    DOCTOR  ||--o{ APPOINTMENT : attends
    APPOINTMENT ||--o{ PRESCRIPTION : produces
    APPOINTMENT ||--o| BILL : generates
```

## Data dictionary

| Table | Attribute | Type | Constraint | Meaning |
|---|---|---|---|---|
| patient | patient_id | SERIAL | PK | Patient number |
| patient | name | VARCHAR(60) | NOT NULL | Full name |
| patient | dob | DATE | NOT NULL | Date of birth |
| patient | gender | CHAR(1) | CHECK M/F/O | Gender |
| patient | phone | VARCHAR(15) | NOT NULL, UNIQUE | Contact number |
| doctor | doctor_id | SERIAL | PK | Doctor number |
| doctor | name | VARCHAR(60) | NOT NULL | Full name |
| doctor | speciality | VARCHAR(40) | NOT NULL | Area of practice |
| doctor | fee | NUMERIC(8,2) | NOT NULL, >= 0 | Consultation fee |
| appointment | appt_id | SERIAL | PK | Appointment number |
| appointment | patient_id | INT | NOT NULL, FK | Patient |
| appointment | doctor_id | INT | NOT NULL, FK, UNIQUE with appt_time | Doctor |
| appointment | appt_time | TIMESTAMP | NOT NULL | Date and time |
| appointment | status | VARCHAR(10) | BOOKED/COMPLETED/CANCELLED | State |
| prescription | prescription_id | SERIAL | PK | Line number |
| prescription | appt_id | INT | NOT NULL, FK | Source appointment |
| prescription | medicine | VARCHAR(60) | NOT NULL | Medicine name |
| prescription | dosage | VARCHAR(40) | NOT NULL | Dose pattern |
| prescription | days | INT | > 0 | Duration |
| bill | bill_id | SERIAL | PK | Bill number |
| bill | appt_id | INT | NOT NULL, UNIQUE, FK | One bill per appointment |
| bill | amount | NUMERIC(10,2) | NOT NULL, >= 0 | Amount |
| bill | paid | BOOLEAN | DEFAULT FALSE | Payment status |
| bill | bill_date | DATE | NOT NULL | Billing date |

## Schema and instance

The **schema** is the structure (tables, columns, types, constraints) and changes rarely. The **instance** is the set of rows at a particular moment and changes with every insert, update or delete. The script prints both.

## Why a DBMS instead of independent files

| Concern | Independent files | DBMS |
|---|---|---|
| Redundancy | Patient details repeated in appointment and billing files | Stored once and referenced by key |
| Consistency | One copy may be updated and another missed | Constraints and foreign keys keep data valid |
| Concurrent access | Two receptionists can overwrite each other or double book | Transactions, locks and UNIQUE constraints prevent it |
| Recovery | A crash can leave a half-written file | Write-ahead log restores committed transactions |
