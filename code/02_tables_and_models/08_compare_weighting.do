* Paths are initialized by 00_run_all_models.do before this script runs.
use "$pfas_processed_data/hhd_pfas_consumption_baseline.dta", clear
gen double spending=12*avg_monthly_spending/household_size_dechild
tempname results
postfile `results' str12 weighting byte model str40 term double b se p using "/tmp/pfas_weighting_regression.dta", replace
foreach weighting in unweighted weighted {
    local w ""
    if "`weighting'"=="weighted" local w "[pweight=projection_factor]"
    forvalues model=1/2 {
        local add ""
        if `model'==2 local add "spending"
        quietly reghdfe pfas_ind ib0.Region i.Age i.Household_income i.Race_ethnicity i.Marital_status i.Employment i.Education i.Children18 i.WIC `add' `w', absorb(year) cluster(household_code)
        local terms : colnames e(b)
        foreach term of local terms {
            if _se[`term']>0 {
                post `results' ("`weighting'") (`model') ("`term'") (_b[`term']) (_se[`term']) (2*ttail(e(df_r),abs(_b[`term']/_se[`term'])))
            }
        }
    }
}
postclose `results'
use "/tmp/pfas_weighting_regression.dta", clear
export delimited using "$pfas_table_output/weighting_regression_comparison.csv", replace
do "$pfas_replication_root/code/02_tables_and_models/04_build_exposure_summary_tables.do"
