/* in 3.0: 82 at 0000 */
/* opts in 3.0: -mm -zROPTIMDLG_TEXT -zA@OVYDATA -zT@OVYDATA -zS */
/* OPTIMDLG.C: the dialog of Options|Compiler|Optimizations */
#include "DIALOG.H"
#include "HELPNUMS.H"
#include "HINTS.H"
#include "DIALOGS.H"
#include "DLGFUNCS.H"
#include "DLGVARS.H"
#include "OPTIONS.H"

/* ---- Options|Compiler|Optimizations */
static char optimizeForText[] = "Optimize For            ";
static char sizeText[] = "Si~ze               ";
static char speedText[] = "S~peed              ";
static char registerVariablesText[] = "Register Variables      ";
static char noneText[] = "~None               ";
static char registerKeywordText[] = "Register key~word   ";
static char automaticText[] = "~Automatic          ";
static char optimizationsText[] = "Optimizations                    ";
static char globalRegisterAllocationText[] = "~Global register allocation  ";
static char invariantCodeMotionText[] = "~Invariant code motion       ";
static char inductionVariablesText[] = "Induction ~variables         ";
static char loopOptimizationText[] = "~Loop optimization           ";
static char supressRedundantLoadsText[] = "S~upress redundant loads     ";
static char copyPropagationText[] = "~Copy propagation            ";
static char assumeNoPointerAliasingText[] = "Assu~me no pointer aliasing  ";
static char deadCodeEliminationText[] = "D~ead code elimination       ";
static char jumpOptimizationText[] = "~Jump optimization           ";
static char inlineIntrinsicFunctionsText[] = "Inline int~rinsic functions  ";
static char standardStackFrameText[] = "S~tandard stack frame        ";
static char commonSubexpressionsText[] = "Common Subexpressions   ";
static char optimizeGloballyText[] = "Optimize glo~bally  ";
static char optimizeLocallyText[] = "Optimize locall~y   ";
static char noOptimizationText[] = "No ~optimization    ";
static char defaultText[] = " ~Default       ";
static char fastestCodeText[] = " ~Fastest Code  ";
static char smallestCodeText[] = " ~Smallest Code ";
static caption optimizeForTitle = { 38, 12, 0, optimizeForText };
static choice optimizeForChoices[] = {
	{ { 38, 13, 0, HC_OPTIMIZE_FOR, hintForSize }, sizeText, 0 },
	{ { 38, 14, 0, HC_OPTIMIZE_FOR, hintForSpeed }, speedText, 1 }
};
radioGroup optimizeForGroup = { &OPTIMIZE_SPEED, 1, 2, optimizeForChoices, &optimizeForTitle };
static caption optimizationsTitle = { 3, 2, 0, optimizationsText };
static checkBox optimizeBoxes[] = {
	{ { 3, 3, 0, HC_GLOBAL_REGISTER_ALLOCATION, hintGlobalRegisterAllocation }, globalRegisterAllocationText,
	  &GLOBAL_REGISTERS, 1, 1, 0, 10, 1, 10, 1 },
	{ { 3, 4, 0, HC_INVARIANT_CODE_MOTION, hintInvariantCodeMotion }, invariantCodeMotionText,
	  &MOVE_INVARIANTS, 1, 1, 0, 0, 2, 0, 2 },
	{ { 3, 5, 0, HC_INDUCTION_VARIABLES, hintInductionVariables }, inductionVariablesText,
	  &INDUCTION_VARIABLES, 1, 1, 0, 1, 3, 1, 3 },
	{ { 3, 6, 0, HC_JUMP_OPTIMIZATION, hintJumpOptimization }, loopOptimizationText,
	  &COMPACT_LOOPS, 1, 1, 0, 2, 4, 2, 4 },
	{ { 3, 7, 0, HC_REGISTER_OPTIMIZATION, hintRegisterOptimization }, supressRedundantLoadsText,
	  &SUPPRESS_RELOADS, 1, 1, 0, 3, 5, 3, 5 },
	{ { 3, 8, 0, HC_COPY_PROPAGATION, hintCopyPropagation }, copyPropagationText,
	  &PROPAGATE_COPIES, 1, 1, 0, 4, 6, 4, 6 },
	{ { 3, 9, 0, HC_ASSUME_NO_POINTER_ALIASING, hintAssumeNoPointerAliasing }, assumeNoPointerAliasingText,
	  &ASSUME_NO_ALIASES, 1, 1, 0, 5, 7, 5, 7 },
	{ { 3, 10, 0, HC_DEAD_CODE_ELIMINATION, hintDeadCodeElimination }, deadCodeEliminationText,
	  &REMOVE_DEAD_STORES, 1, 1, 0, 6, 8, 6, 8 },
	{ { 3, 11, 0, HC_OPTIMIZE_JUMPS, hintJumpOptimization }, jumpOptimizationText,
	  &OPTIMIZE_JUMPS, 1, 1, 0, 7, 9, 7, 9 },
	{ { 3, 12, 0, HC_INLINE_INTRINSIC_FUNCTIONS, hintInlineIntrinsicFunctions }, inlineIntrinsicFunctionsText,
	  &INLINE_INTRINSICS, 1, 1, 0, 8, 10, 8, 10 },
	{ { 3, 13, 0, HC_STANDARD_STACK_FRAME, hintStandardStackFrame }, standardStackFrameText,
	  &STANDARD_FRAME, 1, 1, 0, 9, 0, 9, 0 }
};
static checkGroup optimizeChecks = { 0, 11, optimizeBoxes, &optimizationsTitle };
static caption commonSubexpressionsTitle = { 38, 7, 0, commonSubexpressionsText };
static choice commonSubexpressionsChoices[] = {
	{ { 38, 8, 0, HC_COMMON_SUBEXPRESSIONS, hintSubexpressionsNone }, noOptimizationText, 2 },
	{ { 38, 9, 0, HC_COMMON_SUBEXPRESSIONS, hintSubexpressionsLocal }, optimizeLocallyText, 1 },
	{ { 38, 10, 0, HC_COMMON_SUBEXPRESSIONS, hintSubexpressionsGlobal }, optimizeGloballyText, 0 }
};
radioGroup subexpressionsGroup = { &commonSubexpressions, 1, 3, commonSubexpressionsChoices, &commonSubexpressionsTitle };
static caption registerVariablesTitle = { 38, 2, 0, registerVariablesText };
static choice registerVariablesChoices[] = {
	{ { 38, 3, 0, HC_REGISTER_VARIABLES, hintRegistersNone }, noneText, 0 },
	{ { 38, 4, 0, HC_REGISTER_VARIABLES, hintRegistersKeyword }, registerKeywordText, 2 },
	{ { 38, 5, 0, HC_REGISTER_VARIABLES, hintRegistersAutomatic }, automaticText, 1 }
};
radioGroup registerVariablesGroup = { &REGISTER_VARIABLES, 1, 3, registerVariablesChoices, &registerVariablesTitle };
static button optimizeDefault = { { 6, 16, 0, HC_DEFAULT_OPTIMIZATIONS, hintPressNoOptimizing }, defaultText, pressedNoOptimizing };
static button optimizeFastestCode = { { 24, 16, 0, HC_FASTEST_CODE, hintPressFastestCode }, fastestCodeText, pressedFastestCode };
static button optimizeSmallestCode = { { 42, 16, 0, HC_SMALLEST_CODE, hintPressSmallestCode }, smallestCodeText, pressedSmallestCode };
static char lineText[] = "\304\304\304\304\304\304\304\304\304\304\304\304\304\304\304\304\304\304\304\304\304\304\304\304\304\304\304\304\304\304\304\304\304\304\304\304\304\304\304\304\304\304\304\304\304\304\304\304\304\304\304\304\304\304\304\304\304\304\304";
static caption lineTitle = { 3, 18, 59, lineText };
button optimizeOk = { { 29, 20, 0, HC_OK, hintOk }, okText, pressedOk };
static button optimizeCancel = { { 41, 20, 0, HC_CANCEL, hintCancel }, cancelText, pressedCancel };
static button optimizeHelp = { { 53, 20, 0, HC_OPTIMIZE_HELP, hintDialogHelp }, helpText, pressHelp };
static control optimizeControls[] = {
	{ CK_CHECKS, &optimizeChecks },
	{ CK_RADIO, &registerVariablesGroup },
	{ CK_RADIO, &subexpressionsGroup },
	{ CK_RADIO, &optimizeForGroup },
	{ CK_BUTTON, &optimizeDefault },
	{ CK_BUTTON, &optimizeFastestCode },
	{ CK_BUTTON, &optimizeSmallestCode },
	{ CK_TEXT, &lineTitle },
	{ CK_BUTTON, &optimizeOk },
	{ CK_BUTTON, &optimizeCancel },
	{ CK_BUTTON, &optimizeHelp }
};
static char optimizeWindowTitle[] = " Optimization Options ";
dialog optimizeDialog = { DIALOG_SHAPE(optimizeWindowTitle, 63, 21),
	&optimizeOk, 11, optimizeControls, doneOptimizations };
