"""
============================================================
Customer Churn Intelligence Platform
Visualization Module
============================================================
Custom plotting functions with consistent professional styling.
Uses Seaborn + Matplotlib with a curated color palette.
============================================================
"""

import matplotlib.pyplot as plt
import matplotlib.ticker as mticker
import seaborn as sns
import pandas as pd
import numpy as np
from typing import Tuple, Optional, List
import warnings

warnings.filterwarnings("ignore")

# ============================================================
# STYLE CONFIGURATION
# ============================================================

# Professional color palette
COLORS = {
    "primary": "#2563EB",       # Blue
    "secondary": "#7C3AED",     # Purple
    "success": "#059669",       # Green
    "danger": "#DC2626",        # Red
    "warning": "#D97706",       # Amber
    "info": "#0891B2",          # Cyan
    "dark": "#1F2937",          # Dark gray
    "light": "#F3F4F6",         # Light gray
    "churned": "#EF4444",       # Red for churned
    "retained": "#10B981",      # Green for retained
}

PALETTE_CHURN = [COLORS["retained"], COLORS["churned"]]
PALETTE_MAIN = ["#2563EB", "#7C3AED", "#059669", "#D97706", "#DC2626", "#0891B2", "#EC4899", "#8B5CF6"]

# Apply global style
def set_style():
    """Apply professional plot styling."""
    plt.rcParams.update({
        "figure.facecolor": "white",
        "axes.facecolor": "white",
        "axes.grid": True,
        "axes.spines.top": False,
        "axes.spines.right": False,
        "grid.alpha": 0.3,
        "grid.color": "#E5E7EB",
        "font.family": "sans-serif",
        "font.size": 11,
        "axes.titlesize": 14,
        "axes.titleweight": "bold",
        "axes.labelsize": 12,
        "xtick.labelsize": 10,
        "ytick.labelsize": 10,
        "legend.fontsize": 10,
        "figure.dpi": 150,
    })
    sns.set_palette(PALETTE_MAIN)

set_style()


# ============================================================
# PLOTTING FUNCTIONS
# ============================================================

def plot_churn_rate_donut(df: pd.DataFrame, save_path: str = None) -> plt.Figure:
    """
    Create a donut chart showing overall churn rate.
    
    Business Question: What is the overall churn rate?
    """
    fig, ax = plt.subplots(figsize=(8, 8))
    
    churn_counts = df["churn"].value_counts()
    total = churn_counts.sum()
    
    wedges, texts, autotexts = ax.pie(
        churn_counts.values,
        labels=None,
        colors=PALETTE_CHURN,
        autopct=lambda pct: f"{pct:.1f}%\n({int(pct/100*total):,})",
        startangle=90,
        pctdistance=0.75,
        wedgeprops=dict(width=0.4, edgecolor="white", linewidth=3),
        textprops=dict(fontsize=13, fontweight="bold"),
    )
    
    # Center text
    churn_rate = churn_counts.get("Yes", 0) / total * 100
    ax.text(0, 0, f"{churn_rate:.1f}%\nChurn Rate", ha="center", va="center",
            fontsize=22, fontweight="bold", color=COLORS["dark"])
    
    ax.legend(["Retained", "Churned"], loc="lower center", ncol=2,
              bbox_to_anchor=(0.5, -0.05), frameon=False, fontsize=12)
    
    ax.set_title("Overall Customer Churn Distribution", fontsize=16, fontweight="bold", pad=20)
    
    plt.tight_layout()
    if save_path:
        fig.savefig(save_path, bbox_inches="tight", dpi=200)
    return fig


def plot_churn_by_category(df: pd.DataFrame, column: str, title: str,
                           xlabel: str = None, save_path: str = None,
                           figsize: Tuple = (10, 6)) -> plt.Figure:
    """
    Create a grouped bar chart showing churn rate by a categorical variable.
    
    Business Question: How does [column] affect churn?
    """
    fig, (ax1, ax2) = plt.subplots(1, 2, figsize=figsize, gridspec_kw={"width_ratios": [2, 1]})
    
    # Left: Stacked bar chart
    ct = pd.crosstab(df[column], df["churn"])
    ct_pct = ct.div(ct.sum(axis=1), axis=0) * 100
    
    ct_pct.plot(kind="bar", stacked=True, color=PALETTE_CHURN, ax=ax1,
                edgecolor="white", linewidth=1.5)
    
    ax1.set_title(title, fontsize=14, fontweight="bold")
    ax1.set_xlabel(xlabel or column.replace("_", " ").title(), fontsize=12)
    ax1.set_ylabel("Percentage (%)", fontsize=12)
    ax1.set_xticklabels(ax1.get_xticklabels(), rotation=45, ha="right")
    ax1.legend(["Retained", "Churned"], loc="upper right", frameon=True)
    ax1.set_ylim(0, 105)
    
    # Add percentage annotations
    for i, (idx, row) in enumerate(ct_pct.iterrows()):
        churn_pct = row.get("Yes", 0)
        ax1.text(i, 50, f"{churn_pct:.1f}%", ha="center", va="center",
                fontsize=10, fontweight="bold", color="white")
    
    # Right: Customer count
    ct.sum(axis=1).plot(kind="barh", color=COLORS["primary"], ax=ax2, edgecolor="white")
    ax2.set_title("Customer Count", fontsize=12, fontweight="bold")
    ax2.set_xlabel("Count")
    
    plt.tight_layout()
    if save_path:
        fig.savefig(save_path, bbox_inches="tight", dpi=200)
    return fig


def plot_numerical_distribution(df: pd.DataFrame, column: str, title: str,
                                 xlabel: str = None, save_path: str = None) -> plt.Figure:
    """
    Create histogram + KDE overlay comparing churned vs retained.
    
    Business Question: How does the distribution of [column] differ?
    """
    fig, ax = plt.subplots(figsize=(10, 6))
    
    for label, color in zip(["No", "Yes"], PALETTE_CHURN):
        subset = df[df["churn"] == label][column].dropna()
        ax.hist(subset, bins=30, alpha=0.5, color=color, label=f"{'Retained' if label == 'No' else 'Churned'}",
                edgecolor="white", density=True)
        subset.plot.kde(ax=ax, color=color, linewidth=2)
    
    ax.set_title(title, fontsize=14, fontweight="bold")
    ax.set_xlabel(xlabel or column.replace("_", " ").title(), fontsize=12)
    ax.set_ylabel("Density", fontsize=12)
    ax.legend(frameon=True, fontsize=11)
    
    # Add median lines
    for label, color, ls in zip(["No", "Yes"], PALETTE_CHURN, ["--", "-."]):
        median_val = df[df["churn"] == label][column].median()
        ax.axvline(median_val, color=color, linestyle=ls, alpha=0.8, linewidth=1.5)
        ax.text(median_val, ax.get_ylim()[1] * 0.9, f"Median: {median_val:.1f}",
                color=color, fontsize=9, ha="center",
                bbox=dict(boxstyle="round,pad=0.3", facecolor="white", alpha=0.8))
    
    plt.tight_layout()
    if save_path:
        fig.savefig(save_path, bbox_inches="tight", dpi=200)
    return fig


def plot_box_comparison(df: pd.DataFrame, x_col: str, y_col: str,
                        title: str, save_path: str = None) -> plt.Figure:
    """
    Create box plots comparing distributions across categories.
    
    Business Question: How does [y_col] differ across [x_col]?
    """
    fig, ax = plt.subplots(figsize=(10, 6))
    
    sns.boxplot(data=df, x=x_col, y=y_col, hue="churn",
                palette=PALETTE_CHURN, ax=ax, linewidth=1.2,
                flierprops=dict(marker="o", markersize=3, alpha=0.5))
    
    ax.set_title(title, fontsize=14, fontweight="bold")
    ax.set_xlabel(x_col.replace("_", " ").title(), fontsize=12)
    ax.set_ylabel(y_col.replace("_", " ").title(), fontsize=12)
    ax.legend(title="Churn Status", labels=["Retained", "Churned"],
              frameon=True, loc="upper right")
    
    plt.tight_layout()
    if save_path:
        fig.savefig(save_path, bbox_inches="tight", dpi=200)
    return fig


def plot_correlation_heatmap(df: pd.DataFrame, columns: List[str] = None,
                              title: str = "Feature Correlation Matrix",
                              save_path: str = None) -> plt.Figure:
    """
    Create an annotated correlation heatmap.
    
    Business Question: Which numerical features are most correlated with churn?
    """
    fig, ax = plt.subplots(figsize=(10, 8))
    
    if columns is None:
        # Select numerical columns
        num_df = df.select_dtypes(include=[np.number])
    else:
        num_df = df[columns]
    
    corr = num_df.corr()
    
    mask = np.triu(np.ones_like(corr, dtype=bool), k=1)
    
    sns.heatmap(corr, mask=mask, annot=True, fmt=".2f", cmap="RdBu_r",
                center=0, vmin=-1, vmax=1, ax=ax,
                square=True, linewidths=1, linecolor="white",
                cbar_kws={"shrink": 0.8, "label": "Correlation"},
                annot_kws={"size": 9})
    
    ax.set_title(title, fontsize=14, fontweight="bold", pad=20)
    ax.set_xticklabels(ax.get_xticklabels(), rotation=45, ha="right")
    
    plt.tight_layout()
    if save_path:
        fig.savefig(save_path, bbox_inches="tight", dpi=200)
    return fig


def plot_churn_rate_line(df: pd.DataFrame, group_col: str, title: str,
                          xlabel: str = None, save_path: str = None) -> plt.Figure:
    """
    Create a line chart showing churn rate across ordered categories.
    
    Business Question: How does churn rate trend across [group_col]?
    """
    fig, ax1 = plt.subplots(figsize=(10, 6))
    
    churn_by_group = df.groupby(group_col).agg(
        total=("churn", "count"),
        churned=("churn_flag", "sum")
    )
    churn_by_group["churn_rate"] = churn_by_group["churned"] / churn_by_group["total"] * 100
    
    # Bar for customer count
    ax1.bar(range(len(churn_by_group)), churn_by_group["total"],
            color=COLORS["primary"], alpha=0.3, label="Customer Count")
    ax1.set_ylabel("Customer Count", color=COLORS["primary"], fontsize=12)
    ax1.set_xlabel(xlabel or group_col.replace("_", " ").title(), fontsize=12)
    
    # Line for churn rate
    ax2 = ax1.twinx()
    ax2.plot(range(len(churn_by_group)), churn_by_group["churn_rate"],
             color=COLORS["danger"], marker="o", linewidth=2.5, markersize=8,
             label="Churn Rate %", zorder=5)
    ax2.set_ylabel("Churn Rate (%)", color=COLORS["danger"], fontsize=12)
    
    ax1.set_xticks(range(len(churn_by_group)))
    ax1.set_xticklabels(churn_by_group.index, rotation=45, ha="right")
    
    ax1.set_title(title, fontsize=14, fontweight="bold")
    
    # Combined legend
    lines1, labels1 = ax1.get_legend_handles_labels()
    lines2, labels2 = ax2.get_legend_handles_labels()
    ax1.legend(lines1 + lines2, labels1 + labels2, loc="upper right", frameon=True)
    
    plt.tight_layout()
    if save_path:
        fig.savefig(save_path, bbox_inches="tight", dpi=200)
    return fig


def plot_service_churn_comparison(df: pd.DataFrame, save_path: str = None) -> plt.Figure:
    """
    Create a multi-bar chart comparing churn rates across all services.
    
    Business Question: Which services have the strongest retention effect?
    """
    service_cols = ["online_security", "online_backup", "device_protection",
                    "tech_support", "streaming_tv", "streaming_movies"]
    
    # Only include columns that exist
    service_cols = [c for c in service_cols if c in df.columns]
    
    churn_rates = []
    for col in service_cols:
        for val in ["Yes", "No"]:
            subset = df[df[col] == val]
            if len(subset) > 0:
                rate = subset["churn_flag"].mean() * 100
                churn_rates.append({
                    "Service": col.replace("_", " ").title(),
                    "Subscribed": val,
                    "Churn Rate": rate
                })
    
    rates_df = pd.DataFrame(churn_rates)
    
    fig, ax = plt.subplots(figsize=(12, 6))
    
    sns.barplot(data=rates_df, x="Service", y="Churn Rate", hue="Subscribed",
                palette=[COLORS["danger"], COLORS["success"]], ax=ax,
                edgecolor="white", linewidth=1.5)
    
    ax.set_title("Churn Rate by Service Subscription", fontsize=14, fontweight="bold")
    ax.set_xlabel("")
    ax.set_ylabel("Churn Rate (%)", fontsize=12)
    ax.set_xticklabels(ax.get_xticklabels(), rotation=45, ha="right")
    ax.legend(title="Subscribed?", frameon=True)
    
    # Add value labels
    for p in ax.patches:
        if p.get_height() > 0:
            ax.annotate(f"{p.get_height():.1f}%",
                       (p.get_x() + p.get_width() / 2., p.get_height()),
                       ha="center", va="bottom", fontsize=8, fontweight="bold")
    
    plt.tight_layout()
    if save_path:
        fig.savefig(save_path, bbox_inches="tight", dpi=200)
    return fig


def plot_model_comparison(results_df: pd.DataFrame, save_path: str = None) -> plt.Figure:
    """
    Create a model comparison chart for ML evaluation.
    
    Business Question: Which model performs best for churn prediction?
    """
    fig, axes = plt.subplots(1, 2, figsize=(14, 6))
    
    # Left: Metrics comparison bar chart
    metrics = ["accuracy", "precision", "recall", "f1_score", "roc_auc"]
    available_metrics = [m for m in metrics if m in results_df.columns]
    
    results_melted = results_df.melt(
        id_vars="model", value_vars=available_metrics,
        var_name="Metric", value_name="Score"
    )
    
    sns.barplot(data=results_melted, x="Metric", y="Score", hue="model",
                palette=PALETTE_MAIN[:len(results_df)], ax=axes[0],
                edgecolor="white", linewidth=1)
    
    axes[0].set_title("Model Performance Comparison", fontsize=14, fontweight="bold")
    axes[0].set_ylim(0, 1.05)
    axes[0].set_ylabel("Score", fontsize=12)
    axes[0].set_xlabel("")
    axes[0].legend(title="Model", frameon=True, fontsize=9)
    axes[0].set_xticklabels([m.replace("_", " ").title() for m in available_metrics],
                            rotation=45, ha="right")
    
    # Right: Radar/spider chart
    if len(available_metrics) >= 3:
        ax_radar = axes[1]
        ax_radar.set_title("Performance Profile", fontsize=14, fontweight="bold")
        
        x = np.arange(len(available_metrics))
        width = 0.8 / len(results_df)
        
        for i, (_, row) in enumerate(results_df.iterrows()):
            values = [row[m] for m in available_metrics]
            ax_radar.barh(x + i * width, values, width,
                         color=PALETTE_MAIN[i], alpha=0.8, label=row["model"],
                         edgecolor="white")
        
        ax_radar.set_yticks(x + width * (len(results_df) - 1) / 2)
        ax_radar.set_yticklabels([m.replace("_", " ").title() for m in available_metrics])
        ax_radar.set_xlim(0, 1.05)
        ax_radar.set_xlabel("Score")
        ax_radar.legend(title="Model", frameon=True, fontsize=9)
    
    plt.tight_layout()
    if save_path:
        fig.savefig(save_path, bbox_inches="tight", dpi=200)
    return fig


def plot_feature_importance(importances: pd.DataFrame, top_n: int = 15,
                             title: str = "Feature Importance",
                             save_path: str = None) -> plt.Figure:
    """
    Create a horizontal bar chart of feature importances.
    
    Business Question: What are the top churn drivers?
    """
    fig, ax = plt.subplots(figsize=(10, 8))
    
    top_features = importances.nlargest(top_n, "importance")
    
    colors = plt.cm.RdYlGn_r(np.linspace(0.2, 0.8, len(top_features)))
    
    bars = ax.barh(range(len(top_features)), top_features["importance"].values,
                   color=colors, edgecolor="white", linewidth=1)
    
    ax.set_yticks(range(len(top_features)))
    ax.set_yticklabels(top_features["feature"].values, fontsize=11)
    ax.invert_yaxis()
    
    ax.set_title(title, fontsize=14, fontweight="bold")
    ax.set_xlabel("Importance Score", fontsize=12)
    
    # Add value labels
    for bar in bars:
        width = bar.get_width()
        ax.text(width + 0.001, bar.get_y() + bar.get_height() / 2,
                f"{width:.4f}", va="center", fontsize=9)
    
    plt.tight_layout()
    if save_path:
        fig.savefig(save_path, bbox_inches="tight", dpi=200)
    return fig


def plot_confusion_matrix_custom(cm, labels: List[str] = None,
                                  title: str = "Confusion Matrix",
                                  save_path: str = None) -> plt.Figure:
    """
    Create a styled confusion matrix heatmap.
    """
    if labels is None:
        labels = ["Retained", "Churned"]
    
    fig, ax = plt.subplots(figsize=(8, 6))
    
    sns.heatmap(cm, annot=True, fmt="d", cmap="Blues", ax=ax,
                xticklabels=labels, yticklabels=labels,
                linewidths=2, linecolor="white",
                annot_kws={"size": 16, "fontweight": "bold"},
                cbar_kws={"shrink": 0.8})
    
    ax.set_title(title, fontsize=14, fontweight="bold", pad=15)
    ax.set_xlabel("Predicted", fontsize=12, fontweight="bold")
    ax.set_ylabel("Actual", fontsize=12, fontweight="bold")
    
    plt.tight_layout()
    if save_path:
        fig.savefig(save_path, bbox_inches="tight", dpi=200)
    return fig


def plot_roc_curves(roc_data: dict, save_path: str = None) -> plt.Figure:
    """
    Plot ROC curves for multiple models.
    
    Parameters
    ----------
    roc_data : dict
        {model_name: (fpr, tpr, auc_score)}
    """
    fig, ax = plt.subplots(figsize=(8, 8))
    
    for i, (name, (fpr, tpr, auc)) in enumerate(roc_data.items()):
        ax.plot(fpr, tpr, color=PALETTE_MAIN[i], linewidth=2.5,
                label=f"{name} (AUC = {auc:.4f})")
    
    ax.plot([0, 1], [0, 1], "k--", alpha=0.5, linewidth=1, label="Random (AUC = 0.5)")
    
    ax.set_title("ROC Curve Comparison", fontsize=14, fontweight="bold")
    ax.set_xlabel("False Positive Rate", fontsize=12)
    ax.set_ylabel("True Positive Rate", fontsize=12)
    ax.legend(loc="lower right", frameon=True, fontsize=10)
    ax.set_xlim([-0.02, 1.02])
    ax.set_ylim([-0.02, 1.02])
    ax.set_aspect("equal")
    
    plt.tight_layout()
    if save_path:
        fig.savefig(save_path, bbox_inches="tight", dpi=200)
    return fig
