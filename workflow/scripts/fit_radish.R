library(radish)
library(raster)
library(terra)
library(sp)

# Load points & Fst matrix
points <- readRDS(snakemake@input[["points"]])
rownames(points@coords) <- seq_len(nrow(points@coords))
colnames(points@coords) <- c("Easting", "Northing")

fst <- as.matrix(readRDS(snakemake@input[["fst"]]))
rownames(fst) <- seq_len(nrow(fst))
colnames(fst) <- seq_len(ncol(fst))

# Load rasters & clean layer names from filenames
raster_files <- unlist(snakemake@input[["rasters"]])
layer_names  <- gsub("_NAcorrected\\.tif$|\\.tif$", "", basename(raster_files))
layer_names  <- make.names(layer_names)

rast_stack <- raster::stack(raster_files)
rast_stack <- raster::scale(rast_stack)
rast_stack <- raster::stack(rast_stack)
names(rast_stack) <- layer_names

# Build conductance surface & fit MLPE model
surface <- radish::conductance_surface(
  covariates = rast_stack,
  coords     = points,
  directions = 8
)

formula_str <- paste("fst ~", paste(layer_names, collapse = " + "))
fit_mlpe <- radish::radish(
  as.formula(formula_str),
  data              = surface,
  conductance_model = radish::loglinear_conductance,
  measurement_model = radish::mlpe
)

fitted_cond <- radish::conductance(surface, fit_mlpe, quantile = 0.95)

saveRDS(fit_mlpe,    snakemake@output[["fit"]])
saveRDS(surface,     snakemake@output[["surface"]])
saveRDS(fitted_cond, snakemake@output[["conductance"]])
