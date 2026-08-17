/* Adapted from 04_BD-R24_readin.sas (lyoon6/ssb-bd), section 5 "Distributions
   of diet, breast and covariate variables" -- the PROC UNIVARIATE histogram
   + INSET call for average daily SSB intake, unmodified from the original
   except for the data source.

   The original reads dietBDperGIRL2, the merged/quartile-ranked analytic
   file assembled earlier in this same script from this repo's own diet,
   breast-density, and covariate pipeline outputs. This bundle supplies a
   small inline dietBDperGIRL2 with the same AvgSSB column. */

data dietBDperGIRL2;
	input AvgSSB;
	datalines;
120.5
250.3
85.2
617.8
140.0
198.4
372.6
590.1
95.7
610.0
205.0
330.8
;
run;

proc univariate data = dietBDperGIRL2;
var AvgSSB;
histogram/ ODSTITLE='Histogram, mean SSB intake per day(ml)';;
INSET N = 'Number of Girls'  MEDIAN (8.2) MEAN (8.2) STD = 'Standard Deviation' (8.3) /POSITION = ne;
run;
