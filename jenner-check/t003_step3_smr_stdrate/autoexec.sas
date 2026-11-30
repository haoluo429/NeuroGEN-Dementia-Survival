options obs=100; /* cap input rows for the captured run */
libname ha '.';

/* small stand-ins for the two aggregated tables Step 3.1 and 3.2 build: the dementia cohort (ha.smr_dementia) and the general population (ha.smr_population) */
data ha.smr_dementia;
  length sex $1 age $5;
  do year = 2005 to 2007;
    do sex = 'F','M';
      do a = 1 to 3;
        age = scan('65-69 70-74 75-79', a, ' ');
        population = 20 + year - 2005 + 7*a + 3*(sex = 'M');
        deaths = 2 + a + (year - 2005) + (sex = 'M');
        output;
      end;
    end;
  end;
  drop a;
run;

data ha.smr_population;
  length sex $1 age $5;
  do year = 2005 to 2007;
    do sex = 'F','M';
      do a = 1 to 3;
        age = scan('65-69 70-74 75-79', a, ' ');
        population = 90000 + 1000*(year - 2005) + 15000*(a - 1) + 2000*(sex = 'M');
        deaths = round(population * (0.012 + 0.008*a + 0.003*(sex = 'M')));
        output;
      end;
    end;
  end;
  drop a;
run;
