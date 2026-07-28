# Phase 9: Power BI Dashboard Design Guide

## Customer Churn Intelligence Platform — Executive Dashboard Specification

> This document provides complete specifications for building the Power BI dashboard, including layout design, DAX measures, data model, and step-by-step instructions.

---

## 📁 Data Source

**File:** `powerbi/telco_powerbi_ready.csv`  
This file contains all original columns + 10 engineered features + model prediction columns.

### Import Instructions
1. Open Power BI Desktop
2. Get Data → Text/CSV → Select `telco_powerbi_ready.csv`
3. In Power Query Editor, verify data types:
   - Text: customer_id, gender, senior_citizen, partner, dependents, all service columns, contract, payment_method, churn
   - Whole Number: tenure, churn_flag, high_value_customer, service_count, auto_payment_flag, family_customer, contract_risk_score, is_new_customer, has_premium_support
   - Decimal: monthly_charges, total_charges, avg_monthly_charge, churn_probability
4. Click "Close & Apply"

---

## 📊 Data Model

Single flat table (denormalized for Power BI simplicity):

```
telco_customers
├── customer_id (PK)
├── Demographics: gender, senior_citizen, partner, dependents, family_customer
├── Services: phone_service, multiple_lines, internet_service, online_security,
│            online_backup, device_protection, tech_support, streaming_tv,
│            streaming_movies, service_count, has_premium_support
├── Account: tenure, contract, paperless_billing, payment_method,
│           monthly_charges, total_charges, avg_monthly_charge,
│           tenure_group, monthly_spend_category, contract_risk_score
├── Flags: high_value_customer, auto_payment_flag, is_new_customer
├── Target: churn, churn_flag
└── Prediction: churn_probability, predicted_churn
```

---

## 📐 DAX Measures

Create a "Measures" table with the following calculations:

```dax
// === KPI Measures ===

Total Customers = COUNTROWS(telco_customers)

Churned Customers = CALCULATE(COUNTROWS(telco_customers), telco_customers[churn] = "Yes")

Retained Customers = CALCULATE(COUNTROWS(telco_customers), telco_customers[churn] = "No")

Churn Rate = DIVIDE([Churned Customers], [Total Customers], 0)

Retention Rate = 1 - [Churn Rate]

// === Revenue Measures ===

Total Monthly Revenue = SUM(telco_customers[monthly_charges])

Revenue at Risk = CALCULATE(SUM(telco_customers[monthly_charges]), telco_customers[churn] = "Yes")

Revenue Retained = CALCULATE(SUM(telco_customers[monthly_charges]), telco_customers[churn] = "No")

Pct Revenue at Risk = DIVIDE([Revenue at Risk], [Total Monthly Revenue], 0)

Avg Monthly Charges = AVERAGE(telco_customers[monthly_charges])

Avg Monthly Charges Churned = CALCULATE(AVERAGE(telco_customers[monthly_charges]), telco_customers[churn] = "Yes")

Avg Monthly Charges Retained = CALCULATE(AVERAGE(telco_customers[monthly_charges]), telco_customers[churn] = "No")

// === Tenure Measures ===

Avg Tenure = AVERAGE(telco_customers[tenure])

Avg Tenure Churned = CALCULATE(AVERAGE(telco_customers[tenure]), telco_customers[churn] = "Yes")

Avg Tenure Retained = CALCULATE(AVERAGE(telco_customers[tenure]), telco_customers[churn] = "No")

// === Service Measures ===

Avg Services = AVERAGE(telco_customers[service_count])

High Value Count = CALCULATE(COUNTROWS(telco_customers), telco_customers[high_value_customer] = 1)

Auto Pay Rate = DIVIDE(
    CALCULATE(COUNTROWS(telco_customers), telco_customers[auto_payment_flag] = 1),
    [Total Customers], 0
)

// === Prediction Measures ===

High Risk Customers = CALCULATE(
    COUNTROWS(telco_customers),
    telco_customers[churn_probability] >= 0.6
)

Medium Risk Customers = CALCULATE(
    COUNTROWS(telco_customers),
    telco_customers[churn_probability] >= 0.3,
    telco_customers[churn_probability] < 0.6
)

Low Risk Customers = CALCULATE(
    COUNTROWS(telco_customers),
    telco_customers[churn_probability] < 0.3
)
```

---

## 🎨 Dashboard Layout — 3 Pages

### Page 1: Executive Overview

```
┌────────────────────────────────────────────────────────────────┐
│ CUSTOMER CHURN INTELLIGENCE PLATFORM — Executive Dashboard     │
├────────────┬────────────┬────────────┬────────────────────────┤
│ 📊 Total   │ 📉 Churn   │ 💰 Revenue │ 📏 Avg Tenure         │
│ Customers  │ Rate       │ at Risk    │                        │
│ 7,043      │ 26.5%      │ $139,131   │ 32.4 months            │
├────────────┴────────────┴────────────┴────────────────────────┤
│                                                                │
│  ┌──────────────────────┐  ┌──────────────────────┐           │
│  │   Churn by Contract  │  │  Churn by Internet   │           │
│  │   (Donut Chart)      │  │  Service (Bar)       │           │
│  └──────────────────────┘  └──────────────────────┘           │
│                                                                │
│  ┌──────────────────────────────────────────────┐             │
│  │   Churn Rate by Tenure Group (Line + Bar)    │             │
│  └──────────────────────────────────────────────┘             │
│                                                                │
│  ┌─── SLICERS ──────────────────────────────────┐             │
│  │ Gender | Senior | Contract | Internet | Pay  │             │
│  └──────────────────────────────────────────────┘             │
└────────────────────────────────────────────────────────────────┘
```

**Components:**
1. **KPI Cards** (top row): Total Customers, Churn Rate (with red conditional formatting if >25%), Revenue at Risk, Avg Tenure
2. **Donut Chart**: Churn distribution by Contract Type
3. **Clustered Bar Chart**: Churn rate by Internet Service
4. **Combo Chart**: Tenure group (bars = count, line = churn rate %)
5. **Slicers**: Gender, Senior Citizen, Contract, Internet Service, Payment Method

### Page 2: Customer Deep Dive

```
┌────────────────────────────────────────────────────────────────┐
│ CUSTOMER DEEP DIVE                                             │
├────────────────────────────────┬───────────────────────────────┤
│   Service Adoption Matrix      │  Payment Method Analysis     │
│   (Heatmap/Multi-bar)          │  (Stacked Bar)               │
├────────────────────────────────┼───────────────────────────────┤
│   Monthly Charges Distribution │  Customer Segmentation       │
│   (Histogram by Churn)         │  (Scatter: Charges vs Tenure)│
├────────────────────────────────┴───────────────────────────────┤
│   Revenue at Risk by Segment (Treemap/Waterfall)              │
└────────────────────────────────────────────────────────────────┘
```

### Page 3: Prediction & Action

```
┌────────────────────────────────────────────────────────────────┐
│ CHURN PREDICTION & ACTION CENTER                               │
├────────────┬────────────┬─────────────────────────────────────┤
│ 🔴 High    │ 🟡 Medium  │ 🟢 Low Risk                        │
│ Risk: 842  │ Risk: 1,205│ Customers: 4,996                   │
├────────────┴────────────┴─────────────────────────────────────┤
│                                                                │
│  ┌──────────────────────┐  ┌──────────────────────┐           │
│  │ Feature Importance   │  │  Risk Distribution   │           │
│  │ (Horizontal Bar)     │  │  (Gauge/Donut)       │           │
│  └──────────────────────┘  └──────────────────────┘           │
│                                                                │
│  ┌──────────────────────────────────────────────┐             │
│  │   High-Risk Customer Table                   │             │
│  │   (Sortable by churn_probability)            │             │
│  └──────────────────────────────────────────────┘             │
│                                                                │
│  ┌──────────────────────────────────────────────┐             │
│  │   Recommendation Impact Cards (Tiles)        │             │
│  └──────────────────────────────────────────────┘             │
└────────────────────────────────────────────────────────────────┘
```

---

## 🎨 Design Guidelines

| Element | Specification |
|---------|--------------|
| **Theme** | Dark professional (custom: #1F2937 background, white text) |
| **Accent Colors** | Churn Red (#EF4444), Retained Green (#10B981), Primary Blue (#2563EB) |
| **Font** | Segoe UI / DIN (Power BI defaults, clean modern) |
| **KPI Cards** | Large number, small subtitle, conditional formatting |
| **Charts** | Minimal gridlines, data labels on key points, tooltips on all |
| **Slicers** | Dropdown style, placed consistently at top or left panel |
| **Titles** | Bold, sentence case, left-aligned |

---

## 📋 Step-by-Step Build Instructions

### Step 1: Import Data
1. Get Data → Text/CSV → `telco_powerbi_ready.csv`
2. Transform Data → Verify all column types
3. Close & Apply

### Step 2: Create Measures
1. In Model view, create a new table: `Measures = ROW("_", 0)`
2. Create all DAX measures listed above

### Step 3: Build Page 1 (Executive Overview)
1. Add 4 Card visuals across the top
2. Add Donut chart: Legend = contract, Values = churn_flag (count)
3. Add Clustered Bar: Axis = internet_service, Values = Churn Rate measure
4. Add Combo chart: X = tenure_group, Column = Total Customers, Line = Churn Rate
5. Add 5 slicers at the bottom

### Step 4: Build Page 2 (Deep Dive)
1. Add multi-row card for service adoption rates
2. Add stacked bar: payment_method × churn
3. Add histogram: monthly_charges with churn as legend
4. Add scatter: X = tenure, Y = monthly_charges, color = churn

### Step 5: Build Page 3 (Prediction)
1. Add 3 KPI cards for risk levels
2. Add horizontal bar chart for feature importance
3. Add table visual: customer_id, churn_probability, monthly_charges, contract, risk indicators
4. Apply conditional formatting: red background for probability > 0.6

### Step 6: Formatting & Polish
1. Apply custom theme (dark background)
2. Add titles and subtitles to all pages
3. Set up cross-filtering between visuals
4. Add bookmarks for key views
5. Test all slicer interactions

---

*Phase 9 Complete | Dashboard design specification ready for Power BI implementation*
