/* Block 1a (External Fraud, Stressed-Extreme) of Oprisk.sas lines 140-213; the macro index &i is set here */
%let i=1;

ods graphics on;
data claimcount_ext_fraud1_&i(keep=numLosses);
	/*call streaminit(12345);*/
	label numLosses='Number of Loss Events in a Year';
	lambda=1;
	do n=1 to 500;
	numLosses=rand('POISSON',Lambda);
	output;
	end;
run;

proc freq data=claimcount_ext_fraud1_&i;
tables numLosses / plots=freqplot;
run;

/* Fit an intercept-only Poisson count model and
   write estimates to an item store */
proc countreg data=claimcount_ext_fraud1_&i;
   model numLosses= / dist=poisson;
   store countStorePoisson;
run;

/* Simulate data for Lognormal severity model */

data claimsev_ext_fraud1_&i(keep=y label='Simple Lognormal Sample');
call streaminit(45678);
label y='Response Variable';
Mu = 12.68467112;
Sigma = 2.087373901;
do n = 1 to 500;
y = exp(Mu) * rand('LOGNORMAL')**Sigma;
output;
end;
run;

proc sgplot data=claimsev_ext_fraud1_&i; histogram y; run;

/* Fit severity models and write estimates to a data set */
proc severity data=claimsev_ext_fraud1_&i criterion=aicc outest=sevest covout plots=none;
   loss y;
   dist _predefined_;
run;

/* Simulate and estimate Poisson-Lognormal compound distribution model */
proc hpcdm countstore=countStorePoisson severityest=sevest
           seed=13579 nreplicates=10000 plots=(edf(alpha=0.05) density )
           print=(summarystatistics percentiles) ;
   severitymodel logn;
   output out=aggLossSample_ext_fraud1_&i samplevar=aggloss ;
   outsum out=aggLossSummary_ext_fraud1_&i mean stddev skewness kurtosis
         p01 p05 p95 p995 pctlpts=10 30 50 70 80 90 97.5 99.9;
run;

/* Conduct parameter perturbation analysis of
   the Poisson-Lognormal compound distribution model */
proc hpcdm countstore=countStorePoisson severityest=sevest
           seed=13579 nreplicates=10000 nperturbedsamples=50
           print(only)=(perturbsummary) plots=all;
   severitymodel logn;
   output out=aggLossSample_ext_fraud1_&i  samplevar=aggloss;
   outsum out=aggLossSummary_ext_fraud1_&i mean stddev skewness kurtosis
          p01 p05 p95 p995 pctlpts=10 30 50 70 80 90 97.5 99.9;
run;






/*1b. Simulation for Moderate-Stressed*/

/*Simulate data for an intercept only Poisson Model*/

