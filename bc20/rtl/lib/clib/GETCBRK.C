/* opts: -O -Z -k- */
/* match: -k- leaves out the stack frame of functions that do not need one */
/* GETCBRK: whether DOS checks for Ctrl-Break on every call */
#include <dos.h>

/* gives the setting */
int getcbrk(void)
{
    _AX = 0x3300;
    geninterrupt(0x21);
    return _DL;
}

/* changes it and gives it back */
int setcbrk(int value)
{
    _AX = 0x3301;
    _DL = value;
    geninterrupt(0x21);
    return _DL;
}
