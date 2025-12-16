*******************************************
*******************************************

*ECO 726: Program and Policy Evaluation

*******************************************
*******************************************


cls
clear all
eststo clear
 
cd "C:\Users\Mr. Drakes\Dropbox\ECO 797\2025 797"

capture log close
log using "ECO726_ResearchPaper_LogFile1",replace


use cps_00007,clear


//Replace year with year-1 to match the survey year with the work year

replace year = year-1



** Assign 0 for missing incwage values of 99999
replace incwage = 0 if incwage == 99999



** Assign 0 for missing educ values
replace educ = 0 if educ == 999

//Generate EITC-eligible households ***

gen incwagereal=incwage
gen incwage2real=incwagereal if incwagereal>0
gen incwage2=incwage if incwage>0

gen hrswork_2=ahrsworkt if ahrsworkt>0

gen hhincwage=hhincome+incwage
gen hhincwage2013=hhincome*10000+incwage*10000
gen hhincwage2013_c=hhincwage2013 if hhincwage2013>0

gen eitcelig=(hhincwage<8000)
replace eitcelig=1 if hhincwage<10000 & year>1978
bysort educ: sum eitcelig

gen eitcelig_c=(hhincwage<8000 & hhincwage>0)
replace eitcelig_c=1 if hhincwage<10000 & hhincwage>0 & year>1978
bysort educ: sum eitcelig_c
**drop wkswork2


**Tabulate employment status and create dummy variables to separate employed from unemployed mothers

tab empstat, generate(employed_dummy)
** Add other employed mothers who didn't work last week

generate employed = 0
replace employed = employed_dummy1 + employed_dummy2

**Tabulate marital status and create dummy variables to separate married from unmarried mothers

tab marst, generate(married_dummy)
** Generate married variable; Add marital statuses to create married dummy variable
generate married = 0
replace married = married_dummy1


***Generate male // *rationale, if married, women are most likely to be married to a male since this is pre-gay marriage legalization nationwide

generate husband = .
replace husband = married_dummy1

**Drop women with no spousal earnings
drop if marst ==2

**Tabulate nchild and create dummy variables to generate child variable  

tab nchild, generate(nchild_dummy)
generate kids = .
replace kids = nchild_dummy2 + nchild_dummy3 + nchild_dummy4 + nchild_dummy5 + nchild_dummy6 + nchild_dummy7 + nchild_dummy8 + nchild_dummy9 + nchild_dummy10


**Tabulate race and hispan and generate black and nonwhite
tab race, generate(race_dummy)
generate nonwhiterace = race_dummy2 + race_dummy3

gen black =.
replace black = race_dummy2

tab hispan, generate(hispan_dummy)
generate nonwhiteethnicity = hispan_dummy2 + hispan_dummy3 + hispan_dummy4 + hispan_dummy5 + hispan_dummy6 + hispan_dummy7 +hispan_dummy8 + hispan_dummy9 + hispan_dummy10

generate nonwhite = nonwhiterace + nonwhiteethnicity

** Bin age to two and create age-squared & age-cubed
gen age_bin = round(age/2)*2
gen age2 = age*age
gen age3 = age*age*age
gen educsq = educ*educ

**Generate and Define 21 "states"

tab statefip

gen state = .
replace state = 1 if inlist(statefip, 01, 28)   // Ala-Sippi

replace state = 2 if inlist(statefip, 02, 15, 41, 54) // Pacific

replace state = 3 if inlist(statefip, 05,23,40)  // Southwest

replace state = 4 if inlist(statefip, 04, 08, 16, 30, 31, 35, 32, 49, 56)   // Mountains  

replace state = 5 if inlist(statefip, 10, 24, 51, 54)              // Mid-Atlantic

replace state = 6 if inlist(statefip, 13, 37, 45)      // Red Clay

replace state = 7 if inlist(statefip, 21, 47)   // Bluegrass

replace state = 8 if inlist(statefip, 19, 20, 27, 31, 38, 46)      // Plains

replace state = 9 if inlist(statefip, 23, 25, 33, 44, 50)      // New England

replace state = 10 if inlist(statefip, 26, 55)      // Midwest

replace state = 11 if inlist(statefip, 06)      // CA

replace state = 12 if inlist(statefip, 09)      // CT

replace state = 13 if inlist(statefip, 11)      // DC

replace state = 14 if inlist(statefip, 12)      // FL

replace state = 15 if inlist(statefip, 17)      // IL

replace state = 16 if inlist(statefip, 18)      // IN

replace state = 17 if inlist(statefip, 36)      // NY

replace state = 18 if inlist(statefip, 34)      // NJ

replace state = 19 if inlist(statefip, 39)      // OH

replace state = 20 if inlist(statefip, 42)      // PA

replace state = 21 if inlist(statefip, 48)      // TX

label define state 1 "Ala-Sippi" 2 "Pacific" 3 "Southwest" 4 "Mountains" 5 "Mid-Atlantic" 6 "Red Clay" 7 "Bluegrass" 8 "Plains" 9 "New England" 10 "Midwest" 11 "California" 12 "Connecticut" 13 "DC" 14 "Florida" 15 "Illinois" 16 "Indiana" 17 "New York" 18 "New Jersey" 19 "Ohio" 20 "Pennsylvania" 21 "Texas"
label values state state
tab state
sum state


//**Generate new variable; post 1975 (after the implementation of the EITC)

generate post_1975 = 0

replace post_1975 = 1 if year > 1975
***************************

**Tabulate Nmothers

tab nmothers

**Create a variable allowing for mothers to be the treatment group 

gen treated = 0

replace treated = 1 if nmothers > 0

**Generate parent variable
generate parent =.
replace parent = husband + treated
**Regress employment status on mothers and year with new treatment group for mothers and year and new post 1975 variable

reg empstat nmothers year post_1975
****************************
** Create Difference-In-Differences variable

gen did_variable = treated*post_1975
gen did_variable2 = nmothers*post_1975
** Summary Statistics
sum age educ married black hispan nchlt5 kids employed [aw=asecwt]

bysort married: sum age educ marst black hispan nchlt5 kids employed [aw=asecwt]

bysort treated: sum age educ marst black hispan nchlt5 kids employed incwagereal incwage2real hhincwage2013 hhincwage2013_c eitcelig eitcelig_c [aw=asecwt]

esttab using summary_table.tex, replace,
*sum(log)
***************************
**Regress employment status on year, post 1975, treated group and Difference-In-Differences variable

reg empstat year post_1975 treated did_variable, robust

**Run a Difference-In-Differences regression on employment status and D-I-D variable

didregress (empstat) (did_variable), group(treated) time(year)

*********************************
**Run linear regression with added parameters to increase goodness-of-fit

reg employed year post_1975 treated did_variable nonwhite marst age occ statefip nchild hrswork_2 serial eitcelig, robust

*****************// install eststo, run regressions for tables
*ssc install eststo

logit employed treated post did_variable [pw=asecwt], vce (cluster state)
margins, dydx(did_variable) post
eststo Logit1, title("Logit 1")

logit employed treated post did_variable i.year i.state [pw=asecwt], vce(cluster state)
margins, dydx(did_variable) post
eststo Logit2, title("Logit 2")

logit employed treated post_1975 i.year i.state did_variable married incwelfr nchlt5 nchild nonwhite age age2 age3 educ educsq [pw=asecwt], vce(cluster state)
margins, dydx(did_variable) post
eststo Logit3, title("Logit 3")

logit employed treated post_1975 i.year i.state married incwelfr nchlt5 nchild nonwhite age age2 age3 educ educsq  did_variable incwage2real hhincome [pw=asecwt], vce(cluster state)
margins, dydx(did_variable) post
eststo Logit4, title("Logit 4")

probit employed treated post_1975 i.did_variable i.state i.year [pw=asecwt], vce(cluster state)
margins, dydx(did_variable) post
eststo Probit, title("Probit")

reg employed treated post_1975 did_variable state year [pw=asecwt], vce(cluster state)
eststo OLS, title("OLS")

estout
**********

**Run previous DID regression with employed variable with new qualities

didregress (employed) (did_variable), group(treated) time(year)

**Run trendplots for graphical representation

estat trendplots

**Run another test for parallel trends

estat ptrends

**Conduct another Granger causality test

estat granger

*******************************

*******Perform Triple Differences variables for corroboration
gen tripledif_1 = treated*post_1975*eitcelig

gen tripledif_2 = parent*post_1975*sex

gen tripledif_3 = treated*post_1975*did_variable

logit employed tripledif_3 treated post_1975 i.year i.state married incwelfr nchlt5 kids nonwhite age educsq incwage2real hhincome did_variable tripledif_1 tripledif_2 [pw=asecwt], vce(cluster state)
margins, dydx(tripledif_3) post

** Plot Line Graph of Difference-In-Differences
collapse (mean) employed, by(year nmothers)
twoway ///
    (line employed year if nmothers==0, lcolor(blue) lpattern(solid) lwidth(medthick) ///
        msymbol(circle) mcolor(blue)) ///
    (line employed year if nmothers==1, lcolor(red) lpattern(dash) lwidth(medthick) ///
        msymbol(triangle) mcolor(red)), ///
    legend(order(1 "Control" 2 "Treated")) ///
    xtitle("Year") ytitle("Employment Status") ///
    title("Difference-in-Differences Plot") ///
      xline(1975)


log close