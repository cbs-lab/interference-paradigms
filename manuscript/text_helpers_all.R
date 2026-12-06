# text_helpers_all.R
#
# Sourced by suppl_material.qmd.
#
# This file does two things:
#   1. Reads the pre-computed contrast-table CSVs written by each
#      effects_expX.qmd for every experiment (1A, 1B, 1C, 2, 3, 4, 5),
#      keeping the 90% quantile intervals.
#   2. Defines two functions that format the comparison labels
#      in the SOA-, deadline- and SSD-difference tables.
#
# It never touches raw posterior draws or model .rds files, so sourcing it
# is fast and does not require brms/tidybayes/the fitted models.
#
# PATHS: all read_csv() calls use here::here(), which resolves paths relative
# to the PROJECT ROOT (wherever _quarto.yml / .Rproj lives) rather than
# relative to the document that sources this file.

library(readr)
library(dplyr)
library(here)

## ---- Experiment 1A (Stroop, SOA) ------------------------------------------

contrasts_table_1a <- read_csv(here("exp1_stroop_soa", "tables", "table_stroop_effects_80_90.csv"), show_col_types = FALSE) %>%
  dplyr::rename(lower = .lower, upper = .upper, width = .width) %>%
  filter(width == .9) %>%
  mutate(timebin_ms = timebin * 50, ci_width = upper - lower)

contrasts2_table_1a <- read_csv(here("exp1_stroop_soa", "tables", "table_stroop_effects_soas_80_90.csv"), show_col_types = FALSE) %>%
  dplyr::rename(lower = .lower, upper = .upper, width = .width) %>%
  filter(width == .9) %>%
  mutate(timebin_ms = timebin * 50, ci_width = upper - lower)

## ---- Experiment 1B (Stroop, response deadline) ----------------------------

contrasts_table_1b <- read_csv(here("exp2_stroop_deadline", "tables", "table_stroop_deadline_effects_80_90.csv"), show_col_types = FALSE) %>%
  dplyr::rename(lower = .lower, upper = .upper, width = .width) %>%
  filter(width == .9) %>%
  mutate(timebin_ms = timebin * 50, ci_width = upper - lower)

contrasts2_table_1b <- read_csv(here("exp2_stroop_deadline", "tables", "table_stroop_deadline_effects_deadlines_80_90CI.csv"), show_col_types = FALSE) %>%
  dplyr::rename(lower = .lower, upper = .upper, width = .width) %>%
  filter(width == .9) %>%
  mutate(timebin_ms = timebin * 50, ci_width = upper - lower)

## ---- Experiment 1C (Stroop, SOA replication) ------------------------------

contrasts_all_table_1c <- read_csv(here("exp5_stroop_soa2", "tables", "table_stroop_soa2_effects_80_90CI.csv"), show_col_types = FALSE) %>%
  dplyr::rename(lower = .lower, upper = .upper, width = .width) %>%
  filter(width == .9) %>%
  mutate(timebin_ms = round(timebin * 100 / 3), ci_width = upper - lower)

contrasts2_table_1c <- read_csv(here("exp5_stroop_soa2", "tables", "table_stroop_soa2_effects_soas_80_90CI.csv"), show_col_types = FALSE) %>%
  dplyr::rename(lower = .lower, upper = .upper, width = .width) %>%
  filter(width == .9, contrast == "congr-incongr") %>%
  mutate(timebin_ms = round(timebin * 100 / 3), ci_width = upper - lower)

## ---- Experiment 2 (Accessory spatial Stroop) ------------------------------

# The negative SOAs are stored as -100/-200 ms in the CSVs and relabeled here
# to their actual values (-150/-250 ms).
contrasts_hazard_2 <- read_csv(here("exp3_stroop_spatial", "tables", "table_stroop_spatial_effects_80_90CI.csv"), show_col_types = FALSE) %>%
  dplyr::rename(lower = .lower, upper = .upper, width = .width) %>%
  mutate(soa = dplyr::recode(soa, "-100 ms" = "-150 ms", "-200 ms" = "-250 ms")) %>%
  filter(width == .9) %>%
  mutate(timebin_ms = timebin * 50, ci_width = upper - lower)

contrasts_hazard2_2 <- read_csv(here("exp3_stroop_spatial", "tables", "table_stroop_spatial_effects_soas_80_90CI.csv"), show_col_types = FALSE) %>%
  dplyr::rename(lower = .lower, upper = .upper, width = .width) %>%
  mutate(contrast2 = dplyr::recode(contrast2, "-100vs-200" = "-150vs-250")) %>%
  filter(width == .9) %>%
  mutate(timebin_ms = timebin * 50, ci_width = upper - lower)

contrasts_ca_2 <- read_csv(here("exp3_stroop_spatial", "tables", "table_stroop_spatial_effects_80_90CI_ca.csv"), show_col_types = FALSE) %>%
  dplyr::rename(lower = .lower, upper = .upper, width = .width) %>%
  filter(width == .9) %>%
  mutate(timebin_ms = timebin * 50, ci_width = upper - lower)

contrasts_ca2_2 <- read_csv(here("exp3_stroop_spatial", "tables", "table_stroop_spatial_effects_soas_80_90CI_ca.csv"), show_col_types = FALSE) %>%
  dplyr::rename(lower = .lower, upper = .upper, width = .width) %>%
  filter(width == .9) %>%
  mutate(timebin_ms = timebin * 50, ci_width = upper - lower)

## ---- Experiment 3 (Accessory Simon) ---------------------------------------

contrasts_hazard_3 <- read_csv(here("exp4_simon", "tables", "table_simon_effects_80_90CI.csv"), show_col_types = FALSE) %>%
  dplyr::rename(lower = .lower, upper = .upper, width = .width) %>%
  mutate(soa = dplyr::recode(soa, "-100 ms" = "-150 ms", "-200 ms" = "-250 ms")) %>%
  filter(width == .9) %>%
  mutate(timebin_ms = timebin * 50, ci_width = upper - lower)

contrasts_hazard2_3 <- read_csv(here("exp4_simon", "tables", "table_simon_effects_soas_80_90CI.csv"), show_col_types = FALSE) %>%
  dplyr::rename(lower = .lower, upper = .upper, width = .width) %>%
  mutate(contrast2 = dplyr::recode(contrast2, "-100vs-200" = "-150vs-250")) %>%
  filter(width == .9) %>%
  mutate(timebin_ms = timebin * 50, ci_width = upper - lower)

contrasts_ca_3 <- read_csv(here("exp4_simon", "tables", "table_simon_effects_80_90CI_ca.csv"), show_col_types = FALSE) %>%
  dplyr::rename(lower = .lower, upper = .upper, width = .width) %>%
  filter(width == .9) %>%
  mutate(timebin_ms = timebin * 50, ci_width = upper - lower)

contrasts_ca2_3 <- read_csv(here("exp4_simon", "tables", "table_simon_effects_soas_80_90CI_ca.csv"), show_col_types = FALSE) %>%
  dplyr::rename(lower = .lower, upper = .upper, width = .width) %>%
  filter(width == .9) %>%
  mutate(timebin_ms = timebin * 50, ci_width = upper - lower)

## ---- Experiment 4 (Flanker) ------------------------------------------------

contrasts_flanker_4 <- read_csv(here("exp7_flanker", "tables", "table_flanker_effects_80_90CI.csv"), show_col_types = FALSE) %>%
  dplyr::rename(lower = .lower, upper = .upper, width = .width) %>%
  filter(width == .9) %>%
  mutate(timebin_ms = round(timebin * 100 / 3), ci_width = upper - lower)

contrasts_flanker2_4 <- read_csv(here("exp7_flanker", "tables", "table_flanker_effects_soas_80_90CI.csv"), show_col_types = FALSE) %>%
  dplyr::rename(lower = .lower, upper = .upper, width = .width) %>%
  filter(width == .9, contrast == "congr-incongr") %>%
  mutate(timebin_ms = round(timebin * 100 / 3), ci_width = upper - lower)

## ---- Experiment 5 (Stop-signal) -------------------------------------------

contrasts_ss_5 <- read_csv(here("exp6_stopsignal", "tables", "table_stopsignal_effects_80_90CI.csv"), show_col_types = FALSE) %>%
  dplyr::rename(ssd_5 = contrast, lower = .lower, upper = .upper, width = .width) %>%
  mutate(ssd_5 = as.character(ssd_5)) %>%
  filter(width == .9) %>%
  mutate(timebin_ms = round(timebin * 100 / 3), ci_width = upper - lower)

contrasts_ss2_5 <- read_csv(here("exp6_stopsignal", "tables", "table_stopsignal_effects_ssds_80_90CI.csv"), show_col_types = FALSE) %>%
  dplyr::rename(contrast2_5 = contrast2, lower = .lower, upper = .upper, width = .width) %>%
  filter(width == .9) %>%
  mutate(timebin_ms = round(timebin * 100 / 3), ci_width = upper - lower)

## ---- Label formatting -------------------------------------------------------

# Labels whose numbers keep their own sign:
# "0vs50" -> "0 vs. 50", "-150vs-250" -> "−150 vs. −250", "2000vs1200" -> "2000 vs. 1200"
fmt_pair <- function(x) {
  parts <- strsplit(as.character(x), "vs", fixed = TRUE)
  vapply(parts, function(p) {
    p <- gsub("-", "−", p, fixed = TRUE)
    paste0(p[1], " vs. ", p[2])
  }, character(1))
}

# Stroop labels stored without minus signs (all non-zero SOAs are negative):
# "0vs50" -> "0 vs. −50", "100vs200" -> "−100 vs. −200"
fmt_pair_neg <- function(x) {
  parts <- strsplit(as.character(x), "vs", fixed = TRUE)
  vapply(parts, function(p) {
    p <- as.numeric(p)
    paste(ifelse(p == 0, "0", paste0("−", p)), collapse = " vs. ")
  }, character(1))
}