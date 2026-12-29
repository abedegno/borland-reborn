/* target: ovr071 */
/* tprof: ovr137 */
/* opts: -mm -O -d -Y -Z */
/* EMPTY.C: one function that does nothing. Nothing calls it, and TPROF.EXE has it too. There the overlay's stub has an
   entry for it, so there it is public; TD.EXE's stub has none, although uncalled public functions do get one */

#include "SYMLOAD.H"

#ifdef PROFILER
void far emptyFunction(void)
{
}
#else
static void far nothing(void)
{
}
#endif
