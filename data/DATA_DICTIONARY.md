# Data Dictionary

## 1. `test_cases_master.csv`
| Column | Type | Description |
|---|---|---|
| `test_case_id` | String | Unique test case identifier (`TC-001` .. `TC-120`) |
| `module` | String | Application module (`Authentication`, `Catalog`, `Cart`, `Checkout`, `Payments`, `API_Gateway`) |
| `priority` | String | Business priority (`P1`, `P2`, `P3`) |
| `automated` | Boolean | Whether the test case is automated (`TRUE` / `FALSE`) |

## 2. `test_executions_clean.csv`
| Column | Type | Description |
|---|---|---|
| `execution_id` | String | Unique execution run ID (`EX-0001` .. `EX-0720`) |
| `sprint` | String | Sprint identifier (`Sprint 1` .. `Sprint 6`) |
| `test_case_id` | String | Foreign key to `test_cases_master` |
| `module` | String | Application module |
| `environment` | String | Execution environment (`QA`, `Staging`, `UAT`) |
| `execution_date` | Date | Date of test execution (`YYYY-MM-DD`) |
| `status` | String | Normalized status (`Pass`, `Fail`, `Blocked`, `Skipped`) |
| `duration_sec` | Numeric | Execution duration in seconds |
| `defect_id` | String | Linked defect ID if `status == 'Fail'` (empty otherwise) |

## 3. `defects_clean.csv`
| Column | Type | Description |
|---|---|---|
| `defect_id` | String | Unique defect ID (`DEF-001` ..) |
| `sprint_found` | String | Sprint in which the defect was discovered |
| `module` | String | Affected application module |
| `severity` | String | Normalized severity (`Critical`, `High`, `Medium`, `Low`) |
| `resolution_status` | String | Current status (`Closed`, `Resolved`, `In Progress`, `Open`, `Reopened`, `Deferred`) |
| `reported_date` | Date | Date defect was logged |
| `resolved_date` | Date | Date defect was resolved (blank if still open) |
| `resolution_hours` | Numeric | Mean Time to Resolve (MTTR) in hours |
| `escaped_to_uat` | Boolean | Whether defect escaped QA into UAT/Staging |
