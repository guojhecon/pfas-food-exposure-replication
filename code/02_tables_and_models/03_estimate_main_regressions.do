* Paths are initialized by 00_run_all_models.do before this script runs.
use "$pfas_processed_data/hhd_pfas_consumption_baseline.dta", clear
isid household_code year
assert _N == 138075
assert !missing(projection_factor) & projection_factor > 0
assert !missing(household_size_dechild) & household_size_dechild > 0
capture drop annual_pc_grocery_spending
gen double annual_pc_grocery_spending = ///
    12 * avg_monthly_spending / household_size_dechild
label variable annual_pc_grocery_spending ///
    "Annual per-capita grocery spending (USD)"

reghdfe pfas_ind ib0.Region i.Age i.Household_income i.Race_ethnicity i.Marital_status i.Employment i.Education i.Children18 i.WIC [pweight=projection_factor], cluster(household_code) a(year)
estimates store Model1

reghdfe pfas_ind ib0.Region i.Age i.Household_income i.Education i.Race_ethnicity i.Marital_status i.Employment i.Children18 i.WIC annual_pc_grocery_spending [pweight=projection_factor], cluster(household_code) a(year)
estimates store Model2

* Export the final manuscript table directly in the same longtable style used
* for the Supplementary Appendix regression tables.
esttab Model1 Model2 using "$pfas_table_output/reg.tex", ///
    replace label fragment booktabs nolines ///
    cells("b(fmt(%9.2fc) star) se(fmt(%9.2fc) par)") ///
    star(* 0.10 ** 0.05 *** 0.01) ///
    nonumbers nomtitles collabels(none) ///
    nobaselevels noomitted drop(_cons) ///
    stats(N r2, fmt(%9.0fc %9.2f) labels("Observations" "\$R^2\$")) ///
    varwidth(35) ///
    varlabels(1.Age "30--34" ///
       2.Age "35--39" ///
       3.Age "40--44" ///
       4.Age "45--49" ///
       5.Age "50--54" ///
       6.Age "55--64" ///
       1.Education "Some college / college graduate" ///
       2.Education "Postgraduate" ///
       7.Age "\$65+\$" ///
       1.Household_income "\char36 30,000--49,999" ///
       2.Household_income "\char36 50,000--69,999" ///
       3.Household_income "\char36 70,000--99,999" ///
       4.Household_income "\$\char36 100,000+\$" ///
       annual_pc_grocery_spending "Annual per-capita grocery spending (USD)") ///
    refcat(1.Region "\textbf{Region} (reference: Mid Atlantic)" ///
       1.Age "\addlinespace \textbf{Age} (reference: \$<30\$)" ///
       1.Household_income "\addlinespace \textbf{Household income} (reference: \$<\char36 30{,}000\$)" ///
       2.Race_ethnicity "\addlinespace \textbf{Race and ethnicity} (reference: Asian)" ///
       1.Marital_status "\addlinespace \textbf{Marital status} (reference: No)" ///
       1.Employment "\addlinespace \textbf{Employment} (reference: Full-time)" ///
       1.Education "\addlinespace \textbf{Education} (reference: high school or less)" ///
       1.Children18 "\addlinespace \textbf{Children under 18} (reference: No)" ///
       1.WIC "\addlinespace \textbf{WIC} (reference: No)", nolabel) ///
    prehead("\begingroup" "\scriptsize" "\setstretch{1}" ///
       "\renewcommand{\arraystretch}{1.1}" ///
       "\setlength{\tabcolsep}{4pt}" ///
       "\begin{longtable}{@{}lrrrr@{}}" ///
       "\caption{Regression results}" ///
       "\label{tab:reg}\\" ///
       "\toprule" ///
       "& \multicolumn{2}{c}{(1) Without spending} & \multicolumn{2}{c}{(2) With spending} \\" ///
       "\cmidrule(lr){2-3}\cmidrule(lr){4-5}" ///
       "Variable & Estimate & SE & Estimate & SE \\" ///
       "\midrule" ///
       "\endfirsthead" ///
       "\multicolumn{5}{l}{\textit{Table \thetable\ continued}}\\" ///
       "\toprule" ///
       "& \multicolumn{2}{c}{(1) Without spending} & \multicolumn{2}{c}{(2) With spending} \\" ///
       "\cmidrule(lr){2-3}\cmidrule(lr){4-5}" ///
       "Variable & Estimate & SE & Estimate & SE \\" ///
       "\midrule" ///
       "\endhead" ///
       "\midrule" ///
       "\multicolumn{5}{r}{\textit{Continued on next page}}\\" ///
       "\endfoot" ///
       "\bottomrule" ///
       "\endlastfoot") ///
    prefoot("\addlinespace") ///
    postfoot("\end{longtable}" ///
       "" ///
       "\begin{minipage}{0.95\linewidth}" ///
       "\scriptsize" ///
       "\textit{Notes:} The outcome is annual household per-capita PFOA+PFOS exposure (ng). Both models include the listed covariates and year fixed effects; Model~2 adds annual per-capita grocery spending (annual household spending divided by household size excluding children aged 12 or younger), in U.S. dollars. Standard errors are clustered by household (61,532 clusters). State-level wild-cluster-bootstrap inference using 49 clusters is reported in Supplementary Table 7. *, **, and *** indicate significance at the 10\%, 5\%, and 1\% levels." ///
       "\end{minipage}" ///
       "\\" ///
       "\\" ///
       "\endgroup") ///
    substitute(\_ _)

esttab Model1 Model2 using "$pfas_table_output/household_char_reg.csv", ///
    replace label ///
    cells("b(fmt(%9.2f) star) se(fmt(%9.2f) par)") ///
    star(* 0.10 ** 0.05 *** 0.01) ///
    mtitles("Without Spending" "With Spending") ///
    nobaselevels noomitted drop(_cons) ///
    collabels(none) stats(N r2, fmt(%12.0f %9.2f) labels("Observations" "R-squared")) ///
    varwidth(45) varlabels(annual_pc_grocery_spending "Annual per-capita grocery spending (USD)") ///
	refcat(1.year "Year (ref: 2021)" ///
       1.Region "Region (ref: Mid Atlantic)" ///
       1.Age "Age (ref: <30)" ///
       1.Household_income "Household income (ref: <29,999)" ///
       1.Education "Education (ref: < High school)" ///
       2.Race_ethnicity "Race ethnicity (ref: Asian)" ///
       1.Employment "Employment (ref: Full-time)" ///
       1.Children18 "Children18 (ref: NO)" ///
       1.Marital_status "Marital status (ref: NO)" ///
       1.WIC "WIC (ref: NO)" , nolabel)

preserve
import delimited "$pfas_table_output/household_char_reg.csv", delimiter(",") varnames(nonames) stringcols(_all) clear
foreach v of varlist _all {
    replace `v' = subinstr(`v', "=" + char(34), "", 1)
    replace `v' = subinstr(`v', char(34), "", .)
    replace `v' = strtrim(`v')
}
export excel using "$pfas_table_output/household_char_reg.xlsx", replace
restore
