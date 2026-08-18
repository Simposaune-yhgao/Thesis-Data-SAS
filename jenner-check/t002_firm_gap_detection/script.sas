/* Adapted from "Data before Matlab/FirmNotConsecutive.sas" (Thesis-Data-SAS).
   Original read LIBNAME DATA 'C:\Users\user\Desktop\Default Prediction\Default';
   DATA FirmData; SET DATA.model_fd_final; -- a firm-month panel keyed by PERMNO.
   Here that panel is replaced by a small inline mock panel with the same
   PERMNO/Year/Month keys (plus a couple of the RETAINed variables) covering a
   few firms, some with an intentionally skipped month so the gap-detection
   logic below (the author's own LAG-based consecutiveness check) has
   something real to find. The DATA/PROC logic itself is unmodified. */

DATA FirmData;
	INPUT PERMNO Year Month DTD Relative_Size;
	DATALINES;
10001 2005 1 3.20 0.011
10001 2005 2 3.15 0.012
10001 2005 3 3.30 0.010
10001 2005 5 3.05 0.013
10001 2005 6 2.95 0.014
10002 2005 1 5.10 0.021
10002 2005 2 5.20 0.020
10002 2005 3 5.05 0.022
10002 2005 4 4.98 0.023
10003 2005 1 1.80 0.007
10003 2005 2 1.75 0.008
10003 2005 4 1.60 0.009
10003 2005 5 1.55 0.010
10004 2005 1 6.40 0.031
10004 2005 2 6.35 0.030
10004 2005 3 6.20 0.032
;
RUN;

PROC SORT DATA = FirmData;
	BY PERMNO;
RUN;

DATA FirmDTD;
	RETAIN PERMNO year month DTD relative_size;
	SET FirmData;
RUN;

DATA FirmYearMonthOnly;
	SET FirmDTD;
	KEEP PERMNO Year Month;
Run;

DATA FirmNotConsecutive;
	SET FirmYearMonthOnly;
	Lag_Year = LAG(Year);
	Lag_Month = LAG(Month);
	Lag_Month = Lag_Month + 1;
	IF Lag_Month = 13 THEN DO;
		Lag_Year = Lag_Year + 1;
		Lag_Month = 1;
	END;
	IF PERMNO ^= LAG(PERMNO) THEN DO;
		Lag_Year = .;
		Lag_Month = .;
	END;
RUN;

DATA FirmNotConsecutive;
	SET FirmNotConsecutive;
	IF Year ^= Lag_Year OR Month ^= Lag_Month THEN OUTPUT;
RUN;

DATA FirmNotConsecutive;
	SET FirmNotConsecutive;
	IF Lag_Year = . THEN DELETE;
	IF Lag_Month = . THEN DELETE;
	DROP Lag_Year Lag_Month;
	PROC SORT NODUPKEY;
		BY PERMNO Year Month;
RUN;

PROC PRINT DATA=FirmNotConsecutive NOOBS; RUN;
