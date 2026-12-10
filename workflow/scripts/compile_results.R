library(radish)

args <- commandArgs(trailingOnly = TRUE)
get_arg <- function(flag) args[which(args == flag) +1] 

fit_files <- strsplit(get_arg("--fits"), " ")[[1]]
model_names <- strsplit(get_arg("--models"), " ")[[1]]

model_rows <- list()
coef_rows <- list()

for (i in seq_along(fit_files)) {
  fit <- readRDS(fit_files[i])
  mname <- model_names[i]

  ll <- logLik(fit)
  k <- as.numeric(attr(ll, "df"))
  n <- as.numeric(attr(ll, "nobs"))
  if (length(n) == 0 || is.na(n)) n <- nobs(fit)

  aic_val <- AIC(fit)
  aicc_val <- aic_val + (2*k*(k+1))/(n-k-1)

  model_rows[[i]] <- data.frame(
    model_name = mname,
    n_obs = n, 
    df = k, 
    logLik = as.numeric(ll),
    AIC = aic_val, 
    AICc = aicc_val, 
    stringsAsFactors = FALSE
  )

  sm <- summary(fit)
  ctab <- if (!is.null(sm$ztable)) sm$ztable else coef(sm)

  if (!is.null(ctab) && nrow(ctab) > 0) {
    ctab_df <- as.data.frame(ctab)
    ctab_df$model_name <- mname
    ctab_df$covariate <- rownames(ctab)

    colnames(ctab_df)[1:4] <- c("estimate", "std_error", "z_value", "p_value")
    ctab_df <- ctab_df[, c("model_name", "covariate", "estimate", "std_error", "z_value", "p_value")]
    coef_rows[[i]] <- ctab_df
  }
}

#summary_df <- do.call(rbind, results_list)
summary_df <- do.call(rbind, model_rows)
summary_df <- summary_df[order(summary_df$AICc), ]
summary_df$delta_AICc <- summary_df$AICc - min(summary_df$AICc)
rel_lik <- exp(-0.5 * summary_df$delta_AICc)
summary_df$AICc_weight <- rel_lik / sum(rel_lik)

write.table(
  summary_df,
  file = get_arg("--summary"),
  sep = "\t",
  row.names = FALSE,
  quote = FALSE
)

coef_df <- do.call(rbind, coef_rows)
write.table(
  coef_df,
  file = get_arg("--coefs"),
  sep = "\t", 
  row.names = FALSE, 
  quote = FALSE
)

