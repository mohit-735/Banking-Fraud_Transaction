
/*
=====================================================
PROJECT: ABC NATIONAL BANK
FILE: 03_Data_Import_Validation.sql
PURPOSE: Validate CSV imports and staging loads
=====================================================
*/

USE ABC_National_Bank_Analytics;
GO


-- STEP 1: VALIDATE IMPORTED CSV TABLES

SELECT
    'Branches' AS Table_Name,
    COUNT(*) AS Actual_Rows,
    20 AS Expected_Rows
FROM dbo.branches_cleaned

UNION ALL

SELECT 'Channels', COUNT(*), 5
FROM dbo.channels_cleaned

UNION ALL

SELECT 'Customers', COUNT(*), 5000
FROM dbo.customers_cleaned

UNION ALL

SELECT 'Accounts', COUNT(*), 7500
FROM dbo.accounts_cleaned

UNION ALL

SELECT 'Transactions', COUNT(*), 100000
FROM dbo.transactions_cleaned

UNION ALL

SELECT 'Fraud_Alerts', COUNT(*), 2500
FROM dbo.fraud_alerts_cleaned;
GO


-- STEP 2: VALIDATE STAGING TABLE RECORD COUNTS

SELECT
    'Branches' AS Table_Name,
    COUNT(*) AS Actual_Rows,
    20 AS Expected_Rows
FROM dbo.Stg_Branches

UNION ALL

SELECT 'Channels', COUNT(*), 5
FROM dbo.Stg_Channels

UNION ALL

SELECT 'Customers', COUNT(*), 5000
FROM dbo.Stg_Customers

UNION ALL

SELECT 'Accounts', COUNT(*), 7500
FROM dbo.Stg_Accounts

UNION ALL

SELECT 'Transactions', COUNT(*), 100000
FROM dbo.Stg_Transactions

UNION ALL

SELECT 'Fraud_Alerts', COUNT(*), 2500
FROM dbo.Stg_Fraud_Alerts;
GO


-- STEP 3: CHECK TOTAL STAGING RECORDS

SELECT
    (SELECT COUNT(*) FROM dbo.Stg_Branches) +
    (SELECT COUNT(*) FROM dbo.Stg_Channels) +
    (SELECT COUNT(*) FROM dbo.Stg_Customers) +
    (SELECT COUNT(*) FROM dbo.Stg_Accounts) +
    (SELECT COUNT(*) FROM dbo.Stg_Transactions) +
    (SELECT COUNT(*) FROM dbo.Stg_Fraud_Alerts)
    AS Total_Staging_Records;
GO


-- END OF IMPORT VALIDATION
