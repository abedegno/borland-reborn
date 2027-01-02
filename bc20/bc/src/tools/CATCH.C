/* target: seg036 */
/* opts: -mm -p -Y -O -Z -d -y */
/* in 3.0: 76 at 1A9C */
/* CATCH.C: the places that wait for an error (CATCH.H). A file without code */
#include "CATCH.H"

int catchDepth = -1;			/* none waits */
catchFrame catches[10];
