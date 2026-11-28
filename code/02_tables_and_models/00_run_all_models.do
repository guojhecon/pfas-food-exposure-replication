**************************************************
* Ordered Stata model workflow.
* Open Stata in the replication_package_public folder before running.
**************************************************
version 18.0
set more off

do "config/00_stata_config.do"

local scripts ///
    03_estimate_main_regressions.do ///
    04_build_exposure_summary_tables.do ///
    05_estimate_oaxaca_decompositions.do ///
    06_estimate_sensitivity_models.do ///
    07_estimate_multispecification_regressions.do ///
    08_compare_weighting.do ///
    09_estimate_log_exposure_models.do ///
    10_analyze_income_distribution.do ///
    11_estimate_state_wild_bootstrap.do

foreach script of local scripts {
    display as text "Running `script'"
    do "code/02_tables_and_models/`script'"
}

display as result "All Stata model files completed."
