# From Conceptual to Operational Metaverse: A Systematic Review and Technical Gap Analysis for Transportation

This repository contains the supplementary material, data files, and reproducibility artefacts for the article:

**"From Conceptual to Operational Metaverse: A Systematic Review and Technical Gap Analysis for Transportation" (2025).**

## 📁 Folder structure

### `/data/`
- `scopus_export.bib`: Original BibTeX export of all Scopus records matching the query.
- `wos_export.bib`: Original BibTeX export from Web of Science.
- `articles_raw_scopus.csv`: Raw CSV metadata exported from Scopus (before inclusion/exclusion).
- `articles_raw_wos.csv`: Raw CSV metadata exported from WoS.
- `articles_screened.csv`: Combined records (after deduplication and screening).
- `articles_final_included.csv`: Final corpus of 101 articles, after full-text eligibility assessment.

### `/scripts/`
- `prisma_selection.R`: R script used to apply PRISMA filtering steps.
- `cleaning_bibtex.R`: Optional script to clean/merge .bib files (remove duplicates, unify keys).

### `/checklist/`
- `PRISMA2020_checklist.pdf`: Completed PRISMA 2020 checklist used in the review protocol.

## 📜 License

This repository is released under the MIT License (see `LICENSE` file).
