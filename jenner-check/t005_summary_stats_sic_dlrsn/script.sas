/* Adapted from "Summary Statistics/table1.sas" (Thesis-Data-SAS).
   Original: LIBNAME VX 'D:\ResearchData\V&X'; DATA t1; SET VX.table1sic2;
   -- a firm-year panel keyed by gvkey/sic/datadate with a delisting-reason
   code (dlrsn). Here VX.table1sic2 is replaced by a small inline mock
   panel with the same columns, including a few financial-sector SIC codes
   (6000-6799, excluded by the author's own filter) and a couple of rows
   with dlrsn=02 (the bankruptcy/liquidation reason code the author counts
   in the final step). One mechanical fix: the original has two consecutive
   "data t2; set t1; ..." steps -- the first computes year=year(datadate),
   the second immediately overwrites t2 from t1 again (dropping year)
   before the financial-SIC filter. Every downstream step needs both year
   and the SIC filter on the same t2, so the two steps are combined here;
   the sort/dedup/counting logic itself is otherwise unmodified. */

data t1;
	input gvkey sic datadate :date9. dlrsn;
	format datadate date9.;
	datalines;
1001 2711 01JAN2005 .
1001 2711 01JAN2006 .
1002 3711 01JAN2005 .
1002 3711 01JAN2006 02
1003 6021 01JAN2005 .
1004 2834 01JAN2005 .
1004 2834 01JAN2006 .
1005 3674 01JAN2005 .
1005 3674 01JAN2006 03
1006 5812 01JAN2005 .
1006 5812 01JAN2006 .
1007 6311 01JAN2005 .
1008 2836 01JAN2007 .
1008 2836 01JAN2007 .
1009 3577 01JAN2007 02
1010 5411 01JAN2007 .
;
run;
data t2; set t1;
year=year(datadate);
if sic >=6000 & sic<=6799 then delete;
run;


proc sort  data=t2; by year sic gvkey; run;

data t3; set t2;
by year sic gvkey;
 if first.gvkey;/*delete repication*/
 run;

 data t4; set t3;
 by year;
if first.year then c=0;
retain c;
c+1;

if last.year;
run;
data t5; set t3;
proc sort data = t5; by year DLRSN; run;
data t6; set t5;
by year dlrsn;
if first.dlrsn then b=0;
retain b;
b+1;
if last.dlrsn;
if dlrsn =02 then output;
run;

proc print data=t4 noobs label; run;
proc print data=t6 noobs label; run;
