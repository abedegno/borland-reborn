/* opts: -B -Tm2 -O1 -k- */
/* KBHIT.C: kbhit(), nonzero if ungetch() has put a character back or DOS has a key waiting */
#include <conio.h>
unsigned char _cFlag = 0;       /* ungetch() has put a character back, */
unsigned char _cChar = 0;       /* this one */

int kbhit(void)
{
    if (_cFlag) return 1;
    _AH = 0x0B;
    asm int 21h
    return (signed char)_AL;
}
