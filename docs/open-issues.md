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

## Strain analyses (`03_strain_tracking`)

- [ ] Confirm the clustering parameters (similarity threshold and method) with the bioinformatician.
- [ ] Confirm how the taxonomy of the genomes was assigned (method and database version).
- [ ] One strain is found in recipients of other donors without an explanation. Investigate it with the laboratory (sample handling and sequencing run), and check whether other donors carry it at low abundance.
- [ ] Follow up on faecal samples that are registered in REDCap but not in the InStrain data (see the REDCap comparison in the section on missing samples; they are mainly at the later visits, V4 and V5, and two are baseline samples). Find out with the laboratory whether they were collected but not sequenced, not processed, or excluded in the quality control, and whether they can be added.
- [ ] Check visits registered in REDCap without a faecal sample (not collected or not registered), in particular at baseline, where a sample is expected.
- [ ] No similarity threshold for the candidates has been validated; the requirements used in the similarity section are illustrative. Decide on a threshold with the bioinformatician.
- [ ] Add statistical testing suited to repeated measures when the final data are available.
- [ ] Check the numbers in the limitations that depend on the reference collection (number of species represented by more than one genome, and genomes classified to species) when the final data are available.

## Diversity analyses (`04_diversity`)

- [ ] Add the MetaPhlAn version and database to the introduction of the report.
- [ ] Update the paths to the MetaPhlAn and InStrain files when the final data are available (the InStrain sample list is read from `Outdated_results/`).
- [ ] Decide whether the model checks of the mixed models (currently a hidden chunk) should be reported in the supplement.
- [ ] Check the assumption that missing visits are unrelated to the outcome (for example by comparing the baseline values of patients with and without follow-up samples).

## Association analyses (`05_associations`)

- [ ] Describe how large a share of the community is donor-derived. This needs the abundance of the strains, which is not available yet.
- [ ] Decide whether rifaximin counts as an antibiotic in the main analysis (`count_rifaximin` in the section on antibiotics and alcohol; the comment in the code and the current value should agree).
- [ ] Read the interpretation sentences in the summaries again when the final data are available. The numbers update automatically, but statements such as "not clearly related" or "higher" are partly typed.
- [ ] Decide with the bioinformatician how to handle strains whose reference genome was assembled from the recipient's own sample or the donor's own sample (they are shown separately and left out of the comparisons of phyla).
- [ ] Complete the donor linking file, so that no tap numbers have to be assumed.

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
