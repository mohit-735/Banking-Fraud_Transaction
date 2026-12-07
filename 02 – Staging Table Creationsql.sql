
/*
=====================================================
PROJECT: ABC NATIONAL BANK
FILE: 02_Staging_Table_Creation.sql
PURPOSE: Create six staging tables
=====================================================
*/

USE ABC_National_Bank_Analytics;
GO


-- 1. BRANCHES STAGING TABLE

IF OBJECT_ID('dbo.Stg_Branches', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.Stg_Branches
    (
        branch_id VARCHAR(100),
        branch_name VARCHAR(200),
        city VARCHAR(200),
        region VARCHAR(200),
        branch_type VARCHAR(100)
    );
END;
GO


-- 2. CHANNELS STAGING TABLE

IF OBJECT_ID('dbo.Stg_Channels', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.Stg_Channels
    (
        channel_id VARCHAR(100),
        channel_name VARCHAR(200),
        channel_category VARCHAR(200)
    );
END;
GO


-- 3. CUSTOMERS STAGING TABLE

IF OBJECT_ID('dbo.Stg_Customers', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.Stg_Customers
    (
        customer_id VARCHAR(100),
        first_name VARCHAR(200),
        last_name VARCHAR(200),
        age VARCHAR(50),
        city VARCHAR(200),
        occupation VARCHAR(200),
        customer_since VARCHAR(100),
        email VARCHAR(255),
        email_missing_flag VARCHAR(20),
        occupation_missing_flag VARCHAR(20)
    );
END;
GO


-- 4. ACCOUNTS STAGING TABLE

IF OBJECT_ID('dbo.Stg_Accounts', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.Stg_Accounts
    (
        account_id VARCHAR(100),
        customer_id VARCHAR(100),
        account_type VARCHAR(100),
        account_open_date VARCHAR(100),
        account_status VARCHAR(100),
        branch_id VARCHAR(100)
    );
END;
GO


-- 5. TRANSACTIONS STAGING TABLE

IF OBJECT_ID('dbo.Stg_Transactions', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.Stg_Transactions
    (
        transaction_id VARCHAR(100),
        account_id VARCHAR(100),
        transaction_timestamp VARCHAR(100),
        transaction_type VARCHAR(100),
        channel_id VARCHAR(100),
        branch_id VARCHAR(100),
        amount VARCHAR(100),
        currency VARCHAR(20),
        transaction_status VARCHAR(100),
        counterparty_id VARCHAR(100),
        device_id VARCHAR(100)
    );
END;
GO


-- 6. FRAUD ALERTS STAGING TABLE

IF OBJECT_ID('dbo.Stg_Fraud_Alerts', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.Stg_Fraud_Alerts
    (
        alert_id VARCHAR(100),
        transaction_id VARCHAR(100),
        alert_timestamp VARCHAR(100),
        alert_type VARCHAR(100),
        risk_level VARCHAR(100),
        alert_status VARCHAR(100),
        review_outcome VARCHAR(100)
    );
END;
GO


-- STEP 7: VERIFY STAGING TABLES

SELECT
    TABLE_NAME
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_SCHEMA = 'dbo'
AND TABLE_NAME LIKE 'Stg[_]%'
ORDER BY TABLE_NAME;
GO


-- END OF STAGING TABLE CREATION
