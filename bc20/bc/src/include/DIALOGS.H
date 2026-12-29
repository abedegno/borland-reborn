/* DIALOGS.H: the dialogs, and the parts of them that code changes or looks at. They are in overlays: see DIALOG.H */
#ifndef DIALOGS_H
#define DIALOGS_H
#include "DIALOG.H"

/* ---- CODEDLG.C (ovr119) */
extern char tinyText[];
extern char smallText[];
extern char mediumText[];
extern char compactText[];
extern char largeText[];
extern char hugeText[];
extern char defaultForMemoryModelText[];
extern char neverText[];
extern char alwaysText[];
extern button codeGenOk;
extern dialog codeGenDialog;
extern dialog moreCodeDialog;
extern dialog cppDialog;

/* ---- EXITDLG.C (ovr121) */
extern char dosStandardText[];
extern char dosOverlayText[];
extern char windowsAllFunctionsExportableText[];
extern char windowsExplicitFunctionsExportedText[];
extern char windowsSmartCallbacksText[];
extern char windowsDllAllFunctionsText[];
extern char windowsDllExplicitFunctionsText[];
extern dialog prologDialog;
extern dialog applicationDialog;

/* ---- TOOLDLG.C (ovr124) */
extern dialog makeDialog;
extern char standardDosExeText[];
extern char overlaidDosExeText[];
extern char windowsExeText[];
extern char windowsDllText[];
extern dialog linkerDialog;
extern dialog debuggerDialog;
extern dialog namesDialog;
extern dialog directoriesDialog;
extern dialog argumentsDialog;
extern dialog informationDialog;

/* ---- OPTIMDLG.C (ovr129) */
extern dialog optimizeDialog;

/* ---- SOURCDLG.C (ovr130) */
extern dialog sourceDialog;

/* ---- WARNDLG.C (ovr132) */
extern button messagesPortability;
extern button messagesAnsiViolations;
extern button messagesCppWarnings;
extern button messagesFrequentErrors;
extern button messagesOk;
extern dialog messagesDialog;
extern dialog portabilityDialog;
extern button ansiOk;
extern dialog ansiDialog;
extern dialog moreAnsiDialog;
extern dialog cppWarningsDialog;
extern button frequentOk;
extern dialog frequentDialog;
extern dialog moreFrequentDialog;

/* ---- BREAKDLG.C (ovr137) */
extern listBox breakpointList;
extern button breakpointsAt;
extern dialog breakpointsDialog;
extern inputField conditionField;
extern inputField passCountField;
extern inputField fileNameField;
extern inputField lineNumberField;
extern dialog breakEditDialog;
extern inputField symbolNameField;
extern dialog breakAtDialog;

/* ---- FILEDLG.C (ovr142) */
extern caption pathTitle;
extern caption filenameExtTitle;
extern caption fileSizeTitle;
extern caption fileDateTitle;
extern caption fileTimeTitle;
extern button openFileOpen;
extern button openFileReplace;
extern inputField nameField;
extern listBox filesList;
extern dialog openFileDialog;
extern dialog findSourceDialog;
extern dialog saveAsDialog;
extern dialog openProjectDialog;
extern dialog readBlockDialog;
extern dialog writeBlockDialog;
extern dialog saveFileDialog;
extern inputField directoryNameField;
extern listBox directoryTreeList;
extern button changeDirOk;
extern button changeDirChdir;
extern dialog changeDirDialog;
extern inputField addItemNameField;
extern dialog addItemDialog;

/* ---- EVALDLG.C (ovr144) */
extern inputField expressionField;
extern inputField resultField;
extern inputField newValueField;
extern button evaluateEvaluate;
extern button evaluateModify;
extern dialog evaluateDialog;
extern dialog inspectDialog;
extern dialog modifyDialog;
extern dialog rangeDialog;
extern inputField watchExpressionField;
extern button watchHelp;
extern dialog watchDialog;
extern listBox callStackList;
extern dialog callStackDialog;

/* ---- MISCDLG.C (ovr147) */
extern dialog aboutDialog;
extern caption errorLine1Title;
extern caption errorLine2Title;
extern button errorOk;
extern dialog errorDialog;
extern listBox programTitlesList;
extern dialog transferDialog;
extern inputField programTitleField;
extern inputField programPathField;
extern inputField commandLineField;
extern radioGroup hotKeyGroup;
extern button transferEditNew;
extern button transferEditModify;
extern checkBox transferEditBoxes[];
extern dialog transferEditDialog;
extern inputField enterProgramParametersField;
extern dialog parametersDialog;
extern drawnControl askEnterDrawn;
extern dialog askEnterDialog;
extern dialog askYesNoDialog;
extern dialog askRetryDialog;
extern dialog askOkDialog;
extern button helpWindowCrossRef;
extern button helpWindowContents;
extern ownControl helpWindowOwn;
extern dialog helpWindowDialog;
extern listBox windowsList;
extern dialog windowListDialog;

/* ---- ENVIRDLG.C (ovr154) */
extern dialog preferencesDialog;
extern dialog shortPreferencesDialog;
extern dialog editorDialog;
extern dialog mouseDialog;
extern dialog saveOptionsDialog;
extern dialog desktopDialog;

/* ---- FINDDLG.C (ovr156) */
extern inputField enterNewLineNumberField;
extern dialog goToLineDialog;
extern inputField textToFindField;
extern dialog findDialog;
extern dialog replaceAskDialog;
extern inputField newTextField;
extern dialog replaceDialog;
extern inputField functionNameField;
extern dialog locateDialog;

/* ---- PROJDLG.C (ovr171) */
extern caption sourceNameTitle;
extern listBox includeFilesList;
extern dialog includesDialog;
extern caption itemNameTitle;
extern inputField commandLineOptionsField;
extern inputField outputPathField;
extern listBox projectFileTranslatorsList;
extern dialog localOptionsDialog;

#endif
