/*==============================================================
  PROJECT : ABC NATIONAL BANK
  FILE    : 05_Final_Table_Creation.sql

  PURPOSE :
  Create final relational tables for banking analytics.

  TABLES :
  1. Branches
  2. Channels
  3. Customers
  4. Accounts
  5. Transactions
  6. Fraud_Alerts

  DATABASE : ABC_National_Bank_Analytics
==============================================================*/


/*==============================================================
  STEP 1: SELECT DATABASE
==============================================================*/

USE ABC_National_Bank_Analytics;
GO


/*==============================================================
  STEP 2: CREATE BRANCHES TABLE
  BUSINESS PURPOSE:
  Stores bank branch master information.
==============================================================*/

IF OBJECT_ID('dbo.Branches', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.Branches
    (
        branch_id       VARCHAR(50)  NOT NULL,
        branch_name     VARCHAR(200) NOT NULL,
        city            VARCHAR(100),
        region          VARCHAR(100),
        branch_type     VARCHAR(100),

        CONSTRAINT PK_Branches
            PRIMARY KEY (branch_id)
    );

    PRINT 'Branches table created successfully.';
END
ELSE
    PRINT 'Branches table already exists.';
GO


/*==============================================================
  STEP 3: CREATE CHANNELS TABLE
  BUSINESS PURPOSE:
  Stores transaction channel information.
  Examples: ATM, Mobile Banking, Internet Banking.
==============================================================*/

IF OBJECT_ID('dbo.Channels', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.Channels
    (
        channel_id       VARCHAR(50)  NOT NULL,
        channel_name     VARCHAR(100) NOT NULL,
        channel_category VARCHAR(100),

        CONSTRAINT PK_Channels
            PRIMARY KEY (channel_id)
    );

    PRINT 'Channels table created successfully.';
END
ELSE
    PRINT 'Channels table already exists.';
GO


/*==============================================================
  STEP 4: CREATE CUSTOMERS TABLE
  BUSINESS PURPOSE:
  Stores customer master and demographic information.
==============================================================*/

IF OBJECT_ID('dbo.Customers', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.Customers
    (
        customer_id             VARCHAR(50)  NOT NULL,
        first_name              VARCHAR(100) NOT NULL,
        last_name               VARCHAR(100) NOT NULL,
        age                     TINYINT,
        city                    VARCHAR(100),
        occupation              VARCHAR(100),
        customer_since          DATE,
        email                   VARCHAR(255),
        email_missing_flag      BIT,
        occupation_missing_flag BIT,

        CONSTRAINT PK_Customers
            PRIMARY KEY (customer_id)
    );

    PRINT 'Customers table created successfully.';
END
ELSE
    PRINT 'Customers table already exists.';
GO


/*==============================================================
  STEP 5: CREATE ACCOUNTS TABLE
  BUSINESS PURPOSE:
  Connects customers with their bank accounts and branches.
==============================================================*/

IF OBJECT_ID('dbo.Accounts', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.Accounts
    (
        account_id        VARCHAR(50)  NOT NULL,
        customer_id       VARCHAR(50)  NOT NULL,
        account_type      VARCHAR(100),
        account_open_date DATE,
        account_status    VARCHAR(50),
        branch_id         VARCHAR(50),

        CONSTRAINT PK_Accounts
            PRIMARY KEY (account_id),

        CONSTRAINT FK_Accounts_Customers
            FOREIGN KEY (customer_id)
            REFERENCES dbo.Customers(customer_id),

        CONSTRAINT FK_Accounts_Branches
            FOREIGN KEY (branch_id)
            REFERENCES dbo.Branches(branch_id)
    );

    PRINT 'Accounts table created successfully.';
END
ELSE
    PRINT 'Accounts table already exists.';
GO


/*==============================================================
  STEP 6: CREATE TRANSACTIONS TABLE
  BUSINESS PURPOSE:
  Stores banking transaction details for business analysis.
==============================================================*/

IF OBJECT_ID('dbo.Transactions', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.Transactions
    (
        transaction_id        VARCHAR(50)  NOT NULL,
        account_id            VARCHAR(50)  NOT NULL,
        transaction_timestamp DATETIME2(3) NOT NULL,
        transaction_type      VARCHAR(100),
        channel_id            VARCHAR(50),
        branch_id             VARCHAR(50),
        amount                DECIMAL(18,2) NOT NULL,
        currency              VARCHAR(10),
        transaction_status    VARCHAR(50),
        counterparty_id       VARCHAR(100),
        device_id             VARCHAR(100),

        CONSTRAINT PK_Transactions
            PRIMARY KEY (transaction_id),

        CONSTRAINT FK_Transactions_Accounts
            FOREIGN KEY (account_id)
            REFERENCES dbo.Accounts(account_id),

        CONSTRAINT FK_Transactions_Channels
            FOREIGN KEY (channel_id)
            REFERENCES dbo.Channels(channel_id),

        CONSTRAINT FK_Transactions_Branches
            FOREIGN KEY (branch_id)
            REFERENCES dbo.Branches(branch_id),

        CONSTRAINT CK_Transactions_Amount
            CHECK (amount > 0)
    );

    PRINT 'Transactions table created successfully.';
END
ELSE
    PRINT 'Transactions table already exists.';
GO


/*==============================================================
  STEP 7: CREATE FRAUD ALERTS TABLE
  BUSINESS PURPOSE:
  Stores alerts generated for suspicious transactions.
  An alert does not automatically mean confirmed fraud.
==============================================================*/

IF OBJECT_ID('dbo.Fraud_Alerts', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.Fraud_Alerts
    (
        alert_id        VARCHAR(50)  NOT NULL,
        transaction_id VARCHAR(50)  NOT NULL,
        alert_timestamp DATETIME2(3),
        alert_type      VARCHAR(100),
        risk_level      VARCHAR(50),
        alert_status    VARCHAR(50),
        review_outcome  VARCHAR(100),

        CONSTRAINT PK_Fraud_Alerts
            PRIMARY KEY (alert_id),

        CONSTRAINT FK_Fraud_Alerts_Transactions
            FOREIGN KEY (transaction_id)
            REFERENCES dbo.Transactions(transaction_id)
    );

    PRINT 'Fraud_Alerts table created successfully.';
END
ELSE
    PRINT 'Fraud_Alerts table already exists.';
GO


/*==============================================================
  STEP 8: CREATE INDEXES FOR FOREIGN KEY COLUMNS
  BUSINESS PURPOSE:
  Helps SQL Server search related records more efficiently.
==============================================================*/

IF NOT EXISTS
(
    SELECT 1 FROM sys.indexes
    WHERE name = 'IX_Accounts_Customer_ID'
    AND object_id = OBJECT_ID('dbo.Accounts')
)
    CREATE INDEX IX_Accounts_Customer_ID
    ON dbo.Accounts(customer_id);
GO

IF NOT EXISTS
(
    SELECT 1 FROM sys.indexes
    WHERE name = 'IX_Accounts_Branch_ID'
    AND object_id = OBJECT_ID('dbo.Accounts')
)
    CREATE INDEX IX_Accounts_Branch_ID
    ON dbo.Accounts(branch_id);
GO

IF NOT EXISTS
(
    SELECT 1 FROM sys.indexes
    WHERE name = 'IX_Transactions_Account_ID'
    AND object_id = OBJECT_ID('dbo.Transactions')
)
    CREATE INDEX IX_Transactions_Account_ID
    ON dbo.Transactions(account_id);
GO

IF NOT EXISTS
(
    SELECT 1 FROM sys.indexes
    WHERE name = 'IX_Transactions_Channel_ID'
    AND object_id = OBJECT_ID('dbo.Transactions')
)
    CREATE INDEX IX_Transactions_Channel_ID
    ON dbo.Transactions(channel_id);
GO

IF NOT EXISTS
(
    SELECT 1 FROM sys.indexes
    WHERE name = 'IX_Transactions_Branch_ID'
    AND object_id = OBJECT_ID('dbo.Transactions')
)
    CREATE INDEX IX_Transactions_Branch_ID
    ON dbo.Transactions(branch_id);
GO

IF NOT EXISTS
(
    SELECT 1 FROM sys.indexes
    WHERE name = 'IX_Fraud_Alerts_Transaction_ID'
    AND object_id = OBJECT_ID('dbo.Fraud_Alerts')
)
    CREATE INDEX IX_Fraud_Alerts_Transaction_ID
    ON dbo.Fraud_Alerts(transaction_id);
GO


/*==============================================================
  STEP 9: VERIFY FINAL TABLE CREATION
  EXPECTED RESULT: SIX TABLES
==============================================================*/

SELECT
    TABLE_SCHEMA,
    TABLE_NAME
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_SCHEMA = 'dbo'
AND TABLE_NAME IN
(
    'Branches',
    'Channels',
    'Customers',
    'Accounts',
    'Transactions',
    'Fraud_Alerts'
)
ORDER BY TABLE_NAME;
GO


/*==============================================================
  STEP 10: FINAL TABLE CREATION SUMMARY
==============================================================*/

SELECT
    COUNT(*) AS Final_Tables_Created
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_SCHEMA = 'dbo'
AND TABLE_NAME IN
(
    'Branches',
    'Channels',
    'Customers',
    'Accounts',
    'Transactions',
    'Fraud_Alerts'
);
GO

PRINT 'File 05 execution completed. Check verification results.';
GO