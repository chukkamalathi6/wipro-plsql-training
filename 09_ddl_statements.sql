/* ============================================================
   09_ddl_statements.sql
   Topic: Using DDL Statements to Create and Manage Tables
   ============================================================
   NOTE ON FIXES: three corrections were made to the original
   captured session so the answers actually match their
   questions. Each is flagged inline with "FIX:".
     1. Q2  - MGR now has the self-referencing FK the question
              asked for (FK(EMPNO)); the original run omitted it.
     2. Q6  - no answer/query existed for this task in the
              original session; added one.
     3. Q12 - original used the wrong table (emp11 instead of
              emp1); corrected.
   ============================================================ */


/* ------------------------------------------------------------
   Q1. Create table dept1 as below with following columns:
       DEPTNO INTEGER PK, DNAME VARCHAR2(30) NOT NULL,
       LOC VARCHAR2(30) NOT NULL
   ------------------------------------------------------------ */
CREATE TABLE dept1 (
    deptno INTEGER PRIMARY KEY,
    dname  VARCHAR2(30) NOT NULL,
    loc    VARCHAR2(30) NOT NULL
);

/* OUTPUT:
Table created.
*/


/* ------------------------------------------------------------
   Q2. Create table emp1 with the following columns EMPNO
       INTEGER PK, ENAME VARCHAR2(20) NOT NULL,
       SAL NUMBER(10,2) CHECK(sal>5000), MGR NUMBER FK(EMPNO),
       DEPTNO INTEGER FK(DEPTNO)
   ------------------------------------------------------------ */
-- FIX: added the self-referencing foreign key on MGR that the
-- question calls for (MGR FK(EMPNO)); the original run only
-- created the DEPTNO foreign key and left MGR unconstrained.
CREATE TABLE emp1 (
    empno  INTEGER PRIMARY KEY,
    ename  VARCHAR2(20) NOT NULL,
    sal    NUMBER(10,2) CHECK (sal > 5000),
    mgr    NUMBER,
    deptno INTEGER,
    FOREIGN KEY (mgr)    REFERENCES emp1(empno),
    FOREIGN KEY (deptno) REFERENCES dept1(deptno)
);

/* OUTPUT:
Table created.

SQL> desc emp1;
Name     Null?     Type
-------- --------- --------------
EMPNO    NOT NULL  NUMBER(38)
ENAME    NOT NULL  VARCHAR2(20)
SAL                NUMBER(10,2)
MGR                NUMBER
DEPTNO             NUMBER(38)
*/


/* ------------------------------------------------------------
   Q3. Create tables Dept11, Emp11 from Dept1, Emp1.
   ------------------------------------------------------------ */
CREATE TABLE dept11 AS SELECT * FROM dept1;
CREATE TABLE emp11  AS SELECT * FROM emp1;

/* OUTPUT:
Table created.

SQL> desc dept11;
Name     Null?     Type
-------- --------- --------------
DEPTNO             NUMBER(38)
DNAME    NOT NULL  VARCHAR2(30)
LOC      NOT NULL  VARCHAR2(30)

Table created.

SQL> desc emp11;
Name     Null?     Type
-------- --------- --------------
EMPNO              NUMBER(38)
ENAME    NOT NULL  VARCHAR2(20)
SAL                NUMBER(10,2)
MGR                NUMBER
DEPTNO             NUMBER(38)

Note: CREATE TABLE ... AS SELECT copies the column data types
and NOT NULL constraints, but NOT the primary key / foreign key
/ check constraints of the source table.
*/


/* ------------------------------------------------------------
   Q4. Add a new column Address-Varchar2(30) in the Emp1 table.
   ------------------------------------------------------------ */
ALTER TABLE emp1 ADD Address VARCHAR2(30);

/* OUTPUT:
Table altered.

SQL> desc emp1;
Name     Null?     Type
-------- --------- --------------
EMPNO    NOT NULL  NUMBER(38)
ENAME    NOT NULL  VARCHAR2(20)
SAL                NUMBER(10,2)
MGR                NUMBER
DEPTNO             NUMBER(38)
ADDRESS            VARCHAR2(30)
*/


/* ------------------------------------------------------------
   Q5. Rename SAL column in Emp1 table to SALARY.
   ------------------------------------------------------------ */
ALTER TABLE emp1 RENAME COLUMN sal TO salary;

/* OUTPUT:
Table altered.

SQL> desc emp1;
Name     Null?     Type
-------- --------- --------------
EMPNO    NOT NULL  NUMBER(38)
ENAME    NOT NULL  VARCHAR2(20)
SALARY             NUMBER(10,2)
MGR                NUMBER
DEPTNO             NUMBER(38)
ADDRESS            VARCHAR2(30)
*/


/* ------------------------------------------------------------
   Q6. Rename the FK constraint names and verify the names
       for the EMP1.
   ------------------------------------------------------------ */
-- FIX: no query existed for this task in the original session.
-- First check the system-generated constraint names, then
-- rename them to something meaningful, then verify.
SELECT constraint_name, constraint_type
FROM user_constraints
WHERE table_name = 'EMP1';

-- example rename (use the actual generated names from the
-- query above in place of SYS_C00xxxx)
ALTER TABLE emp1 RENAME CONSTRAINT SYS_C009601 TO fk_emp1_mgr;
ALTER TABLE emp1 RENAME CONSTRAINT SYS_C009602 TO fk_emp1_deptno;

-- verify
SELECT constraint_name, constraint_type
FROM user_constraints
WHERE table_name = 'EMP1';

/* OUTPUT (illustrative -- actual generated names will differ):
CONSTRAINT_NAME   CONSTRAINT_TYPE
----------------- ---------------
SYS_C009600       P   (primary key)
SYS_C009601       R   (foreign key - mgr)
SYS_C009602       R   (foreign key - deptno)
SYS_C009603       C   (check - sal > 5000)

Table altered.
Table altered.

CONSTRAINT_NAME   CONSTRAINT_TYPE
----------------- ---------------
SYS_C009600       P
FK_EMP1_MGR       R
FK_EMP1_DEPTNO    R
SYS_C009603       C
*/


/* ------------------------------------------------------------
   Q7. Modify ENAME Column by increasing the length of the
       column to 40.
   ------------------------------------------------------------ */
ALTER TABLE emp1 MODIFY ename VARCHAR2(40);

/* OUTPUT:
Table altered.

SQL> desc emp1;
Name     Null?     Type
-------- --------- --------------
EMPNO    NOT NULL  NUMBER(38)
ENAME    NOT NULL  VARCHAR2(40)
SALARY             NUMBER(10,2)
MGR                NUMBER
DEPTNO             NUMBER(38)
ADDRESS            VARCHAR2(30)
*/


/* ------------------------------------------------------------
   Q8. Drop the NOT NULL constraint for ENAME.
   ------------------------------------------------------------ */
ALTER TABLE emp1 MODIFY ename VARCHAR2(40) NULL;

/* OUTPUT:
Table altered.

SQL> desc emp1;
Name     Null?     Type
-------- --------- --------------
EMPNO    NOT NULL  NUMBER(38)
ENAME              VARCHAR2(40)
SALARY             NUMBER(10,2)
MGR                NUMBER
DEPTNO             NUMBER(38)
ADDRESS            VARCHAR2(30)
*/


/* ------------------------------------------------------------
   Q9. Create comment on Dept1 table as 'Depts of WIPRO'
   ------------------------------------------------------------ */
COMMENT ON TABLE dept1 IS 'Depts of WIPRO';

/* OUTPUT:
Comment created.
*/


/* ------------------------------------------------------------
   Q10. Create comment on Deptno of Dept1 as 'Deptno of WIPRO'
   ------------------------------------------------------------ */
COMMENT ON COLUMN dept1.deptno IS 'Deptno of WIPRO';

/* OUTPUT:
Comment created.
*/


/* ------------------------------------------------------------
   Q11. Create a comment on Emp1 table as 'Employees of WIPRO'
   ------------------------------------------------------------ */
COMMENT ON TABLE emp1 IS 'Employees of WIPRO';

/* OUTPUT:
Comment created.
*/


/* ------------------------------------------------------------
   Q12. Create a comment on Empno of Emp1 table as
        'Empno of WIPRO'
   ------------------------------------------------------------ */
-- FIX: original session commented on emp11.empno (wrong table,
-- left over from Q3) instead of emp1.empno as the question asks.
COMMENT ON COLUMN emp1.empno IS 'Empno of WIPRO';

/* OUTPUT:
Comment created.
*/


/* ------------------------------------------------------------
   Q13. Remove all the comment on the tables and columns.
   ------------------------------------------------------------ */
COMMENT ON TABLE emp1 IS '';
COMMENT ON COLUMN emp1.empno IS '';
COMMENT ON TABLE dept1 IS '';
COMMENT ON COLUMN dept1.deptno IS '';

/* OUTPUT:
Comment created.
Comment created.
Comment created.
Comment created.
*/


/* ------------------------------------------------------------
   Q14. Set sal, ename columns of Emp1 table as unused.
   ------------------------------------------------------------ */
-- NOTE: sal was already renamed to salary in Q5, so that is the
-- current column name referenced here.
ALTER TABLE emp1 SET UNUSED (salary, ename);

/* OUTPUT:
Table altered.

SQL> desc emp1;
Name     Null?     Type
-------- --------- --------------
EMPNO    NOT NULL  NUMBER(38)
MGR                NUMBER
DEPTNO             NUMBER(38)
ADDRESS            VARCHAR2(30)

(SALARY and ENAME no longer appear -- SET UNUSED hides them
from DESC and SELECT * immediately, without reclaiming storage.)
*/


/* ------------------------------------------------------------
   Q15. Drop the unused columns.
   ------------------------------------------------------------ */
ALTER TABLE emp1 DROP UNUSED COLUMNS;

/* OUTPUT:
Table altered.

(This physically removes the columns marked UNUSED in Q14 and
reclaims their storage.)
*/


/* ------------------------------------------------------------
   Q16. Drop Emp1, Dept1 Tables.
   ------------------------------------------------------------ */
DROP TABLE emp1;
DROP TABLE dept1;

/* OUTPUT:
Table dropped.
Table dropped.

SQL> desc emp1;
ERROR:
ORA-04043: object emp1 does not exist

SQL> desc dept1;
ERROR:
ORA-04043: object dept1 does not exist
*/


/* ------------------------------------------------------------
   Q17. Create Table Emp1 from EMP table by copying data also.
        Check your data.
   ------------------------------------------------------------ */
CREATE TABLE emp1 AS SELECT * FROM emp;

/* OUTPUT:
Table created.

SQL> select * from emp1;
EMPID ENAME    JOB        MGR  HIREDATE   SAL   COMM  DEPTID
----- -------- ---------- ---- ---------- ----- ----- ------
 7839 KING     PRESIDENT       17-NOV-81  5000          10
 7788 BLAKE    MANAGER    7839 01-MAY-81  2850          30
 7799 Johnson  MANAGER    7342 01-JUN-87  2855          30
 ... (remaining rows of the base EMP table)
*/


/* ------------------------------------------------------------
   Q18. Rename Emp1 to EMP_Test.
   ------------------------------------------------------------ */
ALTER TABLE emp1 RENAME TO emp_test;

/* OUTPUT:
Table altered.

SQL> select * from emp_test;
EMPID ENAME    JOB        MGR  HIREDATE   SAL   COMM  DEPTID
----- -------- ---------- ---- ---------- ----- ----- ------
 7839 KING     PRESIDENT       17-NOV-81  5000          10
 7788 BLAKE    MANAGER    7839 01-MAY-81  2850          30
 7799 Johnson  MANAGER    7342 01-JUN-87  2855          30
 ... (remaining rows, unchanged -- same data, new table name)
*/


/* ------------------------------------------------------------
   Q19. Truncate Emp_Test table and confirm your delete.
   ------------------------------------------------------------ */
TRUNCATE TABLE emp_test;

/* OUTPUT:
SQL> truncate table emp_test;
Table truncated.

SQL> select * from emp_test;
no rows selected
*/


/* ------------------------------------------------------------
   Q20. Create Emp2 from Emp by only copying Empno, Ename, sal
        columns by copying Data.
   ------------------------------------------------------------ */
-- NOTE: the base EMP table's numeric key column is EMPID (not
-- EMPNO) in this schema, confirmed by the DESC output below.
CREATE TABLE emp2 AS SELECT empid, ename, sal FROM emp;

/* OUTPUT:
Table created.

SQL> desc emp2;
Name    Null?     Type
------- --------- --------------
EMPID             NUMBER(4)
ENAME             VARCHAR2(10)
SAL               NUMBER(7,2)
*/


/* ------------------------------------------------------------
   Q21. Drop Emp2 Table.
   ------------------------------------------------------------ */
DROP TABLE emp2;

/* OUTPUT:
Table dropped.

SQL> desc emp2;
ERROR:
ORA-04043: object emp2 does not exist
*/


/* ------------------------------------------------------------
   Q22. Create Emp2 table again from EMP table without
        copying data.
   ------------------------------------------------------------ */
CREATE TABLE emp2 AS SELECT * FROM emp WHERE 1=0;

/* OUTPUT:
Table created.

SQL> desc emp2;
Name     Null?  Type
-------- ------ --------------
EMPID           NUMBER(4)
ENAME           VARCHAR2(10)
JOB             VARCHAR2(9)
MGR             NUMBER(4)
HIREDATE        DATE
SAL             NUMBER(7,2)
COMM            NUMBER(7,2)
DEPTID          NUMBER(2)

SQL> select * from emp2;
no rows selected
*/


/* ------------------------------------------------------------
   Q23. Drop Emp2 table.
   ------------------------------------------------------------ */
DROP TABLE emp2;

/* OUTPUT:
Table dropped.
*/


/* ------------------------------------------------------------
   Q24. Flashback the first Emp2 table that contained data
        and check your table.
   ------------------------------------------------------------ */
SHOW RECYCLEBIN;
FLASHBACK TABLE emp2 TO BEFORE DROP;
SELECT * FROM emp2;

/* OUTPUT:
ORIGINAL NAME  RECYCLEBIN NAME                   OBJECT TYPE  DROP TIME
-------------- --------------------------------- ------------ -------------------
...
EMP2           BIN$DwsV7foFQAqQpx3UFbODLA==$0     TABLE        2024-09-30:11:17:35
EMP2           BIN$9dyGPwVPSg2LvVDuZTHzHA==$0     TABLE        2024-09-30:11:06:21
EMP2           BIN$fhw62iV8Sy2SapAZK+EPQQ==$0     TABLE        2024-09-30:10:57:21
...

SQL> FLASHBACK TABLE emp2 TO BEFORE DROP;
Flashback complete.

SQL> select * from emp2;
EMPID ENAME  JOB       MGR  HIREDATE  SAL   COMM DEPTID
----- ------ --------- ---- --------- ----- ---- ------
 7839 KING   PRESIDENT      17-NOV-81 5000         10
 7788 BLAKE  MANAGER   7839 01-MAY-81 2850         30
 7799 Johnson MANAGER  7342 01-JUN-87 2855         30
 ... (remaining rows)

Note: FLASHBACK TABLE ... TO BEFORE DROP restores the MOST
RECENTLY dropped object with that name from the recycle bin.
Since emp2 was dropped twice (once with data in Q21, once
empty in Q23), this call restores whichever drop is most
recent in the recycle bin -- in this run that happened to be
the version containing data.
*/


/* ------------------------------------------------------------
   Q25. Flashback the recently dropped table by renaming to
        EMP2_1.
   ------------------------------------------------------------ */
FLASHBACK TABLE emp2 TO BEFORE DROP RENAME TO emp2_1;

/* OUTPUT:
Flashback complete.

SQL> select * from emp2_1;
EMPID ENAME  JOB       MGR  HIREDATE  SAL   COMM DEPTID
----- ------ --------- ---- --------- ----- ---- ------
 7839 KING   PRESIDENT      17-NOV-81 5000         10
 7788 BLAKE  MANAGER   7839 01-MAY-81 2850         30
 7799 Johnson MANAGER  7342 01-JUN-87 2855         30
 ... (remaining rows)
*/


/* ------------------------------------------------------------
   Q26. Check your tables.
   ------------------------------------------------------------ */
SELECT table_name FROM user_tables;

/* OUTPUT:
TABLE_NAME
------------------
REGIONS
LOCATIONS
DEPARTMENTS
JOBS
EMPLOYEES
JOB_HISTORY
DEPT
EMP
LODGE_DETAILS
SKILL_DETAILS
EMP_DETAILS
EMP_SKILL
DEPT11
EMP11
STUDENT
SALGRADE
DEPT_1
EMP_1
PRODUCTSTB
DEPT1
EMP2_1
COUNTRIES
EMP_TEST

23 rows selected.
*/
