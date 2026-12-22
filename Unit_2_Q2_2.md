# 2.2 Relational Model, Keys and Integrity Constraints

| Relation | Candidate keys | Primary key | Foreign keys |
|---|---|---|---|
| Student | {student_id}, {email} | student_id | none |
| Subject | {subject_id}, {subject_code} | subject_id | none |
| Exam | {exam_id}, {subject_id, exam_date} | exam_id | subject_id |
| Question | {question_id}, {exam_id, question_no} | question_id | exam_id |
| Student_Response | {student_id, question_id} | (student_id, question_id) | student_id, question_id |

A **super key** is any attribute set that identifies a row, such as {student_id, name}. A **candidate key** is a minimal super key.

## Integrity constraints

- **Domain:** data types and CHECK rules (options A–D, positive marks, duration 15–180 minutes).
- **Entity:** primary key values are unique and never NULL.
- **Referential:** every foreign key value must exist in the referenced table.

## Rejected operations

| Case | Operation | Why it is rejected |
|---|---|---|
| 1 | Insert a student with NULL id | A primary key cannot be NULL |
| 2 | Insert a duplicate email | email is a candidate key (UNIQUE) |
| 3 | Set selected_option to 'E' | Outside the allowed domain |
| 4 | Response from student 99 | No such student exists |
| 5 | Delete a student with responses | It would leave orphan rows |

The actual PostgreSQL error messages are in `outputs/Unit_2_Q2_2.txt`.
