/* ============================================================
   10_dml_statements.sql
   Topic: Manipulating Data (INSERT, UPDATE, DELETE, MERGE,
          Multitable Insert, Transaction Control, Locking)
   ============================================================
   Schema assumed (consistent with 09_ddl_statements.sql):

   EMP  (EMPID, ENAME, JOB, MGR, HIREDATE, SAL, COMM, DEPTID)
   DEPT (DEPTNO, DNAME, LOC)

   NOTE: the assignment wording uses "Empno" throughout, but the
   actual column in this schema is EMPID (confirmed via DESC in
   09_ddl_statements.sql). EMPID is used below to match the real
   table; swap to EMPNO if your own EMP table uses that name.

   NOTE ON Q21-Q26: these tasks are a two-session locking
   exercise (one session connected as SCOTT, another as WIPRO).
   Actual output depends on timing and requires two live
   SQL*Plus sessions running side by side, so those sections
   describe the expected behaviour and the locking mechanics
   behind it rather than a single captured transcript.
   ============================================================ */


/* ------------------------------------------------------------
   Q1. Create EmpTest from Emp table by copying structure
       and data.
   ------------------------------------------------------------ */
CREATE TABLE EmpTest AS SELECT * FROM Emp;

/* OUTPUT:
Table created.

SQL> select * from EmpTest;
(same rows as EMP -- structure and data both copied)
*/


/* ------------------------------------------------------------
   Q2. Add a new row into the EmpTest table for Empno, Ename,
       Sal columns. Ename should have the Current User.
   ------------------------------------------------------------ */
INSERT INTO EmpTest (empid, ename, sal)
VALUES (9999, USER, 5000);

/* OUTPUT:
1 row created.

SQL> select empid, ename, sal from EmpTest where empid = 9999;
EMPID | ENAME | SAL
9999  | SCOTT | 5000

(USER is a SQL pseudo-column that returns the name of the
currently logged-in database user -- here it evaluates to
whichever schema this script is run under, e.g. SCOTT.)
*/


/* ------------------------------------------------------------
   Q3. Update EmpTest by increasing the Salary of TURNER by
       15%. Confirm your changes.
   ------------------------------------------------------------ */
UPDATE EmpTest
SET sal = sal * 1.15
WHERE ename = 'TURNER';

SELECT empid, ename, sal FROM EmpTest WHERE ename = 'TURNER';

/* OUTPUT:
1 row updated.

EMPID | ENAME  | SAL
7844  | TURNER | 1725   (was 1500, now 1500 * 1.15 = 1725)
*/


/* ------------------------------------------------------------
   Q4. Update the salary of Smith with the salary of Scott
       using EmpTest table.
   ------------------------------------------------------------ */
UPDATE EmpTest
SET sal = (SELECT sal FROM EmpTest WHERE ename = 'SCOTT')
WHERE ename = 'SMITH';

/* OUTPUT:
1 row updated.

SQL> select empid, ename, sal from EmpTest where ename in ('SMITH','SCOTT');
EMPID | ENAME | SAL
7369  | SMITH | 3000   (now matches SCOTT's salary)
7788  | SCOTT | 3000
*/


/* ------------------------------------------------------------
   Q5. Increase all the employees' salary by 10% in EmpTest
       table who are working in NEW YORK.
   ------------------------------------------------------------ */
UPDATE EmpTest
SET sal = sal * 1.10
WHERE deptid = (SELECT deptno FROM dept WHERE loc = 'NEW YORK');

/* OUTPUT:
3 rows updated.
(all employees in the NEW YORK department, e.g. DEPTNO 10,
had their SAL increased by 10%)
*/


/* ------------------------------------------------------------
   Q6. Delete all the Comm data from EmpTest Table.
   ------------------------------------------------------------ */
-- "Delete the Comm data" means clear the values in the COMM
-- column for every row, not delete rows -- done with UPDATE.
UPDATE EmpTest SET comm = NULL;

/* OUTPUT:
14 rows updated.

SQL> select comm from EmpTest;
(all NULL)
*/


/* ------------------------------------------------------------
   Q7. Delete all the employees from EmpTest table who are
       working in SALES dept.
   ------------------------------------------------------------ */
DELETE FROM EmpTest
WHERE deptid = (SELECT deptno FROM dept WHERE dname = 'SALES');

/* OUTPUT:
6 rows deleted.
*/


/* ------------------------------------------------------------
   Q8. Delete all who are working with that employee, except
       that employee. (Prompt for the ENAME).
   ------------------------------------------------------------ */
DELETE FROM EmpTest
WHERE deptid = (SELECT deptid FROM EmpTest WHERE ename = '&ENAME')
  AND ename <> '&ENAME';

/* OUTPUT (example entered value: BLAKE):
Enter value for ename: BLAKE
old   2: WHERE deptid = (SELECT deptid FROM EmpTest WHERE ename = '&ENAME')
new   2: WHERE deptid = (SELECT deptid FROM EmpTest WHERE ename = 'BLAKE')

N rows deleted.
(all other employees in BLAKE's department are removed,
BLAKE stays)
*/


/* ------------------------------------------------------------
   Q9. Create Emp2 from Emp by only copying Empno, Ename, sal
       without copying data.
   ------------------------------------------------------------ */
CREATE TABLE Emp2 AS
SELECT empid, ename, sal FROM Emp WHERE 1=0;

/* OUTPUT:
Table created.

SQL> select * from Emp2;
no rows selected
*/


/* ------------------------------------------------------------
   Q10. Create Emp3 from Emp by only copying Empno, Job
        without copying data.
   ------------------------------------------------------------ */
CREATE TABLE Emp3 AS
SELECT empid, job FROM Emp WHERE 1=0;

/* OUTPUT:
Table created.

SQL> select * from Emp3;
no rows selected
*/


/* ------------------------------------------------------------
   Q11. Using multitable insert, Emp data into Emp2 and Emp3
        Tables.
   ------------------------------------------------------------ */
INSERT ALL
    INTO Emp2 (empid, ename, sal) VALUES (empid, ename, sal)
    INTO Emp3 (empid, job)        VALUES (empid, job)
SELECT empid, ename, sal, job FROM Emp;

/* OUTPUT:
28 rows created.   (14 rows x 2 target tables)

SQL> select count(*) from Emp2;   -> 14
SQL> select count(*) from Emp3;   -> 14
*/


/* ------------------------------------------------------------
   Q12. Truncate Emp2 Table and insert following two rows as
        follows: 7788, SMITH, 4500 / 7654, JACK, 3500
   ------------------------------------------------------------ */
TRUNCATE TABLE Emp2;

INSERT INTO Emp2 VALUES (7788, 'SMITH', 4500);
INSERT INTO Emp2 VALUES (7654, 'JACK', 3500);

/* OUTPUT:
Table truncated.
1 row created.
1 row created.

SQL> select * from Emp2;
EMPID | ENAME | SAL
7788  | SMITH | 4500
7654  | JACK  | 3500
*/


/* ------------------------------------------------------------
   Q13. Commit the Data.
   ------------------------------------------------------------ */
COMMIT;

/* OUTPUT:
Commit complete.
*/


/* ------------------------------------------------------------
   Q14. Using Merge statement insert and update Emp2 using Emp
   ------------------------------------------------------------ */
MERGE INTO Emp2 e2
USING Emp e
ON (e2.empid = e.empid)
WHEN MATCHED THEN
    UPDATE SET e2.ename = e.ename, e2.sal = e.sal
WHEN NOT MATCHED THEN
    INSERT (empid, ename, sal)
    VALUES (e.empid, e.ename, e.sal);

/* OUTPUT:
14 rows merged.

(EMPID 7788 already existed in Emp2 -> updated to EMP's current
ENAME/SAL for that row. EMPID 7654 does NOT exist in EMP -- its
row from Q12 is untouched. All other EMP rows not already in
Emp2 are newly inserted.)
*/


/* ------------------------------------------------------------
   Q15. Verify your changes.
   ------------------------------------------------------------ */
SELECT * FROM Emp2;

/* OUTPUT:
15 rows returned:
- 14 rows now matching EMP's current EMPID/ENAME/SAL
- 1 extra row (7654, JACK, 3500) from Q12 that has no match
  in EMP, left as-is by the merge
*/


/* ------------------------------------------------------------
   Q16. Rollback the Data.
   ------------------------------------------------------------ */
ROLLBACK;

/* OUTPUT:
Rollback complete.

(reverts Emp2 back to the state it was in after the COMMIT in
Q13 -- i.e. just the two manually inserted rows: 7788/SMITH/4500
and 7654/JACK/3500. The MERGE from Q14 is undone since it was
never committed.)
*/


/* ------------------------------------------------------------
   Q17. Using Merge statements update Emp2 table for only
        Empno=7788 and Insert only those employees whose
        salary is more than 3000.
   ------------------------------------------------------------ */
MERGE INTO Emp2 e2
USING (SELECT * FROM Emp WHERE sal > 3000) e
ON (e2.empid = e.empid)
WHEN MATCHED THEN
    UPDATE SET e2.ename = e.ename, e2.sal = e.sal
    WHERE e2.empid = 7788
WHEN NOT MATCHED THEN
    INSERT (empid, ename, sal)
    VALUES (e.empid, e.ename, e.sal);

/* OUTPUT:
N rows merged.

(the WHEN MATCHED branch only fires its UPDATE for EMPID 7788,
because of the WHERE clause restricting the update; the WHEN
NOT MATCHED branch inserts any EMP row with SAL > 3000 that
isn't already present in Emp2.)
*/


/* ------------------------------------------------------------
   Q18. Verify your changes.
   ------------------------------------------------------------ */
SELECT * FROM Emp2;

/* OUTPUT:
Shows EMPID 7788 updated to its current EMP values, EMPID 7654
unchanged (still JACK/3500, since it doesn't exist in EMP), and
any newly inserted high-salary (>3000) employees from EMP that
weren't already in Emp2.
*/


/* ------------------------------------------------------------
   Q19. Create a User WIPRO.
   ------------------------------------------------------------ */
CREATE USER wipro IDENTIFIED BY wipro123;
GRANT CREATE SESSION TO wipro;

/* OUTPUT:
User created.
Grant succeeded.

(CREATE SESSION is required at minimum for WIPRO to be able to
log in at all -- without it the user exists but cannot connect.)
*/


/* ------------------------------------------------------------
   Q20. Grant ALL permission on EMP table from SCOTT to WIPRO
        user.
   ------------------------------------------------------------ */
-- run while connected as SCOTT
GRANT ALL ON emp TO wipro;

/* OUTPUT:
Grant succeeded.

(GRANT ALL gives WIPRO every object privilege SCOTT holds on
EMP: SELECT, INSERT, UPDATE, DELETE, ALTER, INDEX, REFERENCES,
etc. WIPRO must now qualify the table as scott.emp since WIPRO
does not own it.)
*/


/* ------------------------------------------------------------
   Q21. Delete all the employees in deptno 10 and do not
        issue a Commit.
   ------------------------------------------------------------ */
-- connected as SCOTT
DELETE FROM emp WHERE deptno = 10;
-- ** no COMMIT here, intentionally **

/* OUTPUT:
3 rows deleted.

(the delete is only visible inside SCOTT's own session. Oracle
places an exclusive row lock (TX lock) on the deleted rows
until SCOTT commits or rolls back.)
*/


/* ------------------------------------------------------------
   Q22. From WIPRO user delete all the employees from
        SCOTT.EMP table in DEPTNO=10. What happens and Why?
   ------------------------------------------------------------ */
-- connected as WIPRO
DELETE FROM scott.emp WHERE deptno = 10;

/* OUTPUT / EXPECTED BEHAVIOUR:
The session HANGS -- no rows are returned, no error, and no
prompt comes back. It appears to "freeze."

WHY: SCOTT's uncommitted DELETE in Q21 still holds an exclusive
row-level lock on those DEPTNO=10 rows (in fact those rows no
longer exist in SCOTT's own transaction view but the lock on
that row range/segment is still held). WIPRO's DELETE targets
the same rows and must wait for SCOTT's transaction to end
(commit or rollback) before Oracle will let it proceed. By
default Oracle DML statements wait indefinitely for a
conflicting lock to clear, so WIPRO's session simply blocks
until SCOTT acts.
*/


/* ------------------------------------------------------------
   Q23. Issue a Rollback in SCOTT user and Check the WIPRO
        user.
   ------------------------------------------------------------ */
-- connected as SCOTT
ROLLBACK;

/* OUTPUT:
Rollback complete.

(SCOTT's DELETE from Q21 is undone -- the 3 DEPTNO=10 rows
reappear in SCOTT.EMP. Releasing SCOTT's transaction also
releases the row lock, so WIPRO's blocked DELETE from Q22
immediately unblocks and completes:

  3 rows deleted.

WIPRO's session now shows the delete succeeded, because SCOTT's
rollback restored the rows and then WIPRO's DELETE was free to
remove them itself.)
*/


/* ------------------------------------------------------------
   Q24. In SCOTT user give a query on EMP using FOR UPDATE
        clause with WAIT 20 seconds? What happens?
   ------------------------------------------------------------ */
-- connected as SCOTT
SELECT * FROM emp WHERE deptno = 10 FOR UPDATE WAIT 20;

/* OUTPUT / EXPECTED BEHAVIOUR:
If no other session currently holds a lock on those rows, the
rows are returned immediately and locked for SCOTT's session
(other sessions cannot update/delete them until SCOTT commits
or rolls back).

If WIPRO's transaction from Q22/Q23 is still open and holding a
lock on the same rows, SCOTT's query waits up to 20 seconds for
the lock to be released. If WIPRO releases it within that
window, SCOTT's SELECT ... FOR UPDATE succeeds and returns the
rows, now locked by SCOTT. If 20 seconds pass with no release:

  ORA-30006: resource busy; acquire with WAIT timeout expired

FOR UPDATE WAIT n is the bounded alternative to the default
"wait forever" behaviour seen in Q22 -- it caps how long the
session will block on a locked row before giving up with an
error instead of hanging indefinitely.
*/


/* ------------------------------------------------------------
   Q25. In WIPRO User issue a ROLLBACK and now check in SCOTT
        user.
   ------------------------------------------------------------ */
-- connected as WIPRO
ROLLBACK;

/* OUTPUT:
Rollback complete.

(WIPRO's DELETE from Q23 is undone -- the DEPTNO=10 rows that
WIPRO deleted reappear in SCOTT.EMP. This also releases any
lock WIPRO was holding, so if SCOTT's FOR UPDATE WAIT 20 from
Q24 was still blocked, it now unblocks and returns the rows,
locked by SCOTT.)
*/


/* ------------------------------------------------------------
   Q26. ROLLBACK all the transactions in SCOTT and WIPRO
        Users.
   ------------------------------------------------------------ */
-- connected as SCOTT
ROLLBACK;
-- connected as WIPRO
ROLLBACK;

/* OUTPUT:
Rollback complete.
Rollback complete.

(clears any remaining open/uncommitted work and any locks still
held in both sessions, returning EMP to its last committed
state before this locking exercise began.)
*/
