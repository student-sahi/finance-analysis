# finance-analysis
# 💳 Finance Transactions Analytics — SQL + Power BI

An end-to-end analytics project that cleans, models, and visualizes 50,000+ bank transaction records to surface insights on revenue, customer behavior, fraud risk, and operations.

![Power BI](https://img.shields.io/badge/Power%20BI-F2C811?style=flat&logo=powerbi&logoColor=black)
![MySQL](https://img.shields.io/badge/MySQL-4479A1?style=flat&logo=mysql&logoColor=white)
![DAX](https://img.shields.io/badge/DAX-Time%20Intelligence-orange)

---

## 📌 Project Overview

This project analyzes transaction and customer data for a retail banking dataset, working through the full pipeline: **data cleaning → SQL analysis → data modeling → DAX measures → interactive Power BI dashboard**.

The goal was to answer real business questions a finance/analytics team would ask — not just build charts, but drive toward decisions around revenue, fraud, and customer value.

## 🗂️ Dataset

| Table | Rows | Description |
|---|---|---|
| `finance_transactions` | 50,000 | Transaction-level records: amount, fees, tax, channel, merchant category, status, fraud flag, risk score |
| `customers` | 5,000 | Customer profile: segment, occupation, city, state, join date, income |

**Coverage:** Jan 2023 – Apr 2026 · 20 cities · 13 states · 7 transaction channels (POS, Net Banking, UPI, ATM, Branch, Auto Debit, Mobile App)

## 🧹 Data Cleaning (SQL)

Before analysis, the raw data was audited and cleaned for consistency issues, including:
- Standardizing inconsistent channel labels (e.g. `M@bile App` → `Mobile App`)
- Normalizing currency codes (e.g. `inr` → `INR`)

> **Note:** In this project, cleaning was done via `UPDATE` statements directly on the source table for simplicity. In a production pipeline, this would instead be handled in a staging layer or Power Query (M) transformations to preserve the raw source data.

## 🔍 SQL Analysis

18 business questions were answered using MySQL, organized into four themes:

**Revenue & Financial Health**
- Monthly transaction volume trend
- Top 5 merchant categories by fee/tax revenue
- Average transaction size by customer segment
- Revenue share (%) by channel

**Customer Behavior**
- Top 20 highest-value customers
- Average transactions per customer by occupation
- Customers with only failed/pending transactions
- Transaction volume by city vs. customer count
- Customer tenure by segment

**Risk & Fraud**
- Fraud rate by channel
- Risk score vs. fraud correlation
- Fraud concentration by merchant category
- Fraud rate by city
- Transaction size: fraud vs. legitimate

**Operations**
- Failure rate by channel
- Pending transaction concentration by merchant category
- Average fee by transaction type
- Volume by day of week

**Techniques used:** CTEs, window functions (`SUM() OVER()`), multi-table joins, `NOT EXISTS` subqueries, conditional aggregation, date parsing (`STR_TO_DATE`, `DATE_FORMAT`, `DAYNAME`).

Full queries: [`Finance.sql`](./Finance.sql)

## 📊 Power BI Dashboard

A 2-page interactive report built on top of a star-schema-style model (Calendar table + fact/dimension tables):

**Overview page:** KPI cards, monthly volume trend (area chart), revenue by category (donut), channel comparison (bar chart), transaction table, slicers, page navigation

**Transactions page:** Detailed transaction-level table with slicers and drill-through

### DAX Measures (19 total)
Includes time-intelligence and derived metrics such as:
- `Total Amount`, `Total Transactions`, `Avg Transaction Value`, `Fees Amount`, `Tax Amounts`
- Year-over-year comparisons using `CALCULATE` + `SAMEPERIODLASTYEAR`
- Growth and % change metrics using `DIVIDE` (safe division to handle zero denominators)

## 📈 Key Insights

- **₹45.5+ Cr** in total transaction volume across 50,000 transactions
- **₹8.57L** generated in combined fee and tax revenue
- **1.26%** overall fraud rate, with concentration varying meaningfully by channel and merchant category
- **85.74%** transaction success rate, with failure rates varying by channel — useful for pinpointing reliability issues
- Revenue and transaction volume are not evenly distributed across cities, and don't always track directly with customer count

## 🛠️ Tools Used

- **MySQL** — data cleaning, exploratory analysis, business question SQL
- **Power BI Desktop** — data modeling, DAX measures, dashboard design
- **DAX** — Time intelligence, YoY analysis, KPI calculations

## 📁 Repository Contents

```
├── Finance.pbix     # Power BI report (data model + dashboard)
├── Finance.sql      # SQL scripts: cleaning + 18 business-question queries
└── README.md        # Project documentation
```
---
