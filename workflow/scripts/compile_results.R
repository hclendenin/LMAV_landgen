cat << 'EOF' > workflow/scripts/compile_results.R
library(radish)

fit_files   <- unlist(snakemake@input[["fits"]])
model_names <- unlist(snakemake@params[["model_names"]])

results_list <- lapply(seq_along(fit_files), function(i) {
  fit <- readRDS(fit_files[i])
  data.frame(
    model_name = model_names[i],
    logLik     = as.numeric(logLik(fit)),
    AIC        = AIC(fit),
    df         = attr(logLik(fit), "df"),
    stringsAsFactors = FALSE
  )
})

summary_df <- do.call(rbind, results_list)
summary_df <- summary_df[order(summary_df$AIC), ]
summary_df$delta_AIC <- summary_df$AIC - min(summary_df$AIC)

write.table(
  summary_df,
  file      = snakemake@output[["summary"]],
  sep       = "\t",
  row.names = FALSE,
  quote     = FALSE
)
EOF
