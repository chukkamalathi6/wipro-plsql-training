-- ===================================================================
-- Topic 02: Normalization
-- ===================================================================

-- Q1. Observe the structure of a given EMPLOYEE table as below and
-- suggest if this table can be further normalized:
-- EMPNO, ENAME, SAL, DEPTNO, DNAME, LOC
-- Explain what normal form this table is and how to make it into
-- the next normal form.

-- Unnormalized version (1NF, but not 2NF/3NF):
CREATE TABLE employee1 (
  empno    NUMBER,
  ename    VARCHAR2(30),
  sal      NUMBER(8,2),
  deptno   NUMBER,
  dname    VARCHAR2(30),
  loc      VARCHAR2(30)
);

INSERT INTO employee1 VALUES (101,'Anand',45000,10,'Sales','Hyderabad');
INSERT INTO employee1 VALUES (102,'Priya',52000,10,'Sales','Hyderabad');
INSERT INTO employee1 VALUES (103,'Ravi',48000,20,'IT','Bangalore');
COMMIT;

SELECT * FROM employee1;

-- Output:
-- EMPNO ENAME  SAL    DEPTNO DNAME  LOC
-- 101   Anand  45000  10     Sales  Hyderabad
-- 102   Priya  52000  10     Sales  Hyderabad
-- 103   Ravi   48000  20     IT     Bangalore

-- Problem: DNAME and LOC depend on DEPTNO, not on EMPNO (the primary
-- key) -> a transitive dependency. Violates 3NF (table is only in 1NF).
-- Update anomaly demo: moving the Sales dept requires updating EVERY
-- row that belongs to dept 10, instead of updating it once.

-- Fix: decompose into two tables (normalize to 3NF)
CREATE TABLE dept1 (
  deptno  NUMBER PRIMARY KEY,
  dname   VARCHAR2(30),
  loc     VARCHAR2(30)
);
INSERT INTO dept1 VALUES (10,'Sales','Hyderabad');
INSERT INTO dept1 VALUES (20,'IT','Bangalore');

CREATE TABLE emp1_normalized (
  empno   NUMBER PRIMARY KEY,
  ename   VARCHAR2(30),
  sal     NUMBER(8,2),
  deptno  NUMBER REFERENCES dept1(deptno)
);
INSERT INTO emp1_normalized VALUES (101,'Anand',45000,10);
INSERT INTO emp1_normalized VALUES (102,'Priya',52000,10);
INSERT INTO emp1_normalized VALUES (103,'Ravi',48000,20);
COMMIT;

SELECT e.empno, e.ename, e.sal, d.dname, d.loc
FROM emp1_normalized e JOIN dept1 d ON e.deptno = d.deptno;

-- Output:
-- EMPNO ENAME  SAL    DNAME  LOC
-- 101   Anand  45000  Sales  Hyderabad
-- 102   Priya  52000  Sales  Hyderabad
-- 103   Ravi   48000  IT     Bangalore
-- (Now DNAME/LOC only needs updating once, in DEPT1.)


-- ===================================================================

-- Q2. Observe the structure of a given STUDENT table as below and
-- suggest if this table can be further normalized:
-- ROLLNO, NAME, AGE, EXAM, MARKS, GRADE
-- Explain what normal form this table is and how to make it into
-- the next normal form.

CREATE TABLE student1 (
  rollno NUMBER,
  name   VARCHAR2(30),
  age    NUMBER,
  exam   VARCHAR2(30),
  marks  NUMBER,
  grade  VARCHAR2(2)
);

INSERT INTO student1 VALUES (1,'Kiran',20,'SQL',85,'A');
INSERT INTO student1 VALUES (1,'Kiran',20,'PLSQL',78,'B');
INSERT INTO student1 VALUES (2,'Meena',21,'SQL',92,'A');
COMMIT;

SELECT * FROM student1;

-- Output:
-- ROLLNO NAME   AGE EXAM   MARKS GRADE
-- 1      Kiran  20  SQL    85    A
-- 1      Kiran  20  PLSQL  78    B
-- 2      Meena  21  SQL    92    A

-- Problem: NAME and AGE repeat for every exam a student takes
-- (redundancy), and GRADE depends on MARKS, not directly on the
-- composite key (ROLLNO, EXAM) -> a transitive dependency.
-- This table is in 1NF but not 2NF/3NF.

-- Fix: split student details from exam results (normalize to 3NF)
CREATE TABLE student_details (
  rollno NUMBER PRIMARY KEY,
  name   VARCHAR2(30),
  age    NUMBER
);
INSERT INTO student_details VALUES (1,'Kiran',20);
INSERT INTO student_details VALUES (2,'Meena',21);

CREATE TABLE student_results (
  rollno NUMBER REFERENCES student_details(rollno),
  exam   VARCHAR2(30),
  marks  NUMBER,
  grade  VARCHAR2(2),
  PRIMARY KEY (rollno, exam)
);
INSERT INTO student_results VALUES (1,'SQL',85,'A');
INSERT INTO student_results VALUES (1,'PLSQL',78,'B');
INSERT INTO student_results VALUES (2,'SQL',92,'A');
COMMIT;

SELECT d.rollno, d.name, d.age, r.exam, r.marks, r.grade
FROM student_details d JOIN student_results r ON d.rollno = r.rollno;

-- Output:
-- ROLLNO NAME   AGE EXAM   MARKS GRADE
-- 1      Kiran  20  SQL    85    A
-- 1      Kiran  20  PLSQL  78    B
-- 2      Meena  21  SQL    92    A
-- (NAME/AGE now stored once per student, not once per exam row.)


-- ===================================================================

-- Q3. Observe the structure of a given EMPLOYEE table and suggest
-- what kind of problem this table has and how to solve it:
-- EMPNO, PROJECT_NO, NO_OF_DAYS, CUSTOMERNAME
-- In the above table EMPNO and PROJECT_NO together are a composite
-- primary key.

CREATE TABLE emp_project (
  empno        NUMBER,
  project_no   NUMBER,
  no_of_days   NUMBER,
  customername VARCHAR2(30),
  PRIMARY KEY (empno, project_no)
);

INSERT INTO emp_project VALUES (101,1,10,'Acme Corp');
INSERT INTO emp_project VALUES (101,2,5,'Globex Inc');
INSERT INTO emp_project VALUES (102,1,8,'Acme Corp');
COMMIT;

SELECT * FROM emp_project;

-- Output:
-- EMPNO PROJECT_NO NO_OF_DAYS CUSTOMERNAME
-- 101   1          10         Acme Corp
-- 101   2          5          Globex Inc
-- 102   1          8          Acme Corp

-- Problem: CUSTOMERNAME depends only on PROJECT_NO, not on the full
-- composite key (EMPNO, PROJECT_NO) -> a partial dependency.
-- This violates 2NF (redundant: 'Acme Corp' repeats for every
-- employee on project 1; renaming the customer means updating
-- multiple rows).

-- Fix: separate project/customer info from the employee-project link
CREATE TABLE project1 (
  project_no   NUMBER PRIMARY KEY,
  customername VARCHAR2(30)
);
INSERT INTO project1 VALUES (1,'Acme Corp');
INSERT INTO project1 VALUES (2,'Globex Inc');

CREATE TABLE emp_project_normalized (
  empno       NUMBER,
  project_no  NUMBER REFERENCES project1(project_no),
  no_of_days  NUMBER,
  PRIMARY KEY (empno, project_no)
);
INSERT INTO emp_project_normalized VALUES (101,1,10);
INSERT INTO emp_project_normalized VALUES (101,2,5);
INSERT INTO emp_project_normalized VALUES (102,1,8);
COMMIT;

SELECT ep.empno, ep.project_no, ep.no_of_days, p.customername
FROM emp_project_normalized ep JOIN project1 p ON ep.project_no = p.project_no;

-- Output:
-- EMPNO PROJECT_NO NO_OF_DAYS CUSTOMERNAME
-- 101   1          10         Acme Corp
-- 101   2          5          Globex Inc
-- 102   1          8          Acme Corp
-- (CUSTOMERNAME now stored once per project, in PROJECT1.)
