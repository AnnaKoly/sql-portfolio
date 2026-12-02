# Employee pay analysis (MySQL)

**Question:** How does pay differ across departments and over time, and who are the outliers?

**Data:** the public MySQL [`employees` sample database](https://github.com/datacharmer/test_db): about 300,000 employees and 2.8 million salary records (1985–2002). Salaries and department assignments are stored with start and end dates, so most of the work is matching the right periods.

**Queries:** [`queries.sql`](queries.sql) – each query starts with a comment saying what it answers.


## Notes on the approach

- **Matching time periods (Q3).** Salaries and department assignments both have start and end dates. A salary is only counted for a department when the two periods overlap; otherwise people who moved departments would be counted in departments they had already left.
- **"Current" records (Q2, Q4–Q6).** Rows that are still valid have `to_date = '9999-01-01'`, so current means `CURDATE()` falls between `from_date` and `to_date`.
- **Pay outliers (Q6).** The department average is calculated with a window function, `AVG(salary) OVER (PARTITION BY dept_no)`, so every employee can be compared with their own department in a single query.

## Skills used
`JOIN` on date ranges · `GROUP BY` / `HAVING` · CTEs (`WITH`) · window functions (`ROW_NUMBER`, `AVG OVER`) · date functions
