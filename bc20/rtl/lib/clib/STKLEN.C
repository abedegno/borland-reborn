/* opts: -O -Z */
/* STKLEN.C: _stklen, the stack size a program gets when it does not define one */
#include <dos.h>

unsigned _stklen = 4096;
