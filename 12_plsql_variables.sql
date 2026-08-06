-- ===================================================================
-- Topic 12: Declaring PL/SQL Variables
-- ===================================================================

-- Q1. What is an identifier?
-- An identifier is the name given to a PL/SQL variable, constant,
-- cursor, procedure, or other object. Rules:
--   - Must start with a letter
--   - Can contain letters, digits, underscore (_), $, #
--   - Max 30 characters (128 in newer Oracle versions)
--   - Not case-sensitive (v_Sal and v_sal are the same identifier)
--   - Cannot be a reserved word (e.g. BEGIN, SELECT, END)

-- Q2. Basic variable declaration syntax
-- identifier  datatype [NOT NULL] [:= | DEFAULT initial_value];
--
-- Examples:
DECLARE
    v_ename     VARCHAR2(20);              -- no initial value, starts NULL
    v_sal       NUMBER(8,2) := 0;           -- initialized with :=
    v_hiredate  DATE DEFAULT SYSDATE;       -- initialized with DEFAULT
    v_active    BOOLEAN NOT NULL := TRUE;   -- NOT NULL requires an initial value
BEGIN
    DBMS_OUTPUT.PUT_LINE('v_ename is initially NULL: ' ||
        CASE WHEN v_ename IS NULL THEN 'TRUE' ELSE 'FALSE' END);
    DBMS_OUTPUT.PUT_LINE('v_sal = ' || v_sal);
    DBMS_OUTPUT.PUT_LINE('v_hiredate = ' || TO_CHAR(v_hiredate, 'DD-MON-YYYY'));
END;
/

-- Output:
-- v_ename is initially NULL: TRUE
-- v_sal = 0
-- v_hiredate = <current date>
-- PL/SQL procedure successfully completed.


-- Q3. Common scalar datatypes
-- NUMBER(p,s)     -- numeric, p = precision (total digits), s = scale (decimals)
-- VARCHAR2(size)  -- variable-length character string, up to 32767 bytes
-- CHAR(size)      -- fixed-length character string, blank-padded
-- DATE            -- calendar date and time (day precision by default)
-- BOOLEAN         -- TRUE, FALSE, or NULL (PL/SQL only -- no SQL column type)
-- LONG / CLOB / BLOB -- large text / binary objects

DECLARE
    v_id     NUMBER(4);
    v_name   VARCHAR2(30);
    v_grade  CHAR(1);
    v_today  DATE := SYSDATE;
    v_passed BOOLEAN;
BEGIN
    v_id     := 101;
    v_name   := 'ANITA';
    v_grade  := 'A';
    v_passed := TRUE;

    DBMS_OUTPUT.PUT_LINE(v_id || ' - ' || v_name || ' - Grade ' || v_grade);
END;
/

-- Output:
-- 101 - ANITA - Grade A
-- PL/SQL procedure successfully completed.


-- Q4. %TYPE and %ROWTYPE
-- %TYPE anchors a variable's datatype to a column (or another
-- variable), so it always matches even if the source changes.
-- %ROWTYPE declares a record that mirrors an entire row's structure,
-- with one field per column in the table.

DECLARE
    v_ename  emp.ename%TYPE;      -- matches EMP.ENAME's exact datatype
    v_emprow emp%ROWTYPE;         -- one field per EMP column
BEGIN
    SELECT ename INTO v_ename FROM emp WHERE empno = 7369;
    DBMS_OUTPUT.PUT_LINE('Ename via %TYPE: ' || v_ename);

    SELECT * INTO v_emprow FROM emp WHERE empno = 7369;
    DBMS_OUTPUT.PUT_LINE('Ename via %ROWTYPE: ' || v_emprow.ename ||
                          ', Sal: ' || v_emprow.sal);
END;
/

-- Output:
-- Ename via %TYPE: SMITH
-- Ename via %ROWTYPE: SMITH, Sal: 800
-- PL/SQL procedure successfully completed.


-- Q5. Constants and literals
-- A constant is declared with the CONSTANT keyword and must be
-- initialized at declaration; its value cannot change afterward.
-- A literal is a fixed value written directly in code (a number,
-- string, date, or boolean) rather than stored in a variable.

DECLARE
    c_tax_rate CONSTANT NUMBER(3,2) := 0.18;   -- constant
    v_price    NUMBER := 500;                   -- 500 is a numeric literal
    v_label    VARCHAR2(20) := 'Total: ';        -- 'Total: ' is a string literal
BEGIN
    DBMS_OUTPUT.PUT_LINE(v_label || (v_price + v_price * c_tax_rate));
END;
/

-- Output:
-- Total: 590
-- PL/SQL procedure successfully completed.
--
-- Trying to reassign c_tax_rate (e.g. c_tax_rate := 0.20;) would
-- raise: PLS-00363: expression 'C_TAX_RATE' cannot be used as an
-- assignment target


-- Q6. Operators in PL/SQL
-- Arithmetic : +  -  *  /  **  (exponent)
-- Comparison : =  !=  <>  <  >  <=  >=
-- Logical    : AND  OR  NOT
-- Concatenation : ||
-- Special    : BETWEEN, IN, LIKE, IS NULL

DECLARE
    v_a NUMBER := 10;
    v_b NUMBER := 3;
BEGIN
    DBMS_OUTPUT.PUT_LINE('Sum: '        || (v_a + v_b));
    DBMS_OUTPUT.PUT_LINE('Difference: ' || (v_a - v_b));
    DBMS_OUTPUT.PUT_LINE('Product: '    || (v_a * v_b));
    DBMS_OUTPUT.PUT_LINE('Quotient: '   || (v_a / v_b));
    DBMS_OUTPUT.PUT_LINE('Power: '      || (v_a ** v_b));
    DBMS_OUTPUT.PUT_LINE('Is a > b: '   ||
        CASE WHEN v_a > v_b THEN 'TRUE' ELSE 'FALSE' END);
END;
/

-- Output:
-- Sum: 13
-- Difference: 7
-- Product: 30
-- Quotient: 3.33333333333333333333333333333333333333
-- Power: 1000
-- Is a > b: TRUE
-- PL/SQL procedure successfully completed.


-- Q7. Scope of variables
-- A variable declared in an outer block is visible to any nested
-- inner block. A variable declared in an inner block is NOT visible
-- outside that block, and a same-named inner variable temporarily
-- hides (shadows) the outer one within the inner block.

DECLARE
    v_msg VARCHAR2(30) := 'Outer value';
BEGIN
    DBMS_OUTPUT.PUT_LINE('Before inner block: ' || v_msg);

    DECLARE
        v_msg VARCHAR2(30) := 'Inner value';   -- shadows outer v_msg
    BEGIN
        DBMS_OUTPUT.PUT_LINE('Inside inner block: ' || v_msg);
    END;

    DBMS_OUTPUT.PUT_LINE('After inner block: ' || v_msg);
END;
/

-- Output:
-- Before inner block: Outer value
-- Inside inner block: Inner value
-- After inner block: Outer value
-- PL/SQL procedure successfully completed.
