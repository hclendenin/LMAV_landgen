library(terra)
library(sp)

points <- readRDS("/project/hrclndnn/landgen/LMAV_points_aea.rds")
pts_vect <- terra::vect(points)

# Find all .tif and .asc rasters in your project directory
rasters <- list.files("/project/hrclndnn/landgen", pattern = "\\.(tif|asc)$",
                      recursive = TRUE, full.names = TRUE)

audit <- lapply(rasters, function(f) {
  r <- terra::rast(f)
  vals <- terra::values(r, mat = FALSE)
  ext_vals <- terra::extract(r, pts_vect)[, 2]
  data.frame(
    file         = sub("^/project/hrclndnn/landgen/", "", f),
    res_m        = paste(terra::res(r), collapse = "x"),
    ncell        = terra::ncell(r),
    non_na_cells = sum(!is.na(vals)),
    min_val      = round(min(vals, na.rm = TRUE), 3),
    max_val      = round(max(vals, na.rm = TRUE), 3),
    sd_val       = round(sd(vals, na.rm = TRUE), 4),
    sites_on_na  = sum(is.na(ext_vals)),
    stringsAsFactors = FALSE
  )
})

audit_df <- do.call(rbind, audit)
write.table(audit_df, "/project/hrclndnn/landgen/raster_audit.tsv",
            sep = "\t", row.names = FALSE, quote = FALSE)
print(audit_df)
