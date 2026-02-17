version 17

clear
spmatrix clear

set more off

cd "C:\Users\maatt\Google Drive\ATK-MAA-2023\3.Paper_Election\4.November-2024\data"

use districts_sp, clear

drop if missing(rte18)

spmatrix create contiguity W972 // This is for the n = 972 districts (972 districts in 2018 elections)

// Logit transformation of the dependent variable
generate logdv = log(rte23r1/(1-rte23r1))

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

// ESTIMATIONS SET 5 (not the second round but the first round vote share as d.v.)
quietly spregress logdv rte18 grNL20 grNL21 grNL22, ml dvarlag(W972) errorlag(W972) vce(robust)
outreg2 using "Table_5_est", excel tex replace ctitle((1)) label addstat(Pseudo R2, e(r2_p), #obs, e(N), Log pseudolikelihood, e(ll), Wald stat., e(chi2), Wald stat. p val., e(p), Wald stat. Spatial, e(chi2_c), Wald stat. Spatial p val., e(p_c)) noni noobs nocons bdec(3) sdec(3)

quietly spregress logdv rte18 excd20 excd21 excd22, ml dvarlag(W972) errorlag(W972) vce(robust)
outreg2 using "Table_5_est", excel tex append ctitle((1)) label addstat(Pseudo R2, e(r2_p), #obs, e(N), Log pseudolikelihood, e(ll), Wald stat., e(chi2), Wald stat. p val., e(p), Wald stat. Spatial, e(chi2_c), Wald stat. Spatial p val., e(p_c)) noni noobs nocons bdec(3) sdec(3)

quietly spregress logdv rte18 quake1 quake2 quake5, ml dvarlag(W972) errorlag(W972) vce(robust)
outreg2 using "Table_5_est", excel tex append ctitle((1)) label addstat(Pseudo R2, e(r2_p), #obs, e(N), Log pseudolikelihood, e(ll), Wald stat., e(chi2), Wald stat. p val., e(p), Wald stat. Spatial, e(chi2_c), Wald stat. Spatial p val., e(p_c)) noni noobs nocons bdec(3) sdec(3)

quietly spregress logdv rte18 grNL20 grNL21 grNL22 excd20 excd21 excd22 quake1 quake2 quake5, ml dvarlag(W972) errorlag(W972) vce(robust)
outreg2 using "Table_5_est", excel tex append ctitle((1)) label addstat(Pseudo R2, e(r2_p), #obs, e(N), Log pseudolikelihood, e(ll), Wald stat., e(chi2), Wald stat. p val., e(p), Wald stat. Spatial, e(chi2_c), Wald stat. Spatial p val., e(p_c)) noni noobs nocons bdec(3) sdec(3)

////////////////////////////////////////////////////////////////////////////////
////////////////////////////////////////////////////////////////////////////////