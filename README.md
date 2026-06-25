# 🚀 Crypto Portfolio Tracking Platform

An end-to-end modern Data Engineering project that implements a **Medallion Architecture** on Databricks to continuously track and value cryptocurrency portfolios.

The platform ingests market price feeds and user transaction ledgers, transforms raw datasets through Bronze, Silver, and Gold layers using **dbt Core**, and exposes curated analytics to business users through **Google Looker Studio** dashboards.

---

# 📌 Project Overview

This project demonstrates the implementation of a production-style analytics platform for cryptocurrency portfolio tracking.

The system solves a common financial analytics challenge:

> How can historical portfolio balances be accurately tracked when users do not transact every day?

To address this, the platform generates a dense historical timeline using date spines, cross joins, and analytical window functions to forward-fill portfolio balances across non-transaction days.

This enables continuous daily valuation of crypto holdings using historical market prices.

---

# 🏗️ Architecture

```text
                +----------------------+
                | Raw Market Prices    |
                +----------------------+
                           |
                           v
                +----------------------+
                | User Transactions    |
                +----------------------+
                           |
                           v
        ==================================================
                        DATABRICKS PLATFORM
        ==================================================

                Bronze Layer (Raw Data)

                           |
                           v

                Silver Layer (Cleaned Data)

                stg_market_prices
                stg_user_transactions

                           |
                           v

                 Gold Layer (Business Logic)

           fct_daily_portfolio_valuation

                           |
                           v

               Google Looker Studio Dashboard
```

---

# 🏛️ Medallion Architecture

## Bronze Layer

Stores raw ingested datasets without business transformations.

Typical datasets include:

- Raw crypto market prices
- Raw user transaction ledgers

---

## Silver Layer

Cleanses, standardizes, and validates raw data.

### Models

### `stg_market_prices`

Responsibilities:

- Standardize timestamps
- Normalize asset tickers
- Enforce consistent schemas
- Prepare market price data for downstream analytics

Columns:

| Column          | Type   |
| --------------- | ------ |
| price_date      | DATE   |
| asset_ticker    | STRING |
| asset_price_usd | DOUBLE |

---

### `stg_user_transactions`

Responsibilities:

- Standardize transaction events
- Normalize BUY/SELL operations
- Prepare ledger entries for valuation logic

Columns:

| Column           | Type    |
| ---------------- | ------- |
| transaction_date | DATE    |
| user_id          | INTEGER |
| asset_ticker     | STRING  |
| transaction_type | STRING  |
| quantity         | DECIMAL |

---

## Gold Layer

Contains business-ready analytical datasets.

### `fct_daily_portfolio_valuation`

Provides continuous daily portfolio valuations.

Columns:

| Column                   | Type    |
| ------------------------ | ------- |
| price_date               | DATE    |
| user_id                  | INTEGER |
| asset_ticker             | STRING  |
| current_holding_quantity | DECIMAL |
| asset_price_usd          | DOUBLE  |
| current_valuation_usd    | DOUBLE  |

---

# ⚙️ Tech Stack

| Layer                  | Technology                       |
| ---------------------- | -------------------------------- |
| Data Warehouse         | Databricks Serverless SQL        |
| Catalog                | Unity Catalog                    |
| Storage Format         | Delta Lake                       |
| Transformation         | dbt Core v1.11.x                 |
| dbt Adapter            | dbt-databricks                   |
| Environment Management | uv                               |
| Development IDE        | Visual Studio Code               |
| BI Layer               | Google Looker Studio             |
| Authentication         | Databricks Personal Access Token |
| Query Engine           | Databricks Serverless Warehouse  |

---

# 📂 Project Structure

```text
crypto_portfolio_dbt/
│
├── .dbt/
│   └── profiles.yml
│
└── portfolio_transformation/
    │
    ├── dbt_project.yml
    │
    └── models/
        └── portfolio_tracker/
            ├── schema.yml
            ├── stg_market_prices.sql
            ├── stg_user_transactions.sql
            └── fct_daily_portfolio_valuation.sql
```

---

# 🧠 Core Engineering Challenge

## Problem

Transaction ledgers only contain records when users buy or sell assets.

Example:

| Date  | Transaction  |
| ----- | ------------ |
| Jan 1 | Buy 1 BTC    |
| Jan 5 | Sell 0.5 BTC |

No records exist for:

- Jan 2
- Jan 3
- Jan 4

Without additional processing, historical portfolio values cannot be calculated accurately.

---

## Solution

Implemented a dense chronological portfolio timeline by:

1. Generating a complete date spine.
2. Cross joining users, assets, and dates.
3. Calculating cumulative balances with window functions.
4. Forward-filling holdings across missing dates.
5. Joining balances with daily market prices.

---

# 🔄 Transformation Workflow

```text
Raw Transactions
       |
       v

Daily Net Quantity Changes
       |
       v

Date Spine Generation
       |
       v

User × Asset × Date Expansion
       |
       v

Window Aggregation
       |
       v

Forward-Filled Holdings
       |
       v

Daily Market Price Join
       |
       v

Portfolio Valuation Fact Table
```

---

# 🚀 Getting Started

## Prerequisites

- Python 3.11+
- Databricks Workspace
- Serverless SQL Warehouse
- Unity Catalog enabled
- dbt Core
- uv package manager

---

## Clone Repository

```bash
git clone https://github.com/yourusername/crypto-portfolio-tracker.git

cd crypto-portfolio-tracker
```

---

## Create Virtual Environment

Using uv:

```bash
uv venv

# Windows
.venv\Scripts\activate

# Linux / macOS
source .venv/bin/activate
```

---

## Install Dependencies

```bash
uv sync
```

or

```bash
pip install -r requirements.txt
```

---

## Configure Databricks Profile

Update:

```text
.dbt/profiles.yml
```

Example:

```yaml
portfolio_transformation:
  target: dev

  outputs:
    dev:
      type: databricks
      catalog: workspace
      schema: portfolio_tracker

      host: <databricks-host>

      http_path: <warehouse-http-path>

      token: <personal-access-token>
```

---

# ▶️ Running the Pipeline

## Execute Models

```bash
dbt run
```

## Execute Tests

```bash
dbt test
```

## Generate Documentation

```bash
dbt docs generate
dbt docs serve
```

---

# ✅ Current Pipeline Status

```text
PASS=3
WARN=0
ERROR=0
SKIP=0
TOTAL=3
```

Successful models:

- stg_market_prices
- stg_user_transactions
- fct_daily_portfolio_valuation

---

# 📊 Analytics Layer

The analytics layer is powered by **Google Looker Studio** using the official Databricks Partner Connector.

```
https://datastudio.google.com/reporting/c7c7e21b-5f7f-4792-9ded-602d0bffc6a0/page/agH2F
```

Features include:

- Dynamic user filtering
- Historical portfolio tracking
- Daily valuation trends
- Asset-level performance analysis
- Live query push-down to Databricks Serverless SQL

---

# 🧪 Recommended Future Enhancements

## Data Quality

- Source freshness tests
- Null checks
- Accepted values tests
- Referential integrity checks

## Advanced Modeling

- Incremental models
- Snapshot tables
- Slowly Changing Dimensions (SCD Type 2)
- Dimensional modeling

## DevOps

- GitHub Actions CI/CD
- Automated dbt testing
- Environment promotion
- Deployment automation

## Observability

- dbt artifacts monitoring
- Pipeline alerting
- Query performance monitoring

---

# 📈 Potential Business Metrics

- Portfolio ROI
- Daily PnL
- Unrealized Gains/Losses
- Sharpe Ratio
- Asset Allocation %
- Portfolio Diversification Index
- Volatility Metrics

---

# 📚 Key Concepts Demonstrated

- Medallion Architecture
- Delta Lake
- Databricks Serverless SQL
- dbt Transformations
- Analytical Window Functions
- Forward Filling Techniques
- Historical Financial Valuation
- Data Warehousing
- Modern ELT Pipelines
- Business Intelligence

---

# 👨‍💻 Author

**Sairaj Nandkishor Kasote**

Data Engineer | Analytics Engineer | Full Stack Developer

---

# 📄 License

This project is licensed under the MIT License.
