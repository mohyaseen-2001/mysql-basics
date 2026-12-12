# MySQL University Database Exercise

This project builds a small university database and includes the assignment queries: basic lookups, joins, aggregates, a function, a stored procedure, constraints, a transaction, an index/`EXPLAIN`, and a final student report.

## Run

1. Use MySQL 8+ (the script includes a `CHECK` constraint and a CTE).
2. Open `university.sql` in MySQL Workbench or phpMyAdmin and execute it.
3. The script creates `university_db`, its five related tables, sample data (10 students, 5 instructors, 5 courses), and the requested query examples.
4. The procedure can be called with `CALL enroll_student(1, 5);`. It refuses an enrollment if the course is full. The `grade` starts as `I` for incomplete.

The seeded term data uses Fall 2026. For the current-semester query, edit the semester value to the term your school is using. Letter grades are converted to a 4-point scale in the average queries; incomplete grades are left out.
