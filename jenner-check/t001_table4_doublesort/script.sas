/* Adapted from "table34- traning outcome/table4.sas" (Thesis-Data-SAS).
   Original read libname ff 'D:\ResearchData\FF'; data allinone; set ff.testdata;
   Here ff.testdata is replaced by an inline mock panel with the same columns
   the script expects: permno date year month price ret next_ret1 mb pi_merton
   size. The double-sort / PROC TRANSPOSE logic below is otherwise the
   author's own, unmodified, with two mechanical fixes: (1) the dangling
   reference to an undefined "table3" dataset (present in the original file)
   is replaced with the actual double-sorted "out2" dataset it was clearly
   meant to consume; (2) PROC RANK's GROUP= is corrected to the documented
   GROUPS= (SAS 9.4 Procedures Guide) -- the original's GROUP= is not valid
   SAS 9.4 syntax. */

data allinone(drop= month price next_ret1);
  input permno date year month price ret next_ret1 mb pi_merton size;
  bm=1/mb;
  datalines;
10001 19980131 1998 1 22.50 0.021 0.015 1.20 0.015 12.4
10001 19980228 1998 2 23.00 0.022 0.010 1.22 0.014 12.5
10002 19980131 1998 1 45.10 -0.010 0.005 2.10 0.045 14.1
10002 19980228 1998 2 44.80 -0.007 0.008 2.05 0.048 14.0
10003 19980131 1998 1 8.75 0.045 0.030 0.85 0.220 9.3
10003 19980228 1998 2 9.10 0.040 0.028 0.88 0.210 9.4
10004 19980131 1998 1 63.20 0.012 0.011 3.30 0.006 15.8
10004 19980228 1998 2 64.00 0.013 0.009 3.35 0.005 15.9
10005 19980131 1998 1 15.60 -0.030 0.015 1.05 0.095 11.0
10005 19980228 1998 2 15.10 -0.032 0.020 1.00 0.098 10.9
10006 19980131 1998 1 3.20 0.080 0.050 0.55 0.410 7.5
10006 19980228 1998 2 3.45 0.078 0.045 0.58 0.400 7.6
10007 19980131 1998 1 88.40 0.008 0.006 4.10 0.003 17.2
10007 19980228 1998 2 89.10 0.008 0.007 4.15 0.003 17.3
10008 19980131 1998 1 29.90 0.018 0.014 1.55 0.032 13.0
10008 19980228 1998 2 30.40 0.017 0.013 1.58 0.030 13.1
10009 19980131 1998 1 5.60 0.065 0.040 0.70 0.310 8.4
10009 19980228 1998 2 5.90 0.060 0.038 0.72 0.300 8.5
10010 19980131 1998 1 50.00 0.010 0.009 2.60 0.020 14.7
10010 19980228 1998 2 50.60 0.011 0.009 2.62 0.019 14.8
;
run;

proc sort data=allinone;
by permno date; run;
data allinone1; set allinone;
by permno year;
if first.year then do
	ret1=ret+1; end;
else do;
	ret1=ret1*(1+ret);
	retain ret1; end;
if last.year then
                ret2 =ret1**(1/12);
run;

proc rank data=allinone out=out1 groups=5 DESCENDING;
var pi_merton;
ranks rank1;
run;
proc sort data=out1;
by rank1 ;
run;
proc rank data=out1 out=out2 groups=5;
var size; ranks rank2; by rank1; run;
proc sort data=out2;
by rank1 rank2;
run;

proc means mean data = out2  noprint;

var ret bm pi_merton size;
class rank1 rank2;
output out=portmean(drop=_type_ _freq_) MEAN = RET Size Pi_Merton BM;
run;
DATA portmean1;
	SET portmean;
	IF rank1 = . THEN DELETE;
	IF rank2 = . THEN DELETE;
	rank1 = rank1 + 1;
	rank2 = rank2 + 1;
RUN;


proc transpose data=portmean1 OUT = TableIV(DROP = _LABEL_ );
var  ret size  pi_merton bm;
by rank1;ID rank2;
run;
PROC SORT;
		BY _NAME_;
RUN;

DATA TableIV;
	SET TableIV;
	LABEL _NAME_ = 'Variable'
					_1 = 'Small 1'
					_2 = '2'
					_3 = '3'
					_4 = '4'
					_5 = 'Big 5'
					Group1 = 'DLI (1: High, 5: Low)';
RUN;

proc print data=TableIV noobs label; run;
