-- ===================================================================
-- Topic 01: Introduction to DBMS & RDBMS
-- ===================================================================

-- Q1. What is Data, Information, and a Database?
-- Data = raw unorganized facts (e.g. 85, 'Rahul', 2026-07-08)
-- Information = data organized with context (e.g. "Rahul scored 85 in SQL")
-- Database = an organized collection of related data, stored so it can
--            be easily accessed, managed, and updated.

-- Q2. What is a DBMS?
-- Software that manages creating, reading, updating, deleting, and
-- securing data (e.g. Oracle Database, MySQL, PostgreSQL, SQL Server).

-- Q3. File System vs DBMS
-- File System problems solved by a DBMS:
--   - Data redundancy      -> centralized storage
--   - Data inconsistency   -> single source of truth
--   - Difficult data access -> SQL for any query
--   - No concurrent access -> locking / multi-user support
--   - No security          -> logins, roles, permissions
--   - No crash recovery    -> transaction logs

-- Q4. Advantages of DBMS
--   - Data independence
--   - Reduced redundancy
--   - Data integrity via constraints
--   - Concurrent access
--   - Backup and recovery
--   - Security

-- Q5. What is an RDBMS?
-- A DBMS based on the Relational Model (E.F. Codd, 1970).
-- Data is organized into tables (relations) of rows and columns.
-- Examples: Oracle Database, MySQL, PostgreSQL, SQL Server.

-- Q6. Core RDBMS terms
-- Table / Relation   -> structured set of data in rows and columns
-- Row / Record       -> one complete entry
-- Column / Attribute -> one category of data for every row
-- Schema             -> structure/blueprint of the table

-- Q7. Keys
-- Primary Key   -> uniquely identifies each row, no NULL/duplicates
-- Candidate Key -> any column that could serve as primary key
-- Composite Key -> primary key made of more than one column
-- Foreign Key   -> column referencing another table's primary key
-- Unique Key    -> no duplicates, but allows one NULL

-- Example: creating two related tables using a foreign key
CREATE TABLE dept1 (
  deptno  NUMBER PRIMARY KEY,
  dname   VARCHAR2(30),
  loc     VARCHAR2(30)
);

CREATE TABLE emp1_normalized (
  empno   NUMBER PRIMARY KEY,
  ename   VARCHAR2(30),
  sal     NUMBER(8,2),
  deptno  NUMBER REFERENCES dept1(deptno)
);

-- Output:
-- Table DEPT1 created.
-- Table EMP1_NORMALIZED created.
