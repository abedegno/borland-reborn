/* opts: -O -Z */
/* GETDATE.C: getdate() and gettime(), the date and time from DOS */
#include <dos.h>

/* stores the year, and the day and month together as DOS gives them */
void getdate(struct date *datep)
{
    _AH = 0x2A;
    geninterrupt(0x21);
    datep->da_year = _CX;
    *(int *)&datep->da_day = _DX;
}

/* stores the minutes and hour, then the hundredths and seconds */
void gettime(struct time *timep)
{
    _AH = 0x2C;
    geninterrupt(0x21);
    *(int *)&timep->ti_min = _CX;
    *(int *)&timep->ti_hund = _DX;
}
