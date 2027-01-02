/* DIALOGS.H: the dialogs, and the parts of them that code changes or looks at. They are in overlays: see DIALOG.H */
#ifndef DIALOGS_H
#define DIALOGS_H
#include "DIALOG.H"

/* ---- CODEDLG.C */
extern char far tinyText[];
extern char far smallText[];
extern char far mediumText[];
extern char far compactText[];
extern char far largeText[];
extern char far hugeText[];
extern char far defaultForMemoryModelText[];
extern char far neverText[];
extern char far alwaysText[];
extern button far codeGenOk;
extern dialog far codeGenDialog;
extern dialog far moreCodeDialog;
#ifdef TC101
extern dialog far shortCodeGenDialog;
#endif
extern dialog far cppDialog;
#ifdef BC30
extern dialog far advancedCppDialog;
#endif

/* ---- EXITDLG.C */
extern char far dosStandardText[];
extern char far dosOverlayText[];
extern char far windowsAllFunctionsExportableText[];
extern char far windowsExplicitFunctionsExportedText[];
extern char far windowsSmartCallbacksText[];
extern char far windowsDllAllFunctionsText[];
extern char far windowsDllExplicitFunctionsText[];
extern dialog far prologDialog;
extern dialog far applicationDialog;

/* ---- TOOLDLG.C */
extern dialog far makeDialog;
extern char far standardDosExeText[];
extern char far overlaidDosExeText[];
extern char far windowsExeText[];
extern char far windowsDllText[];
extern dialog far linkerDialog;
#ifdef BC30
extern dialog far librariesDialog;
extern dialog far librarianDialog;
extern dialog far helpFileDialog;
#endif
extern dialog far debuggerDialog;
extern dialog far namesDialog;
extern dialog far directoriesDialog;
extern dialog far argumentsDialog;
extern dialog far informationDialog;

/* ---- OPTIMDLG.C */
extern dialog far optimizeDialog;
#ifdef BC30
extern radioGroup far optimizeForGroup;
extern radioGroup far subexpressionsGroup;
extern radioGroup far registerVariablesGroup;
extern button far optimizeOk;
#endif

/* ---- SOURCDLG.C */
extern dialog far sourceDialog;

/* ---- WARNDLG.C */
extern button far messagesPortability;
extern button far messagesAnsiViolations;
extern button far messagesCppWarnings;
extern button far messagesFrequentErrors;
extern button far messagesOk;
extern dialog far messagesDialog;
#ifdef TC101
extern dialog far shortMessagesDialog;
#endif
extern dialog far portabilityDialog;
extern button far ansiOk;
extern dialog far ansiDialog;
extern dialog far moreAnsiDialog;
extern dialog far cppWarningsDialog;
extern button far frequentOk;
extern dialog far frequentDialog;
extern dialog far moreFrequentDialog;

/* ---- BREAKDLG.C */
extern listBox far breakpointList;
extern button far breakpointsAt;
extern dialog far breakpointsDialog;
extern inputField far conditionField;
extern inputField far passCountField;
extern inputField far fileNameField;
extern inputField far lineNumberField;
extern dialog far breakEditDialog;
extern inputField far symbolNameField;
extern dialog far breakAtDialog;

/* ---- FILEDLG.C */
extern caption far pathTitle;
extern caption far filenameExtTitle;
extern caption far fileSizeTitle;
extern caption far fileDateTitle;
extern caption far fileTimeTitle;
extern button far openFileOpen;
extern button far openFileReplace;
extern inputField far nameField;
extern listBox far filesList;
extern button far openFileHelp;
extern dialog far openFileDialog;
extern dialog far findSourceDialog;
extern dialog far saveAsDialog;
extern dialog far openProjectDialog;
extern dialog far readBlockDialog;
extern dialog far writeBlockDialog;
extern dialog far saveFileDialog;
extern inputField far directoryNameField;
extern listBox far directoryTreeList;
extern button far changeDirOk;
extern button far changeDirChdir;
extern dialog far changeDirDialog;
extern inputField far addItemNameField;
extern dialog far addItemDialog;

/* ---- EVALDLG.C */
extern inputField far expressionField;
extern inputField far resultField;
extern inputField far newValueField;
extern button far evaluateEvaluate;
extern button far evaluateModify;
extern dialog far evaluateDialog;
extern dialog far inspectDialog;
extern dialog far modifyDialog;
extern dialog far rangeDialog;
extern inputField far watchExpressionField;
extern button far watchHelp;
extern dialog far watchDialog;
extern listBox far callStackList;
extern dialog far callStackDialog;

/* ---- MISCDLG.C */
extern dialog far aboutDialog;
extern caption far errorLine1Title;
extern caption far errorLine2Title;
extern button far errorOk;
extern dialog far errorDialog;
extern listBox far programTitlesList;
extern dialog far transferDialog;
extern inputField far programTitleField;
extern inputField far programPathField;
extern inputField far commandLineField;
extern radioGroup far hotKeyGroup;
extern button far transferEditNew;
extern button far transferEditModify;
extern checkBox far transferEditBoxes[];
extern dialog far transferEditDialog;
#ifdef BC30
/* the same with the keys of the command set Alternate */
extern radioGroup far alternateHotKeyGroup;
extern button far alternateEditNew;
extern button far alternateEditModify;
extern dialog far alternateEditDialog;
#endif
extern inputField far argumentsField;
extern inputField far enterProgramParametersField;
extern dialog far parametersDialog;
extern drawnControl far noticeDrawn;
extern dialog far askCancelDialog;
#ifdef BC30
extern dialog far askYesOrNoDialog;	/* without Cancel */
#endif
extern dialog far askYesNoDialog;
extern dialog far askRetryDialog;
extern dialog far askEnterOrCancelDialog;
extern button far helpWindowCrossRef;
extern button far helpWindowContents;
extern ownControl far helpWindowOwn;
extern dialog far helpWindowDialog;
extern listBox far windowsList;
extern dialog far windowListDialog;

/* ---- ENVIRDLG.C */
extern dialog far preferencesDialog;
extern dialog far shortPreferencesDialog;
extern dialog far editorDialog;
extern dialog far mouseDialog;
extern dialog far saveOptionsDialog;
extern dialog far desktopDialog;

/* ---- FINDDLG.C */
extern inputField far enterNewLineNumberField;
extern dialog far goToLineDialog;
extern inputField far textToFindField;
extern dialog far findDialog;
extern dialog far replaceAskDialog;
extern inputField far newTextField;
extern dialog far replaceDialog;
extern inputField far functionNameField;
extern dialog far locateDialog;

/* ---- PROJDLG.C */
extern caption far sourceNameTitle;
extern listBox far includeFilesList;
extern dialog far includesDialog;
extern caption far itemNameTitle;
extern inputField far commandLineOptionsField;
extern inputField far outputPathField;
extern listBox far projectFileTranslatorsList;
extern dialog far localOptionsDialog;

#endif
