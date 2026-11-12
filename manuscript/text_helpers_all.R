# text_helpers_all.R
#
# Shared across manuscript_richcode.qmd and suppl_material.qmd. Source this
# file from both (each renders as its own R session, so each needs its own
# `source()` call).
#
# This file does two things, for every experiment (1A, 1B, 1C, 2, 3, 4, 5):
#   1. Reads the pre-computed contrast-table CSVs written by each
#      effects_expX.qmd, which must already contain a `p_positive` column
#      (see the p_direction_* additions documented in each effects_expX.qmd
#      before its write_csv() calls).
#   2. Defines the small formatting/lookup functions used to inline point
#      estimates, CIs, and posterior probabilities into prose.
#
# IMPORTANT: this file assumes p_positive is already present in every CSV.
# It never touches raw posterior draws or model .rds files, so sourcing it
# is fast and does not require brms/tidybayes/the fitted models at all.
#
# PATHS: all read_csv() calls below use here::here(), which resolves paths
# relative to the PROJECT ROOT (wherever _quarto.yml / .Rproj lives) rather
# than relative to whichever document sources this file. This is what lets
# a single copy of this file work correctly whether it's sourced from
# manuscript_richcode.qmd (one level below root) or suppl_material.qmd
# (two levels below root, in manuscript/suppl_material/) -- ordinary
# relative paths ("../exp1_stroop_soa/...") would resolve differently, and
# incorrectly, depending on the caller's folder depth. Assumes exp1_stroop_soa/,
# exp2_stroop_deadline/, etc. all live directly under the project root.

library(readr)
library(dplyr)
library(here)

fix_minus <- function(s) gsub("-", "\u2212", s, fixed = TRUE)

# Round before printing; "+ 0" turns a negative zero (-0) into 0,
# so that e.g. -0.0001 prints as "0.000" instead of "-0.000".
r0 <- function(x, digits) round(x, digits) + 0

# "estimate [lower, upper], width = w, p(positive) = p" for one table row;
# est is the estimate column (diff or diff2) of that row.
fmt_row <- function(est, row) {
  fix_minus(sprintf("%.3f [%.3f, %.3f], width = %.2f, p(positive) = %.2f",
                    r0(est, 3), r0(row$lower, 3), r0(row$upper, 3),
                    r0(row$ci_width, 2), row$p_positive))
}

# p(positive) as text with two decimals, so 0.6 prints as "0.60".
fmt_p <- function(p) sprintf("%.2f", p)


## ---- Experiment 1A (Stroop, SOA) ------------------------------------------

contrasts_table_1a <- read_csv(here("exp1_stroop_soa", "figures", "table_stroop_effects_80_90.csv"), show_col_types = FALSE) %>%
  dplyr::rename(lower = .lower, upper = .upper, width = .width) %>%
  filter(width == .9) %>%
  mutate(timebin_ms = timebin * 50, ci_width = upper - lower)

contrasts2_table_1a <- read_csv(here("exp1_stroop_soa", "figures", "table_stroop_effects_soas_80_90.csv"), show_col_types = FALSE) %>%
  dplyr::rename(lower = .lower, upper = .upper, width = .width) %>%
  filter(width == .9) %>%
  mutate(timebin_ms = timebin * 50, ci_width = upper - lower)

fmt_effect_1a <- function(bin_ms, soa_label, contrast_label = "congr-incongr", tbl = contrasts_table_1a) {
  row <- tbl %>% filter(timebin_ms == bin_ms, soa == soa_label, contrast == contrast_label)
  fmt_row(row$diff, row)
}

fmt_effect2_1a <- function(bin_ms, contrast2_label, contrast_label = "congr-incongr", tbl = contrasts2_table_1a) {
  row <- tbl %>% filter(timebin_ms == bin_ms, contrast2 == contrast2_label, contrast == contrast_label)
  fmt_row(row$diff2, row)
}

get_p_1a <- function(bin_ms, soa_label, contrast_label = "congr-incongr", tbl = contrasts_table_1a) {
  tbl %>% filter(timebin_ms == bin_ms, soa == soa_label, contrast == contrast_label) %>%
    pull(p_positive) %>% fmt_p()
}

get_p2_1a <- function(bin_ms, contrast2_label, contrast_label = "congr-incongr", tbl = contrasts2_table_1a) {
  tbl %>% filter(timebin_ms == bin_ms, contrast2 == contrast2_label, contrast == contrast_label) %>%
    pull(p_positive) %>% fmt_p()
}

## ---- Experiment 1B (Stroop, response deadline) ----------------------------

contrasts_table_1b <- read_csv(here("exp2_stroop_deadline", "figures", "table_stroop_deadline_effects_80_90.csv"), show_col_types = FALSE) %>%
  dplyr::rename(lower = .lower, upper = .upper, width = .width) %>%
  filter(width == .9) %>%
  mutate(timebin_ms = timebin * 50, ci_width = upper - lower)

contrasts2_table_1b <- read_csv(here("exp2_stroop_deadline", "figures", "table_stroop_deadline_effects_deadlines_80_90CI.csv"), show_col_types = FALSE) %>%
  dplyr::rename(lower = .lower, upper = .upper, width = .width) %>%
  filter(width == .9) %>%
  mutate(timebin_ms = timebin * 50, ci_width = upper - lower)

fmt_effect_1b <- function(bin_ms, deadline_label, contrast_label = "congr-incongr", tbl = contrasts_table_1b) {
  row <- tbl %>% filter(timebin_ms == bin_ms, deadline == deadline_label, contrast == contrast_label)
  fmt_row(row$diff, row)
}

get_p_1b <- function(bin_ms, deadline_label, contrast_label = "congr-incongr", tbl = contrasts_table_1b) {
  tbl %>% filter(timebin_ms == bin_ms, deadline == deadline_label, contrast == contrast_label) %>%
    pull(p_positive) %>% fmt_p()
}

fmt_effect2_1b <- function(bin_ms, contrast2_label, contrast_label = "congr-incongr", tbl = contrasts2_table_1b) {
  row <- tbl %>% filter(timebin_ms == bin_ms, contrast2 == contrast2_label, contrast == contrast_label)
  fmt_row(row$diff2, row)
}

get_p2_1b <- function(bin_ms, contrast2_label, contrast_label = "congr-incongr", tbl = contrasts2_table_1b) {
  tbl %>% filter(timebin_ms == bin_ms, contrast2 == contrast2_label, contrast == contrast_label) %>%
    pull(p_positive) %>% fmt_p()
}

bin_counts_1b <- contrasts_table_1b %>%
  mutate(excludes_zero = (lower > 0) | (upper < 0)) %>%
  group_by(contrast, deadline) %>%
  summarise(n_credible_bins = sum(excludes_zero), .groups = "drop")

## ---- Experiment 1C (Stroop, SOA replication) ------------------------------

contrasts_all_table_1c <- read_csv(here("exp5_stroop_soa2", "figures", "table_stroop_soa2_effects_80_90CI.csv"), show_col_types = FALSE) %>%
  dplyr::rename(lower = .lower, upper = .upper, width = .width) %>%
  filter(width == .9) %>%
  mutate(timebin_ms = round(timebin * 100 / 3), ci_width = upper - lower)

contrasts2_table_1c <- read_csv(here("exp5_stroop_soa2", "figures", "table_stroop_soa2_effects_soas_80_90CI.csv"), show_col_types = FALSE) %>%
  dplyr::rename(lower = .lower, upper = .upper, width = .width) %>%
  filter(width == .9, contrast == "congr-incongr") %>%
  mutate(timebin_ms = round(timebin * 100 / 3), ci_width = upper - lower)

fmt_effect_1c <- function(bin_ms, soa_label, contrast_label = "congr-incongr", tbl = contrasts_all_table_1c) {
  row <- tbl %>% filter(timebin_ms == bin_ms, soa == soa_label, contrast == contrast_label)
  fmt_row(row$diff, row)
}

fmt_effect2_1c <- function(bin_ms, contrast2_label, tbl = contrasts2_table_1c) {
  row <- tbl %>% filter(timebin_ms == bin_ms, contrast2 == contrast2_label)
  fmt_row(row$diff2, row)
}

get_p_1c <- function(bin_ms, soa_label, contrast_label = "congr-incongr", tbl = contrasts_all_table_1c) {
  tbl %>% filter(timebin_ms == bin_ms, soa == soa_label, contrast == contrast_label) %>%
    pull(p_positive) %>% fmt_p()
}

get_p2_1c <- function(bin_ms, contrast2_label, tbl = contrasts2_table_1c) {
  tbl %>% filter(timebin_ms == bin_ms, contrast2 == contrast2_label) %>%
    pull(p_positive) %>% fmt_p()
}

bin_counts_1c <- contrasts_all_table_1c %>%
  mutate(excludes_zero = (lower > 0) | (upper < 0)) %>%
  group_by(contrast, soa) %>%
  summarise(n_credible_bins = sum(excludes_zero), .groups = "drop")

## ---- Experiment 2 (Accessory spatial Stroop): hazard model ----------------

# Note: SOA relabeling (-100/-200 ms -> -150/-250 ms, per the design's
# preregistered negative-SOA labels; see manuscript's "Note on a labeling
# error") is applied here, once, so both the manuscript and supplement see
# correctly-labeled SOAs without needing to repeat the recode().
contrasts_hazard_2 <- read_csv(here("exp3_stroop_spatial", "figures", "table_stroop_spatial_effects_80_90CI.csv"), show_col_types = FALSE) %>%
  dplyr::rename(lower = .lower, upper = .upper, width = .width) %>%
  mutate(soa = dplyr::recode(soa, "-100 ms" = "-150 ms", "-200 ms" = "-250 ms")) %>%
  filter(width == .9) %>%
  mutate(timebin_ms = timebin * 50, ci_width = upper - lower)

contrasts_hazard2_2 <- read_csv(here("exp3_stroop_spatial", "figures", "table_stroop_spatial_effects_soas_80_90CI.csv"), show_col_types = FALSE) %>%
  dplyr::rename(lower = .lower, upper = .upper, width = .width) %>%
  mutate(contrast2 = dplyr::recode(contrast2, "-100vs-200" = "-150vs-250")) %>%
  filter(width == .9) %>%
  mutate(timebin_ms = timebin * 50, ci_width = upper - lower)

## ---- Experiment 2: conditional accuracy (CA) model ------------------------

contrasts_ca_2 <- read_csv(here("exp3_stroop_spatial", "figures", "table_stroop_spatial_effects_80_90CI_ca.csv"), show_col_types = FALSE) %>%
  dplyr::rename(lower = .lower, upper = .upper, width = .width) %>%
  filter(width == .9) %>%
  mutate(timebin_ms = timebin * 50, ci_width = upper - lower)

contrasts_ca2_2 <- read_csv(here("exp3_stroop_spatial", "figures", "table_stroop_spatial_effects_soas_80_90CI_ca.csv"), show_col_types = FALSE) %>%
  dplyr::rename(lower = .lower, upper = .upper, width = .width) %>%
  filter(width == .9) %>%
  mutate(timebin_ms = timebin * 50, ci_width = upper - lower)

# Shared by both the hazard and CA tables for Experiment 2 (tbl passed
# explicitly at each call site -- no default, matching the original code).
fmt_2 <- function(bin_ms, soa_label, tbl) {
  row <- tbl %>% filter(timebin_ms == bin_ms, soa == soa_label)
  fmt_row(row$diff, row)
}
fmt2_2 <- function(bin_ms, contrast2_label, tbl) {
  row <- tbl %>% filter(timebin_ms == bin_ms, contrast2 == contrast2_label)
  fmt_row(row$diff2, row)
}
get_p_2 <- function(bin_ms, soa_label, tbl) {
  tbl %>% filter(timebin_ms == bin_ms, soa == soa_label) %>% pull(p_positive) %>% fmt_p()
}

bin_counts_h_2 <- contrasts_hazard_2 %>% mutate(excludes_zero = (lower > 0) | (upper < 0)) %>%
  group_by(soa) %>% summarise(n_credible_bins = sum(excludes_zero), .groups = "drop")

bin_counts_ca_2 <- contrasts_ca_2 %>% mutate(excludes_zero = (lower > 0) | (upper < 0)) %>%
  group_by(soa) %>% summarise(n_credible_bins = sum(excludes_zero), .groups = "drop")

## ---- Experiment 3 (Accessory Simon): hazard model -------------------------

contrasts_hazard_3 <- read_csv(here("exp4_simon", "figures", "table_simon_effects_80_90CI.csv"), show_col_types = FALSE) %>%
  dplyr::rename(lower = .lower, upper = .upper, width = .width) %>%
  mutate(soa = dplyr::recode(soa, "-100 ms" = "-150 ms", "-200 ms" = "-250 ms")) %>%
  filter(width == .9) %>%
  mutate(timebin_ms = timebin * 50, ci_width = upper - lower)

contrasts_hazard2_3 <- read_csv(here("exp4_simon", "figures", "table_simon_effects_soas_80_90CI.csv"), show_col_types = FALSE) %>%
  dplyr::rename(lower = .lower, upper = .upper, width = .width) %>%
  mutate(contrast2 = dplyr::recode(contrast2, "-100vs-200" = "-150vs-250")) %>%
  filter(width == .9) %>%
  mutate(timebin_ms = timebin * 50, ci_width = upper - lower)

## ---- Experiment 3: conditional accuracy (CA) model ------------------------

contrasts_ca_3 <- read_csv(here("exp4_simon", "figures", "table_simon_effects_80_90CI_ca.csv"), show_col_types = FALSE) %>%
  dplyr::rename(lower = .lower, upper = .upper, width = .width) %>%
  filter(width == .9) %>%
  mutate(timebin_ms = timebin * 50, ci_width = upper - lower)

contrasts_ca2_3 <- read_csv(here("exp4_simon", "figures", "table_simon_effects_soas_80_90CI_ca.csv"), show_col_types = FALSE) %>%
  dplyr::rename(lower = .lower, upper = .upper, width = .width) %>%
  filter(width == .9) %>%
  mutate(timebin_ms = timebin * 50, ci_width = upper - lower)

fmt_3 <- function(bin_ms, soa_label, tbl) {
  row <- tbl %>% filter(timebin_ms == bin_ms, soa == soa_label)
  fmt_row(row$diff, row)
}
fmt2_3 <- function(bin_ms, contrast2_label, tbl) {
  row <- tbl %>% filter(timebin_ms == bin_ms, contrast2 == contrast2_label)
  fmt_row(row$diff2, row)
}
get_p_3 <- function(bin_ms, soa_label, tbl) {
  tbl %>% filter(timebin_ms == bin_ms, soa == soa_label) %>% pull(p_positive) %>% fmt_p()
}
get_p2_3 <- function(bin_ms, contrast2_label, tbl) {
  tbl %>% filter(timebin_ms == bin_ms, contrast2 == contrast2_label) %>% pull(p_positive) %>% fmt_p()
}

## ---- Experiment 4 (Flanker) ------------------------------------------------

contrasts_flanker_4 <- read_csv(here("exp7_flanker", "figures", "table_flanker_effects_80_90CI.csv"), show_col_types = FALSE) %>%
  dplyr::rename(lower = .lower, upper = .upper, width = .width) %>%
  filter(width == .9) %>%
  mutate(timebin_ms = round(timebin * 100 / 3), ci_width = upper - lower)

contrasts_flanker2_4 <- read_csv(here("exp7_flanker", "figures", "table_flanker_effects_soas_80_90CI.csv"), show_col_types = FALSE) %>%
  dplyr::rename(lower = .lower, upper = .upper, width = .width) %>%
  filter(width == .9, contrast == "congr-incongr") %>%
  mutate(timebin_ms = round(timebin * 100 / 3), ci_width = upper - lower)

fmt_4 <- function(bin_ms, soa_label, tbl = contrasts_flanker_4) {
  row <- tbl %>% filter(timebin_ms == bin_ms, soa == soa_label)
  fmt_row(row$diff, row)
}
fmt2_4 <- function(bin_ms, contrast2_label, tbl = contrasts_flanker2_4) {
  row <- tbl %>% filter(timebin_ms == bin_ms, contrast2 == contrast2_label)
  fmt_row(row$diff2, row)
}
get_p_4 <- function(bin_ms, soa_label, tbl = contrasts_flanker_4) {
  tbl %>% filter(timebin_ms == bin_ms, soa == soa_label) %>% pull(p_positive) %>% fmt_p()
}
get_p2_4 <- function(bin_ms, contrast2_label, tbl = contrasts_flanker2_4) {
  tbl %>% filter(timebin_ms == bin_ms, contrast2 == contrast2_label) %>% pull(p_positive) %>% fmt_p()
}

bin_counts_4 <- contrasts_flanker_4 %>% mutate(excludes_zero = (lower > 0) | (upper < 0)) %>%
  group_by(soa) %>% summarise(n_credible_bins = sum(excludes_zero), .groups = "drop")

## ---- Experiment 5 (Stop-signal) -------------------------------------------

contrasts_ss_5 <- read_csv(here("exp6_stopsignal", "figures", "table_stopsignal_effects_80_90CI.csv"), show_col_types = FALSE) %>%
  dplyr::rename(ssd_5 = contrast, lower = .lower, upper = .upper, width = .width) %>%
  mutate(ssd_5 = as.character(ssd_5)) %>%
  filter(width == .9) %>%
  mutate(timebin_ms = round(timebin * 100 / 3), ci_width = upper - lower)

contrasts_ss2_5 <- read_csv(here("exp6_stopsignal", "figures", "table_stopsignal_effects_ssds_80_90CI.csv"), show_col_types = FALSE) %>%
  dplyr::rename(contrast2_5 = contrast2, lower = .lower, upper = .upper, width = .width) %>%
  filter(width == .9) %>%
  mutate(timebin_ms = round(timebin * 100 / 3), ci_width = upper - lower)

fmt_5 <- function(bin_ms, ssd_label, tbl = contrasts_ss_5) {
  row <- tbl %>% filter(timebin_ms == bin_ms, ssd_5 == ssd_label)
  fmt_row(row$diff, row)
}
fmt2_5 <- function(bin_ms, contrast2_label, tbl = contrasts_ss2_5) {
  row <- tbl %>% filter(timebin_ms == bin_ms, contrast2_5 == contrast2_label)
  fmt_row(row$diff2, row)
}

get_p_5 <- function(bin_ms, ssd_label, tbl = contrasts_ss_5) {
  tbl %>% filter(timebin_ms == bin_ms, ssd_5 == ssd_label) %>% pull(p_positive) %>% fmt_p()
}
get_p2_5 <- function(bin_ms, contrast2_label, tbl = contrasts_ss2_5) {
  tbl %>% filter(timebin_ms == bin_ms, contrast2_5 == contrast2_label) %>% pull(p_positive) %>% fmt_p()
}

onset_bins_5 <- contrasts_ss_5 %>%
  mutate(excludes_zero = (lower > 0) | (upper < 0)) %>%
  filter(excludes_zero) %>%
  group_by(ssd_5) %>%
  summarise(onset_ms = min(timebin_ms), n_credible_bins = n(), .groups = "drop") %>%
  mutate(ssd_num = as.numeric(ssd_5), apparent_ssrt = onset_ms - ssd_num)


# Labels whose numbers keep their own sign:
# "0vs50" -> "0 vs. 50", "-150vs-250" -> "−150 vs. −250", "2000vs1200" -> "2000 vs. 1200"
fmt_pair <- function(x) {
  parts <- strsplit(as.character(x), "vs", fixed = TRUE)
  vapply(parts, function(p) {
    p <- gsub("-", "\u2212", p, fixed = TRUE)
    paste0(p[1], " vs. ", p[2])
  }, character(1))
}

# Stroop labels stored without minus signs (all non-zero SOAs are negative):
# "0vs50" -> "0 vs. −50", "100vs200" -> "−100 vs. −200"
fmt_pair_neg <- function(x) {
  parts <- strsplit(as.character(x), "vs", fixed = TRUE)
  vapply(parts, function(p) {
    p <- as.numeric(p)
    paste(ifelse(p == 0, "0", paste0("\u2212", p)), collapse = " vs. ")
  }, character(1))
}

# ---------------------------------------------------------------------------
# Match profiles: localization and discrimination scores per window position
# Used in the manuscript Results and in supplement sections C.2, E.2, F.2,
# G.2, H.3 and I.2. "ms" = position of the onset bin of the first SOA/SSD.
# ---------------------------------------------------------------------------
mp_all <- list(
  "1A" = read_csv(here("exp1_stroop_soa",     "tables", "match_profile_exp1a.csv"), show_col_types = FALSE),
  "1C" = read_csv(here("exp5_stroop_soa2",    "tables", "match_profile_exp1c.csv"), show_col_types = FALSE),
  "2"  = read_csv(here("exp3_stroop_spatial", "tables", "match_profile_exp3.csv"),  show_col_types = FALSE),
  "3"  = read_csv(here("exp4_simon",          "tables", "match_profile_exp4.csv"),  show_col_types = FALSE),
  "4"  = read_csv(here("exp7_flanker",        "tables", "match_profile_exp7.csv"),  show_col_types = FALSE),
  "5"  = read_csv(here("exp6_stopsignal",     "tables", "match_profile_exp6.csv"),  show_col_types = FALSE)
)

# Score at one window position.
# col: "score_A_all" (localization), "score_A_discr" or "score_B_discr" (discrimination)
mp_score <- function(exp, ms, col = "score_A_all") {
  d <- mp_all[[exp]]
  sprintf("%.2f", d[[col]][which.min(abs(d$anchor_ms - ms))])
}

# Range of a score across all window positions except those in `excl`
mp_range <- function(exp, excl, col = "score_A_all") {
  d <- mp_all[[exp]]
  keep <- vapply(d$anchor_ms, function(a) all(abs(a - excl) > 1), logical(1))
  r <- range(d[[col]][keep])
  sprintf("%.2f\u2013%.2f", r[1], r[2])
}

# Experiment 1C: range of the positive discriminating contrast estimates
range_1c_discr <- read_csv(here("exp5_stroop_soa2", "tables", "examples_exp1c.csv"),
                           show_col_types = FALSE) %>%
  filter(discriminates, estimate > 0) %>%
  pull(estimate) %>%
  range() %>%
  { sprintf("%.3f\u2013%.3f", .[1], .[2]) }
