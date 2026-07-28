-- ============================================================
-- Customer Churn Intelligence Platform
-- Phase 2: Database Schema Design
-- ============================================================
-- Database: SQLite (portable, zero-config)
-- Schema: Normalized into 4 tables for meaningful JOINs
-- ============================================================

-- Drop tables if they exist (for re-runs)
DROP TABLE IF EXISTS churn_status;
DROP TABLE IF EXISTS accounts;
DROP TABLE IF EXISTS services;
DROP TABLE IF EXISTS customers;

-- ============================================================
-- Table 1: customers (Demographics)
-- ============================================================
CREATE TABLE customers (
    customer_id     TEXT PRIMARY KEY,
    gender          TEXT NOT NULL CHECK(gender IN ('Male', 'Female')),
    senior_citizen  INTEGER NOT NULL CHECK(senior_citizen IN (0, 1)),
    partner         TEXT NOT NULL CHECK(partner IN ('Yes', 'No')),
    dependents      TEXT NOT NULL CHECK(dependents IN ('Yes', 'No'))
);

-- ============================================================
-- Table 2: services (Service Subscriptions)
-- ============================================================
CREATE TABLE services (
    customer_id       TEXT PRIMARY KEY,
    phone_service     TEXT NOT NULL,
    multiple_lines    TEXT NOT NULL,
    internet_service  TEXT NOT NULL,
    online_security   TEXT NOT NULL,
    online_backup     TEXT NOT NULL,
    device_protection TEXT NOT NULL,
    tech_support      TEXT NOT NULL,
    streaming_tv      TEXT NOT NULL,
    streaming_movies  TEXT NOT NULL,
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);

-- ============================================================
-- Table 3: accounts (Billing & Contract)
-- ============================================================
CREATE TABLE accounts (
    customer_id       TEXT PRIMARY KEY,
    tenure            INTEGER NOT NULL,
    contract          TEXT NOT NULL,
    paperless_billing TEXT NOT NULL CHECK(paperless_billing IN ('Yes', 'No')),
    payment_method    TEXT NOT NULL,
    monthly_charges   REAL NOT NULL,
    total_charges     REAL,
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);

-- ============================================================
-- Table 4: churn_status (Target Variable)
-- ============================================================
CREATE TABLE churn_status (
    customer_id TEXT PRIMARY KEY,
    churn       TEXT NOT NULL CHECK(churn IN ('Yes', 'No')),
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);

-- ============================================================
-- Indexes for query performance
-- ============================================================
CREATE INDEX idx_customers_gender ON customers(gender);
CREATE INDEX idx_customers_senior ON customers(senior_citizen);
CREATE INDEX idx_services_internet ON services(internet_service);
CREATE INDEX idx_accounts_contract ON accounts(contract);
CREATE INDEX idx_accounts_tenure ON accounts(tenure);
CREATE INDEX idx_accounts_payment ON accounts(payment_method);
CREATE INDEX idx_churn_status ON churn_status(churn);
