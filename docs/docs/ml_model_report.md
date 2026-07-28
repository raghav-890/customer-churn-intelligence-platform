# Phase 7: Machine Learning & Explainability Report

## Customer Churn Intelligence Platform

> **Note:** The complete executable pipeline for this phase is available in `src/model_training.py` and validated in `notebooks/05_ml_modeling.ipynb` and `notebooks/06_model_explainability.ipynb`.

---

## 1. Objective

Train, tune, and evaluate multiple machine learning algorithms to predict customer churn. Select a Champion model optimized for business impact, and use SHAP (SHapley Additive exPlanations) to provide full transparency into how the model makes decisions.

## 2. Business Metric Alignment

In churn prediction, false negatives (missing a churner) are vastly more expensive than false positives (giving extra attention to a loyal customer). 
- **Cost of False Negative:** Loss of ~$888/year (assuming $74/mo average).
- **Cost of False Positive:** ~$50-100 (cost of a retention intervention).

**Optimization Metric:** Therefore, we optimized all models for **Recall** to ensure we catch as many true churners as possible, accepting a trade-off of lower precision.

## 3. Data Preparation Pipeline
- **Categorical Encoding:** One-Hot Encoding via `pd.get_dummies`.
- **Scaling:** `StandardScaler` applied to all numerical features.
- **Class Balancing:** Applied **SMOTE** (Synthetic Minority Over-sampling Technique) to the training data to address the class imbalance (26.5% churn vs 73.5% retained).

## 4. Model Training & Comparison

We evaluated four baseline models, followed by rigorous hyperparameter tuning (via `RandomizedSearchCV`) on the top two performers.

### Final Model Comparison

| Model | Accuracy | Precision | Recall ⭐ | F1-Score | ROC-AUC |
|-------|----------|-----------|-----------|----------|---------|
| **XGBoost (Tuned)** | **0.596** | **0.392** | **0.947** | **0.554** | **0.840** |
| XGBoost | 0.742 | 0.509 | 0.767 | 0.612 | 0.817 |
| Random Forest | 0.768 | 0.548 | 0.717 | 0.621 | 0.837 |
| Logistic Regression | 0.773 | 0.558 | 0.693 | 0.618 | 0.840 |
| Random Forest (Tuned)| 0.761 | 0.539 | 0.682 | 0.602 | 0.831 |
| Decision Tree | 0.734 | 0.499 | 0.639 | 0.560 | 0.788 |

### Champion Selection: XGBoost (Tuned)
The Tuned XGBoost model is our Champion. It successfully identifies **94.7%** of all true churners in the test set. While its accuracy is lower due to a high rate of false positives, this aligns perfectly with our business objective to cast a wide net for retention marketing.

## 5. Model Explainability (SHAP)

To build stakeholder trust, we applied SHAP to explain exactly *why* the XGBoost model makes its predictions.

### Global Feature Importance (Top 5 Drivers)
1. **Contract Type (Month-to-month):** Being on a MTM contract is the strongest force pushing a prediction toward Churn.
2. **Tenure:** Low tenure strongly increases churn probability.
3. **Monthly Charges:** High monthly charges push the prediction toward Churn.
4. **Online Security:** The *absence* of this service significantly increases churn risk.
5. **Internet Service (Fiber Optic):** Having Fiber Optic pushes the prediction toward Churn.

### Local Explainability (Waterfall Plots)
We demonstrated how to use SHAP Waterfall plots to explain individual customer predictions. This allows customer success teams to see exactly which factors to target when calling an at-risk customer (e.g., "This customer is at 85% risk primarily because they are on a Month-to-Month contract and pay via Electronic Check").

## 6. Final Outputs

- All trained models saved in the `models/` directory as `.pkl` files.
- Full model comparison exported to `reports/model_comparison.csv`.
- Predictions appended to the dataset for the Power BI dashboard (`powerbi/telco_powerbi_ready.csv`).

---
*Phase 7 of 10 Complete | Next: Phase 8 — Business Recommendations*
