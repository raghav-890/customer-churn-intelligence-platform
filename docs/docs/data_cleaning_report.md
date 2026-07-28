# Phase 3: Data Cleaning Report

## Customer Churn Intelligence Platform

> **Note:** The complete executable code for this phase is available in `notebooks/01_data_cleaning.ipynb` and `src/data_cleaning.py`.

---

## 1. Objective

Transform the raw IBM Telco Customer Churn dataset into a clean, analytics-ready format by addressing missing values, data type inconsistencies, and structural errors.

## 2. Dataset Overview (Pre-Cleaning)

- **Source File:** `data/raw/telco_customer_churn.csv`
- **Initial Shape:** 7,043 rows × 21 columns
- **Initial State:** Contained hidden missing values and inconsistent formatting.

## 3. Cleaning Operations Performed

### 3.1. Handling Missing Values
- **Issue:** The `TotalCharges` column was stored as a string and contained 11 blank spaces (`" "`) instead of proper `NaN` values.
- **Business Rationale:** Upon investigation, all 11 rows had `tenure = 0`. These represent brand new customers who have not yet received their first bill. 
- **Action Taken:** Imputed the blank values with `0.0` and converted the column to a `float64` numerical data type.

### 3.2. Data Type & Encoding Standardization
- **Issue:** The `SeniorCitizen` column was encoded as `0`/`1` (integer), whereas all other binary categorical columns (like Partner, Dependents) used `Yes`/`No` (string).
- **Action Taken:** Mapped `1` → `Yes` and `0` → `No` for consistency across the dataset.

### 3.3. Duplicate Detection
- **Issue:** Checking for data entry errors or duplicated customer records.
- **Action Taken:** Ran duplicate checks on both the entire row and specifically on `customerID`.
- **Result:** **0 duplicates found.** Data integrity verified.

### 3.4. Target Variable Preparation
- **Issue:** Machine learning models require numeric target variables, but `Churn` was `Yes`/`No`.
- **Action Taken:** Created a new numeric column `churn_flag` where `Yes = 1` and `No = 0`. Retained the original string column for visualizations.

### 3.5. Column Naming Conventions
- **Issue:** Raw column names used inconsistent casing (e.g., `customerID`, `MonthlyCharges`, `tenure`).
- **Action Taken:** Converted all 22 columns to standard Pythonic `snake_case` (e.g., `customer_id`, `monthly_charges`).

### 3.6. Outlier Analysis (Documentation Only)
- **Method:** Interquartile Range (IQR).
- **Finding:** No statistical outliers in `MonthlyCharges` or `tenure`. Upper-bound outliers exist in `TotalCharges` (values > $8,868).
- **Business Decision:** Do NOT remove these outliers. In telecom, extreme high values in total charges represent our most loyal, long-tenured premium customers, which are perfectly valid and highly important data points.

## 4. Final Output

- **Cleaned File:** `data/processed/telco_cleaned.csv`
- **Final Shape:** 7,043 rows × 22 columns (added `churn_flag`).
- **Data Quality:** 100% complete, 0 missing values, fully standardized for downstream EDA and ML pipelines.

---
*Phase 3 of 10 Complete | Next: Phase 4 — Exploratory Data Analysis*
