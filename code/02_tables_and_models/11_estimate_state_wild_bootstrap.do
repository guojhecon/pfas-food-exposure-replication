* Paths are initialized by 00_run_all_models.do before this script runs.
clear all
set more off



use "$pfas_processed_data/hhd_pfas_consumption_baseline.dta", clear
isid household_code year
assert _N == 138075
assert !missing(projection_factor) & projection_factor > 0
encode fips_state_desc, gen(state_cluster)
egen byte state_tag = tag(state_cluster)
count if state_tag
assert r(N) == 49
drop state_tag
capture confirm variable annual_pc_grocery_spending
if _rc {
    assert !missing(household_size_dechild) & household_size_dechild > 0
    gen double annual_pc_grocery_spending = ///
        12 * avg_monthly_spending / household_size_dechild
}
assert abs(annual_pc_grocery_spending - ///
    12 * avg_monthly_spending / household_size_dechild) < 1e-7

putexcel set "$pfas_table_output/full_state_wildbootstrap.xlsx", ///
    sheet("Model 1") replace
putexcel A1 = ("Constraint") B1 = ("Estimate") ///
    C1 = ("Wild-bootstrap p-value")

* Full Model 1 inference: all reported coefficients except absorbed year effects.
wildbootstrap areg pfas_ind ib0.Region i.Age i.Household_income ///
    i.Race_ethnicity i.Marital_status i.Employment i.Education ///
    i.Children18 i.WIC [pweight=projection_factor], absorb(year) cluster(state_cluster) ///
    reps(1000) rseed(20260916) noci
matrix W1 = e(wboot)
assert colsof(W1) == 3
matrix W1_export = W1[1...,1], W1[1...,3]
local n1 = e(n_wbcns)
forvalues i = 1/`n1' {
    local row = `i' + 1
    local cname "`e(wb_cns`i')'"
    putexcel A`row' = ("`cname'")
}
putexcel B2 = matrix(W1_export)
matrix list W1

putexcel set "$pfas_table_output/full_state_wildbootstrap.xlsx", ///
    sheet("Model 2") modify
putexcel A1 = ("Constraint") B1 = ("Estimate") ///
    C1 = ("Wild-bootstrap p-value")

* Full Model 2 inference: all reported coefficients, including spending.
wildbootstrap areg pfas_ind ib0.Region i.Age i.Household_income ///
    i.Education i.Race_ethnicity i.Marital_status i.Employment ///
    i.Children18 i.WIC annual_pc_grocery_spending [pweight=projection_factor], absorb(year) ///
    cluster(state_cluster) reps(1000) rseed(20260917) noci
matrix W2 = e(wboot)
assert colsof(W2) == 3
matrix W2_export = W2[1...,1], W2[1...,3]
local n2 = e(n_wbcns)
forvalues i = 1/`n2' {
    local row = `i' + 1
    local cname "`e(wb_cns`i')'"
    putexcel A`row' = ("`cname'")
}
putexcel B2 = matrix(W2_export)
matrix list W2

putexcel set "$pfas_table_output/full_state_wildbootstrap.xlsx", ///
    sheet("Notes") modify
putexcel A1 = ("Notes")
putexcel A2 = ("Wild cluster bootstrap inference uses 1,000 replications, Rademacher weights, and 49 state-level clusters (48 states plus Washington, DC). Both models absorb year fixed effects and include the household controls reported in main-text Table 3; Model 2 additionally controls for annual per-capita grocery spending, reported in U.S. dollars.")

putexcel set "$pfas_table_output/full_state_wildbootstrap.xlsx", ///
    sheet("Metadata") modify
putexcel A1 = ("Statistic") B1 = ("Value")
putexcel A2 = ("Observations") B2 = (138075)
putexcel A3 = ("State clusters") B3 = (49)
putexcel A4 = ("Model 1 seed") B4 = (20260916)
putexcel A5 = ("Model 2 seed") B5 = (20260917)

exit, clear
