/* Adapted from 02_BD_setup.sas (lyoon6/ssb-bd), sections 2-3 "Cleaning:
   breast outcomes" and "Save: final breast outcomes" -- the tanner-stage
   review, menarche/follow-up derivation, missing-data flags, and the
   left/right DXA averaging into avg_aFGV / avg_perFGV / avg_TotVol /
   avg_TotArea, unmodified from the original except for the data source.

   The original script imports two external Stata (.dta) extracts (a breast
   DXA visit file and a birthdays file) that live outside this repository.
   This bundle supplies a small inline `bd2` with the same columns the
   cleaning logic reads, skipping straight to the point in the pipeline right
   after the original script's own `merge bd (in=a) birthday2` step. */

data bd2;
	infile datalines dlm='|';
	input child_id date_t45 : date9. tanner tcuerpo_aprobado
		dxa_m_lle_bd dxa_m_lle_bv dxa_m_lle_db dxa_m_lle_ba
		dxa_m_lrle_bd dxa_m_lrle_bv dxa_m_lrle_db dxa_m_lrle_ba
		dxa_m_rle_bd dxa_m_rle_bv dxa_m_rle_db dxa_m_rle_ba
		date_menarq_final : date9. date_birth : date9.;
	format date_t45 date_menarq_final date_birth date9.;
	datalines;
201|15JUN2014|4|1|18.2|420.1|76.5|182.3|.|.|.|.|17.9|405.7|72.8|178.1|.|10JUL2001
202|22JUL2014|5|1|.|.|.|.|20.1|455.0|91.4|195.6|20.5|460.2|94.3|198.0|03JAN2013|02FEB2001
203|09AUG2014|4|1|15.6|380.4|59.3|165.2|.|.|.|.|15.1|375.9|56.7|162.8|.|19MAR2002
204|30SEP2014|4|0|.|.|.|.|.|.|.|.|.|.|.|.|.|11APR2001
205|12OCT2014|5|1|22.0|500.3|110.2|210.4|21.6|495.8|108.0|207.9|.|.|.|.|.|25MAY2000
;
run;

* Get distribution of Tanner stage;
proc freq data = bd2;
	table tanner;
run;

* Get number of girls with breast data;
Proc sql;
	select
	count (distinct child_id) as NGirls 'Number of Girls'
	from bd2;
quit;

* Get year of Tanner visit;
data bd2;
	set bd2;
	t45year = year(date_t45);
run;

proc contents data = bd2; run;

* Keep only relevant vars;
data bd2a;
	set bd2;
	keep child_id date_t45
		dxa_m_lle_bd 	dxa_m_lle_bv 	dxa_m_lle_db 	dxa_m_lle_ba
		dxa_m_lrle_bd	dxa_m_lrle_bv 	dxa_m_lrle_db 	dxa_m_lrle_ba
		dxa_m_rle_bd 	dxa_m_rle_bv 	dxa_m_rle_db 	dxa_m_rle_ba
		tanner tcuerpo_aprobado
		date_menarq_final t45year date_birth ;
run;

* Get missing information;
data bd3;
	set bd2a;
	* breast density (%FGV);
	if dxa_m_lle_bd=. and dxa_m_lrle_bd=. and dxa_m_rle_bd=. then missingBD=1; else missingBD=0;
	if dxa_m_lle_bd=. and dxa_m_lrle_bd=. and dxa_m_rle_bd=. then BD=.; else BD=1;
	* breast volume (cm3);
	if dxa_m_lle_bv=. and dxa_m_lrle_bv=. and dxa_m_rle_bv=. then missingBV=1; else missingBV=0;
	if dxa_m_lle_bv=. and dxa_m_lrle_bv=. and dxa_m_rle_bv=. then BV=.; else BV=1;
	* density volume (absolute FGV, cm3);
	if dxa_m_lle_db=. and dxa_m_lrle_db=. and dxa_m_rle_db=. then missingDB=1; else missingDB=0; * ;
	if dxa_m_lle_db=. and dxa_m_lrle_db=. and dxa_m_rle_db=. then DB=.; else DB=1;
	* determine months of follow-up for menarche ;
	if date_menarq_final ne . then followup=(date_menarq_final-date_birth)/365.25; else followup=(date_t45-date_birth)/365.25;
	if date_menarq_final ne . then followup_mo=(date_menarq_final-date_birth)/30.5; else followup_mo=(date_t45-date_birth)/30.5;
	* get menarche;
	if date_menarq_final > date_t45 then menarche = 0; else if 0 < date_menarq_final <= date_t45 then menarche = 1; else menarche = .;
run;

proc freq data = bd3;
	table missingBD BD missingBV BV missingDB DB tcuerpo_aprobado*menarche ;
	run;

* Creating final breast variables;
data bd4;
	set bd3;

	/* creating mean absolute breast density volume (aFGV) */
	if dxa_m_lle_db=. and dxa_m_lrle_db=. and dxa_m_rle_db=. then delete;
	dxa_m_lle_db=ABS(dxa_m_lle_db); dxa_m_rle_db=ABS(dxa_m_rle_db); dxa_m_lrle_db=ABS(dxa_m_lrle_db);
	avg_aFGV=mean(dxa_m_lle_db,dxa_m_rle_db); /* take the average of the R and L */
	if avg_aFGV=. then avg_aFGV=mean(dxa_m_lrle_db,dxa_m_rle_db);  /* if one of the left is missing, use 2nd left */

	/* creating mean % FGV (%FGV) */
	dxa_m_lle_bd=ABS(dxa_m_lle_bd); dxa_m_rle_bd=ABS(dxa_m_rle_bd); dxa_m_lrle_bd=ABS(dxa_m_lrle_bd);
	avg_perFGV=mean(dxa_m_lle_bd,dxa_m_rle_bd);
	if avg_perFGV=. then avg_perFGV=mean(dxa_m_lrle_bd,dxa_m_rle_bd);

	/* creating mean Total breast volume) */
	dxa_m_lle_bv=ABS(dxa_m_lle_bv); dxa_m_rle_bv=ABS(dxa_m_rle_bv); dxa_m_lrle_bv=ABS(dxa_m_lrle_bv);
	avg_TotVol=mean(dxa_m_lle_bv,dxa_m_rle_bv);
	if avg_TotVol=. then avg_TotVol=mean(dxa_m_lrle_bv,dxa_m_rle_bv);

	/* creating mean Total breast area) */
	dxa_m_lle_ba=ABS(dxa_m_lle_ba); dxa_m_rle_ba=ABS(dxa_m_rle_ba); dxa_m_lrle_ba=ABS(dxa_m_lrle_ba);
	avg_TotArea=mean(dxa_m_lle_ba,dxa_m_rle_ba);
	if avg_TotArea=. then avg_TotArea=mean(dxa_m_lrle_ba,dxa_m_rle_ba);

run;

proc means data = bd4 n nmiss min mean median max;
var avg_aFGV avg_perFGV avg_TotVol avg_TotArea;
run;

proc contents data = bd4; run;

* keeping relevant vars;
data bdfinal;
	set bd4;
	keep child_id date_birth date_menarq_final date_t45 t45year tcuerpo_aprobado
	missingBD missingBV missingDB menarche BD BV DB avg_aFGV avg_perFGV avg_TotVol;
	run;

proc print data = bdfinal; run;
