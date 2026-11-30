libname ha '.';
/* Step 3.3 Compute SMR and its 95% CI stratified by age and gender*/
/* Step 3.3 Compute SMR and its 95% CI stratified by age and gender*/

ods graphics on;
ods select StdInfo StrataSmrPlot Smr;
proc stdrate data = ha.smr_dementia refdata = ha.smr_population
             stat = rate
			 method = indirect
			 plots = smr
             ;
	 population event = deaths total = population;
	 reference  event = deaths total = population;
	 strata age sex;
	 by year;
 ods output smr = ha.smr_hk;
 run;

*To print the overall table of the SMR results;
 proc print data=ha.smr_hk;
TITLE 'Dementia population for SMR calculation WITHOUT adjusting person-years';
 run;
title; 

ods graphics on;
ods select StdInfo StrataSmrPlot Smr;
proc stdrate data = ha.smr_dementia refdata = ha.smr_population
             stat = rate
			 method = indirect
			 plots = smr
             ;
	 population event = deaths total = population;
	 reference  event = deaths total = population;
	 strata age sex;
 ods output smr = ha.smr_hk_aggregate;
 run;
