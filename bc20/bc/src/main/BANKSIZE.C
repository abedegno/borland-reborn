/* target: seg016 */
/* opts101: -mm -p -Y -O -Z -d -y */
/* BANKSIZE.C: how much extended and expanded memory the heap got. A file without code that only Turbo C++ 1.01 has: in 2.0 the two variables
   are in IDESTATE.C */
#include "IDEMAIN.H"

#ifdef TC101
long extendedMemory, expandedMemory;
#endif
