/* opts: -O -Z -zR* -zTDATA */
/* library: MATH */
/* windows: -WE -O -Z */
/* The function a program can replace to handle math errors itself. */
#include <math.h>

/* matherr: 1 when the error in *e is dealt with, with e->retval the result to give; 0 to have it
   reported. This one makes underflows 0 and lets a total loss of precision pass. */
int matherr(struct exception *e)
{
    if (e->type == UNDERFLOW) {
        e->retval = 0;
        return 1;
    }
    if (e->type == TLOSS) return 1;
    return 0;
}
