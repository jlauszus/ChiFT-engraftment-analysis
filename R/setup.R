
# Shared setup for the ChiFT engraftment reports (all except the donor report).
# Use at the top of every report: source(here::here("R/setup.R"))

source(here::here("R/paths.R"))

options(knitr.kable.NA = "–")

source(here::here("R/helpers.R"))

# --- Patient information: one row per patient ---
# The file is made by the donor report (analysis/01_donors.qmd)
mapping_file <- file.path(derived_dir, "patient_treatment_mapping.rds")
if (!file.exists(mapping_file)) {
  stop(
    "patient_treatment_mapping.rds was not found in ", derived_dir, ". ",
    "Render analysis/01_donors.qmd first.",
    call. = FALSE
  )
}
patient_treatment_mapping <- readRDS(mapping_file)

patient_info <- patient_treatment_mapping |>
  transmute(patient = paste0("Pt", id), arm = treatment_label, donor = chift_donor_id)

stopifnot(
  "One row per patient" = !anyDuplicated(patient_info$patient),
  "40 patients expected" = nrow(patient_info) == 40,
  "Both arms must be present" = all(c("FMT", "Placebo") %in% patient_info$arm),
  "FMT patients must have a donor" = !anyNA(patient_info$donor[patient_info$arm == "FMT"]),
  "Placebo patients must not have a donor" =
    all(is.na(patient_info$donor[patient_info$arm == "Placebo"]))
)
