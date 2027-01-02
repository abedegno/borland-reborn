/* DLGFUNCS.H: the functions that the records of the dialogs name; DIALOG.H says when each kind is called */
#ifndef DLGFUNCS_H
#define DLGFUNCS_H

/* ---- PROGRESS.C */
extern void drawInfo(void far *control, int event);

/* ---- OPTFUNCS.C */
extern int pressedPortability(void);
extern int chosenAnsiWarningsButton(void);
extern int chosenMoreAnsiButton(void);
extern int pressFrequentButton(void);
extern int showMoreFrequentWarnings(void);
extern int pushedCppButton(void);
extern int hitsWarningCheck(void far *control, int column, int row);
extern int letterOfWarningsBox(void far *control, char key);
extern int enterWarningsBox(void far *control);
extern void paintWarnings(void far *control, int event);
extern int doneMessages(int answer);
extern int acceptNameLengthValue(void far *field, int key, int event);
extern int checkErrorLimitSetting(void far *field, int key, int event);
extern int checkWarningLimitValue(void far *field, int key, int event);
extern int checkFarThresholdText(void far *field, int key, int event);
extern int checkCodePackSize(void far *field, int key, int event);
extern int checkSegmentAlignEntry(void far *field, int key, int event);
extern int pressedMoreCodeGen(void);
extern int closeOptionsDialog(int answer);
#ifdef BC30
extern int doneWarnings(int answer);
extern int doneOptimizations(int answer);
extern int pressedNoOptimizing(void);		/* Default, Fastest Code, Smallest Code in Optimizations */
extern int pressedFastestCode(void);
extern int pressedSmallestCode(void);
#endif

/* ---- BREAKTAB.C */
extern int pressedBreakListOk(void);
extern int testFileOfBreakpoint(void far *field, int key, int event);
extern int checkBreakLine(void far *field, int key, int event);
extern int pressedEditButton(void);
extern int pressedBreakDelete(void);
extern int pressedViewInBreaks(void);
extern int pressedAtBreaks(void);
extern int pressedNewBreakpoint(void);
extern int changeBreakpoint(void);
extern void listBreaks(void far *list, int line, int event);
extern int keyInBreaks(void far *list, int key);

/* ---- DEBUGCMD.C */
extern int pressedWithout(void);
extern void stackList(void far *list, int line, int event);
extern int checkOperand(void far *field, int key, int event);
extern int checkResult(void far *field, int key, int event);
extern int checkValueNew(void far *field, int key, int event);
extern int pressedEvaluateNow(void);
extern int modifyExpression(void);
#ifdef BC30
#define checkHeap	checkHeapSize		/* the heap has a function CHECKHEAP */
#endif
extern int checkHeap(void far *field, int key, int event);

/* ---- ENVIROPT.C */
extern void beginScreenPreferences(void far *control, int event);
extern int checkTabSize(void far *field, int key, int event);
extern int donePreferencesDialog(int answer);
extern void enterMouseOptions(void far *control, int event);
extern int acceptMouseSettings(int answer);
extern void enterEditorOptions(void far *control, int event);
extern int leaveEditOptions(int answer);
extern int pressMouseSlider(void far *control, int column, int row);
extern int letterMouseSpeed(void far *control, char key);
extern int enterMouseSpeed(void far *control);
extern void drawMouseSpeed(void far *control, int event);
extern int checkDefaultExtension(void far *field, int key, int event);
#ifdef BC30
extern int checkPageSize(void far *field, int key, int event);
#endif
extern int keyDel(void far *list, int key);

/* ---- FILEBOX.C */
extern void listTreeLine(void far *list, int line, int event);
extern void showFileInfoLater(void far *control, int event);
extern int checkFile(void far *field, int key, int event);
extern int pressedReplace(void);
extern int pressedOpen(void);
extern int pressedOkWithFile(void);
extern int pressedChdirButton(void);
extern int pressedOkForChdir(void);
extern int revertPressed(void);
extern int takePathName(void far *field, int key, int event);

/* ---- EDITWIN.C */
extern int pressedReplaceOne(void);
extern int choseReplaceAll(void);
extern int okForLine(void);
extern int chosenTheRest(void);
extern int skipThis(void);

/* ---- STARTUP.C */
extern void drawAbout(void far *control, int event);
extern int letterInAbout(void far *control, char key);

/* ---- INSPCMD.C */
extern int pressedInspectOk(void);

/* ---- NOTICE.C */
extern void drawNoticeInDialog(void far *control, int event);
extern int pressedYesButton(void);
extern int pressedNoButton(void);
extern int pressedNeitherButton(void);
extern int pressedRetryButton(void);
extern int pressedReturnButton(void);

/* ---- HELPDLG.C */
extern int pressHelpCrossRef(void);
extern int pressedPrevious(void);
extern int pressHelpContents(void);
extern int pressedIndex(void);
extern int hitOnHelp(void far *control, int column, int row);
extern int letterHelp(void far *control, char key);
extern int runPane(void far *control);
extern void showHelpPage(void far *control, int event);

/* ---- PROJWIN.C */
extern void drawProjectTranslators(void far *list, int line, int event);
extern int checkOutput(void far *field, int key, int event);
extern void listInclude(void far *list, int line, int event);
extern void startAddDialog(void far *control, int event);
extern int pressedAddButton(void);
extern int leaveAddItem(int answer);

/* ---- MAINLOOP.C */
extern void drawWindowLine(void far *list, int line, int event);
extern int pressedDelete(void);

/* ---- RUNTRANS.C */
extern int pressedEditProgram(void);
extern int pressedDeleteProgram(void);
extern int pressedTransferNew(void);
extern int pressedModifyTransfer(void);
extern int verifyProgramPath(void far *field, int key, int event);
extern void showPrograms(void far *list, int line, int event);

/* ---- BUILD.C */
extern void drawApplication(void far *control, int event);
extern int pressedDosStandard(void);
extern int pressedDosOverlay(void);
extern int pressedWindowsApp(void);
extern int pressedWindowsDll(void);

#endif
