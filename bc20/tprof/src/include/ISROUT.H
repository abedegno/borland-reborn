/* ISROUT.H: which symbols are routines of the program: ISROUT.C (ovr095) */
#ifndef ISROUT_H
#define ISROUT_H

#include "SYMBOLS.H"

int far pascal isRoutine(symbol far *s);
int far pascal routineAddress(symbol far *s, address *to);	/* the same, and where it begins */

#endif
