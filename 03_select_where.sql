-- ===================================================================
-- Topic 03: Retrieving Data Using SELECT + Restricting and Sorting Data
-- ===================================================================

-- Setup: standard EMP / DEPT sample tables used throughout this course
CREATE TABLE dept (
  deptno NUMBER(2) PRIMARY KEY,
  dname  VARCHAR2(14),
  loc    VARCHAR2(13)
);
INSERT INTO dept VALUES (10,'ACCOUNTING','NEW YORK');
INSERT INTO dept VALUES (20,'RESEARCH','DALLAS');
INSERT INTO dept VALUES (30,'SALES','CHICAGO');
INSERT INTO dept VALUES (40,'OPERATIONS','BOSTON');

CREATE TABLE emp (
  empno    NUMBER(4) PRIMARY KEY,
  ename    VARCHAR2(10),
  job      VARCHAR2(9),
  mgr      NUMBER(4),
  hiredate DATE,
  sal      NUMBER(7,2),
  comm     NUMBER(7,2),
  deptno   NUMBER(2) REFERENCES dept(deptno)
);
INSERT INTO emp VALUES (7369,'SMITH','CLERK',7902,TO_DATE('17-DEC-1980','DD-MON-YYYY'),800,NULL,20);
INSERT INTO emp VALUES (7499,'ALLEN','SALESMAN',7698,TO_DATE('20-FEB-1981','DD-MON-YYYY'),1600,300,30);
INSERT INTO emp VALUES (7521,'WARD','SALESMAN',7698,TO_DATE('22-FEB-1981','DD-MON-YYYY'),1250,500,30);
INSERT INTO emp VALUES (7566,'JONES','MANAGER',7839,TO_DATE('02-APR-1981','DD-MON-YYYY'),2975,NULL,20);
INSERT INTO emp VALUES (7654,'MARTIN','SALESMAN',7698,TO_DATE('28-SEP-1981','DD-MON-YYYY'),1250,1400,30);
INSERT INTO emp VALUES (7698,'BLAKE','MANAGER',7839,TO_DATE('01-MAY-1981','DD-MON-YYYY'),2850,NULL,30);
INSERT INTO emp VALUES (7782,'CLARK','MANAGER',7839,TO_DATE('09-JUN-1981','DD-MON-YYYY'),2450,NULL,10);
INSERT INTO emp VALUES (7788,'SCOTT','ANALYST',7566,TO_DATE('19-APR-1987','DD-MON-YYYY'),3000,NULL,20);
INSERT INTO emp VALUES (7839,'KING','PRESIDENT',NULL,TO_DATE('17-NOV-1981','DD-MON-YYYY'),5000,NULL,10);
INSERT INTO emp VALUES (7844,'TURNER','SALESMAN',7698,TO_DATE('08-SEP-1981','DD-MON-YYYY'),1500,0,30);
INSERT INTO emp VALUES (7876,'ADAMS','CLERK',7788,TO_DATE('23-MAY-1987','DD-MON-YYYY'),1100,NULL,20);
INSERT INTO emp VALUES (7900,'JAMES','CLERK',7698,TO_DATE('03-DEC-1981','DD-MON-YYYY'),950,NULL,30);
INSERT INTO emp VALUES (7902,'FORD','ANALYST',7566,TO_DATE('03-DEC-1981','DD-MON-YYYY'),3000,NULL,20);
INSERT INTO emp VALUES (7934,'MILLER','CLERK',7782,TO_DATE('23-JAN-1982','DD-MON-YYYY'),1300,NULL,10);
COMMIT;


-- -------------------------------------------------------------------
-- Retrieving Data Using SELECT
-- -------------------------------------------------------------------

-- Q1. Determine the structure of the DEPT table and its contents.
DESCRIBE dept;
SELECT * FROM dept;
-- Output:
-- DEPTNO DNAME      LOC
-- 10     ACCOUNTING NEW YORK
-- 20     RESEARCH   DALLAS
-- 30     SALES      CHICAGO
-- 40     OPERATIONS BOSTON

-- Q2. Determine the structure of the EMP table and its contents.
DESCRIBE emp;
SELECT * FROM emp;
-- Output: 14 rows (full EMP table listed above via INSERTs)

-- Q3. Display the Ename and Deptno from EMP table whose Empno is 7788.
SELECT ename, deptno FROM emp WHERE empno = 7788;
-- Output:
-- ENAME  DEPTNO
-- SCOTT  20


-- -------------------------------------------------------------------
-- Restricting and Sorting Data
-- -------------------------------------------------------------------

-- Q1. Ename, Sal, Comm for commission earners, sorted by salary and
-- comm descending, using column position in ORDER BY.
SELECT ename, sal, comm FROM emp
WHERE comm IS NOT NULL
ORDER BY 2 DESC, 3 DESC;
-- Output:
-- ENAME   SAL  COMM
-- ALLEN   1600 300
-- TURNER  1500 0
-- WARD    1250 500
-- MARTIN  1250 1400

-- Q2. Display all unique job codes from EMP.
SELECT DISTINCT job FROM emp;
-- Output: CLERK, SALESMAN, MANAGER, ANALYST, PRESIDENT

-- Q3. Descriptive column aliases: Emp #, Employee, Job, Hire Date.
SELECT empno AS "Emp #", ename AS "Employee", job AS "Job", hiredate AS "Hire Date"
FROM emp;

-- Q4. Last name concatenated with job ID, column alias "Employee and Title".
SELECT ename || ', ' || job AS "Employee and Title" FROM emp;
-- Output (sample row): SMITH, CLERK

-- Q5. All data comma-separated, column named THE_OUTPUT.
SELECT ename || ',' || job || ',' || hiredate || ',' || mgr AS THE_OUTPUT
FROM emp;

-- Q6. Ename, job, hiredate for SCOTT or TURNER, sorted by hiredate ascending.
SELECT ename, job, hiredate FROM emp
WHERE ename IN ('SCOTT','TURNER')
ORDER BY hiredate ASC;
-- Output:
-- ENAME  JOB      HIREDATE
-- TURNER SALESMAN 08-SEP-1981
-- SCOTT  ANALYST  19-APR-1987

-- Q7. Ename and deptno for dept 20 or 30, alphabetical by ename.
SELECT ename, deptno FROM emp
WHERE deptno IN (20,30)
ORDER BY ename ASC;

-- Q8. Last name and salary aliased Employee/Monthly Salary,
-- sal between 2000-3000, dept 20 or 30.
SELECT ename AS "Employee", sal AS "Monthly Salary" FROM emp
WHERE sal BETWEEN 2000 AND 3000
AND deptno IN (20,30);
-- Output:
-- Employee  Monthly Salary
-- JONES     2975
-- BLAKE     2850
-- SCOTT     3000
-- FORD      3000

-- Q9. Last name and hiredate for employees hired in 1981.
SELECT ename, hiredate FROM emp
WHERE hiredate BETWEEN TO_DATE('01-JAN-1981','DD-MON-YYYY') AND TO_DATE('31-DEC-1981','DD-MON-YYYY');

-- Q10. Prompt user for a salary amount, display ename/sal above it.
ACCEPT p_sal PROMPT 'Enter a salary amount: '
SELECT ename, sal FROM emp WHERE sal > &p_sal;

-- Q11. Last name and job title where employee has no manager.
SELECT ename, job FROM emp WHERE mgr IS NULL;
-- Output:
-- ENAME  JOB
-- KING   PRESIDENT

-- Q12. Prompt for Manager ID, show empno/ename/sal/deptno, sortable column.
ACCEPT p_mgr PROMPT 'Enter Manager ID: '
ACCEPT p_col PROMPT 'Enter column to sort by (empno/ename/sal/deptno): '
SELECT empno, ename, sal, deptno FROM emp
WHERE mgr = &p_mgr
ORDER BY &p_col;
-- Output (example, Manager ID = 7698, sort by sal):
-- EMPNO ENAME  SAL  DEPTNO
-- 7900  JAMES  950  30
-- 7654  MARTIN 1250 30
-- 7521  WARD   1250 30
-- 7844  TURNER 1500 30
-- 7499  ALLEN  1600 30

-- Q13. Prompt for a manager, show empno/ename/salary/dept for that
-- manager's team, sortable column. (Same query as Q12.)
ACCEPT p_mgr PROMPT 'Enter Manager ID: '
ACCEPT p_col PROMPT 'Enter column to sort by: '
SELECT empno, ename, sal, deptno FROM emp
WHERE mgr = &p_mgr
ORDER BY &p_col;

-- Q14. Last names where the third letter of the name is A.
SELECT ename FROM emp WHERE ename LIKE '__A%';
-- Output: WARD, ADAMS (any name with 'A' as 3rd character)

-- Q15. Last names containing both A and S.
SELECT ename FROM emp WHERE ename LIKE '%A%' AND ename LIKE '%S%';
-- Output: JAMES

-- Q16. Ename, job, sal for CLERKs earning 800, 950, or 1300.
SELECT ename, job, sal FROM emp
WHERE job = 'CLERK' AND sal IN (800,950,1300);
-- Output:
-- ENAME  JOB   SAL
-- SMITH  CLERK 800
-- JAMES  CLERK 950
-- MILLER CLERK 1300
