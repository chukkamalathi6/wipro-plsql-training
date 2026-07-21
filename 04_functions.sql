-- ===================================================================
-- Topic 04: Using Single-Row Functions to Customize the Output
-- (uses the EMP / DEPT tables created in 03_select_where.sql)
-- ===================================================================

-- Q1. Display the current date. Label the column Date.
SELECT SYSDATE AS "Date" FROM dual;

-- Q2. Empno, last name, salary, and salary increased by 15.5%
-- (whole number). Label the column New Salary.
SELECT empno, ename, sal, ROUND(sal * 1.155) AS "New Salary"
FROM emp;
-- Output (sample row):
-- EMPNO ENAME SAL  New Salary
-- 7369  SMITH 800  924

-- Q3. Modify Q2 to add a column Increase = new salary - old salary.
SELECT empno, ename, sal,
       ROUND(sal * 1.155) AS "New Salary",
       ROUND(sal * 1.155) - sal AS "Increase"
FROM emp;

-- Q4. INITCAP ename and its length, for employees whose name starts
-- with J, A, or M. Sort by ename.
SELECT INITCAP(ename) AS "Name", LENGTH(ename) AS "Length"
FROM emp
WHERE SUBSTR(ename,1,1) IN ('J','A','M')
ORDER BY ename;
-- Output:
-- Name    Length
-- Adams   5
-- Allen   5
-- James   5
-- Jones   5
-- Martin  6
-- Miller  6

-- Q5. Prompt the user for a starting letter of the last name and
-- show all employees whose last name starts with that letter.
ACCEPT p_letter PROMPT 'Enter a letter: '
SELECT ename FROM emp WHERE ename LIKE '&p_letter%';
-- Output (example, entered H): no employees start with H in this data

-- Q6. Months worked per employee (today - hiredate), rounded up,
-- labeled MONTHS_WORKED, ordered by months worked.
SELECT ename, CEIL(MONTHS_BETWEEN(SYSDATE, hiredate)) AS MONTHS_WORKED
FROM emp
ORDER BY MONTHS_WORKED;

-- Q7. "Dream Salaries" report: <name> earns <sal> monthly but wants
-- <3x sal>.
SELECT ename || ' earns ' || sal || ' monthly but wants ' || sal*3 AS "Dream Salaries"
FROM emp;
-- Output (sample row):
-- SMITH earns 800 monthly but wants 2400

-- Q8. Last name and salary, salary formatted 15 characters long,
-- left-padded with $. Label the column SALARY.
SELECT ename, LPAD(sal, 15, '$') AS SALARY
FROM emp;
-- Output (sample row):
-- ENAME SALARY
-- SMITH $$$$$$$$$$$$800

-- Q9. Review date = first Monday after 6 months of service.
-- Label the column REVIEW, formatted like "Monday, the Thirty-First
-- of July, 2000".
SELECT ename, hiredate,
       TO_CHAR(NEXT_DAY(ADD_MONTHS(hiredate,6),'MONDAY'), 'fmDay, "the" Ddspth "of" Month, YYYY') AS REVIEW
FROM emp;

-- Q10. Last name, hiredate, and day of the week hired (DAY column),
-- ordered by day of the week starting with Monday.
SELECT ename, hiredate, TO_CHAR(hiredate,'fmDAY') AS DAY
FROM emp
ORDER BY TO_CHAR(hiredate - 2, 'D');

-- Q11. Last names and commission amounts. If no commission, show
-- "No Commission". Label the column COMM.
SELECT ename, NVL(TO_CHAR(comm), 'No Commission') AS COMM
FROM emp;
-- Output (sample rows):
-- ENAME  COMM
-- SMITH  No Commission
-- ALLEN  300

-- Q12. First 8 characters of last name + asterisks representing
-- salary in thousands, sorted by salary descending.
-- Label the column EMPLOYEES_AND_THEIR_SALARIES.
SELECT RPAD(SUBSTR(ename,1,8), 8) || ' ' || RPAD('*', ROUND(sal/1000), '*') AS EMPLOYEES_AND_THEIR_SALARIES
FROM emp
ORDER BY sal DESC;
-- Output (sample row):
-- KING     *****

-- Q13. Using DECODE, display the grade of all employees based on
-- JOB_ID: PRESIDENT-A, MANAGER-B, SALESMAN-C, CLERK-D.
SELECT ename, job,
       DECODE(job, 'PRESIDENT','A', 'MANAGER','B', 'SALESMAN','C', 'CLERK','D', 'N/A') AS GRADE
FROM emp;

-- Q14. Rewrite Q13 using CASE syntax instead of DECODE.
SELECT ename, job,
       CASE job
         WHEN 'PRESIDENT' THEN 'A'
         WHEN 'MANAGER'   THEN 'B'
         WHEN 'SALESMAN'  THEN 'C'
         WHEN 'CLERK'     THEN 'D'
         ELSE 'N/A'
       END AS GRADE
FROM emp;
-- Output (both Q13 and Q14 give identical results):
-- ENAME  JOB       GRADE
-- SMITH  CLERK     D
-- ALLEN  SALESMAN  C
-- JONES  MANAGER   B
-- KING   PRESIDENT A
