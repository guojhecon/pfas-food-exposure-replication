version 18.0

* Run Stata from the replication_package_public folder. If licensed data are
* stored elsewhere, edit only the raw-data and processed-data lines below.
global pfas_replication_root "`c(pwd)'"
global pfas_raw_data         "$pfas_replication_root/data/raw"
global pfas_processed_data   "$pfas_replication_root/data/processed"
global pfas_output           "$pfas_replication_root/output"

global pfas_table_output  "$pfas_output/tables"
global pfas_figure_output "$pfas_output/figures"
global pfas_analysis_version "baseline"

capture mkdir "$pfas_processed_data"
capture mkdir "$pfas_output"
capture mkdir "$pfas_table_output"
capture mkdir "$pfas_figure_output"
