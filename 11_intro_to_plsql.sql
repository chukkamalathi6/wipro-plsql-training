-- ===================================================================
-- Topic 11: Introduction to PL/SQL
-- ===================================================================

-- Q1. What is PL/SQL?
-- PL/SQL (Procedural Language/SQL) is Oracle's procedural extension
-- to SQL. It adds programming constructs -- variables, conditions,
-- loops, exception handling -- around plain SQL statements, letting
-- you write full programs (not just single queries) that run inside
-- the database.

-- Q2. Why PL/SQL instead of plain SQL?
-- Plain SQL problems solved by PL/SQL:
--   - SQL has no procedural logic  -> PL/SQL adds IF/LOOP/variables
--   - Each SQL statement is a separate round-trip to the database
--     -> PL/SQL blocks send a whole program in one round-trip
--   - No error handling in SQL     -> PL/SQL has EXCEPTION blocks
--   - No reusability                -> PL/SQL procedures/functions/
--                                      packages can be stored and reused

-- Q3. Basic PL/SQL block structure
-- A PL/SQL program is built from blocks with up to three sections:
--
--   DECLARE      -- optional: variables, constants, cursors
--     ...
--   BEGIN        -- mandatory: executable statements
--     ...
--   EXCEPTION    -- optional: error handling
--     ...
--   END;
--
-- Only the BEGIN...END section is required; a block with no
-- DECLARE and no EXCEPTION section is still valid.

-- Example: the simplest possible PL/SQL block
BEGIN
    DBMS_OUTPUT.PUT_LINE('Hello from PL/SQL');
END;
/

-- Output:
-- Hello from PL/SQL
-- PL/SQL procedure successfully completed.


-- Q4. Declaring and using variables
-- Variables are declared in the DECLARE section with a name and a
-- datatype, optionally initialized with := (the assignment operator).
DECLARE
    v_ename   VARCHAR2(20) := 'SMITH';
    v_salary  NUMBER(8,2)  := 800;
    v_hired   DATE         := SYSDATE;
BEGIN
    DBMS_OUTPUT.PUT_LINE('Name: ' || v_ename);
    DBMS_OUTPUT.PUT_LINE('Salary: ' || v_salary);
    DBMS_OUTPUT.PUT_LINE('Hired (today): ' || TO_CHAR(v_hired, 'DD-MON-YYYY'));
END;
/

-- Output:
-- Name: SMITH
-- Salary: 800
-- Hired (today): <current date>
-- PL/SQL procedure successfully completed.


-- Q5. %TYPE -- anchoring a variable to a column's datatype
-- Instead of hardcoding a datatype, %TYPE borrows it from an existing
-- column, so the variable stays in sync automatically if the column
-- definition ever changes.
DECLARE
    v_ename EMP.ENAME%TYPE;
BEGIN
    SELECT ename INTO v_ename FROM emp WHERE empno = 7369;
    DBMS_OUTPUT.PUT_LINE('Employee: ' || v_ename);
END;
/

-- Output:
-- Employee: SMITH
-- PL/SQL procedure successfully completed.


-- Q6. IF / ELSIF / ELSE -- conditional control
DECLARE
    v_sal NUMBER := 1200;
BEGIN
    IF v_sal > 3000 THEN
        DBMS_OUTPUT.PUT_LINE('High salary');
    ELSIF v_sal > 1000 THEN
        DBMS_OUTPUT.PUT_LINE('Medium salary');
    ELSE
        DBMS_OUTPUT.PUT_LINE('Low salary');
    END IF;
END;
/

-- Output:
-- Medium salary
-- PL/SQL procedure successfully completed.


-- Q7. Basic LOOP with EXIT
DECLARE
    v_counter NUMBER := 1;
BEGIN
    LOOP
        DBMS_OUTPUT.PUT_LINE('Counter = ' || v_counter);
        v_counter := v_counter + 1;
        EXIT WHEN v_counter > 5;
    END LOOP;
END;
/

-- Output:
-- Counter = 1
-- Counter = 2
-- Counter = 3
-- Counter = 4
-- Counter = 5
-- PL/SQL procedure successfully completed.


-- Q8. WHILE loop
DECLARE
    v_counter NUMBER := 1;
BEGIN
    WHILE v_counter <= 5 LOOP
        DBMS_OUTPUT.PUT_LINE('While Counter = ' || v_counter);
        v_counter := v_counter + 1;
    END LOOP;
END;
/

-- Output:
-- While Counter = 1
-- While Counter = 2
-- While Counter = 3
-- While Counter = 4
-- While Counter = 5
-- PL/SQL procedure successfully completed.


-- Q9. FOR loop (bounds are evaluated once, counter is implicit)
BEGIN
    FOR i IN 1..5 LOOP
        DBMS_OUTPUT.PUT_LINE('For Counter = ' || i);
    END LOOP;
END;
/

-- Output:
-- For Counter = 1
-- For Counter = 2
-- For Counter = 3
-- For Counter = 4
-- For Counter = 5
-- PL/SQL procedure successfully completed.


-- Q10. SELECT ... INTO -- pulling one row from SQL into PL/SQL variables
DECLARE
    v_ename VARCHAR2(20);
    v_sal   NUMBER;
BEGIN
    SELECT ename, sal INTO v_ename, v_sal
    FROM emp
    WHERE empno = 7839;

    DBMS_OUTPUT.PUT_LINE(v_ename || ' earns ' || v_sal);
END;
/

-- Output:
-- KING earns 5000
-- PL/SQL procedure successfully completed.
--
-- Note: SELECT...INTO must return EXACTLY one row. Zero rows raises
-- NO_DATA_FOUND; more than one row raises TOO_MANY_ROWS.


-- Q11. Basic exception handling
DECLARE
    v_ename VARCHAR2(20);
BEGIN
    SELECT ename INTO v_ename
    FROM emp
    WHERE empno = 9999;   -- does not exist

    DBMS_OUTPUT.PUT_LINE(v_ename);
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        DBMS_OUTPUT.PUT_LINE('No employee found with that empno.');
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Unexpected error: ' || SQLERRM);
END;
/

-- Output:
-- No employee found with that empno.
-- PL/SQL procedure successfully completed.


-- Q12. Enabling output in SQL*Plus / SQLcl
-- DBMS_OUTPUT.PUT_LINE only prints if server output is switched on
-- for the session:
SET SERVEROUTPUT ON;
-- Run this once per session before executing any block that uses
-- DBMS_OUTPUT.PUT_LINE, otherwise no text appears even though the
-- block completes successfully.
