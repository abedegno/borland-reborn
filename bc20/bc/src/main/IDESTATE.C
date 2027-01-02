/* target: seg012 */
/* opts: -mm -p -Y -O -Z -d -y */
/* in 3.0: 76 at 0932 */
/* IDESTATE.C: variables that belong to none of the files that use them. A file without code */
#include "IDEMAIN.H"

#ifdef BC30
int spareBlock = 0, spareSection = 0;	/* two handles in the project file (PROJFILE.H), always empty */
char unusedState[40];			/* match: nothing in the program uses these bytes; the name is ours */
#endif

#ifndef TC101
long extendedMemory, expandedMemory;	/* what the heap got */
#endif
char chosenDirectory[68];		/* the directory of the last file box; nothing in the program reads it */
