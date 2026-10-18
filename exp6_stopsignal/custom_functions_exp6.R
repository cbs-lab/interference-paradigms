# function censor creates censored observations and discrete response times (drt), 
# given a user-defined censoring time (timeout) and bin width in ms
censor <- function(df, timeout, bin_width){
  
  #if(!(timeout %% bin_width == 0)){
  #  return("The censoring time must be a multiple of the bin width!")
  #}
  if(timeout < 0 | bin_width < 0){
    return("Both timeout and bin_width must be larger than 0!")
  }
  df %>% dplyr::mutate(right_censored = 0,
                       # censored response times
                       rtc = ifelse(rt > timeout, timeout, rt) %>% round(digits=2),
                       # 1 = right censored observation, 0 = observed rt
                       right_censored = ifelse(rtc == timeout,1,right_censored), 
                       # drt = discrete RT or time bin rank
                       drt = ceiling(rtc/bin_width), 
                       # save both user-defined parameters for plotting
                       cens_time = timeout, 
                       bin_width = bin_width) 
}

# function ptb creates a person-trial-bin oriented data set
ptb <- function(df){
  df %>% tidyr::uncount(weights = drt) %>% # create drt rows per trial
    group_by(trial) %>% 
    dplyr::mutate(period = 1:n()) %>% # create time bin (or time period) ranks within each trial
    dplyr::mutate(event = if_else(period == max(period) & right_censored == 0, 1, 0)) %>% 
    # event = 1 indicates response occurrence
    ungroup()
}

# function setup_lt sets up a life table for each level of condition (1 independent variable)
setup_lt <- function(ptb){
  ptb %>% dplyr::mutate(event = str_c("event", event)) %>%
    group_by(condition,period) %>% 
    dplyr::count(event) %>% 
    ungroup() %>% 
    pivot_wider(names_from = event,
                values_from = n) %>% 
    # replace NA with 0
    dplyr::mutate(event0 = ifelse(is.na(event0),0,event0), 
                  event1 = ifelse(is.na(event1),0,event1),
                  # define the risk set
                  risk_set = event0 + event1) %>% 
    # calculate hazard estimate
    dplyr::mutate(hazard = (event1 / risk_set) %>% round(digits = 3)) %>% 
    # standard error for hazard, probability mass, and se for P(t)
    dplyr::mutate(se_haz = sqrt((hazard * (1 - hazard)) / risk_set) %>% round(digits = 4), 
                  pmass = event1/max(risk_set),
                  se_pmass = sqrt((pmass * (1 - pmass)) / max(risk_set))) %>% 
    dplyr::group_by(condition) %>%
    # calculate survival estimate (Greenwood's (1926) approximation) and se of S(t)
    dplyr::mutate(survival = (cumprod(1-hazard)) %>% round(digits = 4), 
                  term     = (cumsum(hazard / (risk_set * (1 - hazard)))) %>% round(digits = 7), 
                  se_surv  = (survival * sqrt(term)) %>% round(digits = 5)) %>% 
    ungroup()
}

# function calc_ca calculates the conditional accuracies 
calc_ca <- function(df){
  df %>% filter(right_censored==0) %>%
    dplyr::group_by(condition,drt,cens_time,bin_width) %>%
    dplyr::summarize(ca = mean(acc) %>% round(digits = 2),
                     n = n(),
                     .groups = 'drop') %>%
    ungroup() %>%
    dplyr::mutate(period = drt,
                  se_ca = sqrt((ca * (1-ca)) / n) %>% round(digits = 3)) %>%
    select(-drt)
}

# function join_lt_ca joins the conditional accuracies to the life tables
join_lt_ca <- function(df1,df2){df1 %>% 
    left_join(df2, join_by(condition,period)) %>%
    select(condition,period,event1,risk_set,hazard,se_haz,survival,se_surv, 
           ca,se_ca,pmass,se_pmass,bin_width,cens_time,event0,term,n)  
}

# function extract_median is used to extract the S(t).50 quantiles 
# (i.e., the estimated median RTs) when plotting the data
extract_median <- function(df){
  above_pct50 <- df %>% 
    group_by(condition) %>%
    filter(survival >= .5) %>% 
    slice(n()) %>% # take last row
    select(condition, period_above = period, survival_above = survival)
  
  below_pct50 <- df %>% 
    group_by(condition) %>%
    filter(survival < .5) %>% 
    slice(1) %>% # take first row
    select(condition, survival_below = survival)
  
  # Explicit join on condition (rather than relying on same-length,
  # position-matched vectors) -- this matters whenever some conditions'
  # survivor functions never actually drop below .5 within the observed
  # window (e.g., strong suppression at short SSDs), since those
  # conditions simply won't appear in below_pct50 at all. Without the
  # join, R silently recycles the shorter vector, misaligning conditions
  # and producing medians computed from the wrong condition's data.
  medians <- above_pct50 %>%
    left_join(below_pct50, by = "condition") %>%
    mutate(
      median_period = ifelse(
        is.na(survival_below),
        NA_real_, # no crossing observed for this condition within the window
        period_above + ((survival_above - .5) / (survival_above - survival_below))
      )
    ) %>%
    arrange(condition) # preserve factor level order for downstream indexing
  
  pull(medians, median_period)
}

# function plot_eha plots the hazard, survivor, and ca(t) functions, 
# when there is one independent variable
plot_eha <- function(df,subj,haz_yaxis=1,first_bin_shown=1,aggregated_data=F,Nsubj=6){ 
  
  # haz_yaxis: controls the upper limit of the y-axis of the hazard plot.
  #            Recommended to set this to 1 when plotting the data of individual subjects.
  # first_bin_shown: default = 1. In case the first few bins do not contain data for any person, 
  #.           you can set first_bin_shown to another value, such as 5 (i.e., do not show the 
  #            first 4 bins in the plots).
  # aggregated_data: For a dataset with data aggregated across individuals, set to TRUE. 
  #            This only controls the title of the plots.
  # Nsubj: The number of individuals before aggregation. Only used to set the title of the plot.
  
  library(patchwork) # to combine figures
  library(RColorBrewer) # color palette 
  cutoff <- df %>% pull(cens_time) %>% max(na.rm=T)
  binsize <- df %>% pull(bin_width) %>% max(na.rm=T)
  median_period <- extract_median(df)
  n_conditions <- nlevels(df$condition)
  
  # create a data file with medians
  data_median <- c()
  for(i in 1:n_conditions){
    data_median <- append(data_median, c(median_period[i], median_period[i]))
  }
  # set up new data file to plot vertical lines indicating quantile S(t).50
  data_medians <- tibble(period = data_median,
                         survival = rep(c(.5, 0),n_conditions),
                         condition = rep(1:n_conditions, each=2))
  
  # Remove the first "first_bin_shown - 1" bins from the plots.
  df <- df %>% filter(period >= first_bin_shown)

  
  # plot the hazard functions
  p1 <- df %>%
    mutate(panel_label = "Hazard functions") %>%
    ggplot(aes(x=period, color=condition, group=condition)) +
    geom_rect(data = data.frame(xmin = -Inf, xmax = 216.5/binsize, ymin = -Inf, ymax = Inf),
              aes(xmin = xmin, xmax = xmax, ymin = ymin, ymax = ymax),
              fill = "grey50", alpha = 0.2,
              inherit.aes = FALSE) +
    geom_hline(yintercept=0, linetype=3) +
    geom_line(aes(y=hazard)) +
    geom_point(aes(y=hazard), size=1) + 
    geom_linerange(aes(ymin=hazard-se_haz, ymax=hazard+se_haz), show.legend = F) +
    scale_color_brewer(palette = "Dark2") +
    scale_x_continuous(breaks = c(first_bin_shown:(cutoff/binsize)), 
                       labels = round(c(first_bin_shown:(cutoff/binsize)*binsize)),
                       limits = c(first_bin_shown,cutoff/binsize)) +
    scale_y_continuous(limits = c(0,haz_yaxis)) +
    labs(x = "bin endpoints (ms)", y = "h(t)", color = "Condition") +
    theme(panel.grid.minor = element_blank(),
          axis.text.x = element_text(angle=90)) +
    facet_wrap(~panel_label)
  
  # plot the survivor functions
  p2 <- df %>%
    mutate(panel_label = "Survivor functions") %>%
    ggplot(aes(x=period, color=condition, group=condition)) +
    geom_rect(data = data.frame(xmin = -Inf, xmax = 216.5/binsize, ymin = -Inf, ymax = Inf),
              aes(xmin = xmin, xmax = xmax, ymin = ymin, ymax = ymax),
              fill = "grey50", alpha = 0.2,
              inherit.aes = FALSE) +
    geom_hline(yintercept=0.5, linetype=3) +
    geom_line(aes(y=survival)) +
    geom_point(aes(y=survival), size=1) +
    geom_linerange(aes(ymin=survival-se_surv, ymax=survival+se_surv), show.legend = F) +
    geom_path(aes(x=period, y=survival, 
                  color=factor(condition, levels = c(1,2,3,4,5),
                               labels = c("100 ms SSD","133 ms SSD","167 ms SSD",
                                          "200 ms SSD","no stop-signal"))),
              data = data_medians %>% mutate(panel_label = "Survivor functions"), 
              linetype = 3, show.legend = F) +
    scale_color_brewer(palette = "Dark2") +
    scale_x_continuous(breaks = c(first_bin_shown:(cutoff/binsize)), 
                       labels = round(c(first_bin_shown:(cutoff/binsize)*binsize)),
                       limits = c(first_bin_shown,cutoff/binsize)) +
    scale_y_continuous(limits = c(0,1)) +
    labs(x = "bin endpoints (ms)", y = "S(t)", color = "Condition") +
    theme(panel.grid.minor = element_blank(),
          axis.text.x = element_text(angle=90)) +
    facet_wrap(~panel_label)
  
  # plot the conditional accuracy functions
  p3 <- df %>%
    mutate(panel_label = "Conditional accuracy functions") %>%
    ggplot(aes(x=period, color=condition, group=condition)) +
    geom_rect(data = data.frame(xmin = -Inf, xmax = 216.5/binsize, ymin = -Inf, ymax = Inf),
              aes(xmin = xmin, xmax = xmax, ymin = ymin, ymax = ymax),
              fill = "grey50", alpha = 0.2,
              inherit.aes = FALSE) +
    geom_hline(yintercept=0.5, linetype=3) +
    geom_line(aes(y=ca)) +
    geom_point(aes(y=ca), size=1) +
    geom_linerange(aes(ymin=ca-se_ca, ymax=ca+se_ca), show.legend = F) +
    scale_color_brewer(palette = "Dark2") +
    scale_x_continuous(breaks = c(first_bin_shown:(cutoff/binsize)), 
                       labels = round(c(first_bin_shown:(cutoff/binsize)*binsize)),
                       limits = c(first_bin_shown,cutoff/binsize)) +
    scale_y_continuous(limits = c(0,1)) +
    labs(x = "bin endpoints (ms)", y = "ca(t)", color = "Condition") +
    theme(panel.grid.minor = element_blank(),
          axis.text.x = element_text(angle=90)) +
    facet_wrap(~panel_label)
  
  # plot the probability mass functions
  p4 <-df %>%
    ggplot(aes(x=period, color=condition, group=condition)) +
    geom_line(aes(y=pmass)) +
    geom_point(aes(y=pmass), 
               size=1) +
    geom_linerange(aes(ymin=pmass-se_pmass, ymax=pmass+se_pmass), 
                   show.legend = F) +
    scale_color_brewer(palette = "Dark2") +
    scale_x_continuous(breaks = c(first_bin_shown:(cutoff/binsize)), 
                       labels = round(c(first_bin_shown:(cutoff/binsize)*binsize)),
                       limits = c(first_bin_shown,cutoff/binsize)) +
    scale_y_continuous(limits = c(0,.5)) +
    labs(x = "bin endpoints (ms)", 
         y = "P(t)",
         color = "Condition") +
    theme(panel.grid = element_blank(),
          axis.text.x = element_text(angle=90))
  
  # create title
  if(aggregated_data){
    title = str_c("Descriptive stats for aggregated data (N = ", Nsubj,")")
  } else {
    title = str_c("Descriptive stats for subject ", subj)
  }
  
  # patchwork the plots
  p1_theme <- p1 + theme(legend.position = "none")
  p2_theme <- p2 + theme(legend.position = "none")
   
  (p1_theme / p2_theme / p3) + 
    #plot_annotation(title = title) +
    plot_layout(guides = "collect",  axes = "collect_x") & 
    theme(legend.position = "bottom")
}

# function setup_lt_2IV sets up life tables for 2 independent variables
setup_lt_2IV <- function(ptb){
  
  ptb %>% 
    dplyr::mutate(event = str_c("event", event)) %>%
    dplyr::group_by(condition1,condition2,period) %>% 
    dplyr::count(event) %>% 
    ungroup() %>% 
    pivot_wider(names_from = event,
                values_from = n) %>% 
    dplyr::mutate(event0 = ifelse(is.na(event0),0,event0),
                  event1 = ifelse(is.na(event1),0,event1),
                  risk_set = event0 + event1) %>% 
    dplyr::mutate(hazard = (event1 / risk_set) %>% round(digits = 3)) %>% 
    dplyr::mutate(se_haz = sqrt((hazard * (1 - hazard)) / risk_set) %>% round(digits = 4),
                  pmass = event1/max(risk_set),
                  se_pmass = sqrt((pmass * (1 - pmass)) / max(risk_set))) %>% 
    dplyr::group_by(condition1,condition2) %>%
    dplyr::mutate(survival = (cumprod(1-hazard)) %>% round(digits = 4), 
                  term     = (cumsum(hazard / (risk_set * (1 - hazard)))) %>% round(digits = 7), 
                  se_surv  = (survival * sqrt(term)) %>% round(digits = 5)  ) %>%
    ungroup() 
}

# function calc_ca_2IV calculates the conditional accuracies for 2 IVs
calc_ca_2IV <- function(df){
  df %>% 
    filter(right_censored==0) %>%
    group_by(condition1,condition2,drt,cens_time,bin_width) %>%
    dplyr::summarize(ca = mean(acc) %>% round(digits = 2),
                     n = n(),
                     .groups = 'drop') %>%
    ungroup() %>%
    mutate(period = drt,
           se_ca = sqrt((ca * (1-ca)) / n) %>% round(digits = 3)) %>%
    select(-drt)
}

# function join_lt_ca_2IV joins the conditional accuracies to the life tables 
# when there are two independent variables
join_lt_ca_2IV <- function(df1,df2){df1 %>% 
    left_join(df2, join_by(condition1,condition2,period))}

# function extract_median_2IV is used to extract the S(t).50 quantiles 
# when there are two independent variables
extract_median_2IV <- function(df){
  above_pct50 <- df %>% 
    group_by(condition1,condition2) %>%
    filter(survival >= .5) %>% 
    slice(n()) # take last row
  below_pct50 <- df %>% 
    group_by(condition1,condition2) %>%
    filter(survival < .5) %>% 
    slice(1) # take first row
  # pull period above
  period_above <- pull(above_pct50, period)
  # pull survivor function values
  survival_above <- pull(above_pct50, survival)
  survival_below <- pull(below_pct50, survival)
  # estimate median by interpolation
  median_period <- period_above+((survival_above-.5)/(survival_above-survival_below))*((period_above+1)-period_above)
}

# function plot_eha_2IV plots the hazard, survivor, and ca(t) functions, 
# when there are two independent variables. 
plot_eha_2IV <- function(df,subj,haz_yaxis=1,first_bin_shown=1,aggregated_data=F,Nsubj=6){
  
  # see plot_eha() for more information on the parameters.
  library(patchwork)
  #library(RColorBrewer)
  
  # Custom color palette for congruency conditions
  # neutral = grey, congruent = green, incongruent = red
  cbPalette <- c("#999999", "#009E73", "#D55E00")
  
  cutoff <- df %>% pull(cens_time) %>% max(na.rm=T)
  binsize <- df %>% pull(bin_width) %>% max(na.rm=T)
  median_period <- extract_median_2IV(df)
  n_iv1 <- nlevels(df$condition1) 
  n_iv2 <- nlevels(df$condition2) 
  n_conditions <- n_iv1*n_iv2
  
  data_median <- c()
  for(i in 1:n_conditions){
    data_median <- append(data_median, c(median_period[i], median_period[i]))
  }
  # Create correctly named factors (here: soa and congruency) and 
  # specify the same levels and labels as above
  data_medians <- tibble(period= data_median,
                         survival = rep(c(.5, 0),n_conditions),
                         congruency =  factor(rep(rep(1:n_iv2, each=2), n_iv1),
                                              levels=c(1:3),
                                              labels=c("neutral","congruent","incongruent")),
                         soa = factor(rep(1:n_iv1, each=2*n_iv2),
                                      levels=c(1:4),
                                      labels=c("0 ms", "-50 ms", "-100 ms","-200 ms")))
  
  # Remove the first "first_bin_shown - 1" bins from the plots.
  df <- df %>% filter(period >= first_bin_shown)
  
  # create dataframe with x-intercepts per soa for plotting vertical lines
  anno <- data.frame(soa = factor(c(1,2,3,4), 
                                  levels=c(1:4),
                                  labels=c("0 ms", "-50 ms", "-100 ms","-200 ms")),
                     xint = c(14,12,10,6),
                     xint2 = 12) 
  
  # plot the hazard functions
  p1 <-df %>% 
    mutate(soa = condition1,       # Create correctly named factor (here: soa)
           congruency = condition2) %>%  # Create correctly named factor (here: congruency)
    ggplot(aes(x=period, color=congruency, group=congruency)) + # Apply correctly named factor
    geom_line(aes(y=hazard)) +
    geom_point(aes(y=hazard), 
               size=1) + 
    geom_linerange(aes(ymin=hazard-se_haz, ymax=hazard+se_haz), 
                   show.legend = F) +
    #scale_color_brewer(palette = "Dark2") +
    scale_color_manual(values = cbPalette) +
    scale_x_continuous(breaks = c(first_bin_shown:(cutoff/binsize)), 
                       labels = c(first_bin_shown:(cutoff/binsize)*binsize),
                       limits = c(first_bin_shown,cutoff/binsize)) +
    scale_y_continuous(limits = c(0,haz_yaxis)) +
    #geom_vline(data = anno,
    #           aes(xintercept = xint, group = soa)) +
    #geom_vline(data = anno,
    #           aes(xintercept = xint2, group = soa),linetype = 2) +
    labs(x = "time bin (upper bound in ms)", 
         y = "h(t)", 
         color = "Congruency") +
    theme(panel.grid = element_blank(),
          axis.text.x = element_text(angle=90)) +
    facet_wrap(~soa,nrow=1,ncol=4) # Apply correctly named factor  
  
  # plot the survivor functions
  p2 <-df %>%
    mutate(soa = condition1,      # Create correctly named factor
           congruency = condition2) %>% # Create correctly named factor
    ggplot(aes(x=period, color=congruency, group=congruency)) + # Apply correctly named factor
    geom_line(aes(y=survival)) +
    geom_point(aes(y=survival), 
               size=1) +
    geom_linerange(aes(ymin=survival-se_surv, ymax=survival+se_surv), 
                   show.legend = F) +
    # add vertical lines to indicate the estimated median RTs with geom_path()
    geom_path(aes(x=period, y=survival),
              data = data_medians, 
              linetype = 3, 
              show.legend = F) +
    #scale_color_brewer(palette = "Dark2") +
    scale_color_manual(values = cbPalette) +
    scale_x_continuous(breaks = c(first_bin_shown:(cutoff/binsize)), 
                       labels = c(first_bin_shown:(cutoff/binsize)*binsize),
                       limits = c(first_bin_shown,cutoff/binsize)) +
    scale_y_continuous(limits = c(0,1)) +
    #geom_vline(data = anno,
    #           aes(xintercept = xint, group = soa)) +
    #geom_vline(data = anno,
    #           aes(xintercept = xint2, group = soa),linetype = 2) +
    labs(x = "time bin (upper bound in ms)", 
         y = "S(t)",
         color = "Congruency") +
    theme(panel.grid = element_blank(),
          axis.text.x = element_text(angle=90)) +
    facet_wrap(~soa,nrow=1,ncol=4) # Apply correctly named factor
  
  # plot the conditional accuracy functions
  p3 <-df %>%
    mutate(soa = condition1,       # Create correctly named factor
           congruency = condition2) %>%  # Create correctly named factor
    ggplot(aes(x=period, color=congruency, group=congruency)) + # Apply correctly named factor
    geom_line(aes(y=ca)) +
    geom_point(aes(y=ca), 
               size=1) +
    geom_linerange(aes(ymin=ca-se_ca, ymax=ca+se_ca), 
                   show.legend = F) +
    #scale_color_brewer(palette = "Dark2") +
    scale_color_manual(values = cbPalette) +
    scale_x_continuous(breaks = c(first_bin_shown:(cutoff/binsize)), 
                       labels = c(first_bin_shown:(cutoff/binsize)*binsize),
                       limits = c(first_bin_shown,cutoff/binsize)) +
    scale_y_continuous(limits = c(0,1)) +
    #geom_vline(data = anno,
    #           aes(xintercept = xint, group = soa)) +
    #geom_vline(data = anno,
    #           aes(xintercept = xint2, group = soa),linetype = 2) +
    labs(x = "time bin (upper bound in ms)", 
         y = "ca(t)",
         color = "Congruency") +
    theme(panel.grid = element_blank(),
          axis.text.x = element_text(angle=90)) +
    facet_wrap(~soa,nrow=1,ncol=4) # Apply correctly named factor
  
  # plot the probability mass functions
  p4 <-df %>%
    mutate(soa = condition1,       # Create correctly named factor
           congruency = condition2) %>%  # Create correctly named factor
    ggplot(aes(x=period, color=congruency, group=congruency)) + # Apply correctly named factor
    geom_line(aes(y=pmass)) +
    geom_point(aes(y=pmass), 
               size=1) +
    geom_linerange(aes(ymin=pmass-se_pmass, ymax=pmass+se_pmass), 
                   show.legend = F) +
    #scale_color_brewer(palette = "Dark2") +
    scale_color_manual(values = cbPalette) +
    scale_x_continuous(breaks = c(first_bin_shown:(cutoff/binsize)), 
                       labels = c(first_bin_shown:(cutoff/binsize)*binsize),
                       limits = c(first_bin_shown,cutoff/binsize)) +
    scale_y_continuous(limits = c(0,.5)) +
    labs(x = "time bin (upper bound in ms)", 
         y = "P(t)",
         color = "Congruency") +
    theme(panel.grid = element_blank(),
          axis.text.x = element_text(angle=90)) +
    facet_wrap(~soa,nrow=1,ncol=4) # Apply correctly named factor
  
  # create title
  if(aggregated_data){
    title = str_c("Descriptive stats for aggregated data (N = ", Nsubj,")")
  } else {
    title = str_c("Descriptive stats for subject ", subj)
  }
  
  # patchwork the plots
  p1_theme <- p1 + theme(legend.position = "none")
  p2_theme <- p2 + theme(legend.position = "none")
  
  (p1_theme / p2_theme / p3) + 
    plot_annotation(title = title) +
    plot_layout(guides = "collect", 
                axes = "collect_x") & theme(legend.position = "bottom")
}
