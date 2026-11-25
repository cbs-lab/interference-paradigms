# interference_paradigms

**Authors:** Sven Panis and Richard Ramsey

## Overview

This project contains the data processing and analysis workflow for our study on the temporal dynamics of the conflict (congruency/compatibility) effect studied in Stroop, (accessory) Simon, (accessory) spatial Stroop, and flanker tasks, and the global suppression effect in the stop-signal task. 
We manipulated the stimulus-onset-asynchrony (SOA) between relevant and irrelevant information onset (stop-signal delay in the stop-signal task), and used EHA/SAT to analyse the RT/accuracy data and study the shape of the temporal conflict-effect profiles (Panis & Ramsey, 2026). 

## Workflow components

- [renv()](https://rstudio.github.io/renv/articles/renv.html) to manage R package versions
- [git](https://git-scm.com/book/en/v2/Getting-Started-About-Version-Control) for version control
- [GitHub](https://github.com/) for collaborating and sharing coding
- The [Tidyverse](https://www.tidyverse.org/) ecosystem for data wrangling and visualisation 
- [brms](https://paul-buerkner.github.io/brms/) for building Bayesian regression models
- The [quarto-preprint](https://github.com/mvuorre/quarto-preprint) extension to Quarto for writing reproducible manuscripts

## Getting started

1. Clone the repository to your local machine, or download the ZIP file.
2. Open `Interference_paradigms.Rproj` — renv will automatically bootstrap itself.
3. Run `renv::restore()` and answer yes to install all packages at the recorded versions. After this you can use the 
   project with the same package versions that were stored in the renv.lock file.
4. Run the `.qmd` scripts in order for each Experiment (see Analysis pipeline below).

## Data availability

Raw data and experiment scripts are available via this GitHub repo; fitted model objects via the
OSF. They can be downloaded when running `effects_expX.qmd`. See below.

## Repository structure

Note: Subfolders are shown only for Experiment 1A.

```
interference_paradigms/
├── Interference_paradigms.Rproj        # R project file
├── exp1_stroop_soa/                    # folder for Experiment 1A
│   ├── wrangle_exp1.qmd                # Data wrangling and descriptive statistics pipeline for Experiment 1A
│   ├── models_exp1.qmd                 # Bayesian multilevel model fitting (brms) for Experiment 1A
│   ├── effects_exp1.qmd                # Posterior inference and visualisation pipeline for Experiment 1A
│   ├── custom_functions_exp1.qmd       # Helper functions from Panis & Ramsey (2026) for Experiment 1A. 
                                          (The plotting function uses different variable names for each Experiment.)
│   ├── data/                           # Raw data files for Experiment 1A and a codebook
│   ├── figures/                        # Figures created for Experiment 1A
│   ├── models/                         # Modeling input files, and bash and R scripts for running the model(s) using HPC
│   ├── experiment_script/              # Matlab file for Experiment 1A (requires PsychToolbox)
├── exp2_stroop_deadline/               # folder for Experiment 1B
├── exp3_stroop_spatial/                # folder for Experiment 2
├── exp4_simon/                         # folder for Experiment 3
├── exp5_stroop_soa2/                   # folder for Experiment 1C
├── exp6_stopsignal/                    # folder for Experiment 5
├── exp7_flanker/                       # folder for Experiment 4
├── manuscript/                         # folder for manuscript
│   ├── manuscript.qmd                  # quarto file for rendering to manuscript.pdf file (see docs/)
│   ├── references.bib                  # bibtex entries
│   ├── apa.csl                         # 
│   ├── section-wordcount.lua           # code to count the number of words in different sections 
│   ├── text_helpers_all.R              # helper functions to extract numbers from files into manuscript
│   ├── figures/                        # 
│   │   ├── create_rqs_figure.qmd       # code to create Figure 1
│   │   ├── predicted_patterns.png      # Figure 1
│   │   ├── create_design_figure.qmd    # code to create Figure 2
│   │   ├── trial_structure_figure.png  # Figure 2
│   │   ├── create_multipanel_deltahazard.qmd   # code to create Figure 3
│   │   ├── delta_hazard_all_exps.png           # Figure 3
│   │   ├── create_multipanel_ca.qmd            # code to create Figure 4
│   │   ├── ca_negSOA_exp2_exp3.png             # Figure 4
│   ├── suppl_material/                 # folder for supplementary materials
│   │   ├── suppl_material.qmd          # quarto file for rendering to suppl. materials pdf file (see docs/)
│   │   ├── suppl_material.bib          # bibtex entries
│   │   ├── apa.csl                     # 
│   │   ├── figures/                    # code for Supplementary Figure 1, Supplementary Figure 1
├── renv/                               # renv infrastructure
├── renv.lock                           # Package version lockfile 
├── LICENSE                             #  
├── README.md                           # 
├── .gitignore                          #  
├── _quarto.yml                         # 
├── .Rprofile                           # 
├── .Rhistory                           # 
└── docs/                               # documents created, including manuscript.pdf and suppl_material.pdf
```

## Analysis pipeline

For each expX (X = 1 to 7 is the chronological order), run scripts in the following order (script 2 can be skipped).
Note that "Experiment Y" (Y = 1A, 1B, 1C, 2, 3, 4, or 5) refers to the Experiment's label as used in the manuscript and 
suppemental material.
exp1 = Experiment 1A (Stroop-soa1)
exp2 = Experiment 1B (Stroop-deadline)
exp3 = Experiment 2 (spatial Stroop)
exp4 = Experiment 3 (Simon task)
exp5 = Experiment 1C (stroop-soa2)
exp6 = Experiment 5 (stop-signal task)
exp7 = Experiment 4 (flanker task)


1. **`wrangle_expX.qmd`** — Loads and wrangles raw data, applies exclusions, calculates life tables and sample-based delta-hazard 
   and delta-quantile plots, and produces some plots and files.
   Uses the "custom_functions_expX.R" file containing helper functions from Panis & Ramsey (2026) to facilitate data wrangling.
   Inputs:  a) raw data files from folder data/
            b) source(custom_functions_expX.R)
   Outputs: a) Plot of descriptive (hazard, survivor, and conditional accuracy) functions for each participant and for
               data aggregated across participants, in folder figures/
            b) two csv files (inputfile_hazard_modeling and inputfile_ca_modeling) in folder models/
            c) plot of the means (RT and error rate) in folder figures/
            d) delta(-quantile) plots for each participant and averaged across participants, in folder figures/
            e) delta-hazard plot for data aggregated across participants, in folder figures/
            f) delta_hazard_empirical_expX.rds: sample-based delta-hazard values, in folder data/
            g) combined_delta_expX.rds: sample-based delta-quantile and delta-hazard values, in folder data/ -> Supplementary Figure 1
            h) delta_plots_combined.png: sample-based delta-quantile and delta-hazard plots, in folder figures/
            i) delta_hazard_xxx_subj.png: sample-based delta-hazard plots per participant, in folder figures/
            j) For Stroop tasks: delta_hazard_xxx_components.png: sample-based delta-hazard plots for the facilitation and 
               interference effect components of the Stroop conflict effect for data aggregated across participants, in folder figures/
            
            
2. **`models_expX.qmd`** — Prepares and saves the data files used for fitting Bayesian multilevel models using
   brms. Fitted model objects are stored on the OSF and can be downloaded in the next file, so the user does 
   not need to refit the models. Note that we used the High-Performance Cluster at ETH Zürich, named Euler.
   Inputs:  a) inputfile_hazard_modeling, from folder models/ 
            b) inputfile_ca_modeling (for Experiments 2 and 3 in ms.), from folder models/
   Outputs: a) dataforeuler_xxxx_full.csv, in folder models/
            b) dataforeuler_xxxx_full_ca.csv (for Experiments 2 and 3 in ms.), in folder models/
            
   The Shell and R scripts we used to run the model on Euler are also available in folder models/.

3. **`effects_expX.qmd`** — Loads the fitted model objects from OSF. Derives posterior
   estimates, per-SOA and SOA-difference contrasts, and visualisations. 
   Inputs: a) .rds file from OSF containing the hazard model object
           b) .rds file from OSF containing the conditional accuracy model object (for Experiments 2 and 3 in ms.)
           c) delta_hazard_empirical_expX.rds, from folder data/
   Outputs: a) posterior_distr_expX.png: a plot of the draws from the posterior distribution for each population-level parameter
            b) predicted_hazard_expX.png: a plot of the predicted hazard function for the average participant in each experimental condtion
            c) pred_hazard_first6subj_expX.png: predicted hazard function in each condition for the first six participants
            d) table_xxxx_80_90.csv: per-SOA contrasts, in folder tables/
            e) table_xxxx_soas_80_90.csv: SOA-difference contrasts, in tables/
            f) examples_expX.csv: Table with critical, preregistered contrasts, in tables/
            g) tabl_xxxxx_pid_80_90.csv: subject-specific per-SOA contrasts, in tables/
            h) model_delta_hazard_expX_90CI.png: model-based delta-hazard plot, in figures/
            i) model_delta_hazard_soa_expX_80_90CI.png: plot of the SOA-difference contrasts, in figures/
            j) delta_hazard_empirical_vs_model_expX.png: plot of sample- and model-based delta-hazard plots, in figures/
            k) delta_panels.rds (to create a row in Figure 3 in the manuscript), in figures/
            l) ca_panels.rds (for Experiments 2 and 3; to create Figure 4 in the ms.)

## Dependencies

This project uses [`renv`](https://rstudio.github.io/renv/) for package management.
To restore the package library:

```r
# Install renv if needed
install.packages("renv")

# Restore the project library
renv::restore()
```

Depending on your system setup, running `renv::restore()` might generate an error for some package and stop. 
In that case, simply install the necessary packages manually using renv::install(packagename).
The first setup section of each code file lists the necessary packages to run the code in that file.

Key packages include `brms`, `cmdstanr`, `tidybayes`, `tidyverse`, and `bayesplot`.
See `renv.lock` for the full package manifest.

---