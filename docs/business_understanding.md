# Phase 1: Business Understanding

## 📌 Business Problem Statement

**TelcoRetain Inc.** (fictional) is a telecommunications company providing home phone and internet services to over 7,000 customers. The company has been experiencing a **customer churn rate of approximately 26.5%**, significantly impacting recurring revenue and growth projections.

**The Cost of Churn**: Acquiring a new customer costs **5-7x more** than retaining an existing one. Each churned customer represents lost Monthly Recurring Revenue (MRR) and increased Customer Acquisition Cost (CAC). The executive team has tasked the analytics team with building a **data-driven churn intelligence system** to:

1. **Understand** — What customer profiles, behaviors, and service combinations are associated with churn?
2. **Predict** — Which customers are most likely to churn in the next billing cycle?
3. **Act** — What targeted retention strategies can reduce churn by 15-20%?

---

## 📊 Key Performance Indicators (KPIs)

| KPI | Definition | Current Baseline | Target |
|-----|-----------|-----------------|--------|
| **Customer Churn Rate** | % of customers who left in the last month | ~26.5% | < 20% |
| **Monthly Recurring Revenue (MRR) at Risk** | Total monthly charges of customers predicted to churn | To be calculated | Reduce by 25% |
| **Customer Lifetime Value (CLV)** | Average TotalCharges per customer | To be calculated | Increase by 15% |
| **Retention Rate by Contract Type** | % of customers retained per contract category | To be calculated | > 85% across all types |
| **Average Revenue Per User (ARPU)** | MonthlyCharges mean — Churned vs Retained | To be calculated | Close the gap |
| **Service Adoption Rate** | Average number of services per customer | To be calculated | Increase by 1 service/customer |
| **Auto-Pay Enrollment Rate** | % of customers on automatic payment | To be calculated | > 60% |

---

## 🎯 Success Metrics

### Analytical Success
- Identify the **top 5 statistically significant churn drivers** with p-value < 0.05
- Build a churn prediction model with **Recall ≥ 80%** (business priority: catch at-risk customers even at the cost of some false positives)
- Achieve **ROC-AUC ≥ 0.85** for the champion model

### Business Success
- Generate **≥ 8 actionable, data-backed retention recommendations**
- Quantify **revenue at risk** — the dollar impact of churn
- Segment customers into **risk tiers** (High / Medium / Low) for targeted intervention
- Demonstrate **≥ 15% potential churn reduction** if top recommendations are implemented

### Technical Success
- End-to-end reproducible pipeline (SQL → Python → ML → Dashboard)
- Modular, well-documented code meeting production standards
- Interactive dashboard for non-technical stakeholders

---

## 🏢 Business Objectives

### Strategic Objectives
1. **Reduce Customer Churn**: Develop an early warning system to identify at-risk customers before they leave
2. **Maximize Customer Lifetime Value**: Understand the relationship between service bundles, contract types, and long-term retention
3. **Optimize Revenue Protection**: Quantify the financial impact of churn and prioritize high-value customer retention
4. **Data-Driven Decision Making**: Replace intuition-based retention strategies with statistically validated insights

### Tactical Objectives
1. **Customer Segmentation**: Group customers by churn risk, value, and behavioral patterns
2. **Service Bundle Optimization**: Identify which service combinations maximize retention
3. **Contract Strategy**: Determine the ROI of incentivizing customers to move from month-to-month to annual contracts
4. **Payment Friction Reduction**: Analyze the impact of payment methods on churn behavior

---

## 📋 Dataset Overview

**Source**: IBM Sample Data Sets — Telco Customer Churn  
**Records**: 7,043 customers  
**Features**: 21 columns  
**Time Period**: Snapshot of customer base (last month's churn status)

### Feature Categories

| Category | Features | Count |
|----------|---------|-------|
| **Customer ID** | customerID | 1 |
| **Demographics** | gender, SeniorCitizen, Partner, Dependents | 4 |
| **Services** | PhoneService, MultipleLines, InternetService, OnlineSecurity, OnlineBackup, DeviceProtection, TechSupport, StreamingTV, StreamingMovies | 9 |
| **Account** | tenure, Contract, PaperlessBilling, PaymentMethod, MonthlyCharges, TotalCharges | 6 |
| **Target** | Churn (Yes/No) | 1 |

### Known Data Quality Issues
- `TotalCharges`: Contains 11 blank/space values for customers with 0 tenure (new signups)
- `SeniorCitizen`: Encoded as 0/1 instead of Yes/No (inconsistent with other binary columns)
- `TotalCharges`: Stored as string (object) type, needs conversion to float

---

## 🔄 Project Pipeline Overview

```
┌─────────────────┐    ┌─────────────┐    ┌──────────────┐    ┌─────────┐
│  1. Business    │───▶│  2. SQL     │───▶│  3. Data     │───▶│  4. EDA │
│  Understanding  │    │  Analysis   │    │  Cleaning    │    │         │
└─────────────────┘    └─────────────┘    └──────────────┘    └────┬────┘
                                                                   │
┌─────────────────┐    ┌─────────────┐    ┌──────────────┐    ┌────▼────┐
│  8. Business    │◀───│  7. Machine │◀───│  6. Feature  │◀───│ 5. Stat │
│  Recommendations│    │  Learning   │    │  Engineering │    │ Analysis│
└────────┬────────┘    └─────────────┘    └──────────────┘    └─────────┘
         │
┌────────▼────────┐    ┌─────────────┐
│  9. Power BI    │───▶│ 10. Exec   │
│  Dashboard      │    │  Report    │
└─────────────────┘    └─────────────┘
```

---

## 👥 Stakeholders

| Stakeholder | Role | Information Need |
|------------|------|-----------------|
| **VP of Customer Success** | Strategic retention decisions | Churn drivers, risk segments, retention ROI |
| **Marketing Director** | Campaign targeting | Customer segments, high-risk profiles, channel preferences |
| **Finance Team** | Revenue forecasting | Revenue at risk, CLV projections, cost of churn |
| **Product Team** | Service improvement | Service adoption patterns, feature-churn correlation |
| **Customer Support** | Proactive outreach | At-risk customer lists, priority scoring |

---

## ⚠️ Assumptions & Constraints

### Assumptions
- Churn is defined as customers who left within the last month
- The dataset represents a cross-sectional snapshot, not longitudinal data
- All customer records are independent (no household-level grouping)
- Revenue impact is estimated from MonthlyCharges and TotalCharges

### Constraints
- No customer feedback/survey data available
- No temporal churn trend data (single time point)
- No competitive landscape data
- Limited to services currently offered (no planned service data)

---

*Document prepared as part of the Customer Churn Intelligence Platform*  
*Phase 1 of 10 | Business Understanding*
