# Table outputs

This directory contains aggregate CSV/XLSX model checks and the TeX tables used
by the manuscript and Supplementary Information.

Key generators:

- `01_build_source_tables.ipynb`: source-level analytical information.
- `02_build_item_matching_table.ipynb`: matched UPC counts and descriptions.
- `12_format_summary_and_oaxaca.ipynb`: main summary and decomposition outputs.
- `13_build_sensitivity_outputs.ipynb`: sensitivity tables and diagnostics.
- `14_build_publication_outputs.ipynb`: final publication formatting.

`item_exposure_ct_sensitivity.tex` is generated from the density-adjusted
baseline and changes only CT mass assumptions. `sensitivity_model2_all.tex`
contains the seven-specification regression comparison.

The manually drawn Supplementary Table 1 is maintained separately at
`code/04_publication_templates/01_supplementary_table1.tex` and is therefore
not generated into this directory.
