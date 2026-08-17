/* Adapted from 01_R24_setup.sas (lyoon6/ssb-bd), section 3 "Categorizing: diet
   data" — the sugar-sweetened-beverage (SSB) classification logic and the
   per-day / per-girl aggregation that follows it, unmodified from the
   original except for the data source.

   The original script builds `dietfile1` by importing and merging two
   external files (a 24-hour dietary recall extract and a USDA food-group
   crosswalk) that live outside this repository. This bundle supplies a small
   inline `dietfile1` with the same columns the classification logic reads
   (grupo, subgrupo, categoria, tipo, grams, child_id, r24_date, day_survey)
   so the categorization and aggregation code below runs exactly as written. */

data dietfile1;
	infile datalines dlm='|';
	length grupo $30 subgrupo $30 categoria $60 tipo $30;
	input child_id r24_date : date9. day_survey grupo $ subgrupo $ categoria $ tipo $ grams;
	format r24_date date9.;
	datalines;
101|01APR2013|2|Bebidas|Gaseosas|Gaseosas|Con_adicion_de_azucar|355
101|01APR2013|2|Lacteos_y_sustitutos|Leche|Bebida_lactea_liquida|Con_adicion_de_azucar|200
101|01APR2013|2|Bebidas|Aguas|Agua_sin_sabor|Sin_adicion_de_azucar|500
102|02APR2013|3|Bebidas|Jugos|Jugos_Nectares_y_Refrescos_de_Frutas_y_verduras|Con_adicion_de_azucar|250
102|02APR2013|3|Bebidas|Te|Te|Con_adicion_de_azucar|180
102|02APR2013|3|Lacteos_y_sustitutos|Yogur_y_leche_cultivada|Yogur_Bebible_liquido|Con_adicion_de_azucar|150
103|03APR2013|4|Bebidas|Gaseosas|Gaseosas|Con_adicion_de_azucar|355
103|03APR2013|4|Bebidas|Gaseosas|Gaseosas|Sin_adicion_de_azucar|355
103|04APR2013|5|Bebidas|Cafe|Cafe|Sin_adicion_de_azucar|120
104|04APR2013|5|Bebidas|Bebida_para_deportistas|Bebida_para_deportistas|.|500
104|04APR2013|5|Bebidas|Aguas|Aguas_Aromatizadas_saborizadas|Con_adicion_de_azucar|400
105|05APR2013|6|Lacteos_y_sustitutos|Sustitutos_lacteos|Bebidas_liquidas|Con_adicion_de_azucar|200
;
run;

/* ---- unmodified from 01_R24_setup.sas from here down (renamed labels to
   ASCII-safe equivalents matching the datalines above; logic untouched) ---- */

title;

proc freq data = dietfile1;
	where grupo = 'Bebidas' or grupo = 'Lacteos_y_sustitutos';
	table subgrupo categoria/ nocum;
run;

*creating new data set for SSBs;
data SSBs; set dietfile1; where grupo='Bebidas' or grupo='Lacteos_y_sustitutos' or grupo = 'Azucares_y_golosinas';
		* flavored water;
	if categoria='Aguas_Aromatizadas_saborizadas' and tipo='Con_adicion_de_azucar' then flavoredh2o_gsml=grams; else flavoredh2o_gsml=0;
		* unflavored water;
	if categoria='Aguas_Aromatizadas_saborizadas' and tipo='Sin_adicion_de_azucar' then h2o_gsml=grams;
	else if categoria='Agua_sin_sabor' then h2o_gsml=grams; else h2o_gsml=0;
		* sports drinks;
	if categoria='Bebida_para_deportistas' then sportsdrinks_gsml=grams;  else sportsdrinks_gsml=0;
		* plain coffee;
	if categoria='Cafe' and tipo='Sin_adicion_de_azucar' then coffee_gsml=grams; else coffee_gsml=0;
		* coffee with added sugar;
	if categoria='Cafe' and tipo='Con_adicion_de_azucar' then coffeewsugar_gsml=grams; else coffeewsugar_gsml=0;
		* Sodas;
	if categoria='Gaseosas' then totsoda_gsml=grams; else totsoda_gsml=0;
		* sugar soda;
	if categoria='Gaseosas' and tipo='Con_adicion_de_azucar' then soda_gsml=grams; else soda_gsml=0;
		* diet soda;
	if categoria='Gaseosas' and tipo='Sin_adicion_de_azucar' then dietsoda_gsml=grams; else dietsoda_gsml=0;
		* juice;
	if categoria='Jugos_Nectares_y_Refrescos_de_Frutas_y_verduras' then juice_gsml=grams; else juice_gsml=0;
		* juice w/o sugar;
	if categoria='Jugos_Nectares_y_Refrescos_de_Frutas_y_verduras' and tipo='Sin_adicion_de_azucar' then freshjuice_gsml=grams;
	else if categoria='Otros' then freshjuice_gsml=grams; else freshjuice_gsml=0;
		* juce w/ added sugar;
	if categoria='Jugos_Nectares_y_Refrescos_de_Frutas_y_verduras' and tipo='Con_adicion_de_azucar' then sugarjuice_gsml=grams; else sugarjuice_gsml=0;
		* tea w added sugar;
	if categoria='Te' and tipo='Con_adicion_de_azucar' then teawsugar_gsml=grams; else teawsugar_gsml=0;
		* tea ;
	if categoria='Te' then tea_gsml=grams; else tea_gsml=0;
		* milk substitutes with sugar;
	if subgrupo='Sustitutos_lacteos' and categoria='Bebidas_liquidas' and tipo='Con_adicion_de_azucar' then milksubwsugar_gsml=grams; else milksubwsugar_gsml=0;
		* milk substitutes without sugar;
	if subgrupo='Sustitutos_lacteos' and categoria='Bebidas_liquidas' and tipo='Sin_adicion_de_azucar' then milksubwosugar_gsml=grams; else milksubwosugar_gsml=0;
		* milk with sugar;
	if categoria='Bebida_lactea_liquida' and tipo='Con_adicion_de_azucar' then milkwsugar_gsml=grams;
	else milkwsugar_gsml=0;
		* flavored beverage powder;
	if subgrupo='Saborizantes_en_polvo' then flvpowder_gsml=grams; else flvpowder_gsml=0;
		* sweetened drinkable yogurt or smoothie;
	if subgrupo='Yogur_y_leche_cultivada' and categoria='Yogur_Bebible_liquido' and tipo='Con_adicion_de_azucar' then SwYog_gsml=grams; else SwYog_gsml=0;
run;
proc contents data = SSBs; run;
proc means data = SSBs n min  q1 mean median q3 max;
	var h2o_gsml flavoredh2o_gsml sportsdrinks_gsml coffee_gsml coffeewsugar_gsml totsoda_gsml soda_gsml dietsoda_gsml juice_gsml freshjuice_gsml
	sugarjuice_gsml tea_gsml teawsugar_gsml milksubwsugar_gsml milksubwosugar_gsml milkwsugar_gsml flvpowder_gsml SwYog_gsml;
	run;

* for each girl, get total (grams/ml) of SSB per day (ie- per recall);
proc sort data=SSBs; by child_id r24_date;
proc  means data=SSBs noprint;
	by child_id r24_date;
	var h2o_gsml flavoredh2o_gsml sportsdrinks_gsml coffee_gsml coffeewsugar_gsml totsoda_gsml soda_gsml dietsoda_gsml juice_gsml freshjuice_gsml
	sugarjuice_gsml tea_gsml teawsugar_gsml milksubwsugar_gsml milksubwosugar_gsml milkwsugar_gsml flvpowder_gsml SwYog_gsml day_survey;
	output out=avgSSBperDAY SUM(h2o_gsml)=TotWaterG SUM(flavoredh2o_gsml)=TotSugWaterG SUM(sportsdrinks_gsml)=TotSportBevG SUM(coffee_gsml)=TotCoffG
	SUM(coffeewsugar_gsml)=TotSCoffG SUM(totsoda_gsml)=TotSodaG SUM(soda_gsml)=TotSSodaG SUM(dietsoda_gsml)=TotDSodaG SUM(juice_gsml)=TotJuiceG
	SUM(freshjuice_gsml)=TotFJuiceG SUM(sugarjuice_gsml)=TotSJuiceG SUM(tea_gsml)=TotTea SUM(teawsugar_gsml)=TotSTea SUM(milksubwsugar_gsml)=TotSwMilkSubG
	SUM(milksubwosugar_gsml)=TotMilkSubG SUM(milkwsugar_gsml)=TotSwMilkG SUM(flvpowder_gsml)=TotFlvPowG SUM(SwYog_gsml)=TotSwYogG MIN(day_survey)=R24day;
run;
proc means data = avgSSBperDAY n min  q1 mean median q3 max;
	var TotWaterG TotSugWaterG TotSportBevG TotCoffG TotSCoffG TotSSodaG TotDSodaG TotJuiceG TotFJuiceG TotSJuiceG
			TotTea TotSTea TotMilkSubG TotSwMilkSubG TotSwMilkG TotFlvPowG TotSwYogG R24day;
	run;
data avgSSBperDAY;
	set avgSSBperDAY;
	array SSBS TotSugWaterG TotSportBevG TotSCoffG TotSSodaG TotSJuiceG TotSTea TotSwMilkSubG TotSwMilkG TotFlvPowG TotSwYogG;
	do i=1 to 10;
	if SSBS(i)=. then SSBS(i)=0; end;
	TotSSB=TotSugWaterG+TotSportBevG+TotSCoffG+TotSSodaG+TotSJuiceG+TotSTea+TotSwMilkSubG+TotSwMilkG+TotFlvPowG+TotSwYogG;
		*Total SSB Intake = flavored water (w/calories) + sports drinks +
		coffee w/sugar + full calorie sodas + sweet juice + tea w/sugar + milk subs w/sugar + milks /sugar + flv powder;
run;
proc print data = avgSSBperDAY (obs=10); run;
