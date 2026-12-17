# Estimating sequential temporal states of cognitive control

**Authors:** Sven Panis and Richard Ramsey (ETH Zürich)

This repository contains the raw data, experiment scripts, and the complete analysis workflow for:

> Panis, S., & Ramsey, R. (2026). *Estimating sequential temporal states of cognitive control*. PsyArXiv. https://doi.org/10.31234/3x9wx

- Fitted model objects (too large for GitHub): OSF, https://doi.org/10.17605/OSF.IO/P49RZ
- HTML version of the manuscript: https://cbs-lab.github.io/interference-paradigms/manuscript/manuscript.html
- Archived snapshot (Zenodo): https://doi.org/10.5281/zenodo.25292360
- Preregistrations: see Table 2 in the manuscript

## Overview

We studied the temporal dynamics of the conflict (congruency/compatibility) effect in Stroop, accessory spatial Stroop, accessory Simon, and flanker tasks, and of the global suppression effect in a stop-signal task. In each experiment we manipulated the stimulus-onset asynchrony (SOA) between relevant and irrelevant information (the stop-signal delay in the stop-signal task), and used discrete-time event history analysis (hazard and conditional accuracy functions) to estimate the within-trial time course of these effects.

## Experiments and folders

Folder numbers (exp1–exp7) reflect the chronological order in which the experiments were run; the manuscript groups them by task.

| Manuscript | Task | SOAs (ms) | N | Folder |
|---|---|---|---|---|
| Experiment 1A | Stroop (SOA) | 0/−50/−100/−200 | 20 | `exp1_stroop_soa/` |
| Experiment 1B | Stroop (response deadline) | 0 (deadlines 2000/1200/800) | 20 | `exp2_stroop_deadline/` |
| Experiment 1C | Stroop (SOA, replication) | 0/−33/−67/−100 | 20 | `exp5_stroop_soa2/` |
| Experiment 2 | Accessory spatial Stroop | 0/50/100/−150/−250 | 20 | `exp3_stroop_spatial/` |
| Experiment 3 | Accessory Simon | 0/50/100/−150/−250 | 20 | `exp4_simon/` |
| Experiment 4 | Flanker | 0/33/67/100 | 10 (2 sessions) | `exp7_flanker/` |
| Experiment 5 | Stop-signal | SSD 100/133/167/200 | 20 | `exp6_stopsignal/` |

## Workflow components

- [renv()](https://rstudio.github.io/renv/articles/renv.html) to manage R package versions
- [git](https://git-scm.com/book/en/v2/Getting-Started-About-Version-Control) for version control
- [GitHub](https://github.com/) for collaborating and sharing coding
- The [Tidyverse](https://www.tidyverse.org/) ecosystem for data wrangling and visualisation 
- [brms](https://paul-buerkner.github.io/brms/) for building Bayesian regression models
- The [quarto-preprint](https://github.com/mvuorre/quarto-preprint) extension to Quarto for writing reproducible manuscripts


## Getting started

1. Clone the repository, or download it as a ZIP file.
2. Open `Interference_paradigms.Rproj` in RStudio; renv will bootstrap itself.
3. Run `renv::restore()` to install all packages at the versions recorded in `renv.lock`.
4. Run the scripts for each experiment in the order described under *Analysis pipeline*.
5. Render the manuscript and supplementary material (see *Rendering the manuscript*).

## Repository structure

Each experiment folder has the same structure; it is shown in full for Experiment 1A only.

```
interference_paradigms/
├── Interference_paradigms.Rproj   # R project file
├── README.md
├── LICENSE                        # CC BY 4.0 (text, figures, data)
├── LICENSE-code                   # MIT (code)
├── CITATION.cff                   # citation metadata (used by GitHub and Zenodo)
├── renv.lock                      # package versions (renv)
├── renv/                          # renv infrastructure
├── .Rprofile                      # activates renv
├── _quarto.yml                    # Quarto project settings
├── _extensions/                   # Quarto extensions (quarto-preprint, word count, typst functions)
├── _freeze/                       # Quarto freeze cache, so the manuscript renders without re-running all code
│
├── exp1_stroop_soa/               # Experiment 1A
│   ├── wrangle_exp1.qmd           # 1. data wrangling, descriptive statistics, model input files
│   ├── models_exp1.qmd            # 2. model specification, data for Euler, wall times (optional)
│   ├── effects_exp1.qmd           # 3. posterior predictions, contrasts, tables, figures
│   ├── custom_functions_exp1.R    # helper functions for life tables and plots
│   ├── data/                      # raw data (one .txt file per participant/session) and codebook_exp1.csv
│   ├── models/                    # R and shell scripts used on Euler (model input files are created by wrangle_exp1.qmd)
│   ├── tables/                    # contrast tables produced by effects_exp1.qmd
│   ├── figures/                   # figures produced by the scripts
│   └── experiment_script/         # MATLAB experiment script (requires Psychtoolbox-3)
├── exp2_stroop_deadline/          # Experiment 1B
├── exp3_stroop_spatial/           # Experiment 2
├── exp4_simon/                    # Experiment 3
├── exp5_stroop_soa2/              # Experiment 1C
├── exp6_stopsignal/               # Experiment 5
├── exp7_flanker/                  # Experiment 4
│
├── manuscript/
│   ├── manuscript.qmd             # main manuscript (renders to PDF via Typst)
│   ├── references.bib
│   ├── apa.csl
│   ├── section-wordcount.lua      # counts words per section
│   ├── text_helpers_all.R         # loads the contrast tables and formatting helpers for the supplementary material
│   ├── figures/                   # Figures 1–5 and the .qmd files that create them
│   └── suppl_material/
│       ├── suppl_material.qmd     # supplementary material
│       ├── suppl_material.bib
│       ├── apa.csl
│       └── figures/               # code and files for the supplementary figures
│
└── docs/                          # rendered manuscript (PDF and HTML) and suppl_material.pdf; served by GitHub Pages
```

Additional files in some experiment folders:

Pilot data and scripts are included for two experiments: `exp6_stopsignal/data/pilot*.txt` with `wrangle_pilot_exp6.qmd` (three pilot participants, tested before preregistration), and `exp7_flanker/data/pilot*.txt` with `wrangle_exp7_pilot.qmd` (pilot work that motivated two sessions per participant). Pilot data are not included in any reported analysis.

## Analysis pipeline

For each experiment folder `expX_…`, run the scripts in this order.

### 1. `wrangle_expX.qmd`

Reads the raw data, applies the preregistered exclusions, and computes sample-based (descriptive) statistics, using the helper functions in `custom_functions_expX.R`. These are adapted from our tutorial:

> Panis, S., & Ramsey, R. (2026). Event-history analysis for psychological time-to-event data: A tutorial in R with examples in Bayesian and frequentist workflows. *Advances in Methods and Practices in Psychological Science, 9*(3), 1–24. https://doi.org/10.1177/25152459261416470

Outputs:
- Model input files `models/inputfile_hazard_modeling_*.csv` and `models/inputfile_ca_modeling_*.csv`
- `data/delta_hazard_empirical_expX.rds`: sample-based delta-hazard functions
- `data/combined_delta_expX.rds`: sample-based delta-quantile and delta-hazard values (Supplementary Figure 1)
- Figures in `figures/`: hazard, survivor and conditional accuracy functions per participant and aggregated; mean RT and error rate; delta-quantile plots; delta-hazard plots (aggregated and per participant); for the Stroop experiments, the facilitation and interference components
- ANOVAs on mean error rates and median RTs

### 2. `models_expX.qmd` (optional)

Documents the model specification and priors, prepares the data files used on the cluster (`models/dataforeuler_*.csv`), and reports the wall time of each model. The models were fitted on ETH Zürich's high-performance computing cluster (Euler) with the R and shell scripts in `models/`; fitting took between 4 and 89 hours per model. **You do not need to refit the models**: the fitted model objects are on OSF and are downloaded in step 3.

### 3. `effects_expX.qmd`

Downloads the fitted model(s) from OSF (via `osfr`; only if not already present locally) and computes posterior predictions for the average participant, per-SOA contrasts and SOA-difference contrasts.

Outputs:
- `tables/table_*_80_90*.csv`: per-SOA contrasts (and per-SSD/per-deadline contrasts)
- `tables/table_*_soas_80_90*.csv`: SOA-difference contrasts
- `tables/examples_*.csv`: the key SOA-difference contrasts for RQ1 (Tables 3–8 in the manuscript)
- Figures in `figures/`: posterior distributions, predicted hazard functions, model-based delta-hazard plots, 
sample- vs model-based comparisons, and the panels used for Figures 4 and 5 in the manuscript (Supplementary Figure 4 is `exp2_stroop_deadline/figures/model_delta_hazard_exp2_90CI_1panel.png`)

The conditional accuracy models (Experiments 2 and 3) are handled in the same files.

## Rendering the manuscript

After step 3 has been run for all experiments (or using the tables and figures already in the repository):

```bash
quarto render manuscript/manuscript.qmd
quarto render manuscript/suppl_material/suppl_material.qmd
```

This requires Quarto ≥ 1.7.32 with Typst support. The required Quarto extensions are included in `_extensions/`.

## Software

- R 4.6.1 (analyses and figures); models were fitted with R 4.4.0, brms 2.21.0 and CmdStan 2.36.0 on Euler
- Key packages: tidyverse, brms, cmdstanr, tidybayes, modelr, osfr, Rmisc, afex, emmeans, patchwork, tinytable
- Experiments: MATLAB R2024a with Psychtoolbox-3 on Ubuntu 22.04

Package versions are recorded in `renv.lock`. If `renv::restore()` stops at a package, install it manually with `renv::install("packagename")` and run `renv::restore()` again. The setup chunk of each script lists the packages it needs.

## License

The code (R, Quarto, shell and MATLAB scripts) is licensed under the MIT License (see `LICENSE-code`).
The text, figures and data are licensed under CC BY 4.0 (see `LICENSE`).

## Contact

Sven Panis (sven.panis@hest.ethz.ch)