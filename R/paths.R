# Locations of the data, and safety checks. Used at the top of every report.
#
# No data are stored in this repository. The data are in two folders outside the repository,
# given by two environment variables (set them in ~/.Renviron, see README.md):
#
#   CHIFT_DATA_DIR      sequencing data (InStrain, MetaPhlAn) and metadata (read only)
#   CHIFT_CLINICAL_DIR  clinical and donor registry data (REDCap output, donor files) and the
#                       "processed" folder where the reports save their results (patient-level data,
#                       so they are kept locally)

library(tidyverse)

get_data_folder <- \(variable) {
  folder <- Sys.getenv(variable)
  if (!nzchar(folder) || !dir.exists(folder)) {
    stop(
      variable, " is not set or the folder does not exist. ",
      "Run usethis::edit_r_environ(), add ", variable, "=\"<path to the folder>\" ",
      "and restart R. See README.md.",
      call. = FALSE
    )
  }
  normalizePath(folder, mustWork = TRUE)
}

data_dir <- get_data_folder("CHIFT_DATA_DIR")
clinical_dir <- get_data_folder("CHIFT_CLINICAL_DIR")

# Results of the reports are saved here (outside the repository)
derived_dir <- file.path(clinical_dir, "processed")
dir.create(derived_dir, showWarnings = FALSE)

# --- Safety checks: no data inside the repository, and no data tracked by git ---
check_no_data_in_repository <- function() {
  root <- normalizePath(here::here(), mustWork = TRUE)
  inside <- \(folder) startsWith(paste0(folder, "/"), paste0(root, "/"))

  if (inside(data_dir) || inside(clinical_dir)) {
    stop("The data folders must be outside the repository (", root, ").", call. = FALSE)
  }

  # Only possible when the code is a git repository (not for a downloaded zip file)
  if (!dir.exists(file.path(root, ".git"))) {
    return(invisible())
  }
  tracked <- suppressWarnings(
    tryCatch(system2("git", c("-C", shQuote(root), "ls-files"), stdout = TRUE, stderr = FALSE),
      error = \(e) character()
    )
  )
  data_files <- str_subset(
    tracked,
    regex("\\.(rds|rdata|rda|csv|tsv|xlsx|xls|html|docx|pdf|sas7bdat|dta|sav)$", ignore_case = TRUE)
  )
  if (length(data_files) > 0) {
    stop(
      "Data files or rendered reports are tracked by git. They must not be shared:\n",
      paste(data_files, collapse = "\n"),
      "\nRemove them with git rm --cached <file> and add them to .gitignore.",
      call. = FALSE
    )
  }
  invisible()
}
check_no_data_in_repository()
