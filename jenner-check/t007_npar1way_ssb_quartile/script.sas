/* Adapted from 05_BD-R24_analysis.sas (lyoon6/ssb-bd), the sensitivity block
   comparing BMI-Z (antro_baz) across SSB-intake quartiles with a
   Wilcoxon rank-sum test, unmodified from the original except for the
   data source.

   The original reads dietBDperGIRL3, the fully merged analytic file
   produced by this repo's own 01-04 pipeline scripts. This bundle supplies
   a small inline dietBDperGIRL3 with the AvgSSBQ class variable and one of
   the continuous variables the original tests against it (antro_baz). */

data dietBDperGIRL3;
	infile datalines dlm='|';
	input child_id AvgSSBQ antro_baz;
	datalines;
301|0|0.8
302|1|1.6
303|2|-0.4
304|3|2.3
305|0|1.1
306|1|0.2
307|2|1.9
308|3|2.6
309|0|-0.1
310|3|3.0
311|1|0.5
312|2|1.2
;
run;

proc npar1way data=dietBDperGIRL3 wilcoxon; class AvgSSBQ; var antro_baz; run;
