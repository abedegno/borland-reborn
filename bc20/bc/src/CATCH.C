/* target: seg036 */
/* opts: -mm -p -Y -O -Z -d -y */
/* CATCH.C: the places that wait for an error (CATCH.H). A file without code: that its segment is seg036 follows from its data, between those of
   ERRORBOX.C (seg035) and KEYQUEUE.ASM (seg037) */
#include "CATCH.H"

int catchDepth = -1;			/* none waits */
catchFrame catches[10];
