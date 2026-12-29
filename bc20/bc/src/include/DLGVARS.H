/* DLGVARS.H: other variables that dialogs fill, or that keep the text of their fields; and texts that they share with code */
#ifndef DLGVARS_H
#define DLGVARS_H

extern char versionText[];                        /* DS:008E */
extern char yesText[];                            /* DS:0C2E */
extern char noText[];                             /* DS:0C38 */
extern int screenSmallLetters;                           /* DS:8E8C */
extern char evalExpression[256];                  /* DS:8F0C */
extern char resultLine[256];                      /* DS:901C */
extern char valueEntered[256];                    /* DS:911C */
extern int mouseReversed;                         /* DS:923A */
extern int findWholeWords;                        /* DS:947E */
extern int editBackspaceUnindents;                /* DS:94D0 */
extern int findInBlock;                           /* DS:94D2 */
extern int findFromStart;                         /* DS:94D4 */
extern int editAutoIndent;                        /* DS:94D8 */
extern int findRegular;                           /* DS:94DA */
extern int editUseTabs;                           /* DS:94DC */
extern int editInsert;                            /* DS:94E0 */
extern int findBackward;                          /* DS:94E2 */
extern int editOptimalFill;                       /* DS:94E4 */
extern int findCase;                              /* DS:94EE */
extern int replacePrompt;                         /* DS:94F0 */
extern int editCursorThroughTabs;                 /* DS:94F2 */
extern int editPersistentBlocks;                  /* DS:94F4 */
extern int editGroupUndo;                         /* DS:94F8 */
extern char rangeStart[10];                       /* DS:9B68 */
extern char rangeCount[10];                       /* DS:9B72 */
extern char inspectText[256];                     /* DS:9B99 */
extern char overlayItem;                          /* DS:9F48 */
extern char itemExcludeFromLink;                           /* DS:9F4E */
extern char itemExcludeDebugInfo;                      /* DS:9F4F */
extern int saveProjectNow;                        /* DS:9F7A */
extern int saveDesktopNow;                        /* DS:9F7C */
extern int saveEnvironmentNow;                    /* DS:9F7E */

#endif
