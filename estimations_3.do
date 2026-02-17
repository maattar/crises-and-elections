version 17

clear
spmatrix clear

set more off

cd "C:\Users\maatt\Google Drive\ATK-MAA-2023\3.Paper_Election\4.November-2024\data"

use districts_sp, clear

drop if missing(rte18)

spmatrix create contiguity W790 if metro8==0

// Logit transformation of the dependent variable
generate logdv = log(rte23r2/(1-rte23r2))

// Covariates
gen grNL22  = GrossG22to21-1 // Example: 0.10 means 10 % annual growth from 2021 to 2022 
gen grNL21  = GrossG21to20-1
gen grNL20  = GrossG20to19-1

gen excd20  = excessd20-1    // Example: 0.10 means 10 % larger deaths in 2022 relative to the pre-pandemic average    
gen excd21  = excessd21-1
gen excd22  = excessd22-1

gen quake1  = (equake_prov_deaths*pgv_meanz)/100000        // merging the district-level geological effect with province-level deaths
gen quake2  = (equake_prov_injured*pgv_meanz)/100000       // merging the district-level geological effect with province-level injuries
gen quake3  = equake_soe*pgv_meanz                         // merging the district-level geological effect with state-of-emergency provinces

gen provquake4 = 0
replace provquake4 = 1 if provcode==2 | provcode==31 | provcode==44 | provcode==46 
gen quake4  = provquake4*pgv_meanz                  // merging the district-level geological effect with Adiyaman, Hatay, Kahramanmaras, and Malatya

gen distquake5 = provquake4
replace distquake5 = 1 if distid==381 | distid==384
gen quake5  = distquake5*pgv_meanz                  // merging the district-level geological effect with selected districts (quake4 + Islahiye + Nurdagi)

// ESTIMATIONS SET 3 ("if metro8==0")
quietly spregress logdv rte18 grNL20 grNL21 grNL22 if metro8==0, ml dvarlag(W790) errorlag(W790) vce(robust)
outreg2 using "Table_3_est", excel tex replace ctitle((1)) label addstat(Pseudo R2, e(r2_p), #obs, e(N), Log pseudolikelihood, e(ll), Wald stat., e(chi2), Wald stat. p val., e(p), Wald stat. Spatial, e(chi2_c), Wald stat. Spatial p val., e(p_c)) noni noobs nocons bdec(3) sdec(3)

quietly spregress logdv rte18 excd20 excd21 excd22 if metro8==0, ml dvarlag(W790) errorlag(W790) vce(robust)
outreg2 using "Table_3_est", excel tex append ctitle((1)) label addstat(Pseudo R2, e(r2_p), #obs, e(N), Log pseudolikelihood, e(ll), Wald stat., e(chi2), Wald stat. p val., e(p), Wald stat. Spatial, e(chi2_c), Wald stat. Spatial p val., e(p_c)) noni noobs nocons bdec(3) sdec(3)

quietly spregress logdv rte18 quake1 quake2 quake5 if metro8==0, ml dvarlag(W790) errorlag(W790) vce(robust)
outreg2 using "Table_3_est", excel tex append ctitle((1)) label addstat(Pseudo R2, e(r2_p), #obs, e(N), Log pseudolikelihood, e(ll), Wald stat., e(chi2), Wald stat. p val., e(p), Wald stat. Spatial, e(chi2_c), Wald stat. Spatial p val., e(p_c)) noni noobs nocons bdec(3) sdec(3)

quietly spregress logdv rte18 grNL20 grNL21 grNL22 excd20 excd21 excd22 quake1 quake2 quake5 if metro8==0, ml dvarlag(W790) errorlag(W790) vce(robust)
outreg2 using "Table_3_est", excel tex append ctitle((1)) label addstat(Pseudo R2, e(r2_p), #obs, e(N), Log pseudolikelihood, e(ll), Wald stat., e(chi2), Wald stat. p val., e(p), Wald stat. Spatial, e(chi2_c), Wald stat. Spatial p val., e(p_c)) noni noobs nocons bdec(3) sdec(3)

////////////////////////////////////////////////////////////////////////////////
////////////////////////////////////////////////////////////////////////////////