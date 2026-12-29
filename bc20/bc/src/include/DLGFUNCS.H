/* DLGFUNCS.H: the functions that the records of the dialogs name; DIALOG.H says when each kind is called */
#ifndef DLGFUNCS_H
#define DLGFUNCS_H

/* ---- PROGRESS.C (115E) */
extern void drawInfo(void far *control, int event);        /* 0521 */

/* ovr123, 1168 */
extern int pressedPortability(void);                              /* 0000 */
extern int chosenAnsiWarningsButton(void);                                     /* 0021 */
extern int chosenMoreAnsiButton(void);                                 /* 0042 */
extern int pressFrequentButton(void);                                 /* 0063 */
extern int showMoreFrequentWarnings(void);                             /* 0084 */
extern int pushedCppButton(void);                              /* 00A5 */
extern int hitsWarningCheck(void far *control, int column, int row);   /* 014B */
extern int letterOfWarningsBox(void far *control, char key);           /* 0173 */
extern int enterWarningsBox(void far *control);                        /* 01B9 */
extern void paintWarnings(void far *control, int event);           /* 01FB */
extern int doneMessages(int answer);                              /* 0233 */
extern int acceptNameLengthValue(void far *field, int key, int event);/* 025C */
extern int checkErrorLimitSetting(void far *field, int key, int event);  /* 0290 */
extern int checkWarningLimitValue(void far *field, int key, int event);/* 02C3 */
extern int checkFarThresholdText(void far *field, int key, int event);/* 02F6 */
extern int checkCodePackSize(void far *field, int key, int event);/* 0329 */
extern int checkSegmentAlignEntry(void far *field, int key, int event);/* 035C */
extern int pressedMoreCodeGen(void);                              /* 0390 */
extern int closeOptionsDialog(int answer);                            /* 03B1 */

/* ---- BREAKTAB.C (1197) */
extern int pressedBreakListOk(void);                                  /* 127E */
extern int testFileOfBreakpoint(void far *field, int key, int event);   /* 1286 */
extern int checkBreakLine(void far *field, int key, int event);   /* 1319 */
extern int pressedEditButton(void);                                /* 1373 */
extern int pressedBreakDelete(void);                              /* 16E1 */
extern int pressedViewInBreaks(void);                                /* 170A */
extern int pressedAtBreaks(void);                                  /* 17EB */
extern int pressedNewBreakpoint(void);                                 /* 1A5E */
extern int changeBreakpoint(void);                              /* 1A71 */
extern void listBreaks(void far *list, int line, int event);  /* 1A84 */
extern int keyInBreaks(void far *list, int key);               /* 1CEE */

/* ---- DEBUGCMD.C (11B7) */
extern int pressedWithout(void);                                   /* 00BD */
extern void stackList(void far *list, int line, int event);    /* 0223 */
extern int checkOperand(void far *field, int key, int event);  /* 033D */
extern int checkResult(void far *field, int key, int event);      /* 0374 */
extern int checkValueNew(void far *field, int key, int event);    /* 03AB */
extern int pressedEvaluateNow(void);                                 /* 0572 */
extern int modifyExpression(void);                                   /* 0594 */
extern int checkHeap(void far *field, int key, int event);    /* 0AC0 */

/* ---- ENVIROPT.C (11CF) */
extern void beginScreenPreferences(void far *control, int event);       /* 0028 */
extern int checkTabSize(void far *field, int key, int event);     /* 007D */
extern int donePreferencesDialog(int answer);                           /* 00B1 */
extern void enterMouseOptions(void far *control, int event);      /* 00EA */
extern int acceptMouseSettings(int answer);                          /* 0105 */
extern void enterEditorOptions(void far *control, int event);     /* 0134 */
extern int leaveEditOptions(int answer);                         /* 0140 */
extern int pressMouseSlider(void far *control, int column, int row); /* 0162 */
extern int letterMouseSpeed(void far *control, char key);         /* 018A */
extern int enterMouseSpeed(void far *control);                      /* 01B0 */
extern void drawMouseSpeed(void far *control, int event);         /* 046C */
extern int checkDefaultExtension(void far *field, int key, int event);   /* 0581 */
extern int keyDel(void far *list, int key);                /* 05D6 */

/* ---- FILEBOX.C (11EC) */
extern void listTreeLine(void far *list, int line, int event);        /* 00C2 */
extern void showFileInfoLater(void far *control, int event);           /* 1D98 */
extern int checkFile(void far *field, int key, int event);    /* 1EC2 */
extern int pressedReplace(void);                              /* 22E8 */
extern int pressedOpen(void);                                 /* 22FE */
extern int pressedOkWithFile(void);                                   /* 231A */
extern int pressedChdirButton(void);                                    /* 23A3 */
extern int pressedOkForChdir(void);                                    /* 23BB */
extern int revertPressed(void);                                   /* 23C7 */
extern int takePathName(void far *field, int key, int event);   /* 24E1 */

/* ---- EDITWIN.C (11F4) */
extern int pressedReplaceOne(void);                                /* 1A1F */
extern int choseReplaceAll(void);                               /* 1A27 */
extern int okForLine(void);                                   /* 1B18 */
extern int chosenTheRest(void);                               /* 1D21 */
extern int skipThis(void);                                /* 1D29 */

/* ---- STARTUP.C (123A) */
extern void drawAbout(void far *control, int event);              /* 01C8 */
extern int letterInAbout(void far *control, char key);              /* 0220 */

/* ---- INSPCMD.C (1245) */
extern int pressedInspectOk(void);                                /* 07C5 */

/* ---- NOTICE.C (1254) */
extern void drawNoticeInDialog(void far *control, int event);            /* 03B7 */
extern int pressedYesButton(void);                                      /* 03CE */
extern int pressedNoButton(void);                                       /* 03D6 */
extern int pressedNeitherButton(void);                                /* 03DE */
extern int pressedRetryButton(void);                                    /* 03E6 */
extern int pressedReturnButton(void);                                    /* 03EE */

/* ---- HELPDLG.C (125A) */
extern int pressHelpCrossRef(void);                                 /* 019C */
extern int pressedPrevious(void);                                 /* 01AB */
extern int pressHelpContents(void);                                 /* 01BA */
extern int pressedIndex(void);                                    /* 01C9 */
extern int hitOnHelp(void far *control, int column, int row);   /* 0324 */
extern int letterHelp(void far *control, char key);           /* 0374 */
extern int runPane(void far *control);                        /* 037D */
extern void showHelpPage(void far *control, int event);           /* 0425 */

/* ---- PROJWIN.C (125F) */
extern void drawProjectTranslators(void far *list, int line, int event);  /* 099C */
extern int checkOutput(void far *field, int key, int event);  /* 0A26 */
extern void listInclude(void far *list, int line, int event);     /* 0C9E */
extern void startAddDialog(void far *control, int event);           /* 0E37 */
extern int pressedAddButton(void);                                  /* 0EAF */
extern int leaveAddItem(int answer);                               /* 0F65 */

/* ---- MAINLOOP.C (1268) */
extern void drawWindowLine(void far *list, int line, int event);      /* 080A */
extern int pressedDelete(void);                             /* 0841 */

/* ---- TOOLS.C (12AB) */
extern int pressedEditProgram(void);                             /* 2020 */
extern int pressedDeleteProgram(void);                           /* 23A2 */
extern int pressedTransferNew(void);                              /* 241C */
extern int pressedModifyTransfer(void);                           /* 244B */
extern int verifyProgramPath(void far *field, int key, int event); /* 2453 */
extern void showPrograms(void far *list, int line, int event);    /* 24A6 */

/* seg011, 0074 */
extern void drawApplication(void far *control, int event);        /* 1370 */
extern int pressedDosStandard(void);                              /* 1595 */
extern int pressedDosOverlay(void);                               /* 15E1 */
extern int pressedWindowsApp(void);                               /* 162D */
extern int pressedWindowsDll(void);                               /* 1679 */

#endif
