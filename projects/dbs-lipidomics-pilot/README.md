# DBS–plasma lipidomics: an exploratory paired-sample pilot in R

Sara Kashkooli · Research portfolio · 2026

This project examines agreement between dried blood spot (DBS) and plasma lipid signals using publicly available LC-MS data. It considers signal magnitude, donor ordering and the effects of specimen type and signal normalization.

The analysis uses samples from ten healthy volunteers in MetaboLights study [MTBLS10722](https://www.ebi.ac.uk/metabolights/editor/MTBLS10722/files). Two illustrative lipid features were selected after inspection of the data. A calibration factor was estimated from the other nine donors for each held-out donor. Donor ordering, pooled QC variability and hematocrit sensitivity were examined separately.

**[Read the scientific report and aggregate results](https://sarakashkooli.github.io/dbs-lipidomics.html).**

## Running the analysis

The scripts use base R. Download the two input tables listed in [data/README.md](data/README.md) from the original study and place them in the data directory. Compare their SHA-256 checksums against [the recorded checksums](data/SHA256SUMS.txt).

From this project directory, run:

```sh
Rscript --vanilla analysis.R
```

This generates seven CSV tables, a session information file and a two-page PDF. Some generated files contain donor-level results. Keep those files local and do not upload them to this repository.

## Reproducibility

The workflow was rerun by Sara on 30 December 2026 in R 4.6.1 (Windows 10 x64). All 100 aggregate numeric fields matched the reference results within the specified tolerance, as did all text columns. The three uploaded result tables also matched the archived tables after normalizing line endings. The public folder contains the analysis and report scripts, rather than the private reference tables or their verification script.

## Scope and contributions

This is an exploratory secondary-data analysis, not a peer-reviewed article or a clinical validation study. The small sample and post hoc selection of two lipid features limit generalization. The original measurements and study are credited to the source investigators. ChatGPT assisted with initial study design, code, analysis, verification and writing; Sara personally reran the R workflow and supplied the outputs.

The original data, donor-level outputs and archived aggregate tables are not redistributed in this public code folder. Dataset-specific reuse terms are still being checked. No license for the third-party data or outputs is granted here. The Zenodo deposit remains a draft, not a published record.

## Source

Londoño-Osorio et al. Deep insights into microsampling technologies for global lipidomic profiling of human whole blood using high-throughput LC-MS. *Microchemical Journal* (2025). [DOI: 10.1016/j.microc.2025.113760](https://doi.org/10.1016/j.microc.2025.113760).

[MetaboLights study MTBLS10722](https://www.ebi.ac.uk/metabolights/editor/MTBLS10722/files)
