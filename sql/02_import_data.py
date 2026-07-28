"""
============================================================
Customer Churn Intelligence Platform
Phase 2: Import CSV Data into SQLite Database
============================================================
This script reads the IBM Telco Customer Churn CSV,
normalizes it into 4 tables, and loads into SQLite.
============================================================
"""

import sqlite3
import pandas as pd
import os
import sys

# --- Configuration ---
PROJECT_ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
CSV_PATH = os.path.join(PROJECT_ROOT, "data", "raw", "telco_customer_churn.csv")
DB_PATH = os.path.join(PROJECT_ROOT, "data", "database", "telco_churn.db")
SCHEMA_PATH = os.path.join(PROJECT_ROOT, "sql", "01_schema_design.sql")


def load_and_clean_csv(csv_path: str) -> pd.DataFrame:
    """Load the raw CSV and perform minimal cleaning for SQL import."""
    print(f"📂 Loading CSV from: {csv_path}")
    df = pd.read_csv(csv_path)

    print(f"   ✅ Loaded {len(df):,} rows, {len(df.columns)} columns")

    # Fix TotalCharges: replace blank strings with None
    df["TotalCharges"] = df["TotalCharges"].replace(" ", None)
    df["TotalCharges"] = pd.to_numeric(df["TotalCharges"], errors="coerce")

    return df


def create_database(db_path: str, schema_path: str) -> sqlite3.Connection:
    """Create SQLite database and execute schema."""
    # Remove existing database for clean re-run
    if os.path.exists(db_path):
        os.remove(db_path)
        print(f"🗑️  Removed existing database")

    conn = sqlite3.connect(db_path)
    conn.execute("PRAGMA foreign_keys = ON;")

    # Execute schema
    with open(schema_path, "r") as f:
        schema_sql = f.read()
    conn.executescript(schema_sql)
    print(f"🏗️  Database created at: {db_path}")
    print(f"   ✅ Schema applied successfully")

    return conn


def insert_data(conn: sqlite3.Connection, df: pd.DataFrame) -> None:
    """Insert data into normalized tables."""
    cursor = conn.cursor()

    # --- Table 1: customers ---
    customers_data = df[["customerID", "gender", "SeniorCitizen", "Partner", "Dependents"]].values.tolist()
    cursor.executemany(
        "INSERT INTO customers (customer_id, gender, senior_citizen, partner, dependents) VALUES (?, ?, ?, ?, ?)",
        customers_data,
    )
    print(f"   ✅ Inserted {len(customers_data):,} rows into 'customers'")

    # --- Table 2: services ---
    services_data = df[
        [
            "customerID",
            "PhoneService",
            "MultipleLines",
            "InternetService",
            "OnlineSecurity",
            "OnlineBackup",
            "DeviceProtection",
            "TechSupport",
            "StreamingTV",
            "StreamingMovies",
        ]
    ].values.tolist()
    cursor.executemany(
        """INSERT INTO services 
        (customer_id, phone_service, multiple_lines, internet_service, 
         online_security, online_backup, device_protection, tech_support, 
         streaming_tv, streaming_movies) 
        VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)""",
        services_data,
    )
    print(f"   ✅ Inserted {len(services_data):,} rows into 'services'")

    # --- Table 3: accounts ---
    accounts_data = df[
        [
            "customerID",
            "tenure",
            "Contract",
            "PaperlessBilling",
            "PaymentMethod",
            "MonthlyCharges",
            "TotalCharges",
        ]
    ].values.tolist()
    cursor.executemany(
        """INSERT INTO accounts 
        (customer_id, tenure, contract, paperless_billing, payment_method, 
         monthly_charges, total_charges) 
        VALUES (?, ?, ?, ?, ?, ?, ?)""",
        accounts_data,
    )
    print(f"   ✅ Inserted {len(accounts_data):,} rows into 'accounts'")

    # --- Table 4: churn_status ---
    churn_data = df[["customerID", "Churn"]].values.tolist()
    cursor.executemany(
        "INSERT INTO churn_status (customer_id, churn) VALUES (?, ?)",
        churn_data,
    )
    print(f"   ✅ Inserted {len(churn_data):,} rows into 'churn_status'")

    conn.commit()


def verify_data(conn: sqlite3.Connection) -> None:
    """Verify data was loaded correctly."""
    print("\n📊 Verification:")
    tables = ["customers", "services", "accounts", "churn_status"]
    for table in tables:
        count = conn.execute(f"SELECT COUNT(*) FROM {table}").fetchone()[0]
        print(f"   {table}: {count:,} rows")

    # Quick churn distribution check
    result = conn.execute(
        "SELECT churn, COUNT(*) as cnt FROM churn_status GROUP BY churn"
    ).fetchall()
    print(f"\n📈 Churn Distribution:")
    for row in result:
        print(f"   {row[0]}: {row[1]:,} customers")


def main():
    """Main execution pipeline."""
    print("=" * 60)
    print("Customer Churn Intelligence Platform — Data Import")
    print("=" * 60)

    # Step 1: Load CSV
    df = load_and_clean_csv(CSV_PATH)

    # Step 2: Create database
    conn = create_database(DB_PATH, SCHEMA_PATH)

    # Step 3: Insert data
    print("\n📥 Inserting data into normalized tables...")
    insert_data(conn, df)

    # Step 4: Verify
    verify_data(conn)

    conn.close()
    print("\n✅ Data import complete!")
    print("=" * 60)


if __name__ == "__main__":
    main()
