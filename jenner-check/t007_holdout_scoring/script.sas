/* Adapted from Project2.sas (lines 29-36, 388-444).
   Original read HOLDOUT.csv via INFILE from a hardcoded SAS Studio path;
   here the same-shaped sample (4 US counties, aggregate county-level
   stats) is inlined with DATALINES. The holdout-scoring DATA step (the
   hardcoded regression coefficients from the original's model-selection
   results, applied to score the prior/best/forward/backward/step/lasso/p
   models), the squared-error DATA step, and the summary PROC MEANS
   calls are unchanged from the original.  */
data holdout;
	infile datalines dsd;
	input Selected id cty $ state $ area pop
		pop18 pop65 docs beds crimes hsgrad bagrad poverty unemp pcincome totalinc
		region popdensity;
	rename popdensity = popden;
	crimesper1000 = 1000*crimes/pop;
	datalines;
0,9,Cuyahoga,OH,458,1412140,26.5,15.5,4034,7613,64524,74.0,17.6,12.7,7.5,17345,24499,2,3083.0
0,12,Suffolk,NY,912,1321864,25.1,11.6,2799,3335,44238,74.4,22.1,7.4,4.5,20951,27696,1,1449.9
0,15,Bexar,TX,1247,1213734,32.2,9.4,2751,3634,63421,71.7,20.5,15.6,6.1,15282,18552,3,973.3
0,18,Marion,IN,396,797159,28.4,11.8,2545,4116,52812,74.9,20.6,12.1,5.6,16960,13521,2,2013.0
;
run;

data holdout; set holdout;
	if region = 2 then region2 = 1; else region2 = 0;
	if region = 3 then region3 = 1; else region3 = 0;
	if region = 4 then region4 = 1; else region4 = 0;
	logarea = log2(area);
	logpop = log2(pop);
	logdocs = log2(docs);
	logbeds = log2(beds);
	logpoverty = log2(poverty);
	logtotalinc = log2(totalinc);
	logpopden = log2(popden);

	yhat_prior = -192.69953+3.98*logarea+1.35*pop18+0.29*pop65+0.22*hsgrad-0.28*bagrad+18.67*logpoverty
	+0.51*unemp+0.002*pcincome+12.32*region2+25.83*region3+16.45*region4+6.05*logpopden;

	yhat_best = 85.22482-30.2*logpop+1.34*pop18+0.002*pop65+3.65*logbeds-0.33*bagrad+16.8*logpoverty
	+31.5*logtotalinc+12.07*region2+26.83*region3+17.31*region4;

	yhat_forward = -92.29214+0.84*pop18+5.14*logdocs+15.92*logpoverty+0.001*pcincome+12.65*region2+24.78*region3+13.85*region4;

	yhat_backward = 378.82395-67.79*logpop+1.01*pop18+5.16*logdocs+15.89*logpoverty+1.17*unemp-0.003*pcincome
	+66.91*logtotalinc+12.85*region2+27.05*region3+15.52*region4;

	yhat_step = yhat_forward;

	yhat_lasso = -80.45022+0.8*pop18+3.53*logdocs+1.82*logbeds+11.86*logpoverty+11.68*region2+24.79*region3+17.03*region4+1.97*logpopden;

	yhat_p = 375.69458-63.75*logpop+1.0*pop18-0.01*pop65+2.55*logdocs+1.95*logbeds-0.28*hsgrad+15.43*logpoverty-0.003*pcincome+62.51*logtotalinc
	+12.08*region2+25.78*region3+19.25*region4+1.52*logpopden;
run;

data holdout; set holdout;
	err_prior = (crimesper1000-yhat_prior)**2;
	err_best = (crimesper1000-yhat_best)**2;
	err_forward = (crimesper1000-yhat_forward)**2;
	err_backward = (crimesper1000-yhat_backward)**2;
	err_step = (crimesper1000-yhat_step)**2;
	err_lasso = (crimesper1000-yhat_lasso)**2;
	err_p = (crimesper1000-yhat_p)**2;
run;

proc means data = holdout sum mean;
	var err_prior err_best err_forward err_backward err_step err_lasso err_p;
run;

proc means data = holdout mean;
	var crimesper1000;
run;
