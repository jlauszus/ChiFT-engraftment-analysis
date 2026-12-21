library(tidyverse)

# Analyse one donor and its FMT recipients -------------------------------
analyse_donor <- function(donor, pairs, clusters,
                          expected_visits = c("b", paste0("v", 1:5)),
                          min_visits_persistent = 2) {
  # Recipients of this donor
  recipients <- pairs |>
    filter(Donor == donor) |>
    transmute(patient = paste0("Pt", ID)) |>
    distinct()

  # Strain clusters in the donor sample(s)
  donor_clusters <- clusters |>
    filter(str_starts(sample, donor)) |>
    distinct(genome, cluster) |>
    mutate(shared = TRUE)

  if (nrow(donor_clusters) == 0) warning("No InStrain sample found for ", donor)

  # Recipient samples; patient and visit are parsed from the sample name
  recipient_samples <- clusters |>
    mutate(
      patient = str_extract(sample, "^Pt\\d+-\\d+"),
      visit = str_extract(sample, "(?<=_)(b|v\\d+)(?=_)")
    ) |>
    semi_join(recipients, by = "patient") |>
    left_join(donor_clusters, by = c("genome", "cluster")) |>
    mutate(shared = replace_na(shared, FALSE))

  baseline_patients <- recipient_samples |>
    filter(visit == "b") |>
    distinct(patient) |>
    pull(patient)

  # One row per patient x shared genome-cluster combination
  candidates <- recipient_samples |>
    filter(shared) |>
    mutate(is_post = !is.na(visit) & visit != "b") |>
    group_by(patient, genome, cluster) |>
    summarise(
      in_baseline = any(visit == "b", na.rm = TRUE),
      n_post_fmt_visits = n_distinct(visit[is_post]),
      post_fmt_visits = paste(str_sort(unique(visit[is_post]), numeric = TRUE),
        collapse = ", "
      ),
      .groups = "drop"
    ) |>
    mutate(
      baseline_status = case_when(
        in_baseline ~ "Detected at baseline",
        patient %in% baseline_patients ~ "Not detected at baseline",
        TRUE ~ "No baseline sample available"
      ),
      # A candidate needs a baseline sample, otherwise every strain would count as new
      engraftment_candidate = !in_baseline & n_post_fmt_visits > 0 &
        patient %in% baseline_patients
    )

  # One row per recipient (also those without matches)
  patient_summary <- recipients |>
    left_join(
      recipient_samples |>
        filter(!is.na(visit)) |>
        group_by(patient) |>
        summarise(visits_in_instrain = paste(str_sort(unique(visit), numeric = TRUE),
          collapse = ", "
        )),
      by = "patient"
    ) |>
    left_join(
      candidates |>
        group_by(patient) |>
        summarise(
          n_shared_combinations = n(),
          n_candidates = sum(engraftment_candidate),
          n_persistent = sum(engraftment_candidate &
            n_post_fmt_visits >= min_visits_persistent)
        ),
      by = "patient"
    ) |>
    mutate(
      across(
        c(n_shared_combinations, n_candidates, n_persistent),
        \(x) replace_na(x, 0L)
      ),
      visits_in_instrain = replace_na(visits_in_instrain, "none"),
      has_baseline = patient %in% baseline_patients,
      donor_in_instrain = nrow(donor_clusters) > 0
    )

  # Sample availability and shared combinations per visit (NA = no sample)
  visit_overview <- recipient_samples |>
    filter(!is.na(visit)) |>
    group_by(patient, visit) |>
    summarise(
      n_shared_combinations = n_distinct(paste(genome, cluster)[shared]),
      .groups = "drop"
    ) |>
    complete(patient = recipients$patient, visit = expected_visits) |>
    mutate(sample_in_instrain = !is.na(n_shared_combinations))

  list(
    donor = donor,
    n_donor_clusters = nrow(donor_clusters),
    min_visits_persistent = min_visits_persistent,
    patient_summary = patient_summary,
    candidates = candidates,
    visit_overview = visit_overview
  )
}

# Run all donors in the pairing table ------------------------------------
run_engraftment <- function(pairs, clusters, ...) {
  stopifnot(
    all(c("ID", "Donor") %in% names(pairs)),
    all(c("sample", "genome", "cluster") %in% names(clusters)),
    all(str_detect(pairs$ID, "^\\d+-\\d+$")) # e.g. "<site>-<number>"
  )

  donors <- sort(unique(na.omit(pairs$Donor)))
  by_donor <- donors |>
    set_names() |>
    map(\(d) analyse_donor(d, pairs, clusters, ...))

  bind_all <- function(element) {
    by_donor |>
      map(element) |>
      list_rbind(names_to = "Donor") |>
      arrange(
        as.numeric(str_extract(Donor, "\\d+$")),
        as.numeric(str_extract(patient, "\\d+$"))
      )
  }

  list(
    by_donor = by_donor,
    patient_summary = bind_all("patient_summary"),
    candidates = bind_all("candidates"),
    visit_overview = bind_all("visit_overview")
  )
}

# Print one donor section as Quarto markdown (use with results: asis) ----
print_donor_section <- function(res, heading = "##") {
  donor_nr <- as.numeric(str_extract(res$donor, "\\d+$"))
  cat("\n\n", heading, " Donor ", donor_nr, " and FMT recipients\n\n", sep = "")

  if (res$n_donor_clusters == 0) {
    cat("No InStrain sample was found for this donor.\n\n")
    return(invisible())
  }

  # Summary per recipient
  cat(knitr::kable(
    res$patient_summary |>
      transmute(
        Patient = str_remove(patient, "^Pt"),
        `Baseline sample` = if_else(has_baseline, "yes", "no"),
        `Visits in InStrain` = visits_in_instrain,
        `Shared combinations` = n_shared_combinations,
        # Without a baseline sample it cannot be determined which strains were new
        `Candidates (not at baseline)` = if_else(has_baseline, as.character(n_candidates), "-"),
        `Persistent candidates` = if_else(has_baseline, as.character(n_persistent), "-")
      ),
    format = "pipe",
    caption = paste0("Shared genome-cluster combinations in recipients of donor ", donor_nr)
  ), sep = "\n")
  cat("\n\n")

  for (p in res$patient_summary$patient) {
    p_id <- str_remove(p, "^Pt")
    s <- filter(res$patient_summary, patient == p)

    cat(heading, "# Donor ", donor_nr, " and patient ", p_id, "\n\n", sep = "")
    if (s$has_baseline) {
      cat(sprintf(
        "%d shared combinations, of which %d were not detected at baseline and %d were detected at %d or more post-FMT visits. Baseline sample in InStrain: yes. Visits in InStrain: %s.\n\n",
        s$n_shared_combinations, s$n_candidates, s$n_persistent,
        res$min_visits_persistent, s$visits_in_instrain
      ))
    } else {
      cat(sprintf(
        "%d shared combinations. There is no baseline sample in InStrain, so it cannot be determined which of them were new after FMT, and no candidates are defined. Visits in InStrain: %s.\n\n",
        s$n_shared_combinations, s$visits_in_instrain
      ))
    }

    # Sample availability and shared combinations per visit
    cat(knitr::kable(
      res$visit_overview |>
        filter(patient == p) |>
        transmute(
          Visit = visit,
          `Sample in InStrain` = if_else(sample_in_instrain, "yes", "no"),
          `Shared combinations` = n_shared_combinations
        ),
      format = "pipe",
      caption = paste0("Sample availability and shared combinations in patient ", p_id)
    ), sep = "\n")
    cat("\n\n")

    # Persistence of each candidate (cluster ID identifies the strain)
    persistence <- res$candidates |>
      filter(patient == p, engraftment_candidate) |>
      arrange(desc(n_post_fmt_visits)) |>
      transmute(
        Strain = cluster,
        `Post-FMT visits` = post_fmt_visits,
        `Number of visits` = n_post_fmt_visits
      )

    if (nrow(persistence) > 0) {
      cat(knitr::kable(
        persistence, format = "pipe",
        caption = paste0("Persistence of shared combinations in patient ", p_id)
      ), sep = "\n")
      cat("\n\n")
    }
  }
}

