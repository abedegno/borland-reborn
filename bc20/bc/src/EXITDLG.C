/* target: ovr121 */
/* opts: -mm -p -Y -O -Z -d -y -zREXITDLG_TEXT -zAOVRCODE -zTOVRCODE -zS */
/* EXITDLG.C: dialogs for the kind of program: entry and exit code, Options|Application */
#include "DIALOG.H"
#include "HELPNUMS.H"
#include "HINTS.H"
#include "OPTIONS.H"
#include "DLGFUNCS.H"
#include "DIALOGS.H"

/* ---- Options|Compiler|Entry/Exit Code */
static char prologEpilogCodeGenerationText[] = "Prolog/Epilog Code Generation                 ";
char dosStandardText[] = "DOS ~standard                             ";
char dosOverlayText[] = "DOS ~overlay                              ";
char windowsAllFunctionsExportableText[] = "Windows ~all functions exportable         ";
char windowsExplicitFunctionsExportedText[] = "Windows ~explicit functions exported      ";
char windowsSmartCallbacksText[] = "Windows s~mart callbacks                  ";
char windowsDllAllFunctionsText[] = "Windows ~DLL all functions exportable     ";
char windowsDllExplicitFunctionsText[] = "Windows DLL e~xplicit functions exported  ";
static char callingConventionText[] = "Calling Convention";
static char cText[] = "~C            ";
static char pascalText[] = "~Pascal       ";
static char stackOptionsText[] = "Stack Options             ";
static char standardStackFrameText[] = "Standard stack ~frame ";
static char testStackOverflowText[] = "Test stack o~verflow  ";
static choice prologEpilogCodeGenerationChoices[] = {
	{ { 3, 3, 0, HC_PROLOG_DOS, hintPrologDosStandard }, dosStandardText, PROLOG_DOS },
	{ { 3, 4, 0, HC_PROLOG_DOS_OVERLAY, hintPrologDosOverlay }, dosOverlayText, PROLOG_OVERLAY },
	{ { 3, 5, 0, HC_PROLOG_WINDOWS_ALL, hintWindowsAllFunctionsExportable }, windowsAllFunctionsExportableText, PROLOG_WINDOWS_ALL },
	{ { 3, 6, 0, HC_PROLOG_WINDOWS_EXPORTED, hintWindowsExplicitFunctionsExported }, windowsExplicitFunctionsExportedText, PROLOG_WINDOWS_EXPORTED },
	{ { 3, 7, 0, HC_PROLOG_WINDOWS_SMART, hintWindowsSmartCallbacks }, windowsSmartCallbacksText, PROLOG_WINDOWS_SMART },
	{ { 3, 8, 0, HC_PROLOG_DLL_ALL, hintWindowsDllAllFunctions }, windowsDllAllFunctionsText, PROLOG_DLL_ALL },
	{ { 3, 9, 0, HC_PROLOG_DLL_EXPORTED, hintWindowsDllExplicitFunctions }, windowsDllExplicitFunctionsText, PROLOG_DLL_EXPORTED }
};
static caption prologEpilogCodeGenerationTitle = { 3, 2, 0, prologEpilogCodeGenerationText };
static radioGroup prologEpilogCodeGenerationGroup = { &prologKind, 2, 7, prologEpilogCodeGenerationChoices, &prologEpilogCodeGenerationTitle };
static caption callingConventionTitle = { 3, 11, 0, callingConventionText };
static choice callingConventionChoices[] = {
	{ { 3, 12, 0, HC_CALLING_CONVENTION, hintCallC }, cText, 0 },
	{ { 3, 13, 0, HC_CALLING_CONVENTION, hintCallPascal }, pascalText, 1 }
};
static radioGroup callingConventionGroup = { &OPTION_CALLING_CONVENTION, 1, 2, callingConventionChoices, &callingConventionTitle };
static caption stackOptionsTitle = { 23, 11, 0, stackOptionsText };
static checkBox prologBoxes[] = {
	{ { 23, 12, 0, HC_STANDARD_STACK_FRAME, hintStandardStackFrame }, standardStackFrameText,
	  &OPTION_STANDARD_FRAME, 1, 1, 0, 1, 1, 1, 1 },
	{ { 23, 13, 0, HC_TEST_STACK_OVERFLOW, hintTestStackOverflow }, testStackOverflowText,
	  &OPTION_STACK_CHECK, 1, 1, 0, 0, 0, 0, 0 }
};
static checkGroup prologChecks = { 0, 2, prologBoxes, &stackOptionsTitle };
static button prologOk = { { 16, 15, 0, HC_OK, hintOk }, okText, pressedOk };
static button prologCancel = { { 28, 15, 0, HC_CANCEL, hintCancel }, cancelText, pressedCancel };
static button prologHelp = { { 40, 15, 0, HC_PROLOG_HELP, hintDialogHelp }, helpText, pressedHelp };
static control prologControls[] = {
	{ CK_RADIO, &prologEpilogCodeGenerationGroup },
	{ CK_RADIO, &callingConventionGroup },
	{ CK_CHECKS, &prologChecks },
	{ CK_BUTTON, &prologOk },
	{ CK_BUTTON, &prologCancel },
	{ CK_BUTTON, &prologHelp }
};

static char prologWindowTitle[] = " Entry/Exit Code Generation ";
dialog prologDialog = { DIALOG_SHAPE(prologWindowTitle, 50, 16),
	&prologOk, 6, prologControls, doneOutputKind };

/* ---- Options|Application: one button sets all that such a program needs */
static char applicationDosStandardText[] = " DOS ~Standard ";
static char applicationDosOverlayText[] = " DOS ~Overlay ";
static char windowsAppText[] = " Windows ~App ";
static char windowsDllText[] = " Windows ~DLL ";
static drawnControl applicationDrawn = { drawApplication, 0 };
static button applicationDosStandard = { { 3, 10, 0, HC_DOS_STANDARD, hintApplicationDosStandard }, applicationDosStandardText, pressedDosStandard };
static button applicationDosOverlay = { { 21, 10, 0, HC_DOS_OVERLAY, hintApplicationDosOverlay }, applicationDosOverlayText, pressedDosOverlay };
static button applicationWindowsApp = { { 38, 10, 0, HC_WINDOWS_APP, hintWindowsApp }, windowsAppText, pressedWindowsApp };
static button applicationWindowsDll = { { 55, 10, 0, HC_WINDOWS_DLL, hintWindowsDll }, windowsDllText, pressedWindowsDll };
static button applicationOk = { { 36, 14, 0, HC_OK, hintOk }, okText, pressedOk };
static button applicationCancel = { { 48, 14, 0, HC_CANCEL, hintCancel }, cancelText, pressedCancel };
static button applicationHelp = { { 60, 14, 0, HC_APPLICATION_HELP, hintDialogHelp }, helpText, pressedHelp };
static control applicationControls[] = {
	{ CK_BUTTON, &applicationOk },
	{ CK_BUTTON, &applicationCancel },
	{ CK_BUTTON, &applicationHelp },
	{ CK_DRAWN, &applicationDrawn },
	{ CK_BUTTON, &applicationDosStandard },
	{ CK_BUTTON, &applicationDosOverlay },
	{ CK_BUTTON, &applicationWindowsApp },
	{ CK_BUTTON, &applicationWindowsDll }
};

static char applicationWindowTitle[] = " Set Application Options ";
dialog applicationDialog = { DIALOG_SHAPE(applicationWindowTitle, 70, 15),
	&applicationOk, 8, applicationControls };
