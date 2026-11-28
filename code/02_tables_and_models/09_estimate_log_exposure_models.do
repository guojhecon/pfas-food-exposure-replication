* Paths are initialized by 00_run_all_models.do before this script runs.
clear all
set more off



use "$pfas_processed_data/hhd_pfas_consumption_baseline.dta", clear
isid household_code year
assert _N == 138075
assert !missing(projection_factor) & projection_factor > 0
count if pfas_ind == 0
assert r(N) == 352
assert pfas_ind >= 0 & !missing(pfas_ind)

gen double ln_pfas_ind = ln(pfas_ind) if pfas_ind > 0
assert !missing(household_size_dechild) & household_size_dechild > 0
capture drop annual_pc_grocery_spending_1k
gen double annual_pc_grocery_spending_1k = ///
    12 * avg_monthly_spending / household_size_dechild / 1000
label variable annual_pc_grocery_spending_1k ///
    "Annual per-capita grocery spending (1,000 USD)"

local controls "ib0.Region i.Age i.Household_income i.Race_ethnicity i.Marital_status i.Employment i.Education i.Children18 i.WIC"

reghdfe ln_pfas_ind `controls' [pweight=projection_factor], cluster(household_code) absorb(year)
assert e(N) == 137723
estimates store LogModel1

reghdfe ln_pfas_ind `controls' annual_pc_grocery_spending_1k [pweight=projection_factor], cluster(household_code) absorb(year)
assert e(N) == 137723
estimates store LogModel2

esttab LogModel1 LogModel2 using "$pfas_table_output/log_exposure_regression.csv", ///
    replace label ///
    cells("b(fmt(%9.5f) star) se(fmt(%9.5f) par)") ///
    star(* 0.10 ** 0.05 *** 0.01) ///
    mtitles("Without spending" "With spending") ///
    nobaselevels noomitted drop(_cons) collabels(none) ///
    stats(N r2, fmt(%12.0f %9.5f) labels("Observations" "R-squared")) ///
    varwidth(50) varlabels(annual_pc_grocery_spending_1k "Annual per-capita grocery spending (1,000 USD)")

esttab LogModel1 LogModel2 using "$pfas_table_output/log_exposure_regression_esttab.tex", ///
    replace label fragment booktabs nolines ///
    cells("b(fmt(%9.3f) star) se(fmt(%9.3f) par)") ///
    star(* 0.10 ** 0.05 *** 0.01) ///
    nonumbers nomtitles collabels(none) ///
    nobaselevels noomitted drop(_cons) ///
    stats(N r2, fmt(%9.0fc %9.2f) labels("Observations" "\$R^2\$")) ///
    varwidth(45) ///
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
       annual_pc_grocery_spending_1k "Annual per-capita grocery spending (\char36 1,000s)") ///
    refcat(1.Region "\textbf{Region} (reference: Mid Atlantic)" ///
       1.Age "\addlinespace \textbf{Age} (reference: \$<30\$)" ///
       1.Household_income "\addlinespace \textbf{Household income} (reference: \$<\char36 30{,}000\$)" ///
       2.Race_ethnicity "\addlinespace \textbf{Race and ethnicity} (reference: Asian)" ///
       1.Marital_status "\addlinespace \textbf{Married} (reference: No)" ///
       1.Employment "\addlinespace \textbf{Employment} (reference: Full-time)" ///
       1.Education "\addlinespace \textbf{Education} (reference: high school or less)" ///
       1.Children18 "\addlinespace \textbf{Children under 18} (reference: No)" ///
       1.WIC "\addlinespace \textbf{WIC} (reference: No)", nolabel) ///
    prehead("\begingroup" "\scriptsize" "\setstretch{1}" ///
       "\renewcommand{\arraystretch}{0.9}" ///
       "\setlength{\tabcolsep}{4pt}" ///
       "\begin{longtable}{@{}lrrrr@{}}" ///
       "\caption{Regression results using log PFAS exposure}" ///
       "\label{tab:reg_log_exposure}\\" ///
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
       "\textit{Notes:} The outcome is log annual per-capita PFOA+PFOS exposure. Both models include year fixed effects and the covariates in main-text Table~3; Model~2 adds annual per-capita grocery spending (household spending divided by household size excluding children aged 12 or younger), in \char36 1,000s. The 352 zero-exposure observations (0.255\%) are excluded. Standard errors are clustered by household. For indicators, percentage differences are \(100[\exp(\hat\beta)-1]\). *, **, and *** indicate significance at the 10\%, 5\%, and 1\% levels." ///
       "\end{minipage}" ///
       "\endgroup") ///
    substitute(\_ _)
