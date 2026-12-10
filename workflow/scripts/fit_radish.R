library(radish)
library(raster)
library(terra)
library(sp)

# Load points & Fst matrix
args <- commandArgs(trailingOnly = TRUE)
get_arg <- function(flag) args[which(args == flag) +1]

model_name <- get_arg("--model")
points <- readRDS(get_arg("--points"))
rownames(points@coords) <- seq_len(nrow(points@coords))
colnames(points@coords) <- c("Easting", "Northing")

fst <- as.matrix(readRDS(get_arg("--fst")))
rownames(fst) <- seq_len(nrow(fst))
colnames(fst) <- seq_len(ncol(fst))

raster_files <- strsplit(get_arg("--rasters"), " ")[[1]]

if (model_name == "IBD_null") {
   rast_base <- raster::raster(raster_files[1])
   raster::values(rast_base) <- ifelse(is.na(raster::values(rast_base)), NA, 1)
   rast_stack <- raster::stack(rast_base)
   names(rast_stack) <- "uniform"
   formula_str <- "fst ~ 1"
 } else {
   layer_names <- gsub("_NAcorrected_fixed\\.tif$|_NAcorrected\\.tif$|\\.tif$", "", basename(raster_files))
   layer_names <- make.names(layer_names)

   rast_stack <- raster::stack(raster_files)
   rast_stack <- raster::scale(rast_stack)
   rast_stack <- raster::stack(rast_stack)
   names(rast_stack) <- layer_names

   formula_str <- paste("fst ~", paste(layer_names, collapse = " + "))
}

# Build conductance surface & fit MLPE model
surface <- radish::conductance_surface(
  covariates = rast_stack,
  coords     = points,
  directions = 8
)

#formula_str <- paste("fst ~", paste(layer_names, collapse = " + "))
fit_mlpe <- radish::radish(
  as.formula(formula_str),
  data              = surface,
  conductance_model = radish::loglinear_conductance,
  measurement_model = radish::mlpe
)

if (model_name == "IBD_null") {
  fitted_cond <- rast_stack
} else {
  fitted_cond <- radish::conductance(surface, fit_mlpe, quantile = 0.95)
}

saveRDS(fit_mlpe, get_arg("--fit"))
saveRDS(surface, get_arg("--surface")) 
saveRDS(fitted_cond, get_arg("--conductance"))
