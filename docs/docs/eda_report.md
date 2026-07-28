# Phase 4: Exploratory Data Analysis (EDA) Report

## Customer Churn Intelligence Platform

> **Note:** The visual charts and executable code for this phase are located in `notebooks/02_eda.ipynb`. 

---

## 1. Objective

Identify patterns, trends, and relationships between customer attributes and churn behavior using visual analytics. 

## 2. Key Business Questions Addressed

We visualized the data to answer 12 specific business questions. Below are the key findings from the visual analysis:

### 2.1. What is the baseline churn rate?
- **Finding:** 26.5% of all customers in the dataset have churned.
- **Business Impact:** This is higher than the telecom industry average of ~15-25%. It represents an urgent retention crisis resulting in roughly $139,000/month of recurring revenue lost.

### 2.2. Does contract commitment reduce churn?
- **Finding:** Month-to-month contracts have a staggering **42.7% churn rate**, while 1-year contracts sit at 11.3%, and 2-year contracts drop to just **2.8%**.
- **Business Impact:** Lack of commitment is the primary driver of churn. Incentivizing contract upgrades is the highest-ROI strategy.

### 2.3. When exactly do customers churn?
- **Finding:** The tenure distribution shows a massive spike in churn during the **first 0-12 months**. Specifically, the 0-3 month bucket experiences **61% churn**.
- **Business Impact:** The onboarding period is critical. If we can retain a customer past month 12, their probability of churning drops significantly. 

### 2.4. Are we losing our high-value customers?
- **Finding:** Yes. The median monthly charge for a churned customer is ~$80, compared to ~$64 for a retained customer.
- **Business Impact:** We are disproportionately losing customers who pay us the most. Premium customers do not feel they are getting premium value.

### 2.5. Which internet service drives the most churn?
- **Finding:** Fiber optic customers churn at **41.9%**, more than double the rate of DSL customers (19.0%).
- **Business Impact:** Fiber optic is typically a premium, higher-priced service. High churn here points to potential network quality issues, aggressive competitor pricing, or unmet customer expectations.

### 2.6. How does payment friction affect loyalty?
- **Finding:** Customers paying via "Electronic Check" churn at **45.3%**, while those on auto-pay (bank transfer/credit card) churn at only **15-17%**.
- **Business Impact:** Manual monthly payments create a recurring "decision point" where the customer can choose to cancel. Auto-pay creates inertia.

### 2.7. Which add-on services are best for retention?
- **Finding:** Customers *without* Online Security churn at ~42%, while those *with* it churn at ~15% (a **27 percentage point drop**). Tech Support shows an identical pattern.
- **Business Impact:** Security and support are not just revenue add-ons; they are highly effective retention tools that should be bundled into base packages.

### 2.8. Do family ties increase switching costs?
- **Finding:** Single customers churn at **~33%**, whereas customers with a partner and dependents churn at only **~15%**.
- **Business Impact:** Shared household services are harder to cancel. Promoting family plans and multi-line discounts increases "stickiness."

## 3. Correlation Analysis

A numerical correlation heatmap revealed:
1. **Tenure vs. Churn (r = -0.35):** Strong negative correlation. Time builds loyalty.
2. **Monthly Charges vs. Churn (r = +0.19):** Positive correlation. Higher bills increase sensitivity and churn risk.
3. **Total Charges vs. Churn (r = -0.20):** Negative correlation. High lifetime value correlates with loyal (retained) customers.

## 4. Conclusion

The EDA phase successfully isolated the primary drivers of churn: **lack of contract commitment, early tenure vulnerability, high monthly pricing, and payment friction.** 

---
*Phase 4 of 10 Complete | Next: Phase 5 — Statistical Analysis*
