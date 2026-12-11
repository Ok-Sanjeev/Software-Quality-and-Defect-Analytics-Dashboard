-- 01_schema_and_load.sql
-- Schema for Software Quality & Defect Analytics (PostgreSQL / Standard SQL)

CREATE TABLE IF NOT EXISTS test_cases_master (
    test_case_id VARCHAR(20) PRIMARY KEY,
    module VARCHAR(50) NOT NULL,
    priority VARCHAR(10) NOT NULL,
    automated BOOLEAN NOT NULL
);

CREATE TABLE IF NOT EXISTS test_executions_raw (
    execution_id VARCHAR(20),
    sprint VARCHAR(20),
    test_case_id VARCHAR(20),
    module VARCHAR(50),
    environment VARCHAR(20),
    execution_date DATE,
    status VARCHAR(30),
    duration_sec NUMERIC(8, 2),
    defect_id VARCHAR(20)
);

CREATE TABLE IF NOT EXISTS defects_raw (
    defect_id VARCHAR(20),
    sprint_found VARCHAR(20),
    module VARCHAR(50),
    severity VARCHAR(30),
    resolution_status VARCHAR(30),
    reported_date DATE,
    resolved_date DATE,
    resolution_hours NUMERIC(8, 2),
    escaped_to_uat BOOLEAN
);
