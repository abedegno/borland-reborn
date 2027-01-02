/* DLGVARS.H: other variables that dialogs fill, or that keep the text of their fields; and texts that they share with code */
#ifndef DLGVARS_H
#define DLGVARS_H
#include "IDETEXT.H"		/* yesText, noText */

#ifdef BC30
/* Options|Librarian: the size of a page of a library, 16 to 32768, its power of two, and the field for it */
extern unsigned libraryPageSize;
extern int libraryPageShift;
extern char far pageSizeText[];
extern int saveOpenWindows;		/* the desktop file has the windows that are open, */
extern int saveClosedWindows;		/* and the list of those that were closed */
extern int editOverwriteBlocks;
#endif
extern char versionText[];
extern char resultLine[256];
extern char valueEntered[256];
extern int mouseReversed;
extern int onlyWholeWord;
extern int editBackspaceUnindents;
extern int findWithinSelection;
extern int searchFromBeginning;
extern int editAuto;
extern int findRegularExpression;
extern int editUseTabs;
extern int isOverwriteMode;                            /* the opposite of the check box Insert mode */
extern int findBack;
extern int optimalFill;
#ifdef BC30
extern char far commonSubexpressions;	/* radio buttons in Optimizations */
#define SUBEXPRESSIONS_GLOBAL	0
#define SUBEXPRESSIONS_LOCAL	1
#define SUBEXPRESSIONS_NONE	2
#endif
extern int findCase;
extern int confirmEveryChange;
extern int editThroughTabs;
extern int keysReplace;                  /* keys replace the block: the opposite of Persistent blocks */
extern int editGroupUndos;
extern char rangeStart[10];
extern char rangeSize[10];
extern char inspectText[256];
extern char overlayItem;
extern char itemExcludeFromLink;
extern char itemExcludeDebugInfo;
extern int saveProjectNow;
extern int saveDesktopNow;
extern int saveEnvironmentNow;

#endif
