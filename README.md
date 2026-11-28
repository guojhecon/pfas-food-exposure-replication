# PFAS dietary-exposure replication package

This public package contains the analysis code and aggregate tables and PNG
figures used in the npj Emerging Contaminants manuscript and Supplementary
Information. Files are numbered in execution order and named by function.

## Data-access boundary

Licensed NielsenIQ Consumer Panel purchase and household files are not included.
Researchers must obtain independent access through the Kilts Center for
Marketing and arrange the inputs as documented in `data/raw/README.md`.
Intermediate household- and purchase-level files belong in `data/processed/`
and must not be shared publicly.

The repository contains only source code, public/study-created input
instructions, and aggregate publication outputs. It contains no credentials,
researcher home-directory paths, mounted-drive paths, or household-level data.

## Software

- Python environment: `config/environment.yml`
- Stata 18 and the packages listed in `config/STATA_ENVIRONMENT.md`
- A TeX installation with `pdflatex` and `pdftoppm`; temporary PDFs used to
  assemble multi-panel figures are deleted, and only PNG figures are retained

## Code order and data restriction

The public package is an inspectable code archive, not a directly executable
data release. The licensed NielsenIQ inputs are not distributed, so the
included aggregate results cannot be rebuilt without independent data access.
The numbered files document the original execution order:

1. concentration harmonization and UPC matching;
2. baseline household-year exposure construction;
3. count-unit (CT) lower/upper sensitivity bounds;
4. national-only, selected-food exclusion, and alternative-denominator data;
5. source and item-matching tables;
6. baseline and sensitivity models in Stata;
7. publication table formatting and PNG figure assembly; and
8. final publication formatting.

The baseline already applies densities of 1.030 kg/L to milk and 0.918 kg/L to
olive oil. Step `02_build_ct_sensitivity.ipynb` changes only count-unit records;
it does not retain a separate density sensitivity specification.

Researchers with authorized access can configure the input locations in
`code/project_paths.py` and run the numbered notebooks and Stata files in this
order. The state wild-cluster bootstrap is `11_estimate_state_wild_bootstrap.do`.

## Publication outputs

Aggregate TeX tables are written to `output/tables/`. Main and supplementary
figures are written as PNG files under `output/figures/`. Formal figure legends
and supplementary figure notes are maintained in
`code/04_publication_templates/`.

Supplementary Table 1 is a manually maintained publication table stored as
`code/04_publication_templates/01_supplementary_table1.tex`; it is not rebuilt
or numerically modified by the replication code.

## Directory structure

- `code/01_data_and_exposure/`: numbered exposure-construction notebooks
- `code/02_tables_and_models/`: numbered model and publication-output steps
- `code/03_figure_layouts/`: numbered main-figure layouts
- `code/04_publication_templates/`: numbered legend/note templates
- `config/`: Python and Stata environments
- `data/raw/`: input layout instructions; licensed inputs are not distributed
- `data/processed/`: empty placeholder for restricted intermediates
- `output/`: aggregate tables and PNG figures
