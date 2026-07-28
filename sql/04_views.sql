-- ============================================================
-- Customer Churn Intelligence Platform
-- Phase 2: Reusable SQL Views
-- ============================================================
-- These views provide commonly-used data perspectives for
-- analysts and the Power BI dashboard.
-- ============================================================

-- Drop existing views
DROP VIEW IF EXISTS vw_customer_360;
DROP VIEW IF EXISTS vw_churn_summary;
DROP VIEW IF EXISTS vw_revenue_at_risk;
DROP VIEW IF EXISTS vw_high_value_customers;
DROP VIEW IF EXISTS vw_service_adoption;

-- ============================================================
-- View 1: vw_customer_360 — Full Denormalized Customer View
-- Purpose: Single view joining all 4 tables for easy analysis
-- Usage: SELECT * FROM vw_customer_360 WHERE churn = 'Yes'
-- ============================================================
CREATE VIEW vw_customer_360 AS
SELECT
    c.customer_id,
    -- Demographics
    c.gender,
    CASE WHEN c.senior_citizen = 1 THEN 'Yes' ELSE 'No' END AS senior_citizen,
    c.partner,
    c.dependents,
    -- Account
    a.tenure,
    a.contract,
    a.paperless_billing,
    a.payment_method,
    a.monthly_charges,
    a.total_charges,
    -- Services
    s.phone_service,
    s.multiple_lines,
    s.internet_service,
    s.online_security,
    s.online_backup,
    s.device_protection,
    s.tech_support,
    s.streaming_tv,
    s.streaming_movies,
    -- Derived: Service Count
    (CASE WHEN s.phone_service = 'Yes' THEN 1 ELSE 0 END +
     CASE WHEN s.internet_service != 'No' THEN 1 ELSE 0 END +
     CASE WHEN s.online_security = 'Yes' THEN 1 ELSE 0 END +
     CASE WHEN s.online_backup = 'Yes' THEN 1 ELSE 0 END +
     CASE WHEN s.device_protection = 'Yes' THEN 1 ELSE 0 END +
     CASE WHEN s.tech_support = 'Yes' THEN 1 ELSE 0 END +
     CASE WHEN s.streaming_tv = 'Yes' THEN 1 ELSE 0 END +
     CASE WHEN s.streaming_movies = 'Yes' THEN 1 ELSE 0 END) AS total_services,
    -- Derived: Tenure Group
    CASE
        WHEN a.tenure <= 6 THEN '0-6 months'
        WHEN a.tenure <= 12 THEN '7-12 months'
        WHEN a.tenure <= 24 THEN '13-24 months'
        WHEN a.tenure <= 48 THEN '25-48 months'
        ELSE '49-72 months'
    END AS tenure_group,
    -- Derived: Value Segment
    CASE
        WHEN a.monthly_charges <= 35 THEN 'Low Value'
        WHEN a.monthly_charges <= 65 THEN 'Medium Value'
        WHEN a.monthly_charges <= 90 THEN 'High Value'
        ELSE 'Premium'
    END AS value_segment,
    -- Target
    cs.churn,
    CASE WHEN cs.churn = 'Yes' THEN 1 ELSE 0 END AS churn_flag
FROM customers c
JOIN accounts a ON c.customer_id = a.customer_id
JOIN services s ON c.customer_id = s.customer_id
JOIN churn_status cs ON c.customer_id = cs.customer_id;


-- ============================================================
-- View 2: vw_churn_summary — Aggregated Churn Metrics
-- Purpose: Quick KPI dashboard data source
-- Usage: SELECT * FROM vw_churn_summary
-- ============================================================
CREATE VIEW vw_churn_summary AS
SELECT
    COUNT(*) AS total_customers,
    SUM(CASE WHEN cs.churn = 'Yes' THEN 1 ELSE 0 END) AS churned_customers,
    SUM(CASE WHEN cs.churn = 'No' THEN 1 ELSE 0 END) AS retained_customers,
    ROUND(100.0 * SUM(CASE WHEN cs.churn = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 2) AS churn_rate_pct,
    ROUND(100.0 * SUM(CASE WHEN cs.churn = 'No' THEN 1 ELSE 0 END) / COUNT(*), 2) AS retention_rate_pct,
    ROUND(AVG(a.monthly_charges), 2) AS avg_monthly_charges,
    ROUND(SUM(a.monthly_charges), 2) AS total_monthly_revenue,
    ROUND(AVG(a.tenure), 1) AS avg_tenure_months,
    ROUND(AVG(CASE WHEN cs.churn = 'Yes' THEN a.monthly_charges END), 2) AS avg_churned_charges,
    ROUND(AVG(CASE WHEN cs.churn = 'No' THEN a.monthly_charges END), 2) AS avg_retained_charges
FROM accounts a
JOIN churn_status cs ON a.customer_id = cs.customer_id;


-- ============================================================
-- View 3: vw_revenue_at_risk — Revenue Impact Analysis
-- Purpose: Quantify revenue impact by key segments
-- Usage: SELECT * FROM vw_revenue_at_risk ORDER BY monthly_revenue_at_risk DESC
-- ============================================================
CREATE VIEW vw_revenue_at_risk AS
SELECT
    a.contract,
    s.internet_service,
    COUNT(*) AS total_customers,
    SUM(CASE WHEN cs.churn = 'Yes' THEN 1 ELSE 0 END) AS churned,
    ROUND(100.0 * SUM(CASE WHEN cs.churn = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 2) AS churn_rate_pct,
    ROUND(SUM(CASE WHEN cs.churn = 'Yes' THEN a.monthly_charges ELSE 0 END), 2) AS monthly_revenue_at_risk,
    ROUND(SUM(CASE WHEN cs.churn = 'Yes' THEN a.total_charges ELSE 0 END), 2) AS total_revenue_lost,
    ROUND(AVG(CASE WHEN cs.churn = 'Yes' THEN a.monthly_charges END), 2) AS avg_churned_monthly
FROM accounts a
JOIN services s ON a.customer_id = s.customer_id
JOIN churn_status cs ON a.customer_id = cs.customer_id
GROUP BY a.contract, s.internet_service;


-- ============================================================
-- View 4: vw_high_value_customers — Premium Customer Analysis
-- Purpose: Identify and monitor high-value customers
-- Usage: SELECT * FROM vw_high_value_customers WHERE churn = 'Yes'
-- ============================================================
CREATE VIEW vw_high_value_customers AS
SELECT
    c.customer_id,
    c.gender,
    CASE WHEN c.senior_citizen = 1 THEN 'Senior' ELSE 'Non-Senior' END AS age_group,
    a.tenure,
    a.contract,
    a.monthly_charges,
    a.total_charges,
    a.payment_method,
    s.internet_service,
    s.online_security,
    s.tech_support,
    cs.churn,
    -- Risk Score
    (CASE WHEN a.contract = 'Month-to-month' THEN 3
          WHEN a.contract = 'One year' THEN 2 ELSE 1 END +
     CASE WHEN a.tenure <= 12 THEN 2 ELSE 0 END +
     CASE WHEN s.online_security = 'No' AND s.internet_service != 'No' THEN 2 ELSE 0 END +
     CASE WHEN a.payment_method = 'Electronic check' THEN 2 ELSE 0 END
    ) AS risk_score
FROM customers c
JOIN accounts a ON c.customer_id = a.customer_id
JOIN services s ON c.customer_id = s.customer_id
JOIN churn_status cs ON c.customer_id = cs.customer_id
WHERE a.monthly_charges > (SELECT AVG(monthly_charges) * 1.25 FROM accounts);


-- ============================================================
-- View 5: vw_service_adoption — Service Adoption Matrix
-- Purpose: Track service penetration rates by churn status
-- Usage: SELECT * FROM vw_service_adoption
-- ============================================================
CREATE VIEW vw_service_adoption AS
SELECT
    cs.churn,
    COUNT(*) AS total_customers,
    ROUND(100.0 * SUM(CASE WHEN s.phone_service = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 1) AS phone_pct,
    ROUND(100.0 * SUM(CASE WHEN s.internet_service != 'No' THEN 1 ELSE 0 END) / COUNT(*), 1) AS internet_pct,
    ROUND(100.0 * SUM(CASE WHEN s.online_security = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 1) AS security_pct,
    ROUND(100.0 * SUM(CASE WHEN s.online_backup = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 1) AS backup_pct,
    ROUND(100.0 * SUM(CASE WHEN s.device_protection = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 1) AS protection_pct,
    ROUND(100.0 * SUM(CASE WHEN s.tech_support = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 1) AS support_pct,
    ROUND(100.0 * SUM(CASE WHEN s.streaming_tv = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 1) AS streaming_tv_pct,
    ROUND(100.0 * SUM(CASE WHEN s.streaming_movies = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 1) AS streaming_movies_pct
FROM services s
JOIN churn_status cs ON s.customer_id = cs.customer_id
GROUP BY cs.churn;
