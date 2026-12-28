/* opts: -O -Z */
/* STKLEN.C: the stack size a program gets when it does not define _stklen. */
#include <dos.h>

unsigned _stklen = 4096;
