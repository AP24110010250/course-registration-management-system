# 🎓 Course Registration Management System (RDBMS & SQL)

[![Database](https://img.shields.io/badge/Database-MySQL%20%7C%20PostgreSQL-blue.svg)](https://www.mysql.com/)
[![Schema](https://img.shields.io/badge/Schema-3NF%20Normalized-brightgreen.svg)](#)
[![Integrity](https://img.shields.io/badge/Integrity-Triggers%20%26%20Constraints-orange.svg)](#)
[![License](https://img.shields.io/badge/License-MIT-green.svg)](#)

A comprehensive, production-ready relational database management system (RDBMS) for academic course registration and student enrollment management. Built with **Third Normal Form (3NF) relational design**, transactional stored procedures, automated capacity-guard triggers, analytical reporting views, and constraint enforcement.

---

## 📌 Features & Architecture

- **3NF Normalized Relational Design** — Eliminates data redundancy and insertion/deletion anomalies across students, faculty course catalogs, and registration records.
- **Automated Seat Capacity Enforcement** — Enforces maximum class size limits through active database triggers and defensive stored procedures.
- **ACID Transaction Management** — Safe enrollment workflows with rollback guards and atomic state updates.
- **Many-to-Many Junction Bridge** — Associative `Registrations` table with foreign key cascade rules and compound unique constraints (`student_id`, `course_id`) to prevent duplicate course enrollments.
- **Soft-Delete Course Dropping** — Preserves enrollment audit history and timestamps while updating enrollment status (`enrolled` / `dropped`).
- **Reusable Business Views** — Instant access to course summary statistics (`vw_course_summary`) and detailed student academic transcripts (`vw_student_transcript`).
- **Advanced Aggregation & Analytical Queries** — Grouping, conditional aggregations, capacity fill percentages, and unassigned student discovery.

---

## 🗄️ Database Schema & Entity Relationships

```
┌───────────────────────┐             ┌─────────────────────────────┐
│       STUDENTS        │             │           COURSES           │
├───────────────────────┤             ├─────────────────────────────┤
│ PK  student_id (INT)  │ 1         ∞ │ PK  course_id (INT)        │
│     full_name (VARCHAR│─────────┐   │     course_code (VARCHAR)UQ │
│     email (VARCHAR) UQ│         │   │     course_name (VARCHAR)   │
│     department (VARCH)│         │   │     instructor (VARCHAR)    │
│     year_of_study(INT)│         │   │     credits (INT, 1-6)      │
│     created_at (TS)   │         │   │     max_capacity (INT)      │
└───────────────────────┘         │   │     created_at (TS)         │
                                  │   └─────────────────────────────┘
                                  │                 │ 1
                                  │                 │
                                  ▼                 ▼ ∞
                        ┌─────────────────────────────────────────┐
                        │              REGISTRATIONS              │
                        ├─────────────────────────────────────────┤
                        │ PK  registration_id (INT)              │
                        │ FK  student_id (INT)                   │
                        │ FK  course_id (INT)                    │
                        │     status ('enrolled' | 'dropped')    │
                        │     registered_at (TIMESTAMP)          │
                        │                                         │
                        │ UQ  (student_id, course_id)            │
                        └─────────────────────────────────────────┘
```

---

## 🛠️ Stored Procedures & Triggers

### 1. `RegisterStudent(p_student_id, p_course_id, OUT p_result)`
- Checks if the student was previously enrolled and re-activates enrollment if dropped.
- Checks live seat capacity against the maximum course quota.
- Inserts new enrollment or returns descriptive error message if full.

### 2. `DropCourse(p_student_id, p_course_id, OUT p_result)`
- Safely marks the registration record as `'dropped'` without deleting historical enrollment audit trails.

### 3. Capacity Guard Trigger (`trg_check_capacity`)
- Fires `BEFORE INSERT` on the `Registrations` table.
- Raises SQLSTATE `'45000'` with custom error `'Registration failed: Course has reached maximum capacity.'` to prevent race conditions or manual bypass.

---

## 🚀 Quick Setup & Execution

### Prerequisites
- MySQL Server 8.0+ or MariaDB or PostgreSQL
- MySQL Workbench, DBeaver, or command-line client

### Running the Script

1. **Clone the repository**:
   ```bash
   git clone https://github.com/AP24110010250/course-registration-management-system.git
   cd course-registration-management-system
   ```

2. **Execute the SQL Script**:
   ```bash
   mysql -u root -p < course_registration.sql
   ```

3. **Or open and execute in MySQL Workbench / DBeaver**.

---

## 📊 Sample Analytical Queries

```sql
-- 1. View Courses that are over 70% Full
SELECT
    c.course_code,
    c.course_name,
    c.max_capacity,
    COUNT(CASE WHEN r.status = 'enrolled' THEN 1 END) AS enrolled,
    ROUND(COUNT(CASE WHEN r.status = 'enrolled' THEN 1 END) * 100.0 / c.max_capacity, 1) AS fill_pct
FROM Courses c
LEFT JOIN Registrations r ON c.course_id = r.course_id
GROUP BY c.course_id, c.course_code, c.course_name, c.max_capacity
HAVING fill_pct > 70
ORDER BY fill_pct DESC;

-- 2. Call Safe Registration Procedure
CALL RegisterStudent(3, 2, @msg);
SELECT @msg;

-- 3. Query Re-usable Summary View
SELECT * FROM vw_course_summary;
```

---

## 👤 Author

**Koushik Chava**
- GitHub: [@AP24110010250](https://github.com/AP24110010250)
- LinkedIn: [koushik-chava](https://www.linkedin.com/in/koushik-chava)
- Portfolio: [Technical Portfolio](https://github.com/AP24110010250)
