* Paths are initialized by 00_run_all_models.do before this script runs.
**************************************************
* Flexible Oaxaca decomposition: PFAS exposure
*
* Default inputs:
*   baseline      -> hhd_pfas_consumption_baseline.dta
*   national_only -> hhd_pfas_consumption_national_only.dta
*
* The published workflow estimates both baseline and national-only results.
**************************************************




capture program drop run_oaxaca_var
program define run_oaxaca_var
    syntax, VAR(name) BASE(string) FEATURE(string) OUTCOME(name) ///
        SPENDING(name) POSTNAME(name)

    levelsof `var', local(levels)
    foreach g of local levels {
        if `"`g'"' != `"`base'"' {
            preserve

            gen byte pairgrp = .
            replace pairgrp = 0 if `var' == `"`base'"'
            replace pairgrp = 1 if `var' == `"`g'"'
            keep if inlist(pairgrp, 0, 1)

            di "Running `feature': `base' vs `g'"

            * Observed projection-weighted difference in group means.
            quietly summarize `outcome' [aweight=projection_factor] if pairgrp == 0, meanonly
            scalar original_base_mean = r(mean)
            quietly summarize `outcome' [aweight=projection_factor] if pairgrp == 1, meanonly
            scalar original_gap = r(mean) - original_base_mean

            * No-intercept twofold decomposition from the comparison group's
            * perspective, using the base-group slope as reference.
            quietly oaxaca `outcome' `spending' [pweight=projection_factor], ///
                by(pairgrp) weight(0) detail swap ///
                model1(, noconstant) model2(, noconstant)

            matrix B = e(b)
            local c_gap      = colnumb(B, "overall:difference")
            local c_spending = colnumb(B, "explained:`spending'")
            local c_pattern  = colnumb(B, "unexplained:`spending'")

            scalar fitted_gap   = B[1, `c_gap']
            scalar endow_total  = B[1, `c_spending']
            scalar pattern_total = B[1, `c_pattern']

            post `postname' ///
                (`"`feature'"') ///
                (`"`base'"') ///
                (`"`g'"') ///
                (fitted_gap) ///
                (original_gap) ///
                (endow_total) ///
                (pattern_total)

            restore
        }
    }
end

local requested_specs "baseline national_only"

foreach requested_spec of local requested_specs {
    if `"`requested_spec'"' == "baseline" {
        local analysis "baseline"
    }
    else if inlist(`"`requested_spec'"', "national", "national_only") {
        local analysis "national_only"
    }
    else {
        display as error "Unsupported Oaxaca specification: `requested_spec'"
        exit 198
    }

    local input_file "$pfas_processed_data/hhd_pfas_consumption_`analysis'.dta"
    local output_stem "oaxaca_results_all_`analysis'"

    capture confirm file `"`input_file'"'
    if _rc {
        display as error "Missing Oaxaca input: `input_file'"
        exit 601
    }

    use `"`input_file'"', clear
    isid household_code year
    assert !missing(projection_factor) & projection_factor > 0
    assert !missing(household_size_dechild) & household_size_dechild > 0

    gen double annual_per_capita_spending = ///
        12 * avg_monthly_spending / household_size_dechild
    label variable annual_per_capita_spending ///
        "Annual food spending per household member aged 12 or older"
    assert !missing(annual_per_capita_spending) & annual_per_capita_spending > 0

    decode year,             gen(Year_s)
    decode Region,           gen(Region_s)
    decode Age,              gen(Age_s)
    decode Household_income, gen(Household_income_s)
    decode Race_ethnicity,   gen(Race_ethnicity_s)
    decode Marital_status,   gen(Marital_status_s)
    decode Employment,       gen(Employment_s)
    decode Education,        gen(Education_s)
    decode Children18,       gen(Children18_s)
    decode WIC,              gen(WIC_s)

    tempfile results
    tempname memhold
    postfile `memhold' ///
        str20 feature ///
        str30 base_group ///
        str30 comp_group ///
        double gap ///
        double original_gap ///
        double endow_total ///
        double pattern_total ///
        using `results', replace

    run_oaxaca_var, var(Year_s)             base("2021")          feature("Year")             outcome(pfas_ind) spending(annual_per_capita_spending) postname(`memhold')
    run_oaxaca_var, var(Region_s)           base("Mid Atlantic")  feature("Region")           outcome(pfas_ind) spending(annual_per_capita_spending) postname(`memhold')
    run_oaxaca_var, var(Age_s)              base("<30")           feature("Age")              outcome(pfas_ind) spending(annual_per_capita_spending) postname(`memhold')
    run_oaxaca_var, var(Household_income_s) base("<29,999")       feature("Household income") outcome(pfas_ind) spending(annual_per_capita_spending) postname(`memhold')
    run_oaxaca_var, var(Race_ethnicity_s)   base("Asian")         feature("Race ethnicity")   outcome(pfas_ind) spending(annual_per_capita_spending) postname(`memhold')
    run_oaxaca_var, var(Employment_s)       base("Full-time")     feature("Employment")       outcome(pfas_ind) spending(annual_per_capita_spending) postname(`memhold')
    run_oaxaca_var, var(Education_s)        base("< High school") feature("Education")        outcome(pfas_ind) spending(annual_per_capita_spending) postname(`memhold')
    run_oaxaca_var, var(Marital_status_s)   base("No")            feature("Marital")          outcome(pfas_ind) spending(annual_per_capita_spending) postname(`memhold')
    run_oaxaca_var, var(Children18_s)       base("No")            feature("Children")         outcome(pfas_ind) spending(annual_per_capita_spending) postname(`memhold')
    run_oaxaca_var, var(WIC_s)              base("No")            feature("WIC")              outcome(pfas_ind) spending(annual_per_capita_spending) postname(`memhold')

    postclose `memhold'
    use `results', clear

    gen endow_share   = endow_total / gap
    gen pattern_share = pattern_total / gap
    gen label = feature + ": " + comp_group

    order feature base_group comp_group label original_gap gap ///
        endow_total pattern_total endow_share pattern_share

    save "$pfas_processed_data/`output_stem'.dta", replace
    export delimited using "$pfas_table_output/`output_stem'.csv", replace
    display as result "Saved Oaxaca specification: `analysis'"
}
