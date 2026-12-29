/* tprof: ovr124 */
/* opts: -mm -O -d -Y -Z */
/* OLDLIST.C: the rest of an older way to select a line of a list in a window. No code calls the two functions, and nothing sets
   oldList or oldCursor. Turbo Debugger does not have them; DIALOG.C's showPane() is much like the first */
#include "LISTPANE.H"

static listPane *oldList;
static int oldChosen;
static char oldCursor;			/* the cursor stands in the line, as when text can be typed there */

void far oldShowLines(register window *w, register int what)
{
	if (oldCursor)
		showListAndCursor(w, oldList, what);
	else
		showList(w, oldList, what);
}

void far oldMarkLine(window *w, register int line)
{
	oldList->marked = oldChosen = line;
}
