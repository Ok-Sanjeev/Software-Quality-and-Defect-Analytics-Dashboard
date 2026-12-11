-- 02_data_cleansing_reconciliation.sql
-- Data preparation, deduplication, standardization, and reconciliation checks

-- 1. Deduplicate and normalize test_executions_raw into cleansed table
CREATE TABLE IF NOT EXISTS test_executions_clean AS
SELECT DISTINCT
    TRIM(execution_id) AS execution_id,
    TRIM(sprint) AS sprint,
    TRIM(test_case_id) AS test_case_id,
    TRIM(module) AS module,
    TRIM(environment) AS environment,
    execution_date,
    INITCAP(TRIM(status)) AS status,
    duration_sec,
    NULLIF(TRIM(defect_id), '') AS defect_id
FROM test_executions_raw
WHERE execution_id IS NOT NULL;

-- 2. Normalize defects_raw into cleansed table
CREATE TABLE IF NOT EXISTS defects_clean AS
SELECT DISTINCT
    TRIM(defect_id) AS defect_id,
    TRIM(sprint_found) AS sprint_found,
    TRIM(module) AS module,
    INITCAP(TRIM(severity)) AS severity,
    INITCAP(TRIM(resolution_status)) AS resolution_status,
    reported_date,
    resolved_date,
    resolution_hours,
    escaped_to_uat
FROM defects_raw
WHERE defect_id IS NOT NULL;

-- 3. Reconciliation Check A: Failed test executions missing a linked defect_id
SELECT execution_id, sprint, test_case_id, module, execution_date
FROM test_executions_clean
WHERE status = 'Fail' AND defect_id IS NULL;

-- 4. Reconciliation Check B: Executions referencing a defect_id not present in defects_clean
SELECT e.execution_id, e.defect_id
FROM test_executions_clean e
LEFT JOIN defects_clean d ON e.defect_id = d.defect_id
WHERE e.defect_id IS NOT NULL AND d.defect_id IS NULL;

-- 5. Validation Check C: Duplicate execution IDs in raw data
SELECT execution_id, COUNT(*) AS occurrence_count
FROM test_executions_raw
GROUP BY execution_id
HAVING COUNT(*) > 1;
