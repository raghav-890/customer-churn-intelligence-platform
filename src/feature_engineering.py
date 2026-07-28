"""
============================================================
Customer Churn Intelligence Platform
Feature Engineering Module
============================================================
Creates meaningful business features from cleaned data.
Each feature has a clear business rationale documented.
============================================================
"""

import pandas as pd
import numpy as np
from typing import List


def create_high_value_customer(df: pd.DataFrame) -> pd.DataFrame:
    """
    Flag high-value customers based on monthly charges.
    
    Business Rationale: High-value customers contribute disproportionately
    to revenue. They need priority retention attention.
    
    Logic: Monthly charges > 75th percentile → High Value
    """
    df = df.copy()
    threshold = df["monthly_charges"].quantile(0.75)
    df["high_value_customer"] = (df["monthly_charges"] > threshold).astype(int)
    print(f"✅ high_value_customer: threshold=${threshold:.2f}, "
          f"{df['high_value_customer'].sum():,} high-value customers ({df['high_value_customer'].mean()*100:.1f}%)")
    return df


def create_monthly_spend_category(df: pd.DataFrame) -> pd.DataFrame:
    """
    Categorize customers by monthly spending tier.
    
    Business Rationale: Different spend tiers need different retention strategies.
    Low spenders need upsell, high spenders need loyalty programs.
    
    Logic: Low (≤35), Medium (35-65), High (65-90), Premium (>90)
    """
    df = df.copy()
    bins = [0, 35, 65, 90, float("inf")]
    labels = ["Low", "Medium", "High", "Premium"]
    df["monthly_spend_category"] = pd.cut(
        df["monthly_charges"], bins=bins, labels=labels, include_lowest=True
    )
    print(f"✅ monthly_spend_category: {df['monthly_spend_category'].value_counts().to_dict()}")
    return df


def create_tenure_group(df: pd.DataFrame) -> pd.DataFrame:
    """
    Group customers by tenure lifecycle stage.
    
    Business Rationale: Churn risk and retention strategies differ dramatically
    by customer lifecycle stage. New customers need onboarding, loyal customers
    need recognition.
    
    Logic: New (0-12), Growing (13-24), Mature (25-48), Loyal (49-72)
    """
    df = df.copy()
    bins = [0, 12, 24, 48, 72]
    labels = ["0-12 months", "13-24 months", "25-48 months", "49-72 months"]
    df["tenure_group"] = pd.cut(
        df["tenure"], bins=bins, labels=labels, include_lowest=True
    )
    print(f"✅ tenure_group: {df['tenure_group'].value_counts().to_dict()}")
    return df


def create_service_count(df: pd.DataFrame) -> pd.DataFrame:
    """
    Count total services subscribed by each customer.
    
    Business Rationale: "Stickiness hypothesis" — customers with more services
    have higher switching costs and are less likely to churn. Each additional
    service reduces churn probability.
    
    Logic: Count of 'Yes' across all service columns
    """
    df = df.copy()
    
    service_cols = ["phone_service", "multiple_lines", "internet_service",
                    "online_security", "online_backup", "device_protection",
                    "tech_support", "streaming_tv", "streaming_movies"]
    
    # Filter to existing columns
    existing_cols = [c for c in service_cols if c in df.columns]
    
    def count_services(row):
        count = 0
        for col in existing_cols:
            val = str(row[col]).lower()
            if val == "yes" or (col == "internet_service" and val not in ["no", "nan"]):
                count += 1
        return count
    
    df["service_count"] = df.apply(count_services, axis=1)
    print(f"✅ service_count: range [{df['service_count'].min()}, {df['service_count'].max()}], "
          f"mean={df['service_count'].mean():.1f}")
    return df


def create_auto_payment_flag(df: pd.DataFrame) -> pd.DataFrame:
    """
    Flag customers using automatic payment methods.
    
    Business Rationale: Auto-pay creates inertia and reduces churn friction.
    Customers who manually pay each month have a natural "decision point"
    where they can choose to leave.
    
    Logic: Bank transfer (automatic) or Credit card (automatic) → 1
    """
    df = df.copy()
    auto_methods = ["Bank transfer (automatic)", "Credit card (automatic)"]
    df["auto_payment_flag"] = df["payment_method"].isin(auto_methods).astype(int)
    print(f"✅ auto_payment_flag: {df['auto_payment_flag'].sum():,} customers on auto-pay "
          f"({df['auto_payment_flag'].mean()*100:.1f}%)")
    return df


def create_family_customer(df: pd.DataFrame) -> pd.DataFrame:
    """
    Flag customers with family ties (partner or dependents).
    
    Business Rationale: Family customers have higher switching costs because
    changes affect multiple people. They tend to be more loyal and have
    higher lifetime value.
    
    Logic: Has partner OR has dependents → 1
    """
    df = df.copy()
    df["family_customer"] = ((df["partner"] == "Yes") | (df["dependents"] == "Yes")).astype(int)
    print(f"✅ family_customer: {df['family_customer'].sum():,} family customers "
          f"({df['family_customer'].mean()*100:.1f}%)")
    return df


def create_avg_monthly_charge(df: pd.DataFrame) -> pd.DataFrame:
    """
    Calculate average monthly charge (TotalCharges / tenure).
    
    Business Rationale: Spending consistency metric. Large differences between
    current monthly charges and historical average may indicate recent plan
    changes or price increases that could trigger churn.
    
    Logic: total_charges / tenure (handles 0 tenure)
    """
    df = df.copy()
    df["avg_monthly_charge"] = np.where(
        df["tenure"] > 0,
        df["total_charges"] / df["tenure"],
        df["monthly_charges"]  # For tenure=0, use current charges
    )
    df["avg_monthly_charge"] = df["avg_monthly_charge"].round(2)
    print(f"✅ avg_monthly_charge: mean=${df['avg_monthly_charge'].mean():.2f}, "
          f"std=${df['avg_monthly_charge'].std():.2f}")
    return df


def create_contract_risk_score(df: pd.DataFrame) -> pd.DataFrame:
    """
    Assign risk score based on contract type.
    
    Business Rationale: Month-to-month contracts have the highest churn risk
    (~43%) vs two-year contracts (~3%). This creates a quick risk indicator.
    
    Logic: Month-to-month=3, One year=2, Two year=1
    """
    df = df.copy()
    risk_map = {"Month-to-month": 3, "One year": 2, "Two year": 1}
    df["contract_risk_score"] = df["contract"].map(risk_map)
    print(f"✅ contract_risk_score: distribution = {df['contract_risk_score'].value_counts().to_dict()}")
    return df


def create_is_new_customer(df: pd.DataFrame) -> pd.DataFrame:
    """
    Flag new customers (tenure ≤ 6 months).
    
    Business Rationale: New customers are in the "danger zone" with ~50% churn
    rate in the first 6 months. They need special onboarding attention.
    
    Logic: tenure ≤ 6 → 1
    """
    df = df.copy()
    df["is_new_customer"] = (df["tenure"] <= 6).astype(int)
    print(f"✅ is_new_customer: {df['is_new_customer'].sum():,} new customers "
          f"({df['is_new_customer'].mean()*100:.1f}%)")
    return df


def create_has_premium_support(df: pd.DataFrame) -> pd.DataFrame:
    """
    Flag customers with premium support services.
    
    Business Rationale: Online security and tech support are the #1 and #2
    retention levers, reducing churn by ~27 percentage points each.
    
    Logic: Has online_security OR tech_support → 1
    """
    df = df.copy()
    df["has_premium_support"] = (
        (df["online_security"] == "Yes") | (df["tech_support"] == "Yes")
    ).astype(int)
    print(f"✅ has_premium_support: {df['has_premium_support'].sum():,} customers "
          f"({df['has_premium_support'].mean()*100:.1f}%)")
    return df


def create_all_features(df: pd.DataFrame) -> pd.DataFrame:
    """
    Execute the complete feature engineering pipeline.
    
    Creates 10 business-meaningful features:
    1. high_value_customer - Revenue tier flag
    2. monthly_spend_category - Spending tier
    3. tenure_group - Lifecycle stage
    4. service_count - Service stickiness
    5. auto_payment_flag - Payment friction indicator
    6. family_customer - Family ties flag
    7. avg_monthly_charge - Spending consistency
    8. contract_risk_score - Contract-based risk
    9. is_new_customer - New customer flag
    10. has_premium_support - Support services flag
    
    Parameters
    ----------
    df : pd.DataFrame
        Cleaned dataframe with standardized column names
    
    Returns
    -------
    pd.DataFrame
        Dataframe with all engineered features added
    """
    print("=" * 60)
    print("FEATURE ENGINEERING PIPELINE")
    print("=" * 60)
    print(f"Input: {df.shape[0]:,} rows × {df.shape[1]} columns\n")
    
    df = create_high_value_customer(df)
    df = create_monthly_spend_category(df)
    df = create_tenure_group(df)
    df = create_service_count(df)
    df = create_auto_payment_flag(df)
    df = create_family_customer(df)
    df = create_avg_monthly_charge(df)
    df = create_contract_risk_score(df)
    df = create_is_new_customer(df)
    df = create_has_premium_support(df)
    
    new_features = [
        "high_value_customer", "monthly_spend_category", "tenure_group",
        "service_count", "auto_payment_flag", "family_customer",
        "avg_monthly_charge", "contract_risk_score", "is_new_customer",
        "has_premium_support"
    ]
    
    print(f"\n{'='*60}")
    print(f"✅ COMPLETE: {len(new_features)} features created")
    print(f"Output: {df.shape[0]:,} rows × {df.shape[1]} columns")
    print(f"New features: {new_features}")
    print(f"{'='*60}")
    
    return df
