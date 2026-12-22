# 2.1 ER Model for a Campus Placement System

## ER diagram (crow's foot notation)

```mermaid
erDiagram
    DEPARTMENT ||--o{ STUDENT : has
    COMPANY ||--o{ JOB : offers
    STUDENT ||--o{ APPLICATION : submits
    JOB ||--o{ APPLICATION : receives
    APPLICATION ||--o{ INTERVIEW : schedules

    DEPARTMENT {
        int dept_id PK
        string dept_name UK
    }
    STUDENT {
        int student_id PK
        string name "composite: first_name, last_name"
        date dob
        int age "derived from dob"
        string skills "multivalued"
        decimal cgpa
    }
    COMPANY {
        int company_id PK
        string name UK
        string city
    }
    JOB {
        int job_id PK
        string title
        decimal package_lpa
        decimal min_cgpa
    }
    APPLICATION {
        int application_id PK
        date applied_on
        string status
    }
    INTERVIEW {
        int round_no "partial key"
        date interview_date
        string mode
        string result
    }
```

## Cardinality and participation

| Relationship | Cardinality | Participation |
|---|---|---|
| Department – Student | 1 : N | Student total, Department partial |
| Company – Job | 1 : N | Job total, Company partial |
| Student – Application | 1 : N | Application total, Student partial |
| Job – Application | 1 : N | Application total, Job partial |
| Application – Interview | 1 : N (identifying) | Interview total, Application partial |

The many-to-many relationship between Student and Job is resolved by the associative entity **Application**.

## Relational tables

- department(**dept_id**, dept_name)
- student(**student_id**, first_name, last_name, dob, cgpa, *dept_id*)
- student_skill(***student_id***, **skill**)
- company(**company_id**, name, city)
- job(**job_id**, *company_id*, title, package_lpa, min_cgpa)
- application(**application_id**, *student_id*, *job_id*, applied_on, status)
- interview(***application_id***, **round_no**, interview_date, mode, result)

Bold = primary key, italic = foreign key. Age is derived in queries and is not stored.
