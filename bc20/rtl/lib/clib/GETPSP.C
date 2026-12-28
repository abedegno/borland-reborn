/* opts: -O -Z -k- */
/* GETPSP.C: getpsp(), the program segment prefix */
/* match: -k- leaves out the stack frame of functions that do not need one */
#include <dos.h>

/* gives its segment (DOS 3) */
unsigned getpsp(void)
{
    _AH = 0x62;
    geninterrupt(0x21);
    return _BX;
}
