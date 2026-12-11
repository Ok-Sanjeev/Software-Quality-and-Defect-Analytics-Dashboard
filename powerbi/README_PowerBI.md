# Power BI Dashboard Guide

1. Open Power BI Desktop and load `data/processed/test_executions_clean.csv`, `data/processed/defects_clean.csv`, and `data/processed/test_cases_master.csv` (or apply `PowerQuery_M_Transformations.pq` directly to `data/raw/`).
2. Import the DAX measures from `DAX_Measures.dax`.
3. Recommended Report Pages:
   - **Executive Quality Overview:** KPI cards (`Pass Rate %`, `Automation Coverage %`, `Total Defects`, `Open Critical & High Defects`, `Mean Time to Resolve (MTTR Hrs)`), Sprint Pass Rate line chart.
   - **Defect Analytics:** Defect distribution by Severity & Module, Resolution Status funnel, UAT Escape Rate % by Sprint.
   - **Test Coverage & Execution Progress:** Module-level test case automation %, environment breakdown (`QA`, `Staging`, `UAT`).
