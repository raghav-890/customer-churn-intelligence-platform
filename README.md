# 📊 Customer Churn Intelligence Platform

### End-to-End Analytics using SQL, Python, Power BI and Machine Learning

[![Python](https://img.shields.io/badge/Python-3.10+-3776AB?logo=python&logoColor=white)](https://python.org)
[![SQL](https://img.shields.io/badge/SQL-SQLite-003B57?logo=sqlite&logoColor=white)](https://sqlite.org)
[![scikit-learn](https://img.shields.io/badge/scikit--learn-1.3+-F7931E?logo=scikit-learn&logoColor=white)](https://scikit-learn.org)
[![XGBoost](https://img.shields.io/badge/XGBoost-1.7+-189FDD)](https://xgboost.readthedocs.io)
[![SHAP](https://img.shields.io/badge/SHAP-Explainability-purple)](https://shap.readthedocs.io)
[![Power BI](https://img.shields.io/badge/Power%20BI-Dashboard-F2C811?logo=powerbi&logoColor=black)](https://powerbi.microsoft.com)

---

## 🎯 Project Overview

A production-quality analytics project that mirrors the work done at companies like **Deloitte, ZS Associates, Fractal Analytics, and Accenture**. This end-to-end platform analyzes customer churn for a telecommunications company using the IBM Telco Customer Churn dataset.

**Business Goal:** Predict which customers are likely to churn, understand the key drivers, and generate actionable retention strategies — prioritizing business impact over model accuracy.

### Key Results

| Metric | Value |
|--------|-------|
| 🔍 Dataset | 7,043 customers, 21 features |
| 📊 Churn Rate | 26.5% (above industry average) |
| 💰 Revenue at Risk | ~$139,131/month |
| 🤖 Champion Model Recall | **94.7%** (catches nearly all churners) |
| 📈 ROC-AUC | 0.84 |
| 💡 SQL Queries | 44 business queries |
| 📋 Recommendations | 8 prioritized, data-driven strategies |
| 💵 Estimated Savings | ~$157,500/month if implemented |

---

## 🔄 Project Pipeline

```
📋 Business          🗄️ SQL Analysis      🧹 Data Cleaning     📊 EDA
Understanding    →   (44 queries)     →   (Python)          →  (12 charts)
     ↓                                                            ↓
📐 Statistical       🔧 Feature           🤖 Machine           🔍 SHAP
   Analysis      ←   Engineering     ←   Learning          ←  Explainability
     ↓
💡 Business          📊 Power BI          📋 Executive
Recommendations  →   Dashboard        →  Report
```

---

## 📁 Project Structure

```
customer-churn-intelligence-platform/
│
├── 📋 README.md                    ← You are here
├── 📦 requirements.txt             ← Python dependencies
├── 🚫 .gitignore
│
├── 📂 data/
│   ├── raw/                        ← Original IBM Telco CSV
│   ├── processed/                  ← Cleaned & feature-engineered data
│   └── database/                   ← SQLite database
│
├── 📂 docs/
│   ├── business_understanding.md   ← Phase 1: Problem definition & KPIs
│   ├── sql_analysis_report.md      ← Phase 2: Query results & insights
│   ├── business_recommendations.md ← Phase 8: Actionable strategies
│   └── executive_report.md         ← Phase 10: Full summary report
│
├── 📂 sql/
│   ├── 01_schema_design.sql        ← Normalized database schema
│   ├── 02_import_data.py           ← CSV → SQLite loader
│   ├── 03_business_queries.sql     ← 44 annotated SQL queries
│   └── 04_views.sql                ← 5 reusable SQL views
│
├── 📂 notebooks/
│   ├── 01_data_cleaning.ipynb      ← Phase 3: Data quality fixes
│   ├── 02_eda.ipynb                ← Phase 4: 12 business-driven charts
│   ├── 03_statistical_analysis.ipynb ← Phase 5: Chi-square, T-test, ANOVA
│   ├── 04_feature_engineering.ipynb ← Phase 6: 10 new features
│   ├── 05_ml_modeling.ipynb        ← Phase 7: 4 models + tuning
│   └── 06_model_explainability.ipynb ← Phase 7b: SHAP analysis
│
├── 📂 src/
│   ├── data_cleaning.py            ← Modular cleaning functions
│   ├── feature_engineering.py      ← Feature creation pipeline
│   ├── model_training.py           ← Training & evaluation utilities
│   └── visualization.py            ← Custom chart functions
│
├── 📂 models/                      ← Serialized trained models (.pkl)
├── 📂 reports/                     ← Figures & model comparison
└── 📂 powerbi/
    ├── dashboard_design.md         ← Power BI build guide + DAX
    └── telco_powerbi_ready.csv     ← Dashboard-ready dataset
```

---

## 🔑 Top 5 Findings

### 1. 🔴 Contract Type is the #1 Churn Driver
Month-to-month customers churn at **42.7%** vs **2.8%** for two-year contracts. Statistically confirmed with Chi-square (p < 0.001, Cramér's V = 0.36).

### 2. 💸 We're Losing Our Best Customers
Churned customers pay **$74/month** on average vs **$61** for retained customers. The "value paradox" — our highest-paying customers are the most dissatisfied.

### 3. ⏰ First 90 Days are Make-or-Break
**61% churn** in the first 3 months. After surviving 4+ years, churn drops to **7%**. Time builds loyalty, but we must help customers get through the danger zone.

### 4. 🔒 Online Security is the #1 Retention Lever
Customers with Online Security churn at **15%** vs **42%** without — a **27 percentage point reduction**. It's not just a product; it's a retention tool.

### 5. 💳 Electronic Check = Exit Ramp
Electronic check users churn at **45.3%** vs auto-pay at **15-17%**. Payment friction creates monthly decision points. Auto-pay enrollment is a low-cost, high-ROI intervention.

---

## 🤖 Machine Learning Models

| Model | Accuracy | Precision | Recall ⭐ | F1 | AUC |
|-------|----------|-----------|-----------|-----|-----|
| **XGBoost (Tuned)** | 0.596 | 0.392 | **0.947** | 0.554 | 0.840 |
| XGBoost | 0.742 | 0.509 | 0.767 | 0.612 | 0.817 |
| Random Forest | 0.768 | 0.548 | 0.717 | 0.621 | 0.837 |
| Logistic Regression | 0.773 | 0.558 | 0.693 | 0.618 | 0.840 |

**Champion: XGBoost (Tuned)** — Optimized for Recall because the cost of missing a churner ($888/year) far exceeds the cost of extra retention outreach (~$100).

---

## 🛠️ Tech Stack

| Category | Technologies |
|----------|-------------|
| **Languages** | Python 3.10+, SQL |
| **Database** | SQLite |
| **Data** | pandas, numpy |
| **Visualization** | matplotlib, seaborn |
| **Statistics** | scipy, statsmodels |
| **ML** | scikit-learn, XGBoost, imbalanced-learn (SMOTE) |
| **Explainability** | SHAP |
| **Dashboard** | Power BI |

---

## 🚀 Quick Start

### Prerequisites
- Python 3.10+
- pip

### Setup

```bash
# Clone the repository
git clone https://github.com/yourusername/customer-churn-intelligence-platform.git
cd customer-churn-intelligence-platform

# Install dependencies
pip install -r requirements.txt

# Set up the database
python sql/02_import_data.py

# Run the analysis (notebooks in order)
jupyter notebook
```

### Pipeline Execution Order
1. `sql/02_import_data.py` → Populate SQLite database
2. `notebooks/01_data_cleaning.ipynb` → Clean data
3. `notebooks/02_eda.ipynb` → Exploratory analysis
4. `notebooks/03_statistical_analysis.ipynb` → Statistical tests
5. `notebooks/04_feature_engineering.ipynb` → Create features
6. `notebooks/05_ml_modeling.ipynb` → Train models
7. `notebooks/06_model_explainability.ipynb` → SHAP analysis

---

## 📊 SQL Analysis Highlights

The project includes **44 SQL queries** demonstrating:

| Technique | Queries | Example |
|-----------|---------|---------|
| GROUP BY + HAVING | Q1-Q5 | Churn rate by demographic segments |
| JOINs (4 tables) | Q6-Q10, Q36 | Service adoption vs churn analysis |
| CASE WHEN | Q11-Q15 | Revenue at risk segmentation |
| CTEs | Q13, Q19, Q21-Q23 | Customer value & risk scoring |
| Window: ROW_NUMBER | Q29, Q34 | Customer ranking within segments |
| Window: RANK/DENSE_RANK | Q31-Q33 | Service impact ranking |
| Window: LAG/LEAD | Q27, Q28, Q30 | Temporal and comparison analysis |
| Window: NTILE | Q31, Q35 | Quartile & decile analysis |
| Complex Subqueries | Q37-Q40 | Decision-tree-style SQL risk scoring |
| Views | 5 views | Reusable analytical perspectives |

---

## 💡 Business Impact

If all 8 recommendations are implemented:

| Intervention | Monthly Revenue Protected |
|-------------|--------------------------|
| Contract Migration | $57,000 |
| Auto-Pay Conversion | $20,000 |
| Fiber Quality Fix | $25,000 |
| 90-Day Onboarding | $16,500 |
| Service Bundling | $15,000 |
| Family Plans | $12,000 |
| Senior Program | $8,000 |
| VIP Early Warning | $4,000 |
| **Total** | **~$157,500/month** |

---

## 📄 License

This project is for educational and portfolio purposes. The dataset is from IBM Sample Data Sets.

---

## 👤 Author

**Raghav**  
Data Analyst & ML Engineer

---

*Built with a focus on business storytelling, statistical rigor, and production-quality code standards.*
