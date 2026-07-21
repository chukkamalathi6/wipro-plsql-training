-- ===================================================================
-- Topic 05: Reporting Aggregated Data Using the Group Functions
-- (uses the EMP / DEPT tables created in 03_select_where.sql)
-- ===================================================================

-- Q1 & Q2. Find the highest, lowest, sum, and average salary of all
-- employees. Label the columns Maximum, Minimum, Sum, and Average
-- respectively. Round your results to the nearest whole number.
SELECT MAX(sal) AS "Maximum", MIN(sal) AS "Minimum",
       SUM(sal) AS "Sum", ROUND(AVG(sal)) AS "Average"
FROM emp;
-- Output:
-- Maximum Minimum Sum   Average
-- 5000    800     29025 2073

-- Q3. Modify the above query to display the minimum, maximum, sum,
-- and average salary for each job type.
SELECT job,
       MIN(sal) AS "Minimum", MAX(sal) AS "Maximum",
       SUM(sal) AS "Sum", ROUND(AVG(sal)) AS "Average"
FROM emp
GROUP BY job;
-- Output:
-- JOB       Minimum Maximum Sum   Average
-- ANALYST   3000    3000    6000  3000
-- CLERK     800     1300    4150  1038
-- MANAGER   2450    2975    8275  2758
-- PRESIDENT 5000    5000    5000  5000
-- SALESMAN  1250    1600    5600  1400

-- Q4. Write a query to display the number of people with the same job.
SELECT job, COUNT(*) AS "Number of People"
FROM emp
GROUP BY job;
-- Output:
-- JOB       Number of People
-- CLERK     4
-- SALESMAN  4
-- MANAGER   3
-- ANALYST   2
-- PRESIDENT 1

-- Q5. Determine the number of managers without listing them.
-- Label the column Number of Managers.
SELECT COUNT(DISTINCT mgr) AS "Number of Managers"
FROM emp;
-- Output:
-- Number of Managers
-- 5

-- Q6. Find the difference between the highest and lowest salaries.
-- Label the column DIFFERENCE.
SELECT MAX(sal) - MIN(sal) AS DIFFERENCE
FROM emp;
-- Output:
-- DIFFERENCE
-- 4200

-- Q7. Create a report to display the manager number and the salary
-- of the lowest-paid employee for that manager. Exclude anyone
-- whose manager is not known. Exclude any groups where the minimum
-- salary is $2000 or less. Sort the output in descending order of
-- salary.
SELECT mgr, MIN(sal) AS "Lowest Salary"
FROM emp
WHERE mgr IS NOT NULL
GROUP BY mgr
HAVING MIN(sal) > 2000
ORDER BY MIN(sal) DESC;
-- Output:
-- MGR  Lowest Salary
-- 7566 3000
-- 7839 2450

-- Q8. Create a query to display the total number of employees and,
-- of that total, the number of employees hired in 1980, 1981, and
-- 1982. Create appropriate column headings.
SELECT COUNT(*) AS "Total Employees",
       SUM(CASE WHEN EXTRACT(YEAR FROM hiredate) = 1980 THEN 1 ELSE 0 END) AS "Hired 1980",
       SUM(CASE WHEN EXTRACT(YEAR FROM hiredate) = 1981 THEN 1 ELSE 0 END) AS "Hired 1981",
       SUM(CASE WHEN EXTRACT(YEAR FROM hiredate) = 1982 THEN 1 ELSE 0 END) AS "Hired 1982"
FROM emp;
-- Output:
-- Total Employees Hired 1980 Hired 1981 Hired 1982
-- 14              1          12         1
