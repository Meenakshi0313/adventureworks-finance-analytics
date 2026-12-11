USE AdventureWorksDW2025;
GO

-- ============================================================================
-- 0. SCHEMA SETUP
-- Creates the gold_finance reporting schema if it does not already exist
-- ============================================================================
IF NOT EXISTS (SELECT 1 FROM sys.schemas WHERE name = 'gold_finance')
    EXEC('CREATE SCHEMA gold_finance');
GO

-- ============================================================================
-- 1. DIMENSION VIEWS
-- Standardized, analytics-ready dimension views for financial reporting
-- ============================================================================

-- 1.1 Create Date Dimension View (calendar and fiscal time attributes)
CREATE OR ALTER VIEW gold_finance.dim_date AS
SELECT
    DateKey,
    FullDateAlternateKey AS full_date,
    CalendarYear AS year,
    CalendarQuarter AS quarter,
    CalendarSemester AS semester,
    MonthNumberOfYear AS month_number,
    EnglishMonthName AS month_name,
    LEFT(EnglishMonthName, 3) AS month_short,
    WeekNumberOfYear AS week_of_year,
    DayNumberOfMonth AS day_of_month,
    DayNumberOfWeek AS day_of_week_number,
    EnglishDayNameOfWeek AS day_name,
    FiscalYear AS fiscal_year,
    FiscalQuarter AS fiscal_quarter,
    FiscalSemester AS fiscal_semester
FROM dbo.DimDate;
GO

-- 1.2 Create Account Dimension View (chart of accounts hierarchy and metadata)
CREATE OR ALTER VIEW gold_finance.dim_accounts AS
SELECT
    AccountKey,
    ParentAccountKey,
    AccountCodeAlternateKey AS account_code,
    ParentAccountCodeAlternateKey AS parent_account_code,
    AccountDescription AS account_description,
    AccountType AS account_type,
    Operator AS operator,
    ValueType AS value_type
FROM dbo.DimAccount;
GO

-- 1.3 Create Department Group Dimension View (departmental rollup structure)
CREATE OR ALTER VIEW gold_finance.dim_departments AS
SELECT
    DepartmentGroupKey,
    ParentDepartmentGroupKey,
    DepartmentGroupName AS department_group_name
FROM dbo.DimDepartmentGroup;
GO

-- 1.4 Create Organization Dimension View (business entities, hierarchy, and ownership)
CREATE OR ALTER VIEW gold_finance.dim_organizations AS
SELECT
    OrganizationKey,
    ParentOrganizationKey,
    PercentageOfOwnership AS ownership_pct,
    OrganizationName AS organization_name,
    CurrencyKey
FROM dbo.DimOrganization;
GO

-- 1.5 Create Scenario Dimension View (Actual, Budget, and Forecast scenarios)
CREATE OR ALTER VIEW gold_finance.dim_scenarios AS
SELECT
    ScenarioKey,
    ScenarioName AS scenario_name
FROM dbo.DimScenario;
GO

-- ============================================================================
-- 2. FACT VIEW
-- Clean financial transaction fact view with standardized date and currency types
-- ============================================================================

-- 2.1 Create Finance Fact View (measures and foreign keys for BI modeling)
CREATE OR ALTER VIEW gold_finance.fact_finance AS
SELECT
    FinanceKey,
    DateKey,
    OrganizationKey,
    DepartmentGroupKey,
    ScenarioKey,
    AccountKey,
    CAST(Date AS date) AS finance_date,
    CAST(Amount AS decimal(18, 2)) AS amount
FROM dbo.FactFinance;
GO
