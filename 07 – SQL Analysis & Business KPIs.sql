
USE ABC_National_Bank_Analytics;
GO

/*========================================================
  STEP 1: OVERALL TRANSACTION PERFORMANCE

  Business Purpose:
  To measure total transaction volume and value,
  along with transaction status-wise performance.
========================================================*/

SELECT
    COUNT(*) AS Total_Transactions,

    SUM(amount) AS Total_Transaction_Value,

    SUM(CASE
        WHEN transaction_status = 'Success'
        THEN 1 ELSE 0
    END) AS Successful_Transactions,

    SUM(CASE
        WHEN transaction_status = 'Failed'
        THEN 1 ELSE 0
    END) AS Failed_Transactions,

    SUM(CASE
        WHEN transaction_status = 'Reversed'
        THEN 1 ELSE 0
    END) AS Reversed_Transactions,

    SUM(CASE
        WHEN transaction_status = 'Pending'
        THEN 1 ELSE 0
    END) AS Pending_Transactions,

    SUM(CASE
        WHEN transaction_status = 'Success'
        THEN amount ELSE 0
    END) AS Successful_Transaction_Value

FROM dbo.Transactions;
GO



/*========================================================
  STEP 2: TRANSACTION STATUS KPIs

  Business Purpose:
  To calculate transaction success, failure,
  reversal and pending rates.
========================================================*/

SELECT
    COUNT(*) AS Total_Transactions,

    CAST(
        SUM(CASE WHEN transaction_status = 'Success'
            THEN 1 ELSE 0 END) * 100.0
        / NULLIF(COUNT(*), 0)
        AS DECIMAL(5,2)
    ) AS Success_Rate_Percentage,

    CAST(
        SUM(CASE WHEN transaction_status = 'Failed'
            THEN 1 ELSE 0 END) * 100.0
        / NULLIF(COUNT(*), 0)
        AS DECIMAL(5,2)
    ) AS Failure_Rate_Percentage,

    CAST(
        SUM(CASE WHEN transaction_status = 'Reversed'
            THEN 1 ELSE 0 END) * 100.0
        / NULLIF(COUNT(*), 0)
        AS DECIMAL(5,2)
    ) AS Reversal_Rate_Percentage,

    CAST(
        SUM(CASE WHEN transaction_status = 'Pending'
            THEN 1 ELSE 0 END) * 100.0
        / NULLIF(COUNT(*), 0)
        AS DECIMAL(5,2)
    ) AS Pending_Rate_Percentage

FROM dbo.Transactions;
GO




/*========================================================
  STEP 3: MONTHLY TRANSACTION TREND ANALYSIS

  Business Purpose:
  To analyse monthly transaction volume, value,
  successful transactions and failed transactions.
========================================================*/

SELECT
    YEAR(transaction_timestamp) AS Transaction_Year,

    MONTH(transaction_timestamp) AS Transaction_Month,

    DATENAME(MONTH, transaction_timestamp) AS Month_Name,

    COUNT(*) AS Total_Transactions,

    SUM(amount) AS Total_Transaction_Value,

    SUM(CASE
        WHEN transaction_status = 'Success'
        THEN 1 ELSE 0
    END) AS Successful_Transactions,

    SUM(CASE
        WHEN transaction_status = 'Failed'
        THEN 1 ELSE 0
    END) AS Failed_Transactions

FROM dbo.Transactions

GROUP BY
    YEAR(transaction_timestamp),
    MONTH(transaction_timestamp),
    DATENAME(MONTH, transaction_timestamp)

ORDER BY
    Transaction_Year,
    Transaction_Month;
GO



/*========================================================
  STEP 4: BRANCH-WISE TRANSACTION PERFORMANCE

  Business Purpose:
  To compare transaction volume, transaction value,
  successful transactions and failed transactions
  across different bank branches.
========================================================*/

SELECT
    B.branch_id,

    COUNT(T.transaction_id) AS Total_Transactions,

    SUM(T.amount) AS Total_Transaction_Value,

    SUM(CASE
        WHEN T.transaction_status = 'Success'
        THEN 1 ELSE 0
    END) AS Successful_Transactions,

    SUM(CASE
        WHEN T.transaction_status = 'Failed'
        THEN 1 ELSE 0
    END) AS Failed_Transactions,

    CAST(
        SUM(CASE
            WHEN T.transaction_status = 'Failed'
            THEN 1 ELSE 0
        END) * 100.0
        / NULLIF(COUNT(T.transaction_id), 0)
        AS DECIMAL(5,2)
    ) AS Failure_Rate_Percentage

FROM dbo.Branches AS B

LEFT JOIN dbo.Transactions AS T
    ON B.branch_id = T.branch_id

GROUP BY
    B.branch_id

ORDER BY
    Total_Transactions DESC;
GO



/*========================================================
  STEP 5: CHANNEL-WISE TRANSACTION ANALYSIS

  Business Purpose:
  To compare transaction volume, value, success
  and failure performance across banking channels.
========================================================*/

SELECT
    C.channel_id,

    C.channel_name,

    C.channel_category,

    COUNT(T.transaction_id) AS Total_Transactions,

    SUM(T.amount) AS Total_Transaction_Value,

    SUM(CASE
        WHEN T.transaction_status = 'Success'
        THEN 1 ELSE 0
    END) AS Successful_Transactions,

    SUM(CASE
        WHEN T.transaction_status = 'Failed'
        THEN 1 ELSE 0
    END) AS Failed_Transactions,

    CAST(
        SUM(CASE
            WHEN T.transaction_status = 'Failed'
            THEN 1 ELSE 0
        END) * 100.0
        / NULLIF(COUNT(T.transaction_id), 0)
        AS DECIMAL(5,2)
    ) AS Failure_Rate_Percentage

FROM dbo.Channels AS C

LEFT JOIN dbo.Transactions AS T
    ON C.channel_id = T.channel_id

GROUP BY
    C.channel_id,
    C.channel_name,
    C.channel_category

ORDER BY
    Total_Transactions DESC;
GO
    


/*========================================================
  STEP 6A: HIGH-VALUE TRANSACTION ANALYSIS

  Business Purpose:
  To identify transactions of Rs. 1,00,000 or above
  for additional monitoring and investigation.
========================================================*/

SELECT
    T.transaction_id,
    T.transaction_timestamp,
    T.account_id,
    T.branch_id,
    B.branch_id AS Verified_Branch_ID,
    C.channel_name,
    T.amount,
    T.transaction_status

FROM dbo.Transactions AS T

LEFT JOIN dbo.Branches AS B
    ON T.branch_id = B.branch_id

LEFT JOIN dbo.Channels AS C
    ON T.channel_id = C.channel_id

WHERE T.amount >= 100000

ORDER BY
    T.amount DESC;
GO




/*========================================================
  STEP 6B: HIGH-VALUE TRANSACTION SUMMARY

  Business Purpose:
  To calculate high-value transaction count,
  total value and status-wise distribution.
========================================================*/

SELECT
    COUNT(*) AS High_Value_Transactions,

    SUM(amount) AS High_Value_Transaction_Total,

    AVG(amount) AS Average_High_Value_Amount,

    SUM(CASE
        WHEN transaction_status = 'Success'
        THEN 1 ELSE 0
    END) AS Successful_High_Value_Transactions,

    SUM(CASE
        WHEN transaction_status = 'Failed'
        THEN 1 ELSE 0
    END) AS Failed_High_Value_Transactions,

    SUM(CASE
        WHEN transaction_status = 'Reversed'
        THEN 1 ELSE 0
    END) AS Reversed_High_Value_Transactions

FROM dbo.Transactions

WHERE amount >= 100000;
GO

/* ===================================================*/


/*========================================================
  STEP 7A: FRAUD ALERT RISK ANALYSIS

  Business Purpose:
  To analyse fraud alerts based on risk level
  and understand the distribution of risk.
========================================================*/

SELECT
    risk_level,

    COUNT(*) AS Total_Alerts,

    CAST(
        COUNT(*) * 100.0 /
        NULLIF((SELECT COUNT(*)
                FROM dbo.Fraud_Alerts), 0)
        AS DECIMAL(5,2)
    ) AS Alert_Percentage

FROM dbo.Fraud_Alerts

GROUP BY
    risk_level

ORDER BY
    Total_Alerts DESC;
GO


---------------------

/*========================================================
  STEP 7B: FRAUD ALERT TYPE ANALYSIS

  Business Purpose:
  To identify the most frequently generated
  suspicious activity alert types.
========================================================*/

SELECT
    alert_type,

    COUNT(*) AS Total_Alerts,

    COUNT(DISTINCT transaction_id) AS Unique_Transactions

FROM dbo.Fraud_Alerts

GROUP BY
    alert_type

ORDER BY
    Total_Alerts DESC;
GO



/*========================================================
  STEP 7C: FRAUD ALERT STATUS ANALYSIS

  Business Purpose:
  To monitor the investigation progress
  and identify alerts awaiting review.
========================================================*/

SELECT
    alert_status,

    COUNT(*) AS Total_Alerts

FROM dbo.Fraud_Alerts

GROUP BY
    alert_status

ORDER BY
    Total_Alerts DESC;
GO



/*========================================================
  STEP 7D: FRAUD REVIEW OUTCOME ANALYSIS

  Business Purpose:
  To understand investigation outcomes
  and distinguish confirmed suspicious cases
  from other review results.
========================================================*/

SELECT
    review_outcome,

    COUNT(*) AS Total_Alerts

FROM dbo.Fraud_Alerts

GROUP BY
    review_outcome

ORDER BY
    Total_Alerts DESC;
GO



/*========================================================
  STEP 8A: CHANNEL-WISE FRAUD ALERT ANALYSIS

  Business Purpose:
  To identify which banking channels generate
  more fraud alerts and understand their risk levels.
========================================================*/

SELECT
    C.channel_name,

    COUNT(F.alert_id) AS Total_Fraud_Alerts,

    COUNT(DISTINCT F.transaction_id)
        AS Unique_Alerted_Transactions,

    SUM(CASE
        WHEN F.risk_level = 'High'
        THEN 1 ELSE 0
    END) AS High_Risk_Alerts,

    SUM(CASE
        WHEN F.risk_level = 'Medium'
        THEN 1 ELSE 0
    END) AS Medium_Risk_Alerts,

    SUM(CASE
        WHEN F.risk_level = 'Low'
        THEN 1 ELSE 0
    END) AS Low_Risk_Alerts

FROM dbo.Fraud_Alerts AS F

INNER JOIN dbo.Transactions AS T
    ON F.transaction_id = T.transaction_id

INNER JOIN dbo.Channels AS C
    ON T.channel_id = C.channel_id

GROUP BY
    C.channel_name

ORDER BY
    Total_Fraud_Alerts DESC;
GO



/*========================================================
  STEP 8B: BRANCH-WISE FRAUD ALERT ANALYSIS

  Business Purpose:
  To compare fraud alert volumes and high-risk
  alerts across bank branches.
========================================================*/

SELECT
    B.branch_id,

    COUNT(F.alert_id) AS Total_Fraud_Alerts,

    SUM(CASE
        WHEN F.risk_level = 'High'
        THEN 1 ELSE 0
    END) AS High_Risk_Alerts,

    SUM(CASE
        WHEN F.risk_level = 'Medium'
        THEN 1 ELSE 0
    END) AS Medium_Risk_Alerts,

    SUM(CASE
        WHEN F.risk_level = 'Low'
        THEN 1 ELSE 0
    END) AS Low_Risk_Alerts

FROM dbo.Fraud_Alerts AS F

INNER JOIN dbo.Transactions AS T
    ON F.transaction_id = T.transaction_id

INNER JOIN dbo.Branches AS B
    ON T.branch_id = B.branch_id

GROUP BY
    B.branch_id

ORDER BY
    Total_Fraud_Alerts DESC;
GO



/*========================================================
  STEP 8C: HIGH-RISK TRANSACTION DETAILS

  Business Purpose:
  To provide transaction-level information
  for high-risk alert investigation.
========================================================*/

SELECT
    F.alert_id,

    F.transaction_id,

    F.alert_type,

    F.risk_level,

    F.alert_status,

    F.review_outcome,

    T.transaction_timestamp,

    T.amount,

    T.transaction_status,

    C.channel_name,

    T.branch_id

FROM dbo.Fraud_Alerts AS F

INNER JOIN dbo.Transactions AS T
    ON F.transaction_id = T.transaction_id

INNER JOIN dbo.Channels AS C
    ON T.channel_id = C.channel_id

WHERE F.risk_level = 'High'

ORDER BY
    T.amount DESC;
GO

/*  ======================================= */


 -- 9A: CHANNEL-WISE ALERT RATE VIEW
-- Business Purpose:
-- Compare alert incidence across channels
-- using total transaction volume as denominator.


USE ABC_National_Bank_Analytics;
GO

CREATE OR ALTER VIEW dbo.vw_Channel_Performance
AS
SELECT
    C.channel_id,
    C.channel_name,

    COUNT(T.transaction_id) AS Total_Transactions,

    SUM(T.amount) AS Total_Transaction_Value,

    SUM(CASE
        WHEN T.transaction_status = 'Success' THEN 1
        ELSE 0
    END) AS Successful_Transactions,

    SUM(CASE
        WHEN T.transaction_status = 'Failed' THEN 1
        ELSE 0
    END) AS Failed_Transactions,

    CAST(
        SUM(CASE
            WHEN T.transaction_status = 'Failed' THEN 1.0
            ELSE 0
        END) * 100.0
        / NULLIF(COUNT(T.transaction_id), 0)
        AS DECIMAL(5,2)
    ) AS Failure_Rate,

    COUNT(DISTINCT F.transaction_id) AS Unique_Alerted_Transactions,

    CAST(
        COUNT(DISTINCT F.transaction_id) * 100.0
        / NULLIF(COUNT(T.transaction_id), 0)
        AS DECIMAL(5,2)
    ) AS Alert_Incidence_Rate

FROM dbo.Channels C

LEFT JOIN dbo.Transactions T
    ON C.channel_id = T.channel_id

LEFT JOIN dbo.Fraud_Alerts F
    ON T.transaction_id = F.transaction_id

GROUP BY
    C.channel_id,
    C.channel_name;
GO

SELECT *
FROM dbo.vw_Channel_Performance
ORDER BY Total_Transactions DESC;



-- ==========================================
-- STEP 9C: BRANCH-WISE ALERT RATE VIEW
-- Business Purpose:
-- Compare alert incidence across branches.
-- ==========================================

CREATE OR ALTER VIEW dbo.vw_Branch_Alert_Rate
AS
SELECT
    B.branch_id,

    COUNT(DISTINCT T.transaction_id)
        AS Total_Transactions,

    COUNT(DISTINCT F.transaction_id)
        AS Alerted_Transactions,

    CAST(
        COUNT(DISTINCT F.transaction_id) * 100.0 /
        NULLIF(COUNT(DISTINCT T.transaction_id), 0)
        AS DECIMAL(5,2)
    ) AS Alerted_Transaction_Rate_Pct,

    COUNT(F.alert_id) AS Total_Alerts,

    SUM(
        CASE
            WHEN F.risk_level = 'High' THEN 1
            ELSE 0
        END
    ) AS High_Risk_Alerts

FROM dbo.Branches B

LEFT JOIN dbo.Transactions T
    ON B.branch_id = T.branch_id

LEFT JOIN dbo.Fraud_Alerts F
    ON T.transaction_id = F.transaction_id

GROUP BY
    B.branch_id;

SELECT *
FROM dbo.vw_Branch_Alert_Rate
ORDER BY Alerted_Transaction_Rate_Pct DESC;


-- ==========================================
-- STEP 9E: OVERALL TRANSACTION KPI VIEW
-- Business Purpose:
-- Provide consolidated transaction KPIs
-- for the Executive Overview dashboard.
-- ==========================================

CREATE OR ALTER VIEW dbo.vw_Transaction_Overview
AS
SELECT
    COUNT(*) AS Total_Transactions,

    SUM(amount) AS Total_Transaction_Value,

    SUM(CASE
        WHEN transaction_status = 'Success'
        THEN 1 ELSE 0
    END) AS Successful_Transactions,

    SUM(CASE
        WHEN transaction_status = 'Failed'
        THEN 1 ELSE 0
    END) AS Failed_Transactions,

    SUM(CASE
        WHEN transaction_status = 'Reversed'
        THEN 1 ELSE 0
    END) AS Reversed_Transactions,

    SUM(CASE
        WHEN transaction_status = 'Pending'
        THEN 1 ELSE 0
    END) AS Pending_Transactions,

    SUM(CASE
        WHEN transaction_status = 'Success'
        THEN amount ELSE 0
    END) AS Successful_Transaction_Value,

    CAST(
        SUM(CASE
            WHEN transaction_status = 'Success'
            THEN 1 ELSE 0
        END) * 100.0 / NULLIF(COUNT(*), 0)
        AS DECIMAL(5,2)
    ) AS Success_Rate_Pct

FROM dbo.Transactions;

SELECT *
FROM dbo.vw_Transaction_Overview;



-- ==========================================
-- STEP 9G: MONTHLY TRANSACTION TREND VIEW
-- Business Purpose:
-- Analyze monthly transaction performance
-- for the Power BI trend dashboard.
-- ==========================================

CREATE OR ALTER VIEW dbo.vw_Monthly_Transaction_Trend
AS
SELECT
    YEAR(transaction_timestamp) AS Transaction_Year,

    MONTH(transaction_timestamp) AS Month_Number,

    DATENAME(MONTH, transaction_timestamp) AS Month_Name,

    COUNT(*) AS Total_Transactions,

    SUM(amount) AS Total_Transaction_Value,

    SUM(CASE
        WHEN transaction_status = 'Success'
        THEN 1 ELSE 0
    END) AS Successful_Transactions,

    SUM(CASE
        WHEN transaction_status = 'Failed'
        THEN 1 ELSE 0
    END) AS Failed_Transactions,

    CAST(
        SUM(CASE
            WHEN transaction_status = 'Success'
            THEN 1 ELSE 0
        END) * 100.0 / NULLIF(COUNT(*), 0)
        AS DECIMAL(5,2)
    ) AS Success_Rate_Pct

FROM dbo.Transactions

GROUP BY
    YEAR(transaction_timestamp),
    MONTH(transaction_timestamp),
    DATENAME(MONTH, transaction_timestamp);


SELECT *
FROM dbo.vw_Monthly_Transaction_Trend
ORDER BY Transaction_Year, Month_Number;


-- ==========================================
-- STEP 9I: CHANNEL-WISE TRANSACTION PERFORMANCE
-- Business Purpose:
-- Compare transaction volume, value and
-- failure rates across banking channels.
-- ==========================================

CREATE OR ALTER VIEW dbo.vw_Channel_Transaction_Performance
AS
SELECT
    C.channel_id,
    C.channel_name,

    COUNT(T.transaction_id) AS Total_Transactions,

    SUM(T.amount) AS Total_Transaction_Value,

    SUM(CASE
        WHEN T.transaction_status = 'Success'
        THEN 1 ELSE 0
    END) AS Successful_Transactions,

    SUM(CASE
        WHEN T.transaction_status = 'Failed'
        THEN 1 ELSE 0
    END) AS Failed_Transactions,

    CAST(
        SUM(CASE
            WHEN T.transaction_status = 'Failed'
            THEN 1 ELSE 0
        END) * 100.0 / NULLIF(COUNT(T.transaction_id), 0)
        AS DECIMAL(5,2)
    ) AS Failure_Rate_Pct

FROM dbo.Channels C

LEFT JOIN dbo.Transactions T
    ON C.channel_id = T.channel_id

GROUP BY
    C.channel_id,
    C.channel_name;


SELECT *
FROM dbo.vw_Channel_Transaction_Performance
ORDER BY Total_Transactions DESC;



-- ==========================================
-- STEP 9K: BRANCH-WISE TRANSACTION PERFORMANCE
-- Business Purpose:
-- Compare transaction performance across branches.
-- ==========================================

CREATE OR ALTER VIEW dbo.vw_Branch_Transaction_Performance
AS
SELECT
    B.branch_id,

    COUNT(T.transaction_id) AS Total_Transactions,

    SUM(T.amount) AS Total_Transaction_Value,

    SUM(CASE
        WHEN T.transaction_status = 'Success'
        THEN 1 ELSE 0
    END) AS Successful_Transactions,

    SUM(CASE
        WHEN T.transaction_status = 'Failed'
        THEN 1 ELSE 0
    END) AS Failed_Transactions,

    SUM(CASE
        WHEN T.transaction_status = 'Reversed'
        THEN 1 ELSE 0
    END) AS Reversed_Transactions,

    CAST(
        SUM(CASE
            WHEN T.transaction_status = 'Failed'
            THEN 1 ELSE 0
        END) * 100.0 / NULLIF(COUNT(T.transaction_id), 0)
        AS DECIMAL(5,2)
    ) AS Failure_Rate_Pct

FROM dbo.Branches B

LEFT JOIN dbo.Transactions T
    ON B.branch_id = T.branch_id

GROUP BY
    B.branch_id;


    SELECT *
FROM dbo.vw_Branch_Transaction_Performance
ORDER BY Failure_Rate_Pct DESC;







-- ==========================================
-- STEP 9M: DETAILED FRAUD ALERT REPORTING VIEW
-- Business Purpose:
-- Combine fraud alerts with transaction,
-- channel and branch information.
-- ==========================================

CREATE OR ALTER VIEW dbo.vw_Fraud_Alert_Details
AS
SELECT
    F.alert_id,
    F.transaction_id,

    F.alert_type,
    F.risk_level,
    F.alert_status,
    F.review_outcome,

    T.transaction_timestamp,
    T.amount,
    T.transaction_status,
    T.transaction_type,

    C.channel_name,

    B.branch_id

FROM dbo.Fraud_Alerts F

INNER JOIN dbo.Transactions T
    ON F.transaction_id = T.transaction_id

LEFT JOIN dbo.Channels C
    ON T.channel_id = C.channel_id

LEFT JOIN dbo.Branches B
    ON T.branch_id = B.branch_id;



SELECT *
FROM dbo.vw_Fraud_Alert_Details;


SELECT
    COUNT(*) AS Total_Alert_Records
FROM dbo.vw_Fraud_Alert_Details;



-- ==========================================
-- STEP 10A: REPORTING VIEW EXISTENCE CHECK
-- ==========================================

SELECT
    name AS View_Name,
    'Created' AS View_Status
FROM sys.views
WHERE name IN
(
    'vw_Channel_Alert_Rate',
    'vw_Branch_Alert_Rate',
    'vw_Transaction_Overview',
    'vw_Monthly_Transaction_Trend',
    'vw_Channel_Transaction_Performance',
    'vw_Branch_Transaction_Performance',
    'vw_Fraud_Alert_Details'
)
ORDER BY name;




-- ==========================================
-- STEP 10B: FINAL REPORTING DATA VALIDATION
-- ==========================================

-- 1. Overall transaction KPIs
SELECT *
FROM dbo.vw_Transaction_Overview;

-- 2. Monthly transaction count
SELECT
    SUM(Total_Transactions) AS Total_Monthly_Transactions
FROM dbo.vw_Monthly_Transaction_Trend;

-- 3. Channel transaction count
SELECT
    SUM(Total_Transactions) AS Total_Channel_Transactions
FROM dbo.vw_Channel_Transaction_Performance;

-- 4. Branch transaction count
SELECT
    SUM(Total_Transactions) AS Total_Branch_Transactions
FROM dbo.vw_Branch_Transaction_Performance;

-- 5. Total fraud alert records
SELECT
    COUNT(*) AS Total_Fraud_Alerts
FROM dbo.vw_Fraud_Alert_Details;
