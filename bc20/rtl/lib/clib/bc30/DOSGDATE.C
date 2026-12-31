/* opts: -O1 */
/* DOSGDATE.C: _dos_getdate() and _dos_gettime() */
#include <dos.h>

void _dos_getdate(struct dosdate_t *date)
{
    _AH = 0x2A;
    geninterrupt(0x21);
    date->dayofweek = _AL;
    date->day = _DL;
    date->month = _DH;
    date->year = _CX;
}

void _dos_gettime(struct dostime_t *time)
{
    _AH = 0x2C;
    geninterrupt(0x21);
    time->hour = _CH;
    time->minute = _CL;
    time->second = _DH;
    time->hsecond = _DL;
}
