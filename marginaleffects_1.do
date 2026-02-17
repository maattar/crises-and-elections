version 17

clear
spmatrix clear

set more off

cd "C:\Users\maatt\Google Drive\ATK-MAA-2023\3.Paper_Election\4.November-2024\data"

use districts_sp, clear

drop if missing(rte18)

spmatrix create contiguity W972 // This is for the n = 972 districts (972 districts in 2018 elections)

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


// 1A
spregress logdv rte18 grNL20 grNL21 grNL22, ml dvarlag(W972) errorlag(W972) vce(robust)

predict logdv1A if e(sample), rform
gen dv1A = exp(logdv1A)/(1 + exp(logdv1A))

margins, dydx(rte18 grNL20 grNL21 grNL22)

gen me_rte18_1A = r(b)[1,1]
gen me_grNL20_1A = r(b)[1,2]
gen me_grNL21_1A = r(b)[1,3]
gen me_grNL22_1A = r(b)[1,4]

gen se_me_rte18_1A = sqrt(r(V)[1,1])
gen se_me_grNL20_1A = sqrt(r(V)[2,2])
gen se_me_grNL21_1A = sqrt(r(V)[3,3])
gen se_me_grNL22_1A = sqrt(r(V)[4,4])

gen me_rte18_1A_frac = me_rte18_1A*dv1A*(1 - dv1A)
gen me_grNL20_1A_frac = me_grNL20_1A*dv1A*(1 - dv1A)
gen me_grNL21_1A_frac = me_grNL21_1A*dv1A*(1 - dv1A)
gen me_grNL22_1A_frac = me_grNL22_1A*dv1A*(1 - dv1A)

gen se_me_rte18_1A_frac = se_me_rte18_1A*dv1A*(1 - dv1A)
gen se_me_grNL20_1A_frac = se_me_grNL20_1A*dv1A*(1 - dv1A)
gen se_me_grNL21_1A_frac = se_me_grNL21_1A*dv1A*(1 - dv1A)
gen se_me_grNL22_1A_frac = se_me_grNL22_1A*dv1A*(1 - dv1A)

egen ame_rte18_1A_frac = mean(me_rte18_1A_frac)
egen ame_grNL20_1A_frac = mean(me_grNL20_1A_frac)
egen ame_grNL21_1A_frac = mean(me_grNL21_1A_frac)
egen ame_grNL22_1A_frac = mean(me_grNL22_1A_frac)

egen ase_me_rte18_1A_frac = mean(se_me_rte18_1A_frac)
egen ase_me_grNL20_1A_frac = mean(se_me_grNL20_1A_frac)
egen ase_me_grNL21_1A_frac = mean(se_me_grNL21_1A_frac)
egen ase_me_grNL22_1A_frac = mean(se_me_grNL22_1A_frac)

// 1B
spregress logdv rte18 excd20 excd21 excd22, ml dvarlag(W972) errorlag(W972) vce(robust)

predict logdv1B if e(sample), rform
gen dv1B = exp(logdv1B)/(1 + exp(logdv1B))

margins, dydx(rte18 excd20 excd21 excd22)

gen me_rte18_1B = r(b)[1,1]
gen me_excd20_1B = r(b)[1,2]
gen me_excd21_1B = r(b)[1,3]
gen me_excd22_1B = r(b)[1,4]

gen se_me_rte18_1B = sqrt(r(V)[1,1])
gen se_me_excd20_1B = sqrt(r(V)[2,2])
gen se_me_excd21_1B = sqrt(r(V)[3,3])
gen se_me_excd22_1B = sqrt(r(V)[4,4])

gen me_rte18_1B_frac = me_rte18_1B*dv1B*(1 - dv1B)
gen me_excd20_1B_frac = me_excd20_1B*dv1B*(1 - dv1B)
gen me_excd21_1B_frac = me_excd21_1B*dv1B*(1 - dv1B)
gen me_excd22_1B_frac = me_excd22_1B*dv1B*(1 - dv1B)

gen se_me_rte18_1B_frac = se_me_rte18_1B*dv1B*(1 - dv1B)
gen se_me_excd20_1B_frac = se_me_excd20_1B*dv1B*(1 - dv1B)
gen se_me_excd21_1B_frac = se_me_excd21_1B*dv1B*(1 - dv1B)
gen se_me_excd22_1B_frac = se_me_excd22_1B*dv1B*(1 - dv1B)

egen ame_rte18_1B_frac = mean(me_rte18_1B_frac)
egen ame_excd20_1B_frac = mean(me_excd20_1B_frac)
egen ame_excd21_1B_frac = mean(me_excd21_1B_frac)
egen ame_excd22_1B_frac = mean(me_excd22_1B_frac)

egen ase_me_rte18_1B_frac = mean(se_me_rte18_1B_frac)
egen ase_me_excd20_1B_frac = mean(se_me_excd20_1B_frac)
egen ase_me_excd21_1B_frac = mean(se_me_excd21_1B_frac)
egen ase_me_excd22_1B_frac = mean(se_me_excd22_1B_frac)

// 1C
spregress logdv rte18 quake1 quake2 quake5, ml dvarlag(W972) errorlag(W972) vce(robust)

predict logdv1C if e(sample), rform
gen dv1C = exp(logdv1C)/(1 + exp(logdv1C))

margins, dydx(rte18 quake1 quake2 quake5)

gen me_rte18_1C = r(b)[1,1]
gen me_quake120_1C = r(b)[1,2]
gen me_quake221_1C = r(b)[1,3]
gen me_quake522_1C = r(b)[1,4]

gen se_me_rte18_1C = sqrt(r(V)[1,1])
gen se_me_quake120_1C = sqrt(r(V)[2,2])
gen se_me_quake221_1C = sqrt(r(V)[3,3])
gen se_me_quake522_1C = sqrt(r(V)[4,4])

gen me_rte18_1C_frac = me_rte18_1C*dv1C*(1 - dv1C)
gen me_quake120_1C_frac = me_quake120_1C*dv1C*(1 - dv1C)
gen me_quake221_1C_frac = me_quake221_1C*dv1C*(1 - dv1C)
gen me_quake522_1C_frac = me_quake522_1C*dv1C*(1 - dv1C)

gen se_me_rte18_1C_frac = se_me_rte18_1C*dv1C*(1 - dv1C)
gen se_me_quake120_1C_frac = se_me_quake120_1C*dv1C*(1 - dv1C)
gen se_me_quake221_1C_frac = se_me_quake221_1C*dv1C*(1 - dv1C)
gen se_me_quake522_1C_frac = se_me_quake522_1C*dv1C*(1 - dv1C)

egen ame_rte18_1C_frac = mean(me_rte18_1C_frac)
egen ame_quake120_1C_frac = mean(me_quake120_1C_frac)
egen ame_quake221_1C_frac = mean(me_quake221_1C_frac)
egen ame_quake522_1C_frac = mean(me_quake522_1C_frac)

egen ase_me_rte18_1C_frac = mean(se_me_rte18_1C_frac)
egen ase_me_quake120_1C_frac = mean(se_me_quake120_1C_frac)
egen ase_me_quake221_1C_frac = mean(se_me_quake221_1C_frac)
egen ase_me_quake522_1C_frac = mean(se_me_quake522_1C_frac)

// 1D
spregress logdv rte18 grNL20 grNL21 grNL22 excd20 excd21 excd22 quake1 quake2 quake5, ml dvarlag(W972) errorlag(W972) vce(robust)

predict logdv1D if e(sample), rform
gen dv1D = exp(logdv1D)/(1 + exp(logdv1D))

margins, dydx(rte18 grNL20 grNL21 grNL22 excd20 excd21 excd22 quake1 quake2 quake5)

gen me_rte18_1D = r(b)[1,1]
gen me_grNL20_1D = r(b)[1,2]
gen me_grNL21_1D = r(b)[1,3]
gen me_grNL22_1D = r(b)[1,4]
gen me_excd20_1D = r(b)[1,5]
gen me_excd21_1D = r(b)[1,6]
gen me_excd22_1D = r(b)[1,7]
gen me_quake120_1D = r(b)[1,8]
gen me_quake221_1D = r(b)[1,9]
gen me_quake522_1D = r(b)[1,10]

gen se_me_rte18_1D = sqrt(r(V)[1,1])
gen se_me_grNL20_1D = sqrt(r(V)[2,2])
gen se_me_grNL21_1D = sqrt(r(V)[3,3])
gen se_me_grNL22_1D = sqrt(r(V)[4,4])
gen se_me_excd20_1D = sqrt(r(V)[5,5])
gen se_me_excd21_1D = sqrt(r(V)[6,6])
gen se_me_excd22_1D = sqrt(r(V)[7,7])
gen se_me_quake120_1D = sqrt(r(V)[8,8])
gen se_me_quake221_1D = sqrt(r(V)[9,9])
gen se_me_quake522_1D = sqrt(r(V)[10,10])

gen me_rte18_1D_frac = me_rte18_1D*dv1D*(1 - dv1D)
gen me_grNL20_1D_frac = me_grNL20_1D*dv1D*(1 - dv1D)
gen me_grNL21_1D_frac = me_grNL21_1D*dv1D*(1 - dv1D)
gen me_grNL22_1D_frac = me_grNL22_1D*dv1D*(1 - dv1D)
gen me_excd20_1D_frac = me_excd20_1D*dv1D*(1 - dv1D)
gen me_excd21_1D_frac = me_excd21_1D*dv1D*(1 - dv1D)
gen me_excd22_1D_frac = me_excd22_1D*dv1D*(1 - dv1D)
gen me_quake120_1D_frac = me_quake120_1D*dv1D*(1 - dv1D)
gen me_quake221_1D_frac = me_quake221_1D*dv1D*(1 - dv1D)
gen me_quake522_1D_frac = me_quake522_1D*dv1D*(1 - dv1D)

gen se_me_rte18_1D_frac = se_me_rte18_1D*dv1D*(1 - dv1D)
gen se_me_grNL20_1D_frac = se_me_grNL20_1D*dv1D*(1 - dv1D)
gen se_me_grNL21_1D_frac = se_me_grNL21_1D*dv1D*(1 - dv1D)
gen se_me_grNL22_1D_frac = se_me_grNL22_1D*dv1D*(1 - dv1D)
gen se_me_excd20_1D_frac = se_me_excd20_1D*dv1D*(1 - dv1D)
gen se_me_excd21_1D_frac = se_me_excd21_1D*dv1D*(1 - dv1D)
gen se_me_excd22_1D_frac = se_me_excd22_1D*dv1D*(1 - dv1D)
gen se_me_quake120_1D_frac = se_me_quake120_1D*dv1D*(1 - dv1D)
gen se_me_quake221_1D_frac = se_me_quake221_1D*dv1D*(1 - dv1D)
gen se_me_quake522_1D_frac = se_me_quake522_1D*dv1D*(1 - dv1D)

egen ame_rte18_1D_frac = mean(me_rte18_1D_frac)
egen ame_grNL20_1D_frac = mean(me_grNL20_1D_frac)
egen ame_grNL21_1D_frac = mean(me_grNL21_1D_frac)
egen ame_grNL22_1D_frac = mean(me_grNL22_1D_frac)
egen ame_excd20_1D_frac = mean(me_excd20_1D_frac)
egen ame_excd21_1D_frac = mean(me_excd21_1D_frac)
egen ame_excd22_1D_frac = mean(me_excd22_1D_frac)
egen ame_quake120_1D_frac = mean(me_quake120_1D_frac)
egen ame_quake221_1D_frac = mean(me_quake221_1D_frac)
egen ame_quake522_1D_frac = mean(me_quake522_1D_frac)

egen ase_me_rte18_1D_frac = mean(se_me_rte18_1D_frac)
egen ase_me_grNL20_1D_frac = mean(se_me_grNL20_1D_frac)
egen ase_me_grNL21_1D_frac = mean(se_me_grNL21_1D_frac)
egen ase_me_grNL22_1D_frac = mean(se_me_grNL22_1D_frac)
egen ase_me_excd20_1D_frac = mean(se_me_excd20_1D_frac)
egen ase_me_excd21_1D_frac = mean(se_me_excd21_1D_frac)
egen ase_me_excd22_1D_frac = mean(se_me_excd22_1D_frac)
egen ase_me_quake120_1D_frac = mean(se_me_quake120_1D_frac)
egen ase_me_quake221_1D_frac = mean(se_me_quake221_1D_frac)
egen ase_me_quake522_1D_frac = mean(se_me_quake522_1D_frac)

matrix T1 = J(20, 4, .)

matrix rownames T1 = "me rte18" "se" "me grNL20" "se" "me grNL21" "se" "me grNL22" "se" "me excd20" "se" "me excd21" "se" "me excd22" "se" "me quake1" "se" "me quake2" "se" "me quake5" "se"
matrix colnames T1 = "econ" "covid" "quake" "all"

matrix list T1

matrix T1[1,1] = ame_rte18_1A_frac[10]
matrix T1[1,2] = ame_rte18_1B_frac[10]
matrix T1[1,3] = ame_rte18_1C_frac[10]
matrix T1[1,4] = ame_rte18_1D_frac[10]
matrix T1[2,1] = ase_me_rte18_1A_frac[10]
matrix T1[2,2] = ase_me_rte18_1B_frac[10]
matrix T1[2,3] = ase_me_rte18_1C_frac[10]
matrix T1[2,4] = ase_me_rte18_1D_frac[10]
matrix T1[3,1] = ame_grNL20_1A_frac[10]
matrix T1[4,1] = ase_me_grNL20_1A_frac[10]
matrix T1[5,1] = ame_grNL21_1A_frac[10]
matrix T1[6,1] = ase_me_grNL21_1A_frac[10]
matrix T1[7,1] = ame_grNL22_1A_frac[10]
matrix T1[8,1] = ase_me_grNL22_1A_frac[10]
matrix T1[9,2] = ame_excd20_1B_frac[10]
matrix T1[10,2] = ase_me_excd20_1B_frac[10]
matrix T1[11,2] = ame_excd21_1B_frac[10]
matrix T1[12,2] = ase_me_excd21_1B_frac[10]
matrix T1[13,2] = ame_excd22_1B_frac[10]
matrix T1[14,2] = ase_me_excd22_1B_frac[10]
matrix T1[15,3] = ame_quake120_1C_frac[10]
matrix T1[16,3] = ase_me_quake120_1C_frac[10]
matrix T1[17,3] = ame_quake221_1C_frac[10]
matrix T1[18,3] = ase_me_quake221_1C_frac[10]
matrix T1[19,3] = ame_quake522_1C_frac[10]
matrix T1[20,3] = ase_me_quake522_1C_frac[10]
matrix T1[3,4] = ame_grNL20_1D_frac[10]
matrix T1[4,4] = ase_me_grNL20_1D_frac[10]
matrix T1[5,4] = ame_grNL21_1D_frac[10]
matrix T1[6,4] = ase_me_grNL21_1D_frac[10]
matrix T1[7,4] = ame_grNL22_1D_frac[10]
matrix T1[8,4] = ase_me_grNL22_1D_frac[10]
matrix T1[9,4] = ame_excd20_1D_frac[10]
matrix T1[10,4] = ase_me_excd20_1D_frac[10]
matrix T1[11,4] = ame_excd21_1D_frac[10]
matrix T1[12,4] = ase_me_excd21_1D_frac[10]
matrix T1[13,4] = ame_excd22_1D_frac[10]
matrix T1[14,4] = ase_me_excd22_1D_frac[10]
matrix T1[15,4] = ame_quake120_1D_frac[10]
matrix T1[16,4] = ase_me_quake120_1D_frac[10]
matrix T1[17,4] = ame_quake221_1D_frac[10]
matrix T1[18,4] = ase_me_quake221_1D_frac[10]
matrix T1[19,4] = ame_quake522_1D_frac[10]
matrix T1[20,4] = ase_me_quake522_1D_frac[10]

matrix list T1

putexcel set Table_1_me
putexcel A1 = matrix(T1), names

////////////////////////////////////////////////////////////////////////////////
////////////////////////////////////////////////////////////////////////////////