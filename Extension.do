cls
clear all
eststo clear
 
cd "C:\Users\Mr. Drakes\Dropbox\ECO 797\2025 797"

capture log close
log using "Extension_LogFile",replace


use cps_00008,clear


replace year = year-1

tab empstat, generate(employed_dummy)
** Add other employed mothers who didn't work last week

generate employed = 0
replace employed = employed_dummy1 + employed_dummy2

**Tabulate marital status and create dummy variables to separate married from unmarried mothers

tab marst, generate(married_dummy)
** Generate married variable; Add marital statuses to create married dummy variable
generate married = 0
replace married = married_dummy1

//**Generate new variable; post 1975 (after the implementation of the EITC)

generate post_2009 = 0

replace post_2009 = 1 if year > 2009
***************************

**Tabulate Nmothers

tab nmothers

**Create variables allowing for mothers to be the treatment group and nonmothers to be the control group

gen treated = 0

replace treated = 1 if nmothers > 0

gen did_variable = treated*post_2009

**Run previous DID regression with employed variable with new qualities

didregress (employed) (did_variable), group(treated) time(year)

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
    xline(2009)


log close 