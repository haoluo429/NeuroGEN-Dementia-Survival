
/* Read first: If your dataset include both dementia and non-dementia patients, please refer to "STEP 0 Data preparation.sas" first to prepare your dataset */
/* Last updated 09/06/2020 */

/********************************************************************************/
/********************************************************************************/
/* 																				*/
/*	Global trends of survival of people with clinical diagnosis of dementia     */
/*																				*/
/*           STEP 1:	 DATA SETUP											    */
/*		     STEP 2:	 ESIMATE SURVIVAL            							*/
/*		     STEP 3:  CALCULATE STANDARD MORTATLITY RATIO (SMR)                 */
/* 																				*/
/********************************************************************************/
/********************************************************************************/

********************************************************************************************************************************************************************************************************

/****************************************************************/
/*																*/
/* 				STEP 1:	DATA SETUP			                	*/
/*																*/
/****************************************************************/;

libname ha '.';   * Attention: input your own path;
%LET study_end = '31DEC2010'd; * Attention: enter the last day of study here;

******************************************************************* *;
**             ICD9 IDENTIFY DEMENTIA CASES                         **
**               290 Dementias                                     **
**             (290.4 Vascular dementia)                           **
**             294.1 Dementia in conditions classified elsewhere   **
**             294.2 Dementia, unspecified                         **
**             331.0 Alzheimer's disease                           **
**             331.1 Frontotemporal dementia                       **
**             331.82 Dementia with lewy bodies                    **
*********************************************************************;

******************************************************************* *;
**             ICD10 IDENTIFY DEMENTIA CASES                       **
**             Alzheimer's disease        G30, F00                 **
**             Vascular dementia          F01                      **
**             Dementia with lewy bodies  G31.83                   **
**             Dementia of any kind       F00, F01, F02, F03,      **
**                                        G30, G31.1, G31.83       **
*********************************************************************;

/* Step 1.0 Recode dementia by three major types */
/* Step 1.0 Recode dementia by three major types */;

%let alzheimer = %str('331.0');  * Attention: need to adjust;
%let vascular = %str('290.4');   * Attention: need to adjust;
%let Lewy = %str('331.82');      * Attention: need to adjust;

data ha.final;
  set ha.dementia_full_data;
  array diag{15} DIAG_CD V11_A V12_A V13_A V14_A V15_A V16_A V17_A V18_A V19_A V20_A V21_A V22_A V23_A V24_A;   * Attention: this is Hong Kong specfic. Please adjust according to your own data structure;
  ad = 0;
  do _n_ = 1 to 15 until(ad = 1);
   if diag{_n_} in: (&alzheimer) then ad = 1;
  end;
  vad = 0;
  do _n_ = 1 to 15 until(vad = 1);
   if diag{_n_} in: (&vascular) then vad = 1;
  end;
  ld = 0;
  do _n_ = 1 to 15 until(ld = 1);
   if diag{_n_} in: (&Lewy) then ld = 1;
  end;
  diag_sum = ad + vad + ld;
  run;

****************************************************************** *;
**                 SPECIFY TYPES OF DEMENTIA                       **
**                                                                 **
**             type = 0 all other types of dementia                **
**             type = 1 331.0 Alzheimer's disease only             **           
**             type = 2 290.4 Vascular dementia only               **          
**             type = 3 331.82 Dementia with lewy bodies only      **
**                                                                 **
*********************************************************************;


data ha.hk_dementia;
  set ha.final;
  type = "all others";
  if (ad = 1) and (vad = 0) and (ld = 0) then type = "AD";                                                                 
  if (ad = 0) and (vad = 1) and (ld = 0) then type = "VaD";
  if (ad = 0) and (vad = 0) and (ld = 1) then type = "LBD";
  keep patid sex dob type entry_date exit_date vital_d;
run;

/* Main analysis start from here */

/* Step 1.1 Case identification - apply exclusion criteria and document number of cases removed from the study */
/* Step 1.1 Case identification - apply exclusion criteria and document number of cases removed from the study */

/* Prepare the main dataset "mydementia" for the main analysis */
/* Recode variables for applying exclusion criteria*/

data ha.mydementia_total;
  set ha.hk_dementia;
  lenfol = exit_date - entry_date;
  enter_year = year(entry_date);
  enter_age = enter_year - year(dob);
  survival_year = year(exit_date) - year(entry_date);
  age_group = "60-64";
   if (enter_age >=65) and (enter_age < 70) then age_group = "65-69";
   if (enter_age >=70) and (enter_age < 75) then age_group = "70-74";
   if (enter_age >=75) and (enter_age < 80) then age_group = "75-79";
   if (enter_age >=80) and (enter_age < 85) then age_group = "80-84";
   if (enter_age >=85) then age_group = "85+";
  /* add flag on cases to be excluded */
  exclude = 0;
   if entry_date =< input('31DEC2000', date9.) then exclude = 1; * Attention: need to adjust the date;
run;

/* Document number of cases to be excluded */
proc freq data = ha.mydementia_total;
  tables exclude;
run;

/*Exclude patients who had dementia diagnosis in the first year of country-specific study period. 
This is done to exclude possible prevalent cases with dementia 
i.e. to ensure that we are including incident cases with dementia who were diagnosed first time during the study period. 
Countries that have already ensured that they have incident cases with dementia can skip this exclusion criteria*/
/* Exclude patients who were younger than 60 at entering; */
data ha.mydementia;
  set ha.mydementia_total;
   if exclude = 0 & enter_age >=60;  * Attention: this is only for countries that cannot accurately identify the first diagnosis of dementia;
run;

/* Alternative code for countires that can confirm the first diagnosis */
* data ha.mydementia;
*  set ha.mydementia_total;
*  if enter_age >=60;
*  run;

/****************************************************************/
/*																*/
/* 				STEP 2:	ESTIMTE SURVIVAL		               	*/
/*																*/
/****************************************************************/


/* Step 2.1 GENERATE DESCRIPTIVE SATATISTICS */

proc univariate data=ha.mydementia; var enter_age; run;                 * Report the average (SD) age;
PROC FREQ DATA = ha.mydementia; TABLES type sex age_group vital_d; RUN; * Generate the distribution of age groups;
PROC FREQ DATA = ha.mydementia; TABLES enter_year*age_group; RUN;       * Generate the annual number of dementia diagnosis by age group;
PROC FREQ DATA = ha.mydementia; TABLES enter_year*sex; RUN;             * Generate the annual number of dementia diagnosis by gender;

/* Step 2.2 CALCULATE MEDIAN SURVIVAL TIME for the longest follow up*/

* Calculate the median survival time and plot the Kaplan-Meier estimate;
ods graphics on;
ods exclude ProductLimitEstimates;
proc lifetest data = ha.mydementia atrisk plots = survival(cb) ;
  time lenfol*vital_d(0);
run;
ods graphics off;


* Calculate median survival time by dementia type;
ods graphics on;
ods exclude ProductLimitEstimates;
proc lifetest data = ha.mydementia atrisk plots = survival(cb) ;
  time lenfol*vital_d(0);
  strata type;
  *ods select Quartiles;
run;
ods graphics off;

* By gender;
ods graphics on;
ods exclude ProductLimitEstimates;
proc lifetest data = ha.mydementia atrisk plots = survival(cb) ;
  time lenfol*vital_d(0);
  strata sex;
  *ods select Quartiles;
run;
ods graphics off;

* By age group;
ods graphics on;
ods exclude ProductLimitEstimates;
proc lifetest data = ha.mydementia atrisk plots = survival(cb) ;
  time lenfol*vital_d(0);
  strata age_group;
  * ods select Quartiles;
run;
ods graphics off;


/* COX MODELS */ 
* Cox proportional hazards regression 1 - include subtype;  /* Note that since subtypes of dementia are likely not accurate, we may choose not to report this analysis */
proc phreg data = ha.mydementia;
class sex (ref = "M") age_group (ref = "60-64") type (ref = "all others");
model lenfol*vital_d(0) =  sex age_group type/rl=wald ties=breslow;
run;

* Cox proportional hazards regression 2 - exclude subtype;
proc phreg data = ha.mydementia;
class sex (ref = "M") age_group (ref = "60-64");
model lenfol*vital_d(0) =  sex age_group /rl=wald ties=breslow;
run;

* Adjusting for the effect of calender year; /* Note that since subtypes of dementia are likely not accurate, we may choose not to report this analyssis */
proc phreg data = ha.mydementia;
class sex (ref = "M") age_group (ref = "60-64") type (ref = "all others") enter_year (ref='2001'); * Attention: Adjust reference year of the enter_year to the first calendar year of country-specific study period;
model lenfol*vital_d(0) =  sex age_group type enter_year/rl=wald ties=breslow;
run;

* Adjusting for the effect of calender year - exclude type; /* Note that since subtypes of dementia are likely not accurate, we may choose not to report this analyssis */
proc phreg data = ha.mydementia;
class sex (ref = "M") age_group (ref = "60-64") enter_year (ref='2001'); * Attention: Adjust reference year of the enter_year to the first calendar year of country-specific study period;
model lenfol*vital_d(0) =  sex age_group enter_year/rl=wald ties=breslow;
run;

