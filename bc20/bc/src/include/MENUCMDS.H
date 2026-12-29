/* MENUCMDS.H: the commands of the menus. Each gives a key back: see run in MENUS.H */
#ifndef MENUCMDS_H
#define MENUCMDS_H
#include "IDEMAIN.H"		/* givenFile, targetMade, objName; the commands of the Compile menu */
#include "IDETEXT.H"		/* emptyText */
#include "IDEWIN.H"		/* commands of the Window menu */

/* the texts of the items that show a file name, and of the transfer programs; an empty text is no item */
extern char menuNames[16][41];		/* DS:A08A */

/* ---- BREAKTAB.C (1197) */
extern int commandToggleBreakpoint(void);               /* 0A1F */
extern int commandBreakpointList(void);                 /* 1C83 */

/* ---- PROJFILE.C (11A7) */
extern int commandCloseProject(void);                   /* 1961 */
extern int commandOpenProject(void);                    /* 19EC */

/* ---- DEBUGCMD.C (11B7) */
extern int evaluateCommand(void);                       /* 06D8 */
extern int commandDebugSetup(void);                     /* 0AFE */

/* ---- STARTUP.C (123A) */
extern int commandAbout(void);                          /* 01AD */

/* ---- INSPCMD.C (1245) */
extern int commandInspect(void);                        /* 07B8 */

/* ---- PROJWIN.C (125F) */
extern int commandNotes(void);                          /* 0347 */
extern int commandOptionsOfItem(void);                  /* 03E9 */
extern int commandProjectItems(void);                   /* 0D89 */
extern int commandAddItem(void);                        /* 0FA8 */
extern int commandDeleteItem(void);                     /* 1069 */
extern int commandShowIncludes(void);                   /* 11A1 */

/* ---- MAINLOOP.C (1268) */
extern int commandListWindows(void);                    /* 090C */
extern int zoomThisWindowCommand(void);                 /* 0A30 */
extern int sizeMoveCommand(void);                       /* 10E1 */
extern int commandSaveOptions(void);                    /* 13CD */
extern int showActiveCallsCommand(void);                /* 1425 */
extern int askTableOfContentsCommand(void);             /* 144D */
extern int openAboutHelpCommand(void);                  /* 1455 */
extern int showHelpIndexCommand(void);                  /* 145D */
extern int lastTopicCommand(void);                      /* 1465 */
extern int findTopicCommand(void);                      /* 146D */

/* ---- COMMANDS.C (1270) */
extern int loadOtherFileCommand(void);                  /* 0000 */
extern int doSeparatorCommand(void);                    /* 0096: for lines between items */
extern int showGivenDialog(void);                       /* 009E: shows the dialog that is the argument of the item */
extern int commandMenu(void);                           /* 00B2: opens the menu that is the argument */
extern int createNewSource(void);                       /* 0138 */
extern int writeFileCommand(void);                      /* 01E3 */
extern int saveChangedFilesCommand(void);               /* 028C */
extern int writeFileAs(void);                           /* 02AF */
extern int commandChdir(void);                          /* 037B */
extern int commandPrintActive(void);                    /* 03AF */
extern int shellToDosCommand(void);                     /* 0426 */
extern int changeTransfers(void);                       /* 045A */
extern int quitProgramCommand(void);                    /* 04BB */
extern int askForLineNumber(void);                      /* 04E8 */
extern int searchForStringCommand(void);                /* 053F */
extern int commandSearchReplace(void);                  /* 057F */
extern int commandRepeatFind(void);                     /* 05BF */
extern int clipboardWindowCommand(void);                /* 05FF */
extern int copyTextCommand(void);                       /* 06DC */
extern int copyFromHelp(void);                          /* 0772 */
extern int undoCommand(void);                           /* 079F */
extern int redoChangeCommand(void);                     /* 07D1 */
extern int cutBlock(void);                              /* 0803 */
extern int pasteFromClipboardCommand(void);             /* 0835 */
extern int clearBlock(void);                            /* 0867 */
extern int showAFunction(void);                         /* 0899 */
extern int showMessageAfter(void);                      /* 0950 */
extern int commandPreviousError(void);                  /* 095D */
extern int runCommand(void);                            /* 096A */
extern int resetCommand(void);                          /* 0978 */
extern int stepOverFunction(void);                      /* 0986 */
extern int traceIntoCallsCommand(void);                 /* 0994 */
extern int runUntilCursor(void);                        /* 09A2 */
extern int openMessages(void);                          /* 09B0 */
extern int commandOutputPage(void);                     /* 0A11 */
extern int watchWindowCommand(void);                    /* 0A64 */
extern int commandRegisters(void);                      /* 0A9B */
extern int closeActiveWindowCommand(void);              /* 0AD2 */
extern int showUserScreenCommand(void);                 /* 0B0F */
extern int takeNextWindowCommand(void);                 /* 0BAA */
extern int repaintWholeScreenCommand(void);             /* 0BB4 */
extern int emptyAllWindowsCommand(void);                /* 0BCE */

/* ---- TOOLS.C (12AB) */
extern int commandRunTransfer(void);                    /* 1F2A */

/* ---- WATCH.C (12BF) */
extern int commandAddWatch(void);                       /* 051D */
extern int commandDeleteWatch(void);                    /* 052A */
extern int commandEditWatch(void);                      /* 05F2 */
extern int commandRemoveWatches(void);                  /* 083F */

/* seg011, 0074 */
extern int commandApplication(void);                    /* 10F8 */

#endif
