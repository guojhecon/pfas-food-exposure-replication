* Paths are initialized by 00_run_all_models.do before this script runs.
* Income diagnostics: separate outcome scale, sample, covariate and tail effects.
* Run from the package root after config/00_stata_config.do.
clear all
set more off
use "$pfas_processed_data/hhd_pfas_consumption_baseline.dta", clear
isid household_code year
assert _N == 138075
assert pfas_ind >= 0 & !missing(pfas_ind)
assert projection_factor > 0 & !missing(projection_factor)
gen double spending_1k = 12*avg_monthly_spending/household_size_dechild/1000
gen double ln_exposure = ln(pfas_ind) if pfas_ind > 0
foreach x in household_code year Household_income Region Age Race_ethnicity ///
    Marital_status Employment Education Children18 WIC spending_1k {
    assert !missing(`x')
}
count if pfas_ind == 0
assert r(N) == 352

* Pooled weighted 99th percentile among positive observations (step-CDF rule).
preserve
keep if pfas_ind > 0
sort pfas_ind
egen double total_weight = total(projection_factor)
gen double cumulative_weight = sum(projection_factor)/total_weight
quietly summarize pfas_ind if cumulative_weight >= .99, meanonly
scalar income_p99 = r(min)
restore
gen double capped_exposure = min(pfas_ind,scalar(income_p99)) if pfas_ind > 0

local demographics "ib0.Region i.Age i.Race_ethnicity i.Marital_status i.Employment i.Education i.Children18 i.WIC"
tempfile estimates
tempname results
postfile `results' str16 sample str16 outcome str24 stage byte income_code ///
    double b se p n r2 df_r cap_p99 using `estimates', replace
foreach sample in all positive {
    local condition ""
    local outcomes "level"
    if "`sample'" == "positive" {
        local condition "if pfas_ind > 0"
        local outcomes "level log capped_level"
    }
    foreach outcome of local outcomes {
        local y pfas_ind
        if "`outcome'" == "log" local y ln_exposure
        if "`outcome'" == "capped_level" local y capped_exposure
        foreach stage in income_only year demographics spending {
            local add ""
            if inlist("`stage'", "demographics", "spending") local add "`demographics'"
            if "`stage'" == "spending" local add "`add' spending_1k"
            if "`stage'" == "income_only" {
                quietly regress `y' ib0.Household_income `condition' ///
                    [pweight=projection_factor], vce(cluster household_code)
            }
            else {
                quietly reghdfe `y' ib0.Household_income `add' `condition' ///
                    [pweight=projection_factor], absorb(year) cluster(household_code)
            }
            forvalues j=1/4 {
                local term "`j'.Household_income"
                post `results' ("`sample'") ("`outcome'") ("`stage'") (`j') ///
                    (_b[`term']) (_se[`term']) ///
                    (2*ttail(e(df_r),abs(_b[`term']/_se[`term']))) ///
                    (e(N)) (e(r2)) (e(df_r)) (scalar(income_p99))
            }
        }
    }
}
postclose `results'
use `estimates', clear
export delimited using "$pfas_table_output/income_distribution_regressions.csv", replace
display "INCOME_DIAGNOSTICS_COMPLETE"
log close
