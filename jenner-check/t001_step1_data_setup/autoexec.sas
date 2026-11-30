options obs=100; /* cap input rows for the captured run */
libname ha '.';

/* small stand-in for ha.dementia_full_data (the real file is not in the repo): 60 patients, Hong Kong style DIAG_CD + V11_A..V24_A columns */
data ha.dementia_full_data;
  length patid 8 sex $1 DIAG_CD V11_A V12_A V13_A V14_A V15_A V16_A V17_A V18_A V19_A V20_A V21_A V22_A V23_A V24_A $6;
  format dob entry_date exit_date date9.;
  array dg{15} DIAG_CD V11_A V12_A V13_A V14_A V15_A V16_A V17_A V18_A V19_A V20_A V21_A V22_A V23_A V24_A;
  do patid = 1 to 60;
    sex = ifc(mod(patid,3)=0,'M','F');
    dob = mdy(1 + mod(patid,12), 1 + mod(patid*7,27), 1920 + mod(patid*5,25));
    entry_date = mdy(1 + mod(patid*5,12), 1 + mod(patid*3,27), 2001 + mod(patid,9));
    exit_date = entry_date + 120 + mod(patid*97,1500);
    if exit_date > '31DEC2010'd then exit_date = '31DEC2010'd;
    vital_d = (mod(patid,4) ne 0) and (exit_date < '31DEC2010'd);
    do i = 1 to 15; dg{i} = ''; end;
    k = mod(patid,6);
    if k in (0,1,2) then DIAG_CD = '331.0';
    else if k = 3 then DIAG_CD = '290.4';
    else if k = 4 then do; DIAG_CD = '401.9'; V11_A = '331.82'; end;
    else do; DIAG_CD = '331.0'; V12_A = '290.4'; end;
    output;
  end;
  drop i k;
run;
