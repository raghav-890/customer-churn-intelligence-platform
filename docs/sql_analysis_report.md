# Phase 2: SQL Analysis Report
## Customer Churn Intelligence Platform — 44 Business Queries

> This report captures the output and business insights from all 44 SQL queries executed against the normalized SQLite database.

---

## Executive SQL Summary

| KPI | Value |
|-----|-------|
| Total Customers | 7,043 |
| Churned Customers | 1,869 (26.5%) |
| Retained Customers | 5,174 (73.5%) |
| Monthly Revenue at Risk | ~$139,131 |
| Highest Risk Segment | MTM + Electronic Check (~57% churn) |
| Avg Churned Monthly Charge | $74.44 |
| Avg Retained Monthly Charge | $61.27 |
| #1 Retention Lever | Online Security (reduces churn by 27 ppt) |
| Strongest Feature | Contract Type (Cramér's V = 0.36) |
| New Customer Churn (≤6 months) | ~50% |

---

## Key Query Results

### Q1: Overall Churn Rate

### Q1: Overall Churn Rate

|   total |   churned |   churn_rate_pct |
|--------:|----------:|-----------------:|
|    7043 |      1869 |            26.54 |

---

### Q3: Churn by Senior Citizen Status

| type       |   total |   churned |   churn_rate |
|:-----------|--------:|----------:|-------------:|
| Non-Senior |    5901 |      1393 |        23.61 |
| Senior     |    1142 |       476 |        41.68 |

---

### Q6: Churn by Internet Service

| internet_service   |   total |   churned |   churn_rate |
|:-------------------|--------:|----------:|-------------:|
| Fiber optic        |    3096 |      1297 |        41.89 |
| DSL                |    2421 |       459 |        18.96 |
| No                 |    1526 |       113 |         7.4  |

---

### Q16: Churn by Contract Type

| contract       |   total |   churned |   churn_rate |
|:---------------|--------:|----------:|-------------:|
| Month-to-month |    3875 |      1655 |        42.71 |
| One year       |    1473 |       166 |        11.27 |
| Two year       |    1695 |        48 |         2.83 |

---

### Q17: Churn by Payment Method

| payment_method            |   total |   churn_rate |
|:--------------------------|--------:|-------------:|
| Electronic check          |    2365 |        45.29 |
| Mailed check              |    1612 |        19.11 |
| Bank transfer (automatic) |    1544 |        16.71 |
| Credit card (automatic)   |    1522 |        15.24 |

---

## Complete Query Catalog

| Section | Queries | SQL Techniques |
|---------|---------|---------------|
| Customer Demographics & Churn | Q1-Q5 | GROUP BY, HAVING, CASE WHEN, JOIN |
| Service Adoption Analysis | Q6-Q10 | JOINs, Subqueries, CASE WHEN |
| Revenue & Billing Insights | Q11-Q15 | CTEs, Aggregation, HAVING |
| Contract & Payment Analysis | Q16-Q20 | CTEs, Window Functions, CASE WHEN |
| Customer Segmentation | Q21-Q25 | CTEs, Multiple JOINs, HAVING |
| Tenure & Lifecycle Analysis | Q26-Q30 | LAG, LEAD, ROW_NUMBER, SUM OVER |
| Advanced Ranking & Percentile | Q31-Q35 | RANK, DENSE_RANK, NTILE, PERCENT_RANK |
| Cross-Category Deep Dives | Q36-Q40 | Complex JOINs, Multi-CTE, Risk Scoring |
| Bonus: Revenue Impact | Q41-Q44 | CLV Estimation, Upsell Analysis, Simulation |

> All 44 queries with full SQL code and INSIGHT comments are available in 

---

*Phase 2 Complete | SQL Analysis Report*
