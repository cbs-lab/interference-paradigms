# Interference_paradigms

**Authors:** Sven Panis and Richard Ramsey

## Overview

This project contains the data processing and analysis workflow for our study on the temporal dynamics of  
conflict effects studied in Stroop, (accessory) Simon, (accessory) spatial Stroop, and 
flanker tasks. We manipulated the stimulus-onset-asynchrony (SOA) between relevant and irrelevant 
information onset, and used EHA/SAT to analyse the RT/accuracy data.

## Workflow components

- [renv](https://rstudio.github.io/renv/articles/renv.html) for R package version management
- [git](https://git-scm.com/) / [GitHub](https://github.com/) for version control and sharing
- [Tidyverse](https://www.tidyverse.org/) for data wrangling and visualisation
- [brms](https://paul-buerkner.github.io/brms/) for Bayesian multilevel modelling
- [Quarto](https://quarto.org/) for reproducible scripts

## Getting started

1. Clone or download the repository to your local machine.
2. Open `Interference_paradigms.Rproj` — renv will automatically bootstrap itself.
3. Run `renv::restore()` to install all packages at the recorded versions.
4. Run the `.qmd` scripts in order (see [Analysis pipeline](#analysis-pipeline) below).


## Data availability

Raw data are available via this GitHub repo; fitted model objects via the
OSF. They can be downloaded and placed
in the `models/` directory before running `effects_expX.qmd`.

## Repository structure

```
interference_paradigms/
├── Interference_paradigms.Rproj
├── renv/                               # renv infrastructure
├── renv.lock                           # Package version lockfile 
├── exp1_stroop_soa                     # folder for Experiment 1A
│   ├── wrangle_exp1.qmd                # Data wrangling and cleaning pipeline
│   ├── models_exp1.qmd                 # Bayesian multilevel model fitting (brms)
│   ├── effects_exp1.qmd                # Posterior inference and visualisation
│   ├── data/                           # Raw data files
│   ├── figures/                        # Figures created
│   ├── models/                         # Model files
├── exp2_stroop_deadline                # folder for Experiment 1B
├── exp3_stroop_spatial                 # folder for Experiment 2
├── exp4_simon                          # folder for Experiment 3
├── exp5_stroop_soa2                    # folder for Experiment 1C
├── ex6_stopsignal                      # folder for Experiment 5
├── exp7_flanker                        # folder for Experiment 4
├── manuscript                          # folder for manuscript
│   ├── manuscript.qmd                  # quarto manuscript
│   ├── references.bib                  # bibtex entries
│   ├── apa.csl                         # 
│   ├── text_helpers_all.R              # functions to extract info
│   ├── suppl_material/                 # folder for supplementary materials
│   │   ├── suppl_material.qmd          # quarto suppl. materials
│   │   ├── suppl_material.bib          # bibtex entries
│   │   ├── apa.csl                     # 
│   ├── figures/                        # Figures created
│   │   ├── create_design_figure.qmd    # code to create Figure 1
│   │   ├── trial_structure_figure.png  # Figure 1
└── docs
```

## Analysis pipeline

For Experiment X, run scripts in this order:

1. **`wrangle_expX.qmd`** — Loads raw data from `data/raw/`, resolves
   data quality issues, applies exclusions, and produces some plots.
   Uses the custom_functions_expX.R file containing functions to facilitate data wrangling.
 
2. **`models_expX.qmd`** — Fits Bayesian multilevel models using
   brms. Fitted model objects are saved to `models/` as `.rds` files. 
   Models can also be downloaded from the OSF.

3. **`effects_expX.qmd`** — Loads the model and derives posterior
   estimates, condition contrasts, and visualisations. Output figures are saved
   to `figures/`.

## Data files

| File | Contents |
|------|---------|
| `data/all_trials.csv` | Primary analysis dataset: trial-level binary accuracy across all participants and timepoints, produced by `wrangle.qmd` |
| `data/EP_final_data.csv` | Ipek's-provided summary data; used as a sense-check reference during wrangling only, not used in modelling |
| `data/raw/` | Original raw data files per timepoint (do not edit) |
| `data/scoring/` | Item scoring keys and derived scores |
| `data/item_checks/` | Logs of data quality checks and flagged items |

## Models

All models are Bayesian multilevel logistic regression fitted in brms
(Bernoulli or binomial likelihood). Fixed effects in all models include:
`condition × concept × test_type × test_time`, with pre-test reproduction
score (`pre_repro_mc_z`) as a covariate. Models are compared via LOO-CV.

| File | Description |
|------|-------------|
| `b1.rds` | Minimal model: trial-level Bernoulli, participant random intercepts only. brms equivalent of the Ipek's's lme4 model; used for validation |
| `b2.rds` | Maximal model: adds item random effects and varying slopes for `test_time × condition` (items) and `concept × test_type × test_time` (participants) |
| `b2b.rds` | As `b2`, with Force Concept Inventory score (`fci_score_pre_z`) added as an additional covariate |
| `b_fit_agg.rds` | Aggregated binomial version of the minimal model fitted to cell-level summary data; mirrors the Ipek's's data structure for direct comparison |

## Figures

| File | Contents |
|------|---------|
| `concept1_rain.png` | Raincloud plot of scores for Concept 1 |
| `concept2_rain.png` | Raincloud plot of scores for Concept 2 |
| `item_difficulty.png` | Item difficulty plot across timepoints |
| `ppreds_all.png` | Posterior predictive distributions across conditions |
| `ppreds_contrasts.png` | Posterior contrasts between conditions |

## Dependencies

This project uses [`renv`](https://rstudio.github.io/renv/) for package management.
To restore the package library:

```r
# Install renv if needed
install.packages("renv")

# Restore the project library
renv::restore()
```

Key packages include `brms`, `cmdstanr`, `tidybayes`, `tidyverse`, and `ggdist`.
See `renv.lock` for the full package manifest.

---



















# Basic components of the workflow

- [renv()](https://rstudio.github.io/renv/articles/renv.html) to manage R package versions
- [git](https://git-scm.com/book/en/v2/Getting-Started-About-Version-Control) for version control
- [GitHub](https://github.com/) for collaborating and sharing coding
- The [Tidyverse](https://www.tidyverse.org/) ecosystem for data wrangling and visualisation 
- [brms](https://paul-buerkner.github.io/brms/) for building Bayesian regression models
- The [papaja()](https://frederikaust.com/papaja_man/) package for writing reproducible manuscripts

# What's the easiest way to access the project?

If you want to see and work with the code, then:

1. Clone the project or download the ZIP file from github (https://github.com/sven-panis/Interference_paradigms) to your local machine.

2. Open the Interference_paradigms.Rproj file and renv() will automatically bootstrap itself.

3. renv() will then ask if you want use renv::restore() to install all of the packages. Say yes.

4. At this point, you can use the project with the same package versions that were stored in the renv.lock file.

# Organization of files and folders

## files

At the top level, there are several files.

- There is one R project file:

**Interference_paradigms.Rproj**. 

- There is one R markdown file:

**install_packages.Rmd**. This file is used to initially install packages. You can use renv instead of this file.

- There is one renv.lock file

**renv.lock**. This plain text file is produced by renv() and records all package versions.



## folders

There are also several folders: 

**/manuscript/**

This is where the manuscript .qmd file and .pdf files are stored, along with the .bib files that contain references. 
For more information on using Quarto for manuscripts, see the [Quarto guide](https://quarto.org/docs/guide/)

  * manuscript.qmd
  * manuscript.pdf
  * r-references.bib (BibTex entries for R and packages)
  * refs_manuscript.bib (BibTeX entries used in the manuscript)

The /Suppl_material/ subfolder contains the .qmd and .pdf files for the Supplemental Material, a .bib file (refs_suppl_material.bib) and Supplementary Figure 1 (Plot_paradigms.png).

**/exp1_stroop_soa/**

This folder contains 3 folders (data, figures, models) and 4 files (wrangle_exp1.qmd, model_exp1.qmd, effects_exp1.qmd, custom_functions_exp1.R).

**/exp2_stroop_deadline/**

This folder contains 3 folders (data, figures, models) and 4 files (wrangle_exp2.qmd, model_exp2.qmd, effects_exp2.qmd, custom_functions_exp2.R).

**/exp3_stroop_spatial/**

This folder contains 3 folders (data, figures, models) and 4 files (wrangle_exp3.qmd, model_exp3.qmd, effects_exp3.qmd, custom_functions_exp3.R).

**/exp4_simon/**

This folder contains 3 folders (data, figures, models) and 4 files (wrangle_exp4.qmd, model_exp4.qmd, effects_exp4.qmd, custom_functions_exp4.R).

**/exp5_stroop_soa2/**

This folder contains 3 folders (data, figures, models) and 4 files (wrangle_exp5.qmd, model_exp5.qmd, effects_exp5.qmd, custom_functions_exp5.R).

**/renv/**

This folder contains the typical renv files and folders.

**/Tutorial_1_descriptive_stats/**

This folder contains three subfolders:

* The /data/ subfolder contains the original data file of Panis and Schmidt (2016), the wrangled data file, the input files for modeling, and an .Rdata file with the descriptive statistics.
* The /figures/ subfolder contains 12 figures (outputs from Tutorial_1a.Rmd and Tutorial_1b.Rmd)
* The /tables/ subfolder contains a .csv file used to create Table 3.

**/Tutorial_2_Bayesian/**

This folder contains three subfolders:

* The /figures/ subfolder contains various figures (outputs from Tutorial_2a.Rmd and Tutorial_2b.Rmd)
* The /models/ subfolder contains the fitted hazard and conditional accuracy models.
* The /tables/ subfolder contains various .csv files used to create Tables.

**/Tutorial_3_Frequentist/**

This folder contains two .RData files (frequentist models) and 2 Figures (comparing the Bayesian and Frequentist parameter estimates from hazard or conditional accuracy models).

**/Tutorial_4_planning/**

This folder contains three subfolders:

* The /data/ subfolder contains various .csv files (created in Tutorial_4.Rmd).
* The /figures/ subfolder contains various figures (outputs from Tutorial_4.Rmd) and 2 subfolders (sim1 and sim2) containing figures.
* The /models/ subfolder contains a fitted model (see Tutorial_4.Rmd).

