/* opts: -O1 */
/* DOSSDATE.C: _dos_setdate() and _dos_settime() */
#include <dos.h>
#include <errno.h>

/* sets DOS's date; 0, or -1 with errno set if there is no such date */
unsigned _dos_setdate(struct dosdate_t *date)
{
    _DH = date->month;
    _DL = date->day;
    _CX = date->year;
    _AH = 0x2B;
    geninterrupt(0x21);
    if (_AL == 0xFF) {
        errno = EINVAL;
        return -1;
    }
    return 0;
}

/* the same for the time */
unsigned _dos_settime(struct dostime_t *time)
{
    _CH = time->hour;
    _CL = time->minute;
    _DH = time->second;
    _DL = time->hsecond;
    _AH = 0x2D;
    geninterrupt(0x21);
    if (_AL == 0xFF) {
        errno = EINVAL;
        return -1;
    }
    return 0;
}
