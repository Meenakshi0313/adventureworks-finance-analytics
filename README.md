# AdventureWorks Financial & Scenario Analytics (Tableau)

An interactive two-page executive and financial variance dashboard built in **Tableau Public** analyzing actual vs. budget performance, scenario trends, departmental spend concentration, organizational ownership rollups, and account-level budget variances across AdventureWorks' general ledger (`FactFinance`).

🔗 **[View Live Interactive Dashboard on Tableau Public](https://public.tableau.com/app/profile/meenakshi.singh1303/viz/AdventureWorks_Finance_Analytics/ExecutiveFinancialScenarioOverview)**

---

## Dashboard Previews

<details>
<summary><strong>Page 1: Executive Financial & Scenario Overview (Click to expand)</strong></summary>
<br>
<img src="images/executive-financial-scenario-overview.png" alt="Executive Financial & Scenario Overview Dashboard" width="100%">
</details>

<details>
<summary><strong>Page 2: Account & Organizational Variance Analysis (Click to expand)</strong></summary>
<br>
<img src="images/account-organizational-variance-analysis.png" alt="Account & Organizational Variance Analysis Dashboard" width="100%">
</details>

---

## Business Objectives & Key Questions Answered

* **Scenario & Budget Comparison:** How do total Actuals (`$1,316.23M`) compare against Budget (`$42.41M`), and what is the overall dollar (`$1,273.82M`) and percentage (`3003.45%`) variance across reporting periods?
* **Time-Series Trajectory:** How have monthly Actual and Budget amounts evolved across fiscal periods (`Nov '10` – `Nov '13`), and where do major seasonal spikes occur?
* **Departmental Concentration:** Which department groups drive the highest share of financial activity, and how do their Actual, Budget, and Variance figures compare?
* **Organizational Rollup:** How is financial volume distributed across regional divisions and international subsidiaries (`Canadian Division`, `Southeast Division`, `Southwest Division`, `France`, `Australia`, `Germany`, etc.)?
* **Account-Level Variance Drivers:** Which account types (`Assets`, `Liabilities`, `Revenue`, `Expenditures`, `Balances`, `Flow`) and individual GL accounts (`Additional Paid In Capital`, `Trade Receivables`, `Current Retained Earnings`, `Cash`) account for the largest budget variances?

---

## Dashboard Architecture & Key Visuals

### Page 1: Executive Financial & Scenario Overview
* **KPI Summary Header:** Total Financial Amount (`$1,358.64M`), Actual Amount (`$1,316.23M`), Budget Amount (`$42.41M`), Budget Variance (`$1,273.82M`), and Budget Variance (`3003.45%`).
* **Financial Amount Over Time by Scenario:** Multi-series monthly line chart comparing Actual vs. Budget trends with period-level amount and share-of-total tooltips.
* **Total Amount by Scenario:** Donut chart breaking down the overall split between Actual (`96.88%`) and Budget (`3.12%`).
* **Financial Amount by Department Group:** Ranked horizontal bar chart highlighting departmental concentration led by `Sales and Marketing` (`$990.99M`, `72.94%` share).
* **Financial Amount by Organization:** Ranked horizontal bar chart across all 9 active organizations with ownership percentage context in tooltips.

### Page 2: Account & Organizational Variance Analysis
* **KPI Summary Header:** Active Accounts (`71`), Top Account Variance (`$182.65M`), Active Organizations (`9`), Top Dept. Amount (`$990.99M`), and Avg. Variance / Account (`$18.20M`).
* **Budget Variance ($) by Account Type:** Ranked horizontal bar chart comparing dollar variance across the 6 account categories (`Liabilities` and `Assets` at `$553.51M` each, followed by `Revenue` at `$83.41M` and `Expenditures` at `$71.03M`).
* **Department Financial Detail:** Crosstab summary displaying `Actual Amount`, `Budget Amount`, `Variance ($)`, and `Share of Total` across all 7 department groups.
* **Actual vs. Budget by Organization:** Bullet/overlaid comparison bar chart contrasting Actual vs. Budget performance across all 9 organizations.
* **Top Accounts by Budget Variance ($):** Top 15 general ledger accounts ranked by budget variance, led by `Additional Paid In Capital` (`$182.65M`), `Trade Receivables` (`$161.46M`), `Current Retained Earnings` (`$147.96M`), and `Cash` (`$146.69M`).

### Interactive Controls & UX
* **Collapsible Filter Drawer:** Slide-out vertical filter container accessible from the header toggle (`Year`, `Account Type`, `Department Group`, `Organization Name`), synchronized across both pages and configured as **Context Filters** so `FIXED` LOD calculations (`Amount % of Total`, `Top Dept. Amount`, `Top Account Variance ($)`) recalculate dynamically.
* **Seamless Page Navigation:** Custom top-right navigation buttons switching between **Financial Overview** and **Variance Analysis**.

---

## Key Analytical Insights

* **Heavy Actual-to-Budget Skew:** Across the full dataset (`$1,358.64M` total volume), Actuals represent `96.88%` (`$1,316.23M`) while Budget entries represent `3.12%` (`$42.41M`), driven by sparse budget coverage across balance-sheet accounts.
* **Departmental Concentration:** `Sales and Marketing` accounts for `72.94%` (`$990.99M`) of total financial volume, followed by `Research and Development` (`16.29%`, `$221.31M`) and `Inventory Management` (`6.22%`, `$84.54M`).
* **North American Division Dominance:** North American divisions (`Canadian`, `Southeast`, `Southwest`, `Central`, `Northwest`, and `Northeast`) generate the majority of organizational volume, led by `Canadian Division` (`$292.17M` Actual vs. `$10.68M` Budget; `75.00%` ownership).
* **Balance-Sheet Drivers of Variance:** `Assets` and `Liabilities` each contribute `$553.51M` in budget variance, with `Additional Paid In Capital` (`$182.65M`), `Trade Receivables` (`$161.46M`), and `Current Retained Earnings` (`$147.96M`) ranking as the top individual variance accounts.

---

## Data Modeling & SQL Pipeline (`AdventureWorksDW2025`)

Before building the Tableau data model, the raw warehouse tables were audited and transformed into a dedicated `gold_finance` star-schema view layer in SQL Server:

1. **Pre-View Data Audit (`sql/01_audit_finance_data.sql`):**
   * Verified row counts across `FactFinance` and the 5 supporting dimensions (`DimDate`, `DimAccount`, `DimScenario`, `DimDepartmentGroup`, `DimOrganization`).
   * Validated foreign-key integrity (zero orphaned keys across date, account, department, organization, and scenario joins) and checked primary-key uniqueness across all dimensions to prevent join fan-out.
   * Audited date boundaries (`2010`–`2013`), null/zero/negative amount distributions, and completeness of reporting attributes.
2. **Gold View Layer (`sql/02_create_gold_finance_views.sql`):**
   * `gold_finance.fact_finance`: Standardized `finance_date` (`DATE`) and `amount` (`DECIMAL(18, 2)`) alongside all foreign keys.
   * `gold_finance.dim_date`, `gold_finance.dim_accounts`, `gold_finance.dim_departments`, `gold_finance.dim_organizations`, `gold_finance.dim_scenarios`: Cleaned snake_case dimension views exposing calendar/fiscal attributes, chart-of-accounts metadata, departmental hierarchy, organizational ownership percentages, and scenario labels.

---

## Repository Structure

```text
├── data/                                        # SQL Server backup source
│   └── AdventureWorksDW2025.bak
├── images/                                      # High-resolution dashboard screenshots
│   ├── executive-financial-scenario-overview.png
│   └── account-organizational-variance-analysis.png
├── sql/                                         # Audit and Gold-layer T-SQL scripts
│   ├── 01_audit_finance_data.sql
│   └── 02_create_gold_finance_views.sql
├── tableau/                                     # Packaged Tableau workbook
│   └── adventureworks-finance-analytics.twbx
├── LICENSE                                      # MIT License
└── README.md                                    # Project documentation and overview
```
