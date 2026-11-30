CREATE DATABASE college_result_management;
USE college_result_management;

-- table
CREATE TABLE departments (
    dept_id INT PRIMARY KEY AUTO_INCREMENT,
    dept_name VARCHAR(100) NOT NULL
);
INSERT INTO departments (dept_id, dept_name) VALUES
(1,'Computer Science Engineering'),
(2,'Information Technology'),
(3,'Electronics and Communication'),
(4,'Mechanical Engineering'),
(5,'Civil Engineering');

CREATE TABLE students (
    student_id INT PRIMARY KEY AUTO_INCREMENT,
    roll_no VARCHAR(20) UNIQUE,
    student_name VARCHAR(100),
    dept_id INT,
    year INT,
    section VARCHAR(10),
    admission_date DATE,
    FOREIGN KEY(dept_id)
        REFERENCES departments(dept_id)
);
INSERT INTO students
(student_id, roll_no, student_name, dept_id, year, section, admission_date)
VALUES
(1,'CSE001','Rahul Kumar',1,2,'A','2024-06-01'),
(2,'CSE002','Priya Sharma',1,2,'A','2024-06-01'),
(3,'IT001','Arjun Reddy',2,3,'B','2023-06-01'),
(4,'ECE001','Sneha Patel',3,1,'A','2025-06-01'),
(5,'MECH001','Vikram Singh',4,4,'C','2022-06-01');

CREATE TABLE faculty (
    faculty_id INT PRIMARY KEY AUTO_INCREMENT,
    faculty_name VARCHAR(100),
    dept_id INT,
    FOREIGN KEY(dept_id)
        REFERENCES departments(dept_id)
);
INSERT INTO faculty (faculty_id, faculty_name, dept_id) VALUES
(1,'Dr. Ramesh',1),
(2,'Dr. Kavitha',2),
(3,'Dr. Joseph',3),
(4,'Dr. Suresh',4),
(5,'Dr. Lakshmi',5);
select*from faculty;

CREATE TABLE courses (
    course_id INT PRIMARY KEY AUTO_INCREMENT,
    course_name VARCHAR(100),
    dept_id INT,
    duration_years INT,
    FOREIGN KEY(dept_id)
        REFERENCES departments(dept_id)
);
INSERT INTO courses (course_id, course_name, dept_id, duration_years) VALUES
(1,'B.Tech CSE',1,4),
(2,'B.Tech IT',2,4),
(3,'B.Tech ECE',3,4),
(4,'B.Tech MECH',4,4),
(5,'B.Tech CIVIL',5,4);
select*from courses;

CREATE TABLE semesters (
    semester_id INT PRIMARY KEY AUTO_INCREMENT,
    semester_no INT,
    academic_year VARCHAR(20)
);
INSERT INTO semesters (semester_id, semester_no, academic_year) VALUES
(1,1,'2025-2026'),
(2,2,'2025-2026'),
(3,3,'2026-2027'),
(4,4,'2026-2027'),
(5,5,'2027-2028');
select*from semesters;

CREATE TABLE subjects (
    subject_id INT PRIMARY KEY AUTO_INCREMENT,
    subject_name VARCHAR(100),
    course_id INT,
    semester_id INT,
    credits INT,
    FOREIGN KEY(course_id)
        REFERENCES courses(course_id),
    FOREIGN KEY(semester_id)
        REFERENCES semesters(semester_id)
);
INSERT INTO subjects
(subject_id,subject_name,course_id,semester_id,credits)
VALUES
(1,'Database Management Systems',1,3,4),
(2,'Operating Systems',1,3,4),
(3,'Computer Networks',2,5,4),
(4,'Digital Electronics',3,1,3),
(5,'Thermodynamics',4,5,4);
select*from subjects;

CREATE TABLE exams (
    exam_id INT PRIMARY KEY AUTO_INCREMENT,
    exam_name VARCHAR(50),
    semester_id INT,
    exam_date DATE,
    FOREIGN KEY(semester_id)
        REFERENCES semesters(semester_id)
);
INSERT INTO exams
(exam_id,exam_name,semester_id,exam_date)
VALUES
(1,'Mid-1',3,'2026-08-15'),
(2,'Mid-2',3,'2026-09-25'),
(3,'Semester End Exam',3,'2026-11-20'),
(4,'Semester End Exam',1,'2026-11-22'),
(5,'Semester End Exam',5,'2026-11-25');
select*from  exams;

CREATE TABLE marks (
    mark_id INT PRIMARY KEY AUTO_INCREMENT,
    student_id INT,
    subject_id INT,
    exam_id INT,

    internal_marks DECIMAL(5,2),
    external_marks DECIMAL(5,2),

    total_marks DECIMAL(5,2),
    grade CHAR(2),

    FOREIGN KEY(student_id)
        REFERENCES students(student_id),

    FOREIGN KEY(subject_id)
        REFERENCES subjects(subject_id),

    FOREIGN KEY(exam_id)
        REFERENCES exams(exam_id)
);
INSERT INTO marks
(mark_id,student_id,subject_id,exam_id,
 internal_marks,external_marks,total_marks,grade)
VALUES
(1,1,1,3,27,58,85,'A'),
(2,2,1,3,29,64,93,'O'),
(3,3,3,5,22,48,70,'B'),
(4,4,4,4,18,37,55,'D'),
(5,5,5,5,12,22,34,'F');
select*from marks;

CREATE TABLE grade_scale (
    grade CHAR(2) PRIMARY KEY,
    min_mark INT,
    max_mark INT,
    grade_point DECIMAL(3,1)
);
INSERT INTO grade_scale
(grade,min_mark,max_mark,grade_point)
VALUES
('O',90,100,10),
('A',80,89,9),
('B',70,79,8),
('C',60,69,7),
('D',40,59,6);
select*from grade_scale;

SELECT * FROM departments;
SELECT * FROM students;
SELECT * FROM courses;
SELECT * FROM subjects;
SELECT * FROM semesters;
SELECT * FROM exams;
SELECT * FROM faculty;
SELECT * FROM grade_scale;
SELECT * FROM marks;

-- triggers
DELIMITER $$

CREATE TRIGGER trg_marks_validate
BEFORE INSERT ON marks
FOR EACH ROW
BEGIN

IF NEW.internal_marks < 0
OR NEW.internal_marks > 30
OR NEW.external_marks < 0
OR NEW.external_marks > 70
THEN
    SIGNAL SQLSTATE '45000'
    SET MESSAGE_TEXT = 'Invalid marks entered';
END IF;

END $$
DELIMITER ;

DELIMITER $$

CREATE TRIGGER trg_grade_calculation
BEFORE INSERT ON marks
FOR EACH ROW
BEGIN

SET NEW.total_marks =
NEW.internal_marks + NEW.external_marks;

SET NEW.grade =
fn_grade(NEW.total_marks);

END $$

DELIMITER ;

DELIMITER $$

CREATE TRIGGER trg_marks_audit
AFTER UPDATE ON marks
FOR EACH ROW
BEGIN

INSERT INTO marks_audit
(mark_id,old_marks,new_marks)
VALUES
(
OLD.mark_id,
OLD.total_marks,
NEW.total_marks
);

END $$

DELIMITER ;

CREATE TABLE attendance(
attendance_id INT AUTO_INCREMENT PRIMARY KEY,
student_id INT,
subject_id INT,
attendance_percentage DECIMAL(5,2)
);

DELIMITER $$

CREATE TRIGGER trg_exam_eligibility
BEFORE INSERT ON exam_entries
FOR EACH ROW
BEGIN

DECLARE v_attendance DECIMAL(5,2);

SELECT attendance_percentage
INTO v_attendance
FROM attendance
WHERE student_id = NEW.student_id
LIMIT 1;

IF v_attendance < 75 THEN

SIGNAL SQLSTATE '45000'
SET MESSAGE_TEXT='Attendance below 75%. Exam entry denied';

END IF;

END $$

DELIMITER ;
show tables;

CREATE TABLE exam_entries (
    entry_id INT AUTO_INCREMENT PRIMARY KEY,
    student_id INT,
    exam_id INT,
    status VARCHAR(20),

    FOREIGN KEY(student_id)
        REFERENCES students(student_id),

    FOREIGN KEY(exam_id)
        REFERENCES exams(exam_id)
);

DELIMITER $$

-- functions
CREATE FUNCTION fn_grade(
    p_marks INT
)
RETURNS CHAR(2)
DETERMINISTIC
BEGIN

    DECLARE v_grade CHAR(2);

    SELECT grade
    INTO v_grade
    FROM grade_scale
    WHERE p_marks BETWEEN min_mark AND max_mark
    LIMIT 1;

    RETURN v_grade;

END $$

DELIMITER ;
show triggers;

drop trigger if exists trg_revaluation_audit;
DELIMITER $$

CREATE TRIGGER trg_revaluation_audit
AFTER UPDATE ON marks
FOR EACH ROW
BEGIN

    IF OLD.total_marks <> NEW.total_marks THEN

        -- Store audit details
        INSERT INTO marks_audit
        (mark_id, old_marks, new_marks)
        VALUES
        (
            OLD.mark_id,
            OLD.total_marks,
            NEW.total_marks
        );

    END IF;

    -- Remove backlog if student passes
    IF NEW.total_marks >= 40 THEN

        DELETE FROM backlog_subjects
        WHERE student_id = NEW.student_id
        AND subject_id = NEW.subject_id;

    END IF;

END $$

DELIMITER ;

CREATE TABLE result_publish_status
(
id INT PRIMARY KEY,
published CHAR(1)
);

INSERT INTO result_publish_status
VALUES (1,'Y');
DELIMITER $$

CREATE TRIGGER trg_student_delete_block
BEFORE DELETE ON students
FOR EACH ROW
BEGIN

DECLARE v_status CHAR(1);

SELECT published
INTO v_status
FROM result_publish_status
WHERE id = 1;

IF v_status = 'Y' THEN

SIGNAL SQLSTATE '45000'
SET MESSAGE_TEXT =
'Cannot delete student after result publication';

END IF;

END $$

DELIMITER ;
show triggers;

SHOW FUNCTION STATUS
WHERE Db = 'college_result_management';

DELIMITER $$

CREATE FUNCTION fn_gpa(
    p_student_id INT,
    p_semester_id INT
)
RETURNS DECIMAL(4,2)
DETERMINISTIC

BEGIN

    DECLARE v_gpa DECIMAL(4,2);

    SELECT AVG(gs.grade_point)
    INTO v_gpa
    FROM marks m
    JOIN subjects s
        ON m.subject_id = s.subject_id
    JOIN grade_scale gs
        ON m.grade = gs.grade
    WHERE m.student_id = p_student_id
      AND s.semester_id = p_semester_id;

    RETURN IFNULL(v_gpa,0);

END $$

DELIMITER ;

-- vierw 1 v_student_transcript

CREATE VIEW v_student_transcript AS
SELECT
    s.student_id,
    s.roll_no,
    s.student_name,
    sub.subject_name,
    m.total_marks,
    m.grade
FROM students s
JOIN marks m
    ON s.student_id = m.student_id
JOIN subjects sub
    ON m.subject_id = sub.subject_id;
    
    SELECT * FROM v_student_transcript;
    
    -- view 2 v_subject_pass_percentage
    CREATE VIEW v_subject_pass_percentage AS
SELECT
    sub.subject_name,
    COUNT(*) AS total_students,
    SUM(CASE WHEN m.total_marks >= 40 THEN 1 ELSE 0 END) AS passed_students,
    ROUND(
        100 * SUM(CASE WHEN m.total_marks >= 40 THEN 1 ELSE 0 END)/COUNT(*),
        2
    ) AS pass_percentage
FROM marks m
JOIN subjects sub
ON m.subject_id = sub.subject_id
GROUP BY sub.subject_name;

SELECT * FROM v_subject_pass_percentage;

-- view 3 v_department_toppers

CREATE VIEW v_department_toppers AS
SELECT *
FROM
(
    SELECT
        d.dept_name,
        s.student_name,
        m.total_marks,
        RANK() OVER
        (
            PARTITION BY d.dept_id
            ORDER BY m.total_marks DESC
        ) rnk
    FROM students s
    JOIN departments d
        ON s.dept_id = d.dept_id
    JOIN marks m
        ON s.student_id = m.student_id
) x
WHERE rnk = 1;

SELECT * FROM v_department_toppers;

-- view 4 v_failed_students

CREATE VIEW v_failed_students AS
SELECT
    s.student_id,
    s.student_name,
    m.subject_id,
    m.total_marks,
    m.grade
FROM students s
JOIN marks m
ON s.student_id = m.student_id
WHERE m.total_marks < 40;

SELECT * FROM v_attendance_shortage;

-- view 5 v_attendance_shortage

CREATE VIEW v_attendance_shortage AS
SELECT *
FROM attendance
WHERE attendance_percentage < 75;
SELECT * FROM v_attendance_shortage;

-- view 6 v_backlog_students

CREATE VIEW v_backlog_students AS
SELECT
    s.student_id,
    s.student_name,
    m.subject_id,
    m.total_marks
FROM students s
JOIN marks m
ON s.student_id = m.student_id
WHERE m.grade = 'F';
SELECT * FROM v_backlog_students;

-- view 7 v_subject_toppers
CREATE VIEW v_subject_toppers AS
SELECT *
FROM
(
    SELECT
        subject_id,
        student_id,
        total_marks,
        RANK() OVER
        (
            PARTITION BY subject_id
            ORDER BY total_marks DESC
        ) rnk
    FROM marks
) x
WHERE rnk = 1;
SELECT * FROM v_subject_toppers;

-- view 8 

CREATE VIEW v_revaluation_status AS
SELECT *
FROM revaluations;

SHOW FULL TABLES
WHERE TABLE_TYPE = 'VIEW';

CREATE TABLE revaluations(
    revaluation_id INT PRIMARY KEY AUTO_INCREMENT,
    student_id INT,
    subject_id INT,
    old_marks DECIMAL(5,2),
    new_marks DECIMAL(5,2),
    status VARCHAR(20)
);

show tables;
CREATE VIEW v_revaluation_status AS
SELECT *
FROM revaluations;
-- index
CREATE INDEX idx_marks_student_subject
ON marks(student_id, subject_id);

CREATE INDEX idx_students_dept_year
ON students(dept_id, year);

CREATE UNIQUE INDEX idx_students_rollno
ON students(roll_no);
SHOW INDEX FROM students;

CREATE INDEX idx_attendance_student_subject
ON attendance(student_id, subject_id);

CREATE INDEX idx_marks_exam_subject
ON marks(exam_id, subject_id);

CREATE INDEX idx_revaluations_status
ON revaluations(status);

CREATE INDEX idx_students_dept_year_section
ON students(dept_id, year, section);

SHOW INDEX FROM students;
SHOW INDEX FROM marks;
SHOW INDEX FROM attendance;

-- stored procedures
DELIMITER $$

CREATE PROCEDURE sp_enter_marks(
    IN p_student_id INT,
    IN p_subject_id INT,
    IN p_exam_id INT,
    IN p_internal DECIMAL(5,2),
    IN p_external DECIMAL(5,2)
)
BEGIN

    INSERT INTO marks(
        student_id,
        subject_id,
        exam_id,
        internal_marks,
        external_marks
    )
    VALUES(
        p_student_id,
        p_subject_id,
        p_exam_id,
        p_internal,
        p_external
    );

END $$

DELIMITER ;
CALL sp_enter_marks(1,2,1,25,60);

DELIMITER $$

CREATE PROCEDURE sp_generate_semester_result(
    IN p_semester_id INT
)
BEGIN

    SELECT
        s.student_id,
        s.student_name,
        fn_gpa(s.student_id,p_semester_id) AS GPA
    FROM students s;

END $$

DELIMITER ;
CALL sp_generate_semester_result(3);

DELIMITER $$

CREATE PROCEDURE sp_publish_rank_list(
    IN p_dept_id INT
)
BEGIN

    SELECT
        s.student_id,
        s.student_name,
        d.dept_name,
        m.total_marks,

        RANK() OVER(
            ORDER BY m.total_marks DESC
        ) AS dept_rank

    FROM students s
    JOIN departments d
        ON s.dept_id=d.dept_id
    JOIN marks m
        ON s.student_id=m.student_id

    WHERE s.dept_id=p_dept_id;

END $$

DELIMITER ;
CALL sp_publish_rank_list(1);

DELIMITER $$

CREATE PROCEDURE sp_student_transcript(
    IN p_student_id INT
)
BEGIN

    SELECT *
    FROM v_student_transcript
    WHERE student_id=p_student_id;

END $$

DELIMITER ;
CALL sp_student_transcript(1);

DELIMITER $$

CREATE PROCEDURE sp_calculate_attendance(
    IN p_student_id INT
)
BEGIN

    SELECT
        student_id,
        AVG(attendance_percentage) AS attendance_percentage
    FROM attendance
    WHERE student_id=p_student_id
    GROUP BY student_id;

END $$

DELIMITER ;
CALL sp_calculate_attendance(1);

INSERT INTO attendance
(student_id, subject_id, attendance_percentage)
VALUES
(1,1,85.50),
(2,1,90.00),
(3,3,78.00),
(4,4,70.00),
(5,5,68.50);

DELIMITER $$

CREATE PROCEDURE sp_request_revaluation(
    IN p_student_id INT,
    IN p_subject_id INT
)
BEGIN

    SELECT
        student_id,
        subject_id,
        total_marks,
        grade,
        'REVALUATION REQUESTED' AS status
    FROM marks
    WHERE student_id=p_student_id
    AND subject_id=p_subject_id;

END $$

DELIMITER ;
CALL sp_request_revaluation(1,1);

DELIMITER $$

CREATE PROCEDURE sp_apply_grace_marks(
    IN p_subject_id INT,
    IN p_max_grace INT
)
BEGIN

    UPDATE marks
    SET total_marks =
        LEAST(total_marks + p_max_grace,100)
    WHERE subject_id=p_subject_id
    AND total_marks BETWEEN 35 AND 39;

END $$

DELIMITER ;
CALL sp_apply_grace_marks(5,5);

DELIMITER $$

CREATE PROCEDURE sp_class_result_summary(
    IN p_dept_id INT
)
BEGIN

    SELECT
        d.dept_name,

        COUNT(*) AS total_students,

        SUM(
            CASE
                WHEN m.total_marks >= 40
                THEN 1
                ELSE 0
            END
        ) AS passed_students,

        ROUND(
            100 *
            SUM(
                CASE
                    WHEN m.total_marks >= 40
                    THEN 1
                    ELSE 0
                END
            ) / COUNT(*),2
        ) AS pass_percentage,

        MAX(m.total_marks) AS topper_marks

    FROM students s
    JOIN departments d
        ON s.dept_id=d.dept_id
    JOIN marks m
        ON s.student_id=m.student_id

    WHERE d.dept_id=p_dept_id

    GROUP BY d.dept_name;

END $$

DELIMITER ;
CALL sp_class_result_summary(1);

-- CTE and window functions

-- 1. CTE + RANK() OVER(PARTITION BY dept)
WITH GPA_CTE AS
(
    SELECT
        s.student_id,
        s.student_name,
        s.dept_id,
        fn_gpa(s.student_id,3) AS GPA
    FROM students s
)

SELECT
    student_id,
    student_name,
    dept_id,
    GPA,

    RANK() OVER(
        PARTITION BY dept_id
        ORDER BY GPA DESC
    ) AS dept_rank

FROM GPA_CTE;

-- 2. NTILE(4) for Performance Quartiles
SELECT
    student_id,
    subject_id,
    total_marks,
    NTILE(4) OVER(
        PARTITION BY subject_id
        ORDER BY total_marks DESC
    ) AS quartile
FROM marks;

show tables;


-- 1. [Reporting] Calculate semester GPA per student and rank students within their department. (CTE, RANK PARTITION BY)
WITH GPA_CTE AS
(
    SELECT
        s.student_id,
        s.student_name,
        s.dept_id,
        fn_gpa(s.student_id, 3) AS GPA
    FROM students s
)

SELECT
    student_id,
    student_name,
    dept_id,
    GPA,
    RANK() OVER (
        PARTITION BY dept_id
        ORDER BY GPA DESC
    ) AS department_rank
FROM GPA_CTE;

-- Q2. [Reporting] Show subject-wise pass percentage and average marks, flagging subjects with pass percentage below 60. (aggregation, CASE)
SELECT
    s.subject_id,
    s.subject_name,

    COUNT(m.student_id) AS total_students,

    ROUND(AVG(m.total_marks),2) AS average_marks,

    ROUND(
        SUM(
            CASE
                WHEN m.total_marks >= 40 THEN 1
                ELSE 0
            END
        ) * 100.0 / COUNT(*),
        2
    ) AS pass_percentage,

    CASE
        WHEN ROUND(
            SUM(
                CASE
                    WHEN m.total_marks >= 40 THEN 1
                    ELSE 0
                END
            ) * 100.0 / COUNT(*),
            2
        ) < 60
        THEN 'Below 60% Pass Rate'

        ELSE 'Good Performance'
    END AS status

FROM subjects s
JOIN marks m
    ON s.subject_id = m.subject_id

GROUP BY
    s.subject_id,
    s.subject_name;


-- Q3. [Reporting] Find students whose GPA improved in three consecutive semesters. (LAG)
CREATE TABLE semester_results (
    student_id INT,
    semester_id INT,
    gpa DECIMAL(4,2),
    PRIMARY KEY(student_id, semester_id)
);
INSERT INTO semester_results VALUES
(1,1,6.50),
(1,2,7.20),
(1,3,8.10),

(2,1,7.00),
(2,2,8.00),
(2,3,9.00),

(3,1,6.00),
(3,2,5.80),
(3,3,6.20);

WITH GPA_HISTORY AS
(
    SELECT
        student_id,
        semester_id,
        gpa,

        LAG(gpa,1) OVER(
            PARTITION BY student_id
            ORDER BY semester_id
        ) AS prev_gpa_1,

        LAG(gpa,2) OVER(
            PARTITION BY student_id
            ORDER BY semester_id
        ) AS prev_gpa_2

    FROM semester_results
)

SELECT
    student_id,
    semester_id,
    prev_gpa_2,
    prev_gpa_1,
    gpa
FROM GPA_HISTORY
WHERE prev_gpa_2 IS NOT NULL
AND prev_gpa_2 < prev_gpa_1
AND prev_gpa_1 < gpa;

-- Q4. [Reporting] List students with attendance below 75 percent in any subject but marks above the class average. (joins, subquery)
SELECT
    s.student_id,
    s.student_name,
    a.subject_id,
    a.attendance_percentage,
    m.total_marks
FROM students s
JOIN attendance a
    ON s.student_id = a.student_id
JOIN marks m
    ON s.student_id = m.student_id
    AND a.subject_id = m.subject_id
WHERE a.attendance_percentage < 75
AND m.total_marks >
(
    SELECT AVG(total_marks)
    FROM marks
);

INSERT INTO attendance
(student_id, subject_id, attendance_percentage)
VALUES
(1,1,72.00),
(2,1,70.00),
(3,3,74.00);

-- Q5. [Reporting] Show the number of backlogs per student and departments where more than 20 percent of students have backlogs. (GROUP BY, HAVING)
SELECT
    s.student_id,
    s.student_name,
    COUNT(m.subject_id) AS backlog_count
FROM students s
JOIN marks m
    ON s.student_id = m.student_id
WHERE m.total_marks < 40
GROUP BY s.student_id, s.student_name;

-- Q6. [Reporting] Divide students of each subject into marks quartiles. (NTILE(4))
SELECT
    m.student_id,
    s.student_name,
    m.subject_id,
    sub.subject_name,
    m.total_marks,

    NTILE(4) OVER(
        PARTITION BY m.subject_id
        ORDER BY m.total_marks DESC
    ) AS quartile

FROM marks m
JOIN students s
    ON m.student_id = s.student_id
JOIN subjects sub
    ON m.subject_id = sub.subject_id;
    
    -- Q7. [Reporting] Compare internal and external marks and list students whose external marks are 20 percent lower than internal. (joins, arithmetic)

INSERT INTO marks
(mark_id, student_id, subject_id, exam_id,
 internal_marks, external_marks, total_marks, grade)
VALUES
(9,1,2,1,25,18,43,'D'),
(7,2,2,1,30,20,50,'D'),
(8,3,3,2,28,20,48,'7');

SELECT
    s.student_id,
    s.student_name,
    sub.subject_name,
    m.internal_marks,
    m.external_marks,
    ROUND(
        ((m.internal_marks - m.external_marks)
        / m.internal_marks) * 100,
        2
    ) AS difference_percentage
FROM students s
JOIN marks m
    ON s.student_id = m.student_id
JOIN subjects sub
    ON m.subject_id = sub.subject_id
WHERE m.external_marks <= (m.internal_marks * 0.80);

-- Q8. [Scenario] A faculty member enters 105 marks. Show the validation trigger rejecting the entry. (BEFORE INSERT trigger, SIGNAL)

DROP TRIGGER IF EXISTS trg_marks_validate;
DELIMITER $$

CREATE TRIGGER trg_marks_validate
BEFORE INSERT ON marks
FOR EACH ROW
BEGIN

    IF NEW.internal_marks < 0
    OR NEW.internal_marks > 30
    OR NEW.external_marks < 0
    OR NEW.external_marks > 70
    THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Invalid marks entered';
    END IF;

END $$
DELIMITER ;
SHOW CREATE TRIGGER trg_marks_validate;

INSERT INTO marks
(student_id, subject_id, exam_id, internal_marks, external_marks)
VALUES (1,1,3,35,70);

-- Q9. [Scenario] A student with 70 percent attendance applies for the exam. Show the trigger blocking entry and the condonation procedure approving it with a reason. (trigger, procedure)

INSERT INTO attendance
(student_id, subject_id, attendance_percentage)
VALUES
(4,4,70);

select * from attendance;

drop table condonation_requests;
CREATE TABLE condonation_requests
(
    request_id INT AUTO_INCREMENT PRIMARY KEY,
    student_id INT,
    reason VARCHAR(200),
    status VARCHAR(20)
);

-- This trigger trg_exam_eligibility is used
INSERT INTO exam_entries
(student_id, exam_id, status)
VALUES (4,4,'APPLIED');

-- This procedure sp_condonation_approval is used
CALL sp_condonation_approval(
    4, 'Medical reasons for low attendance'
);

SELECT * FROM condonation_requests;

-- Q10. [Scenario] Revaluation changes a grade from F to D.
--  Show the audit entry, recalculated GPA and removed backlog flag. (AFTER UPDATE trigger, function)

SELECT * FROM marks
WHERE student_id = 5 AND subject_id = 5;
CREATE TABLE IF NOT EXISTS backlog_subjects (
    backlog_id INT AUTO_INCREMENT PRIMARY KEY,
    student_id INT,
    subject_id INT,
    FOREIGN KEY(student_id) REFERENCES students(student_id),
    FOREIGN KEY(subject_id) REFERENCES subjects(subject_id)
);

INSERT INTO backlog_subjects
(student_id, subject_id)
SELECT 5, 5
WHERE NOT EXISTS (
    SELECT 1 FROM backlog_subjects
    WHERE student_id = 5 AND subject_id = 5
);

CREATE TABLE IF NOT EXISTS marks_audit (
    audit_id INT AUTO_INCREMENT PRIMARY KEY,
    mark_id INT,
    old_marks DECIMAL(5,2),
    new_marks DECIMAL(5,2),
    changed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

INSERT INTO grade_scale
(grade, min_mark, max_mark, grade_point)
VALUES
('F', 0, 39, 0)
ON DUPLICATE KEY UPDATE
min_mark = 0,
max_mark = 39,
grade_point = 0;

DROP TRIGGER IF EXISTS trg_revaluation_calculation;

-- Trigger for revaluation calulation
DELIMITER $$

CREATE TRIGGER trg_revaluation_calculation
BEFORE UPDATE ON marks
FOR EACH ROW
BEGIN

    SET NEW.total_marks =
        NEW.internal_marks + NEW.external_marks;

    SET NEW.grade =
        fn_grade(NEW.total_marks);

END $$

DELIMITER ;

-- using trigger trg_revaluation_audit
UPDATE marks
SET internal_marks = 20,
    external_marks = 25
WHERE student_id = 5
AND subject_id = 5;

SELECT student_id, subject_id, internal_marks,
    external_marks, total_marks, grade
FROM marks
WHERE student_id = 5
AND subject_id = 5;

SELECT * FROM marks_audit
WHERE mark_id = 5;
SELECT fn_gpa(5,5) AS updated_GPA;

SELECT * FROM backlog_subjects
WHERE student_id = 5 AND subject_id = 5;

-- Q11. [Scenario] Results are published and a faculty tries to edit marks.
-- Show the block and the formal correction procedure with approval. (trigger, procedure)

DROP TRIGGER IF EXISTS trg_block_marks_after_publish;

DELIMITER $$

CREATE TRIGGER trg_block_marks_after_publish
BEFORE UPDATE ON marks
FOR EACH ROW
BEGIN

    DECLARE v_status CHAR(1);

    SELECT published INTO v_status
    FROM result_publish_status
    WHERE id = 1;

    IF v_status = 'Y' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
        'Cannot edit marks after result publication';
    END IF;
END $$
DELIMITER ;

UPDATE marks SET internal_marks = 28
WHERE mark_id = 1;

CREATE TABLE marks_correction_approval (
    approval_id INT PRIMARY KEY AUTO_INCREMENT,
    mark_id INT,
    reason VARCHAR(200),
    approved_by VARCHAR(100),
    status VARCHAR(20)
);

-- procedure for approval of marks correction
DELIMITER $$

CREATE PROCEDURE sp_approve_marks_correction(
    IN p_mark_id INT,
    IN p_internal DECIMAL(5,2),
    IN p_external DECIMAL(5,2),
    IN p_reason VARCHAR(200),
    IN p_approved_by VARCHAR(100)
)
BEGIN

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    INSERT INTO marks_correction_approval
    (mark_id, reason, approved_by, status)
    VALUES
    (p_mark_id, p_reason, p_approved_by, 'APPROVED');

    UPDATE result_publish_status
    SET published = 'N'
    WHERE id = 1;

    UPDATE marks
    SET internal_marks = p_internal,
        external_marks = p_external
    WHERE mark_id = p_mark_id;

    UPDATE result_publish_status
    SET published = 'Y' WHERE id = 1;
    COMMIT;
END $$
DELIMITER ;

CALL sp_approve_marks_correction(
    1, 29, 65, 'Answer script verification', 'Dr. Ramesh'
);

SELECT * FROM marks
WHERE mark_id = 1;

SELECT * FROM marks_correction_approval;

SELECT * FROM result_publish_status;

-- Q12. [Scenario] Run the result procedure for 500 students where one student has a missing subject mark,
--  and show the batch continuing while logging the failure. (procedure, handler, log table)

CREATE TABLE IF NOT EXISTS result_batch_log (
    log_id INT AUTO_INCREMENT PRIMARY KEY,
    student_id INT,
    error_message VARCHAR(255),
    log_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE IF NOT EXISTS batch_student_results (
    result_id INT AUTO_INCREMENT PRIMARY KEY,
    student_id INT,
    gpa DECIMAL(4,2),
    result_status VARCHAR(20),
    generated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

DROP PROCEDURE IF EXISTS sp_batch_generate_results;

DELIMITER $$
CREATE PROCEDURE sp_batch_generate_results(
    IN p_semester_id INT
)
BEGIN
    DECLARE v_done INT DEFAULT 0;
    DECLARE v_student_id INT;
    DECLARE v_dept_id INT;
    DECLARE v_expected INT DEFAULT 0;
    DECLARE v_completed INT DEFAULT 0;
    DECLARE v_gpa DECIMAL(4,2);

    -- Cursor to process all students
    DECLARE student_cursor CURSOR FOR
        SELECT student_id, dept_id
        FROM students;
    -- Continue when cursor reaches the end
    DECLARE CONTINUE HANDLER FOR NOT FOUND
        SET v_done = 1;

    OPEN student_cursor;
    student_loop: LOOP

        FETCH student_cursor
        INTO v_student_id, v_dept_id;

        IF v_done = 1 THEN
            LEAVE student_loop;
        END IF;
        -- Count expected subjects
        SELECT COUNT(*)
        INTO v_expected
        FROM courses c
        JOIN subjects sub
            ON c.course_id = sub.course_id
        WHERE c.dept_id = v_dept_id
        AND sub.semester_id = p_semester_id;

        -- Count subjects with marks
        SELECT COUNT(DISTINCT sub.subject_id)
        INTO v_completed
        FROM courses c
        JOIN subjects sub
            ON c.course_id = sub.course_id
        JOIN marks m
            ON sub.subject_id = m.subject_id
        WHERE c.dept_id = v_dept_id
        AND sub.semester_id = p_semester_id
        AND m.student_id = v_student_id;
        -- Check missing subject marks
        IF v_expected = 0 OR v_completed < v_expected THEN

            INSERT INTO result_batch_log
            (student_id, error_message)
            VALUES
            (
                v_student_id, 'Missing subject marks. Result generation skipped'
            );

        ELSE
            -- Generate GPA
            SET v_gpa =
                fn_gpa(v_student_id, p_semester_id);
            INSERT INTO batch_student_results
            (student_id, gpa, result_status)
            VALUES
            (v_student_id, v_gpa, 'COMPLETED');
        END IF;
    END LOOP;
    CLOSE student_cursor;
END $$
DELIMITER ;

CALL sp_batch_generate_results(3);

SELECT * FROM batch_student_results;
SELECT * FROM result_batch_log;
SELECT
    (SELECT COUNT(*) FROM students)
        AS total_students,
    (SELECT COUNT(*) FROM batch_student_results)
        AS successful_results,
    (SELECT COUNT(*) FROM result_batch_log)
        AS failed_results;
        
