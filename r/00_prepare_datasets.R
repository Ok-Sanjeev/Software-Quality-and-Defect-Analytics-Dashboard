# 00_prepare_datasets.R
# Generates realistic raw software testing & defect datasets (including intentional
# data-quality anomalies for cleansing/reconciliation) and produces cleansed CSVs.

set.seed(42)

dir.create("data/raw", recursive = TRUE, showWarnings = FALSE)
dir.create("data/processed", recursive = TRUE, showWarnings = FALSE)

modules <- c("Authentication", "Catalog", "Cart", "Checkout", "Payments", "API_Gateway")
sprints <- paste("Sprint", 1:6)
envs <- c("QA", "Staging", "UAT")

# 1. Master Test Cases (120 test cases across 6 modules)
n_cases <- 120
test_cases <- data.frame(
  test_case_id = sprintf("TC-%03d", 1:n_cases),
  module = rep(modules, each = 20),
  priority = sample(c("P1", "P2", "P3"), n_cases, replace = TRUE, prob = c(0.35, 0.45, 0.20)),
  automated = sample(c(TRUE, FALSE), n_cases, replace = TRUE, prob = c(0.72, 0.28)),
  stringsAsFactors = FALSE
)
write.csv(test_cases, "data/raw/test_cases_master.csv", row.names = FALSE)
write.csv(test_cases, "data/processed/test_cases_master.csv", row.names = FALSE)

# 2. Test Executions across 6 Sprints (720 executions)
n_exec <- 720
sprint_vec <- rep(sprints, each = 120)
tc_idx <- rep(1:n_cases, times = 6)

# Quality improves over sprints (Fail rate drops from ~22% in Sprint 1 to ~6% in Sprint 6)
statuses <- character(n_exec)
for (i in seq_len(n_exec)) {
  s_num <- ((i - 1) %/% 120) + 1
  p_fail <- max(0.05, 0.24 - 0.035 * (s_num - 1))
  p_block <- 0.04
  p_skip <- 0.03
  p_pass <- 1 - p_fail - p_block - p_skip
  statuses[i] <- sample(c("Pass", "Fail", "Blocked", "Skipped"), 1, prob = c(p_pass, p_fail, p_block, p_skip))
}

exec_dates <- as.Date("2026-01-05") + ((seq_len(n_exec) - 1) %/% 120) * 14 + sample(0:11, n_exec, replace = TRUE)

executions_clean <- data.frame(
  execution_id = sprintf("EX-%04d", seq_len(n_exec)),
  sprint = sprint_vec,
  test_case_id = test_cases$test_case_id[tc_idx],
  module = test_cases$module[tc_idx],
  environment = sample(envs, n_exec, replace = TRUE, prob = c(0.60, 0.25, 0.15)),
  execution_date = as.character(exec_dates),
  status = statuses,
  duration_sec = round(runif(n_exec, 4, 85), 1),
  defect_id = "",
  stringsAsFactors = FALSE
)

# 3. Generate Defects for Failed Executions + Additional Exploratory Defects
fail_indices <- which(executions_clean$status == "Fail")
n_defects <- length(fail_indices) + 18
defect_ids <- sprintf("DEF-%03d", seq_len(n_defects))

# Link failed executions to defects (leave 2 unlinked in raw to test reconciliation)
executions_clean$defect_id[fail_indices] <- defect_ids[seq_along(fail_indices)]

def_sprint <- c(executions_clean$sprint[fail_indices], sample(sprints, 18, replace = TRUE))
def_module <- c(executions_clean$module[fail_indices], sample(modules, 18, replace = TRUE))
def_rep_date <- as.Date(c(executions_clean$execution_date[fail_indices], as.character(as.Date("2026-01-08") + sample(0:75, 18, replace = TRUE))))

severities <- sample(c("Critical", "High", "Medium", "Low"), n_defects, replace = TRUE, prob = c(0.12, 0.28, 0.42, 0.18))
res_statuses <- sample(
  c("Closed", "Resolved", "In Progress", "Open", "Reopened", "Deferred"),
  n_defects,
  replace = TRUE,
  prob = c(0.48, 0.20, 0.12, 0.10, 0.05, 0.05)
)

res_hours <- ifelse(
  res_statuses %in% c("Closed", "Resolved"),
  round(ifelse(severities == "Critical", runif(n_defects, 2, 16),
               ifelse(severities == "High", runif(n_defects, 6, 36),
                      runif(n_defects, 12, 72))), 1),
  NA
)
res_date <- ifelse(
  is.na(res_hours),
  "",
  as.character(def_rep_date + ceiling(res_hours / 24))
)

defects_clean <- data.frame(
  defect_id = defect_ids,
  sprint_found = def_sprint,
  module = def_module,
  severity = severities,
  resolution_status = res_statuses,
  reported_date = as.character(def_rep_date),
  resolved_date = res_date,
  resolution_hours = res_hours,
  escaped_to_uat = sample(c(TRUE, FALSE), n_defects, replace = TRUE, prob = c(0.14, 0.86)),
  stringsAsFactors = FALSE
)

# Introduce realistic raw data anomalies (whitespace, casing, duplicates) in data/raw/
executions_raw <- executions_clean
executions_raw$status[c(5, 19)] <- c(" pass ", "FAIL")
executions_raw$defect_id[fail_indices[1:2]] <- ""  # Unlinked failures for reconciliation check
executions_raw <- rbind(executions_raw, executions_raw[1:5, ])  # 5 duplicate rows

defects_raw <- defects_clean
defects_raw$severity[c(3, 14)] <- c("critical ", "HIGH")
defects_raw$resolution_status[c(7, 22)] <- c("closed", " in progress ")

write.csv(executions_raw, "data/raw/test_executions_raw.csv", row.names = FALSE)
write.csv(defects_raw, "data/raw/defects_raw.csv", row.names = FALSE)

write.csv(executions_clean, "data/processed/test_executions_clean.csv", row.names = FALSE)
write.csv(defects_clean, "data/processed/defects_clean.csv", row.names = FALSE)

# 4. Sprint Quality KPIs summary
sprint_kpis <- do.call(rbind, lapply(sprints, function(s) {
  sub <- executions_clean[executions_clean$sprint == s, ]
  defs <- defects_clean[defects_clean$sprint_found == s, ]
  data.frame(
    sprint = s,
    total_executed = nrow(sub),
    passed = sum(sub$status == "Pass"),
    failed = sum(sub$status == "Fail"),
    blocked = sum(sub$status == "Blocked"),
    skipped = sum(sub$status == "Skipped"),
    pass_rate_pct = round(100 * sum(sub$status == "Pass") / nrow(sub), 2),
    defects_logged = nrow(defs),
    critical_high_defects = sum(defs$severity %in% c("Critical", "High")),
    avg_mttr_hours = round(mean(defs$resolution_hours, na.rm = TRUE), 2),
    stringsAsFactors = FALSE
  )
}))
write.csv(sprint_kpis, "data/processed/sprint_quality_kpis.csv", row.names = FALSE)
cat("Datasets generated successfully.\n")
