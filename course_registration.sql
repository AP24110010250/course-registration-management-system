-- ============================================================
--   COURSE REGISTRATION MANAGEMENT SYSTEM
--   Database: MySQL / PostgreSQL Compatible
--   Author  : DBMS Mini Project
-- ============================================================


-- ============================================================
-- SECTION 1 : DATABASE SETUP
-- ============================================================

CREATE DATABASE IF NOT EXISTS CourseRegistrationDB;
USE CourseRegistrationDB;


-- ============================================================
-- SECTION 2 : TABLE DEFINITIONS
-- ============================================================

-- ------------------------------------------------------------
-- Table: Students
-- Stores basic student information.
-- student_id  : Auto-incremented primary key
-- email       : Must be unique across all students
-- ------------------------------------------------------------
CREATE TABLE Students (
    student_id   INT           AUTO_INCREMENT PRIMARY KEY,
    full_name    VARCHAR(100)  NOT NULL,
    email        VARCHAR(100)  NOT NULL UNIQUE,
    department   VARCHAR(50)   NOT NULL,
    year_of_study INT          NOT NULL CHECK (year_of_study BETWEEN 1 AND 4),
    created_at   TIMESTAMP     DEFAULT CURRENT_TIMESTAMP
);

-- ------------------------------------------------------------
-- Table: Courses
-- Stores course catalogue information.
-- course_code : Business key (e.g., 'CS101') – must be unique
-- max_capacity: Maximum seats available
-- credits     : Credit hours for the course
-- ------------------------------------------------------------
CREATE TABLE Courses (
    course_id    INT           AUTO_INCREMENT PRIMARY KEY,
    course_code  VARCHAR(10)   NOT NULL UNIQUE,
    course_name  VARCHAR(150)  NOT NULL,
    instructor   VARCHAR(100)  NOT NULL,
    credits      INT           NOT NULL CHECK (credits BETWEEN 1 AND 6),
    max_capacity INT           NOT NULL DEFAULT 60,
    created_at   TIMESTAMP     DEFAULT CURRENT_TIMESTAMP
);

-- ------------------------------------------------------------
-- Table: Registrations  (Junction / Bridge table)
-- Links Students ↔ Courses with a many-to-many relationship.
-- UNIQUE(student_id, course_id) prevents duplicate enrollments.
-- status: 'enrolled' | 'dropped'
-- ------------------------------------------------------------
CREATE TABLE Registrations (
    registration_id INT          AUTO_INCREMENT PRIMARY KEY,
    student_id      INT          NOT NULL,
    course_id       INT          NOT NULL,
    status          VARCHAR(10)  NOT NULL DEFAULT 'enrolled'
                                 CHECK (status IN ('enrolled', 'dropped')),
    registered_at   TIMESTAMP    DEFAULT CURRENT_TIMESTAMP,

    -- Foreign keys
    CONSTRAINT fk_student FOREIGN KEY (student_id)
        REFERENCES Students(student_id) ON DELETE CASCADE,
    CONSTRAINT fk_course  FOREIGN KEY (course_id)
        REFERENCES Courses(course_id)  ON DELETE CASCADE,

    -- Prevent a student from registering the same course twice
    CONSTRAINT uq_student_course UNIQUE (student_id, course_id)
);


-- ============================================================
-- SECTION 3 : SAMPLE DATA
-- ============================================================

-- --- Students ---
INSERT INTO Students (full_name, email, department, year_of_study) VALUES
('Arjun Sharma',    'arjun.sharma@college.edu',    'Computer Science', 2),
('Priya Reddy',     'priya.reddy@college.edu',     'Electronics',      3),
('Ravi Kumar',      'ravi.kumar@college.edu',      'Mechanical',       1),
('Sneha Patel',     'sneha.patel@college.edu',     'Computer Science', 4),
('Mohammed Ali',    'mohammed.ali@college.edu',    'Civil',            2),
('Divya Nair',      'divya.nair@college.edu',      'Computer Science', 3);

-- --- Courses ---
INSERT INTO Courses (course_code, course_name, instructor, credits, max_capacity) VALUES
('CS101', 'Introduction to Programming',   'Dr. Ramesh',   4, 60),
('CS201', 'Data Structures & Algorithms',  'Dr. Lakshmi',  4, 50),
('CS301', 'Database Management Systems',   'Dr. Venkat',   3, 55),
('EC101', 'Basic Electronics',             'Dr. Suresh',   4, 60),
('MA101', 'Engineering Mathematics I',     'Dr. Padma',    4, 80),
('CS401', 'Machine Learning',              'Dr. Anitha',   3, 40);

-- --- Registrations ---
INSERT INTO Registrations (student_id, course_id, status) VALUES
(1, 1, 'enrolled'),   -- Arjun  → Intro to Programming
(1, 2, 'enrolled'),   -- Arjun  → Data Structures
(1, 5, 'enrolled'),   -- Arjun  → Engineering Maths
(2, 4, 'enrolled'),   -- Priya  → Basic Electronics
(2, 5, 'enrolled'),   -- Priya  → Engineering Maths
(3, 5, 'enrolled'),   -- Ravi   → Engineering Maths
(4, 2, 'enrolled'),   -- Sneha  → Data Structures
(4, 3, 'enrolled'),   -- Sneha  → DBMS
(4, 6, 'enrolled'),   -- Sneha  → Machine Learning
(5, 5, 'enrolled'),   -- Mohammed → Engineering Maths
(6, 1, 'enrolled'),   -- Divya  → Intro to Programming
(6, 3, 'enrolled'),   -- Divya  → DBMS
(6, 6, 'enrolled');   -- Divya  → Machine Learning


-- ============================================================
-- SECTION 4 : MENU-DRIVEN QUERIES
-- ============================================================

-- ┌─────────────────────────────────────────────────────────┐
-- │  OPTION 1 – Display All Courses                         │
-- │  Shows every course with current enrollment count       │
-- └─────────────────────────────────────────────────────────┘
SELECT
    c.course_code,
    c.course_name,
    c.instructor,
    c.credits,
    c.max_capacity,
    COUNT(CASE WHEN r.status = 'enrolled' THEN 1 END) AS enrolled_count,
    c.max_capacity -
        COUNT(CASE WHEN r.status = 'enrolled' THEN 1 END) AS seats_available
FROM Courses c
LEFT JOIN Registrations r ON c.course_id = r.course_id
GROUP BY c.course_id, c.course_code, c.course_name,
         c.instructor, c.credits, c.max_capacity
ORDER BY c.course_code;


-- ┌─────────────────────────────────────────────────────────┐
-- │  OPTION 2 – Register a Student for a Course             │
-- │  Replace :sid and :cid with actual IDs                  │
-- └─────────────────────────────────────────────────────────┘

-- Step 2a: Check if seats are available before inserting
SELECT
    c.course_name,
    c.max_capacity,
    COUNT(CASE WHEN r.status = 'enrolled' THEN 1 END) AS current_enrolled,
    c.max_capacity -
        COUNT(CASE WHEN r.status = 'enrolled' THEN 1 END) AS seats_left
FROM Courses c
LEFT JOIN Registrations r ON c.course_id = r.course_id
WHERE c.course_id = 2   -- <-- replace with desired course_id
GROUP BY c.course_id, c.course_name, c.max_capacity;

-- Step 2b: Register (will ERROR on duplicate due to UNIQUE constraint)
INSERT INTO Registrations (student_id, course_id, status)
VALUES (3, 2, 'enrolled');   -- student_id=3, course_id=2

-- Demonstration: Register Ravi (student 3) for Data Structures (course 2)
-- Expected output: 1 row inserted


-- ┌─────────────────────────────────────────────────────────┐
-- │  OPTION 3 – Drop a Course (soft-delete via status)      │
-- └─────────────────────────────────────────────────────────┘
UPDATE Registrations
SET    status = 'dropped'
WHERE  student_id = 3          -- Ravi Kumar
  AND  course_id  = 2;         -- Data Structures

-- Verify the drop
SELECT s.full_name, c.course_name, r.status, r.registered_at
FROM   Registrations r
JOIN   Students s ON r.student_id = s.student_id
JOIN   Courses  c ON r.course_id  = c.course_id
WHERE  r.student_id = 3;


-- ┌─────────────────────────────────────────────────────────┐
-- │  OPTION 4 – Display All Students                        │
-- └─────────────────────────────────────────────────────────┘
SELECT
    s.student_id,
    s.full_name,
    s.email,
    s.department,
    s.year_of_study,
    COUNT(CASE WHEN r.status = 'enrolled' THEN 1 END) AS active_courses
FROM  Students s
LEFT JOIN Registrations r ON s.student_id = r.student_id
GROUP BY s.student_id, s.full_name, s.email,
         s.department, s.year_of_study
ORDER BY s.department, s.full_name;


-- ┌─────────────────────────────────────────────────────────┐
-- │  OPTION 5 – Add a New Student                           │
-- └─────────────────────────────────────────────────────────┘
INSERT INTO Students (full_name, email, department, year_of_study)
VALUES ('Keerthi Varma', 'keerthi.varma@college.edu', 'Computer Science', 1);

-- Verify insertion
SELECT * FROM Students WHERE email = 'keerthi.varma@college.edu';


-- ┌─────────────────────────────────────────────────────────┐
-- │  OPTION 6 – Add a New Course                            │
-- └─────────────────────────────────────────────────────────┘
INSERT INTO Courses (course_code, course_name, instructor, credits, max_capacity)
VALUES ('CS501', 'Cloud Computing', 'Dr. Prakash', 3, 45);

-- Verify insertion
SELECT * FROM Courses WHERE course_code = 'CS501';


-- ============================================================
-- SECTION 5 : ADVANCED / ANALYTICAL QUERIES
-- ============================================================

-- A) View all enrollments with full student and course details (JOIN)
SELECT
    r.registration_id,
    s.full_name       AS student_name,
    s.department,
    c.course_code,
    c.course_name,
    c.instructor,
    r.status,
    r.registered_at
FROM  Registrations r
JOIN  Students s ON r.student_id = s.student_id
JOIN  Courses  c ON r.course_id  = c.course_id
ORDER BY s.full_name, c.course_code;


-- B) Number of enrolled students per course (GROUP BY + COUNT)
SELECT
    c.course_code,
    c.course_name,
    COUNT(CASE WHEN r.status = 'enrolled' THEN 1 END) AS total_enrolled
FROM  Courses c
LEFT JOIN Registrations r ON c.course_id = r.course_id
GROUP BY c.course_id, c.course_code, c.course_name
ORDER BY total_enrolled DESC;


-- C) Students enrolled in more than 2 courses (HAVING)
SELECT
    s.full_name,
    s.department,
    COUNT(*) AS course_count
FROM  Students s
JOIN  Registrations r ON s.student_id = r.student_id
WHERE r.status = 'enrolled'
GROUP BY s.student_id, s.full_name, s.department
HAVING COUNT(*) > 2
ORDER BY course_count DESC;


-- D) Courses that are over 70% full
SELECT
    c.course_code,
    c.course_name,
    c.max_capacity,
    COUNT(CASE WHEN r.status = 'enrolled' THEN 1 END)  AS enrolled,
    ROUND(
        COUNT(CASE WHEN r.status = 'enrolled' THEN 1 END)
        * 100.0 / c.max_capacity, 1
    )                                                   AS fill_pct
FROM  Courses c
LEFT JOIN Registrations r ON c.course_id = r.course_id
GROUP BY c.course_id, c.course_code, c.course_name, c.max_capacity
HAVING fill_pct > 70
ORDER BY fill_pct DESC;


-- E) Students NOT registered in any course
SELECT s.student_id, s.full_name, s.email, s.department
FROM   Students s
LEFT JOIN Registrations r
       ON s.student_id = r.student_id AND r.status = 'enrolled'
WHERE  r.registration_id IS NULL;


-- ============================================================
-- SECTION 6 : STORED PROCEDURES
-- ============================================================

DELIMITER $$

-- Procedure: Register a student safely (checks capacity first)
CREATE PROCEDURE RegisterStudent(
    IN  p_student_id INT,
    IN  p_course_id  INT,
    OUT p_result     VARCHAR(100)
)
BEGIN
    DECLARE v_capacity   INT;
    DECLARE v_enrolled   INT;
    DECLARE v_already    INT;

    -- Check if already registered (any status)
    SELECT COUNT(*) INTO v_already
    FROM   Registrations
    WHERE  student_id = p_student_id
      AND  course_id  = p_course_id;

    IF v_already > 0 THEN
        -- Re-activate if previously dropped
        UPDATE Registrations
        SET    status = 'enrolled'
        WHERE  student_id = p_student_id
          AND  course_id  = p_course_id;
        SET p_result = 'Re-enrolled successfully.';
    ELSE
        -- Check seat availability
        SELECT max_capacity INTO v_capacity
        FROM   Courses WHERE course_id = p_course_id;

        SELECT COUNT(*) INTO v_enrolled
        FROM   Registrations
        WHERE  course_id = p_course_id AND status = 'enrolled';

        IF v_enrolled >= v_capacity THEN
            SET p_result = 'ERROR: Course is full. No seats available.';
        ELSE
            INSERT INTO Registrations (student_id, course_id, status)
            VALUES (p_student_id, p_course_id, 'enrolled');
            SET p_result = 'Enrolled successfully.';
        END IF;
    END IF;
END$$

-- Procedure: Drop a student from a course
CREATE PROCEDURE DropCourse(
    IN  p_student_id INT,
    IN  p_course_id  INT,
    OUT p_result     VARCHAR(100)
)
BEGIN
    DECLARE v_rows INT;

    UPDATE Registrations
    SET    status = 'dropped'
    WHERE  student_id = p_student_id
      AND  course_id  = p_course_id
      AND  status     = 'enrolled';

    SET v_rows = ROW_COUNT();

    IF v_rows > 0 THEN
        SET p_result = 'Course dropped successfully.';
    ELSE
        SET p_result = 'ERROR: No active enrollment found.';
    END IF;
END$$

DELIMITER ;

-- How to call the procedures:
CALL RegisterStudent(3, 2, @msg);  SELECT @msg;   -- Ravi → Data Structures
CALL DropCourse(1, 5, @msg);       SELECT @msg;   -- Arjun drops Eng. Maths


-- ============================================================
-- SECTION 7 : TRIGGERS
-- ============================================================

DELIMITER $$

-- Trigger: Prevent registration when course is already at capacity
CREATE TRIGGER trg_check_capacity
BEFORE INSERT ON Registrations
FOR EACH ROW
BEGIN
    DECLARE v_capacity INT;
    DECLARE v_enrolled INT;

    SELECT max_capacity INTO v_capacity
    FROM   Courses WHERE course_id = NEW.course_id;

    SELECT COUNT(*) INTO v_enrolled
    FROM   Registrations
    WHERE  course_id = NEW.course_id AND status = 'enrolled';

    IF v_enrolled >= v_capacity THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Registration failed: Course has reached maximum capacity.';
    END IF;
END$$

DELIMITER ;


-- ============================================================
-- SECTION 8 : USEFUL VIEWS
-- ============================================================

-- View: Course enrollment summary (re-usable)
CREATE OR REPLACE VIEW vw_course_summary AS
SELECT
    c.course_id,
    c.course_code,
    c.course_name,
    c.instructor,
    c.credits,
    c.max_capacity,
    COUNT(CASE WHEN r.status = 'enrolled' THEN 1 END) AS enrolled_count,
    c.max_capacity -
        COUNT(CASE WHEN r.status = 'enrolled' THEN 1 END) AS seats_left
FROM  Courses c
LEFT JOIN Registrations r ON c.course_id = r.course_id
GROUP BY c.course_id, c.course_code, c.course_name,
         c.instructor, c.credits, c.max_capacity;

-- View: Student transcript
CREATE OR REPLACE VIEW vw_student_transcript AS
SELECT
    s.student_id,
    s.full_name,
    s.department,
    c.course_code,
    c.course_name,
    c.credits,
    r.status,
    r.registered_at
FROM  Registrations r
JOIN  Students s ON r.student_id = s.student_id
JOIN  Courses  c ON r.course_id  = c.course_id;

-- Usage:
SELECT * FROM vw_course_summary;
SELECT * FROM vw_student_transcript WHERE full_name = 'Sneha Patel';


-- ============================================================
-- END OF SCRIPT
-- ============================================================
