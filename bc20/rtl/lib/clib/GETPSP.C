/* opts: -O -Z -k- */
/* match: -k- leaves out the stack frame of functions that do not need one */
/* GETPSP: the program segment prefix */
#include <dos.h>

/* gives its segment (DOS 3) */
unsigned getpsp(void)
{
    _AH = 0x62;
    geninterrupt(0x21);
    return _BX;
}
