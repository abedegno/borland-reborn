/* target: seg012 */
/* opts: -mm -p -Y -O -Z -d -y */
/* IDESTATE.C: three variables that belong to none of the files that use them. A file without code: its data lies between that of BUILD.C (seg011) and
   SETCOLRS.C (seg013), which has none, or IDEMAIN.C (seg014); so its segment is seg012 */
#include "IDEMAIN.H"

long extendedMemory, expandedMemory;	/* what the heap got */
char chosenDirectory[68];		/* the directory of the last file box; nothing in the program reads it */
