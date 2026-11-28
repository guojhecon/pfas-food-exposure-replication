* Paths are initialized by 00_run_all_models.do before this script runs.
capture program drop write_exposure_summary
program define write_exposure_summary
    syntax using/, TEXfile(string) CSVfile(string)

    use `using', clear
    isid household_code year
    assert !missing(pfas_ind)
    assert pfas_ind >= 0

    capture confirm numeric variable year
    if !_rc {
        local year_label : value label year
        if `"`year_label'"' != "" {
            decode year, gen(year_numeric)
            destring year_numeric, replace
            drop year
            rename year_numeric year
        }
    }

    gen double l_pfas = ln(pfas_ind)
    gen double squared_pfas = pfas_ind^2
    collapse ///
        (mean) mean = pfas_ind ///
        (mean) second_moment = squared_pfas ///
        (min)  min  = pfas_ind ///
        (p25)  p25  = pfas_ind ///
        (p50)  med  = pfas_ind ///
        (p75)  p75  = pfas_ind ///
        (max)  max  = pfas_ind ///
        (mean) lmean = l_pfas [aweight=projection_factor], by(year)
    gen double sd = sqrt(max(0, second_moment - mean^2))
    gen double geo_mean = exp(lmean)
    order year geo_mean mean sd min p25 med p75 max
    sort year
    assert _N == 3
    assert year[1] == 2021 & year[2] == 2022 & year[3] == 2023

    export delimited year geo_mean mean sd min p25 med p75 max using `"`csvfile'"', replace

    file open summary_fh using `"`texfile'"', write replace
    forvalues i = 1/`=_N' {
        local yr  = year[`i']
        local g   : display %9.2f geo_mean[`i']
        local m   : display %9.2f mean[`i']
        local sdv : display %9.2f sd[`i']
        local mn  : display %9.2f min[`i']
        local q25 : display %9.2f p25[`i']
        local md  : display %9.2f med[`i']
        local q75 : display %9.2f p75[`i']
        local mx  : display %9.2f max[`i']
        file write summary_fh "`yr' & `g' & `m' & `sdv' & `mn' & `q25' & `md' & `q75' & `mx' \\" _n
    }
    file close summary_fh
end

write_exposure_summary using "$pfas_processed_data/household_pfas_baseline.dta", ///
    texfile("$pfas_table_output/pfas_summary_body.tex") ///
    csvfile("$pfas_table_output/pfas_summary_baseline.csv")

write_exposure_summary using "$pfas_processed_data/household_pfas_sensitivity.dta", ///
    texfile("$pfas_table_output/pfas_summary_body_sensitivity.tex") ///
    csvfile("$pfas_table_output/pfas_summary_sensitivity.csv")
