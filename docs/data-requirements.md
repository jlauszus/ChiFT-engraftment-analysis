# Data expected by the reports

The reports read the files below. Only the file names and structure are listed here. The files themselves are not part of the repository.

## `CHIFT_DATA_DIR`

```
<CHIFT_DATA_DIR>/
├── InStrain/
│   ├── final_comparison_strain_taxonomy_RA.tsv   strain clusters per sample with GTDB taxonomy and read counts
│   └── final_comparison_genomeWide_compare.tsv
├── metadata/
│   ├── ChiFT_donorkobling.xlsx      donor, patient and tap number (donation) for each patient
│   ├── ChiFTn40_17032026.xlsx       patient list with treatment
│   └── chift_metadata.csv           sample metadata (semicolon-separated)
└── metaphlan/
    └── ps_metaphlan_SGB.rds         phyloseq object with the MetaPhlAn SGB profiles
```

The data in this folder are only read, never written.

## `CHIFT_CLINICAL_DIR`

```
<CHIFT_CLINICAL_DIR>/
├── donors/
│   ├── consents_20260818.tsv
│   ├── donations_20260818.tsv
│   └── questionnaire_20260818.tsv
├── processed/
│   ├── data_clean.RData             output of the REDCap data cleaner (long format)
│   └── (files written by the reports, see below)
└── manual/
    └── antibiotics_followup.csv     antibiotic courses coded by hand from free text in REDCap
```

`antibiotics_followup.csv` has one row per antibiotic course and the columns `id`, `visit`, `drug`, `class`, `start`, `end`, `year_inferred`, `indication` and `note`.

Files written by the reports to `processed/` (they contain patient-level data and stay outside the repository):

| File | Written by | Used by |
|---|---|---|
| `patient_treatment_mapping.rds` | `01_donors` | all reports |
| `donor_data_simple.rds` | `01_donors` | `05_associations` |
| `data_clean_tidy.rds` | `02_patients` | `05_associations` |
| `candidates.rds`, `visit_level.rds` | `03_strain_tracking` | `05_associations` |
| `diversity_results.rds` | `04_diversity` | `05_associations` |
