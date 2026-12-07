
/*
=====================================================
PROJECT: ABC NATIONAL BANK
FILE: 01_Database_Setup.sql
PURPOSE: Create and verify project database
=====================================================
*/

-- STEP 1: CREATE DATABASE IF IT DOES NOT EXIST

IF DB_ID('ABC_National_Bank_Analytics') IS NULL
BEGIN
    CREATE DATABASE ABC_National_Bank_Analytics;
    PRINT 'Database created successfully.';
END
ELSE
BEGIN
    PRINT 'Database already exists.';
END;
GO


-- STEP 2: SELECT PROJECT DATABASE

USE ABC_National_Bank_Analytics;
GO


-- STEP 3: VERIFY DATABASE

SELECT
    DB_NAME() AS Current_Database,
    USER_NAME() AS Database_User,
    HAS_PERMS_BY_NAME(
        DB_NAME(), 'DATABASE', 'CREATE TABLE'
    ) AS Can_Create_Table;
GO


-- END OF DATABASE SETUP
