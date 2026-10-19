#!/usr/bin/env Rscript

# Load libraries
library(tidyverse)
library(brms)
library(cmdstanr)


# Set global options
options(mc.cores = 4)
#Sys.setenv(LOCAL_CPPFLAGS = '-march=native') # CPU optimization

# Generate dataset
data <- read_csv(file="/cluster/home/spanis/dataforeuler_stroop_spatial_full_ca.csv", col_names=F)

cat("Data loaded.\n")

data <- data %>% 
  rename(pid=X1,acc=X2,comp=X3,soa=X4,timebin=X5) %>%
  mutate(timebin = factor(timebin, levels=c(1:12)),
         comp = factor(comp, levels=c(1,2)),
         soa = factor(soa, levels = c(1,2,3,4,5)),
         pid = factor(pid, levels = c(1:20)))

# Define the model (adjust complexity as needed for your use case)
formula = bf(
  acc ~  0 + timebin:comp:soa + (0 + timebin:comp:soa | pid)
)

# Set priors
priors <- c(
  set_prior("student_t(7.61,0,1.57)", class = "b"),
  set_prior("normal(0, 0.5)", class = "sd"),
  set_prior("lkj(2)", class = "cor") 
)

# Record start time
start_time <- Sys.time()

# Fit the model
fit <- brm(
  formula = formula,
  data = data,
  family = bernoulli(link="logit"),
  prior = priors,
  chains = 4,
  cores = 4,
  threads = 30,
  save_pars = save_pars(all=TRUE),
  backend = "cmdstanr",
  iter = 3000,
  warmup = 1000,
  control = list(adapt_delta = 0.999,
                       step_size = 0.04,
                       max_treedepth = 12),
  init = "0",
  seed = 123,
  refresh = 0  # Suppress output
  #silent = 2    # Suppress warnings
)

cat("Model fitted./n")

# Record end time
  end_time <- Sys.time()
  wall_time <- as.numeric(difftime(end_time, start_time, units = "mins"))

# Save the model output
model_file <- paste0("/cluster/home/spanis/camodel_stroop_spatial_full2.rds")
saveRDS(fit, file = model_file)

# Save wall time
timeinfo <- tibble(time = wall_time)
output_file <- paste0("/cluster/home/spanis/walltime_camodel_stroop_spatial_full2.csv")
write_csv(timeinfo, output_file)





