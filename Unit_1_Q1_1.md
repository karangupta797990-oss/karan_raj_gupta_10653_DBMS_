# 1.1 University Database Blueprint

## Database users

| User | Responsibilities | Data required |
|---|---|---|
| Database administrator | Schema design, accounts and permissions, backup, recovery, tuning | Metadata, logs, user roles |
| Faculty | View class lists, record attendance and internal marks | Courses taught, enrolled students |
| Student | Register for courses, view own results | Own profile, enrollments, grades |
| Examination cell | Conduct examinations, publish and correct grades | Enrollments, grades, semester |

## Three-schema architecture

```mermaid
flowchart TB
  subgraph External["External level (views)"]
    V1[Student view<br/>v_student_result]
    V2[Faculty view<br/>v_faculty_classlist]
    V3[Exam cell view<br/>v_exam_cell]
    V4[DBA: full access]
  end
  C["Conceptual level<br/>Department, Student, Course, Enrollment and constraints"]
  I["Internal level<br/>Data files, pages, B-tree indexes, WAL"]
  V1 --> C
  V2 --> C
  V3 --> C
  V4 --> C
  C --> I
  I --> D[(Disk)]
```

## Logical schema

- Department(**dept_id**, dept_name, building)
- Student(**student_id**, name, email, dob, dept_id → Department)
- Course(**course_id**, title, credits, dept_id → Department)
- Enrollment(**student_id** → Student, **course_id** → Course, **semester**, grade)

## Data independence

**Logical data independence** is the ability to change the conceptual schema without changing external views or applications. Example: adding `phone` to Student leaves `v_student_result` unchanged. Likewise, if Student were split into two tables, the view could be redefined and applications would keep using the same view name.

**Physical data independence** is the ability to change storage without changing the conceptual schema. Example: adding an index on `enrollment(course_id)` or moving a table to a faster disk (tablespace) changes performance only. Queries and results stay the same.

The script `Unit_1_Q1_1.sql` demonstrates both.
