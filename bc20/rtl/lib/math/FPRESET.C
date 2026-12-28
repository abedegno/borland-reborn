/* opts: -O -Z -zR* -zTDATA */
/* library: MATH */
/* The floating-point state as at the program's start. */
#include <float.h>

extern void near __fpreset(void);       /* in the emulator's or the coprocessor's library */

/* _fpreset: initializes the coprocessor or the emulator again */
void _fpreset(void)
{
    __fpreset();
}
