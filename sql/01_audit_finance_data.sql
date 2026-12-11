USE AdventureWorksDW2025;
GO

SET NOCOUNT ON;

-- ============================================================================
-- 1. ROW COUNTS FOR FINANCE FACT & DIMENSION TABLES
-- Checks row volume across FactFinance and the 5 dimensions used in the views
-- ============================================================================
SELECT 
    s.name + '.' + t.name AS table_name,
    p.rows AS row_count
FROM sys.tables t
INNER JOIN sys.schemas s ON t.schema_id = s.schema_id
INNER JOIN sys.partitions p ON t.object_id = p.object_id AND p.index_id IN (0, 1)
WHERE t.name IN (
    'FactFinance',
    'DimDate',
    'DimAccount',
    'DimScenario',
    'DimDepartmentGroup',
    'DimOrganization'
)
ORDER BY table_name;

-- ============================================================================
-- 2. FACTFINANCE DATA QUALITY, NULLS, AMOUNTS & DATE RANGE
-- Checks missing foreign keys/amounts, zero/negative amounts, and date bounds
-- ============================================================================
SELECT
    COUNT(*) AS total_rows,
    SUM(CASE WHEN DateKey IS NULL THEN 1 ELSE 0 END) AS null_date_key,
    SUM(CASE WHEN OrganizationKey IS NULL THEN 1 ELSE 0 END) AS null_org_key,
    SUM(CASE WHEN DepartmentGroupKey IS NULL THEN 1 ELSE 0 END) AS null_dept_key,
    SUM(CASE WHEN ScenarioKey IS NULL THEN 1 ELSE 0 END) AS null_scenario_key,
    SUM(CASE WHEN AccountKey IS NULL THEN 1 ELSE 0 END) AS null_account_key,
    SUM(CASE WHEN Amount IS NULL THEN 1 ELSE 0 END) AS null_amount,
    SUM(CASE WHEN Amount = 0 THEN 1 ELSE 0 END) AS zero_amount_rows,
    SUM(CASE WHEN Amount < 0 THEN 1 ELSE 0 END) AS negative_amount_rows,
    MIN(Date) AS min_finance_date,
    MAX(Date) AS max_finance_date
FROM dbo.FactFinance;

-- ============================================================================
-- 3. FACTFINANCE FOREIGN KEY & DIMENSION JOIN COVERAGE
-- Checks for orphaned keys or unmapped dimension values across joins
-- ============================================================================
SELECT DISTINCT sc.ScenarioName
FROM dbo.FactFinance f
LEFT JOIN dbo.DimScenario sc ON f.ScenarioKey = sc.ScenarioKey
ORDER BY sc.ScenarioName;

SELECT
    SUM(CASE WHEN d.DateKey IS NULL THEN 1 ELSE 0 END) AS unmatched_date_rows,
    SUM(CASE WHEN a.AccountKey IS NULL THEN 1 ELSE 0 END) AS unmatched_account_rows,
    SUM(CASE WHEN dg.DepartmentGroupKey IS NULL THEN 1 ELSE 0 END) AS unmatched_dept_rows,
    SUM(CASE WHEN o.OrganizationKey IS NULL THEN 1 ELSE 0 END) AS unmatched_org_rows,
    SUM(CASE WHEN sc.ScenarioKey IS NULL THEN 1 ELSE 0 END) AS unmatched_scenario_rows
FROM dbo.FactFinance f
LEFT JOIN dbo.DimDate d ON f.DateKey = d.DateKey
LEFT JOIN dbo.DimAccount a ON f.AccountKey = a.AccountKey
LEFT JOIN dbo.DimDepartmentGroup dg ON f.DepartmentGroupKey = dg.DepartmentGroupKey
LEFT JOIN dbo.DimOrganization o ON f.OrganizationKey = o.OrganizationKey
LEFT JOIN dbo.DimScenario sc ON f.ScenarioKey = sc.ScenarioKey;

-- ============================================================================
-- 4. DIMENSION PRIMARY KEY UNIQUENESS CHECKS
-- Checks for duplicate keys in each dimension so joins cannot fan out rows
-- ============================================================================
-- Check duplicate DateKey values in DimDate
SELECT DateKey, COUNT(*) AS dup_count
FROM dbo.DimDate
GROUP BY DateKey
HAVING COUNT(*) > 1;

-- Check duplicate AccountKey values in DimAccount
SELECT AccountKey, COUNT(*) AS dup_count
FROM dbo.DimAccount
GROUP BY AccountKey
HAVING COUNT(*) > 1;

-- Check duplicate DepartmentGroupKey values in DimDepartmentGroup
SELECT DepartmentGroupKey, COUNT(*) AS dup_count
FROM dbo.DimDepartmentGroup
GROUP BY DepartmentGroupKey
HAVING COUNT(*) > 1;

-- Check duplicate OrganizationKey values in DimOrganization
SELECT OrganizationKey, COUNT(*) AS dup_count
FROM dbo.DimOrganization
GROUP BY OrganizationKey
HAVING COUNT(*) > 1;

-- Check duplicate ScenarioKey values in DimScenario
SELECT ScenarioKey, COUNT(*) AS dup_count
FROM dbo.DimScenario
GROUP BY ScenarioKey
HAVING COUNT(*) > 1;

-- ============================================================================
-- 5. KEY ATTRIBUTE COMPLETENESS & NULL CHECKS IN DIMENSIONS
-- Checks for NULLs or blanks in key reporting fields used by the views
-- ============================================================================
SELECT
    SUM(CASE WHEN CalendarYear IS NULL OR MonthNumberOfYear IS NULL THEN 1 ELSE 0 END) AS missing_calendar_fields
FROM dbo.DimDate;

SELECT
    SUM(CASE WHEN AccountDescription IS NULL OR LTRIM(RTRIM(AccountDescription)) = '' THEN 1 ELSE 0 END) AS missing_account_desc,
    SUM(CASE WHEN AccountType IS NULL OR LTRIM(RTRIM(AccountType)) = '' THEN 1 ELSE 0 END) AS missing_account_type
FROM dbo.DimAccount;

SELECT
    SUM(CASE WHEN DepartmentGroupName IS NULL OR LTRIM(RTRIM(DepartmentGroupName)) = '' THEN 1 ELSE 0 END) AS missing_dept_group_name
FROM dbo.DimDepartmentGroup;

SELECT
    SUM(CASE WHEN OrganizationName IS NULL OR LTRIM(RTRIM(OrganizationName)) = '' THEN 1 ELSE 0 END) AS missing_org_name
FROM dbo.DimOrganization;

SELECT
    SUM(CASE WHEN ScenarioName IS NULL OR LTRIM(RTRIM(ScenarioName)) = '' THEN 1 ELSE 0 END) AS missing_scenario_name
FROM dbo.DimScenario;
