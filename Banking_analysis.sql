
USE ABC_National_Bank_Analytics;
GO

SELECT
    DB_NAME() AS Current_Database;


GO


-- STEP 5.3.1: Diagnose schema creation issue

SELECT DB_NAME() AS Current_Database;
GO

/*SELECT
    name AS Existing_Schema
FROM sys.schemas
ORDER BY name;
GO */


-- STEP 5.3.1: Diagnose schema creation issue

SELECT DB_NAME() AS Current_Database;
GO

SELECT
    name AS Existing_Schema
FROM sys.schemas
ORDER BY name;
GO





USE ABC_National_Bank_Analytics;
GO

SELECT
    DB_NAME() AS Database_Name,
    USER_NAME() AS Database_User,
    HAS_PERMS_BY_NAME(
        DB_NAME(), 'DATABASE', 'CREATE TABLE'
    ) AS Can_Create_Table,
    HAS_PERMS_BY_NAME(
        'dbo', 'SCHEMA', 'ALTER'
    ) AS Can_Alter_DBO;
GO

-- Create staging tables


/* =====================================================
   
    - CREATE STAGING TABLES
   ===================================================== */

USE ABC_National_Bank_Analytics;
GO

-- 1. BRANCHES
IF OBJECT_ID('dbo.Stg_Branches', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.Stg_Branches
    (
        branch_id VARCHAR(100) NULL,
        branch_name VARCHAR(200) NULL,
        city VARCHAR(200) NULL,
        region VARCHAR(200) NULL,
        branch_type VARCHAR(100) NULL
    );
END;
GO

-- 2. CHANNELS
IF OBJECT_ID('dbo.Stg_Channels', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.Stg_Channels
    (
        channel_id VARCHAR(100) NULL,
        channel_name VARCHAR(200) NULL,
        channel_category VARCHAR(200) NULL
    );
END;
GO

-- 3. CUSTOMERS
IF OBJECT_ID('dbo.Stg_Customers', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.Stg_Customers
    (
        customer_id VARCHAR(100) NULL,
        first_name VARCHAR(200) NULL,
        last_name VARCHAR(200) NULL,
        age VARCHAR(50) NULL,
        city VARCHAR(200) NULL,
        occupation VARCHAR(200) NULL,
        customer_since VARCHAR(100) NULL,
        email VARCHAR(255) NULL,
        email_missing_flag VARCHAR(20) NULL,
        occupation_missing_flag VARCHAR(20) NULL
    );
END;
GO

-- 4. ACCOUNTS
IF OBJECT_ID('dbo.Stg_Accounts', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.Stg_Accounts
    (
        account_id VARCHAR(100) NULL,
        customer_id VARCHAR(100) NULL,
        account_type VARCHAR(100) NULL,
        account_open_date VARCHAR(100) NULL,
        account_status VARCHAR(100) NULL,
        branch_id VARCHAR(100) NULL
    );
END;
GO

-- 5. TRANSACTIONS
IF OBJECT_ID('dbo.Stg_Transactions', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.Stg_Transactions
    (
        transaction_id VARCHAR(100) NULL,
        account_id VARCHAR(100) NULL,
        transaction_timestamp VARCHAR(100) NULL,
        transaction_type VARCHAR(100) NULL,
        channel_id VARCHAR(100) NULL,
        branch_id VARCHAR(100) NULL,
        amount VARCHAR(100) NULL,
        currency VARCHAR(20) NULL,
        transaction_status VARCHAR(100) NULL,
        counterparty_id VARCHAR(100) NULL,
        device_id VARCHAR(100) NULL
    );
END;
GO

-- 6. FRAUD ALERTS
IF OBJECT_ID('dbo.Stg_Fraud_Alerts', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.Stg_Fraud_Alerts
    (
        alert_id VARCHAR(100) NULL,
        transaction_id VARCHAR(100) NULL,
        alert_timestamp VARCHAR(100) NULL,
        alert_type VARCHAR(100) NULL,
        risk_level VARCHAR(100) NULL,
        alert_status VARCHAR(100) NULL,
        review_outcome VARCHAR(100) NULL
    );
END;
GO

PRINT 'Staging table deployment completed.';
GO




/* STEP 5.3 - STAGING TABLE VALIDATION */

SELECT
    s.name AS Schema_Name,
    t.name AS Table_Name,
    COUNT(c.column_id) AS Total_Columns
FROM sys.tables AS t
INNER JOIN sys.schemas AS s
    ON t.schema_id = s.schema_id
INNER JOIN sys.columns AS c
    ON t.object_id = c.object_id
WHERE s.name = 'dbo'
  AND t.name LIKE 'Stg[_]%'
GROUP BY
    s.name,
    t.name
ORDER BY
    t.name;
GO



-- =====================================================
-- STEP 2: STAGING TABLE ROW COUNT RECONCILIATION
-- Objective: Verify successful CSV data ingestion
-- =====================================================

USE ABC_National_Bank_Analytics;
GO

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



USE ABC_National_Bank_Analytics;
GO

SELECT
    s.name AS Schema_Name,
    t.name AS Table_Name,
    SUM(p.rows) AS Row_Count
FROM sys.tables t
JOIN sys.schemas s
    ON t.schema_id = s.schema_id
JOIN sys.partitions p
    ON t.object_id = p.object_id
WHERE p.index_id IN (0, 1)
GROUP BY s.name, t.name
ORDER BY Row_Count DESC;
GO


-- STEP 3A: CHECK IMPORTED TABLE STRUCTURES

SELECT
    TABLE_NAME,
    COLUMN_NAME,
    DATA_TYPE,
    ORDINAL_POSITION
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME IN (
    'branches_cleaned',
    'channels_cleaned',
    'customers_cleaned',
    'accounts_cleaned',
    'transactions_cleaned',
    'fraud_alerts_cleaned'
)
ORDER BY TABLE_NAME, ORDINAL_POSITION;


USE ABC_National_Bank_Analytics;
GO

-- 1. Load Branches
INSERT INTO dbo.Stg_Branches
(branch_id, branch_name, city, region, branch_type)
SELECT
branch_id, branch_name, city, region, branch_type
FROM dbo.branches_cleaned;


-- 2. Load Channels
INSERT INTO dbo.Stg_Channels
(channel_id, channel_name, channel_category)
SELECT
channel_id, channel_name, channel_category
FROM dbo.channels_cleaned;


-- 3. Load Customers
INSERT INTO dbo.Stg_Customers
(customer_id, first_name, last_name, age, city,
 occupation, customer_since, email,
 email_missing_flag, occupation_missing_flag)
SELECT
customer_id, first_name, last_name,
CAST(age AS VARCHAR(50)), city, occupation,
CONVERT(VARCHAR(100), customer_since, 126),
email,
CAST(email_missing_flag AS VARCHAR(20)),
CAST(occupation_missing_flag AS VARCHAR(20))
FROM dbo.customers_cleaned;


-- 4. Load Accounts
INSERT INTO dbo.Stg_Accounts
(account_id, customer_id, account_type,
 account_open_date, account_status, branch_id)
SELECT
account_id, customer_id, account_type,
CONVERT(VARCHAR(100), account_open_date, 126),
account_status, branch_id
FROM dbo.accounts_cleaned;


-- 5. Load Transactions
INSERT INTO dbo.Stg_Transactions
(transaction_id, account_id, transaction_timestamp,
 transaction_type, channel_id, branch_id, amount,
 currency, transaction_status, counterparty_id, device_id)
SELECT
transaction_id, account_id,
CONVERT(VARCHAR(100), transaction_timestamp, 126),
transaction_type, channel_id, branch_id,
CAST(amount AS VARCHAR(100)), currency,
transaction_status, counterparty_id, device_id
FROM dbo.transactions_cleaned;


-- 6. Load Fraud Alerts
INSERT INTO dbo.Stg_Fraud_Alerts
(alert_id, transaction_id, alert_timestamp,
 alert_type, risk_level, alert_status, review_outcome)
SELECT
alert_id, transaction_id,
CONVERT(VARCHAR(100), alert_timestamp, 126),
alert_type, risk_level, alert_status, review_outcome
FROM dbo.fraud_alerts_cleaned;
GO




SELECT 'Branches' AS Table_Name, COUNT(*) AS Total_Rows
FROM dbo.Stg_Branches

UNION ALL

SELECT 'Channels', COUNT(*) FROM dbo.Stg_Channels

UNION ALL

SELECT 'Customers', COUNT(*) FROM dbo.Stg_Customers

UNION ALL

SELECT 'Accounts', COUNT(*) FROM dbo.Stg_Accounts

UNION ALL

SELECT 'Transactions', COUNT(*) FROM dbo.Stg_Transactions

UNION ALL

SELECT 'Fraud Alerts', COUNT(*) FROM dbo.Stg_Fraud_Alerts;



-- STEP 4.1: PRIMARY KEY DUPLICATE CHECK

SELECT customer_id, COUNT(*) AS Duplicate_Count
FROM dbo.Stg_Customers
GROUP BY customer_id
HAVING COUNT(*) > 1;

SELECT account_id, COUNT(*) AS Duplicate_Count
FROM dbo.Stg_Accounts
GROUP BY account_id
HAVING COUNT(*) > 1;

SELECT transaction_id, COUNT(*) AS Duplicate_Count
FROM dbo.Stg_Transactions
GROUP BY transaction_id
HAVING COUNT(*) > 1;

SELECT alert_id, COUNT(*) AS Duplicate_Count
FROM dbo.Stg_Fraud_Alerts
GROUP BY alert_id
HAVING COUNT(*) > 1;

SELECT branch_id, COUNT(*) AS Duplicate_Count
FROM dbo.Stg_Branches
GROUP BY branch_id
HAVING COUNT(*) > 1;

SELECT channel_id, COUNT(*) AS Duplicate_Count
FROM dbo.Stg_Channels
GROUP BY channel_id
HAVING COUNT(*) > 1;





-- STEP 4.2: MISSING VALUE CHECK

-- 1. Customers
SELECT
    COUNT(*) AS Total_Customers,
    SUM(CASE WHEN customer_id IS NULL OR LTRIM(RTRIM(customer_id)) = '' THEN 1 ELSE 0 END) AS Missing_Customer_ID,
    SUM(CASE WHEN email IS NULL OR LTRIM(RTRIM(email)) = '' THEN 1 ELSE 0 END) AS Missing_Email
FROM dbo.Stg_Customers;


-- 2. Accounts
SELECT
    COUNT(*) AS Total_Accounts,
    SUM(CASE WHEN account_id IS NULL OR LTRIM(RTRIM(account_id)) = '' THEN 1 ELSE 0 END) AS Missing_Account_ID,
    SUM(CASE WHEN customer_id IS NULL OR LTRIM(RTRIM(customer_id)) = '' THEN 1 ELSE 0 END) AS Missing_Customer_ID
FROM dbo.Stg_Accounts;


-- 3. Transactions
SELECT
    COUNT(*) AS Total_Transactions,
    SUM(CASE WHEN transaction_id IS NULL OR LTRIM(RTRIM(transaction_id)) = '' THEN 1 ELSE 0 END) AS Missing_Transaction_ID,
    SUM(CASE WHEN account_id IS NULL OR LTRIM(RTRIM(account_id)) = '' THEN 1 ELSE 0 END) AS Missing_Account_ID,
    SUM(CASE WHEN amount IS NULL OR LTRIM(RTRIM(amount)) = '' THEN 1 ELSE 0 END) AS Missing_Amount
FROM dbo.Stg_Transactions;


-- 4. Fraud Alerts
SELECT
    COUNT(*) AS Total_Alerts,
    SUM(CASE WHEN alert_id IS NULL OR LTRIM(RTRIM(alert_id)) = '' THEN 1 ELSE 0 END) AS Missing_Alert_ID,
    SUM(CASE WHEN transaction_id IS NULL OR LTRIM(RTRIM(transaction_id)) = '' THEN 1 ELSE 0 END) AS Missing_Transaction_ID
FROM dbo.Stg_Fraud_Alerts;




-- STEP 4.3: FOREIGN KEY VALIDATION

-- 1. Accounts to Customers
SELECT COUNT(*) AS Invalid_Customer_References
FROM dbo.Stg_Accounts a
LEFT JOIN dbo.Stg_Customers c
    ON a.customer_id = c.customer_id
WHERE c.customer_id IS NULL;


-- 2. Accounts to Branches
SELECT COUNT(*) AS Invalid_Account_Branches
FROM dbo.Stg_Accounts a
LEFT JOIN dbo.Stg_Branches b
    ON a.branch_id = b.branch_id
WHERE b.branch_id IS NULL;


-- 3. Transactions to Accounts
SELECT COUNT(*) AS Invalid_Transaction_Accounts
FROM dbo.Stg_Transactions t
LEFT JOIN dbo.Stg_Accounts a
    ON t.account_id = a.account_id
WHERE a.account_id IS NULL;


-- 4. Transactions to Branches
SELECT COUNT(*) AS Invalid_Transaction_Branches
FROM dbo.Stg_Transactions t
LEFT JOIN dbo.Stg_Branches b
    ON t.branch_id = b.branch_id
WHERE b.branch_id IS NULL;


-- 5. Transactions to Channels
SELECT COUNT(*) AS Invalid_Transaction_Channels
FROM dbo.Stg_Transactions t
LEFT JOIN dbo.Stg_Channels c
    ON t.channel_id = c.channel_id
WHERE c.channel_id IS NULL;


-- 6. Fraud Alerts to Transactions
SELECT COUNT(*) AS Invalid_Alert_Transactions
FROM dbo.Stg_Fraud_Alerts f
LEFT JOIN dbo.Stg_Transactions t
    ON f.transaction_id = t.transaction_id
WHERE t.transaction_id IS NULL;




-- Business Purpose:
-- Analyze monthly transaction trends and compare
-- each month with the previous month.

WITH MonthlyTransactionSummary AS
(
    SELECT
        DATEFROMPARTS(
            YEAR(transaction_timestamp),
            MONTH(transaction_timestamp),
            1
        ) AS MonthStart,

        COUNT(*) AS TotalTransactions,
        SUM(amount) AS TotalTransactionValue

    FROM dbo.Transactions

    GROUP BY
        YEAR(transaction_timestamp),
        MONTH(transaction_timestamp)
),

MonthlyTrendComparison AS
(
    SELECT
        MonthStart,
        TotalTransactions,
        TotalTransactionValue,

        LAG(TotalTransactions) OVER (
            ORDER BY MonthStart
        ) AS PreviousMonthTransactions,

        LAG(TotalTransactionValue) OVER (
            ORDER BY MonthStart
        ) AS PreviousMonthValue

    FROM MonthlyTransactionSummary
)

SELECT
    MonthStart,
    TotalTransactions,
    TotalTransactionValue,
    PreviousMonthTransactions,
    PreviousMonthValue,

    TotalTransactions - PreviousMonthTransactions
        AS TransactionCountChange,

    TotalTransactionValue - PreviousMonthValue
        AS TransactionValueChange

FROM MonthlyTrendComparison
ORDER BY MonthStart;
