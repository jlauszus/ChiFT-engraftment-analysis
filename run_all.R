# Render all reports in the right order.
# Run from the project: source("run_all.R")
#
# The reports depend on each other through files in the "derived" folder:
#   01_donors            makes the patient and donor tables used by all the others
#   02_patients          makes the tidy clinical data
#   03_strain_tracking   makes the candidate strains and the engraftment per visit
#   04_diversity         makes the alpha and beta diversity results
#   05_associations      reads the results of all the others

reports <- c(
  "01_donors",
  "02_patients",
  "03_strain_tracking",
  "04_diversity",
  "05_associations"
)

render_report <- \(report) {
  input <- file.path("analysis", paste0(report, ".qmd"))
  message("Rendering ", input)
  if (requireNamespace("quarto", quietly = TRUE)) {
    quarto::quarto_render(input)
  } else {
    status <- system2("quarto", c("render", shQuote(input)))
    if (status != 0) stop("Rendering failed: ", input, call. = FALSE)
  }
}

for (report in reports) render_report(report)

message("Done. The reports are in the output folder.")
