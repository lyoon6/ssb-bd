/* Adapted from 05_BD-R24_analysis.sas (lyoon6/ssb-bd), section 2 "Looking at
   correlations" -- the SSB-vs-percent-fat partial correlation, adjusting for
   total calories, unmodified from the original except for the data source.

   The original reads dietBDperGIRL3, the fully merged analytic file
   produced by this repo's own 01-04 pipeline scripts (24hr-recall diet data
   joined to breast DXA outcomes and covariates). This bundle supplies a
   small inline dietBDperGIRL3 with the same analysis columns. */

data dietBDperGIRL3;
	infile datalines dlm='|';
	input child_id AvgSSB AvgPerFat AvgFat AvgCal;
	datalines;
301|120.5|32.1|48.0|1450
302|250.3|29.4|55.0|1680
303|85.2|35.6|60.0|1520
304|617.8|27.9|61.5|1990
305|140.0|31.0|50.0|1610
306|198.4|30.2|57.5|1710
307|372.6|28.5|58.6|1850
308|590.1|26.8|61.0|2050
309|95.7|33.9|52.7|1400
310|610.0|25.4|60.0|2120
;
run;

ods graphics on;
Title 'Correlation- SSB & Percent Fat (average daily intake)';
proc corr data = dietBDperGIRL3 plots=scatter(nvar=2 alpha=.05 .10);
	var AvgSSB AvgPerFat;
	label AvgSSB="Total SSB (ml)" AvgPerFat="Calories from FAT (%)";
run;
Title 'Correlation- SSB & Percent Fat (average daily intake), adjusting for total calories';
proc corr data = dietBDperGIRL3 plots=scatter(nvar=2 alpha=.05 .10);
	var AvgSSB AvgPerFat;
	partial AvgCal;
	label AvgSSB="Total SSB (ml)" AvgPerFat="Calories from FAT (%)";
run;
