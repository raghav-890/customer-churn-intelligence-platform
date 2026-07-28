"""
============================================================
Customer Churn Intelligence Platform
Model Training Module
============================================================
Reusable functions for training, evaluating, and comparing
machine learning models for churn prediction.
============================================================
"""

import pandas as pd
import numpy as np
from typing import Dict, Tuple, List, Any

from sklearn.model_selection import train_test_split, RandomizedSearchCV, StratifiedKFold
from sklearn.preprocessing import StandardScaler, LabelEncoder
from sklearn.linear_model import LogisticRegression
from sklearn.tree import DecisionTreeClassifier
from sklearn.ensemble import RandomForestClassifier
from sklearn.metrics import (
    accuracy_score, precision_score, recall_score, f1_score,
    roc_auc_score, confusion_matrix, classification_report, roc_curve
)
from sklearn.pipeline import Pipeline

import xgboost as xgb
from imblearn.over_sampling import SMOTE

import joblib
import warnings

warnings.filterwarnings("ignore")


# ============================================================
# DATA PREPARATION
# ============================================================

def prepare_features(df: pd.DataFrame,
                     target_col: str = "churn_flag",
                     drop_cols: List[str] = None,
                     test_size: float = 0.2,
                     random_state: int = 42) -> Tuple:
    """
    Prepare features for modeling: encode, scale, split.
    
    Parameters
    ----------
    df : pd.DataFrame
        Feature-engineered dataframe
    target_col : str
        Target variable column name
    drop_cols : list
        Columns to exclude from features
    test_size : float
        Test set proportion
    random_state : int
        Random seed
    
    Returns
    -------
    tuple
        (X_train, X_test, y_train, y_test, feature_names, preprocessor_info)
    """
    if drop_cols is None:
        drop_cols = ["customer_id", "churn", "churn_flag"]
    
    # Separate features and target
    feature_cols = [c for c in df.columns if c not in drop_cols]
    X = df[feature_cols].copy()
    y = df[target_col].copy()
    
    print(f"📊 Feature Matrix: {X.shape[0]:,} samples × {X.shape[1]} features")
    print(f"📊 Target Distribution: {dict(y.value_counts())}")
    print(f"   Class Balance: {y.mean()*100:.1f}% positive (churned)")
    
    # Identify column types
    cat_cols = X.select_dtypes(include=["object", "category"]).columns.tolist()
    num_cols = X.select_dtypes(include=[np.number]).columns.tolist()
    
    print(f"\n   Categorical features ({len(cat_cols)}): {cat_cols}")
    print(f"   Numerical features ({len(num_cols)}): {num_cols}")
    
    # One-hot encode categorical variables
    X_encoded = pd.get_dummies(X, columns=cat_cols, drop_first=True, dtype=int)
    
    # Train-test split (stratified)
    X_train, X_test, y_train, y_test = train_test_split(
        X_encoded, y, test_size=test_size, random_state=random_state, stratify=y
    )
    
    print(f"\n   Train set: {X_train.shape[0]:,} samples")
    print(f"   Test set: {X_test.shape[0]:,} samples")
    
    # Scale numerical features
    scaler = StandardScaler()
    num_cols_encoded = [c for c in num_cols if c in X_encoded.columns]
    X_train[num_cols_encoded] = scaler.fit_transform(X_train[num_cols_encoded])
    X_test[num_cols_encoded] = scaler.transform(X_test[num_cols_encoded])
    
    print(f"   ✅ Scaled {len(num_cols_encoded)} numerical features")
    
    # Apply SMOTE to training data
    smote = SMOTE(random_state=random_state)
    X_train_balanced, y_train_balanced = smote.fit_resample(X_train, y_train)
    
    print(f"\n   SMOTE applied:")
    print(f"   Before: {dict(y_train.value_counts())}")
    print(f"   After:  {dict(pd.Series(y_train_balanced).value_counts())}")
    
    preprocessor_info = {
        "scaler": scaler,
        "feature_names": X_encoded.columns.tolist(),
        "cat_cols_original": cat_cols,
        "num_cols": num_cols_encoded,
    }
    
    return X_train_balanced, X_test, y_train_balanced, y_test, X_encoded.columns.tolist(), preprocessor_info


# ============================================================
# MODEL TRAINING
# ============================================================

def get_models() -> Dict[str, Any]:
    """
    Get dictionary of models with default configurations.
    
    Returns
    -------
    dict
        {model_name: model_instance}
    """
    models = {
        "Logistic Regression": LogisticRegression(
            max_iter=1000,
            class_weight="balanced",
            random_state=42,
            C=1.0,
            solver="lbfgs"
        ),
        "Decision Tree": DecisionTreeClassifier(
            max_depth=10,
            min_samples_split=20,
            min_samples_leaf=10,
            class_weight="balanced",
            random_state=42
        ),
        "Random Forest": RandomForestClassifier(
            n_estimators=200,
            max_depth=15,
            min_samples_split=10,
            min_samples_leaf=5,
            class_weight="balanced",
            random_state=42,
            n_jobs=-1
        ),
        "XGBoost": xgb.XGBClassifier(
            n_estimators=200,
            max_depth=6,
            learning_rate=0.1,
            scale_pos_weight=3,
            random_state=42,
            eval_metric="logloss",
            use_label_encoder=False,
            n_jobs=-1
        ),
    }
    return models


def train_model(model, X_train, y_train, model_name: str = "Model"):
    """
    Train a single model.
    
    Parameters
    ----------
    model : sklearn estimator
        Model to train
    X_train : array-like
        Training features
    y_train : array-like
        Training labels
    model_name : str
        Name for logging
    
    Returns
    -------
    trained model
    """
    print(f"🏋️ Training {model_name}...", end=" ")
    model.fit(X_train, y_train)
    print("✅ Done")
    return model


def evaluate_model(model, X_test, y_test, model_name: str = "Model") -> Dict:
    """
    Evaluate a trained model on test data.
    
    Parameters
    ----------
    model : trained sklearn estimator
    X_test : array-like
        Test features
    y_test : array-like
        True labels
    model_name : str
        Name for logging
    
    Returns
    -------
    dict
        Dictionary of evaluation metrics
    """
    y_pred = model.predict(X_test)
    y_prob = model.predict_proba(X_test)[:, 1] if hasattr(model, "predict_proba") else None
    
    metrics = {
        "model": model_name,
        "accuracy": accuracy_score(y_test, y_pred),
        "precision": precision_score(y_test, y_pred),
        "recall": recall_score(y_test, y_pred),
        "f1_score": f1_score(y_test, y_pred),
        "roc_auc": roc_auc_score(y_test, y_prob) if y_prob is not None else None,
    }
    
    cm = confusion_matrix(y_test, y_pred)
    fpr, tpr, _ = roc_curve(y_test, y_prob) if y_prob is not None else (None, None, None)
    
    print(f"\n📊 {model_name} Results:")
    print(f"   Accuracy:  {metrics['accuracy']:.4f}")
    print(f"   Precision: {metrics['precision']:.4f}")
    print(f"   Recall:    {metrics['recall']:.4f}  ← Business Priority")
    print(f"   F1-Score:  {metrics['f1_score']:.4f}")
    print(f"   ROC-AUC:   {metrics['roc_auc']:.4f}")
    print(f"\n   Confusion Matrix:")
    print(f"   TN={cm[0][0]:,}  FP={cm[0][1]:,}")
    print(f"   FN={cm[1][0]:,}  TP={cm[1][1]:,}")
    
    return {
        "metrics": metrics,
        "confusion_matrix": cm,
        "roc_curve": (fpr, tpr, metrics["roc_auc"]),
        "predictions": y_pred,
        "probabilities": y_prob,
    }


def train_and_evaluate_all(X_train, X_test, y_train, y_test) -> Tuple[Dict, pd.DataFrame]:
    """
    Train and evaluate all models.
    
    Returns
    -------
    tuple
        (results_dict, comparison_df)
    """
    print("=" * 60)
    print("MODEL TRAINING & EVALUATION")
    print("=" * 60)
    
    models = get_models()
    results = {}
    
    for name, model in models.items():
        trained_model = train_model(model, X_train, y_train, name)
        result = evaluate_model(trained_model, X_test, y_test, name)
        result["model_object"] = trained_model
        results[name] = result
    
    # Create comparison dataframe
    comparison = pd.DataFrame([r["metrics"] for r in results.values()])
    comparison = comparison.sort_values("recall", ascending=False)
    
    print("\n" + "=" * 60)
    print("MODEL COMPARISON (sorted by Recall)")
    print("=" * 60)
    print(comparison.to_string(index=False))
    
    return results, comparison


# ============================================================
# HYPERPARAMETER TUNING
# ============================================================

def get_param_grids() -> Dict[str, Dict]:
    """Get hyperparameter search spaces for top models."""
    return {
        "Random Forest": {
            "n_estimators": [100, 200, 300, 500],
            "max_depth": [5, 10, 15, 20, None],
            "min_samples_split": [2, 5, 10, 20],
            "min_samples_leaf": [1, 2, 5, 10],
            "max_features": ["sqrt", "log2", None],
        },
        "XGBoost": {
            "n_estimators": [100, 200, 300, 500],
            "max_depth": [3, 5, 7, 10],
            "learning_rate": [0.01, 0.05, 0.1, 0.2],
            "subsample": [0.6, 0.8, 1.0],
            "colsample_bytree": [0.6, 0.8, 1.0],
            "scale_pos_weight": [1, 2, 3, 5],
            "gamma": [0, 0.1, 0.5, 1],
        },
    }


def tune_model(model_name: str, X_train, y_train,
               n_iter: int = 50, cv: int = 5,
               scoring: str = "recall") -> Tuple[Any, Dict]:
    """
    Perform hyperparameter tuning using RandomizedSearchCV.
    
    Parameters
    ----------
    model_name : str
        Name of model to tune
    X_train : array-like
        Training features
    y_train : array-like
        Training labels
    n_iter : int
        Number of parameter combinations to try
    cv : int
        Cross-validation folds
    scoring : str
        Optimization metric (recall is business priority)
    
    Returns
    -------
    tuple
        (best_model, best_params)
    """
    param_grids = get_param_grids()
    
    if model_name not in param_grids:
        raise ValueError(f"No param grid for {model_name}")
    
    if model_name == "Random Forest":
        base_model = RandomForestClassifier(random_state=42, n_jobs=-1, class_weight="balanced")
    elif model_name == "XGBoost":
        base_model = xgb.XGBClassifier(random_state=42, eval_metric="logloss",
                                        use_label_encoder=False, n_jobs=-1)
    else:
        raise ValueError(f"Unknown model: {model_name}")
    
    print(f"\n🔧 Tuning {model_name} (n_iter={n_iter}, cv={cv}, scoring={scoring})")
    
    search = RandomizedSearchCV(
        estimator=base_model,
        param_distributions=param_grids[model_name],
        n_iter=n_iter,
        cv=StratifiedKFold(n_splits=cv, shuffle=True, random_state=42),
        scoring=scoring,
        random_state=42,
        n_jobs=-1,
        verbose=0,
    )
    
    search.fit(X_train, y_train)
    
    print(f"   Best {scoring}: {search.best_score_:.4f}")
    print(f"   Best params: {search.best_params_}")
    
    return search.best_estimator_, search.best_params_


# ============================================================
# MODEL PERSISTENCE
# ============================================================

def save_model(model, filepath: str, model_name: str = "Model"):
    """Save trained model to disk."""
    joblib.dump(model, filepath)
    print(f"💾 Saved {model_name} to: {filepath}")


def load_model(filepath: str):
    """Load trained model from disk."""
    model = joblib.load(filepath)
    print(f"📂 Loaded model from: {filepath}")
    return model


# ============================================================
# FEATURE IMPORTANCE
# ============================================================

def get_feature_importance(model, feature_names: List[str],
                           model_name: str = "Model") -> pd.DataFrame:
    """
    Extract feature importance from a trained model.
    
    Parameters
    ----------
    model : trained model
        Must have feature_importances_ or coef_ attribute
    feature_names : list
        List of feature names
    model_name : str
        Name for logging
    
    Returns
    -------
    pd.DataFrame
        DataFrame with feature names and importance scores
    """
    if hasattr(model, "feature_importances_"):
        importances = model.feature_importances_
    elif hasattr(model, "coef_"):
        importances = np.abs(model.coef_[0])
    else:
        raise ValueError(f"{model_name} doesn't have feature importances")
    
    importance_df = pd.DataFrame({
        "feature": feature_names,
        "importance": importances
    }).sort_values("importance", ascending=False).reset_index(drop=True)
    
    # Normalize to sum to 1
    importance_df["importance_pct"] = (
        importance_df["importance"] / importance_df["importance"].sum() * 100
    ).round(2)
    
    print(f"\n📊 Top 10 Features — {model_name}:")
    for _, row in importance_df.head(10).iterrows():
        bar = "█" * int(row["importance_pct"])
        print(f"   {row['feature']:35s} {bar} {row['importance_pct']:.1f}%")
    
    return importance_df
