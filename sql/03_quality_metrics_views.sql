-- 03_quality_metrics_views.sql
-- Analytical views for Tableau & Power BI dashboards

CREATE OR REPLACE VIEW vw_sprint_quality_kpis AS
SELECT
    e.sprint,
    COUNT(*) AS total_executed,
    SUM(CASE WHEN e.status = 'Pass' THEN 1 ELSE 0 END) AS passed,
    SUM(CASE WHEN e.status = 'Fail' THEN 1 ELSE 0 END) AS failed,
    SUM(CASE WHEN e.status = 'Blocked' THEN 1 ELSE 0 END) AS blocked,
    SUM(CASE WHEN e.status = 'Skipped' THEN 1 ELSE 0 END) AS skipped,
    ROUND(100.0 * SUM(CASE WHEN e.status = 'Pass' THEN 1 ELSE 0 END) / COUNT(*), 2) AS pass_rate_pct
FROM test_executions_clean e
GROUP BY e.sprint
ORDER BY e.sprint;

CREATE OR REPLACE VIEW vw_module_defect_summary AS
SELECT
    d.module,
    COUNT(*) AS total_defects,
    SUM(CASE WHEN d.severity = 'Critical' THEN 1 ELSE 0 END) AS critical_defects,
    SUM(CASE WHEN d.severity = 'High' THEN 1 ELSE 0 END) AS high_defects,
    SUM(CASE WHEN d.resolution_status IN ('Open', 'In Progress', 'Reopened') THEN 1 ELSE 0 END) AS open_defects,
    ROUND(AVG(d.resolution_hours), 2) AS avg_mttr_hours,
    SUM(CASE WHEN d.escaped_to_uat THEN 1 ELSE 0 END) AS uat_escaped_defects
FROM defects_clean d
GROUP BY d.module
ORDER BY total_defects DESC;
