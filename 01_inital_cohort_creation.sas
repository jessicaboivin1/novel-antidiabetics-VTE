/* Initial steps of cohort construction */

/* Step 1: Identify patients in CPRD GOLD */

data patient;
set ad24raw.patient1;
if reggap > 30 then crd=crd;
else crd=frd;
practice=mod(id,100000);
run;
proc sort data=patient nodupkey;by practice id;run; /*n=786,364*/
proc sort data=ad24raw.practice1 out=practice nodupkey;by practice;run;
proc sort data=ad24.bridge out=bridge; by gold_pracid;run; /*n=257*/

data goldpatient;
merge bridge(in=a keep=gold_pracid rename=(gold_pracid=practice)) practice patient(where=(acceptable=1 and male ne .));
by practice;
if not a;
aurum=0;
format start end date9.;
start=max(crd+365,uts+365,'01jan2007'd);
end=min(lcd,dod,tod,'31Mar2023'd);
keep id practice start end yob male acceptable dod toreason tod aurum lcd;
run;

/*n=585,534*/

/* Step 2: Identify patients in CPRD Aurum */

data aupt;
set auad24r1.patient1 auad24r2.patient1 auad24r3.patient1;
run;

/* Combine practice records and exclude specified practices. */

data aupr;
set auad24r1.practice1 auad24r2.practice1 auad24r3.practice1;
if  practice not in (20024, 20036, 20091, 20202, 20254, 20389, 20430, 20469, 20487, 20552, 20554, 20734, 20790, 20803, 20868, 20996, 21001, 21078, 
 21118, 21172, 21173, 21277, 21334, 21390, 21444, 21451, 21553, 21558, 21585);
run;
proc sort data=aupr nodupkey;by practice;run;

proc sql;
create table aupatient as
select p.*,pr.lcd,max(regstart+365,'01jan2007'd) as start format=date9.,min(lcd,cprd_dod,regend,'31mar2023'd) as end format=date9.
from aupt as p,aupr as pr
where p.practice=pr.practice and acceptable=1 and male ne .
order by id;
quit;

/* Step 3: Restrict to patients eligible for data linkage */

proc sql;
create table lpt_gold as
select p.*
from goldpatient as p,hesadg.eligibility as h
where p.id=h.patid and h.hes_apc_e=1 and h.ons_death_e=1 and h.lsoa_e=1 
order by id;

create table lpt_aurum as
select p.*
from aupatient as p,hesada.eligibility as h
where p.id=h.patid and h.hes_apc_e=1 and h.ons_death_e=1 and h.lsoa_e=1 
order by id;
quit;

/* Step 4: Identify patients prescribed GLP-1 RAs or DPP-4 inhibitors */

proc sql;
create table anti_gold as
select a.id, min(a.date) as entry format=date9.
from ad24.anti_gold as a,lpt_gold as p,co.antidiabetic_2024 as co
where a.id=p.id and a.prodcode=co.prodcode and a.classification in (7,13,15,9,16,33) and index(productname,'Saxenda')=0   and index(productname,'Wegovy')=0 and 
      p.male ne . and '01jan2007'd <= date <='31dec2022'd 
group by a.id 
order by id;
quit;

/*n=22,226*/

proc sql;
create table anti_aurum as
select a.id, min(a.date) as entry format=date9.
from ad24.anti_aurum as a,lpt_aurum as p,covau.antidiabetic_2024 as co
where a.id=p.id and a.prodcodeid=co.prodcodeid and a.classification in (7,13,15,9,16,33) and index(productname,'Saxenda')=0 and index(productname,'Wegovy')=0 and 
      p.male ne . and '01jan2007'd <= date <='31dec2022'd 
group by a.id 
order by id;
quit;

/*n=391,081*/

data cohort1;
set anti_gold(in=a) anti_aurum(in=c);
by id;
if a then aurum=0;
if c then aurum=1;
run;

/*n=413,307*/
