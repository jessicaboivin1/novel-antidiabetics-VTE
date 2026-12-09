/* Estimation of weighted cumulative risks, risk ratios (RRs), risk differences (RDs), and their associated 95% confidence intervals (CIs) */

%macro km(indata=,outdata=,timelist=);
ods html close;
ods listing;
proc lifetest data=&indata timelist=&timelist outsurv=t1 cs=none conftype=linear method=km plots=none reduceout notable;
time time*event(0);
strata exposure /test=logrank;
weight psweight;
run;

/* Step 1: Estimate weighted survival probabilities using the Kaplan-Meier method. */

proc lifetest data=&indata method=km plots=none timelist=&timelist;
time time*event(0);
strata exposure /test=logrank;
weight psweight;
ods output ProductLimitEstimates=p1;
run;

/* Step 2: Calculate cumulative risks and their 95% CIs */

data r1;
set t1;
risk=(1-survival)*1000;
lcl=(1-SDF_UCL)*1000;
ucl=(1-SDF_LCL)*1000;
rename  _censor_=censor;
run;

data p2;
set p1;
rename failed=event;
run;

/* Step 3: Calculate RRs and RDs */

data risk;
merge r1(where=(exposure=0) rename=(risk=risk0 time=time0 lcl=lcl0 ucl=ucl0)) r1(where=(exposure=1) rename=(risk=risk1 time=time1 lcl=lcl1 ucl=ucl1))
      p2(keep=exposure censor event where=(exposure=0) rename=(event=event0)) p2(keep=exposure censor event where=(exposure=1) rename=(event=event1));
by censor;
ratio=risk1/risk0;
difference=risk1-risk0;
run;

/* Step 4: Generate bootstrap samples */

%let NumSamples = 500; 
proc surveyselect data=&indata NOPRINT seed=1234
     out=BootSSFreq(rename=(Replicate=SampleID))
     method=urs              /* resample with replacement */
     samprate=1              /* each bootstrap sample has N observations */
     OUTHITS                 /* option to suppress the frequency var */
     reps=&NumSamples;       /* generate NumSamples bootstrap resamples */
run;

/* Step 5: Estimate weighted cumulative risks within each bootstrap sample */

proc lifetest data=BootSSFreq outsurv=bt1 cs=none conftype=linear method=km plots=none notable timelist=&timelist reduceout;
time time*event(0);
strata exposure /test=logrank;
weight psweight;
by SampleID;
run;
ods listing close;
ods html;

proc sort data=bt1 out=bt2;by SampleID exposure;run;

data bt3;
set bt2;
by SampleID exposure;
risk=(1-survival)*1000;
run;

/* Step 6: Calculate RRs and RDs within each bootstrap sample */

data br;
merge bt3(where=(exposure=0) rename=(risk=risk0 time=time0)) bt3(where=(exposure=1) rename=(risk=risk1 time=time1));
by SampleID _censor_;
ratio=risk1/risk0;
difference=risk1-risk0;
run;

/* Step 7: Estimate 95% CIs for RRs and RDs */

proc univariate data=br noprint;
   var ratio;
   output out=ci_ratio pctlpre =CI95_
          pctlpts =2.5  97.5       /* compute 95% bootstrap CI */
          pctlname=Lower Upper;
run;

proc univariate data=br noprint;
   var difference;
   output out=ci_difference pctlpre =CI95_
          pctlpts =2.5  97.5       /* compute 95% bootstrap CI */
          pctlname=Lower Upper;
run;
ods listing close;
ods html;

/* Step 8: Combine point estimates and confidence limits */

data ci_ratio;
set ci_ratio;
censor=0;
rename CI95_Lower=lower CI95_Upper=upper;

data ci_difference;
set ci_difference;
censor=0;
run;

/* Step 9: Format and output the results */

data &outdata;
merge risk ci_ratio ci_difference;
by censor;
r0=strip(put(round(risk0,0.1),5.1))||""||"("||strip(put(round(lcl0,0.1),5.1))||"-"||strip(put(round(ucl0,0.1),5.1))||")";
r1=strip(put(round(risk1,0.1),5.1))||""||"("||strip(put(round(lcl1,0.1),5.1))||"-"||strip(put(round(ucl1,0.1),5.1))||")";
rr=strip(put(round(ratio,0.01),5.2))||""||"("||strip(put(round(Lower,0.01),5.2))||"-"||strip(put(round(Upper,0.01),5.2))||")";
rd=strip(put(round(difference,0.1),5.1))||""||"("||strip(put(round(CI95_Lower,0.1),5.1))||"-"||strip(put(round(CI95_Upper,0.1),5.1))||")";
keep event0 r0 event1 r1 rr rd;
run;
ods listing close;
ods html;
%mend;
