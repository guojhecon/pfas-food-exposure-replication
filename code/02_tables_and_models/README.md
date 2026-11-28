# Tables and models

## Ordered Stata models

`00_run_all_models.do` initializes portable paths and executes:

1. `03_estimate_main_regressions.do`
2. `04_build_exposure_summary_tables.do`
3. `05_estimate_oaxaca_decompositions.do`
4. `06_estimate_sensitivity_models.do`
5. `07_estimate_multispecification_regressions.do`
6. `08_compare_weighting.do`
7. `09_estimate_log_exposure_models.do`
8. `10_analyze_income_distribution.do`
9. `11_estimate_state_wild_bootstrap.do`

Every model reads regenerated data from `data/processed/` and writes
aggregate results to `output/tables`.

## Formatting notebooks

- `01_build_source_tables.ipynb`: Supplementary Table 2.
- `02_build_item_matching_table.ipynb`: matched UPC counts and descriptions.
- `12_format_summary_and_oaxaca.ipynb`: Table 1 and shared Oaxaca plots.
- `13_build_sensitivity_outputs.ipynb`: seven-specification regression table,
  sensitivity comparisons, and income diagnostics.
- `14_build_publication_outputs.ipynb`: final manuscript/SI TeX and composite
  PNG figures.

The seven regression specifications are baseline, CT low, CT high,
national-only, selected-food exclusion, total household size, and adult
equivalence. CT low/high are exported by
`../01_data_and_exposure/02_build_ct_sensitivity.ipynb`; density conversion is
already part of the baseline.

The numbering records the original workflow. A rerun requires independent
access to the licensed inputs described in `../../data/raw/README.md`.
