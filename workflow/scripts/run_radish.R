library(radish)
library(raster)
library(terra)
library(sp)

# 1. Load spatial points & genetic distance matrix
points <- readRDS(snakemake@input[["points"]])
rownames(points@coords) <- seq_len(nrow(points@coords))
colnames(points@coords) <- c("Easting", "Northing")

fst <- as.matrix(readRDS(snakemake@input[["fst"]]))
rownames(fst) <- seq_len(nrow(fst))
colnames(fst) <- seq_len(ncol(fst))

# 2. Load & scale rasters dynamically (order matches config.yaml landcovers)
raster_files <- unlist(snakemake@input[["rasters"]])
layer_names  <- paste0(snakemake@params[["landcovers"]], "_", snakemake@wildcards[["metric"]])

rast_stack <- raster::stack(raster_files)
rast_stack <- raster::scale(rast_stack)
rast_stack <- raster::stack(rast_stack)
names(rast_stack) <- layer_names

# 3. Build conductance surface
surface <- radish::conductance_surface(
  covariates = rast_stack,
  coords     = points,
  directions = 8
)

# 4. Build formula dynamically (e.g., fst ~ water_shape + dev_shape + ...)
model_formula <- as.formula(
  paste("fst ~", paste(layer_names, collapse = " + "))
)

fit_mlpe <- radish::radish(
  model_formula,
  data              = surface,
  conductance_model = radish::loglinear_conductance,
  measurement_model = radish::mlpe
)

# 5. Compute fitted conductance & save outputs
fitted_cond <- radish::conductance(surface, fit_mlpe, quantile = 0.95)

saveRDS(fit_mlpe,    snakemake@output[["fit"]])
saveRDS(surface,     snakemake@output[["surface"]])
saveRDS(fitted_cond, snakemake@output[["conductance"]])
