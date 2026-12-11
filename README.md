# Software Quality and Defect Analytics Dashboard

End-to-end QA analytics and reporting solution built with **Excel**, **SQL**, **R**, **Tableau**, and **Power BI** to track test execution results, pass/fail rates, defect severity, resolution status, and sprint quality trends.

## Key Results (Generated from `r/01_exploratory_analysis.R` & `r/02_quality_trends.R`)
- **Test Cases:** 120 test cases across 6 modules (`68.33%` automation coverage)
- **Test Executions:** 720 executions across 6 sprints (`79.72%` overall pass rate, improving at `+2.19` percentage points per sprint, $R^2 = 0.894$)
- **Defects Analyzed:** 114 defects across severity levels (`Critical`, `High`, `Medium`, `Low`) and resolution statuses (`Open`, `In Progress`, `Reopened`, `Resolved`, `Closed`, `Deferred`)
- **Mean Time to Resolve (MTTR):** `34.48 hours`

## Repository Structure
```text
├── data/
│   ├── DATA_DICTIONARY.md
│   ├── raw/                        # Raw test execution & defect CSVs (with anomalies for cleansing)
│   └── processed/                  # Cleansed CSVs & sprint KPIs
├── sql/
│   ├── 01_schema_and_load.sql
│   ├── 02_data_cleansing_reconciliation.sql
│   └── 03_quality_metrics_views.sql
├── excel/
│   ├── build_workbook.ps1
│   └── Software_Quality_Analytics.xlsx   # Multi-sheet workbook with COUNTIFS/AVERAGEIFS/IF formulas
├── r/
│   ├── 00_prepare_datasets.R
│   ├── 01_exploratory_analysis.R
│   └── 02_quality_trends.R
├── outputs/
│   ├── module_risk_scores.csv
│   ├── summary_stats.csv
│   └── plots/                      # Generated PNG charts
├── tableau/
│   └── Software_Quality_Defect_Dashboard.twb
└── powerbi/
    ├── DAX_Measures.dax
    ├── PowerQuery_M_Transformations.pq
    ├── README_PowerBI.md
    └── Software_Quality_Dashboard.pbip
```

## Reproducing the R & Excel Pipeline
```powershell
Rscript r/00_prepare_datasets.R
Rscript r/01_exploratory_analysis.R
Rscript r/02_quality_trends.R
powershell -ExecutionPolicy Bypass -File excel/build_workbook.ps1
```
