/* Adapted from "Distant to Default/failed1_sv/sv.sas" (Thesis-Data-SAS).
   Original: LIBNAME sv 'D:\ResearchData\sv'; PROC IMPORT ... DATAFILE=
   "D:\ResearchData\sv\US-nohead.csv" -- a distance-to-default (dtd) series
   keyed by a YYYYMMDD-packed numeric date -- then merged against
   ff3factor (Fama-French 3-factor data, a well-known public dataset: date,
   emkt, smb, hml). Here both the DTD series and the FF3 factors are
   replaced with small inline mock series covering the same 1990-era window
   the rest of the repo works in. The default-likelihood-indicator (DLI via
   the Normal CDF), survival-probability, and PROC CORR / PROC REG logic
   below is the author's own, unmodified. */

data dd;
	input date dtd;
	datalines;
19900131 3.10
19900228 2.95
19900331 2.80
19900430 2.40
19900531 2.10
19900630 1.90
19900731 1.60
19900831 1.30
19900930 1.05
19901031 0.85
19901130 2.20
19901231 2.60
;
run;

data DLI ; set dd;
if dtd<0 then delete ;
Dli=CDF('Normal', -(dtd),0,1);
d_date= MDY( mod(int(date/100),100)   , mod(date,100) , int(date/10000) );/*to generate "yymmdd" into "sas date"*/
year=year(d_date);month=month(d_date);
run;
proc means mean data=dli ;
var dli;
class year month;/*to split class when calculatetin means*/
output out= pd ;
run;
data sv; set pd;
if missing(year) then delete;
if missing(month) then delete;
if  _stat_ ^= 'MEAN' then delete; /*get only means*/
date=year*100+month;
sv=1-dli;
del_sv=dif(sv)/lag(sv);/*delta_sv*/
run;
proc means mean data= sv ;
var sv del_sv;
output out=sumstat_sv;
run;

data ff3factor;
	input date emkt smb hml;
	datalines;
199001 -0.0688 -0.0322 0.0231
199002 0.0085 0.0298 0.0154
199003 0.0243 0.0125 -0.0087
199004 -0.0269 -0.0198 0.0044
199005 0.0975 0.0102 -0.0212
199006 -0.0089 -0.0155 0.0067
199007 -0.0052 -0.0233 0.0198
199008 -0.0943 -0.0311 0.0289
199009 -0.0512 -0.0402 0.0176
199010 -0.0067 -0.0521 -0.0098
199011 0.0644 0.0088 0.0033
199012 0.0264 0.0211 0.0122
;
run;

data svff3(keep=date sv del_sv emkt smb hml);
merge sv ff3factor;
by date ;
run;
proc corr data=svff3;/*corr metrix*/
var del_sv emkt smb hml;
run;

proc reg data=svff3;
model  emkt=del_sv;
 model smb=del_sv;
model hml=del_sv ;  run;
