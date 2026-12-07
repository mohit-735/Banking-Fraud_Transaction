
/*==============================================================
  PROJECT : ABC NATIONAL BANK
  FILE    : 06_Data_Loading.sql
  PURPOSE : Load staging data into final tables
==============================================================*/
USE ABC_National_Bank_Analytics;


--Load Branches and Channels

INSERT INTO dbo.Branches
(
    branch_id, branch_name, city, region, branch_type
)
SELECT
    branch_id, branch_name, city, region, branch_type
FROM dbo.Stg_Branches;


INSERT INTO dbo.Channels
(
    channel_id, channel_name, channel_category
)
SELECT
    channel_id, channel_name, channel_category
FROM dbo.Stg_Channels;

--Load Customers

INSERT INTO dbo.Customers
(
    customer_id, first_name, last_name, age,
    city, occupation, customer_since, email,
    email_missing_flag, occupation_missing_flag
)
SELECT
    customer_id,
    first_name,
    last_name,
    TRY_CONVERT(TINYINT, NULLIF(age, '')),
    city,
    occupation,
    TRY_CONVERT(DATE, NULLIF(customer_since, ''), 126),
    email,
    TRY_CONVERT(BIT, NULLIF(email_missing_flag, '')),
    TRY_CONVERT(BIT, NULLIF(occupation_missing_flag, ''))
FROM dbo.Stg_Customers;

--Load Accounts

INSERT INTO dbo.Accounts
(
    account_id, customer_id, account_type,
    account_open_date, account_status, branch_id
)
SELECT
    account_id,
    customer_id,
    account_type,
    TRY_CONVERT(DATE, NULLIF(account_open_date, ''), 126),
    account_status,
    branch_id
FROM dbo.Stg_Accounts;


--Load Transactions

INSERT INTO dbo.Transactions
(
    transaction_id, account_id, transaction_timestamp,
    transaction_type, channel_id, branch_id,
    amount, currency, transaction_status,
    counterparty_id, device_id
)
SELECT
    transaction_id,
    account_id,
    TRY_CONVERT(DATETIME2(3), NULLIF(transaction_timestamp, ''), 126),
    transaction_type,
    channel_id,
    branch_id,
    TRY_CONVERT(DECIMAL(18,2), NULLIF(amount, '')),
    currency,
    transaction_status,
    counterparty_id,
    device_id
FROM dbo.Stg_Transactions;


--Load Fraud Alerts

INSERT INTO dbo.Fraud_Alerts
(
    alert_id, transaction_id, alert_timestamp,
    alert_type, risk_level, alert_status, review_outcome
)
SELECT
    alert_id,
    transaction_id,
    TRY_CONVERT(DATETIME2(3), NULLIF(alert_timestamp, ''), 126),
    alert_type,
    risk_level,
    alert_status,
    review_outcome
FROM dbo.Stg_Fraud_Alerts;

--Add transaction management

BEGIN TRY

    BEGIN TRANSACTION;

    -- Execute INSERT statements from Steps 2 to 6 here.

    COMMIT TRANSACTION;

    PRINT 'Data loaded successfully.';

END TRY

BEGIN CATCH

    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;

    PRINT ERROR_MESSAGE();

END CATCH;

--------------------------------------------------------------

--Final data loading verification

 SELECT 'Branches' AS Table_Name, COUNT(*) AS Total_Rows
FROM dbo.Branches

UNION ALL
SELECT 'Channels', COUNT(*) FROM dbo.Channels

UNION ALL
SELECT 'Customers', COUNT(*) FROM dbo.Customers

UNION ALL
SELECT 'Accounts', COUNT(*) FROM dbo.Accounts

UNION ALL
SELECT 'Transactions', COUNT(*) FROM dbo.Transactions

UNION ALL
SELECT 'Fraud_Alerts', COUNT(*) FROM dbo.Fraud_Alerts;   








