# ChiFT engraftment analysis

Code for the analysis of donor strain engraftment after faecal microbiota transplantation (FMT) in the mechanistic cohort of the ChiFT trial (patients with decompensated cirrhosis; 20 FMT and 20 placebo patients, nine donors). Donor strains are tracked in the recipients with [inStrain](https://instrain.readthedocs.io/), and engraftment is related to the composition of the faecal microbiota and to characteristics of the donors and the recipients.

> **Status: work in progress.** The analyses are exploratory and will be re-run when the final inStrain data are available. Results are not reported in this repository.

## What is (and is not) in this repository

This repository contains **code only**. No patient, donor or sequencing data are included, and the rendered reports are not included either, because they contain patient-level tables. To run the code you need access to the data (see [Data](#data)).

## Reports

The analysis is divided into five Quarto reports in `analysis/`. They depend on each other through files saved in the processed folder, so they must be rendered in this order (`run_all.R` does it):

| Report | What it does | Needs |
|---|---|---|
| `01_donors.qmd` | Combines the donor registry files and links patients, donors and donations | Donor files, linking files |
| `02_patients.qmd` | Clinical characteristics, antibiotics, alcohol, outcomes | Output of the REDCap data cleaner, `01` |
| `03_strain_tracking.qmd` | Finds donor-derived strains in the recipients and tests that they are specific to the donor | inStrain output, `01` |
| `04_diversity.qmd` | Alpha and beta diversity from MetaPhlAn profiles | MetaPhlAn output, inStrain output, `01` |
| `05_associations.qmd` | Relates engraftment to diversity, donors, recipient characteristics and clinical outcomes | Results of all the others |

## Requirements

- R (developed with 4.6) and [Quarto](https://quarto.org/)
- R packages are managed with [renv](https://rstudio.github.io/renv/): after opening the project, run `renv::restore()`

## Data

The data are in two folders outside the repository. Their locations are given by two environment variables in your `~/.Renviron`:

| Variable | Content |
|---|---|
| `CHIFT_DATA_DIR` | Sequencing data (inStrain, MetaPhlAn) and metadata (read only) |
| `CHIFT_CLINICAL_DIR` | Clinical and donor registry data, and the `processed` folder where the reports save their results |

Run `usethis::edit_r_environ()`, add the two lines from `.Renviron.example` with your own paths, and restart R. The files that the reports expect in each folder are listed in [`docs/data-requirements.md`](docs/data-requirements.md).

The clinical data come from REDCap. They are cleaned with a separate data cleaning script that is not part of this repository and not publicly available. The output of that script (`data_clean.RData`) is expected in `CHIFT_CLINICAL_DIR/processed/`.

The data contain patient information and are not public. Access requires approval from the trial. Without the data, the code can be read but not run.

## How to run

1. Clone the repository and open `ChiFT-engraftment-analysis.Rproj` in RStudio.
2. Run `renv::restore()`.
3. Set `CHIFT_DATA_DIR` and `CHIFT_CLINICAL_DIR` (see above) and restart R.
4. Run `source("run_all.R")`, or render the reports one by one in the order above.

The rendered reports are saved in `output/`, which is not tracked by git.

## Repository layout

```
.
├── analysis/          the five Quarto reports
├── R/
│   ├── paths.R        locations of the data and safety checks
│   ├── setup.R        shared setup for the reports
│   ├── helpers.R      shared functions, colours and plot theme
│   └── engraftment_functions.R   functions for the strain tracking
├── docs/              documentation (expected data files)
├── _quarto.yml        settings shared by all reports
├── run_all.R          renders all reports in order
├── renv.lock          package versions
└── LICENSE, CITATION.cff
```

## Data protection

- No data are stored in the repository. `R/paths.R` stops the reports if the data folders are inside the repository or if data files or rendered reports are tracked by git.
- `.gitignore` excludes data files and rendered reports as a second safety net.
- Donor identifiers and birth dates are not carried into the saved donor table, only the age at the questionnaire.

## Citation

If you use this code, please cite it (see `CITATION.cff`). A DOI will be added when the article is published.

## Licence

The code is released under the [MIT licence](LICENSE). The licence covers the code only and not the study data.

## Contact

Johanne Sloth Lauszus
