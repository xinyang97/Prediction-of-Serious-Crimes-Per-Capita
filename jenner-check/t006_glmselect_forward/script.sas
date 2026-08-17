/* Adapted from Project2.sas (lines 20-27, 63-86, 268-274).
   Original read TRAINING.csv via INFILE from a hardcoded SAS Studio path;
   here the same-shaped sample (16 US counties, aggregate county-level
   stats) is inlined with DATALINES. The log2() transforms and the
   region-dummy DATA step (lines 63-86, "finaltraining") and the forward
   PROC GLMSELECT model (lines 268-274) are unchanged from the original.  */
data training;
	infile datalines dsd;
	input Selected id cty $ state $ area pop
		pop18 pop65 docs beds crimes hsgrad bagrad poverty unemp pcincome totalinc
		region popdensity;
	rename popdensity = popden;
	crimesper1000 = 1000*crimes/pop;
	datalines;
1,1,Los_Angeles,CA,4060,8863164,32.1,9.7,23677,27700,688936,70.0,22.3,11.6,8.0,20786,184230,4,2183.5
1,2,Cook,IL,946,5105067,29.2,12.4,15153,21550,436936,73.4,24.4,11.1,7.2,20463,104473,2,5396.5
1,3,Harris,TX,1729,2818199,31.3,7.1,7135,8934,168852,71.1,26.1,12.1,5.7,18452,52001,3,1630.1
1,4,San_Diego,CA,4205,2498016,32.3,10.2,5590,5375,66940,80.8,29.9,9.4,5.4,20894,52192,4,594.1
1,5,Orange,CA,790,2410556,29.9,9.0,5395,4406,54542,80.4,25.2,7.1,5.4,21315,51380,4,3051.3
1,6,Kings,NY,71,2300664,29.8,12.3,3823,7076,74901,63.9,15.9,24.4,9.6,10474,24102,1,32403.7
1,7,Maricopa,AZ,9203,2122101,29.9,12.9,4739,5556,142483,78.7,22.4,11.9,5.2,18135,38492,4,230.6
1,8,Dallas,TX,880,1852810,32.7,7.9,4744,6079,120836,74.6,25.8,12.6,6.3,19685,36474,3,2105.5
1,10,Wayne,MI,614,2111687,27.2,12.6,4739,7259,152146,66.7,12.0,17.8,10.0,15466,32659,2,3439.2
1,11,Middlesex,MA,822,1398468,25.0,13.7,4640,4373,53680,79.2,29.6,7.1,4.3,21365,29875,1,1701.3
1,13,Fairfax,VA,399,818584,25.4,6.8,1740,1150,17944,89.2,42.0,3.7,2.3,29542,24186,3,2051.6
1,14,Alameda,CA,738,1279182,29.7,10.4,3436,3436,58122,76.6,29.9,10.9,6.3,19809,25335,4,1732.9
1,16,Franklin,OH,540,961437,29.9,9.6,2617,4234,50232,79.6,25.6,9.9,5.5,17761,17075,2,1780.4
1,17,Milwaukee,WI,241,959275,26.9,13.9,2734,4407,52107,73.8,20.1,13.4,7.5,15794,15147,2,3980.4
1,19,Multnomah,OR,431,583887,27.9,12.6,2233,2437,42553,81.8,26.9,11.4,5.5,17968,10490,4,1354.7
1,20,Denver,CO,110,491396,29.6,10.9,2318,2482,44576,79.0,28.9,13.4,5.3,17186,8443,4,4467.2
;
run;

data training; set training;
	logarea = log2(area);
	logpop = log2(pop);
	logdocs = log2(docs);
	logbeds = log2(beds);
	logpoverty = log2(poverty);
	logtotalinc = log2(totalinc);
	logpopden = log2(popden);
run;

data finaltraining; set training;
	if region = 2 then region2 = 1; else region2 = 0;
	if region = 3 then region3 = 1; else region3 = 0;
	if region = 4 then region4 = 1; else region4 = 0;
run;

proc glmselect data=finaltraining plots=all;
   class region;
   model crimesper1000 = logarea logpop pop18 pop65 logdocs logbeds hsgrad bagrad logpoverty
   						unemp pcincome logtotalinc region logpopden
                   / selection=forward stat=all;
run;
