# wipro-plsql-training

SQL & PL/SQL practice queries — Wipro PBL training

## Contents

| File | Topic |
|---|---|
| 01_dbms_rdbms.sql | Introduction to DBMS & RDBMS |
| 02_normalization.sql | Normalization (1NF, 2NF, 3NF) |
| 03_select_where.sql | Retrieving Data using SELECT, Restricting & Sorting Data |
| 04_functions.sql | Single-Row Functions |
| 05_group_functions.sql | Group Functions & Aggregation |
| 06_set_operators.sql | Set Operators (UNION, UNION ALL) |
| 07_joins.sql | Joins (Natural, Equi, Self, Outer, Non-Equi) |
| 08_subqueries.sql | Sub Queries, Correlated Sub Queries, Inline Views, WITH Clause |
| 09_ddl_statements.sql | Using DDL Statements to Create and Manage Tables |
| 10_dml_statements.sql | Manipulating Data — INSERT, UPDATE, DELETE, MERGE, Locking |
| 11_intro_to_plsql.sql | Introduction to PL/SQL — blocks, variables, control structures, exceptions |
| 12_plsql_variables.sql | Declaring PL/SQL Variables — identifiers, datatypes, %TYPE/%ROWTYPE, constants, operators, scope |
| 13_writing_executable_statements.sql | Writing Executable Statements — lexical units, SQL functions, conversions, nested blocks, sequences |

Each file contains the assignment question as a comment, followed by the SQL query and sample output.

## Setup

Files 04 through 13 use the standard EMP / DEPT sample tables, created at the top of 03_select_where.sql. Run that file first if starting from scratch.

Files 09 (DDL) and 10 (DML) also create their own additional tables (dept1, emp1, emp2, emp3, emp_test, etc.) as part of the exercises themselves — those are created inline within each file, no separate setup needed.
## Tools Used

- Oracle Database 23ai Free
- SQL*Plus
