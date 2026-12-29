/* MENUCMDS.H: the commands of the menus. Each gives a key back: see run in MENUS.H */
#ifndef MENUCMDS_H
#define MENUCMDS_H
#include "IDEMAIN.H"		/* givenFile, targetMade, objName; the commands of the Compile menu */
#include "IDEWIN.H"		/* commands of the Window menu */

/* the texts of the items that show a file name, and of the transfer programs; an empty text is no item */
extern char emptyText[];			/* DS:0CAD */
extern char menuNames[16][41];		/* DS:A08A */

/* ovr136, 1197 */
extern int commandToggleBreakpoint(void);            /* 0A1F */
extern int commandBreakpointList(void);            /* 1C83 */

/* ovr139, 11A7 */
extern int commandCloseProject(void);           /* 1961 */
extern int commandOpenProject(void);            /* 19EC */

/* ovr143, 11B7 */
extern int evaluateCommand(void);               /* 06D8 */
extern int commandDebugSetup(void);               /* 0AFE */

/* ovr163, 123A */
extern int commandAbout(void);                  /* 01AD */

/* ovr165, 1245 */
extern int commandInspect(void);                /* 07B8 */

/* ovr170, 125F */
extern int commandNotes(void);           /* 0347 */
extern int commandOptionsOfItem(void);           /* 03E9 */
extern int commandProjectItems(void);                /* 0D89 */
extern int commandAddItem(void);                /* 0FA8 */
extern int commandDeleteItem(void);             /* 1069 */
extern int commandShowIncludes(void);               /* 11A1 */

/* ovr172, 1268 */
extern int commandWindowList(void);             /* 090C */
extern int commandZoom(void);                   /* 0A30 */
extern int commandSizeMove(void);               /* 10E1 */
extern int commandSaveOptions(void);            /* 13CD */
extern int commandCallStack(void);              /* 1425 */
extern int commandContents(void);               /* 144D */
extern int commandHelpOnHelp(void);             /* 1455 */
extern int commandIndex(void);                  /* 145D */
extern int commandPreviousTopic(void);          /* 1465 */
extern int commandTopicSearch(void);            /* 146D */

/* ovr173, 1270 */
extern int commandOpen(void);                   /* 0000 */
extern int commandNothing(void);                /* 0096: for lines between items */
extern int commandDialog(void);                 /* 009E: shows the dialog that is the argument of the item */
extern int commandMenu(void);                   /* 00B2: opens the menu that is the argument */
extern int commandNew(void);                    /* 0138 */
extern int commandSave(void);                   /* 01E3 */
extern int commandSaveAll(void);                /* 028C */
extern int commandSaveAs(void);                 /* 02AF */
extern int commandChangeDir(void);              /* 037B */
extern int commandPrint(void);                  /* 03AF */
extern int commandDosShell(void);               /* 0426 */
extern int commandTransfer(void);               /* 045A */
extern int commandQuit(void);                   /* 04BB */
extern int commandGoToLine(void);               /* 04E8 */
extern int commandFind(void);                   /* 053F */
extern int commandReplace(void);                /* 057F */
extern int commandSearchAgain(void);            /* 05BF */
extern int commandShowClipboard(void);          /* 05FF */
extern int commandCopy(void);                   /* 06DC */
extern int commandCopyExample(void);            /* 0772 */
extern int commandUndo(void);                   /* 079F */
extern int commandRedo(void);                   /* 07D1 */
extern int commandCut(void);                    /* 0803 */
extern int commandPaste(void);                  /* 0835 */
extern int commandClear(void);                  /* 0867 */
extern int commandLocateFunction(void);         /* 0899 */
extern int commandNextError(void);              /* 0950 */
extern int commandPreviousError(void);          /* 095D */
extern int commandRun(void);                    /* 096A */
extern int commandProgramReset(void);           /* 0978 */
extern int commandStep(void);                   /* 0986 */
extern int commandTrace(void);                  /* 0994 */
extern int commandGoToCursor(void);             /* 09A2 */
extern int commandMessages(void);               /* 09B0 */
extern int commandOutput(void);                 /* 0A11 */
extern int commandWatches(void);                /* 0A64 */
extern int commandRegisters(void);              /* 0A9B */
extern int commandClose(void);                  /* 0AD2 */
extern int commandUserScreen(void);             /* 0B0F */
extern int commandNextWindow(void);             /* 0BAA */
extern int commandRepaint(void);                /* 0BB4 */
extern int commandClearDesktop(void);           /* 0BCE */

/* ovr182, 12AB */
extern int commandRunTransfer(void);             /* 1F2A */

/* ovr185, 12BF */
extern int commandAddWatch(void);               /* 051D */
extern int commandDeleteWatch(void);            /* 052A */
extern int commandEditWatch(void);              /* 05F2 */
extern int commandRemoveWatches(void);          /* 083F */

/* seg011, 0074 */
extern int commandApplication(void);            /* 10F8 */

#endif
