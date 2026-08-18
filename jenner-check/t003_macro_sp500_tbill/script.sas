/* Adapted from "Data before Matlab/macroeco.sas" (Thesis-Data-SAS).
   Original read LIBNAME BEAVAR 'D:\ResearchData\Duan'; DATA snp; SET BEAVAR.snp;
   and DATA tbill; SET BEAVAR.tbillrate; -- daily S&P 500 index level and
   T-bill rate series (both public market data, not firm- or person-level).
   Here BEAVAR.snp / BEAVAR.tbillrate are replaced by small inline daily
   series covering 1982-1983 (the same years the original computation
   window starts from) built from realistic, but not literal-history,
   levels. The date handling, month-end trailing-return, and merge logic
   below is the author's own, unmodified. */

data snp;
	input date :mmddyy10. Adj_Close;
	format date yymmdd10.;
	datalines;
12/31/1981 122.55
01/29/1982 120.40
02/26/1982 113.11
03/31/1982 111.96
04/30/1982 116.44
05/28/1982 111.88
06/30/1982 109.61
07/30/1982 107.09
08/31/1982 119.51
09/30/1982 120.42
10/29/1982 133.72
11/30/1982 138.54
12/31/1982 140.64
01/31/1983 145.30
02/28/1983 148.06
03/31/1983 152.96
04/29/1983 164.42
05/31/1983 162.39
06/30/1983 168.11
;
run;

DATA snp;
	SET snp;
	year=year(date);
	month=month(date);
	day= day(date);
	monthnum=(year-1982)*12+month;
	if year=1981 then delete;

RUN;
data snpmonth (keep=date yrtrail year month); set snp;
by year month;
retain prv 122.550003;
if last.month then do
	yrtrail=(Adj_Close-prv)/prv;
	prv=Adj_Close;
end;
if last.month;
if year=1982 then delete;
run;

data tbill;
	input date :mmddyy10. Adj_Close;
	format date yymmdd10.;
	datalines;
01/31/1983 8.10
02/28/1983 8.15
03/31/1983 8.60
04/29/1983 8.55
05/31/1983 8.58
06/30/1983 9.05
;
run;

DATA tbill;
	SET tbill;
year=year(date);
month=month(date);
if year=1982 then delete;
rename adj_close=tbillrate;
run;
data macroeco(keep= yrtrail tbillrate ); merge snpmonth tbill;
by year month;
if year=2010 then delete;
run;

proc print data=macroeco noobs; run;
