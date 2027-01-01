/* opts: -O -Z */
/* FTIME.C: ftime(), the time with its zone */
#include <stdio.h>
#include <time.h>
#include <dos.h>
#include <sys\timeb.h>
#include <_time.h>

#ifdef _RTLDLL
#define ZONE    _timezone               /* timezone is a macro */
#else
#define ZONE    timezone
#endif

/* stores the time, the hundredths as milliseconds, the zone in minutes and whether it is
   daylight saving time */
void ftime(struct timeb *tp)
{
    struct date day, after;
    struct time now;

    tzset();
    do {                            /* again if midnight passes in between */
        getdate(&day);
        gettime(&now);
        getdate(&after);
    } while (day.da_year != after.da_year || day.da_day != after.da_day || day.da_mon != after.da_mon);
    tp->ZONE = timezone / 60L;
    if (daylight && __isDST(now.ti_hour, day.da_day, day.da_mon, day.da_year - 1970)) tp->dstflag = 1;
    else tp->dstflag = 0;
    tp->time = dostounix(&day, &now);
    tp->millitm = now.ti_hund * 10;
}
