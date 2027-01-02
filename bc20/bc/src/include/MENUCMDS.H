/* MENUCMDS.H: the commands of the menus. Each gives a key back: see run in MENUS.H */
#ifndef MENUCMDS_H
#define MENUCMDS_H
#include "IDEMAIN.H"		/* givenFile, targetMade, objName; the commands of the Compile menu */
#include "IDETEXT.H"		/* emptyText */
#include "IDEWIN.H"		/* commands of the Window menu */

/* the texts of the items that show a file name, and of the transfer programs; an empty text is no item */
extern char menuNames[16][41];

/* ---- BREAKTAB.C */
extern int commandToggleBreakpoint(void);
extern int commandBreakpointList(void);

/* ---- PROJFILE.C */
extern int commandCloseProject(void);
extern int commandOpenProject(void);

/* ---- DEBUGCMD.C */
extern int evaluateCommand(void);
extern int commandDebugSetup(void);

/* ---- STARTUP.C */
extern int commandAbout(void);

/* ---- INSPCMD.C */
extern int commandInspect(void);

/* ---- PROJWIN.C */
extern int commandNotes(void);
extern int commandOptionsOfItem(void);
extern int commandProjectItems(void);
extern int commandAddItem(void);
extern int commandDeleteItem(void);
extern int commandShowIncludes(void);

/* ---- MAINLOOP.C */
extern int commandListWindows(void);
extern int zoomThisWindowCommand(void);
extern int sizeMoveCommand(void);
extern int commandSaveOptions(void);
extern int showActiveCallsCommand(void);
extern int askTableOfContentsCommand(void);
extern int openAboutHelpCommand(void);
extern int showHelpIndexCommand(void);
extern int lastTopicCommand(void);
extern int findTopicCommand(void);

/* ---- COMMANDS.C */
extern int loadOtherFileCommand(void);
extern int doSeparatorCommand(void);                    /* for lines between items */
extern int showGivenDialog(void);                       /* shows the dialog that is the argument of the item */
extern int commandMenu(void);                           /* opens the menu that is the argument */
extern int createNewSource(void);
extern int writeFileCommand(void);
extern int saveChangedFilesCommand(void);
extern int writeFileAs(void);
extern int commandChdir(void);
extern int commandPrintActive(void);
extern int shellToDosCommand(void);
extern int changeTransfers(void);
extern int quitProgramCommand(void);
extern int askForLineNumber(void);
extern int searchForStringCommand(void);
extern int commandSearchReplace(void);
extern int commandRepeatFind(void);
extern int clipboardWindowCommand(void);
extern int copyTextCommand(void);
extern int copyFromHelp(void);
extern int undoCommand(void);
extern int redoChangeCommand(void);
extern int cutBlock(void);
extern int pasteFromClipboardCommand(void);
extern int clearBlock(void);
extern int showAFunction(void);
extern int showMessageAfter(void);
extern int commandPreviousError(void);
extern int runCommand(void);
extern int resetCommand(void);
extern int stepOverFunction(void);
extern int traceIntoCallsCommand(void);
extern int runUntilCursor(void);
extern int openMessages(void);
extern int commandOutputPage(void);
extern int watchWindowCommand(void);
extern int commandRegisters(void);
extern int closeActiveWindowCommand(void);
extern int showUserScreenCommand(void);
extern int takeNextWindowCommand(void);
extern int repaintWholeScreenCommand(void);
extern int emptyAllWindowsCommand(void);
#ifdef TC101
extern int fullMenusCommand(void);			/* Options: the menus are short, or have all items */
extern int shortMenusCommand(void);
#endif

#ifdef BC30
/* ---- ENVIROPT.C */
extern int askLibrarianOptions(void);
#endif

/* ---- RUNTRANS.C */
extern int commandRunTransfer(void);

/* ---- WATCH.C */
extern int commandAddWatch(void);
extern int commandDeleteWatch(void);
extern int commandEditWatch(void);
extern int commandRemoveWatches(void);

/* ---- BUILD.C */
extern int commandApplication(void);

#endif
