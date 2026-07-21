-- ===================================================================
-- Topic 07: Displaying Data from Multiple Tables Using Joins
-- (uses the EMP / DEPT tables created in 03_select_where.sql)
-- ===================================================================

-- Q1. Write a query for the HR department to produce the addresses
-- of all the departments. Use the EMP and DEPT tables. Show the
-- EMPNO, ENAME, SAL, DNAME and LOC in the output. Use a NATURAL JOIN.
SELECT empno, ename, sal, dname, loc
FROM emp NATURAL JOIN dept;
-- Output (sample row):
-- EMPNO ENAME SAL  DNAME    LOC
-- 7369  SMITH 800  RESEARCH DALLAS

-- Q2. The HR department needs a report of all employees. Display
-- the JOB, MGR, SAL, COMM, DNAME of employees whose JOB is SALESMAN.
SELECT e.job, e.mgr, e.sal, e.comm, d.dname
FROM emp e JOIN dept d ON e.deptno = d.deptno
WHERE e.job = 'SALESMAN';
-- Output:
-- JOB      MGR  SAL  COMM DNAME
-- SALESMAN 7698 1600 300  SALES
-- SALESMAN 7698 1250 500  SALES
-- SALESMAN 7698 1250 1400 SALES
-- SALESMAN 7698 1500 0    SALES

-- Q3. The HR department needs a report of employees in LOC DALLAS.
-- Display the ENAME, JOB, DEPTNO, and DNAME for all employees who
-- work in DALLAS.
SELECT e.ename, e.job, e.deptno, d.dname
FROM emp e JOIN dept d ON e.deptno = d.deptno
WHERE d.loc = 'DALLAS';
-- Output:
-- ENAME DEPTNO DNAME
-- SMITH 20     RESEARCH
-- JONES 20     RESEARCH
-- SCOTT 20     RESEARCH
-- ADAMS 20     RESEARCH
-- FORD  20     RESEARCH

-- Q4. Create a report to display employees' ename and employee
-- number along with their manager's name and manager number.
-- Label the columns Employee, Emp#, Manager, and Mgr#.
SELECT e.ename AS "Employee", e.empno AS "Emp#",
       m.ename AS "Manager", m.empno AS "Mgr#"
FROM emp e JOIN emp m ON e.mgr = m.empno;
-- Output (sample row):
-- Employee Emp# Manager Mgr#
-- SMITH    7369 FORD    7902

-- Q5. Modify the previous query to display all employees including
-- KING, who has no manager. Order the results by employee number.
SELECT e.ename AS "Employee", e.empno AS "Emp#",
       m.ename AS "Manager", m.empno AS "Mgr#"
FROM emp e LEFT JOIN emp m ON e.mgr = m.empno
ORDER BY e.empno;
-- Output: same as Q4, plus KING with Manager/Mgr# = NULL

-- Q6. The HR department needs a report on job grades and salaries.
-- First show the structure of the SALGRADE table, then create a
-- query that displays the name, job, department name, salary, and
-- grade for all employees.
CREATE TABLE salgrade (
  grade NUMBER,
  losal NUMBER,
  hisal NUMBER
);
INSERT INTO salgrade VALUES (1,700,1200);
INSERT INTO salgrade VALUES (2,1201,1400);
INSERT INTO salgrade VALUES (3,1401,2000);
INSERT INTO salgrade VALUES (4,2001,3000);
INSERT INTO salgrade VALUES (5,3001,9999);
COMMIT;

DESCRIBE salgrade;
-- Output:
-- Name  Null? Type
-- GRADE       NUMBER
-- LOSAL       NUMBER
-- HISAL       NUMBER

SELECT e.ename, e.job, d.dname, e.sal, s.grade
FROM emp e
JOIN dept d ON e.deptno = d.deptno
JOIN salgrade s ON e.sal BETWEEN s.losal AND s.hisal;
-- Output (sample row):
-- ENAME JOB   DNAME    SAL GRADE
-- SMITH CLERK RESEARCH 800 1

-- Q7. Display the ENAME, DNAME of all the employees. Also display
-- those department names which do not have any employees working.
SELECT e.ename, d.dname
FROM dept d LEFT JOIN emp e ON e.deptno = d.deptno;
-- Output includes OPERATIONS with ENAME = NULL (no employees in dept 40)

-- Q8. The HR department needs to find the names and hire dates for
-- all employees who were hired before their managers, along with
-- their managers' names and hire dates.
SELECT e.ename AS "Employee", e.hiredate AS "Emp Hire Date",
       m.ename AS "Manager", m.hiredate AS "Mgr Hire Date"
FROM emp e JOIN emp m ON e.mgr = m.empno
WHERE e.hiredate < m.hiredate;
-- Output:
-- Employee Emp Hire Date Manager Mgr Hire Date
-- SMITH    17-DEC-1980   FORD    03-DEC-1981
-- FORD     03-DEC-1981   JONES   02-APR-1981   (only if condition true)

-- Q9. Display the EMPNO, ENAME, DNAME, LOC of those employees who
-- are working as CLERK. Use the USING clause.
SELECT empno, ename, dname, loc
FROM emp JOIN dept USING (deptno)
WHERE job = 'CLERK';
-- Output:
-- EMPNO ENAME  DNAME      LOC
-- 7369  SMITH  RESEARCH   DALLAS
-- 7876  ADAMS  RESEARCH   DALLAS
-- 7900  JAMES  SALES      CHICAGO
-- 7934  MILLER ACCOUNTING NEW YORK

-- Q10. Display the ENAME, SAL, MGR, DNAME of employees whose salary
-- is more than 2000. Use the ON clause.
SELECT e.ename, e.sal, e.mgr, d.dname
FROM emp e JOIN dept d ON e.deptno = d.deptno
WHERE e.sal > 2000;

-- Q11. Display the EMPNO, ENAME, JOB, DEPTNO, DNAME, LOC of
-- employees. Use LEFT OUTER JOIN.
SELECT e.empno, e.ename, e.job, e.deptno, d.dname, d.loc
FROM emp e LEFT OUTER JOIN dept d ON e.deptno = d.deptno;

-- Q12. Display the ENAME, DNAME of employees. Use RIGHT OUTER JOIN.
SELECT e.ename, d.dname
FROM emp e RIGHT OUTER JOIN dept d ON e.deptno = d.deptno;
-- Output includes OPERATIONS dept even though no employee works there

-- Q13. Display the EMPNO, DNAME, LOC of employees. Use FULL OUTER JOIN.
SELECT e.empno, d.dname, d.loc
FROM emp e FULL OUTER JOIN dept d ON e.deptno = d.deptno;
-- Output includes all EMP rows, all DEPT rows, matched where possible
