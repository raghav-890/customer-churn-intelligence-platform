# Phase 5: Statistical Analysis Report

## Customer Churn Intelligence Platform

> **Note:** The complete executable tests and calculations for this phase are available in `notebooks/03_statistical_analysis.ipynb`.

---

## 1. Objective

Validate the visual findings from the Exploratory Data Analysis (EDA) phase using rigorous statistical testing to ensure that observed differences are mathematically significant and not due to random chance.

**Significance Level Used:** α = 0.05 (95% confidence interval).

## 2. Methodology & Tests Applied

We applied four types of statistical tests depending on the variable types being compared against our target variable (`churn`):
1. **Chi-Square Test of Independence:** For Categorical vs. Categorical.
2. **Cramér's V:** To measure the effect size (strength of association) for significant Chi-Square tests.
3. **Independent Samples T-Test:** For Numerical (2 groups) vs. Categorical.
4. **Point-Biserial Correlation:** For Numerical vs. Binary Target.

## 3. Results: Categorical Variables vs. Churn (Chi-Square)

We tested all categorical variables against Churn. Every key driver identified in EDA proved to be highly statistically significant.

| Feature Tested | Chi-Square p-value | Cramér's V (Effect Size) | Business Interpretation |
|----------------|-------------------|--------------------------|-------------------------|
| **Contract** | p < 0.001 ✅ | 0.36 (Strong) | Contract type is the strongest categorical driver of churn. |
| **Online Security** | p < 0.001 ✅ | 0.32 (Strong) | Second strongest driver. Lack of security = high churn. |
| **Tech Support** | p < 0.001 ✅ | 0.31 (Strong) | Third strongest driver. |
| **Internet Service** | p < 0.001 ✅ | 0.30 (Strong) | Fiber vs. DSL difference is highly significant. |
| **Payment Method** | p < 0.001 ✅ | 0.22 (Moderate) | Electronic check's high churn is not random. |
| **Senior Citizen** | p < 0.001 ✅ | 0.15 (Moderate) | Seniors objectively churn at higher rates. |
| **Gender** | p = 0.486 ❌ | < 0.01 (None) | **Not significant.** Gender does not impact churn. |

*Finding:* Contract type, Security, and Tech Support have the strongest mathematical relationships with customer churn.

## 4. Results: Numerical Variables vs. Churn (T-Tests)

We used Independent Samples T-Tests to compare the means of numerical features between the "Churned" and "Retained" groups.

### 4.1. Monthly Charges
- **Churned Mean:** $74.44
- **Retained Mean:** $61.27
- **Difference:** $13.17 / month
- **T-Statistic p-value:** p < 0.001 ✅
- **Conclusion:** Churned customers pay significantly *more* per month. The "Value Paradox" is statistically proven.

### 4.2. Tenure
- **Churned Mean:** 17.98 months
- **Retained Mean:** 37.57 months
- **Difference:** -19.59 months
- **T-Statistic p-value:** p < 0.001 ✅
- **Conclusion:** Churned customers have significantly *shorter* tenures. Customer loyalty builds substantially over time.

## 5. Results: Correlation (Point-Biserial)

Measuring the direct linear relationship between continuous variables and the binary `churn_flag` (0 or 1).

- **Tenure vs. Churn:** r = -0.35 (p < 0.001) → Strong negative correlation.
- **Monthly Charges vs. Churn:** r = +0.19 (p < 0.001) → Moderate positive correlation.
- **Total Charges vs. Churn:** r = -0.20 (p < 0.001) → Moderate negative correlation.

## 6. Conclusion

The statistical analysis phase successfully validated all major EDA findings. **We can state with >99.9% statistical confidence (p < 0.001) that Contract Type, Tenure, Monthly Charges, Internet Service Type, and Security Add-ons are true drivers of customer churn.** These validated features will now serve as the foundation for Feature Engineering and Machine Learning.

---
*Phase 5 of 10 Complete | Next: Phase 6 — Feature Engineering*
