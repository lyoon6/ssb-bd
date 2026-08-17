/* Adapted from 03_Covar_setup.sas (lyoon6/ssb-bd), sections 3-4 "Cleaning:
   Covar data" and "Save: final covariate data" -- the age-at-visit, BMI-Z
   overweight/obese flags, maternal BMI, maternal-education grouping, and
   daily-TV-hours categorization, unmodified from the original except for
   the data source.

   The original script builds `covars2` by importing and merging eight
   external Stata/Excel extracts (prior-visit tanita/anthro data, mothers'
   menarche/birthday/education/size/DXA files) that live outside this
   repository. This bundle supplies a small inline `covars2` with the same
   columns the derivation logic reads, picking up right after the original's
   own final merge step (`data covars2; merge covar1(in=a) mothersall2;`). */

data covars2;
	infile datalines dlm='|';
	input child_id date : date9. date_birth : date9. antro_baz n69__peso_ n68__talla_
		educacion_madre tiempo_tvd__horas_;
	format date date_birth date9.;
	datalines;
301|14JAN2015|20SEP2001|0.8|68.5|162.0|12|1.5
302|18FEB2015|11MAR2002|1.6|75.2|158.4|17|3.0
303|22MAR2015|02DEC2001|2.3|58.0|165.0|6|0.5
304|05APR2015|30JUN2002|3.1|90.1|170.2|29|5.0
305|19MAY2015|14AUG2001|-0.4|62.7|160.5|.|2.0
;
run;

proc contents data = covars2 order=varnum; run;

* renaming variables, creating grouped vars;
data covars3;
	set covars2;

	/* age at visit */
	age_visit = (date-date_birth)/365.25;

	/* BMI (Z-score) */
	if  antro_baz>1 and antro_baz<=2  then overweight=1; else overweight=0;
	if  antro_baz>2  then obese=1; else obese=0;

	/* Mothers BMI */
	BMImo = (n69__peso_)/((n68__talla_/100)*(n68__talla_/100));
	if BMImo>=25 and BMImo<30 then overweight_m=1; else overweight_m=0;
	if BMImo>=30 then obese_m=1; else obese_m=0;

	/* Mothers education */
	if educacion_madre>=0 and educacion_madre<=8 then educ_M=1;
	else if educacion_madre>8 and educacion_madre<16 then educ_M=2;
	else if educacion_madre in (16,17) then educ_M=3;
	else if educacion_madre in (29,99,.) then educ_M=99;

	/* TV hours */
	if tiempo_tvd__horas_ >= 0 and tiempo_tvd__horas_<=2 then dailyTV = 1;
	else if tiempo_tvd__horas_>2 and tiempo_tvd__horas_<=4 then dailyTV = 2;
	else if tiempo_tvd__horas_>4 then dailyTV = 3;

	/* age at menarche */
	* in breast density dataset;
run;

proc contents data = covars3 order=varnum; run;

* keep relevant vars;
data covarfinal;
	set covars3;
	keep child_id date date_birth age_visit overweight obese BMImo overweight_m obese_m educ_M dailyTV;
run;

proc means data = covarfinal n nmiss min mean max;
	var age_visit BMImo;
run;

proc freq data = covarfinal;
	table overweight obese overweight_m obese_m educ_M dailyTV;
run;

proc print data = covarfinal; run;
