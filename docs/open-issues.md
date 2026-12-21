# Open issues

Things that must be checked, decided or updated before the results are final. Tick a box when it is done. Do not write patient-level data in this file (it is public): refer to the item in general terms, and keep the details in the local notes.

## Waiting for the final data

- [ ] Faecal samples registered in REDCap (follow-up visits) but missing from the InStrain data: 17 samples. Reasons found so far: 2 are also missing from the InStrain data although they were sequenced, probably because of too low output (waiting for the answer from the bioinformatician, in particular for the baseline sample of one recipient); 2 are baseline samples from patients without follow-up samples and do not matter for the analyses; 3 could not be found in the freezer when the samples were sent; 1 should have been sent but is not in the data; 9 were collected after the samples were sent for sequencing. Decide whether the 9 late samples and the sample that was not sent can be sequenced and added.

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
- [ ] The abundance of the donor strains has not been analysed. It is needed to describe how large a share of the community is donor-derived, and to ask whether engraftment depends on the abundance of the strain in the donor and in the recipient after FMT (see the sections on the strain and association analyses below).

## Strain analyses (`03_strain_tracking`)
- [ ] Retention of baseline strains (section on the recipients' own microbiota): FMT recipients retained a smaller share of their baseline strains than placebo patients, and gained more strains that were not in the baseline, while the total number of strains per sample was similar. Consider a simple test: one value per patient (the median share retained across the visits, and the median number of gained strains) compared between the arms with a rank-sum test, so that repeated visits from the same patient are not counted as independent. Repeat in patients with at least ten baseline strains (the arms differ in the number of baseline strains, which affects a retained share), and show the relation between the number of baseline strains and the retained share in each arm. Report the median difference and describe the result as exploratory.

- [ ] Confirm the clustering parameters (similarity threshold and method) with the bioinformatician.
- [ ] Confirm how the taxonomy of the genomes was assigned (method and database version).
- [ ] One strain is found in recipients of other donors without an explanation. Investigate it with the laboratory (sample handling and sequencing run), and check whether other donors carry it at low abundance.
- [ ] Follow up on faecal samples that are registered in REDCap but not in the InStrain data (see the REDCap comparison in the section on missing samples; they are mainly at the later visits, V4 and V5, and two are baseline samples). Find out with the laboratory whether they were collected but not sequenced, not processed, or excluded in the quality control, and whether they can be added.
- [ ] Check visits registered in REDCap without a faecal sample (not collected or not registered), in particular at baseline, where a sample is expected.
- [ ] No similarity threshold for the candidates has been validated; the requirements used in the similarity section are illustrative. Decide on a threshold with the bioinformatician.
- [ ] Add statistical testing suited to repeated measures when the final data are available.
- [ ] Definitions of detection, engraftment and persistence: agree with the clinical and bioinformatics co-authors when a strain counts as engraftment (for example whether it is first detection at V1, V2 or later) and when it counts as persistence. In particular, consider renaming "persistent candidates" to "repeated detection": a strain detected only at a late visit (for example V4) may also be persistent even if it is not seen at the earlier visits. Then redo the table by visit so that V1 (detection), V2 (engraftment) and V3-V5 (persistence) are shown separately, using the agreed definitions.
- [ ] Possible false positives: for candidates detected only at V1, examine when the sample was taken relative to the last FMT.
- [ ] Donors with the most engraftment: examine when the donor sample was collected in relation to the donation, compared with the other donors.
- [ ] A hard popANI threshold may be too rigid. In one donor-recipient comparison the popANI was just below the threshold at the early visits and above it at the later visits, while coverage and percent compared looked acceptable. Instead of filtering strictly, examine such strains: does the strain engraft later, is the coverage too low at the early visits, how does the pattern fit the abundance of the species, was the species present at baseline, and could a replacement of strains (two strains present at once) explain a lower popANI? For a strain that engrafts at visit X, look at the same patient's earlier and later visits to see whether it has really disappeared or only has a lower abundance. Use the strain clusters to find samples with the same strain and the genome-wide comparison to examine the single genomes.
- [ ] Sensitivity analysis for false negatives: do donor strains that are missing in a recipient have a smaller share of the reads? This needs the genome_info files, which are not available yet.
- [ ] Sequencing depth: obtain the number of reads per sample. The number of detected strains and the number of SGBs both depend on the depth, so it is the most serious confounder in all comparisons between engraftment and diversity.
- [ ] Ask the bioinformatician to review the similarity section (consensus SNPs, mixed strains and mapping artefacts), which has not been examined further.
- [ ] Check why a faecal sample with an unusual profile (dominated by fungi and a dairy bacterium) is not in the InStrain data.
- [ ] InStrain parameters: confirm why the minimum breadth for comparison was set to 40% when the default is 50%, and confirm the minimum share of the genome that must be compared (10%) at the clustering step.
- [ ] Verify the definitions of the two coverage measures in the genome-wide comparison file against the InStrain documentation before they are written as methods. Percent compared is the share of the whole genome that was compared. Coverage overlap is, as far as is understood, the overlap between the positions covered in the two samples, relative to the positions covered in at least one of them and not to the whole genome, so it can be high even when little of the genome is compared.
- [ ] Check the numbers in the limitations that depend on the reference collection (number of species represented by more than one genome, and genomes classified to species) when the final data are available.

## Diversity analyses (`04_diversity`)

- [ ] Add the MetaPhlAn version and database to the introduction of the report.
- [ ] Update the paths to the MetaPhlAn files when the final data are available.
- [ ] The genome names in the comparison file end in `.fa`, those in the strain file do not. The extension is removed when the comparison file is read (03). Check that the final data use the same names, so this step can be removed.
- [ ] In the new data one FMT recipient has a baseline faecal sample in MetaPhlAn but not in the strain data (only a baseline saliva sample), so she cannot be assessed for engraftment and is left out of the association analyses (05). Check whether the baseline faecal sample is missing from the InStrain run, and whether the recipient can be included in the diversity analyses alone. The baseline sample was present in the previous InStrain delivery (with a single strain) and is absent from the new one. Ask the bioinformatician why it was dropped, for example because of low coverage.
- [ ] Read counts and relative abundance per strain cluster (`filtered_read_pair_count`, `RA_per_genome`) are given per cluster and not per strain: rows from the same cluster in the same sample share the value and must not be summed. Decide whether they are used in the analyses.
- [ ] Decide whether the model checks of the mixed models (currently a hidden chunk) should be reported in the supplement.
- [ ] Check the assumption that missing visits are unrelated to the outcome (for example by comparing the baseline values of patients with and without follow-up samples).
- [ ] Agree the criterion for weak samples in the sensitivity analysis with the bioinformatician (the current threshold of 60% bacteria and archaea was chosen after inspecting the data).
- [ ] Compositional data: relative abundances are compositional. Consider a sensitivity analysis with a zero replacement (for example adding the lowest observed abundance) and a log-ratio transformation, with Aitchison distance instead of Bray-Curtis for the beta diversity.
- [ ] Taxonomic level: MetaPhlAn profiles can be used at species level (GTDB) and at SGB level, and the strain-level marker (t__) is a rougher form of strain tracking than InStrain. Decide which level the diversity analyses should use, and consider comparing the t__ level with the InStrain strains.
- [ ] Differential abundance: describe how the abundance of taxa changes after FMT, and how this relates to alpha and beta diversity.
- [ ] Colour the PCoA plot by engraftment group or donor, and see whether the samples cluster in a meaningful way.
- [ ] Later: examine whether the same engraftment pattern is found in the saliva samples (the same species, or does it fit niche theories).

## Association analyses (`05_associations`)
- [ ] Redo the section on the sequenced donation (05). Agreed in the study group: the recipients of a donor all received donations from the same donation round (within about 30 days), and the sequenced donor sample comes from the used round but not necessarily from the same donation. The relevant measure is therefore the time between the donation the recipient received and the sequenced donation, not whether it is the same donation, and not the time from donation to the first FMT. Remove the analysis of days from donation to first FMT, make the days between received and sequenced donation the main measure (per donor and against engraftment), and check that the donations of each donor lie within 30 days. The donor sample in the InStrain data is the extra sample from the used round, and the largest difference is used when a recipient received more than one donation. All donations are within 16 days of the sequenced donation, except one recipient whose registered tap number is dated more than a year later and lies next to the tap numbers of another donor on the same date. The donation registry confirms that the donor donated on that date, so the recipient received a donation from a later donation period (the donor has two periods, about 15 months apart), and the sequenced sample is from the earlier one. Handle this recipient in the analyses of the donor comparison, for example by marking the recipient or by a sensitivity analysis without the recipient. Check the treatment dates of the recipient in REDCap, and whether a sample from the later period exists that can be sequenced. This may explain the popANI example mentioned under the strain analyses. Keep the grouping into all, some or no doses from the sequenced donation, since the aim is to examine whether the donation matters.

- [ ] Decide whether rifaximin counts as an antibiotic in the main analysis (`count_rifaximin` in the section on antibiotics and alcohol; the comment in the code and the current value should agree).
- [ ] Read the interpretation sentences in the summaries again when the final data are available. The numbers update automatically, but statements such as "not clearly related" or "higher" are partly typed.
- [ ] Decide with the bioinformatician how to handle strains whose reference genome was assembled from the recipient's own sample or the donor's own sample (they are shown separately and left out of the comparisons of phyla).
- [ ] Complete the donor linking file, so that no tap numbers have to be assumed.
- [ ] What controls engraftment? Examine the abundance of the strain in the donor, the abundance in the recipient after FMT, whether the niche was free, and whether the recipient already carried the species before FMT (the share of species present at baseline is already described).
- [ ] Consider a logistic mixed model for all donor strains (outcome: engrafted yes or no) with the characteristics of the strains, recipients and donors as parameters. This is more advanced than the descriptive analyses used so far, so decide whether it belongs in the article.
- [ ] Donor factors: the Bristol stool score of the donor, and the bacterial composition of the donor (for example Helicobacter) as possible determinants.

## Numbers typed in the text

The numbers in the summaries and sub-conclusions are now computed with inline R. Some interpretation sentences are still typed by hand.

- [ ] Read the interpretation sentences in the summaries again when the final data are available (see also the association analyses above).
- [ ] Search all reports for numbers in running text that are not inline R (for example with the regular expression `[0-9]` on lines outside code chunks).

## Report clean-up

- [x] Go through the reports one at a time: the same structure (introduction, sections with a short purpose, summary and sub-conclusion, limitations), less repetition, and one place that describes how inStrain was run and analysed (the others refer to it).
- [ ] The same names for the same things across reports (for example `patient`, `Donor`).
- [x] Format the R code consistently (styler).

## Repository

- [ ] Fill in `date-released` and the DOI in `CITATION.cff` when the article is published and the repository is archived (Zenodo).
- [ ] The old private repository `ChiFT-engraftment` contains patient data in its history and must stay private. Do not make it public.
- [ ] `ChiFT all patients.qmd` and `Engraftment tables for presentations.qmd` were not moved to this repository. Move them if they are needed.
