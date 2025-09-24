# Interference_paradigms

The timing of the onset of interference in Stroop, (accessory) Simon, (accessory) spatial Stroop, and flanker tasks is studied
by manipulating the stimulus-onset-asynchrony (SOA) between relevant and irrelevant information onset.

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

