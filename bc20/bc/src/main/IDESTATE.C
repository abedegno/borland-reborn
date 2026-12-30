/* target: seg012 */
/* opts: -mm -p -Y -O -Z -d -y */
/* IDESTATE.C: three variables that belong to none of the files that use them. A file without code */
#include "IDEMAIN.H"

#ifndef TC101
long extendedMemory, expandedMemory;	/* what the heap got */
#endif
char chosenDirectory[68];		/* the directory of the last file box; nothing in the program reads it */
