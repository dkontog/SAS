/* Macros from Oprisk.sas (lines 66-126 and 1499-1518), called on mock aggregate-loss samples */
%macro RandBetween(min, max);
   (&min + floor((1+&max-&min)*rand("uniform")))
%mend;


/*1ST MACRO FOR ADDING ROW NUMBER TO DATASETS*/

%macro rownum(id=,);
PROC SQL;
CREATE TABLE &id.
AS SELECT monotonic() AS ROW,*
FROM AGGLOSSSAMPLE_&id.
;
QUIT;
%mend;

/*MACRO FOR RANDOMISING THE ROWS IN A DATASET*/


%macro randomise(id=,);
proc sql;
create table &id.
as
 select *
     from &id.
    order by  ranuni(0);
	quit;
%mend;


/*MACRO FOR JOINING DATASETS*/
%macro JOIN(id,id1=,id2=);
proc sql;
create table &id.
as
 select aggloss
     from &id1.
  union all
select aggloss
	from &id2.
;
	quit;
%mend;






/*2ND MACRO FOR ADDING ROW NUMBER TO DATASETS*/
%macro rownum2(id=,);
PROC SQL;
CREATE TABLE ran_&id.
AS SELECT monotonic() AS ROW_NEW,*
FROM &id.
;
QUIT;
%mend;



%macro subset_95(id,pct);
proc UNIVARIATE data=&id.;                                               
   var AGGLOSS;                                                       
    output out=TEST_&id. pctlpts=&pct.  pctlpre=PostTest_
              pctlname=P95;                                  
run;                                                                 
                                                                      
/* Create macro variables for the 95th percentile values  */     
data _null_;                                                         
   set  TEST_&id.; 
    call symputx('p95',PostTest_p95);                                     
run;    
%put &p95; 
                                                                      
data  &id.;                                                             
   set  &id.   ;                                                      
/* Use a WHERE statement to subset the data  */                         
    where   AGGLOSS le &p95;                                     
	run;
%mend;

%let i=1;

data AGGLOSSSAMPLE_EXT_FRAUD1_&i;
  do k=1 to 40;
    aggloss = 1000*k + mod(k*7919, 1000);
    output;
  end;
  drop k;
run;

data AGGLOSSSAMPLE_EXT_FRAUD2_&i;
  do k=1 to 40;
    aggloss = 1500*k + mod(k*104729, 1500);
    output;
  end;
  drop k;
run;

%rownum(id=EXT_FRAUD1_&i);
%rownum(id=EXT_FRAUD2_&i);
%subset_95(EXT_FRAUD2_&i,pct=95);
%JOIN (EXT_FRAUD_&i,id1=EXT_FRAUD1_&i,id2=EXT_FRAUD2_&i);
%randomise(id=EXT_FRAUD_&i);
%rownum2(id=EXT_FRAUD_&i);

proc means data=RAN_EXT_FRAUD_&i n min max;
  var aggloss;
run;
