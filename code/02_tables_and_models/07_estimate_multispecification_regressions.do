* Paths are initialized by 00_run_all_models.do before this script runs.
* Seven with-spending sensitivity regressions for a unified supplementary table.
* Prerequisites: refreshed baseline, alternative-exposure sensitivity and CT low/high data.
clear all
set more off

use "$pfas_processed_data/hhd_pfas_consumption_alternative_exposures.dta", clear
isid household_code year
assert _N == 138075
merge 1:1 household_code year using ///
    "$pfas_processed_data/hhd_pfas_consumption_ct_sensitivity.dta", ///
    keepusing(ct_baseline_check pfas_ind_ct_low pfas_ind_ct_high) assert(match) nogen
assert abs(ct_baseline_check-pfas_ind_baseline)<1e-8
assert !missing(projection_factor) & projection_factor>0
foreach x in Region Age Household_income Race_ethnicity Marital_status ///
    Employment Education Children18 WIC year household_code {
    assert !missing(`x')
}
assert pfas_ind_ct_low>=0 & !missing(pfas_ind_ct_low)
assert pfas_ind_ct_high>=pfas_ind_ct_low & !missing(pfas_ind_ct_high)

tempfile results
tempname results_post
postfile `results_post' str24 analysis str32 outcome str32 denominator str40 term ///
    double b double se double p double n double r2 using `results', replace
local specs "baseline ct_low ct_high national_only exclude_bpo total_household adult_equivalence"
foreach spec of local specs {
    local denominator household_size_dechild
    if "`spec'"=="baseline" local outcome pfas_ind_baseline
    if "`spec'"=="ct_low" local outcome pfas_ind_ct_low
    if "`spec'"=="ct_high" local outcome pfas_ind_ct_high
    if "`spec'"=="national_only" local outcome pfas_ind_national_only
    if "`spec'"=="exclude_bpo" local outcome pfas_ind_exclude_bpo
    if "`spec'"=="total_household" {
        local outcome pfas_ind_total_household
        local denominator household_size
    }
    if "`spec'"=="adult_equivalence" {
        local outcome pfas_ind_adult_equiv
        local denominator adult_equiv_scale
    }
    assert !missing(`outcome') & `outcome'>=0
    assert !missing(`denominator') & `denominator'>0
    capture drop spending_pc
    gen double spending_pc=12*avg_monthly_spending/`denominator'
    assert !missing(spending_pc) & spending_pc>0
    quietly reghdfe `outcome' ib0.Region i.Age i.Household_income ///
        i.Race_ethnicity i.Marital_status i.Employment i.Education ///
        i.Children18 i.WIC spending_pc [pweight=projection_factor], ///
        absorb(year) cluster(household_code)
    assert e(N)==138075
    local terms : colnames e(b)
    foreach term of local terms {
        if "`term'"!="_cons" & _se[`term']>0 {
            post `results_post' ("`spec'") ("`outcome'") ("`denominator'") ///
                ("`term'") (_b[`term']) (_se[`term']) ///
                (2*ttail(e(df_r),abs(_b[`term']/_se[`term']))) (e(N)) (e(r2))
        }
    }
}
postclose `results_post'
use `results', clear
isid analysis term
export delimited using "$pfas_table_output/multispecification_regressions.csv", replace
display "SEVEN_MODEL2_SENSITIVITIES_COMPLETE"
log close
