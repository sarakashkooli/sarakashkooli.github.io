# Run analysis.R first; it calls this script after calculating the results.

navy <- "#173349"
teal <- "#136974"
orange <- "#A74427"
grey <- "#46596A"
light <- "#DBE4E8"
paper <- "#F0F5F6"

start_page <- function(number, label, title, subtitle) {
  par(fig = c(0, 1, 0, 1), mar = rep(0, 4), new = FALSE)
  plot.new()
  plot.window(c(0, 1), c(0, 1), xaxs = "i", yaxs = "i")
  text(0.055, 0.953, label, adj = 0, cex = 0.85, col = teal, font = 2)
  text(0.055, 0.899, title, adj = 0, cex = 2.15, col = navy, font = 2)
  text(0.055, 0.847, subtitle, adj = 0, cex = 1.04, col = grey)
  segments(0.055, 0.812, 0.945, 0.812, col = light)
  segments(0.055, 0.050, 0.945, 0.050, col = light)
  text(0.055, 0.030, "MTBLS10722  |  Public-data reanalysis", adj = 0, cex = 0.78, col = grey)
  text(0.945, 0.030, number, adj = 1, cex = 0.78, col = grey)
}

report_table <- function(x, y, header, rows) {
  rect(0.055, y - 0.024, 0.945, y + 0.023, col = paper, border = NA)
  text(x, y, header, adj = 0, cex = 0.87, col = navy, font = 2)
  for (i in seq_len(nrow(rows))) {
    pos <- y - 0.045 * i
    text(x, pos, rows[i, ], adj = 0, cex = 0.91, col = navy)
    segments(0.055, pos - 0.022, 0.945, pos - 0.022, col = light, lwd = 0.75)
  }
}

line <- function(y, words, colour = grey, size = 0.88, weight = 1) {
  text(0.055, y, words, adj = 0, cex = size, col = colour, font = weight)
}

panel <- function(i) {
  left <- c(0.05, 0.51)[i]
  par(fig = c(left, left + 0.44, 0.409, 0.796), new = TRUE,
      mar = c(3.55, 4.8, 2.35, 1.15), bty = "l", las = 1,
      mgp = c(2.75, 0.65, 0), col.axis = grey, col.lab = grey, col.main = navy)
}

main_donors <- subset(donor_results, device == "W-DBS" & processing == "reported")
main_ranks <- subset(rank_results, device == "W-DBS" & processing == "reported")
qdbs_rows <- subset(summary, device == "C-qDBS" & processing == "reported")
norm_rows <- subset(summary, device == "W-DBS" & processing == "standard ratio")
case <- subset(main_donors, feature == features[1] & donor == "D01")
counts <- function(x) sprintf("%d/%d", x$reversals, x$comparable_pairs)

pdf("dbs_report.pdf", width = 11.7, height = 8.3, title = "Comparing DBS and plasma lipid signals")
start_page(
  "1 / 2", "PAIRED LIPIDOMICS PILOT", "Comparing DBS and plasma lipid signals",
  "Signal agreement and donor ordering in paired conventional DBS and plasma samples"
)

primary_rows <- cbind(
  features, sprintf("%.2fx", main$fold_gap_before),
  sprintf("%.2fx", main$fold_gap_after), counts(main)
)
report_table(c(0.068, 0.375, 0.558, 0.768), 0.374,
             c("Lipid feature", "Gap before", "Gap after", "Rank reversals"), primary_rows)
line(0.231, "Fold difference is the median absolute log2 error expressed on the fold scale; 1 indicates agreement.")
line(0.195, "For each donor, the calibration factor was estimated from the other nine donors.")
line(0.146, sprintf(
  "Worked example for D01, TG. DBS %.2f million x %.2f gives %.2f million. Measured plasma was %.2f million.",
  case$dbs_signal / 1e6, case$multiplier, case$estimated_plasma / 1e6, case$plasma_signal / 1e6
), navy, 0.89, 2)
line(0.101, "Two illustrative features were selected after inspecting the public positive-ion table. Both plots use the reported signals.")
line(0.076, "Dashed line marks equal reported signals. Scales are shown separately for each lipid.")

for (i in seq_along(features)) {
  x <- subset(main_donors, feature == features[i])
  p <- log2(x$plasma_signal)
  w <- log2(x$dbs_signal)
  limits <- range(p, w)
  panel(i)
  plot(p, w, xlim = limits, ylim = limits, asp = 1, col = teal,
       pch = 19, cex = 1.27, xlab = "Plasma signal (log2)",
       ylab = "DBS signal (log2)", main = features[i])
  abline(0, 1, lty = 2, col = grey)
  first_donor <- match("D01", x$donor)
  text(p[first_donor], w[first_donor], "D01", pos = 3, cex = 0.73, col = navy)
}

start_page(
  "2 / 2", "SENSITIVITY AND INTERPRETATION", "Donor ordering and sensitivity analyses",
  "Each point represents a donor pair; the horizontal axis shows its absolute difference in plasma signals (log2)."
)

sensitivity_rows <- cbind(
  features, sprintf("%.2fx  |  %s reversed", qdbs_rows$fold_gap_after, counts(qdbs_rows)),
  sprintf("%.2fx  |  %s reversed", norm_rows$fold_gap_after, counts(norm_rows)),
  sprintf("%.1f%% to %.1f%%", qc_summary$cv_signal, qc_summary$cv_standard_ratio)
)
report_table(c(0.068, 0.285, 0.507, 0.799), 0.374,
             c("Lipid feature", "Volumetric DBS", "Conventional / standard", "Pooled QC CV"),
             sensitivity_rows)
line(0.229, "Fold gaps are held-out errors relative to plasma. QC CV is shown before and after standard division.")
line(0.195, sprintf(
  "With at least 20%% plasma separation, the order reversed in %d/%d pairs for TG and %d/%d for SM.",
  main$reversals_20_pct[1], main$comparable_20_pct[1],
  main$reversals_20_pct[2], main$comparable_20_pct[2]
))
line(0.160, "The 20% split is descriptive. All pairs share the same 10 healthy donors, and uncertainty remains at the donor level.")
line(0.122, "Further work could test a fixed cardiovascular risk score using matched assay inputs.", navy, 0.88, 2)
line(0.094, "This pilot assesses reported signals. It cannot establish concentration equivalence or clinical performance.")
line(0.067, "Sources  Londoño-Osorio et al., Microchem J (2025), doi:10.1016/j.microc.2025.113760. Meikle et al., Anal Chem (2026), doi:10.1021/acs.analchem.5c04984.", grey, 0.75)

for (i in seq_along(features)) {
  x <- subset(main_ranks, feature == features[i])
  y <- match(x$order, c("reversed", "tie", "kept")) - 2
  panel(i)
  plot(x$plasma_log2_difference, y, yaxt = "n", ylim = c(-1.48, 1.48),
       pch = 19, col = ifelse(y == -1, orange, teal), cex = 0.93,
       xlab = "Absolute plasma gap within donor pair (log2)", ylab = "",
       main = sprintf("%s   |   %s reversed", features[i], counts(main[i, ])))
  axis(2, at = c(-1, 1), labels = c("Reversed", "Kept"), cex.axis = 0.76)
}
invisible(dev.off())
