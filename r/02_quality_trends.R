# 02_quality_trends.R
# Identifies sprint-over-sprint quality trends, pass rate progression, and MTTR by severity.

dir.create("outputs/plots", recursive = TRUE, showWarnings = FALSE)

sprint_kpis <- read.csv("data/processed/sprint_quality_kpis.csv", stringsAsFactors = FALSE)
defects <- read.csv("data/processed/defects_clean.csv", stringsAsFactors = FALSE)

# Linear trend of Pass Rate across Sprints
sprint_kpis$sprint_num <- seq_len(nrow(sprint_kpis))
trend_model <- lm(pass_rate_pct ~ sprint_num, data = sprint_kpis)
cat("=== QUALITY TREND ANALYSIS ===\n")
cat("Pass Rate Trend Slope (pct points per sprint):", round(coef(trend_model)[2], 2), "\n")
cat("R-squared:", round(summary(trend_model)$r.squared, 3), "\n")

# Plot 3: Pass Rate & Defect Trend across Sprints
png("outputs/plots/03_sprint_quality_trend.png", width = 900, height = 520)
par(mar = c(5, 4, 4, 4) + 0.1)
plot(
  sprint_kpis$sprint_num,
  sprint_kpis$pass_rate_pct,
  type = "b",
  pch = 19,
  lwd = 2,
  col = "#16a34a",
  xaxt = "n",
  ylim = c(65, 100),
  xlab = "Sprint",
  ylab = "Pass Rate (%)",
  main = "Sprint-over-Sprint Pass Rate & Defect Count Trend"
)
axis(1, at = sprint_kpis$sprint_num, labels = sprint_kpis$sprint)
abline(trend_model, col = "#15803d", lty = 2)
par(new = TRUE)
plot(
  sprint_kpis$sprint_num,
  sprint_kpis$defects_logged,
  type = "b",
  pch = 17,
  lwd = 2,
  col = "#dc2626",
  axes = FALSE,
  xlab = "",
  ylab = "",
  ylim = c(0, max(sprint_kpis$defects_logged) * 1.3)
)
axis(4)
mtext("Defects Logged", side = 4, line = 3)
legend("bottomleft", legend = c("Pass Rate (%)", "Defects Logged"), col = c("#16a34a", "#dc2626"), pch = c(19, 17), lty = 1, bty = "n")
dev.off()

# Plot 4: MTTR Boxplot by Severity
resolved <- defects[!is.na(defects$resolution_hours), ]
resolved$severity <- factor(resolved$severity, levels = c("Critical", "High", "Medium", "Low"))
png("outputs/plots/04_mttr_by_severity.png", width = 850, height = 500)
boxplot(
  resolution_hours ~ severity,
  data = resolved,
  col = c("#fca5a5", "#fdba74", "#fde047", "#86efac"),
  main = "Mean Time to Resolve (MTTR) Distribution by Severity",
  xlab = "Severity",
  ylab = "Resolution Time (Hours)"
)
grid(nx = NA, ny = NULL)
dev.off()

write.csv(sprint_kpis, "outputs/summary_stats.csv", row.names = FALSE)
cat("Quality trend analysis completed.\n")
