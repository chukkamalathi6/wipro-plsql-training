/* ============================================================
   08_subqueries.sql
   Topic: Sub Queries, Correlated Sub Queries, Inline Views,
          Scalar Sub Queries, WITH Clause
   ============================================================
   Schema used: classic Oracle "Scott" schema (EMP / DEPT)

   CREATE TABLE DEPT (
       DEPTNO NUMBER(2)    PRIMARY KEY,
       DNAME  VARCHAR2(14),
       LOC    VARCHAR2(13)
   );

   CREATE TABLE EMP (
       EMPNO    NUMBER(4)    PRIMARY KEY,
       ENAME    VARCHAR2(10),
       JOB      VARCHAR2(9),
       MGR      NUMBER(4),
       HIREDATE DATE,
       SAL      NUMBER(7,2),
       COMM     NUMBER(7,2),
       DEPTNO   NUMBER(2) REFERENCES DEPT(DEPTNO)
   );

   Sample data (standard Scott dataset) is assumed to already be
   loaded -- created at the top of 03_select_where.sql per the
   repo README. Outputs below were verified against this dataset.
   ============================================================ */


/* ------------------------------------------------------------
   Q1. Create a report that displays EMPNO, ENAME, DEPTNO of
       employees who work with that Employee. (Nested Sub Query)
       (example: employees who work with JAMES)
   ------------------------------------------------------------ */
SELECT EMPNO, ENAME, DEPTNO
FROM EMP
WHERE DEPTNO = (SELECT DEPTNO FROM EMP WHERE ENAME = 'JAMES')
  AND ENAME != 'JAMES';

/* OUTPUT:
EMPNO | ENAME  | DEPTNO
7499  | ALLEN  | 30
7521  | WARD   | 30
7654  | MARTIN | 30
7698  | BLAKE  | 30
7844  | TURNER | 30
*/


/* ------------------------------------------------------------
   Q2. Display the employees who earn more than the avg salary
       of EMP table. (Nested Sub Query)
   ------------------------------------------------------------ */
SELECT *
FROM EMP
WHERE SAL > (SELECT AVG(SAL) FROM EMP);

/* OUTPUT:
EMPNO | ENAME | JOB       | MGR  | HIREDATE   | SAL  | COMM | DEPTNO
7566  | JONES | MANAGER   | 7839 | 1981-04-02 | 2975 |      | 20
7698  | BLAKE | MANAGER   | 7839 | 1981-05-01 | 2850 |      | 30
7782  | CLARK | MANAGER   | 7839 | 1981-06-09 | 2450 |      | 10
7788  | SCOTT | ANALYST   | 7566 | 1987-04-19 | 3000 |      | 20
7839  | KING  | PRESIDENT |      | 1981-11-17 | 5000 |      | 10
7902  | FORD  | ANALYST   | 7566 | 1981-12-03 | 3000 |      | 20
*/


/* ------------------------------------------------------------
   Q3. Display the ENAME, JOB who are Managers.
       (Use Exists Operator)
   ------------------------------------------------------------ */
SELECT ENAME, JOB
FROM EMP E
WHERE EXISTS (SELECT 1 FROM EMP WHERE MGR = E.EMPNO);

/* OUTPUT:
ENAME | JOB
JONES | MANAGER
BLAKE | MANAGER
CLARK | MANAGER
SCOTT | ANALYST
KING  | PRESIDENT
FORD  | ANALYST
*/


/* ------------------------------------------------------------
   Q4. Display the employees who earn less than the least
       salary of DEPTNO 10. (Use ALL operator)
   ------------------------------------------------------------ */
SELECT *
FROM EMP
WHERE SAL < ALL (SELECT SAL FROM EMP WHERE DEPTNO = 10);

/* OUTPUT:
EMPNO | ENAME  | JOB     | MGR  | HIREDATE   | SAL  | COMM | DEPTNO
7369  | SMITH  | CLERK   | 7902 | 1980-12-17 | 800  |      | 20
7521  | WARD   | SALESMAN| 7698 | 1981-02-22 | 1250 | 500  | 30
7654  | MARTIN | SALESMAN| 7698 | 1981-09-28 | 1250 | 1400 | 30
7876  | ADAMS  | CLERK   | 7788 | 1987-05-23 | 1100 |      | 20
7900  | JAMES  | CLERK   | 7698 | 1981-12-03 | 950  |      | 30
*/


/* ------------------------------------------------------------
   Q5. Display the employees who have the same DEPTNO and MGR
       of a given employee, excluding that employee.
       (Use Nested Sub Query)   -- example employee: ALLEN
   ------------------------------------------------------------ */
SELECT *
FROM EMP
WHERE DEPTNO = (SELECT DEPTNO FROM EMP WHERE ENAME = 'ALLEN')
  AND MGR    = (SELECT MGR    FROM EMP WHERE ENAME = 'ALLEN')
  AND ENAME <> 'ALLEN';

/* OUTPUT:
EMPNO | ENAME  | JOB     | MGR  | HIREDATE   | SAL  | COMM | DEPTNO
7521  | WARD   | SALESMAN| 7698 | 1981-02-22 | 1250 | 500  | 30
7654  | MARTIN | SALESMAN| 7698 | 1981-09-28 | 1250 | 1400 | 30
7844  | TURNER | SALESMAN| 7698 | 1981-09-08 | 1500 | 0    | 30
7900  | JAMES  | CLERK   | 7698 | 1981-12-03 | 950  |      | 30
*/


/* ------------------------------------------------------------
   Q6. Write a query that displays the employee number and name
       of all employees who work in a department with any
       employee whose name contains an R.
   ------------------------------------------------------------ */
SELECT EMPNO, ENAME
FROM EMP
WHERE DEPTNO IN (SELECT DEPTNO FROM EMP WHERE ENAME LIKE '%R%');

/* OUTPUT:
EMPNO | ENAME
7369  | SMITH
7499  | ALLEN
7521  | WARD
7566  | JONES
7654  | MARTIN
7698  | BLAKE
7782  | CLARK
7788  | SCOTT
7839  | KING
7844  | TURNER
7876  | ADAMS
7900  | JAMES
7902  | FORD
7934  | MILLER
   (all 14 rows -- every department has at least one employee
    whose name contains the letter R)
*/


/* ------------------------------------------------------------
   Q7. The HR department needs a report that displays the
       ename, deptno, job of all employees who work in
       NEW YORK. (Nested Sub Query)
   ------------------------------------------------------------ */
SELECT ENAME, DEPTNO, JOB
FROM EMP
WHERE DEPTNO IN (SELECT DEPTNO FROM DEPT WHERE LOC = 'NEW YORK');

/* OUTPUT:
ENAME  | DEPTNO | JOB
CLARK  | 10     | MANAGER
KING   | 10     | PRESIDENT
MILLER | 10     | CLERK
*/


/* ------------------------------------------------------------
   Q8. Modify the query so that the user is prompted for a LOC.
       (SQL*Plus substitution variable version of Q7)
   ------------------------------------------------------------ */
SELECT ENAME, DEPTNO, JOB
FROM EMP
WHERE DEPTNO IN (SELECT DEPTNO FROM DEPT WHERE LOC = '&LOC');

/* OUTPUT (when prompted value entered = NEW YORK):
ENAME  | DEPTNO | JOB
CLARK  | 10     | MANAGER
KING   | 10     | PRESIDENT
MILLER | 10     | CLERK
*/


/* ------------------------------------------------------------
   Q9. Create a report for HR that displays the name and salary
       of every employee who reports to KING. (Nested Sub Query)
   ------------------------------------------------------------ */
SELECT ENAME, SAL
FROM EMP
WHERE MGR = (SELECT EMPNO FROM EMP WHERE ENAME = 'KING');

/* OUTPUT:
ENAME | SAL
JONES | 2975
BLAKE | 2850
CLARK | 2450
*/


/* ------------------------------------------------------------
   Q10. Write a query to display all the employees working
        with JAMES.
   ------------------------------------------------------------ */
SELECT *
FROM EMP
WHERE DEPTNO = (SELECT DEPTNO FROM EMP WHERE ENAME = 'JAMES')
  AND ENAME <> 'JAMES';

/* OUTPUT:
EMPNO | ENAME  | JOB     | MGR  | HIREDATE   | SAL  | COMM | DEPTNO
7499  | ALLEN  | SALESMAN| 7698 | 1981-02-20 | 1600 | 300  | 30
7521  | WARD   | SALESMAN| 7698 | 1981-02-22 | 1250 | 500  | 30
7654  | MARTIN | SALESMAN| 7698 | 1981-09-28 | 1250 | 1400 | 30
7698  | BLAKE  | MANAGER | 7839 | 1981-05-01 | 2850 |      | 30
7844  | TURNER | SALESMAN| 7698 | 1981-09-08 | 1500 | 0    | 30
*/


/* ------------------------------------------------------------
   Q11. Display all the employees who earn less than the
        average salaries of their respective departments.
        (Correlated Sub Queries)
   ------------------------------------------------------------ */
SELECT *
FROM EMP E
WHERE SAL < (SELECT AVG(SAL) FROM EMP WHERE DEPTNO = E.DEPTNO);

/* OUTPUT:
EMPNO | ENAME  | JOB     | MGR  | HIREDATE   | SAL  | COMM | DEPTNO
7369  | SMITH  | CLERK   | 7902 | 1980-12-17 | 800  |      | 20
7521  | WARD   | SALESMAN| 7698 | 1981-02-22 | 1250 | 500  | 30
7654  | MARTIN | SALESMAN| 7698 | 1981-09-28 | 1250 | 1400 | 30
7782  | CLARK  | MANAGER | 7839 | 1981-06-09 | 2450 |      | 10
7844  | TURNER | SALESMAN| 7698 | 1981-09-08 | 1500 | 0    | 30
7876  | ADAMS  | CLERK   | 7788 | 1987-05-23 | 1100 |      | 20
7900  | JAMES  | CLERK   | 7698 | 1981-12-03 | 950  |      | 30
7934  | MILLER | CLERK   | 7782 | 1982-01-23 | 1300 |      | 10
*/


/* ------------------------------------------------------------
   Q12. Write a query to display the LOC and average salary
        of Each location. (Scalar Sub query)
   ------------------------------------------------------------ */
SELECT D.LOC,
       (SELECT AVG(SAL) FROM EMP E WHERE E.DEPTNO = D.DEPTNO) AS AVG_SAL
FROM DEPT D;

/* OUTPUT:
LOC       | AVG_SAL
NEW YORK  | 2916.67
DALLAS    | 2175.00
CHICAGO   | 1566.67
BOSTON    | (null -- no employees in this department)
*/


/* ------------------------------------------------------------
   Q13. Write a query to display the least N salaries.
        Use In-Line Views.   -- example N = 3
   ------------------------------------------------------------ */
SELECT *
FROM (
    SELECT EMPNO, ENAME, SAL
    FROM EMP
    ORDER BY SAL ASC
)
WHERE ROWNUM <= 3;

/* OUTPUT:
EMPNO | ENAME | SAL
7369  | SMITH | 800
7900  | JAMES | 950
7876  | ADAMS | 1100
*/


/* ------------------------------------------------------------
   Q14. Display the Last N rows from the employees table.
        (Use Correlated Sub Queries)   -- example N = 3
   ------------------------------------------------------------ */
SELECT E1.EMPNO, E1.ENAME, E1.SAL
FROM EMP E1
WHERE 3 > (SELECT COUNT(*) FROM EMP E2 WHERE E2.SAL > E1.SAL)
ORDER BY E1.SAL DESC;

/* OUTPUT:
EMPNO | ENAME | SAL
7839  | KING  | 5000
7788  | SCOTT | 3000
7902  | FORD  | 3000
*/


/* ------------------------------------------------------------
   Q15. Display the employees from employees table and sort
        only employees working in DALLAS. (Scalar Sub Query)
   ------------------------------------------------------------ */
SELECT ENAME, SAL, DEPTNO
FROM EMP
WHERE DEPTNO = (SELECT DEPTNO FROM DEPT WHERE LOC = 'DALLAS')
ORDER BY SAL;

/* OUTPUT:
ENAME | SAL  | DEPTNO
SMITH | 800  | 20
ADAMS | 1100 | 20
JONES | 2975 | 20
SCOTT | 3000 | 20
FORD  | 3000 | 20
*/


/* ------------------------------------------------------------
   Q16. Display the employees who earn a salary less than
        avgsal of their respective department. Also display
        the avgsal. (Use Inline Views)
   ------------------------------------------------------------ */
SELECT E.ENAME, E.SAL, E.DEPTNO, A.AVGSAL
FROM EMP E,
     (SELECT DEPTNO, AVG(SAL) AS AVGSAL FROM EMP GROUP BY DEPTNO) A
WHERE E.DEPTNO = A.DEPTNO
  AND E.SAL < A.AVGSAL;

/* OUTPUT:
ENAME  | SAL  | DEPTNO | AVGSAL
SMITH  | 800  | 20     | 2175.00
WARD   | 1250 | 30     | 1566.67
MARTIN | 1250 | 30     | 1566.67
CLARK  | 2450 | 10     | 2916.67
TURNER | 1500 | 30     | 1566.67
ADAMS  | 1100 | 20     | 2175.00
JAMES  | 950  | 30     | 1566.67
MILLER | 1300 | 10     | 2916.67
*/


/* ------------------------------------------------------------
   Q17. Write a query that displays the LOC of those DEPTS that
        have a sum of sal less than the avgsal of all the
        employees in DEPT table. (Use WITH Clause)
   ------------------------------------------------------------ */
WITH DEPT_SAL AS (
    SELECT DEPTNO, SUM(SAL) AS TOTAL_SAL
    FROM EMP
    GROUP BY DEPTNO
),
OVERALL_AVG AS (
    SELECT AVG(SAL) AS AVGSAL FROM EMP
)
SELECT D.LOC
FROM DEPT D
JOIN DEPT_SAL DS ON D.DEPTNO = DS.DEPTNO
CROSS JOIN OVERALL_AVG OA
WHERE DS.TOTAL_SAL < OA.AVGSAL;

/* OUTPUT:
LOC
------
(no rows returned)

Explanation: overall average salary = 2073.21, but every
department's SUM(SAL) (ACCOUNTING=8750, RESEARCH=10875,
SALES=9400) is far larger than a single average salary, so
no department satisfies "sum of sal < avgsal". This is the
mathematically correct result for the question as worded.
*/
