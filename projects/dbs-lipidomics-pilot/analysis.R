# Run from this folder with Rscript --vanilla analysis.R
# Download the two input tables listed in data/README.md before running.

read_table <- function(path) {
  read.delim(
    path, check.names = FALSE, quote = "", comment.char = "",
    colClasses = "character", na.strings = c("", "NA")
  )
}

metadata <- read_table("data/s_MTBLS10722.txt")
signals <- read_table(
  "data/m_MTBLS10722_LC-MS_positive_reverse-phase_metabolite_profiling_v2_maf.tsv"
)

# Keep the sample fields needed for matching and quality control.
samples <- data.frame(
  id = metadata[["Sample Name"]],
  cohort = metadata[["Factor Value[Cohort]"]],
  type = metadata[["Characteristics[Sample type]"]],
  device = metadata[["Factor Value[Blood microsampling device]"]],
  hematocrit = metadata[["Factor Value[Hematocrit]"]],
  injection = metadata[["Factor Value[Injection order]"]]
)
samples <- subset(samples, cohort == "Cohort_study")
stopifnot(!anyDuplicated(samples$id), all(samples$id %in% names(signals)))

donor_table <- function(device_name, suffix) {
  rows <- subset(samples, type == "experimental sample" & device == device_name)
  stopifnot(all(grepl(paste0("^D[0-9]+", suffix, "$"), rows$id)))
  donors <- sub(paste0(suffix, "$"), "", rows$id)
  stopifnot(!anyDuplicated(donors))
  data.frame(
    donor = donors, id = rows$id,
    hct = as.numeric(sub(",", ".", rows$hematocrit, fixed = TRUE))
  )
}

# Match the three sample types by donor rather than by row position.
plasma <- donor_table("Plasma", "P")
dbs <- donor_table("W-DBS", "W")
qdbs <- donor_table("C-qDBS", "C")
stopifnot(setequal(plasma$donor, dbs$donor), setequal(plasma$donor, qdbs$donor))
dbs <- dbs[match(plasma$donor, dbs$donor), ]
qdbs <- qdbs[match(plasma$donor, qdbs$donor), ]
stopifnot(nrow(plasma) == 10L, all(is.finite(plasma$hct)),
          identical(plasma$hct, dbs$hct), identical(plasma$hct, qdbs$hct))

pairs <- data.frame(
  donor = plasma$donor, hematocrit = plasma$hct,
  dbs = dbs$id, qdbs = qdbs$id, plasma = plasma$id
)
qc <- subset(samples, type == "pooled quality control sample")
blanks <- subset(samples, type == "solvent blank")
stopifnot(nrow(qc) == 8L, nrow(blanks) == 4L)

# The two labels are illustrative examples chosen after inspection.
features <- c("TG 16:0_18:1_18:1", "SM 34:1;O2")
standards <- c("TAG (15:0/18:1(d7)/15:0)", "SM (d18:1/18:1(d9))")

get_signal <- function(label, ids) {
  row <- which(signals[["metabolite_identification"]] == label)
  stopifnot(length(row) == 1L)
  as.numeric(unlist(signals[row, ids, drop = FALSE], use.names = FALSE))
}

compare_samples <- function(dried, plasma_signal, feature, device, processing) {
  stopifnot(all(is.finite(c(dried, plasma_signal))), all(c(dried, plasma_signal) > 0))
  log_dbs <- log2(dried)
  log_plasma <- log2(plasma_signal)
  gap <- log_plasma - log_dbs
  # Estimate each donor's adjustment without using their plasma value.
  offset <- vapply(seq_along(gap), function(i) median(gap[-i]), numeric(1))
  held_out <- gap - offset

  # A reversal has opposite signs for the two within-pair differences.
  index <- combn(seq_along(gap), 2)
  plasma_difference <- log_plasma[index[1, ]] - log_plasma[index[2, ]]
  dbs_difference <- log_dbs[index[1, ]] - log_dbs[index[2, ]]
  order <- sign(plasma_difference) * sign(dbs_difference)
  separated <- abs(plasma_difference) >= log2(1.20) & order != 0

  list(
    donors = data.frame(
      feature, device, processing, donor = pairs$donor,
      dbs_signal = dried, plasma_signal, multiplier = 2 ^ offset,
      estimated_plasma = dried * 2 ^ offset,
      log2_gap_before = gap, log2_gap_after = held_out
    ),
    ranks = data.frame(
      feature, device, processing,
      donor_1 = pairs$donor[index[1, ]], donor_2 = pairs$donor[index[2, ]],
      plasma_log2_difference = abs(plasma_difference),
      order = c("reversed", "tie", "kept")[order + 2]
    ),
    summary = data.frame(
      feature, device, processing, donors = length(gap),
      fold_gap_before = 2 ^ median(abs(gap)),
      fold_gap_after = 2 ^ median(abs(held_out)),
      worst_fold_gap_after = 2 ^ max(abs(held_out)),
      reversals = sum(order == -1), comparable_pairs = sum(order != 0),
      reversals_20_pct = sum(order[separated] == -1),
      comparable_20_pct = sum(separated)
    )
  )
}

cv <- function(signal) 100 * sd(signal) / mean(signal)

check_hct <- function(dbs_signal, qdbs_signal, feature, processing) {
  gap <- log2(dbs_signal / qdbs_signal)
  hct <- pairs$hematocrit / 5  # Slope per five percentage points
  slope <- function(x, y) unname(coef(lm(y ~ x))[2])
  leave_one_out <- vapply(seq_along(gap), function(i) slope(hct[-i], gap[-i]), numeric(1))
  data.frame(
    feature, processing, donors = length(hct), hct_min = min(pairs$hematocrit),
    hct_max = max(pairs$hematocrit), slope_per_5_pp = slope(hct, gap),
    leave_one_out_min = min(leave_one_out), leave_one_out_max = max(leave_one_out)
  )
}

comparisons <- list()
qc_results <- list()
qc_signals <- list()
hct_results <- list()
for (i in seq_along(features)) {
  feature <- features[i]
  standard <- standards[i]
  w <- get_signal(feature, pairs$dbs)
  q <- get_signal(feature, pairs$qdbs)
  p <- get_signal(feature, pairs$plasma)
  # Standard division is a sensitivity analysis, not the original normalization.
  w_norm <- w / get_signal(standard, pairs$dbs)
  q_norm <- q / get_signal(standard, pairs$qdbs)
  p_norm <- p / get_signal(standard, pairs$plasma)
  comparisons[[i]] <- list(
    compare_samples(w, p, feature, "W-DBS", "reported"),
    compare_samples(q, p, feature, "C-qDBS", "reported"),
    compare_samples(w_norm, p_norm, feature, "W-DBS", "standard ratio"),
    compare_samples(q_norm, p_norm, feature, "C-qDBS", "standard ratio")
  )
  qc_signal <- get_signal(feature, qc$id)
  qc_standard <- get_signal(standard, qc$id)
  stopifnot(all(is.finite(c(qc_signal, qc_standard))), all(c(qc_signal, qc_standard) > 0))
  qc_signals[[i]] <- data.frame(
    feature, sample = qc$id, injection = as.integer(qc$injection),
    signal = qc_signal, standard_signal = qc_standard, ratio = qc_signal / qc_standard
  )
  qc_results[[i]] <- data.frame(
    feature, standard, pooled_qcs = length(qc_signal), cv_signal = cv(qc_signal),
    cv_standard = cv(qc_standard), cv_standard_ratio = cv(qc_signal / qc_standard),
    blanks = nrow(blanks), nonmissing_blanks = sum(!is.na(get_signal(feature, blanks$id)))
  )
  hct_results[[i]] <- rbind(
    check_hct(w, q, feature, "reported"),
    check_hct(w_norm, q_norm, feature, "standard ratio")
  )
}

comparisons <- unlist(comparisons, recursive = FALSE)
summary <- do.call(rbind, lapply(comparisons, function(x) x$summary))
donor_results <- do.call(rbind, lapply(comparisons, function(x) x$donors))
rank_results <- do.call(rbind, lapply(comparisons, function(x) x$ranks))
qc_summary <- do.call(rbind, qc_results)
qc_by_injection <- do.call(rbind, qc_signals)
hct_summary <- do.call(rbind, hct_results)
main <- subset(summary, device == "W-DBS" & processing == "reported")

dir.create("results", showWarnings = FALSE)
tables <- list(
  sample_pairs = pairs, comparison = summary, donor_results = donor_results,
  pair_rankings = rank_results, quality_control = qc_summary,
  qc_by_injection = qc_by_injection, hematocrit = hct_summary
)
for (name in names(tables)) {
  write.csv(tables[[name]], file.path("results", paste0(name, ".csv")), row.names = FALSE)
}
writeLines(capture.output(sessionInfo()), "results/session_info.txt")
source("report.R")
print(main, digits = 4, row.names = FALSE)
