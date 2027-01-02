/* target: ovr171 */
/* opts: -mm -p -Y -O -Z -d -y -zRPROJDLG_TEXT -zA@OVYDATA -zT@OVYDATA -zS */
/* in 3.0: 92 at 0000 */
/* opts in 3.0: -mm -zRPROJDLG_TEXT -zA@OVYDATA -zT@OVYDATA -zS */
/* PROJDLG.C: dialogs of the project window */
#include "DIALOG.H"
#include "HELPNUMS.H"
#include "HINTS.H"
#include "DLGVARS.H"
#include "DLGFUNCS.H"
#include "DIALOGS.H"

/* ---- Project|Include files */
static char includesWindowTitle[] = " Include Files ";
static char includeFilesForText[] = "Include files for ";
static caption includeFilesForTitle = { 2, 1, 19, includeFilesForText };
caption sourceNameTitle = { 20, 1, 0, 0 };

static char viewText[] = "  ~View  ";
static button includesView = { { 49, 5, 0, HC_INCLUDES_VIEW, hintIncludesView }, viewText, pressedOk };
static button includesCancel = { { 49, 8, 0, HC_CANCEL, hintCancel }, cancelText, pressedCancel };
static button includesHelp = { { 49, 12, 0, HC_INCLUDES_HELP, hintDialogHelp }, helpText, pressHelp };

static char includeFilesLocationText[] = "~Include files        Location";
static caption includeFilesLocationTitle = { 1, 0, 0, includeFilesLocationText };
listBox includeFilesList = { { LIST_SHAPE(3, 3, 43, 10, WF_LIST), HC_INCLUDE_FILES_LIST, hintIncludeFilesList,
	  listInclude, &includeFilesLocationTitle, 0, 0, 1, 1, 1 } };
static control includesControls[] = {
	{ CK_TEXT, &includeFilesForTitle },
	{ CK_TEXT, &sourceNameTitle },
	{ CK_LIST, &includeFilesList },
	{ CK_BUTTON, &includesView },
	{ CK_BUTTON, &includesCancel },
	{ CK_BUTTON, &includesHelp }
};
dialog includesDialog = { NUMBERED_SHAPE(includesWindowTitle, 18, 59, 15),
	&includesView, 6, includesControls };

/* ---- Project|Local options */
#ifdef BC30
static char localOptionsWindowTitle[] = " Local Options ";
#else
static char localOptionsWindowTitle[] = " Override Options ";
#endif
static char projectItemText[] = "Project Item: ";
static char commandLineOptionsText[] = "~Command Line Options                      ";
static char outputPathText[] = "Output ~Path                               ";
static char projectFileTranslatorsText[] = "Project File ~Translators                 ";
static char overlayThisModuleText[] = "~Overlay this module                 ";
static char excludeDebugInformationText[] = "~Exclude debug information           ";
static char excludeFromLinkText[] = "Exclude from ~link                   ";
static caption projectItemTitle = { 2, 1, 15, projectItemText };
caption itemNameTitle = { 16, 1, 0, 0 };
static button localOptionsOk = { { 46, 4, 0, HC_OK, hintOk }, okText, pressedOk };
static button localOptionsCancel = { { 46, 10, 0, HC_CANCEL, hintCancel }, cancelText, pressedCancel };
static button localOptionsHelp = { { 46, 16, 0, HC_LOCAL_OPTIONS_HELP, hintDialogHelp }, helpText, pressHelp };
static caption commandLineOptionsTitle = { 3, 3, 0, commandLineOptionsText };
inputField commandLineOptionsField = { { 3, 4, 38, HC_COMMAND_LINE_OPTIONS, hintCommandLineOptions },
	0, 0, 8, 0, IF_BLANKS, &commandLineOptionsTitle };
static caption outputPathTitle = { 3, 6, 0, outputPathText };
inputField outputPathField = { { 3, 7, 40, HC_OUTPUT_PATH, hintOutputPath },
#ifdef TC101
	0, 0, 0, 0, 0, &outputPathTitle };		/* 1.01 does not check the path */
#else
	0, 0, 0, checkOutput, 0, &outputPathTitle };
#endif
static caption projectFileTranslatorsTitle = { 1, 0, 0, projectFileTranslatorsText };
listBox projectFileTranslatorsList = { { { dialogColours, 0, -1, 7, 40, 7, { 3, 9, 0, 0 }, WF_LIST, 7, 7, WRITE_CUT, 0 },
	  HC_PROJECT_FILE_TRANSLATORS_LIST, hintProjectFileTranslatorsList,
	  drawProjectTranslators, &projectFileTranslatorsTitle, 0, 0, 1, 1, 1 } };
static checkBox localOptionsBoxes[] = {
	{ { 3, 18, 0, HC_OVERLAY_THIS_MODULE, hintItemOverlay }, overlayThisModuleText,
	  &overlayItem, 1, 1, 0, 2, 1, 2, 1 },
	{ { 3, 19, 0, HC_EXCLUDE_DEBUG_INFORMATION, hintItemNoDebugInfo }, excludeDebugInformationText,
	  &itemExcludeDebugInfo, 1, 1, 0, 0, 2, 0, 2 },
	{ { 3, 20, 0, HC_EXCLUDE_FROM_LINK, hintItemNoLink }, excludeFromLinkText,
	  &itemExcludeFromLink, 1, 1, 0, 1, 0, 1, 0 }
};
static checkGroup localOptionsChecks = { 0, 3, localOptionsBoxes, 0 };
static control localOptionsControls[] = {
	{ CK_TEXT, &projectItemTitle },
	{ CK_TEXT, &itemNameTitle },
	{ CK_INPUT, &commandLineOptionsField },
	{ CK_INPUT, &outputPathField },
	{ CK_LIST, &projectFileTranslatorsList },
	{ CK_CHECKS, &localOptionsChecks },
	{ CK_BUTTON, &localOptionsOk },
	{ CK_BUTTON, &localOptionsCancel },
	{ CK_BUTTON, &localOptionsHelp }
};
dialog localOptionsDialog = { DIALOG_SHAPE(localOptionsWindowTitle, 56, 21),
	&localOptionsOk, 9, localOptionsControls };
