/* BRKGROUP.H: breakpoints in groups: on all functions of a module or class (BRKGROUP.C), and the dialogs for them (GROUPDLG.C) */
#ifndef BRKGROUP_H
#define BRKGROUP_H

#include "BREAKS.H"

/* ---- BRKGROUP.C */
void far toggleBreakpoints(list *places);	/* PLACES: of items that begin with an address. When one of them has a breakpoint, all
						   are cleared; else they get them, as a new group */
void far breakInModule(int module);		/* a new group, at the start of each of its functions */
void far breakInClass(int class);

/* ---- GROUPDLG.C */
void far askGroups(void);			/* "Group" of the Breakpoints window */

#endif
