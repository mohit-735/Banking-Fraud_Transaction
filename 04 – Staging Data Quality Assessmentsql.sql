
/*
=========================================================
PROJECT: ABC NATIONAL BANK
FILE: 04_Staging_Data_Quality.sql

PURPOSE:
Perform data quality checks on all staging tables.

VALIDATIONS:
1. Duplicate IDs
2. Missing mandatory values
3. Invalid data and business rules
4. Foreign key relationships
5. Record count verification

=========================================================
*/

USE ABC_National_Bank_Analytics;
GO


-- STEP 1: DUPLICATE PRIMARY KEY VALIDATION

-- Customers
SELECT customer_id, COUNT(*) AS Duplicate_Count
FROM dbo.Stg_Customers
GROUP BY customer_id
HAVING COUNT(*) > 1;

-- Accounts
SELECT account_id, COUNT(*) AS Duplicate_Count
FROM dbo.Stg_Accounts
GROUP BY account_id
HAVING COUNT(*) > 1;

-- Transactions
SELECT transaction_id, COUNT(*) AS Duplicate_Count
FROM dbo.Stg_Transactions
GROUP BY transaction_id
HAVING COUNT(*) > 1;

-- Fraud Alerts
SELECT alert_id, COUNT(*) AS Duplicate_Count
FROM dbo.Stg_Fraud_Alerts
GROUP BY alert_id
HAVING COUNT(*) > 1;

-- Branches
SELECT branch_id, COUNT(*) AS Duplicate_Count
FROM dbo.Stg_Branches
GROUP BY branch_id
HAVING COUNT(*) > 1;

-- Channels
SELECT channel_id, COUNT(*) AS Duplicate_Count
FROM dbo.Stg_Channels
GROUP BY channel_id
HAVING COUNT(*) > 1;


-- STEP 2: MISSING MANDATORY VALUE VALIDATION

-- Customers
SELECT
    COUNT(*) AS Total_Customers,
    SUM(CASE WHEN customer_id IS NULL
        OR LTRIM(RTRIM(customer_id)) = ''
        THEN 1 ELSE 0 END) AS Missing_Customer_ID,
    SUM(CASE WHEN email IS NULL
        OR LTRIM(RTRIM(email)) = ''
        THEN 1 ELSE 0 END) AS Missing_Email
FROM dbo.Stg_Customers;

-- Accounts
SELECT
    COUNT(*) AS Total_Accounts,
    SUM(CASE WHEN account_id IS NULL
        OR LTRIM(RTRIM(account_id)) = ''
        THEN 1 ELSE 0 END) AS Missing_Account_ID,
    SUM(CASE WHEN customer_id IS NULL
        OR LTRIM(RTRIM(customer_id)) = ''
        THEN 1 ELSE 0 END) AS Missing_Customer_ID
FROM dbo.Stg_Accounts;

-- Transactions
SELECT
    COUNT(*) AS Total_Transactions,
    SUM(CASE WHEN transaction_id IS NULL
        OR LTRIM(RTRIM(transaction_id)) = ''
        THEN 1 ELSE 0 END) AS Missing_Transaction_ID,
    SUM(CASE WHEN account_id IS NULL
        OR LTRIM(RTRIM(account_id)) = ''
        THEN 1 ELSE 0 END) AS Missing_Account_ID,
    SUM(CASE WHEN amount IS NULL
        OR LTRIM(RTRIM(amount)) = ''
        THEN 1 ELSE 0 END) AS Missing_Amount
FROM dbo.Stg_Transactions;

-- Fraud Alerts
SELECT
    COUNT(*) AS Total_Alerts,
    SUM(CASE WHEN alert_id IS NULL
        OR LTRIM(RTRIM(alert_id)) = ''
        THEN 1 ELSE 0 END) AS Missing_Alert_ID,
    SUM(CASE WHEN transaction_id IS NULL
        OR LTRIM(RTRIM(transaction_id)) = ''
        THEN 1 ELSE 0 END) AS Missing_Transaction_ID
FROM dbo.Stg_Fraud_Alerts;


-- STEP 3: INVALID DATA AND BUSINESS RULE VALIDATION

-- 3.1 Invalid transaction amounts
SELECT *
FROM dbo.Stg_Transactions
WHERE TRY_CONVERT(DECIMAL(18,2), amount) IS NULL
   OR TRY_CONVERT(DECIMAL(18,2), amount) <= 0;


-- 3.2 Invalid transaction statuses
SELECT *
FROM dbo.Stg_Transactions
WHERE transaction_status NOT IN
('Success', 'Failed', 'Pending', 'Reversed')
   OR transaction_status IS NULL;


-- 3.3 Invalid customer ages
SELECT *
FROM dbo.Stg_Customers
WHERE TRY_CONVERT(INT, age) IS NULL
   OR TRY_CONVERT(INT, age) <= 0;


-- 3.4 Invalid customer dates
SELECT *
FROM dbo.Stg_Customers
WHERE customer_since IS NOT NULL
AND TRY_CONVERT(DATE, customer_since, 126) IS NULL;


-- 3.5 Invalid account opening dates
SELECT *
FROM dbo.Stg_Accounts
WHERE account_open_date IS NOT NULL
AND TRY_CONVERT(DATE, account_open_date, 126) IS NULL;


-- 3.6 Invalid transaction timestamps
SELECT *
FROM dbo.Stg_Transactions
WHERE transaction_timestamp IS NOT NULL
AND TRY_CONVERT(DATETIME2, transaction_timestamp, 126) IS NULL;


-- 3.7 Invalid fraud alert timestamps
SELECT *
FROM dbo.Stg_Fraud_Alerts
WHERE alert_timestamp IS NOT NULL
AND TRY_CONVERT(DATETIME2, alert_timestamp, 126) IS NULL;


-- STEP 4: FOREIGN KEY RELATIONSHIP VALIDATION

-- Accounts to Customers
SELECT COUNT(*) AS Invalid_Customer_References
FROM dbo.Stg_Accounts a
LEFT JOIN dbo.Stg_Customers c
    ON a.customer_id = c.customer_id
WHERE c.customer_id IS NULL;


-- Accounts to Branches
SELECT COUNT(*) AS Invalid_Account_Branches
FROM dbo.Stg_Accounts a
LEFT JOIN dbo.Stg_Branches b
    ON a.branch_id = b.branch_id
WHERE b.branch_id IS NULL;


-- Transactions to Accounts
SELECT COUNT(*) AS Invalid_Transaction_Accounts
FROM dbo.Stg_Transactions t
LEFT JOIN dbo.Stg_Accounts a
    ON t.account_id = a.account_id
WHERE a.account_id IS NULL;


-- Transactions to Branches
SELECT COUNT(*) AS Invalid_Transaction_Branches
FROM dbo.Stg_Transactions t
LEFT JOIN dbo.Stg_Branches b
    ON t.branch_id = b.branch_id
WHERE b.branch_id IS NULL;


-- Transactions to Channels
SELECT COUNT(*) AS Invalid_Transaction_Channels
FROM dbo.Stg_Transactions t
LEFT JOIN dbo.Stg_Channels c
    ON t.channel_id = c.channel_id
WHERE c.channel_id IS NULL;


-- Fraud Alerts to Transactions
SELECT COUNT(*) AS Invalid_Alert_Transactions
FROM dbo.Stg_Fraud_Alerts f
LEFT JOIN dbo.Stg_Transactions t
    ON f.transaction_id = t.transaction_id
WHERE t.transaction_id IS NULL;


-- STEP 5: FINAL STAGING RECORD COUNT

SELECT
    'Branches' AS Table_Name,
    COUNT(*) AS Total_Rows
FROM dbo.Stg_Branches

UNION ALL

SELECT 'Channels', COUNT(*)
FROM dbo.Stg_Channels

UNION ALL

SELECT 'Customers', COUNT(*)
FROM dbo.Stg_Customers

UNION ALL

SELECT 'Accounts', COUNT(*)
FROM dbo.Stg_Accounts

UNION ALL

SELECT 'Transactions', COUNT(*)
FROM dbo.Stg_Transactions

UNION ALL

SELECT 'Fraud_Alerts', COUNT(*)
FROM dbo.Stg_Fraud_Alerts;
GO


-- END OF STAGING DATA QUALITY ASSESSMENT
