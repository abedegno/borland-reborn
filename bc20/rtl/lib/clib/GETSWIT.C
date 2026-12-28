/* opts: -O -Z -k- */
/* GETSWIT.C: getswitchar() and setswitchar(), the character that starts a DOS option, usually / */
/* match: -k- leaves out the stack frame of functions that do not need one */
#include <dos.h>

/* gives the character */
int getswitchar(void)
{
    _AX = 0x3700;
    geninterrupt(0x21);
    return _DL;
}

/* changes it */
void setswitchar(char ch)
{
    _AX = 0x3701;
    _DL = ch;
    geninterrupt(0x21);
}
