-- ============================================================================
-- JAWABAN QUERY SQL REVIEW CHALLENGE PROBLEMS
-- UAS Sistem Basis Data - Ahmad Ilham Habibi Pohan (1251420059)
-- ============================================================================

-- Soal 1: Nama Departemen & Total Biaya Gaji Bulanan (10%)
SELECT d.department_name AS "Department Name",
       SUM(e.salary) AS "Monthly Cost"
FROM departments d
JOIN employees e ON d.department_id = e.department_id
GROUP BY d.department_name;

-- Soal 2: Filter Biaya Gaji 15.000 - 31.000 & Urutkan (10%)
SELECT d.department_name AS "Department Name",
       SUM(e.salary) AS "Monthly Cost"
FROM departments d
JOIN employees e ON d.department_id = e.department_id
GROUP BY d.department_name
HAVING SUM(e.salary) BETWEEN 15000 AND 31000
ORDER BY SUM(e.salary) ASC;

-- Soal 3: Nama Pekerjaan, Rentang Gaji Job, & Gaji Karyawan (15%)
SELECT e.first_name || ' ' || e.last_name AS "Employee Name",
       j.job_title AS "Job Title",
       j.min_salary || '-' || j.max_salary AS "Salary Range",
       e.salary AS "Employee Salary"
FROM employees e
JOIN jobs j ON e.job_id = j.job_id;

-- Soal 4: Departemen, ID Manajer, Nama Manajer, & Rata-rata Gaji (25%)
SELECT d.department_name AS "Department Name",
       d.manager_id AS "Manager ID",
       m.last_name AS "Manager Last Name",
       ROUND(AVG(e.salary)) AS "Average Salary"
FROM departments d
JOIN employees m ON d.manager_id = m.employee_id
JOIN employees e ON d.department_id = e.department_id
GROUP BY d.department_name, d.manager_id, m.last_name;

-- Soal 5: Tree-Walking Hirarki Karyawan Dimulai dari ID 100 (40%)
SELECT e.last_name AS "Employee Last Name",
       m.last_name AS "Manager Last Name",
       LEVEL AS "Position"
FROM employees e
LEFT JOIN employees m ON e.manager_id = m.employee_id
START WITH e.employee_id = 100
CONNECT BY PRIOR e.employee_id = e.manager_id;
