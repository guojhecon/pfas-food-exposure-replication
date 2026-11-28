* Paths are initialized by 00_run_all_models.do before this script runs.
**************************************************
* Sensitivity checks in one auditable file
* 1. National-market concentration records only
* 2. Exclude butter, potatoes, and olive oil
* 3. Total-household and adult-equivalence denominators
**************************************************




use "$pfas_processed_data/hhd_pfas_consumption_alternative_exposures.dta", clear
isid household_code year
assert _N == 138075
assert !missing(projection_factor) & projection_factor > 0
assert !missing(household_size) & household_size > 0
assert !missing(household_size_dechild) & household_size_dechild > 0
assert !missing(adult_equiv_scale) & adult_equiv_scale > 0

decode Region,           gen(Region_s)
decode Age,              gen(Age_s)
decode Race_ethnicity,   gen(Race_ethnicity_s)
decode Children_0_12,    gen(Children_0_12_s)

tempfile decomposition_results
tempname decomposition_post
postfile `decomposition_post' ///
    str40 analysis ///
    str20 feature ///
    str30 base_group ///
    str30 comp_group ///
    double gap ///
    double original_gap ///
    double spending_component ///
    double composition_component ///
    using `decomposition_results', replace

capture program drop run_sensitivity_oaxaca
program define run_sensitivity_oaxaca
    syntax, VAR(name) BASE(string) FEATURE(string) ANALYSIS(string) ///
        OUTCOME(name) SPENDING(name) POSTNAME(name)

    levelsof `var', local(levels)
    foreach g of local levels {
        if `"`g'"' != `"`base'"' {
            preserve
            gen byte pairgrp = .
            replace pairgrp = 0 if `var' == `"`base'"'
            replace pairgrp = 1 if `var' == `"`g'"'
            keep if inlist(pairgrp, 0, 1)

            quietly summarize `outcome' [aweight=projection_factor] if pairgrp == 0, meanonly
            scalar original_base_mean = r(mean)
            quietly summarize `outcome' [aweight=projection_factor] if pairgrp == 1, meanonly
            scalar original_gap = r(mean) - original_base_mean

            quietly oaxaca `outcome' `spending' [pweight=projection_factor], ///
                by(pairgrp) weight(0) detail swap ///
                model1(, noconstant) model2(, noconstant)

            matrix B = e(b)
            local c_gap = colnumb(B, "overall:difference")
            local c_spending = colnumb(B, "explained:`spending'")
            local c_composition = colnumb(B, "unexplained:`spending'")

            post `postname' ///
                (`"`analysis'"') ///
                (`"`feature'"') ///
                (`"`base'"') ///
                (`"`g'"') ///
                (B[1, `c_gap']) ///
                (original_gap) ///
                (B[1, `c_spending']) ///
                (B[1, `c_composition'])
            restore
        }
    }
end

* All five analyses use the same sample, weights, covariates, and Oaxaca rule.
local analyses "baseline national_only exclude_bpo total_household adult_equivalence"
local model_names ""

foreach analysis of local analyses {
    if `"`analysis'"' == "baseline" {
        local outcome pfas_ind_baseline
        local denominator household_size_dechild
        local short b
    }
    else if `"`analysis'"' == "national_only" {
        local outcome pfas_ind_national_only
        local denominator household_size_dechild
        local short n
    }
    else if `"`analysis'"' == "exclude_bpo" {
        local outcome pfas_ind_exclude_bpo
        local denominator household_size_dechild
        local short x
    }
    else if `"`analysis'"' == "total_household" {
        local outcome pfas_ind_total_household
        local denominator household_size
        local short t
    }
    else if `"`analysis'"' == "adult_equivalence" {
        local outcome pfas_ind_adult_equiv
        local denominator adult_equiv_scale
        local short a
    }

    capture drop sensitivity_spending
    gen double sensitivity_spending = 12 * avg_monthly_spending / `denominator'
    assert !missing(sensitivity_spending) & sensitivity_spending > 0

    run_sensitivity_oaxaca, var(Region_s) base("Mid Atlantic") feature("Region") ///
        analysis("`analysis'") outcome(`outcome') spending(sensitivity_spending) ///
        postname(`decomposition_post')
    run_sensitivity_oaxaca, var(Age_s) base("<30") feature("Age") ///
        analysis("`analysis'") outcome(`outcome') spending(sensitivity_spending) ///
        postname(`decomposition_post')
    run_sensitivity_oaxaca, var(Race_ethnicity_s) base("Asian") feature("Race ethnicity") ///
        analysis("`analysis'") outcome(`outcome') spending(sensitivity_spending) ///
        postname(`decomposition_post')
    run_sensitivity_oaxaca, var(Children_0_12_s) base("No") feature("Children 0-12") ///
        analysis("`analysis'") outcome(`outcome') spending(sensitivity_spending) ///
        postname(`decomposition_post')

    * Same weighted regression specification as the main table. Model 2 uses
    * the same denominator for exposure and grocery spending in each check.
    quietly reghdfe `outcome' ib0.Region i.Age i.Household_income ///
        i.Race_ethnicity i.Marital_status i.Employment i.Education ///
        i.Children18 i.WIC [pweight=projection_factor], ///
        cluster(household_code) absorb(year)
    estimates store m1_`short'

    quietly reghdfe `outcome' ib0.Region i.Age i.Household_income ///
        i.Race_ethnicity i.Marital_status i.Employment i.Education ///
        i.Children18 i.WIC sensitivity_spending [pweight=projection_factor], ///
        cluster(household_code) absorb(year)
    estimates store m2_`short'

    local model_names `"`model_names' m1_`short' m2_`short'"'
}

postclose `decomposition_post'

preserve
use `decomposition_results', clear
gen spending_share = spending_component / gap
gen composition_share = composition_component / gap
order analysis feature base_group comp_group original_gap gap spending_component composition_component spending_share composition_share
save "$pfas_processed_data/sensitivity_oaxaca.dta", replace
export delimited using "$pfas_table_output/sensitivity_oaxaca.csv", replace
restore

esttab `model_names' using "$pfas_table_output/sensitivity_regressions.csv", ///
    replace csv label ///
    cells("b(fmt(%9.3f) star) se(fmt(%9.3f) par)") ///
    star(* 0.10 ** 0.05 *** 0.01) ///
    mtitles("Baseline M1" "Baseline M2" ///
            "National only M1" "National only M2" ///
            "Exclude BPO M1" "Exclude BPO M2" ///
            "Total HH M1" "Total HH M2" ///
            "Adult equiv M1" "Adult equiv M2") ///
    nobaselevels noomitted drop(_cons) ///
    stats(N r2, fmt(%12.0f %9.3f) labels("Observations" "R-squared"))
