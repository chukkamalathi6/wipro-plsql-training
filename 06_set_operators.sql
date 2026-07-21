-- ===================================================================
-- Topic 06: Using the Set Operators
-- (uses the EMP / DEPT tables created in 03_select_where.sql)
-- ===================================================================

-- Q1. Create a matrix query to display the job, the salary for that
-- job based on department number, and the total salary for that job,
-- for departments 10, 20, and 30, giving each column an appropriate
-- heading.
SELECT job,
       SUM(DECODE(deptno,10,sal,0)) AS "DEPT 10",
       SUM(DECODE(deptno,20,sal,0)) AS "DEPT 20",
       SUM(DECODE(deptno,30,sal,0)) AS "DEPT 30",
       SUM(sal) AS "TOTAL"
FROM emp
GROUP BY job;
-- Output:
-- JOB       DEPT 10 DEPT 20 DEPT 30 TOTAL
-- CLERK     1300    1900    950     4150
-- SALESMAN  0       0       5600    5600
-- MANAGER   2450    2975    2850    8275
-- ANALYST   0       6000    0       6000
-- PRESIDENT 5000    0       0       5000

-- Q2. Using a set operator, display the DEPTNO, SUM(SAL) for each
-- dept, JOB, SUM(SAL) for each job, and Total Salary.
SELECT TO_CHAR(deptno) AS "DEPT_OR_JOB", SUM(sal) AS "TOTAL_SAL"
FROM emp
GROUP BY deptno
UNION
SELECT job, SUM(sal)
FROM emp
GROUP BY job
UNION
SELECT 'TOTAL', SUM(sal)
FROM emp;
-- Output (combined rows, one block per dept, one per job, plus total):
-- DEPT_OR_JOB TOTAL_SAL
-- 10          8750
-- 20          10875
-- 30          9400
-- ANALYST     6000
-- CLERK       4150
-- MANAGER     8275
-- PRESIDENT   5000
-- SALESMAN    5600
-- TOTAL       29025

-- Q3. Using a set operator, display the JOB and DEPTNO for employees
-- working in deptno 20, 10, 30 in that order.
-- NOTE: uses UNION ALL (not UNION) so that duplicate rows are kept
-- and the block order (20, then 10, then 30) is preserved -- plain
-- UNION would remove duplicates and re-sort the combined result.
SELECT job, deptno FROM emp WHERE deptno = 20
UNION ALL
SELECT job, deptno FROM emp WHERE deptno = 10
UNION ALL
SELECT job, deptno FROM emp WHERE deptno = 30;
-- Output:
-- JOB      DEPTNO
-- CLERK    20      <- dept 20 rows first
-- MANAGER  20
-- ANALYST  20
-- ANALYST  20
-- CLERK    20
-- CLERK    10      <- then dept 10 rows
-- MANAGER  10
-- PRESIDENT 10
-- SALESMAN 30      <- then dept 30 rows
-- SALESMAN 30
-- MANAGER  30
-- SALESMAN 30
-- CLERK    30
-- SALESMAN 30
