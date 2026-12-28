/* opts: -B -Tm2 -O -Z -k- */
/* KBHIT.C: kbhit(), nonzero if DOS has a key waiting */
#include <conio.h>
int kbhit(void)
{
    _AH = 0x0B;
    asm int 21h
    return (signed char)_AL;
}
