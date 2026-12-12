-- University database exercise (MySQL 8+)
CREATE DATABASE IF NOT EXISTS university_db
  CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE university_db;

CREATE TABLE IF NOT EXISTS students (
  student_id INT AUTO_INCREMENT PRIMARY KEY,
  first_name VARCHAR(60) NOT NULL,
  last_name VARCHAR(60) NOT NULL,
  email VARCHAR(150) NOT NULL UNIQUE,
  date_of_birth DATE NOT NULL,
  gender VARCHAR(20),
  major VARCHAR(100) NOT NULL,
  enrollment_year YEAR NOT NULL
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS courses (
  course_id INT AUTO_INCREMENT PRIMARY KEY,
  course_name VARCHAR(120) NOT NULL,
  course_code VARCHAR(20) NOT NULL,
  credits TINYINT UNSIGNED NOT NULL,
  department VARCHAR(100) NOT NULL,
  capacity INT UNSIGNED NOT NULL DEFAULT 30,
  UNIQUE KEY unique_course_code (course_code)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS instructors (
  instructor_id INT AUTO_INCREMENT PRIMARY KEY,
  first_name VARCHAR(60) NOT NULL,
  last_name VARCHAR(60) NOT NULL,
  email VARCHAR(150) NOT NULL UNIQUE,
  hire_date DATE NOT NULL,
  department VARCHAR(100) NOT NULL
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS enrollments (
  enrollment_id INT AUTO_INCREMENT PRIMARY KEY,
  student_id INT NOT NULL,
  course_id INT NOT NULL,
  grade VARCHAR(2) NOT NULL DEFAULT 'I',
  CONSTRAINT fk_enrollment_student FOREIGN KEY (student_id) REFERENCES students(student_id) ON DELETE CASCADE,
  CONSTRAINT fk_enrollment_course FOREIGN KEY (course_id) REFERENCES courses(course_id) ON DELETE CASCADE,
  CONSTRAINT unique_student_course UNIQUE (student_id, course_id),
  CONSTRAINT valid_grade CHECK (grade IN ('A', 'B', 'C', 'D', 'F', 'I'))
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS course_assignments (
  assignment_id INT AUTO_INCREMENT PRIMARY KEY,
  instructor_id INT NOT NULL,
  course_id INT NOT NULL,
  semester VARCHAR(20) NOT NULL,
  year YEAR NOT NULL,
  CONSTRAINT fk_assignment_instructor FOREIGN KEY (instructor_id) REFERENCES instructors(instructor_id) ON DELETE CASCADE,
  CONSTRAINT fk_assignment_course FOREIGN KEY (course_id) REFERENCES courses(course_id) ON DELETE CASCADE,
  CONSTRAINT unique_course_term UNIQUE (course_id, semester, year)
) ENGINE=InnoDB;

-- At least 10 students, 5 instructors and 5 courses.
INSERT INTO students (first_name,last_name,email,date_of_birth,gender,major,enrollment_year) VALUES
('Lina','Haddad','lina.haddad@example.edu','2004-03-18','Female','Computer Science',2023),
('Omar','Saleh','omar.saleh@example.edu','2003-11-02','Male','Information Systems',2022),
('Maya','Ali','maya.ali@example.edu','2004-07-29','Female','Computer Science',2023),
('Yousef','Khalil','yousef.khalil@example.edu','2002-05-11','Male','Mathematics',2021),
('Rana','Nasser','rana.nasser@example.edu','2005-01-08','Female','Information Systems',2024),
('Adam','Odeh','adam.odeh@example.edu','2003-08-16','Male','Computer Science',2022),
('Dana','Sami','dana.sami@example.edu','2004-10-21','Female','Business',2023),
('Zaid','Mansour','zaid.mansour@example.edu','2002-12-04','Male','Mathematics',2021),
('Hala','Yasin','hala.yasin@example.edu','2005-04-14','Female','Computer Science',2024),
('Tariq','Fares','tariq.fares@example.edu','2003-02-23','Male','Information Systems',2022);

INSERT INTO instructors (first_name,last_name,email,hire_date,department) VALUES
('Nadia','Qasem','nadia.qasem@example.edu','2017-09-01','Computer Science'),
('Kareem','Badr','kareem.badr@example.edu','2015-02-15','Mathematics'),
('Salma','Rifai','salma.rifai@example.edu','2019-01-10','Information Systems'),
('Fadi','Abu-Rumman','fadi.aburumman@example.edu','2012-08-20','Computer Science'),
('Dima','Hussein','dima.hussein@example.edu','2020-06-01','Business');

INSERT INTO courses (course_name,course_code,credits,department,capacity) VALUES
('Database Systems','CS301',3,'Computer Science',30),
('Web Development','CS220',3,'Computer Science',25),
('Discrete Mathematics','MA210',4,'Mathematics',25),
('Information Systems','IS205',3,'Information Systems',20),
('Business Analytics','BA310',3,'Business',20);

INSERT INTO course_assignments (instructor_id,course_id,semester,year) VALUES
(1,1,'Fall',2026),(4,2,'Fall',2026),(2,3,'Fall',2026),(3,4,'Fall',2026),(5,5,'Fall',2026),
(1,1,'Spring',2026),(4,2,'Spring',2026),(2,3,'Spring',2026),(3,4,'Spring',2026);

-- Every seeded student is enrolled in at least two courses.
INSERT INTO enrollments (student_id,course_id,grade) VALUES
(1,1,'A'),(1,2,'B'),(1,3,'A'),(1,4,'B'),
(2,1,'B'),(2,2,'A'),(2,4,'A'),
(3,1,'A'),(3,3,'B'),(3,5,'A'),
(4,2,'C'),(4,3,'A'),
(5,1,'I'),(5,4,'B'),
(6,1,'A'),(6,2,'A'),(6,3,'B'),(6,4,'A'),
(7,4,'A'),(7,5,'B'),
(8,2,'B'),(8,3,'A'),
(9,1,'B'),(9,5,'A'),
(10,2,'A'),(10,4,'I');

-- Age function based on a date of birth.
DROP FUNCTION IF EXISTS student_age;
DELIMITER $$
CREATE FUNCTION student_age(birth_date DATE)
RETURNS INT
DETERMINISTIC
BEGIN
  RETURN TIMESTAMPDIFF(YEAR, birth_date, CURDATE());
END$$
DELIMITER ;

-- Enroll only when the course still has an open seat. The row lock prevents
-- two simultaneous requests from taking the same final seat.
DROP PROCEDURE IF EXISTS enroll_student;
DELIMITER $$
CREATE PROCEDURE enroll_student(IN p_student_id INT, IN p_course_id INT)
BEGIN
  DECLARE current_count INT DEFAULT 0;
  DECLARE course_limit INT DEFAULT 0;
  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    ROLLBACK;
    RESIGNAL;
  END;

  START TRANSACTION;
  SELECT capacity INTO course_limit FROM courses WHERE course_id = p_course_id FOR UPDATE;
  IF course_limit = 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Course not found';
  END IF;
  SELECT COUNT(*) INTO current_count FROM enrollments WHERE course_id = p_course_id;
  IF current_count >= course_limit THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Course is full';
  END IF;
  INSERT INTO enrollments (student_id, course_id, grade) VALUES (p_student_id, p_course_id, 'I');
  COMMIT;
END$$
DELIMITER ;

-- Queries from the exercise (run separately as needed).
-- 1. All student details
SELECT * FROM students;

-- 2. Number of courses
SELECT COUNT(*) AS total_courses FROM courses;

-- 3. Students enrolled in a named course
SELECT s.first_name, s.last_name
FROM students s JOIN enrollments e ON e.student_id = s.student_id
JOIN courses c ON c.course_id = e.course_id
WHERE c.course_name = 'Database Systems';

-- 4. Instructor emails for one department
SELECT email FROM instructors WHERE department = 'Computer Science';

-- 5. Courses and enrollment counts, including courses with no students
SELECT c.course_name, COUNT(e.enrollment_id) AS enrolled_students
FROM courses c LEFT JOIN enrollments e ON e.course_id = c.course_id
GROUP BY c.course_id, c.course_name ORDER BY c.course_name;

-- 6. Students with an A
SELECT DISTINCT s.first_name, s.last_name
FROM students s JOIN enrollments e ON e.student_id = s.student_id
WHERE e.grade = 'A';

-- 7. Courses and instructors for a selected term
SELECT c.course_name, CONCAT(i.first_name, ' ', i.last_name) AS instructor
FROM course_assignments ca JOIN courses c ON c.course_id = ca.course_id
JOIN instructors i ON i.instructor_id = ca.instructor_id
WHERE ca.semester = 'Fall' AND ca.year = 2026;

-- 8. Average grade points for one course (I/incomplete grades are excluded)
SELECT c.course_name, AVG(CASE e.grade
  WHEN 'A' THEN 4 WHEN 'B' THEN 3 WHEN 'C' THEN 2 WHEN 'D' THEN 1 WHEN 'F' THEN 0
END) AS average_grade_points
FROM enrollments e JOIN courses c ON c.course_id = e.course_id
WHERE c.course_code = 'CS301' AND e.grade <> 'I'
GROUP BY c.course_id, c.course_name;

-- 9. Students taking more than 3 courses in the current Fall term.
-- Change 'Fall' to the semester currently being used by the university.
SELECT s.student_id, s.first_name, s.last_name, COUNT(DISTINCT e.course_id) AS course_count
FROM students s JOIN enrollments e ON e.student_id = s.student_id
JOIN course_assignments ca ON ca.course_id = e.course_id
WHERE ca.semester = 'Fall' AND ca.year = YEAR(CURDATE())
GROUP BY s.student_id, s.first_name, s.last_name
HAVING COUNT(DISTINCT e.course_id) > 3;

-- 10. Students with an incomplete grade
SELECT DISTINCT s.student_id, s.first_name, s.last_name
FROM students s JOIN enrollments e ON e.student_id = s.student_id
WHERE e.grade = 'I';

-- 11. Student with the highest average grade points
WITH student_averages AS (
  SELECT s.student_id, s.first_name, s.last_name,
    AVG(CASE e.grade WHEN 'A' THEN 4 WHEN 'B' THEN 3 WHEN 'C' THEN 2 WHEN 'D' THEN 1 WHEN 'F' THEN 0 END) AS average_points
  FROM students s JOIN enrollments e ON e.student_id = s.student_id
  WHERE e.grade <> 'I'
  GROUP BY s.student_id, s.first_name, s.last_name
)
SELECT * FROM student_averages WHERE average_points = (SELECT MAX(average_points) FROM student_averages);

-- 12. Department teaching the most distinct courses this year
SELECT i.department, COUNT(DISTINCT ca.course_id) AS courses_taught
FROM course_assignments ca JOIN instructors i ON i.instructor_id = ca.instructor_id
WHERE ca.year = YEAR(CURDATE())
GROUP BY i.department ORDER BY courses_taught DESC LIMIT 1;

-- 13. Courses with no enrolled students
SELECT c.course_id, c.course_name FROM courses c
LEFT JOIN enrollments e ON e.course_id = c.course_id
WHERE e.enrollment_id IS NULL;

-- Age function example
SELECT first_name, last_name, student_age(date_of_birth) AS age FROM students;

-- Average grade points by course department
SELECT c.department, AVG(CASE e.grade
  WHEN 'A' THEN 4 WHEN 'B' THEN 3 WHEN 'C' THEN 2 WHEN 'D' THEN 1 WHEN 'F' THEN 0
END) AS average_grade_points
FROM courses c JOIN enrollments e ON e.course_id = c.course_id
WHERE e.grade <> 'I' GROUP BY c.department;

-- Unique student email is enforced by students.email.
-- Index and query plan example
-- course_code already has a UNIQUE index named unique_course_code.
EXPLAIN SELECT s.first_name, s.last_name
FROM students s JOIN enrollments e ON e.student_id = s.student_id
JOIN courses c ON c.course_id = e.course_id
WHERE c.course_code = 'CS301';

-- Inner join: students and courses
SELECT s.first_name, s.last_name, c.course_name
FROM students s INNER JOIN enrollments e ON e.student_id = s.student_id
INNER JOIN courses c ON c.course_id = e.course_id;

-- Left join: show instructors even when they do not have a course assignment
SELECT i.first_name, i.last_name, c.course_name
FROM instructors i LEFT JOIN course_assignments ca ON ca.instructor_id = i.instructor_id
LEFT JOIN courses c ON c.course_id = ca.course_id;

-- UNION: a combined directory of students and instructors
SELECT first_name, last_name, email, 'Student' AS person_type FROM students
UNION
SELECT first_name, last_name, email, 'Instructor' AS person_type FROM instructors;

-- Final report: one row per student, with their courses, instructors, grades,
-- and total enrolled credits.
SELECT s.first_name, s.last_name, s.email, s.major,
  GROUP_CONCAT(CONCAT(c.course_name, ' — ', i.first_name, ' ', i.last_name, ' — grade ', e.grade)
    ORDER BY c.course_name SEPARATOR '; ') AS course_details,
  SUM(c.credits) AS total_credits
FROM students s
LEFT JOIN enrollments e ON e.student_id = s.student_id
LEFT JOIN courses c ON c.course_id = e.course_id
LEFT JOIN course_assignments ca ON ca.course_id = c.course_id AND ca.semester = 'Fall' AND ca.year = 2026
LEFT JOIN instructors i ON i.instructor_id = ca.instructor_id
GROUP BY s.student_id, s.first_name, s.last_name, s.email, s.major
ORDER BY s.last_name, s.first_name;
