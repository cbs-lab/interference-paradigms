# Interference_paradigms

**Authors:** Sven Panis and Richard Ramsey

## Overview

This project contains the data processing and analysis workflow for our study on the temporal dynamics of  
the conflict (congruency/compatibility) effect studied in Stroop, (accessory) Simon, (accessory) spatial 
Stroop, and flanker tasks, and the global suppression effect in the stop-signal task. We manipulated the 
stimulus-onset-asynchrony (SOA) between relevant and irrelevant information onset, and used EHA/SAT to analyse 
the RT/accuracy data. Distributional results show that (a) the conflict effect emerges time-locked to 
irrelevant feature onset, reaches a peak in about 100 ms, and then declines and reverses into a negative 
congruency/compatibility effect in each conflict tasks (Stroop, spatial Stroop, Simon, flanker), and (b) premature response 
activation triggered by spatial information is resolved by a selective suppression process. In the stop-signal 
task, we measured a stable estimate of the stop-signal response time without relying on conventional race-model
fitting.

## Workflow components

- [renv()](https://rstudio.github.io/renv/articles/renv.html) to manage R package versions
- [git](https://git-scm.com/book/en/v2/Getting-Started-About-Version-Control) for version control
- [GitHub](https://github.com/) for collaborating and sharing coding
- The [Tidyverse](https://www.tidyverse.org/) ecosystem for data wrangling and visualisation 
- [brms](https://paul-buerkner.github.io/brms/) for building Bayesian regression models
- The [papaja()](https://frederikaust.com/papaja_man/) package for writing reproducible manuscripts

## Getting started

1. Clone or download the repository to your local machine.
2. Open `Interference_paradigms.Rproj` — renv will automatically bootstrap itself.
3. Run `renv::restore()` and answer yes to install all packages at the recorded versions. After this you can use the 
   project with the same package versions that were stored in the renv.lock file.
4. Run the `.qmd` scripts in order for each Experiment (see Analysis pipeline below).

## Data availability

Raw data are available via this GitHub repo; fitted model objects via the
OSF. They can be downloaded when running `effects_expX.qmd`.

## Repository structure

Subfolders are shown only for Experiment 1A.

```
interference_paradigms/
├── Interference_paradigms.Rproj        # R project file
├── exp1_stroop_soa                     # folder for Experiment 1A
│   ├── wrangle_exp1.qmd                # Data wrangling and cleaning pipeline for Experiment 1A
│   ├── models_exp1.qmd                 # Bayesian multilevel model fitting (brms) for Experiment 1A
│   ├── effects_exp1.qmd                # Posterior inference and visualisation for Experiment 1A
│   ├── custom_functions_exp1.qmd       # Helper functions from Panis & Ramsey (2026) for Experiment 1A. 
                                          (The plotting function uses different variable names for each Experiment.)
│   ├── data/                           # Raw data files for Experiment 1A
│   ├── figures/                        # Figures created for Experiment 1A
│   ├── models/                         # Model files for Experiment 1A (empty as our model files are stored on OSF)
├── exp2_stroop_deadline                # folder for Experiment 1B
├── exp3_stroop_spatial                 # folder for Experiment 2
├── exp4_simon                          # folder for Experiment 3
├── exp5_stroop_soa2                    # folder for Experiment 1C
├── exp6_stopsignal                     # folder for Experiment 5
├── exp7_flanker                        # folder for Experiment 4
├── manuscript                          # folder for manuscript
│   ├── manuscript.qmd                  # quarto file for rendering to manuscript pdf file
│   ├── references.bib                  # bibtex entries
│   ├── apa.csl                         # 
│   ├── text_helpers_all.R              # helper functions to extract numbers from files into manuscript
│   ├── suppl_material/                 # folder for supplementary materials
│   │   ├── suppl_material.qmd          # quarto file for rendering to suppl. materials pdf file
│   │   ├── suppl_material.bib          # bibtex entries
│   │   ├── apa.csl                     # 
│   ├── figures/                        # 
│   │   ├── create_design_figure.qmd    # code to create Figure 1
│   │   ├── trial_structure_figure.png  # Figure 1
├── renv/                               # renv infrastructure
├── renv.lock                           # Package version lockfile 
├── LICENSE                             #  
├── README.md                           # 
├── .gitignore                          #  
├── _quarto.yml                         # 
├── .Rprofile                           # 
├── .Rhistory                           # 
└── docs                                # documents created for building manuscript pdf
```

## Analysis pipeline

For each Experiment X (1 to 7 is the chronological order), run scripts in this order (script 2 can be skipped):

1. **`wrangle_expX.qmd`** — Loads and wrangles raw data, applies exclusions, and produces some plots and files.
   Uses the "custom_functions_expX.R" file containing helper functions to facilitate data wrangling.
 
2. **`models_expX.qmd`** — Fits Bayesian multilevel models using
   brms. Fitted model objects are saved to OSF and can be downloaded in the next file, so the user does 
   not need to refit the models.

3. **`effects_expX.qmd`** — Loads the fitted model objects after downloading from OSF. Derives posterior
   estimates, condition contrasts, and visualisations. 

## Dependencies

This project uses [`renv`](https://rstudio.github.io/renv/) for package management.
To restore the package library:

```r
# Install renv if needed
install.packages("renv")

# Restore the project library
renv::restore()
```

Key packages include `brms`, `cmdstanr`, `tidybayes`, `tidyverse`, and `bayesplot`.
See `renv.lock` for the full package manifest.

---