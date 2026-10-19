#!/usr/bin/env Rscript

# Load libraries
library(tidyverse)
library(brms)
library(cmdstanr)


# Set global options
options(mc.cores = 4)
#Sys.setenv(LOCAL_CPPFLAGS = '-march=native') # CPU optimization

# Generate dataset
data <- read_csv(file="/cluster/home/spanis/dataforeuler_stroop_deadline_full.csv", col_names=F)

cat("Data loaded.\n")

data <- data %>% 
  rename(pid=X1,event=X2,prime=X3,deadline=X4,timebin=X5) %>%
  mutate(timebin = factor(timebin, levels=c(5:16)),
         prime = factor(prime, levels=c(1,2,3)),
         deadline = factor(deadline, levels = c(1,2,3)),
         pid = factor(pid, levels = c(1:20)))

# Define the model (adjust complexity as needed for your use case)
formula = bf(
  event ~  0 + timebin:prime:deadline + (0 + timebin:prime:deadline | pid)
)

# Set priors
priors <- c(
  set_prior("skew_normal(-1,1,-2)", class = "b"),
  set_prior("normal(0, 0.5)", class = "sd"),
  set_prior("lkj(2)", class = "cor") 
)

# Record start time
start_time <- Sys.time()

# Fit the model
fit <- brm(
  formula = formula,
  data = data,
  family = bernoulli(link="cloglog"),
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
model_file <- paste0("/cluster/home/spanis/model_stroop_deadline_full.rds")
saveRDS(fit, file = model_file)

# Save wall time
timeinfo <- tibble(time = wall_time)
output_file <- paste0("/cluster/home/spanis/walltime_model_stroop_deadline_full.csv")
write_csv(timeinfo, output_file)





