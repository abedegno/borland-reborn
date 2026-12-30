/* target: ovr130 */
/* opts: -mm -p -Y -O -Z -d -y -zRSOURCDLG_TEXT -zA@OVYDATA -zT@OVYDATA -zS */
/* SOURCDLG.C: the dialog of Options|Compiler|Source */
#include "DIALOG.H"
#include "HELPNUMS.H"
#include "HINTS.H"
#include "OPTIONS.H"
#include "DLGFUNCS.H"
#include "DIALOGS.H"

/* ---- Options|Compiler|Source */
static char sourceOptionsText[] = "Source Options             ";
static char nestedCommentsText[] = "~Nested comments       ";
static char keywordsText[] = "Keywords                   ";
#ifdef TC101
static char borlandCppText[] = "~Turbo C++             ";
#else
static char borlandCppText[] = "~Borland C++           ";
#endif
static char ansiText[] = "~ANSI                  ";
static char unixVText[] = "~UNIX V                ";
static char kernighanAndRitchieText[] = "Kernighan and ~Ritchie ";
static char identifierLengthText[] = "~Identifier Length";
static caption sourceOptionsTitle = { 3, 2, 0, sourceOptionsText };
static checkBox sourceBoxes[] = {
	{ { 3, 3, 0, HC_NESTED_COMMENTS, hintNestedComments }, nestedCommentsText,
	  &COMMENT_NESTED, 1, 1, 0, 0, 0, 0, 0 }
};
static checkGroup sourceChecks = { 0, 1, sourceBoxes, &sourceOptionsTitle };
static caption keywordsTitle = { 3, 5, 0, keywordsText };
static choice keywordsChoices[] = {
#ifdef TC101					/* 1.01 has no hints for these */
	{ { 3, 6, 0, HC_KEYWORDS, hintNoText }, borlandCppText, 0 },
	{ { 3, 7, 0, HC_KEYWORDS, hintNoText }, ansiText, 1 },
	{ { 3, 8, 0, HC_KEYWORDS, hintNoText }, unixVText, 2 },
	{ { 3, 9, 0, HC_KEYWORDS, hintNoText }, kernighanAndRitchieText, 3 }
#else
	{ { 3, 6, 0, HC_KEYWORDS, hintBorlandCpp }, borlandCppText, 0 },
	{ { 3, 7, 0, HC_KEYWORDS, hintAnsi }, ansiText, 1 },
	{ { 3, 8, 0, HC_KEYWORDS, hintUnixV }, unixVText, 2 },
	{ { 3, 9, 0, HC_KEYWORDS, hintKernighanAndRitchie }, kernighanAndRitchieText, 3 }
#endif
};
static radioGroup keywordsGroup = { &LANGUAGE_MODE, 1, 4, keywordsChoices, &keywordsTitle };
static caption identifierLengthTitle = { 3, 11, 0, identifierLengthText };
static inputField identifierLengthField = { { 21, 11, 5, HC_IDENTIFIER_LENGTH, hintIdentifierLength },
	identifierText, 4, 0, acceptNameLengthValue, 0, &identifierLengthTitle };
static button sourceOk = { { 32, 2, 0, HC_OK, hintOk }, okText, pressedOk };
static button sourceCancel = { { 32, 6, 0, HC_CANCEL, hintCancel }, cancelText, pressedCancel };
static button sourceHelp = { { 32, 10, 0, HC_SOURCE_HELP, hintDialogHelp }, helpText, pressHelp };
static control sourceControls[] = {
	{ CK_CHECKS, &sourceChecks },
	{ CK_RADIO, &keywordsGroup },
	{ CK_INPUT, &identifierLengthField },
	{ CK_BUTTON, &sourceOk },
	{ CK_BUTTON, &sourceCancel },
	{ CK_BUTTON, &sourceHelp }
};

static char sourceWindowTitle[] = " Source Options ";
dialog sourceDialog = { DIALOG_SHAPE(sourceWindowTitle, 42, 12),
	&sourceOk, 6, sourceControls };
