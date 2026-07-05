# TechSales BI — Microsoft Fabric Analytics Project

End-to-end BI pipeline for a synthetic Greek tech-retail sales dataset, built entirely in **Microsoft Fabric** (Lakehouse → Warehouse → Direct Lake semantic model → Power BI report).

## 🎯 Project Overview

60,000 order-line records (2024–2026) covering products, customers, regions, and channels across Greece. The project simulates a realistic retail analytics scenario: multi-currency-formatted raw data, returns handling, discount strategy analysis, and regional/segment performance reporting.


## 🏗️ Architecture

```
Raw CSV (Files/)
      │
      ▼
┌─────────────────────────────────────┐
│  BRONZE — PySpark Notebook          │
│  • Currency parsing (€, comma/dot)  │
│  • Type casting (dates, ints)       │
│  • Write to Delta tables            │
└─────────────────────────────────────┘
      │
      ▼
┌─────────────────────────────────────┐
│  SILVER/GOLD — SQL Warehouse Views  │
│  • Greek → English mapping          │
│    (City, Region, Channel)          │
│  • Computed columns (IsLoss)        │
└─────────────────────────────────────┘
      │
      ▼
┌─────────────────────────────────────┐
│  Direct Lake on SQL                 │
│  Semantic Model (views only,        │
│  no raw tables — single source      │
│  of truth)                          │
└─────────────────────────────────────┘
      │
      ▼
   Power BI Report (4 pages)
```

**Design principle:** the notebook owns all *type-fixing* (currency formats, dates, ints); the SQL views own all *business/semantic logic* (localization, computed flags). This separation avoids redundant cleaning logic scattered across layers.

## 📊 Data Model

Star schema:
- `Fact_sales_view` (60K rows) — order lines
- `dim_customers_VIEW` — customer demographics, segment (Bronze/Silver/Gold/Platinum)
- `dim_products_VIEW` — product catalog, category, brand
- `dim_date_VIEW` — calendar table (2024–2026), marked as Date Table

## 🔑 Key Design Decisions

**Returns are signed, not excluded.** A returned order (`Returned = 1`) carries a negative Revenue/Cost/Profit at the row level — this mirrors standard accounting practice (a return is a contra-entry against the original sale), not a data quality issue. The report exposes both **Gross Revenue** (as if no returns occurred) and **Net Revenue** (actual), so return impact is visible rather than hidden inside one blended number.

**Loss analysis is split by cause.** "Loss from Discounting" and "Loss from Returns" are tracked as separate measures — a discount-driven loss (pricing strategy) and a return-driven loss (customer satisfaction/quality) require different business responses, so collapsing them into one KPI would obscure the signal.

**Grain consistency in rate measures.** `Loss Order Rate` divides a distinct-order-level numerator by a distinct-order-level denominator (`DISTINCTCOUNT(OrderID)`), not row count — an early version mixed grains (order-line count vs. distinct order count) and silently produced an incorrect rate.

## 📐 Key DAX Measures

| Measure | Purpose |
|---|---|
| `Total Revenue` / `Total Cost` / `Total Profit` | Net totals (SUM, returns already signed) |
| `Gross Revenue` | `SUMX(..., ABS(Revenue))` — as if no returns |
| `Gross Margin %` | `DIVIDE(Profit, Revenue, 0)` |
| `Loss from Discounting` | Losses on non-returned orders only |
| `Loss from Returns` | Total profit impact of returned orders |
| `Loss Order Rate` | `DIVIDE([Loss order], DISTINCTCOUNT(OrderID), 0)` |
| `Profit Impact vs No Disc %` | Counterfactual: profit if no discounts were given |

Full list in [`dax/measures.md`](dax/measures.md).

## 📄 Report Pages

1. **Overview** — headline KPIs, monthly revenue trend, sales by category/channel
2. **Order Detail** — line-level table, returns-related KPIs, Gross vs Net Revenue trend
3. **Segments & Regions** — customer segment breakdown, regional map, profit by brand
4. **Loss Analysis** — discount-vs-profit scatter, loss rate by category/channel, returns by brand/product



## 🛠️ Tech Stack

Microsoft Fabric (Lakehouse, Data Warehouse, Direct Lake), PySpark, T-SQL, DAX, Power BI.

## 📁 Repo Structure

```
TechSales-BI-Fabric/
├── README.md
├── data/
│   └── raw/
│       ├── technological_business_sales.csv
│       ├── dim_products.csv
│       ├── dim_customers.csv
│       └── dim_date.cs
├── notebooks/
│   └── data_cleaning.ipynb
├── sql/
│   ├── fact_sales_view.sql
│   ├── dim_date_view.sql
│   └── dim_products_view.sql
├── dax/
│   └── measures.md
└── screenshots/
    ├── page1_overview.png
    ├── page2_order_detail.png
    ├── page3_segments_regions.png
    └── page4_loss_analysis.png
```
