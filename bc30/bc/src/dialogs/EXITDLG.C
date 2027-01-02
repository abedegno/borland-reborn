/* in 3.0: 78 at 0000 */
/* opts in 3.0: -mm -zREXITDLG_TEXT -zA@OVYDATA -zT@OVYDATA -zS */
/* EXITDLG.C: dialogs for the kind of program: entry and exit code, Options|Application */
#include "DIALOG.H"
#include "HELPNUMS.H"
#include "HINTS.H"
#include "DIALOGS.H"
#include "DLGFUNCS.H"
#include "OPTIONS.H"

/* ---- Options|Compiler|Entry/Exit Code */
static char prologEpilogCodeGenerationText[] = "Prolog/Epilog Code Generation                 ";
char dosStandardText[] = "DOS ~standard                             ";
char dosOverlayText[] = "DOS ~overlay                              ";
char windowsallfunctionsexportabletex[] = "Windows ~all functions exportable         ";
char windowsexplicitfunctionsexported[] = "Windows ~explicit functions exported      ";
char windowsSmartCallbacksText[] = "Windows s~mart callbacks                  ";
char windowsDllAllFunctionsText[] = "Windows ~DLL all functions exportable     ";
char windowsDllExplicitFunctionsText[] = "Windows DLL e~xplicit functions exported  ";
static char callingConventionText[] = "Calling Convention";
static char cText[] = "~C            ";
static char pascalText[] = "~Pascal       ";
static char registerText[] = "~Register     ";
static char stackOptionsText[] = "Stack Options             ";
static char standardStackFrameText[] = "Standard stack ~frame ";
static char testStackOverflowText[] = "Test stack o~verflow  ";
static choice prologEpilogCodeGenerationChoices[] = {
	{ { 3, 3, 0, HC_PROLOG_DOS, hintPrologDosStandard }, dosStandardText, 0x8000L },
	{ { 3, 4, 0, HC_PROLOG_DOS, hintPrologDosOverlay }, dosOverlayText, 1 },
	{ { 3, 5, 0, HC_PROLOG_DOS, hintWindowsAllFunctionsExportable }, windowsallfunctionsexportabletex, 0x100 },
	{ { 3, 6, 0, HC_PROLOG_DOS, hintWindowsExplicitFunctionsExported }, windowsexplicitfunctionsexported, 0x200 },
	{ { 3, 7, 0, HC_PROLOG_DOS, hintWindowsSmartCallbacks }, windowsSmartCallbacksText, 0x400 },
	{ { 3, 8, 0, HC_PROLOG_DOS, hintWindowsDllAllFunctions }, windowsDllAllFunctionsText, 0x800 },
	{ { 3, 9, 0, HC_PROLOG_DOS, hintWindowsDllExplicitFunctions }, windowsDllExplicitFunctionsText, 0x4000 }
};
static caption prologEpilogCodeGenerationTitle = { 3, 2, 0, prologEpilogCodeGenerationText };
static radioGroup prologEpilogCodeGenerationGroup = { &prologKind, 4, 7, prologEpilogCodeGenerationChoices, &prologEpilogCodeGenerationTitle };
static caption callingConventionTitle = { 3, 11, 0, callingConventionText };
static choice callingConventionChoices[] = {
	{ { 3, 12, 0, HC_CALLING_CONVENTION, hintCallC }, cText, 0 },
	{ { 3, 13, 0, HC_CALLING_CONVENTION, hintCallPascal }, pascalText, 1 },
	{ { 3, 14, 0, HC_CALLING_CONVENTION, hintCallRegister }, registerText, 2 }
};
static radioGroup callingConventionGroup = { &CALLING_CONVENTION, 1, 3, callingConventionChoices, &callingConventionTitle };
static caption stackOptionsTitle = { 23, 11, 0, stackOptionsText };
static checkBox prologBoxes[] = {
	{ { 23, 12, 0, HC_STANDARD_STACK_FRAME, hintStandardStackFrame }, standardStackFrameText,
	  &STANDARD_FRAME, 1, 1, 0, 1, 1, 1, 1 },
	{ { 23, 13, 0, HC_TEST_STACK_OVERFLOW, hintTestStackOverflow }, testStackOverflowText,
	  &OPTION_STACK_CHECK, 1, 1, 0, 0, 0, 0, 0 }
};
static checkGroup prologChecks = { 0, 2, prologBoxes, &stackOptionsTitle };
static button prologOk = { { 16, 16, 0, HC_OK, hintOk }, okText, pressedOk };
static button prologCancel = { { 28, 16, 0, HC_CANCEL, hintCancel }, cancelText, pressedCancel };
static button prologHelp = { { 40, 16, 0, HC_PROLOG_HELP, hintDialogHelp }, helpText, pressHelp };
static control prologControls[] = {
	{ CK_RADIO, &prologEpilogCodeGenerationGroup },
	{ CK_RADIO, &callingConventionGroup },
	{ CK_CHECKS, &prologChecks },
	{ CK_BUTTON, &prologOk },
	{ CK_BUTTON, &prologCancel },
	{ CK_BUTTON, &prologHelp }
};
static char prologWindowTitle[] = " Entry/Exit Code Generation ";
dialog prologDialog = { DIALOG_SHAPE(prologWindowTitle, 50, 17),
	&prologOk, 6, prologControls, closeOptionsDialog };

/* ---- Options|Application: one button sets all that such a program needs */

static char applicationDosStandardText[] = " DOS ~Standard ";
static char applicationDosOverlayText[] = " DOS ~Overlay ";
static char windowsAppText[] = " Windows ~App ";
static char applicationWindowsDllText[] = " Windows ~DLL ";
drawnControl applicationDrawn = { drawApplication, 0 };
static button applicationDosStandard = { { 3, 9, 0, HC_DOS_STANDARD, hintApplicationDosStandard }, applicationDosStandardText, pressedDosStandard };
static button applicationDosOverlay = { { 21, 9, 0, HC_DOS_OVERLAY, hintApplicationDosOverlay }, applicationDosOverlayText, pressedDosOverlay };
static button applicationWindowsApp = { { 38, 9, 0, HC_WINDOWS_APP, hintWindowsApp }, windowsAppText, pressedWindowsApp };
static button applicationWindowsDLL = { { 55, 9, 0, HC_WINDOWS_DLL, hintGenerateDll }, applicationWindowsDllText, pressedWindowsDll };
button applicationOk = { { 36, 13, 0, HC_OK, hintOk }, okText, pressedOk };
static button applicationCancel = { { 48, 13, 0, HC_CANCEL, hintCancel }, cancelText, pressedCancel };
static button applicationHelp = { { 60, 13, 0, HC_APPLICATION_HELP, hintDialogHelp }, helpText, pressHelp };
static control applicationControls[] = {
	{ CK_BUTTON, &applicationOk },
	{ CK_BUTTON, &applicationCancel },
	{ CK_BUTTON, &applicationHelp },
	{ CK_DRAWN, &applicationDrawn },
	{ CK_BUTTON, &applicationDosStandard },
	{ CK_BUTTON, &applicationDosOverlay },
	{ CK_BUTTON, &applicationWindowsApp },
	{ CK_BUTTON, &applicationWindowsDLL }
};
static char applicationWindowTitle[] = " Set Application Options ";
dialog applicationDialog = { DIALOG_SHAPE(applicationWindowTitle, 70, 14),
	&applicationOk, 8, applicationControls };
