# 01_exploratory_analysis.R
# Exploratory Data Analysis (EDA) on software testing executions and defect datasets.

dir.create("outputs/plots", recursive = TRUE, showWarnings = FALSE)

executions <- read.csv("data/processed/test_executions_clean.csv", stringsAsFactors = FALSE)
defects <- read.csv("data/processed/defects_clean.csv", stringsAsFactors = FALSE)
cases <- read.csv("data/processed/test_cases_master.csv", stringsAsFactors = FALSE)

cat("=== DATASET OVERVIEW ===\n")
cat("Total Test Cases:", nrow(cases), "\n")
cat("Automation Coverage (%):", round(100 * mean(cases$automated), 2), "%\n")
cat("Total Executions:", nrow(executions), "\n")
cat("Overall Pass Rate (%):", round(100 * mean(executions$status == "Pass"), 2), "%\n")
cat("Total Defects Logged:", nrow(defects), "\n")
cat("Mean Time to Resolve (MTTR hrs):", round(mean(defects$resolution_hours, na.rm = TRUE), 2), "\n\n")

# Module-level summary
modules <- sort(unique(executions$module))
module_summary <- do.call(rbind, lapply(modules, function(m) {
  ex <- executions[executions$module == m, ]
  df <- defects[defects$module == m, ]
  tc <- cases[cases$module == m, ]
  data.frame(
    module = m,
    test_cases = nrow(tc),
    automation_pct = round(100 * mean(tc$automated), 1),
    executions = nrow(ex),
    pass_rate_pct = round(100 * mean(ex$status == "Pass"), 2),
    fail_count = sum(ex$status == "Fail"),
    defect_count = nrow(df),
    critical_high_count = sum(df$severity %in% c("Critical", "High")),
    open_defects = sum(df$resolution_status %in% c("Open", "In Progress", "Reopened")),
    avg_mttr_hours = round(mean(df$resolution_hours, na.rm = TRUE), 2),
    stringsAsFactors = FALSE
  )
}))

write.csv(module_summary, "outputs/module_risk_scores.csv", row.names = FALSE)
print(module_summary)

# Plot 1: Defect Distribution by Severity
sev_order <- c("Critical", "High", "Medium", "Low")
sev_counts <- table(factor(defects$severity, levels = sev_order))
png("outputs/plots/01_defect_severity_distribution.png", width = 800, height = 500)
barplot(
  sev_counts,
  col = c("#dc2626", "#f97316", "#eab308", "#22c55e"),
  main = "Defect Distribution by Severity",
  xlab = "Severity Level",
  ylab = "Number of Defects",
  ylim = c(0, max(sev_counts) * 1.2)
)
grid(nx = NA, ny = NULL)
dev.off()

# Plot 2: Defect Resolution Status Breakdown
res_counts <- sort(table(defects$resolution_status), decreasing = TRUE)
png("outputs/plots/02_defect_resolution_status.png", width = 850, height = 500)
barplot(
  res_counts,
  col = "#2563eb",
  main = "Defects by Resolution Status",
  xlab = "Resolution Status",
  ylab = "Defect Count",
  ylim = c(0, max(res_counts) * 1.2)
)
grid(nx = NA, ny = NULL)
dev.off()

cat("EDA completed and plots saved to outputs/plots/.\n")
