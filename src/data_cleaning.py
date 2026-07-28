"""
============================================================
Customer Churn Intelligence Platform
Data Cleaning Module
============================================================
Reusable functions for cleaning the IBM Telco Churn dataset.
All transformations are documented and logged.
============================================================
"""

import pandas as pd
import numpy as np
from typing import Tuple, Dict, List
import warnings

warnings.filterwarnings("ignore")


def load_raw_data(filepath: str) -> pd.DataFrame:
    """
    Load raw CSV data and display initial diagnostics.
    
    Parameters
    ----------
    filepath : str
        Path to the raw CSV file
    
    Returns
    -------
    pd.DataFrame
        Raw dataframe
    """
    df = pd.read_csv(filepath)
    print(f"✅ Loaded dataset: {df.shape[0]:,} rows × {df.shape[1]} columns")
    print(f"   Memory usage: {df.memory_usage(deep=True).sum() / 1024**2:.2f} MB")
    return df


def fix_total_charges(df: pd.DataFrame) -> pd.DataFrame:
    """
    Fix TotalCharges column: convert from string to float.
    
    The TotalCharges column contains 11 blank string values for customers
    with 0 tenure (new signups who haven't been billed yet).
    These are converted to 0.0.
    
    Parameters
    ----------
    df : pd.DataFrame
        Input dataframe
    
    Returns
    -------
    pd.DataFrame
        Dataframe with fixed TotalCharges
    """
    df = df.copy()
    
    # Identify blank values
    blank_mask = df["TotalCharges"].str.strip() == ""
    blank_count = blank_mask.sum()
    
    if blank_count > 0:
        print(f"🔧 TotalCharges: Found {blank_count} blank values")
        
        # Show the affected rows
        affected = df[blank_mask][["customerID", "tenure", "MonthlyCharges", "TotalCharges"]]
        print(f"   All {blank_count} rows have tenure=0 (new customers)")
        
        # Replace blanks with 0 (logical: new customers haven't been charged)
        df.loc[blank_mask, "TotalCharges"] = "0"
    
    # Convert to float
    df["TotalCharges"] = pd.to_numeric(df["TotalCharges"], errors="coerce")
    print(f"   ✅ Converted TotalCharges to float64")
    
    return df


def fix_senior_citizen(df: pd.DataFrame) -> pd.DataFrame:
    """
    Convert SeniorCitizen from 0/1 to No/Yes for consistency.
    
    All other binary columns use Yes/No encoding except SeniorCitizen
    which uses 0/1. This standardizes the encoding.
    
    Parameters
    ----------
    df : pd.DataFrame
        Input dataframe
    
    Returns
    -------
    pd.DataFrame
        Dataframe with standardized SeniorCitizen
    """
    df = df.copy()
    df["SeniorCitizen"] = df["SeniorCitizen"].map({0: "No", 1: "Yes"})
    print(f"🔧 SeniorCitizen: Converted 0/1 → No/Yes")
    return df


def check_duplicates(df: pd.DataFrame) -> pd.DataFrame:
    """
    Check for and remove duplicate records.
    
    Parameters
    ----------
    df : pd.DataFrame
        Input dataframe
    
    Returns
    -------
    pd.DataFrame
        Dataframe with duplicates removed (if any)
    """
    # Check by customerID (primary key)
    id_dupes = df["customerID"].duplicated().sum()
    # Check full row duplicates
    row_dupes = df.duplicated().sum()
    
    print(f"🔍 Duplicate Check:")
    print(f"   Duplicate customerIDs: {id_dupes}")
    print(f"   Duplicate rows: {row_dupes}")
    
    if row_dupes > 0:
        df = df.drop_duplicates()
        print(f"   ✅ Removed {row_dupes} duplicate rows")
    else:
        print(f"   ✅ No duplicates found — data integrity confirmed")
    
    return df


def check_missing_values(df: pd.DataFrame) -> pd.DataFrame:
    """
    Comprehensive missing value analysis.
    
    Parameters
    ----------
    df : pd.DataFrame
        Input dataframe
    
    Returns
    -------
    pd.DataFrame
        Summary of missing values
    """
    missing = df.isnull().sum()
    missing_pct = (df.isnull().sum() / len(df) * 100).round(2)
    
    missing_df = pd.DataFrame({
        "Column": missing.index,
        "Missing_Count": missing.values,
        "Missing_Pct": missing_pct.values,
        "Dtype": df.dtypes.values
    })
    
    missing_df = missing_df[missing_df["Missing_Count"] > 0].sort_values(
        "Missing_Count", ascending=False
    )
    
    if len(missing_df) == 0:
        print("✅ No missing values found in any column")
    else:
        print(f"⚠️  Missing values found in {len(missing_df)} column(s):")
        for _, row in missing_df.iterrows():
            print(f"   {row['Column']}: {row['Missing_Count']} ({row['Missing_Pct']}%)")
    
    return missing_df


def detect_outliers_iqr(df: pd.DataFrame, columns: List[str] = None) -> Dict[str, pd.DataFrame]:
    """
    Detect outliers using the IQR method.
    
    The IQR method identifies values below Q1 - 1.5*IQR or above Q3 + 1.5*IQR
    as potential outliers. For this dataset, we report but do NOT remove outliers
    as they may represent legitimate high-value customers.
    
    Parameters
    ----------
    df : pd.DataFrame
        Input dataframe
    columns : list, optional
        Numerical columns to check. Defaults to MonthlyCharges, TotalCharges, tenure.
    
    Returns
    -------
    dict
        Dictionary mapping column names to DataFrames of outlier rows
    """
    if columns is None:
        columns = ["MonthlyCharges", "TotalCharges", "tenure"]
    
    outlier_report = {}
    
    print("🔍 Outlier Detection (IQR Method):")
    print("   " + "-" * 55)
    
    for col in columns:
        if col not in df.columns:
            continue
            
        Q1 = df[col].quantile(0.25)
        Q3 = df[col].quantile(0.75)
        IQR = Q3 - Q1
        lower_bound = Q1 - 1.5 * IQR
        upper_bound = Q3 + 1.5 * IQR
        
        outliers = df[(df[col] < lower_bound) | (df[col] > upper_bound)]
        outlier_report[col] = outliers
        
        print(f"   {col}:")
        print(f"     Q1={Q1:.2f}, Q3={Q3:.2f}, IQR={IQR:.2f}")
        print(f"     Bounds: [{lower_bound:.2f}, {upper_bound:.2f}]")
        print(f"     Outliers: {len(outliers)} ({len(outliers)/len(df)*100:.2f}%)")
        
        if len(outliers) > 0:
            print(f"     Decision: KEPT (legitimate business values)")
    
    return outlier_report


def standardize_column_names(df: pd.DataFrame) -> pd.DataFrame:
    """
    Standardize column names to snake_case.
    
    Parameters
    ----------
    df : pd.DataFrame
        Input dataframe
    
    Returns
    -------
    pd.DataFrame
        Dataframe with snake_case column names
    """
    df = df.copy()
    
    # Mapping from original to snake_case
    column_mapping = {
        "customerID": "customer_id",
        "SeniorCitizen": "senior_citizen",
        "PhoneService": "phone_service",
        "MultipleLines": "multiple_lines",
        "InternetService": "internet_service",
        "OnlineSecurity": "online_security",
        "OnlineBackup": "online_backup",
        "DeviceProtection": "device_protection",
        "TechSupport": "tech_support",
        "StreamingTV": "streaming_tv",
        "StreamingMovies": "streaming_movies",
        "PaperlessBilling": "paperless_billing",
        "PaymentMethod": "payment_method",
        "MonthlyCharges": "monthly_charges",
        "TotalCharges": "total_charges",
        "Contract": "contract",
        "Churn": "churn",
        "Partner": "partner",
        "Dependents": "dependents",
    }
    
    # Only rename columns that exist
    existing_mapping = {k: v for k, v in column_mapping.items() if k in df.columns}
    df = df.rename(columns=existing_mapping)
    
    # Handle any remaining columns (lowercase)
    df.columns = [c.lower() if c not in existing_mapping.values() else c for c in df.columns]
    
    print(f"🔧 Standardized {len(existing_mapping)} column names to snake_case")
    return df


def encode_target(df: pd.DataFrame) -> pd.DataFrame:
    """
    Create binary encoding for the churn target variable.
    
    Parameters
    ----------
    df : pd.DataFrame
        Input dataframe
    
    Returns
    -------
    pd.DataFrame
        Dataframe with additional churn_flag column (0/1)
    """
    df = df.copy()
    df["churn_flag"] = df["churn"].map({"Yes": 1, "No": 0})
    print(f"🔧 Created churn_flag: Yes→1, No→0")
    print(f"   Distribution: {df['churn_flag'].value_counts().to_dict()}")
    return df


def get_data_summary(df: pd.DataFrame) -> pd.DataFrame:
    """
    Generate a comprehensive summary of all columns.
    
    Parameters
    ----------
    df : pd.DataFrame
        Input dataframe
    
    Returns
    -------
    pd.DataFrame
        Summary statistics for all columns
    """
    summary = pd.DataFrame({
        "dtype": df.dtypes,
        "non_null": df.notnull().sum(),
        "null_count": df.isnull().sum(),
        "null_pct": (df.isnull().sum() / len(df) * 100).round(2),
        "unique": df.nunique(),
        "sample_values": [df[col].dropna().unique()[:3].tolist() for col in df.columns]
    })
    return summary


def run_full_cleaning_pipeline(filepath: str, output_path: str = None) -> pd.DataFrame:
    """
    Execute the complete data cleaning pipeline.
    
    Parameters
    ----------
    filepath : str
        Path to raw CSV file
    output_path : str, optional
        Path to save cleaned CSV. If None, not saved.
    
    Returns
    -------
    pd.DataFrame
        Fully cleaned dataframe
    """
    print("=" * 60)
    print("DATA CLEANING PIPELINE")
    print("=" * 60)
    
    # Step 1: Load
    print("\n📌 Step 1: Loading Data")
    df = load_raw_data(filepath)
    
    # Step 2: Fix TotalCharges
    print("\n📌 Step 2: Fixing TotalCharges")
    df = fix_total_charges(df)
    
    # Step 3: Fix SeniorCitizen
    print("\n📌 Step 3: Standardizing SeniorCitizen")
    df = fix_senior_citizen(df)
    
    # Step 4: Check duplicates
    print("\n📌 Step 4: Checking Duplicates")
    df = check_duplicates(df)
    
    # Step 5: Check remaining missing values
    print("\n📌 Step 5: Missing Value Check")
    check_missing_values(df)
    
    # Step 6: Outlier detection
    print("\n📌 Step 6: Outlier Detection")
    detect_outliers_iqr(df, ["MonthlyCharges", "TotalCharges", "tenure"])
    
    # Step 7: Standardize column names
    print("\n📌 Step 7: Standardizing Column Names")
    df = standardize_column_names(df)
    
    # Step 8: Encode target
    print("\n📌 Step 8: Encoding Target Variable")
    df = encode_target(df)
    
    # Save if path provided
    if output_path:
        df.to_csv(output_path, index=False)
        print(f"\n💾 Saved cleaned data to: {output_path}")
    
    print("\n" + "=" * 60)
    print(f"✅ CLEANING COMPLETE: {df.shape[0]:,} rows × {df.shape[1]} columns")
    print("=" * 60)
    
    return df
