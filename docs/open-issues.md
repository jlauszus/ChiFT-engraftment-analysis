# Open issues

Things that must be checked, decided or updated before the results are final. Tick a box when it is done. Do not write patient-level data in this file (it is public): refer to the item in general terms, and keep the details in the local notes.

## Waiting for the final data

- [ ] Re-run all reports in the order `01` to `05` with the final inStrain and MetaPhlAn data and the new REDCap export.
- [ ] Update every hand-typed number in the text of the reports (see "Numbers typed in the text" below), or replace it with inline R.
- [ ] Check that the automated integrity checks still pass with the new data (the reports stop if a check fails).
- [ ] Check the sample overlap between the inStrain and MetaPhlAn data, and the samples missing from either.

## Donor and donation data (`01_donors`)

- [ ] Two recipients have fewer tap numbers registered than FMT treatments given in REDCap. The missing tap number is assumed to be the same as for the previous dose, and for one recipient the sequenced donation is assumed. Find the tap numbers and correct them in the linking file `ChiFT_donorkobling.xlsx`.
- [ ] One donation date in the linking file has a typing error (a dot instead of a dash). The code corrects it automatically, but the date should be corrected in the source file.
- [ ] Check that the sequenced donation of each donor is the correct tap number in the linking file.

## Data cleaner

- [ ] MELD 3.0 from the data cleaner is incomplete at the visits and possibly wrong. The reports calculate MELD 3.0 from the components (`02_patients`). Find the error in the cleaner and correct it, then compare the cleaner's values with the calculated ones at all visits (at baseline they are identical for all patients where both could be calculated).
- [ ] Consider using the calculated MELD 3.0 at baseline too, so that baseline and follow-up use the same calculation.

## Analysis decisions

- [ ] Rifaximin: decide whether it counts as an antibiotic in the main analysis. The report has a switch (`count_rifaximin`): FALSE is the main analysis, TRUE a sensitivity analysis. State the choice in the Methods of the article.
- [ ] Reference collection for inStrain (information from the bioinformatician, to be written into the methods): only metagenome-assembled genomes (MAGs) with at least 75% completeness were used, dereplicated at 98% identity. The analyses therefore cover only the best MAGs, and strains without a genome in the reference cannot be found. Absence of a strain must not be interpreted as absence from the sample.
- [ ] The abundance of the donor strains has not been analysed (question 3 in the introduction of the associations report).

## Numbers typed in the text

Some sentences in the reports contain numbers or patient numbers written by hand and not computed. They must be checked against the final data, or replaced by inline R.

- [ ] `03_strain_tracking.qmd`: sentences that name specific patients or give counts (the data description, the recipients without assessable engraftment, the drop-out comparison, the specificity conclusion).
- [ ] `04_diversity.qmd`: the sentence on the sensitivity analysis without samples with a small share of bacteria and archaea.
- [ ] `05_associations.qmd`: the sentences with the number of recipient-strain pairs and the share transferred.
- [ ] Search all reports for numbers in running text that are not inline R (for example with the regular expression `[0-9]` on lines outside code chunks).

## Report clean-up

- [ ] Go through the reports one at a time: the same structure (introduction, sections with a short purpose, summary and sub-conclusion, limitations), less repetition, and one place that describes how inStrain was run and analysed (the others refer to it).
- [ ] The same names for the same things across reports (for example `patient`, `Donor`).
- [ ] Format the R code consistently.

## Repository

- [ ] Fill in `date-released` and the DOI in `CITATION.cff` when the article is published and the repository is archived (Zenodo).
- [ ] The old private repository `ChiFT-engraftment` contains patient data in its history and must stay private. Do not make it public.
- [ ] `ChiFT all patients.qmd` and `Engraftment tables for presentations.qmd` were not moved to this repository. Move them if they are needed.
