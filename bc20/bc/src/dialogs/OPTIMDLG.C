/* target: ovr129 */
/* opts: -mm -p -Y -O -Z -d -y -zROPTIMDLG_TEXT -zA@OVYDATA -zT@OVYDATA -zS */
/* OPTIMDLG.C: the dialog of Options|Compiler|Optimizations */
#include "DIALOG.H"
#include "HELPNUMS.H"
#include "HINTS.H"
#include "OPTIONS.H"
#include "DIALOGS.H"

/* ---- Options|Compiler|Optimizations */
static char optimizationOptionsText[] = "Optimization Options       ";
static char registerOptimizationText[] = "Register ~optimization ";
static char jumpOptimizationText[] = "~Jump optimization     ";
static char registerVariablesText[] = "Register Variables         ";
static char noneText[] = "~None                  ";
static char registerKeywordText[] = "~Register keyword      ";
static char automaticText[] = "~Automatic             ";
static char optimizeForText[] = "Optimize For               ";
static char sizeText[] = "Si~ze                  ";
static char speedText[] = "~Speed                 ";
static caption optimizationOptionsTitle = { 3, 2, 0, optimizationOptionsText };
static checkBox optimizeBoxes[] = {
	{ { 3, 3, 0, HC_REGISTER_OPTIMIZATION, hintRegisterOptimization }, registerOptimizationText,
	  &OPTION_SUPPRESS_RELOADS, 1, 1, 0, 1, 1, 1, 1 },
	{ { 3, 4, 0, HC_JUMP_OPTIMIZATION, hintJumpOptimization }, jumpOptimizationText,
	  &OPTIMIZE_ENABLED, 1, 1, 0, 0, 0, 0, 0 }
};
static checkGroup optimizeChecks = { 0, 2, optimizeBoxes, &optimizationOptionsTitle };
static caption registerVariablesTitle = { 3, 6, 0, registerVariablesText };
static choice registerVariablesChoices[] = {
	{ { 3, 7, 0, HC_REGISTER_VARIABLES, hintRegistersNone }, noneText, 0 },
	{ { 3, 8, 0, HC_REGISTER_VARIABLES, hintRegistersKeyword }, registerKeywordText, 2 },
	{ { 3, 9, 0, HC_REGISTER_VARIABLES, hintRegistersAutomatic }, automaticText, 1 }
};
static radioGroup registerVariablesGroup = { &OPTION_REGISTER_VARS, 1, 3, registerVariablesChoices, &registerVariablesTitle };
static caption optimizeForTitle = { 3, 11, 0, optimizeForText };
static choice optimizeForChoices[] = {
	{ { 3, 12, 0, HC_OPTIMIZE_FOR, hintForSize }, sizeText, 0 },
	{ { 3, 13, 0, HC_OPTIMIZE_FOR, hintForSpeed }, speedText, 1 }
};
static radioGroup optimizeForGroup = { &OPTION_OPTIMIZE_SPEED, 1, 2, optimizeForChoices, &optimizeForTitle };
static button optimizeOk = { { 32, 4, 0, HC_OK, hintOk }, okText, pressedOk };
static button optimizeCancel = { { 32, 8, 0, HC_CANCEL, hintCancel }, cancelText, pressedCancel };
static button optimizeHelp = { { 32, 12, 0, HC_OPTIMIZE_HELP, hintDialogHelp }, helpText, pressHelp };
static control optimizeControls[] = {
	{ CK_CHECKS, &optimizeChecks },
	{ CK_RADIO, &registerVariablesGroup },
	{ CK_RADIO, &optimizeForGroup },
	{ CK_BUTTON, &optimizeOk },
	{ CK_BUTTON, &optimizeCancel },
	{ CK_BUTTON, &optimizeHelp }
};

static char optimizeWindowTitle[] = " Optimization Options ";
dialog optimizeDialog = { DIALOG_SHAPE(optimizeWindowTitle, 42, 14),
	&optimizeOk, 6, optimizeControls };
