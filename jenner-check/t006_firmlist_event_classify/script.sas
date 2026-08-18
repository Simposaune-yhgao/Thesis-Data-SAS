/* Adapted from "Data for JCDuan Model/firmfirmlist.sas" (Thesis-Data-SAS).
   Original: LIBNAME BEAVAR 'D:\ResearchData\duan'; %let Data_sas_IN =
   BEAVAR.model_fd_final; -- builds a per-firm start/end month window from a
   DTD-bearing panel, then merges in a delisting-code dataset and classifies
   each firm into an outcome (0=active, 1=default, 2=M&A) via the author's
   own DLSTCD-range SELECT/WHEN logic. Here BEAVAR.model_fd_final and the
   delist dataset are replaced with small inline mock panels using the same
   permno/year/month/DTD and DLSTCD columns; the %let-driven variable list
   and libname plumbing are dropped since this bundle runs standalone, but
   the firmlist start/end construction and the event classification below
   are the author's own, unmodified. */

data model_fd_final;
	input permno year month DTD relative_size exret_y Idio_Risk;
	datalines;
10001 2001 1 3.2 0.011 0.02 0.15
10001 2001 2 3.1 0.012 0.01 0.16
10001 2001 3 3.0 0.010 0.03 0.14
10002 2001 1 5.5 0.021 0.02 0.11
10002 2001 2 5.4 0.022 0.01 0.12
10002 2001 3 99999 . . .
10003 2001 1 1.1 0.005 -0.01 0.30
10003 2001 2 1.0 0.006 -0.02 0.32
10004 2001 1 6.4 0.031 0.02 0.09
10004 2001 2 6.3 0.030 0.01 0.10
10004 2001 3 6.2 0.032 0.02 0.10
;
run;

%let Variables =  relative_size exret_y  Idio_Risk  DTD ;
%let Data_sas_IN = model_fd_final;
%let year_Start = 2001;

**start to get firmlist**;
data start; set &Data_sas_IN.;
where DTD^=99999;
start=(year-%eval(&year_Start.))*12+month;
proc sort nodupkey;
by permno;
run;

data ending_tmp; set &Data_sas_IN.;
where DTD^=99999;
ending=(year-%eval(&year_Start.))*12+month;
proc sort ;
by permno descending year descending month;
run;

data ending; set ending_tmp;
proc sort nodupkey;
by permno;
run;

data firmlist; merge start ending;
by permno;
keep permno start ending;
run;

data delist;
	input permno DLSTCD;
	datalines;
10001 100
10002 450
10003 560
10004 231
;
run;

data firmlist_delist; merge firmlist(in=a) delist;
by permno;
if a=1;
run;

data firmlist_event;set firmlist_delist;
select;
         when (100=<DLSTCD<200)       event=0; ** 0:active, 1:Default, ,2: M&A, DLSTCD=delisting code;
         when (400=<DLSTCD<=499)     event=1;
         when (550=<DLSTCD<=599)     event=1;
         otherwise                                         event=2;
end;
run;

proc print data=firmlist_event noobs; run;
