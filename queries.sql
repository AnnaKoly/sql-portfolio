-- =====================================================================
-- Employee pay analysis
-- Database: MySQL "employees" sample database (about 300,000 employees,
--           2.8 million salary records, 1985-2002)
--           https://github.com/datacharmer/test_db
-- Note: in this dataset, a row that is still valid has to_date = '9999-01-01',
--       so "current" means CURDATE() is between from_date and to_date.
-- =====================================================================


-- Q1. How did the average salary develop year by year, up to 2005?
SELECT
    YEAR(from_date)     AS year,
    ROUND(AVG(salary))  AS avg_salary
FROM salaries
WHERE from_date < '2006-01-01'
GROUP BY year
ORDER BY year;


-- Q2. What is the current average salary in each department?
--     Uses each employee's CURRENT salary and CURRENT department only.
SELECT
    d.dept_no,
    d.dept_name,
    ROUND(AVG(s.salary)) AS avg_current_salary
FROM dept_emp de
JOIN salaries s
  ON s.emp_no = de.emp_no
 AND CURDATE() BETWEEN s.from_date  AND s.to_date
JOIN departments d
  ON d.dept_no = de.dept_no
WHERE CURDATE() BETWEEN de.from_date AND de.to_date
GROUP BY d.dept_no, d.dept_name
ORDER BY avg_current_salary DESC;


-- Q3. Average salary per department per year.
--     A salary is counted for a department only if the salary period overlaps
--     the time the person actually worked there, so people who changed
--     departments are not counted in departments they had already left.
SELECT
    de.dept_no,
    YEAR(s.from_date)    AS year,
    ROUND(AVG(s.salary)) AS avg_salary
FROM salaries s
JOIN dept_emp de
  ON de.emp_no = s.emp_no
 AND s.from_date < de.to_date      -- salary period starts before the dept period ends
 AND s.to_date   > de.from_date    -- and ends after it starts (= overlap)
GROUP BY de.dept_no, year
ORDER BY de.dept_no, year;


-- Q4. Which departments currently employ more than 15,000 people?
SELECT
    dept_no,
    COUNT(*) AS current_employees
FROM dept_emp
WHERE CURDATE() BETWEEN from_date AND to_date
GROUP BY dept_no
HAVING COUNT(*) > 15000
ORDER BY current_employees DESC;


-- Q5. Which current department manager has been with the company longest?
SELECT
    dm.emp_no,
    dm.dept_no,
    e.last_name,
    e.hire_date,
    DATEDIFF(CURDATE(), e.hire_date) AS days_in_company
FROM dept_manager dm
JOIN employees e
  ON e.emp_no = dm.emp_no
WHERE CURDATE() BETWEEN dm.from_date AND dm.to_date
ORDER BY days_in_company DESC
LIMIT 1;


-- Q6. Top 10 current employees whose salary differs most from their
--     department's average (pay outliers, in both directions).
WITH current_pay AS (
    SELECT de.dept_no, s.emp_no, s.salary
    FROM dept_emp de
    JOIN salaries s
      ON s.emp_no = de.emp_no
     AND CURDATE() BETWEEN s.from_date AND s.to_date
    WHERE CURDATE() BETWEEN de.from_date AND de.to_date
),
with_dept_avg AS (
    SELECT
        dept_no,
        emp_no,
        salary,
        AVG(salary) OVER (PARTITION BY dept_no) AS dept_avg
    FROM current_pay
)
SELECT
    dept_no,
    emp_no,
    salary,
    ROUND(dept_avg)          AS dept_avg,
    ROUND(salary - dept_avg) AS difference
FROM with_dept_avg
ORDER BY ABS(salary - dept_avg) DESC
LIMIT 10;


-- Q7. Who was the SECOND manager of each department, and when did they
--     join the company and take over the department?
WITH managers_in_order AS (
    SELECT
        dept_no,
        emp_no,
        from_date,
        ROW_NUMBER() OVER (PARTITION BY dept_no ORDER BY from_date) AS manager_no
    FROM dept_manager
)
SELECT
    m.dept_no,
    CONCAT(e.last_name, ' ', e.first_name) AS full_name,
    e.hire_date,
    m.from_date AS manager_since
FROM managers_in_order m
JOIN employees e
  ON e.emp_no = m.emp_no
WHERE m.manager_no = 2
ORDER BY m.dept_no;
