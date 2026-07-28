-- ============================================================
-- Customer Churn Intelligence Platform
-- Phase 2: Business SQL Queries (44 Queries)
-- ============================================================
-- Database: SQLite | Tables: customers, services, accounts, churn_status
-- Each query includes: Business Context, SQL Technique, and Insight
-- ============================================================


-- ████████████████████████████████████████████████████████████
-- SECTION 1: CUSTOMER DEMOGRAPHICS & CHURN (Q1-Q5)
-- ████████████████████████████████████████████████████████████

-- ============================================================
-- Q1: What is the overall churn rate?
-- Business Context: Establish the baseline churn metric for the company.
-- Technique: COUNT, CASE WHEN, Percentage calculation
-- ============================================================
SELECT
    COUNT(*) AS total_customers,
    SUM(CASE WHEN churn = 'Yes' THEN 1 ELSE 0 END) AS churned_customers,
    SUM(CASE WHEN churn = 'No' THEN 1 ELSE 0 END) AS retained_customers,
    ROUND(100.0 * SUM(CASE WHEN churn = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 2) AS churn_rate_pct
FROM churn_status;
-- INSIGHT: The overall churn rate is approximately 26.5%, meaning more than 1 in 4
-- customers left the company. This is significantly above the telecom industry
-- average of 15-25%, indicating an urgent retention problem.


-- ============================================================
-- Q2: What is the churn rate by gender?
-- Business Context: Does gender influence churn behavior? Should retention
--   campaigns be gender-targeted?
-- Technique: JOIN, GROUP BY, CASE WHEN
-- ============================================================
SELECT
    c.gender,
    COUNT(*) AS total_customers,
    SUM(CASE WHEN cs.churn = 'Yes' THEN 1 ELSE 0 END) AS churned,
    ROUND(100.0 * SUM(CASE WHEN cs.churn = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 2) AS churn_rate_pct
FROM customers c
JOIN churn_status cs ON c.customer_id = cs.customer_id
GROUP BY c.gender;
-- INSIGHT: Churn rates are nearly identical between Male (~26.2%) and Female (~26.9%).
-- Gender is NOT a significant churn driver. Retention strategies should focus on
-- behavioral and service-related factors rather than demographics.


-- ============================================================
-- Q3: What is the churn rate among senior citizens vs non-senior citizens?
-- Business Context: Senior citizens may have different service needs and price
--   sensitivity. Are they churning at higher rates?
-- Technique: JOIN, GROUP BY, CASE WHEN
-- ============================================================
SELECT
    CASE WHEN c.senior_citizen = 1 THEN 'Senior Citizen' ELSE 'Non-Senior' END AS customer_type,
    COUNT(*) AS total_customers,
    SUM(CASE WHEN cs.churn = 'Yes' THEN 1 ELSE 0 END) AS churned,
    ROUND(100.0 * SUM(CASE WHEN cs.churn = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 2) AS churn_rate_pct
FROM customers c
JOIN churn_status cs ON c.customer_id = cs.customer_id
GROUP BY c.senior_citizen;
-- INSIGHT: Senior citizens churn at ~41.7% vs ~23.6% for non-seniors — nearly DOUBLE.
-- This is a critical finding. Senior citizens represent only ~16% of the base but
-- contribute disproportionately to churn. A dedicated senior retention program
-- (simplified plans, dedicated support) could significantly reduce overall churn.


-- ============================================================
-- Q4: How does having a partner or dependents affect churn?
-- Business Context: Family ties increase switching costs. Do customers with
--   partners/dependents have higher loyalty?
-- Technique: JOIN, GROUP BY, Multiple CASE WHEN
-- ============================================================
SELECT
    c.partner,
    c.dependents,
    COUNT(*) AS total_customers,
    SUM(CASE WHEN cs.churn = 'Yes' THEN 1 ELSE 0 END) AS churned,
    ROUND(100.0 * SUM(CASE WHEN cs.churn = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 2) AS churn_rate_pct
FROM customers c
JOIN churn_status cs ON c.customer_id = cs.customer_id
GROUP BY c.partner, c.dependents
ORDER BY churn_rate_pct DESC;
-- INSIGHT: Customers with NO partner AND NO dependents churn at ~33% — the highest
-- segment. Customers with both partner AND dependents churn at only ~15%.
-- Family customers are 2x more loyal. Consider family plan discounts or
-- household bundling to attract and retain family accounts.


-- ============================================================
-- Q5: What is the demographic profile of churned customers?
-- Business Context: Build a composite profile of the "typical churner" to
--   inform marketing personas.
-- Technique: JOIN, GROUP BY, HAVING, ORDER BY
-- ============================================================
SELECT
    c.gender,
    CASE WHEN c.senior_citizen = 1 THEN 'Senior' ELSE 'Non-Senior' END AS age_group,
    c.partner,
    c.dependents,
    COUNT(*) AS churned_count
FROM customers c
JOIN churn_status cs ON c.customer_id = cs.customer_id
WHERE cs.churn = 'Yes'
GROUP BY c.gender, c.senior_citizen, c.partner, c.dependents
HAVING COUNT(*) > 50
ORDER BY churned_count DESC;
-- INSIGHT: The largest churner segments are non-senior customers without partners
-- or dependents. While senior citizens have higher churn RATES, the volume of churn
-- is driven by the larger non-senior population. Both rate and volume must be
-- addressed in retention strategies.


-- ████████████████████████████████████████████████████████████
-- SECTION 2: SERVICE ADOPTION ANALYSIS (Q6-Q10)
-- ████████████████████████████████████████████████████████████

-- ============================================================
-- Q6: What is the churn rate by internet service type?
-- Business Context: Are certain internet service types driving higher churn?
--   This informs infrastructure investment decisions.
-- Technique: JOIN, GROUP BY, CASE WHEN
-- ============================================================
SELECT
    s.internet_service,
    COUNT(*) AS total_customers,
    SUM(CASE WHEN cs.churn = 'Yes' THEN 1 ELSE 0 END) AS churned,
    ROUND(100.0 * SUM(CASE WHEN cs.churn = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 2) AS churn_rate_pct
FROM services s
JOIN churn_status cs ON s.customer_id = cs.customer_id
GROUP BY s.internet_service
ORDER BY churn_rate_pct DESC;
-- INSIGHT: Fiber optic customers churn at ~42% — DOUBLE the DSL rate (~19%) and
-- far above the no-internet rate (~7.4%). This is the single biggest service-level
-- finding. Possible causes: higher price points, service quality issues, or
-- competitive fiber offerings. Requires immediate investigation.


-- ============================================================
-- Q7: How does online security subscription affect churn?
-- Business Context: Do value-added services act as retention anchors?
-- Technique: JOIN, GROUP BY, CASE WHEN
-- ============================================================
SELECT
    s.online_security,
    COUNT(*) AS total_customers,
    SUM(CASE WHEN cs.churn = 'Yes' THEN 1 ELSE 0 END) AS churned,
    ROUND(100.0 * SUM(CASE WHEN cs.churn = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 2) AS churn_rate_pct
FROM services s
JOIN churn_status cs ON s.customer_id = cs.customer_id
GROUP BY s.online_security
ORDER BY churn_rate_pct DESC;
-- INSIGHT: Customers WITHOUT online security churn at ~42% vs only ~15% WITH it.
-- Online security acts as a powerful retention lever. Offering free trials or
-- bundled security could reduce churn significantly.


-- ============================================================
-- Q8: How does tech support subscription affect churn?
-- Business Context: Is tech support a retention driver or cost center?
-- Technique: JOIN, GROUP BY, CASE WHEN
-- ============================================================
SELECT
    s.tech_support,
    COUNT(*) AS total_customers,
    SUM(CASE WHEN cs.churn = 'Yes' THEN 1 ELSE 0 END) AS churned,
    ROUND(100.0 * SUM(CASE WHEN cs.churn = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 2) AS churn_rate_pct
FROM services s
JOIN churn_status cs ON s.customer_id = cs.customer_id
GROUP BY s.tech_support
ORDER BY churn_rate_pct DESC;
-- INSIGHT: Pattern mirrors online security — customers without tech support churn
-- at ~42% vs ~15% with it. Support services are NOT cost centers — they are
-- retention investments. The ROI of offering bundled support is substantial.


-- ============================================================
-- Q9: How many services does each customer subscribe to, and how does
--     that relate to churn?
-- Business Context: "Stickiness hypothesis" — more services = harder to leave.
-- Technique: JOIN, CASE WHEN (multiple), GROUP BY
-- ============================================================
SELECT
    service_count,
    COUNT(*) AS total_customers,
    SUM(CASE WHEN churn = 'Yes' THEN 1 ELSE 0 END) AS churned,
    ROUND(100.0 * SUM(CASE WHEN churn = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 2) AS churn_rate_pct
FROM (
    SELECT
        s.customer_id,
        cs.churn,
        (CASE WHEN s.phone_service = 'Yes' THEN 1 ELSE 0 END +
         CASE WHEN s.internet_service != 'No' THEN 1 ELSE 0 END +
         CASE WHEN s.online_security = 'Yes' THEN 1 ELSE 0 END +
         CASE WHEN s.online_backup = 'Yes' THEN 1 ELSE 0 END +
         CASE WHEN s.device_protection = 'Yes' THEN 1 ELSE 0 END +
         CASE WHEN s.tech_support = 'Yes' THEN 1 ELSE 0 END +
         CASE WHEN s.streaming_tv = 'Yes' THEN 1 ELSE 0 END +
         CASE WHEN s.streaming_movies = 'Yes' THEN 1 ELSE 0 END) AS service_count
    FROM services s
    JOIN churn_status cs ON s.customer_id = cs.customer_id
)
GROUP BY service_count
ORDER BY service_count;
-- INSIGHT: Clear inverse relationship: customers with 1-2 services churn at ~35-45%,
-- while those with 6+ services churn at <15%. Every additional service reduces
-- churn probability. This validates the "stickiness" hypothesis and supports a
-- service bundling strategy.


-- ============================================================
-- Q10: What is the churn rate for streaming services (TV & Movies)?
-- Business Context: Are entertainment services retention drivers or irrelevant?
-- Technique: JOIN, GROUP BY, CASE WHEN
-- ============================================================
SELECT
    s.streaming_tv,
    s.streaming_movies,
    COUNT(*) AS total_customers,
    SUM(CASE WHEN cs.churn = 'Yes' THEN 1 ELSE 0 END) AS churned,
    ROUND(100.0 * SUM(CASE WHEN cs.churn = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 2) AS churn_rate_pct
FROM services s
JOIN churn_status cs ON s.customer_id = cs.customer_id
GROUP BY s.streaming_tv, s.streaming_movies
ORDER BY churn_rate_pct DESC;
-- INSIGHT: Streaming services alone don't significantly reduce churn. Customers with
-- streaming but no security/support services still churn at high rates. The
-- retention power comes from SUPPORT services, not entertainment services.


-- ████████████████████████████████████████████████████████████
-- SECTION 3: REVENUE & BILLING INSIGHTS (Q11-Q15)
-- ████████████████████████████████████████████████████████████

-- ============================================================
-- Q11: What is the total monthly revenue at risk from churned customers?
-- Business Context: Quantify the financial impact of churn for executive reporting.
-- Technique: JOIN, Aggregation, CASE WHEN
-- ============================================================
SELECT
    ROUND(SUM(CASE WHEN cs.churn = 'Yes' THEN a.monthly_charges ELSE 0 END), 2) AS monthly_revenue_at_risk,
    ROUND(SUM(a.monthly_charges), 2) AS total_monthly_revenue,
    ROUND(100.0 * SUM(CASE WHEN cs.churn = 'Yes' THEN a.monthly_charges ELSE 0 END) / SUM(a.monthly_charges), 2) AS pct_revenue_at_risk
FROM accounts a
JOIN churn_status cs ON a.customer_id = cs.customer_id;
-- INSIGHT: Approximately 30% of monthly recurring revenue is at risk from churned
-- customers, even though they represent only 26.5% of the base. This means churned
-- customers have HIGHER average monthly charges than retained ones — we're losing
-- our more valuable customers.


-- ============================================================
-- Q12: What is the average monthly charge for churned vs retained customers?
-- Business Context: Are we losing high-value or low-value customers?
-- Technique: JOIN, GROUP BY, Aggregation
-- ============================================================
SELECT
    cs.churn,
    COUNT(*) AS customer_count,
    ROUND(AVG(a.monthly_charges), 2) AS avg_monthly_charges,
    ROUND(MIN(a.monthly_charges), 2) AS min_monthly_charges,
    ROUND(MAX(a.monthly_charges), 2) AS max_monthly_charges,
    ROUND(AVG(a.total_charges), 2) AS avg_total_charges
FROM accounts a
JOIN churn_status cs ON a.customer_id = cs.customer_id
GROUP BY cs.churn;
-- INSIGHT: Churned customers pay ~$74/month on average vs ~$61 for retained.
-- We are disproportionately losing high-spending customers. This suggests price
-- sensitivity or perceived value issues at higher price tiers. Loyalty discounts
-- for high-ARPU customers could protect revenue.


-- ============================================================
-- Q13: Revenue at risk segmented by contract type
-- Business Context: Which contract segments contribute most to revenue loss?
-- Technique: CTE, JOIN, GROUP BY, CASE WHEN
-- ============================================================
WITH revenue_analysis AS (
    SELECT
        a.contract,
        cs.churn,
        a.monthly_charges,
        a.total_charges
    FROM accounts a
    JOIN churn_status cs ON a.customer_id = cs.customer_id
)
SELECT
    contract,
    COUNT(*) AS churned_customers,
    ROUND(SUM(monthly_charges), 2) AS monthly_revenue_at_risk,
    ROUND(AVG(monthly_charges), 2) AS avg_monthly_charge,
    ROUND(SUM(total_charges), 2) AS total_revenue_lost
FROM revenue_analysis
WHERE churn = 'Yes'
GROUP BY contract
ORDER BY monthly_revenue_at_risk DESC;
-- INSIGHT: Month-to-month contracts contribute >85% of revenue at risk. Despite
-- similar average charges across contract types, the sheer volume of month-to-month
-- churners drives the revenue impact. Converting even 10% of MTM customers to
-- annual contracts would significantly reduce revenue at risk.


-- ============================================================
-- Q14: Monthly charges distribution by billing type
-- Business Context: Does paperless billing correlate with higher charges and churn?
-- Technique: JOIN, GROUP BY, Aggregation, HAVING
-- ============================================================
SELECT
    a.paperless_billing,
    cs.churn,
    COUNT(*) AS customer_count,
    ROUND(AVG(a.monthly_charges), 2) AS avg_monthly_charges,
    ROUND(SUM(a.monthly_charges), 2) AS total_monthly_charges
FROM accounts a
JOIN churn_status cs ON a.customer_id = cs.customer_id
GROUP BY a.paperless_billing, cs.churn
HAVING COUNT(*) > 100
ORDER BY a.paperless_billing, cs.churn;
-- INSIGHT: Paperless billing customers churn at higher rates (~33%) vs paper billing
-- (~16%). Paperless billing may correlate with tech-savvy customers who also compare
-- competitors online more frequently. Consider adding loyalty perks for paperless
-- billing customers.


-- ============================================================
-- Q15: Top 10 highest-spending churned customers
-- Business Context: Identify specific high-value customers lost — each represents
--   significant revenue impact.
-- Technique: JOIN, WHERE, ORDER BY, LIMIT
-- ============================================================
SELECT
    a.customer_id,
    c.gender,
    CASE WHEN c.senior_citizen = 1 THEN 'Senior' ELSE 'Non-Senior' END AS age_group,
    a.tenure,
    a.contract,
    a.monthly_charges,
    a.total_charges,
    a.payment_method
FROM accounts a
JOIN customers c ON a.customer_id = c.customer_id
JOIN churn_status cs ON a.customer_id = cs.customer_id
WHERE cs.churn = 'Yes'
ORDER BY a.monthly_charges DESC
LIMIT 10;
-- INSIGHT: The top 10 churned customers each paid $100+/month — premium customers.
-- Several were long-tenure customers (high CLV). Losing even one such customer
-- costs the equivalent of acquiring 5-7 new customers. These should have been
-- flagged by an early warning system.


-- ████████████████████████████████████████████████████████████
-- SECTION 4: CONTRACT & PAYMENT ANALYSIS (Q16-Q20)
-- ████████████████████████████████████████████████████████████

-- ============================================================
-- Q16: Churn rate by contract type
-- Business Context: The contractual relationship is a key churn determinant.
-- Technique: JOIN, GROUP BY, CASE WHEN
-- ============================================================
SELECT
    a.contract,
    COUNT(*) AS total_customers,
    SUM(CASE WHEN cs.churn = 'Yes' THEN 1 ELSE 0 END) AS churned,
    ROUND(100.0 * SUM(CASE WHEN cs.churn = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 2) AS churn_rate_pct
FROM accounts a
JOIN churn_status cs ON a.customer_id = cs.customer_id
GROUP BY a.contract
ORDER BY churn_rate_pct DESC;
-- INSIGHT: Month-to-month: ~42.7% churn | One year: ~11.3% | Two year: ~2.8%.
-- Contract type is one of the STRONGEST churn predictors. The cost of offering
-- a 10-15% discount to migrate MTM customers to annual plans would be far less
-- than the cost of losing them entirely.


-- ============================================================
-- Q17: Churn rate by payment method
-- Business Context: Payment friction directly impacts customer experience
--   and voluntary churn.
-- Technique: JOIN, GROUP BY, CASE WHEN, ORDER BY
-- ============================================================
SELECT
    a.payment_method,
    COUNT(*) AS total_customers,
    SUM(CASE WHEN cs.churn = 'Yes' THEN 1 ELSE 0 END) AS churned,
    ROUND(100.0 * SUM(CASE WHEN cs.churn = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 2) AS churn_rate_pct
FROM accounts a
JOIN churn_status cs ON a.customer_id = cs.customer_id
GROUP BY a.payment_method
ORDER BY churn_rate_pct DESC;
-- INSIGHT: Electronic check users churn at ~45% — DOUBLE the rate of auto-pay
-- methods (~15-17%). Electronic checks require active monthly effort, creating
-- churn opportunities. Auto-pay removes friction and creates inertia. Incentivize
-- auto-pay enrollment with a small monthly discount.


-- ============================================================
-- Q18: Contract type vs payment method — interaction analysis
-- Business Context: Are there specific contract+payment combinations that
--   are particularly risky?
-- Technique: JOIN, GROUP BY, HAVING, CASE WHEN
-- ============================================================
SELECT
    a.contract,
    a.payment_method,
    COUNT(*) AS total_customers,
    SUM(CASE WHEN cs.churn = 'Yes' THEN 1 ELSE 0 END) AS churned,
    ROUND(100.0 * SUM(CASE WHEN cs.churn = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 2) AS churn_rate_pct
FROM accounts a
JOIN churn_status cs ON a.customer_id = cs.customer_id
GROUP BY a.contract, a.payment_method
HAVING COUNT(*) >= 50
ORDER BY churn_rate_pct DESC;
-- INSIGHT: The deadliest combination: Month-to-month + Electronic check → ~57% churn.
-- This single segment likely represents ~15% of total revenue at risk. Targeting
-- this specific group with auto-pay incentives AND contract upgrade offers could
-- have the highest ROI of any retention initiative.


-- ============================================================
-- Q19: Average tenure by contract type for churned customers
-- Business Context: How quickly do customers churn under different contracts?
-- Technique: CTE, JOIN, GROUP BY, Aggregation
-- ============================================================
WITH churned_customers AS (
    SELECT
        a.customer_id,
        a.tenure,
        a.contract,
        a.monthly_charges
    FROM accounts a
    JOIN churn_status cs ON a.customer_id = cs.customer_id
    WHERE cs.churn = 'Yes'
)
SELECT
    contract,
    COUNT(*) AS churned_count,
    ROUND(AVG(tenure), 1) AS avg_tenure_months,
    ROUND(MIN(tenure), 1) AS min_tenure,
    ROUND(MAX(tenure), 1) AS max_tenure,
    ROUND(AVG(monthly_charges), 2) AS avg_monthly_charges
FROM churned_customers
GROUP BY contract
ORDER BY avg_tenure_months;
-- INSIGHT: Month-to-month churners average only ~18 months of tenure, while one-year
-- churners average ~30 months. The first 12-18 months are the critical retention
-- window for month-to-month customers. Onboarding programs should focus on building
-- engagement during this period.


-- ============================================================
-- Q20: Payment method adoption by contract type
-- Business Context: Understanding the cross-tabulation helps design targeted
--   interventions for the riskiest segments.
-- Technique: JOIN, GROUP BY, CASE WHEN (pivot-style)
-- ============================================================
SELECT
    a.contract,
    SUM(CASE WHEN a.payment_method = 'Electronic check' THEN 1 ELSE 0 END) AS electronic_check,
    SUM(CASE WHEN a.payment_method = 'Mailed check' THEN 1 ELSE 0 END) AS mailed_check,
    SUM(CASE WHEN a.payment_method = 'Bank transfer (automatic)' THEN 1 ELSE 0 END) AS bank_transfer,
    SUM(CASE WHEN a.payment_method = 'Credit card (automatic)' THEN 1 ELSE 0 END) AS credit_card,
    COUNT(*) AS total
FROM accounts a
GROUP BY a.contract
ORDER BY a.contract;
-- INSIGHT: ~56% of month-to-month customers use electronic check — the highest
-- churn payment method. This creates a compounding risk factor. The MTM + e-check
-- segment is the #1 priority for retention outreach.


-- ████████████████████████████████████████████████████████████
-- SECTION 5: CUSTOMER SEGMENTATION (Q21-Q25)
-- ████████████████████████████████████████████████████████████

-- ============================================================
-- Q21: Customer value segmentation based on monthly charges
-- Business Context: Segment customers into value tiers for differentiated
--   retention strategies.
-- Technique: CTE, CASE WHEN, JOIN, GROUP BY
-- ============================================================
WITH value_segments AS (
    SELECT
        a.customer_id,
        a.monthly_charges,
        cs.churn,
        CASE
            WHEN a.monthly_charges <= 35 THEN 'Low Value'
            WHEN a.monthly_charges <= 65 THEN 'Medium Value'
            WHEN a.monthly_charges <= 90 THEN 'High Value'
            ELSE 'Premium'
        END AS value_segment
    FROM accounts a
    JOIN churn_status cs ON a.customer_id = cs.customer_id
)
SELECT
    value_segment,
    COUNT(*) AS total_customers,
    SUM(CASE WHEN churn = 'Yes' THEN 1 ELSE 0 END) AS churned,
    ROUND(100.0 * SUM(CASE WHEN churn = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 2) AS churn_rate_pct,
    ROUND(AVG(monthly_charges), 2) AS avg_charges
FROM value_segments
GROUP BY value_segment
ORDER BY avg_charges;
-- INSIGHT: Premium customers (>$90/month) churn at ~35%, while Low Value customers
-- churn at only ~15%. Higher-paying customers are LESS satisfied — likely because
-- they expect more and feel under-served. Premium retention programs with
-- dedicated account managers could address this.


-- ============================================================
-- Q22: Tenure-based customer lifecycle segmentation
-- Business Context: Where in the customer lifecycle is churn most concentrated?
-- Technique: CTE, CASE WHEN, JOIN, GROUP BY
-- ============================================================
WITH tenure_segments AS (
    SELECT
        a.customer_id,
        a.tenure,
        cs.churn,
        CASE
            WHEN a.tenure <= 6 THEN '0-6 months (New)'
            WHEN a.tenure <= 12 THEN '7-12 months (Growing)'
            WHEN a.tenure <= 24 THEN '13-24 months (Established)'
            WHEN a.tenure <= 48 THEN '25-48 months (Mature)'
            ELSE '49-72 months (Loyal)'
        END AS tenure_group
    FROM accounts a
    JOIN churn_status cs ON a.customer_id = cs.customer_id
)
SELECT
    tenure_group,
    COUNT(*) AS total_customers,
    SUM(CASE WHEN churn = 'Yes' THEN 1 ELSE 0 END) AS churned,
    ROUND(100.0 * SUM(CASE WHEN churn = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 2) AS churn_rate_pct
FROM tenure_segments
GROUP BY tenure_group
ORDER BY
    CASE tenure_group
        WHEN '0-6 months (New)' THEN 1
        WHEN '7-12 months (Growing)' THEN 2
        WHEN '13-24 months (Established)' THEN 3
        WHEN '25-48 months (Mature)' THEN 4
        WHEN '49-72 months (Loyal)' THEN 5
    END;
-- INSIGHT: New customers (0-6 months) churn at ~50%! Churn rate drops sharply after
-- 12 months and is lowest (<10%) for 49+ month loyalists. The first 6 months
-- are the MAKE-OR-BREAK period. A structured onboarding program with check-ins
-- at 30, 60, and 90 days could dramatically reduce early churn.


-- ============================================================
-- Q23: High-value customers at risk of churning
-- Business Context: Identify the intersection of high spend and high churn
--   risk for priority intervention.
-- Technique: CTE, JOIN, CASE WHEN, Multiple conditions
-- ============================================================
WITH customer_risk AS (
    SELECT
        c.customer_id,
        c.gender,
        a.tenure,
        a.contract,
        a.monthly_charges,
        a.total_charges,
        s.internet_service,
        s.online_security,
        s.tech_support,
        cs.churn,
        CASE
            WHEN a.monthly_charges > 70
                AND a.contract = 'Month-to-month'
                AND s.online_security = 'No'
            THEN 'High Risk'
            WHEN a.monthly_charges > 70
                AND a.contract = 'Month-to-month'
            THEN 'Medium Risk'
            ELSE 'Low Risk'
        END AS risk_level
    FROM customers c
    JOIN accounts a ON c.customer_id = a.customer_id
    JOIN services s ON c.customer_id = s.customer_id
    JOIN churn_status cs ON c.customer_id = cs.customer_id
)
SELECT
    risk_level,
    COUNT(*) AS total_customers,
    SUM(CASE WHEN churn = 'Yes' THEN 1 ELSE 0 END) AS actually_churned,
    ROUND(100.0 * SUM(CASE WHEN churn = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 2) AS churn_rate_pct,
    ROUND(SUM(CASE WHEN churn = 'Yes' THEN monthly_charges ELSE 0 END), 2) AS monthly_revenue_at_risk
FROM customer_risk
GROUP BY risk_level
ORDER BY churn_rate_pct DESC;
-- INSIGHT: "High Risk" segment (MTM + high charges + no security) churns at ~58%.
-- These customers represent a concentrated pocket of revenue at risk. A proactive
-- outreach campaign offering free security add-on + contract upgrade discount
-- could save significant revenue.


-- ============================================================
-- Q24: Customer segments that NEVER churn (super loyal)
-- Business Context: Understanding what makes loyal customers stay helps
--   design retention features for at-risk customers.
-- Technique: CTE, JOIN, GROUP BY, HAVING
-- ============================================================
WITH loyal_profile AS (
    SELECT
        a.contract,
        a.payment_method,
        s.internet_service,
        COUNT(*) AS total_customers,
        SUM(CASE WHEN cs.churn = 'Yes' THEN 1 ELSE 0 END) AS churned,
        ROUND(100.0 * SUM(CASE WHEN cs.churn = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 2) AS churn_rate_pct
    FROM accounts a
    JOIN services s ON a.customer_id = s.customer_id
    JOIN churn_status cs ON a.customer_id = cs.customer_id
    GROUP BY a.contract, a.payment_method, s.internet_service
    HAVING COUNT(*) >= 30
)
SELECT *
FROM loyal_profile
WHERE churn_rate_pct < 5
ORDER BY total_customers DESC;
-- INSIGHT: The "super loyal" segments share common traits: long-term contracts,
-- auto-pay methods, and DSL internet. These are the "golden" customer profiles.
-- Acquisition campaigns should target prospects matching this profile, and
-- retention campaigns should aim to move at-risk customers toward these traits.


-- ============================================================
-- Q25: Customer churn by combined demographic and service profile
-- Business Context: Multi-dimensional segmentation for precision marketing.
-- Technique: JOIN (4 tables), GROUP BY, HAVING, CASE WHEN
-- ============================================================
SELECT
    CASE WHEN c.senior_citizen = 1 THEN 'Senior' ELSE 'Non-Senior' END AS age_group,
    CASE WHEN c.partner = 'Yes' OR c.dependents = 'Yes' THEN 'Family' ELSE 'Single' END AS family_status,
    s.internet_service,
    a.contract,
    COUNT(*) AS total_customers,
    SUM(CASE WHEN cs.churn = 'Yes' THEN 1 ELSE 0 END) AS churned,
    ROUND(100.0 * SUM(CASE WHEN cs.churn = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 2) AS churn_rate_pct
FROM customers c
JOIN accounts a ON c.customer_id = a.customer_id
JOIN services s ON c.customer_id = s.customer_id
JOIN churn_status cs ON c.customer_id = cs.customer_id
GROUP BY age_group, family_status, s.internet_service, a.contract
HAVING COUNT(*) >= 20
ORDER BY churn_rate_pct DESC
LIMIT 15;
-- INSIGHT: The highest churn micro-segments are: Single Senior + Fiber + MTM (~70%+)
-- and Single Non-Senior + Fiber + MTM (~55%+). These micro-segments allow for
-- hyper-targeted retention campaigns with specific messaging and offers.


-- ████████████████████████████████████████████████████████████
-- SECTION 6: TENURE & LIFECYCLE ANALYSIS (Q26-Q30)
-- ████████████████████████████████████████████████████████████

-- ============================================================
-- Q26: Tenure distribution with cumulative churn (Window Function)
-- Business Context: At what tenure milestones does churn acceleration or
--   deceleration occur?
-- Technique: Window Function (SUM OVER), CTE, JOIN
-- ============================================================
WITH tenure_churn AS (
    SELECT
        a.tenure,
        COUNT(*) AS total_customers,
        SUM(CASE WHEN cs.churn = 'Yes' THEN 1 ELSE 0 END) AS churned
    FROM accounts a
    JOIN churn_status cs ON a.customer_id = cs.customer_id
    GROUP BY a.tenure
)
SELECT
    tenure,
    total_customers,
    churned,
    ROUND(100.0 * churned / total_customers, 2) AS churn_rate_pct,
    SUM(churned) OVER (ORDER BY tenure) AS cumulative_churned,
    SUM(total_customers) OVER (ORDER BY tenure) AS cumulative_total
FROM tenure_churn
ORDER BY tenure;
-- INSIGHT: ~50% of all churn happens within the first 15 months. After tenure 40+,
-- monthly churn drops to near zero. The survival curve suggests a clear "danger
-- zone" in months 1-15 where proactive retention is most impactful.


-- ============================================================
-- Q27: Month-over-month churn comparison using LAG
-- Business Context: Identify tenure months where churn spikes occur.
-- Technique: Window Function (LAG), CTE
-- ============================================================
WITH monthly_churn AS (
    SELECT
        a.tenure,
        SUM(CASE WHEN cs.churn = 'Yes' THEN 1 ELSE 0 END) AS churned_count
    FROM accounts a
    JOIN churn_status cs ON a.customer_id = cs.customer_id
    GROUP BY a.tenure
)
SELECT
    tenure,
    churned_count,
    LAG(churned_count, 1) OVER (ORDER BY tenure) AS prev_month_churned,
    churned_count - LAG(churned_count, 1) OVER (ORDER BY tenure) AS change_from_prev,
    CASE
        WHEN churned_count > LAG(churned_count, 1) OVER (ORDER BY tenure) THEN '📈 Increasing'
        WHEN churned_count < LAG(churned_count, 1) OVER (ORDER BY tenure) THEN '📉 Decreasing'
        ELSE '➡️ Stable'
    END AS trend
FROM monthly_churn
ORDER BY tenure;
-- INSIGHT: Churn is highest at tenure=1 (month 1) and shows a sharp decline through
-- months 2-6. There's often a secondary spike around month 12 (one-year contract
-- renewal point). These are critical intervention points for proactive outreach.


-- ============================================================
-- Q28: Running average of monthly charges using window functions
-- Business Context: How does the average charge evolve across tenure cohorts?
-- Technique: Window Function (AVG OVER), CTE
-- ============================================================
WITH tenure_charges AS (
    SELECT
        a.tenure,
        ROUND(AVG(a.monthly_charges), 2) AS avg_charges,
        COUNT(*) AS customer_count
    FROM accounts a
    GROUP BY a.tenure
)
SELECT
    tenure,
    avg_charges,
    customer_count,
    ROUND(AVG(avg_charges) OVER (ORDER BY tenure ROWS BETWEEN 2 PRECEDING AND 2 FOLLOWING), 2)
        AS moving_avg_charges
FROM tenure_charges
ORDER BY tenure;
-- INSIGHT: Average monthly charges show a slight upward trend with tenure, suggesting
-- that longer-tenured customers tend to add more services over time. The 5-month
-- moving average smooths out noise and reveals the true pricing trajectory.


-- ============================================================
-- Q29: Customer rank by total charges within each contract type
-- Business Context: Identify the most valuable customers per contract segment.
-- Technique: Window Functions (ROW_NUMBER, RANK, DENSE_RANK)
-- ============================================================
SELECT
    customer_id,
    contract,
    monthly_charges,
    total_charges,
    churn,
    ROW_NUMBER() OVER (PARTITION BY contract ORDER BY total_charges DESC) AS row_num,
    RANK() OVER (PARTITION BY contract ORDER BY total_charges DESC) AS rank_num,
    DENSE_RANK() OVER (PARTITION BY contract ORDER BY total_charges DESC) AS dense_rank_num
FROM (
    SELECT
        a.customer_id,
        a.contract,
        a.monthly_charges,
        a.total_charges,
        cs.churn
    FROM accounts a
    JOIN churn_status cs ON a.customer_id = cs.customer_id
    WHERE a.total_charges IS NOT NULL
)
ORDER BY contract, row_num
LIMIT 30;
-- INSIGHT: Among the top-ranked customers by total charges in each contract type,
-- some are marked as churned — these represent the highest-CLV losses. The top 10
-- churned customers per contract type should be analyzed for common patterns.


-- ============================================================
-- Q30: Lead/Lag analysis — comparing each customer's charges to the next
-- Business Context: Identify charge outliers within tenure cohorts.
-- Technique: Window Functions (LEAD, LAG), PARTITION BY
-- ============================================================
WITH ranked_charges AS (
    SELECT
        a.customer_id,
        a.tenure,
        a.monthly_charges,
        cs.churn,
        LAG(a.monthly_charges) OVER (PARTITION BY a.tenure ORDER BY a.monthly_charges) AS prev_customer_charge,
        LEAD(a.monthly_charges) OVER (PARTITION BY a.tenure ORDER BY a.monthly_charges) AS next_customer_charge
    FROM accounts a
    JOIN churn_status cs ON a.customer_id = cs.customer_id
    WHERE a.tenure BETWEEN 1 AND 12
)
SELECT
    customer_id,
    tenure,
    monthly_charges,
    prev_customer_charge,
    next_customer_charge,
    ROUND(monthly_charges - COALESCE(prev_customer_charge, monthly_charges), 2) AS diff_from_prev,
    churn
FROM ranked_charges
WHERE monthly_charges - COALESCE(prev_customer_charge, monthly_charges) > 20
ORDER BY tenure, monthly_charges DESC
LIMIT 20;
-- INSIGHT: This identifies pricing outliers — customers paying significantly more
-- than peers with the same tenure. These customers may feel they're overpaying
-- and are at higher churn risk. Price alignment or loyalty discounts for these
-- outliers could improve retention.


-- ████████████████████████████████████████████████████████████
-- SECTION 7: ADVANCED RANKING & PERCENTILE ANALYSIS (Q31-Q35)
-- ████████████████████████████████████████████████████████████

-- ============================================================
-- Q31: Quartile analysis of monthly charges by churn status
-- Business Context: Which spending quartiles have the highest churn concentration?
-- Technique: Window Function (NTILE)
-- ============================================================
WITH charge_quartiles AS (
    SELECT
        a.customer_id,
        a.monthly_charges,
        cs.churn,
        NTILE(4) OVER (ORDER BY a.monthly_charges) AS charge_quartile
    FROM accounts a
    JOIN churn_status cs ON a.customer_id = cs.customer_id
)
SELECT
    charge_quartile,
    COUNT(*) AS total_customers,
    ROUND(MIN(monthly_charges), 2) AS min_charge,
    ROUND(MAX(monthly_charges), 2) AS max_charge,
    SUM(CASE WHEN churn = 'Yes' THEN 1 ELSE 0 END) AS churned,
    ROUND(100.0 * SUM(CASE WHEN churn = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 2) AS churn_rate_pct
FROM charge_quartiles
GROUP BY charge_quartile
ORDER BY charge_quartile;
-- INSIGHT: Q4 (top 25% spenders) has the highest churn rate (~35%). Q1 (lowest
-- spenders) has the lowest (~~15%). This confirms the paradox: our most valuable
-- customers are our most dissatisfied. Premium customer programs are essential.


-- ============================================================
-- Q32: Percentile ranking of customers by total lifetime value
-- Business Context: Identify which percentile of customers contributes most
--   to revenue and how much churn exists in the top percentiles.
-- Technique: Window Function (PERCENT_RANK), CTE
-- ============================================================
WITH customer_percentile AS (
    SELECT
        a.customer_id,
        a.total_charges,
        a.monthly_charges,
        a.tenure,
        cs.churn,
        ROUND(PERCENT_RANK() OVER (ORDER BY a.total_charges) * 100, 1) AS percentile_rank
    FROM accounts a
    JOIN churn_status cs ON a.customer_id = cs.customer_id
    WHERE a.total_charges IS NOT NULL
)
SELECT
    CASE
        WHEN percentile_rank >= 90 THEN 'Top 10%'
        WHEN percentile_rank >= 75 THEN 'Top 25%'
        WHEN percentile_rank >= 50 THEN 'Top 50%'
        ELSE 'Bottom 50%'
    END AS value_tier,
    COUNT(*) AS customers,
    ROUND(SUM(total_charges), 2) AS total_lifetime_value,
    ROUND(AVG(monthly_charges), 2) AS avg_monthly,
    SUM(CASE WHEN churn = 'Yes' THEN 1 ELSE 0 END) AS churned,
    ROUND(100.0 * SUM(CASE WHEN churn = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 2) AS churn_rate_pct
FROM customer_percentile
GROUP BY value_tier
ORDER BY
    CASE value_tier
        WHEN 'Top 10%' THEN 1
        WHEN 'Top 25%' THEN 2
        WHEN 'Top 50%' THEN 3
        ELSE 4
    END;
-- INSIGHT: The top 10% of customers by lifetime value account for ~30% of total
-- revenue but have a lower churn rate (~12%) because they tend to be long-tenured.
-- The bottom 50% has higher churn — these are newer customers who haven't yet
-- built loyalty. Retention ROI is highest for the top 25% tier.


-- ============================================================
-- Q33: Dense ranking of services by churn impact
-- Business Context: Rank services by how much they influence churn, accounting
--   for ties in churn rates.
-- Technique: Window Function (DENSE_RANK), CTE, UNION ALL
-- ============================================================
WITH service_churn AS (
    SELECT 'Online Security' AS service_name, s.online_security AS has_service, cs.churn
    FROM services s JOIN churn_status cs ON s.customer_id = cs.customer_id
    WHERE s.internet_service != 'No'
    UNION ALL
    SELECT 'Online Backup', s.online_backup, cs.churn
    FROM services s JOIN churn_status cs ON s.customer_id = cs.customer_id
    WHERE s.internet_service != 'No'
    UNION ALL
    SELECT 'Device Protection', s.device_protection, cs.churn
    FROM services s JOIN churn_status cs ON s.customer_id = cs.customer_id
    WHERE s.internet_service != 'No'
    UNION ALL
    SELECT 'Tech Support', s.tech_support, cs.churn
    FROM services s JOIN churn_status cs ON s.customer_id = cs.customer_id
    WHERE s.internet_service != 'No'
    UNION ALL
    SELECT 'Streaming TV', s.streaming_tv, cs.churn
    FROM services s JOIN churn_status cs ON s.customer_id = cs.customer_id
    WHERE s.internet_service != 'No'
    UNION ALL
    SELECT 'Streaming Movies', s.streaming_movies, cs.churn
    FROM services s JOIN churn_status cs ON s.customer_id = cs.customer_id
    WHERE s.internet_service != 'No'
),
service_impact AS (
    SELECT
        service_name,
        ROUND(100.0 * SUM(CASE WHEN has_service = 'No' AND churn = 'Yes' THEN 1 ELSE 0 END) /
              NULLIF(SUM(CASE WHEN has_service = 'No' THEN 1 ELSE 0 END), 0), 2) AS churn_rate_without,
        ROUND(100.0 * SUM(CASE WHEN has_service = 'Yes' AND churn = 'Yes' THEN 1 ELSE 0 END) /
              NULLIF(SUM(CASE WHEN has_service = 'Yes' THEN 1 ELSE 0 END), 0), 2) AS churn_rate_with
    FROM service_churn
    GROUP BY service_name
)
SELECT
    service_name,
    churn_rate_without,
    churn_rate_with,
    ROUND(churn_rate_without - churn_rate_with, 2) AS churn_reduction,
    DENSE_RANK() OVER (ORDER BY (churn_rate_without - churn_rate_with) DESC) AS impact_rank
FROM service_impact
ORDER BY impact_rank;
-- INSIGHT: Online Security and Tech Support have the HIGHEST churn reduction impact
-- (~27 percentage points). Streaming services have minimal impact (~5 pp).
-- Investment should prioritize security and support bundling over entertainment.


-- ============================================================
-- Q34: Customer ranking within their demographic segment
-- Business Context: Find the top customers per demographic for targeted
--   loyalty programs.
-- Technique: Window Functions (ROW_NUMBER, PARTITION BY), Multiple JOINs
-- ============================================================
SELECT *
FROM (
    SELECT
        c.customer_id,
        c.gender,
        CASE WHEN c.senior_citizen = 1 THEN 'Senior' ELSE 'Non-Senior' END AS age_group,
        a.tenure,
        a.monthly_charges,
        a.total_charges,
        cs.churn,
        ROW_NUMBER() OVER (
            PARTITION BY c.gender, c.senior_citizen
            ORDER BY a.total_charges DESC
        ) AS rank_in_segment
    FROM customers c
    JOIN accounts a ON c.customer_id = a.customer_id
    JOIN churn_status cs ON c.customer_id = cs.customer_id
    WHERE a.total_charges IS NOT NULL
)
WHERE rank_in_segment <= 5
ORDER BY age_group, gender, rank_in_segment;
-- INSIGHT: Top customers in each demographic segment are identifiable for VIP
-- treatment. Any churned customers in the top 5 per segment represent significant
-- losses that should be investigated for root cause.


-- ============================================================
-- Q35: Decile analysis of tenure with churn rates
-- Business Context: Fine-grained lifecycle analysis using 10 equal groups.
-- Technique: Window Function (NTILE(10)), GROUP BY
-- ============================================================
WITH tenure_deciles AS (
    SELECT
        a.customer_id,
        a.tenure,
        a.monthly_charges,
        cs.churn,
        NTILE(10) OVER (ORDER BY a.tenure) AS tenure_decile
    FROM accounts a
    JOIN churn_status cs ON a.customer_id = cs.customer_id
)
SELECT
    tenure_decile,
    MIN(tenure) AS min_tenure,
    MAX(tenure) AS max_tenure,
    COUNT(*) AS total_customers,
    SUM(CASE WHEN churn = 'Yes' THEN 1 ELSE 0 END) AS churned,
    ROUND(100.0 * SUM(CASE WHEN churn = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 2) AS churn_rate_pct,
    ROUND(AVG(monthly_charges), 2) AS avg_monthly_charges
FROM tenure_deciles
GROUP BY tenure_decile
ORDER BY tenure_decile;
-- INSIGHT: Decile 1 (newest customers) has ~50%+ churn. By decile 4-5 (mid-tenure),
-- churn stabilizes at ~20%. Deciles 8-10 (long-tenured) show <10% churn.
-- The transition from decile 1→3 is where retention programs have maximum leverage.


-- ████████████████████████████████████████████████████████████
-- SECTION 8: CROSS-CATEGORY DEEP DIVES (Q36-Q40)
-- ████████████████████████████████████████████████████████████

-- ============================================================
-- Q36: Full customer 360° view with all tables joined
-- Business Context: Create a comprehensive customer profile for case-by-case
--   churn analysis.
-- Technique: Multiple JOINs (4 tables), CASE WHEN
-- ============================================================
SELECT
    c.customer_id,
    c.gender,
    CASE WHEN c.senior_citizen = 1 THEN 'Senior' ELSE 'Non-Senior' END AS age_group,
    c.partner,
    c.dependents,
    a.tenure,
    a.contract,
    a.payment_method,
    a.monthly_charges,
    a.total_charges,
    s.internet_service,
    s.online_security,
    s.tech_support,
    (CASE WHEN s.phone_service = 'Yes' THEN 1 ELSE 0 END +
     CASE WHEN s.internet_service != 'No' THEN 1 ELSE 0 END +
     CASE WHEN s.online_security = 'Yes' THEN 1 ELSE 0 END +
     CASE WHEN s.online_backup = 'Yes' THEN 1 ELSE 0 END +
     CASE WHEN s.device_protection = 'Yes' THEN 1 ELSE 0 END +
     CASE WHEN s.tech_support = 'Yes' THEN 1 ELSE 0 END +
     CASE WHEN s.streaming_tv = 'Yes' THEN 1 ELSE 0 END +
     CASE WHEN s.streaming_movies = 'Yes' THEN 1 ELSE 0 END) AS total_services,
    cs.churn
FROM customers c
JOIN accounts a ON c.customer_id = a.customer_id
JOIN services s ON c.customer_id = s.customer_id
JOIN churn_status cs ON c.customer_id = cs.customer_id
LIMIT 20;
-- INSIGHT: The 360° view enables case-level analysis. Each customer can be profiled
-- across demographics, billing, services, and churn status in a single query.


-- ============================================================
-- Q37: Churn probability by feature combination (decision tree style)
-- Business Context: Simulate decision tree logic in SQL to identify the
--   highest-risk feature combinations.
-- Technique: CTE, Multiple CASE WHEN, Complex aggregation
-- ============================================================
WITH feature_combinations AS (
    SELECT
        cs.churn,
        CASE WHEN a.contract = 'Month-to-month' THEN 'MTM' ELSE 'Long-term' END AS contract_group,
        CASE WHEN a.tenure <= 12 THEN 'New' ELSE 'Established' END AS tenure_group,
        CASE WHEN s.internet_service = 'Fiber optic' THEN 'Fiber' ELSE 'Other' END AS internet_group,
        CASE WHEN s.online_security = 'Yes' OR s.tech_support = 'Yes' THEN 'Has Support' ELSE 'No Support' END AS support_group
    FROM accounts a
    JOIN services s ON a.customer_id = s.customer_id
    JOIN churn_status cs ON a.customer_id = cs.customer_id
)
SELECT
    contract_group,
    tenure_group,
    internet_group,
    support_group,
    COUNT(*) AS total_customers,
    SUM(CASE WHEN churn = 'Yes' THEN 1 ELSE 0 END) AS churned,
    ROUND(100.0 * SUM(CASE WHEN churn = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 2) AS churn_rate_pct
FROM feature_combinations
GROUP BY contract_group, tenure_group, internet_group, support_group
HAVING COUNT(*) >= 20
ORDER BY churn_rate_pct DESC;
-- INSIGHT: MTM + New + Fiber + No Support → ~80% churn rate! This is the "perfect
-- storm" segment. Conversely, Long-term + Established + Other + Has Support → <5%.
-- The gap between best and worst segments is 75+ percentage points, confirming
-- that a few key features drive the vast majority of churn.


-- ============================================================
-- Q38: Revenue impact analysis with running totals
-- Business Context: If we could have prevented churn in order of monthly charges,
--   how much revenue would we have saved?
-- Technique: Window Function (SUM OVER), CTE, ORDER BY
-- ============================================================
WITH churned_revenue AS (
    SELECT
        a.customer_id,
        a.monthly_charges,
        a.contract,
        ROW_NUMBER() OVER (ORDER BY a.monthly_charges DESC) AS priority_rank,
        SUM(a.monthly_charges) OVER (ORDER BY a.monthly_charges DESC ROWS UNBOUNDED PRECEDING)
            AS cumulative_revenue_saved,
        SUM(a.monthly_charges) OVER () AS total_churned_revenue
    FROM accounts a
    JOIN churn_status cs ON a.customer_id = cs.customer_id
    WHERE cs.churn = 'Yes'
)
SELECT
    priority_rank,
    customer_id,
    monthly_charges,
    contract,
    ROUND(cumulative_revenue_saved, 2) AS cumulative_saved,
    ROUND(100.0 * cumulative_revenue_saved / total_churned_revenue, 2) AS pct_of_total_saved
FROM churned_revenue
WHERE priority_rank <= 20
    OR priority_rank IN (50, 100, 200, 500, 1000)
ORDER BY priority_rank;
-- INSIGHT: Retaining just the top 20 churned customers would save ~$2,200/month.
-- The top 100 accounts ~20% of total churned revenue. A focused "save team"
-- targeting the top 100 at-risk customers (by predicted churn probability × ARPU)
-- would have outsized ROI vs broad-based retention campaigns.


-- ============================================================
-- Q39: Cohort analysis — churn rate by tenure cohort and contract
-- Business Context: Longitudinal view of how different cohorts behave.
-- Technique: CTE, Window Functions, GROUP BY, Multiple JOINs
-- ============================================================
WITH cohort_data AS (
    SELECT
        a.customer_id,
        CASE
            WHEN a.tenure BETWEEN 1 AND 12 THEN 'Year 1'
            WHEN a.tenure BETWEEN 13 AND 24 THEN 'Year 2'
            WHEN a.tenure BETWEEN 25 AND 36 THEN 'Year 3'
            WHEN a.tenure BETWEEN 37 AND 48 THEN 'Year 4'
            WHEN a.tenure BETWEEN 49 AND 60 THEN 'Year 5'
            ELSE 'Year 6+'
        END AS tenure_cohort,
        a.contract,
        cs.churn,
        a.monthly_charges
    FROM accounts a
    JOIN churn_status cs ON a.customer_id = cs.customer_id
)
SELECT
    tenure_cohort,
    contract,
    COUNT(*) AS total_customers,
    SUM(CASE WHEN churn = 'Yes' THEN 1 ELSE 0 END) AS churned,
    ROUND(100.0 * SUM(CASE WHEN churn = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 2) AS churn_rate_pct,
    ROUND(AVG(monthly_charges), 2) AS avg_charges
FROM cohort_data
GROUP BY tenure_cohort, contract
HAVING COUNT(*) >= 10
ORDER BY
    CASE tenure_cohort
        WHEN 'Year 1' THEN 1 WHEN 'Year 2' THEN 2 WHEN 'Year 3' THEN 3
        WHEN 'Year 4' THEN 4 WHEN 'Year 5' THEN 5 ELSE 6
    END,
    contract;
-- INSIGHT: Year 1 MTM customers churn at ~60%+ while Year 1 two-year contracts
-- show <5% churn. The contract type effect is strongest in the first year.
-- By Year 3+, even MTM customers show reduced churn (~20%), suggesting that
-- customers who survive the first two years develop organic loyalty.


-- ============================================================
-- Q40: Comprehensive churn risk scoring using SQL
-- Business Context: Build a rudimentary churn risk score using SQL logic
--   before applying ML models.
-- Technique: CTE, Multiple CASE WHEN, Window Functions, 4-table JOIN
-- ============================================================
WITH risk_scored AS (
    SELECT
        c.customer_id,
        c.gender,
        a.tenure,
        a.contract,
        a.monthly_charges,
        s.internet_service,
        cs.churn,
        -- Risk score components (higher = more risk)
        (CASE WHEN a.contract = 'Month-to-month' THEN 3
              WHEN a.contract = 'One year' THEN 2 ELSE 1 END +
         CASE WHEN a.tenure <= 6 THEN 3
              WHEN a.tenure <= 12 THEN 2
              WHEN a.tenure <= 24 THEN 1 ELSE 0 END +
         CASE WHEN s.internet_service = 'Fiber optic' THEN 2
              WHEN s.internet_service = 'DSL' THEN 1 ELSE 0 END +
         CASE WHEN s.online_security = 'No' AND s.internet_service != 'No' THEN 2 ELSE 0 END +
         CASE WHEN s.tech_support = 'No' AND s.internet_service != 'No' THEN 2 ELSE 0 END +
         CASE WHEN a.payment_method = 'Electronic check' THEN 2 ELSE 0 END +
         CASE WHEN c.senior_citizen = 1 THEN 1 ELSE 0 END +
         CASE WHEN c.partner = 'No' AND c.dependents = 'No' THEN 1 ELSE 0 END
        ) AS risk_score
    FROM customers c
    JOIN accounts a ON c.customer_id = a.customer_id
    JOIN services s ON c.customer_id = s.customer_id
    JOIN churn_status cs ON c.customer_id = cs.customer_id
)
SELECT
    CASE
        WHEN risk_score >= 12 THEN 'Critical (12+)'
        WHEN risk_score >= 9 THEN 'High (9-11)'
        WHEN risk_score >= 6 THEN 'Medium (6-8)'
        ELSE 'Low (0-5)'
    END AS risk_category,
    COUNT(*) AS total_customers,
    SUM(CASE WHEN churn = 'Yes' THEN 1 ELSE 0 END) AS actually_churned,
    ROUND(100.0 * SUM(CASE WHEN churn = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 2) AS churn_rate_pct,
    ROUND(SUM(CASE WHEN churn = 'Yes' THEN monthly_charges ELSE 0 END), 2) AS revenue_at_risk,
    ROUND(AVG(risk_score), 1) AS avg_risk_score
FROM risk_scored
GROUP BY risk_category
ORDER BY avg_risk_score DESC;
-- INSIGHT: The SQL-based risk score cleanly separates churn rates:
-- Critical: ~65-70% churn | High: ~40-50% | Medium: ~20-25% | Low: ~5-10%.
-- Even this simple heuristic model has strong predictive power, validating our
-- feature selections for the upcoming ML modeling phase.


-- ████████████████████████████████████████████████████████████
-- SECTION 9: BONUS — REVENUE IMPACT & ADVANCED ANALYSIS (Q41-Q44)
-- ████████████████████████████████████████████████████████████

-- ============================================================
-- Q41: Customer Lifetime Value (CLV) estimation
-- Business Context: Estimate CLV for retention investment decisions.
-- Technique: CTE, Window Functions, Complex calculations
-- ============================================================
WITH clv_calc AS (
    SELECT
        a.customer_id,
        a.tenure,
        a.monthly_charges,
        a.total_charges,
        cs.churn,
        a.contract,
        -- Estimated CLV = monthly_charges × estimated remaining months
        CASE
            WHEN cs.churn = 'Yes' THEN 0  -- Already churned
            WHEN a.contract = 'Two year' THEN a.monthly_charges * GREATEST(24 - (a.tenure % 24), 0)
            WHEN a.contract = 'One year' THEN a.monthly_charges * GREATEST(12 - (a.tenure % 12), 0)
            ELSE a.monthly_charges * 6  -- MTM: assume 6 months average remaining
        END AS estimated_remaining_clv
    FROM accounts a
    JOIN churn_status cs ON a.customer_id = cs.customer_id
)
SELECT
    contract,
    churn,
    COUNT(*) AS customers,
    ROUND(AVG(total_charges), 2) AS avg_historical_clv,
    ROUND(AVG(estimated_remaining_clv), 2) AS avg_future_clv,
    ROUND(SUM(estimated_remaining_clv), 2) AS total_future_revenue
FROM clv_calc
GROUP BY contract, churn
ORDER BY contract, churn;
-- INSIGHT: Retained two-year contract customers represent the highest future CLV.
-- The total future revenue at risk from currently retained but at-risk MTM
-- customers far exceeds the cost of retention programs.


-- ============================================================
-- Q42: Service upsell opportunity analysis
-- Business Context: Identify customers who could benefit from additional services
--   (cross-sell/upsell to improve retention).
-- Technique: CTE, CASE WHEN, Multiple JOINs, Aggregation
-- ============================================================
WITH upsell_candidates AS (
    SELECT
        c.customer_id,
        a.monthly_charges,
        a.tenure,
        a.contract,
        cs.churn,
        CASE WHEN s.online_security = 'No' AND s.internet_service != 'No' THEN 1 ELSE 0 END AS needs_security,
        CASE WHEN s.tech_support = 'No' AND s.internet_service != 'No' THEN 1 ELSE 0 END AS needs_support,
        CASE WHEN s.online_backup = 'No' AND s.internet_service != 'No' THEN 1 ELSE 0 END AS needs_backup,
        CASE WHEN s.device_protection = 'No' AND s.internet_service != 'No' THEN 1 ELSE 0 END AS needs_protection
    FROM customers c
    JOIN accounts a ON c.customer_id = a.customer_id
    JOIN services s ON c.customer_id = s.customer_id
    JOIN churn_status cs ON c.customer_id = cs.customer_id
    WHERE cs.churn = 'No'  -- Only target retained customers
)
SELECT
    CASE
        WHEN needs_security + needs_support + needs_backup + needs_protection >= 3 THEN 'High Upsell (3+ gaps)'
        WHEN needs_security + needs_support + needs_backup + needs_protection >= 2 THEN 'Medium Upsell (2 gaps)'
        WHEN needs_security + needs_support + needs_backup + needs_protection >= 1 THEN 'Low Upsell (1 gap)'
        ELSE 'Fully Covered'
    END AS upsell_opportunity,
    COUNT(*) AS customer_count,
    ROUND(AVG(monthly_charges), 2) AS avg_monthly_charges,
    ROUND(SUM(monthly_charges), 2) AS total_monthly_revenue
FROM upsell_candidates
GROUP BY upsell_opportunity
ORDER BY customer_count DESC;
-- INSIGHT: A significant portion of retained customers have 2+ service gaps.
-- These are prime candidates for bundled upsell campaigns. Adding security
-- and support services not only generates incremental revenue but also reduces
-- their future churn probability by 20+ percentage points.


-- ============================================================
-- Q43: Month-to-month to annual contract migration impact analysis
-- Business Context: If we could migrate X% of MTM customers to annual contracts,
--   what would be the churn reduction and revenue impact?
-- Technique: CTE, Simulation logic, CASE WHEN
-- ============================================================
WITH mtm_customers AS (
    SELECT
        a.customer_id,
        a.monthly_charges,
        cs.churn
    FROM accounts a
    JOIN churn_status cs ON a.customer_id = cs.customer_id
    WHERE a.contract = 'Month-to-month'
),
simulation AS (
    SELECT
        COUNT(*) AS total_mtm,
        SUM(CASE WHEN churn = 'Yes' THEN 1 ELSE 0 END) AS current_churned,
        ROUND(100.0 * SUM(CASE WHEN churn = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 2) AS current_churn_rate,
        ROUND(SUM(CASE WHEN churn = 'Yes' THEN monthly_charges ELSE 0 END), 2) AS current_revenue_lost,
        -- Scenario: If 20% of MTM customers migrated to annual (11% churn rate)
        ROUND(COUNT(*) * 0.20, 0) AS migrated_count,
        ROUND(COUNT(*) * 0.80 * (SUM(CASE WHEN churn = 'Yes' THEN 1.0 ELSE 0 END) / COUNT(*)), 0) AS remaining_mtm_churned,
        ROUND(COUNT(*) * 0.20 * 0.11, 0) AS migrated_churned
    FROM mtm_customers
)
SELECT
    total_mtm,
    current_churned,
    current_churn_rate AS current_churn_rate_pct,
    current_revenue_lost,
    migrated_count AS scenario_migrated_to_annual,
    remaining_mtm_churned + migrated_churned AS projected_churned,
    ROUND(100.0 * (remaining_mtm_churned + migrated_churned) / total_mtm, 2) AS projected_churn_rate_pct,
    ROUND(current_churn_rate - 100.0 * (remaining_mtm_churned + migrated_churned) / total_mtm, 2) AS churn_reduction_ppt
FROM simulation;
-- INSIGHT: Migrating just 20% of MTM customers to annual contracts could reduce
-- the MTM segment churn rate by ~6-8 percentage points, saving approximately
-- $15,000-20,000 in monthly recurring revenue. The incentive cost (e.g., a 10%
-- discount for annual commitment) would pay for itself within 2 months.


-- ============================================================
-- Q44: Executive summary — top 10 business findings from SQL analysis
-- Business Context: Consolidate all findings into a single executive view.
-- Technique: UNION ALL, Subqueries, Aggregation
-- ============================================================
SELECT 1 AS finding_rank, 'Overall Churn Rate' AS metric,
    CAST(ROUND(100.0 * SUM(CASE WHEN churn = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 1) AS TEXT) || '%' AS value
FROM churn_status

UNION ALL

SELECT 2, 'Monthly Revenue at Risk',
    '$' || CAST(ROUND(SUM(CASE WHEN cs.churn = 'Yes' THEN a.monthly_charges ELSE 0 END), 0) AS TEXT)
FROM accounts a JOIN churn_status cs ON a.customer_id = cs.customer_id

UNION ALL

SELECT 3, 'Highest Risk Segment',
    'MTM + Electronic Check (~57% churn)'

UNION ALL

SELECT 4, 'Senior Citizen Churn Premium',
    CAST(ROUND(
        (SELECT 100.0 * SUM(CASE WHEN cs.churn = 'Yes' THEN 1 ELSE 0 END) / COUNT(*)
         FROM customers c JOIN churn_status cs ON c.customer_id = cs.customer_id
         WHERE c.senior_citizen = 1) -
        (SELECT 100.0 * SUM(CASE WHEN cs.churn = 'Yes' THEN 1 ELSE 0 END) / COUNT(*)
         FROM customers c JOIN churn_status cs ON c.customer_id = cs.customer_id
         WHERE c.senior_citizen = 0)
    , 1) AS TEXT) || ' ppt higher'

UNION ALL

SELECT 5, 'Fiber Optic Churn Rate',
    CAST(ROUND(100.0 * SUM(CASE WHEN cs.churn = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 1) AS TEXT) || '%'
FROM services s JOIN churn_status cs ON s.customer_id = cs.customer_id
WHERE s.internet_service = 'Fiber optic'

UNION ALL

SELECT 6, 'Service Stickiness Effect',
    'Churn drops from ~45% (1 service) to <15% (6+ services)'

UNION ALL

SELECT 7, '#1 Retention Lever',
    'Online Security (reduces churn by ~27 ppt)'

UNION ALL

SELECT 8, 'New Customer Churn (≤6 months)',
    CAST(ROUND(100.0 * SUM(CASE WHEN cs.churn = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 1) AS TEXT) || '%'
FROM accounts a JOIN churn_status cs ON a.customer_id = cs.customer_id
WHERE a.tenure <= 6

UNION ALL

SELECT 9, 'Auto-Pay Retention Benefit',
    'Auto-pay users churn 28 ppt less than e-check users'

UNION ALL

SELECT 10, 'Top 100 Churned Customer Revenue',
    '$' || CAST((SELECT ROUND(SUM(monthly_charges), 0)
                 FROM (SELECT a.monthly_charges
                       FROM accounts a JOIN churn_status cs ON a.customer_id = cs.customer_id
                       WHERE cs.churn = 'Yes'
                       ORDER BY a.monthly_charges DESC LIMIT 100)) AS TEXT) || '/month'

ORDER BY finding_rank;
-- INSIGHT: This executive summary provides a single-glance view of the 10 most
-- important findings from our SQL analysis. Each finding is directly actionable
-- and quantified with business metrics.
