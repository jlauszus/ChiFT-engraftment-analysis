# Helper functions shared by all ChiFT-engraftment reports

# Split a sample name into group, material, subject (patient or donor) and visit.
# Works for names with or without the "Pt" prefix and with or without ".bam".
parse_sample_name <- function(x) {
  id <- str_remove(x, "\\.(bam|fastq|fq|fasta)(\\.gz)?$")
  id_no_pt <- str_remove(id, "^Pt")

  tibble(
    sample_id = id,
    sample_group = case_when(
      str_detect(id, "^ChiFT_donor_\\d+") ~ "Donor",
      str_detect(id_no_pt, "^3100-\\d+") ~ "Patient",
      str_detect(id, "^PosKontrol") ~ "Positive control",
      TRUE ~ "Other"
    ),
    material = case_when(
      str_detect(id, regex("spyt", ignore_case = TRUE)) ~ "saliva",
      str_detect(id, regex("faeces", ignore_case = TRUE)) ~ "faeces",
      TRUE ~ "unknown"
    ),
    subject = case_when(
      sample_group == "Donor" ~ str_extract(id, "^ChiFT_donor_\\d+"),
      sample_group == "Patient" ~ str_c("Pt", str_extract(id_no_pt, "^3100-\\d+")),
      TRUE ~ NA_character_
    ),
    visit = str_extract(id, "(?<=_)(b|v[1-5])(?=_)"),
    # Key used to link the same sample across datasets (InStrain, MetaPhlAn, ...)
    sample_key = case_when(
      sample_group == "Patient" ~ str_c(subject, "_", visit),
      sample_group == "Donor" ~ subject,
      TRUE ~ NA_character_
    )
  )
}

# One row per sample, with treatment arm and the donor the patient received.
# Only samples of the chosen material are kept (faeces by default).
make_sample_table <- function(sample_names, patient_info, keep_material = "faeces") {
  tbl <- parse_sample_name(sample_names) |>
    filter(material %in% keep_material) |>
    left_join(patient_info, by = c("subject" = "patient")) |>
    rename(donor_received = donor) |>
    mutate(
      arm = if_else(sample_group == "Donor", "Donor", arm),
      visit = factor(visit, levels = c("b", paste0("v", 1:5))),
      post_fmt = visit != "b"
    )

  duplicated_samples <- tbl |>
    filter(sample_group %in% c("Patient", "Donor")) |>
    group_by(subject, visit, material) |>
    filter(n() > 1) |>
    ungroup()

  if (nrow(duplicated_samples) > 0) {
    stop(
      "More than one sample per subject, visit and material:\n",
      paste(duplicated_samples$sample_id, collapse = "\n"),
      call. = FALSE
    )
  }

  stopifnot(
    "Sample names must be unique" = !anyDuplicated(tbl$sample_id),
    "Every patient sample must match the patient list" =
      !anyNA(tbl$arm[tbl$sample_group == "Patient"]),
    "Every patient sample must have a visit" =
      !anyNA(tbl$visit[tbl$sample_group == "Patient"])
  )
  tbl
}

# Which samples are in both of two sample tables?
compare_sample_sets <- function(a, b, label_a = "A", label_b = "B") {
  keys <- \(t) t |>
    filter(sample_group %in% c("Patient", "Donor")) |>
    distinct(sample_key, material)
  by <- c("sample_key", "material")
  tibble(
    Samples = c(paste("Only in", label_a), paste("Only in", label_b), "In both"),
    n = c(
      nrow(anti_join(keys(a), keys(b), by = by)),
      nrow(anti_join(keys(b), keys(a), by = by)),
      nrow(inner_join(keys(a), keys(b), by = by))
    )
  )
}


# --- Colours and plot theme shared by all reports ---
# Blue = FMT, orange = placebo, grey = donors (a reference, not a group)
arm_colours <- c(FMT = "#257de0", Placebo = "#f47230", Donor = "#666666")
arm_shapes <- c(FMT = 16, Placebo = 17, Donor = 15)
visit_labels <- c(b = "Baseline", v1 = "v1", v2 = "v2", v3 = "v3", v4 = "v4", v5 = "v5")

theme_chift <- function(base_size = 11) {
  theme_minimal(base_size = base_size) +
    theme(
      text = element_text(colour = "#191919"),
      axis.text = element_text(colour = "#666666"),
      axis.title = element_text(colour = "#666666"),
      panel.grid.major.x = element_blank(),
      panel.grid.minor = element_blank(),
      panel.grid.major.y = element_line(colour = "#e7e7e7", linewidth = 0.3),
      axis.line.x = element_line(colour = "#c2c2c2", linewidth = 0.4),
      legend.position = "top",
      legend.title = element_blank()
    )
}

# Alpha diversity by visit and treatment arm, with all samples shown.
# donor_values: adds the range and median of the donors as a grey reference.
# zero_line: adds a line at 0 (for change from baseline).
plot_alpha <- function(data, y, ylab, donor_values = NULL, zero_line = FALSE) {
  p <- ggplot(data, aes(x = visit, y = .data[[y]], colour = arm, shape = arm))

  if (!is.null(donor_values)) {
    p <- p +
      annotate("rect",
        xmin = -Inf, xmax = Inf,
        ymin = min(donor_values), ymax = max(donor_values),
        fill = "#666666", alpha = 0.10
      ) +
      geom_hline(
        yintercept = median(donor_values), colour = "#666666",
        linetype = "dashed", linewidth = 0.4
      ) +
      annotate("text",
        x = Inf, y = max(donor_values), label = "Donors: range and median",
        hjust = 1.05, vjust = -0.6, size = 3, colour = "#666666"
      )
  }
  if (zero_line) p <- p + geom_hline(yintercept = 0, colour = "#c2c2c2", linewidth = 0.4)

  p +
    geom_boxplot(
      position = position_dodge(width = 0.8), width = 0.55,
      outlier.shape = NA, fill = NA, linewidth = 0.4
    ) +
    geom_point(
      position = position_jitterdodge(jitter.width = 0.15, dodge.width = 0.8),
      size = 1.6, alpha = 0.75
    ) +
    scale_colour_manual(values = arm_colours[c("FMT", "Placebo")]) +
    scale_shape_manual(values = arm_shapes[c("FMT", "Placebo")]) +
    scale_x_discrete(labels = visit_labels) +
    labs(x = NULL, y = ylab) +
    theme_chift()
}
