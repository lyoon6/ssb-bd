/* Adapted from 05_BD-R24_analysis.sas (lyoon6/ssb-bd), section 5 "Regression
   analysis: FGV ~ SSB" -- the study's core linear model, PROC GENMOD
   regressing absolute breast fibroglandular volume (avg_aFGV) on
   sugar-sweetened-beverage intake quartile (AvgSSBQ), adjusted for BMI-Z,
   age at visit, total calories, mother's education, and daily TV hours
   (MODEL 2 in the original), unmodified from the original except for the
   data source.

   The original script reads dietBDperGIRL3, the fully merged analytic file
   assembled by the first four scripts in this pipeline (24hr-recall diet
   data + breast DXA outcomes + covariates, joined and quartile-ranked) --
   itself a downstream product of several external raw-data imports, none of
   which live in this repository. This bundle supplies a small inline
   dietBDperGIRL3 with the same analysis columns so the regression call runs
   exactly as written. */

data dietBDperGIRL3;
	infile datalines dlm='|';
	input child_id AvgSSBQ antro_baz Age_visit AvgCal educ_M dailyTV avg_aFGV avg_perFGV;
	datalines;
301|0|0.8|13.3|1450|1|1|58.2|14.1
302|1|1.6|12.9|1680|2|2|66.4|16.8
303|2|-0.4|13.3|1520|1|1|72.9|17.5
304|3|2.3|12.8|1990|3|3|94.3|20.6
305|0|1.1|13.6|1610|2|1|61.0|15.2
306|1|0.2|12.5|1710|1|2|68.7|17.0
307|2|1.9|13.1|1850|3|3|81.5|19.4
308|3|2.6|12.7|2050|2|1|97.8|21.9
309|0|-0.1|13.4|1400|1|2|55.3|13.7
310|3|3.0|12.6|2120|3|3|101.2|22.8
;
run;

Title 'Linear Regression- absolute FGV ~ SSB quartile: MODEL 2 (adjusted for BMI, age,total calories, mother education, TV)';
proc genmod data=dietBDperGIRL3 ;
class AvgSSBQ (ref=first) educ_M (ref=first) dailyTV(ref=first) ;
model avg_aFGV= AvgSSBQ antro_baz Age_visit AvgCal educ_M dailyTV /dist=normal link=identity;
run;
