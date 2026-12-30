/* target: ovr119 */
/* opts: -mm -p -Y -O -Z -d -y -zRCODEDLG_TEXT -zA@OVYDATA -zT@OVYDATA -zS */
/* CODEDLG.C: dialogs of Options|Compiler: code generation and C++ */
#include "DIALOG.H"
#include "HELPNUMS.H"
#include "HINTS.H"
#include "OPTIONS.H"
#include "DLGFUNCS.H"
#include "DIALOGS.H"

#ifdef TC101
/* ---- Options|Compiler|Code generation */
static char optionsText[] = "Options                       ";
static char overlaySupportText[] = "~Overlay support          ";
static char wordAlignmentText[] = "~Word alignment           ";
static char duplicateStringsMergedText[] = "Du~plicate strings merged ";
static char unsignedCharactersText[] = "~Unsigned characters      ";
static char standardStackFrameText[] = "Standard stack ~frame     ";
static char testStackOverflowText[] = "Test stack o~verflow      ";
static char modelText[] = "Model         ";
char tinyText[] = "~Tiny     ";
char smallText[] = "~Small    ";
char mediumText[] = "~Medium   ";
char compactText[] = "~Compact  ";
char largeText[] = "~Large    ";
char hugeText[] = "~Huge     ";
static char codeGenDefinesText[] = "~Defines";
static char moreText[] = " Mo~re... ";
static caption optionsTitle = { 3, 2, 0, optionsText };
static checkBox codeGenBoxes[] = {
	{ { 3, 3, 0, HC_OVERLAY_CODE, hintOverlayCode }, overlaySupportText,
	  &OPTION_OVERLAY_CODE, 1, 1, 0, 5, 1, 5, 1 },
	{ { 3, 4, 0, HC_WORD_ALIGNMENT, hintWordAlignment }, wordAlignmentText,
	  &BCC_PACK_FLAG, 1, 1, 0, 0, 2, 0, 2 },
	{ { 3, 5, 0, HC_MERGE_STRINGS, hintMergeStrings }, duplicateStringsMergedText,
	  &OPTION_MERGE_STRINGS, 1, 1, 0, 1, 3, 1, 3 },
	{ { 3, 6, 0, HC_UNSIGNED_CHARACTERS, hintUnsignedCharacters }, unsignedCharactersText,
	  &UNSIGNED_CHAR, 1, 1, 0, 2, 4, 2, 4 },
	{ { 3, 7, 0, HC_STANDARD_STACK_FRAME, hintStandardStackFrame }, standardStackFrameText,
	  &OPTION_STANDARD_FRAME, 1, 1, 0, 3, 5, 3, 5 },
	{ { 3, 8, 0, HC_TEST_STACK_OVERFLOW, hintTestStackOverflow }, testStackOverflowText,
	  &OPTION_STACK_CHECK, 1, 1, 0, 4, 0, 4, 0 }
};
static checkGroup codeGenChecks = { 0, 6, codeGenBoxes, &optionsTitle };
static caption modelTitle = { 35, 2, 0, modelText };
static choice modelChoices[] = {
	{ { 35, 3, 0, HC_MODEL_TINY, hintModelTiny }, tinyText, 0 },
	{ { 35, 4, 0, HC_MODEL_SMALL, hintModelSmall }, smallText, 1 },
	{ { 35, 5, 0, HC_MODEL_MEDIUM, hintModelMedium }, mediumText, 2 },
	{ { 35, 6, 0, HC_MODEL_COMPACT, hintModelCompact }, compactText, 3 },
	{ { 35, 7, 0, HC_MODEL_LARGE, hintModelLarge }, largeText, 4 },
	{ { 35, 8, 0, HC_MODEL_HUGE, hintModelHuge }, hugeText, 5 }
};
static radioGroup modelGroup = { &OPTION_MEMORY_MODEL, 1, 6, modelChoices, &modelTitle };
static caption definesTitle = { 3, 10, 0, codeGenDefinesText };
static inputField definesField = { { 11, 10, 38, HC_DEFINES, hintDefines },
	definesText, 127, 0, 0, 0, &definesTitle };
static button codeGenMore = { { 3, 12, 0, HC_CODE_GEN_MORE, hintCodeGenMore }, moreText, pressedMoreCodeGen };
button codeGenOk = { { 16, 12, 0, HC_OK, hintOk }, okText, pressedOk };
static button codeGenCancel = { { 28, 12, 0, HC_CANCEL, hintCancel }, cancelText, pressedCancel };
static button codeGenHelp = { { 40, 12, 0, HC_CODE_GEN_HELP, hintDialogHelp }, helpText, pressHelp };
static control codeGenControls[] = {
	{ CK_CHECKS, &codeGenChecks },
	{ CK_RADIO, &modelGroup },
	{ CK_INPUT, &definesField },
	{ CK_BUTTON, &codeGenMore },
	{ CK_BUTTON, &codeGenOk },
	{ CK_BUTTON, &codeGenCancel },
	{ CK_BUTTON, &codeGenHelp }
};

static char codeGenWindowTitle[] = " Code Generation ";
dialog codeGenDialog = { DIALOG_SHAPE(codeGenWindowTitle, 50, 13),
	&codeGenOk, 7, codeGenControls };

/* ---- its button More...: Advanced Code Generation */
static char floatingPointText[] = "Floating Point  ";
static char noneText[] = "~None       ";
static char emulationText[] = "~Emulation  ";
static char fpu8087Text[] = "~8087       ";
static char fpu80287Text[] = "8028~7      ";
static char callingConventionText[] = "Calling Convention           ";
static char cText[] = "~C                       ";
static char pascalText[] = "~Pascal                  ";
static char instructionSetText[] = "Instruction Set ";
static char cpu8086Text[] = "8088/808~6  ";
static char cpu80186Text[] = "80~186      ";
static char cpu80286Text[] = "80~286      ";
static char moreCodeOptionsText[] = "Options                      ";
static char generateUnderbarsText[] = "~Generate underbars      ";
static char lineNumbersDebugInfoText[] = "~Line numbers debug info ";
static char debugInfoInOBJsText[] = "~Debug info in OBJs      ";
static char treatEnumsAsIntsText[] = "~Treat enums as ints     ";
static char fastFloatingPointText[] = "~Fast floating point     ";
static char assumeSSNotEqualText[] = "~Assume SS not equal DS  ";
static caption floatingPointTitle = { 3, 2, 0, floatingPointText };
static choice floatingPointChoices[] = {
	{ { 3, 3, 0, HC_FLOATING_POINT, hintFloatNone }, noneText, 0 },
	{ { 3, 4, 0, HC_FLOATING_POINT, hintFloatEmulation }, emulationText, 1 },
	{ { 3, 5, 0, HC_FLOATING_POINT, hintFloat8087 }, fpu8087Text, 2 },
	{ { 3, 6, 0, HC_FLOATING_POINT, hintFloat80287 }, fpu80287Text, 3 }
};
static radioGroup floatingPointGroup = { &OPTION_FLOAT_MODE, 1, 4, floatingPointChoices, &floatingPointTitle };
static caption callingConventionTitle = { 21, 2, 0, callingConventionText };
static choice callingConventionChoices[] = {
	{ { 21, 3, 0, HC_CALLING_CONVENTION, hintCallC }, cText, 0 },
	{ { 21, 4, 0, HC_CALLING_CONVENTION, hintCallPascal }, pascalText, 1 }
};
static radioGroup callingConventionGroup = { &OPTION_CALLING_CONVENTION, 1, 2, callingConventionChoices, &callingConventionTitle };
static caption instructionSetTitle = { 3, 8, 0, instructionSetText };
static choice instructionSetChoices[] = {
	{ { 3, 9, 0, HC_INSTRUCTION_SET, hintCpu8086 }, cpu8086Text, 0 },
	{ { 3, 10, 0, HC_INSTRUCTION_SET, hintCpu80186 }, cpu80186Text, 1 },
	{ { 3, 11, 0, HC_INSTRUCTION_SET, hintCpu80286 }, cpu80286Text, 2 }
};
static radioGroup instructionSetGroup = { &OPTION_TARGET_CPU, 1, 3, instructionSetChoices, &instructionSetTitle };
static caption moreCodeOptionsTitle = { 21, 6, 0, moreCodeOptionsText };
static checkBox moreCodeBoxes[] = {
	{ { 21, 7, 0, HC_GENERATE_UNDERBARS, hintGenerateUnderbars }, generateUnderbarsText,
	  &OPTION_UNDERSCORES, 1, 1, 0, 5, 1, 5, 1 },
	{ { 21, 8, 0, HC_LINE_NUMBERS_DEBUG_INFO, hintLineNumbersDebugInfo }, lineNumbersDebugInfoText,
	  &OPTION_LINE_NUMBERS, 1, 1, 0, 0, 2, 0, 2 },
	{ { 21, 9, 0, HC_DEBUG_INFO_IN_OBJS, hintDebugInfoInOBJs }, debugInfoInOBJsText,
	  &OPTION_SOURCE_DEBUG, 1, 1, 0, 1, 3, 1, 3 },
	{ { 21, 10, 0, HC_TREAT_ENUMS_AS_INTS, hintTreatEnumsAsInts }, treatEnumsAsIntsText,
	  &OPTION_ENUMS_AS_INT, 1, 1, 0, 2, 4, 2, 4 },
	{ { 21, 11, 0, HC_FAST_FLOATING_POINT, hintFastFloatingPoint }, fastFloatingPointText,
	  &OPTION_FAST_FLOAT, 1, 1, 0, 3, 5, 3, 5 },
	{ { 21, 12, 0, HC_SS_NEVER_DS, hintSsNeverDs }, assumeSSNotEqualText,
	  &OPTION_DS_NOT_SS, 1, 1, 0, 4, 0, 4, 0 }
};
static checkGroup moreCodeChecks = { 0, 6, moreCodeBoxes, &moreCodeOptionsTitle };
static button moreCodeOk = { { 17, 14, 0, HC_OK, hintOk }, okText, pressedOk };
static button moreCodeCancel = { { 29, 14, 0, HC_CANCEL, hintCancel }, cancelText, pressedCancel };
static button moreCodeHelp = { { 41, 14, 0, HC_MORE_CODE_HELP, hintDialogHelp }, helpText, pressHelp };
static control moreCodeControls[] = {
	{ CK_RADIO, &floatingPointGroup },
	{ CK_RADIO, &callingConventionGroup },
	{ CK_RADIO, &instructionSetGroup },
	{ CK_CHECKS, &moreCodeChecks },
	{ CK_BUTTON, &moreCodeOk },
	{ CK_BUTTON, &moreCodeCancel },
	{ CK_BUTTON, &moreCodeHelp }
};

static char moreCodeWindowTitle[] = " Advanced Code Generation ";
dialog moreCodeDialog = { DIALOG_SHAPE(moreCodeWindowTitle, 51, 15),
	&moreCodeOk, 7, moreCodeControls };

/* ---- the same dialog in the short menus */
static caption shortModelTitle = { 3, 2, 0, modelText };
static choice shortModelChoices[] = {
	{ { 3, 3, 0, HC_MODEL_TINY, hintModelTiny }, tinyText, 0 },
	{ { 3, 4, 0, HC_MODEL_SMALL, hintModelSmall }, smallText, 1 },
	{ { 3, 5, 0, HC_MODEL_MEDIUM, hintModelMedium }, mediumText, 2 },
	{ { 3, 6, 0, HC_MODEL_COMPACT, hintModelCompact }, compactText, 3 },
	{ { 3, 7, 0, HC_MODEL_LARGE, hintModelLarge }, largeText, 4 },
	{ { 3, 8, 0, HC_MODEL_HUGE, hintModelHuge }, hugeText, 5 }
};
static radioGroup shortModelGroup = { &OPTION_MEMORY_MODEL, 1, 6, shortModelChoices, &shortModelTitle };
static caption shortFloatingPointTitle = { 20, 3, 0, floatingPointText };
static choice shortFloatingPointChoices[] = {
	{ { 20, 4, 0, HC_FLOATING_POINT, hintFloatNone }, noneText, 0 },
	{ { 20, 5, 0, HC_FLOATING_POINT, hintFloatEmulation }, emulationText, 1 },
	{ { 20, 6, 0, HC_FLOATING_POINT, hintFloat8087 }, fpu8087Text, 2 }
};
static radioGroup shortFloatingPointGroup = { &OPTION_FLOAT_MODE, 1, 3, shortFloatingPointChoices, &shortFloatingPointTitle };
static checkBox shortCodeGenBoxes[] = {
	{ { 3, 10, 0, HC_TEST_STACK_OVERFLOW, hintTestStackOverflow }, testStackOverflowText,
	  &OPTION_STACK_CHECK, 1, 1, 0, 0, 0, 0, 0 }
};
static button shortCodeGenOk = { { 3, 12, 0, HC_OK, hintOk }, okText, pressedOk };
static button shortCodeGenCancel = { { 15, 12, 0, HC_CANCEL, hintCancel }, cancelText, pressedCancel };
static button shortCodeGenHelp = { { 26, 12, 0, HC_SHORT_CODE_GEN_HELP, hintDialogHelp }, helpText, pressHelp };
static control shortCodeGenControls[] = {
	{ CK_RADIO, &shortModelGroup },
	{ CK_RADIO, &shortFloatingPointGroup },
	{ CK_CHECK, shortCodeGenBoxes },
	{ CK_BUTTON, &shortCodeGenOk },
	{ CK_BUTTON, &shortCodeGenCancel },
	{ CK_BUTTON, &shortCodeGenHelp }
};
dialog shortCodeGenDialog = { DIALOG_SHAPE(codeGenWindowTitle, 36, 13),
	&shortCodeGenOk, 6, shortCodeGenControls };

/* ---- Options|Compiler|C++ options */
static char cppVirtualTablesText[] = "C++ Virtual Tables                ";
static char smartText[] = "~Smart                        ";
static char localText[] = "~Local                        ";
static char externalText[] = "~External                     ";
static char publicText[] = "~Public                       ";
static char useCppCompilerText[] = "Use C++ Compiler                  ";
static char cppExtensionOnlyText[] = "CPP e~xtension only           ";
static char cppAlwaysText[] = "~C++ always                   ";
static char outLineInlineFunctionsText[] = "~Out-of-line inline functions ";
static caption cppVirtualTablesTitle = { 3, 2, 0, cppVirtualTablesText };
static choice cppVirtualTablesChoices[] = {
	{ { 3, 3, 0, HC_CPP_VIRTUAL_TABLES, hintVtablesSmart }, smartText, 3 },
	{ { 3, 4, 0, HC_CPP_VIRTUAL_TABLES, hintVtablesLocal }, localText, 0 },
	{ { 3, 5, 0, HC_CPP_VIRTUAL_TABLES, hintVtablesExternal }, externalText, 1 },
	{ { 3, 6, 0, HC_CPP_VIRTUAL_TABLES, hintVtablesPublic }, publicText, 2 }
};
static radioGroup cppVirtualTablesGroup = { &VTABLE_MODE, 1, 4, cppVirtualTablesChoices, &cppVirtualTablesTitle };
static caption useCppCompilerTitle = { 3, 8, 0, useCppCompilerText };
static choice useCppCompilerChoices[] = {
	{ { 3, 9, 0, HC_USE_CPP_COMPILER, hintCppByExtension }, cppExtensionOnlyText, 0 },
	{ { 3, 10, 0, HC_USE_CPP_COMPILER, hintCppAlways }, cppAlwaysText, 1 }
};
static radioGroup useCppCompilerGroup = { &alwaysCpp, 2, 2, useCppCompilerChoices, &useCppCompilerTitle };
static checkBox cppBoxes[] = {
	{ { 3, 12, 0, HC_OUT_LINE_INLINE_FUNCTIONS, hintOutLineInlineFunctions }, outLineInlineFunctionsText,
	  &OPTION_EXPAND_INLINES, 1, 0, 1, 0, 0, 0, 0 }
};
static button cppOk = { { 4, 14, 0, HC_OK, hintOk }, okText, pressedOk };
static button cppCancel = { { 16, 14, 0, HC_CANCEL, hintCancel }, cancelText, pressedCancel };
static button cppHelp = { { 28, 14, 0, HC_CPP_HELP, hintDialogHelp }, helpText, pressHelp };
static control cppControls[] = {
	{ CK_RADIO, &cppVirtualTablesGroup },
	{ CK_RADIO, &useCppCompilerGroup },
	{ CK_CHECK, cppBoxes },
	{ CK_BUTTON, &cppOk },
	{ CK_BUTTON, &cppCancel },
	{ CK_BUTTON, &cppHelp }
};

static char cppWindowTitle[] = " C++ Options ";
dialog cppDialog = { DIALOG_SHAPE(cppWindowTitle, 38, 15),
	&cppOk, 6, cppControls };

#else		/* TC101 */

/* ---- Options|Compiler|Code generation */
static char modelText[] = "Model         ";
char tinyText[] = "~Tiny     ";
char smallText[] = "~Small    ";
char mediumText[] = "~Medium   ";
char compactText[] = "~Compact  ";
char largeText[] = "~Large    ";
char hugeText[] = "~Huge     ";
static char optionsText[] = "Options                       ";
static char treatEnumsAsIntsText[] = "Treat ~enums as ints      ";
static char wordAlignmentText[] = "~Word alignment           ";
static char duplicateStringsMergedText[] = "Du~plicate strings merged ";
static char unsignedCharactersText[] = "~Unsigned characters      ";
static char preCompiledHeadersText[] = "Pre-c~ompiled headers     ";
static char assumeSsEqualsDsText[] = "Assume SS equals DS           ";
char defaultForMemoryModelText[] = "De~fault for memory model ";
char neverText[] = "~Never                    ";
char alwaysText[] = "~Always                   ";
static char codeGenDefinesText[] = "~Defines";
static char moreText[] = " Mo~re... ";
static caption modelTitle = { 3, 2, 0, modelText };
static choice modelChoices[] = {
	{ { 3, 3, 0, HC_MODEL_TINY, hintModelTiny }, tinyText, 0 },
	{ { 3, 4, 0, HC_MODEL_SMALL, hintModelSmall }, smallText, 1 },
	{ { 3, 5, 0, HC_MODEL_MEDIUM, hintModelMedium }, mediumText, 2 },
	{ { 3, 6, 0, HC_MODEL_COMPACT, hintModelCompact }, compactText, 3 },
	{ { 3, 7, 0, HC_MODEL_LARGE, hintModelLarge }, largeText, 4 },
	{ { 3, 8, 0, HC_MODEL_HUGE, hintModelHuge }, hugeText, 5 }
};
static radioGroup modelGroup = { &OPTION_MEMORY_MODEL, 1, 6, modelChoices, &modelTitle };
static caption optionsTitle = { 19, 2, 0, optionsText };
static checkBox codeGenBoxes[] = {
	{ { 19, 3, 0, HC_TREAT_ENUMS_AS_INTS, hintTreatEnumsAsInts }, treatEnumsAsIntsText,
	  &OPTION_ENUMS_AS_INT, 1, 1, 0, 4, 1, 4, 1 },
	{ { 19, 4, 0, HC_WORD_ALIGNMENT, hintWordAlignment }, wordAlignmentText,
	  &BCC_PACK_FLAG, 1, 1, 0, 0, 2, 0, 2 },
	{ { 19, 5, 0, HC_MERGE_STRINGS, hintMergeStrings }, duplicateStringsMergedText,
	  &OPTION_MERGE_STRINGS, 1, 1, 0, 1, 3, 1, 3 },
	{ { 19, 6, 0, HC_UNSIGNED_CHARACTERS, hintUnsignedCharacters }, unsignedCharactersText,
	  &UNSIGNED_CHAR, 1, 1, 0, 2, 4, 2, 4 },
	{ { 19, 7, 0, HC_PRE_COMPILED_HEADERS, hintPreCompiledHeaders }, preCompiledHeadersText,
	  &PCH_OPTION_MODE, 1, 2, 0, 3, 0, 3, 0 }
};
static checkGroup codeGenChecks = { 0, 5, codeGenBoxes, &optionsTitle };
static caption assumeSsEqualsDsTitle = { 3, 10, 0, assumeSsEqualsDsText };
static choice assumeSsEqualsDsChoices[] = {
	{ { 3, 11, 0, HC_SS_BY_MODEL, hintSsByModel }, defaultForMemoryModelText, SS_BY_MODEL },
	{ { 3, 12, 0, HC_SS_NEVER_DS, hintSsNeverDs }, neverText, SS_NEVER_DS },
	{ { 3, 13, 0, HC_SS_ALWAYS_DS, hintSsAlwaysDs }, alwaysText, SS_ALWAYS_DS }
};
static radioGroup assumeSsEqualsDsGroup = { &assumeSsIsDs, 2, 3, assumeSsEqualsDsChoices, &assumeSsEqualsDsTitle };
static caption definesTitle = { 3, 15, 0, codeGenDefinesText };
static inputField definesField = { { 11, 15, 38, HC_DEFINES, hintDefines },
	definesText, 127, 0, 0, 0, &definesTitle };
static button codeGenMore = { { 3, 17, 0, HC_CODE_GEN_MORE, hintCodeGenMore }, moreText, pressedMoreCodeGen };
button codeGenOk = { { 16, 17, 0, HC_OK, hintOk }, okText, pressedOk };
static button codeGenCancel = { { 28, 17, 0, HC_CANCEL, hintCancel }, cancelText, pressedCancel };
static button codeGenHelp = { { 40, 17, 0, HC_CODE_GEN_HELP, hintDialogHelp }, helpText, pressHelp };
static control codeGenControls[] = {
	{ CK_RADIO, &modelGroup },
	{ CK_CHECKS, &codeGenChecks },
	{ CK_RADIO, &assumeSsEqualsDsGroup },
	{ CK_INPUT, &definesField },
	{ CK_BUTTON, &codeGenMore },
	{ CK_BUTTON, &codeGenOk },
	{ CK_BUTTON, &codeGenCancel },
	{ CK_BUTTON, &codeGenHelp }
};

static char codeGenWindowTitle[] = " Code Generation ";
dialog codeGenDialog = { DIALOG_SHAPE(codeGenWindowTitle, 50, 18),
	&codeGenOk, 8, codeGenControls };

/* ---- its button More...: Advanced Code Generation */
static char floatingPointText[] = "Floating Point  ";
static char noneText[] = "~None       ";
static char emulationText[] = "~Emulation  ";
static char fpu8087Text[] = "~8087       ";
static char fpu80287Text[] = "8028~7      ";
static char instructionSetText[] = "Instruction Set ";
static char cpu8086Text[] = "8088/808~6  ";
static char cpu80186Text[] = "80~186      ";
static char cpu80286Text[] = "80~286      ";
static char moreCodeOptionsText[] = "Options                      ";
static char generateUnderbarsText[] = "~Generate underbars      ";
static char lineNumbersDebugInfoText[] = "~Line numbers debug info ";
static char debugInfoInOBJsText[] = "~Debug info in OBJs      ";
static char fastFloatingPointText[] = "~Fast floating point     ";
static char fastHugePointersText[] = "Fast huge po~inters      ";
static char generateCOMDEFsText[] = "Generate CO~MDEFs        ";
static char automaticFarDataText[] = "~Automatic far data      ";
static char farDataThresholdText[] = "Far Data ~Threshold ";
static caption floatingPointTitle = { 3, 2, 0, floatingPointText };
static choice floatingPointChoices[] = {
	{ { 3, 3, 0, HC_FLOATING_POINT, hintFloatNone }, noneText, 0 },
	{ { 3, 4, 0, HC_FLOATING_POINT, hintFloatEmulation }, emulationText, 1 },
	{ { 3, 5, 0, HC_FLOATING_POINT, hintFloat8087 }, fpu8087Text, 2 },
	{ { 3, 6, 0, HC_FLOATING_POINT, hintFloat80287 }, fpu80287Text, 3 }
};
static radioGroup floatingPointGroup = { &OPTION_FLOAT_MODE, 1, 4, floatingPointChoices, &floatingPointTitle };
static caption instructionSetTitle = { 3, 8, 0, instructionSetText };
static choice instructionSetChoices[] = {
	{ { 3, 9, 0, HC_INSTRUCTION_SET, hintCpu8086 }, cpu8086Text, 0 },
	{ { 3, 10, 0, HC_INSTRUCTION_SET, hintCpu80186 }, cpu80186Text, 1 },
	{ { 3, 11, 0, HC_INSTRUCTION_SET, hintCpu80286 }, cpu80286Text, 2 }
};
static radioGroup instructionSetGroup = { &OPTION_TARGET_CPU, 1, 3, instructionSetChoices, &instructionSetTitle };
static caption moreCodeOptionsTitle = { 21, 2, 0, moreCodeOptionsText };
static checkBox moreCodeBoxes[] = {
	{ { 21, 3, 0, HC_GENERATE_UNDERBARS, hintGenerateUnderbars }, generateUnderbarsText,
	  &OPTION_UNDERSCORES, 1, 1, 0, 6, 1, 6, 1 },
	{ { 21, 4, 0, HC_LINE_NUMBERS_DEBUG_INFO, hintLineNumbersDebugInfo }, lineNumbersDebugInfoText,
	  &OPTION_LINE_NUMBERS, 1, 1, 0, 0, 2, 0, 2 },
	{ { 21, 5, 0, HC_DEBUG_INFO_IN_OBJS, hintDebugInfoInOBJs }, debugInfoInOBJsText,
	  &OPTION_SOURCE_DEBUG, 1, 1, 0, 1, 3, 1, 3 },
	{ { 21, 6, 0, HC_FAST_FLOATING_POINT, hintFastFloatingPoint }, fastFloatingPointText,
	  &OPTION_FAST_FLOAT, 1, 1, 0, 2, 4, 2, 4 },
	{ { 21, 7, 0, HC_FAST_HUGE_POINTERS, hintFastHugePointers }, fastHugePointersText,
	  &HUGE_PTR_AHSHIFT_MODE, 1, 1, 0, 3, 5, 3, 5 },
	{ { 21, 8, 0, HC_GENERATE_COMDEFS, hintGenerateCOMDEFs }, generateCOMDEFsText,
	  &OPTION_COMDEFS, 1, 1, 0, 4, 6, 4, 6 },
	{ { 21, 9, 0, HC_AUTOMATIC_FAR_DATA, hintAutomaticFarData }, automaticFarDataText,
	  &OPTION_AUTO_FAR_DATA, 1, 1, 0, 5, 0, 5, 0 }
};
static checkGroup moreCodeChecks = { 0, 7, moreCodeBoxes, &moreCodeOptionsTitle };
static caption farDataThresholdTitle = { 21, 11, 0, farDataThresholdText };
static inputField farDataThresholdField = { { 41, 11, 9, HC_FAR_DATA_THRESHOLD, hintFarDataThreshold },
	farThresholdText, 6, 0, checkFarThresholdText, 0, &farDataThresholdTitle };
static button moreCodeOk = { { 17, 13, 0, HC_OK, hintOk }, okText, pressedOk };
static button moreCodeCancel = { { 29, 13, 0, HC_CANCEL, hintCancel }, cancelText, pressedCancel };
static button moreCodeHelp = { { 41, 13, 0, HC_MORE_CODE_HELP, hintDialogHelp }, helpText, pressHelp };
static control moreCodeControls[] = {
	{ CK_RADIO, &floatingPointGroup },
	{ CK_CHECKS, &moreCodeChecks },
	{ CK_RADIO, &instructionSetGroup },
	{ CK_INPUT, &farDataThresholdField },
	{ CK_BUTTON, &moreCodeOk },
	{ CK_BUTTON, &moreCodeCancel },
	{ CK_BUTTON, &moreCodeHelp }
};

static char moreCodeWindowTitle[] = " Advanced Code Generation ";
dialog moreCodeDialog = { DIALOG_SHAPE(moreCodeWindowTitle, 51, 14),
	&moreCodeOk, 7, moreCodeControls };

/* ---- Options|Compiler|C++ options */
static char cppVirtualTablesText[] = "C++ Virtual Tables";
static char smartText[] = "~Smart        ";
static char localText[] = "~Local        ";
static char externalText[] = "~External     ";
static char publicText[] = "~Public       ";
static char useCppCompilerText[] = "Use C++ Compiler        ";
static char cppExtensionOnlyText[] = "CPP e~xtension only ";
static char cppAlwaysText[] = "~C++ always         ";
static char cppOptionsText[] = "Options                                     ";
static char outLineInlineFunctionsText[] = "~Out-of-line inline functions           ";
static char farVirtualTablesText[] = "~Far virtual tables                     ";
static caption cppVirtualTablesTitle = { 3, 2, 0, cppVirtualTablesText };
static choice cppVirtualTablesChoices[] = {
	{ { 3, 3, 0, HC_CPP_VIRTUAL_TABLES, hintVtablesSmart }, smartText, 3 },
	{ { 3, 4, 0, HC_CPP_VIRTUAL_TABLES, hintVtablesLocal }, localText, 0 },
	{ { 3, 5, 0, HC_CPP_VIRTUAL_TABLES, hintVtablesExternal }, externalText, 1 },
	{ { 3, 6, 0, HC_CPP_VIRTUAL_TABLES, hintVtablesPublic }, publicText, 2 }
};
static radioGroup cppVirtualTablesGroup = { &VTABLE_MODE, 1, 4, cppVirtualTablesChoices, &cppVirtualTablesTitle };
static caption useCppCompilerTitle = { 23, 2, 0, useCppCompilerText };
static choice useCppCompilerChoices[] = {
	{ { 23, 3, 0, HC_USE_CPP_COMPILER, hintCppByExtension }, cppExtensionOnlyText, 0 },
	{ { 23, 4, 0, HC_USE_CPP_COMPILER, hintCppAlways }, cppAlwaysText, 1 }
};
static radioGroup useCppCompilerGroup = { &alwaysCpp, 2, 2, useCppCompilerChoices, &useCppCompilerTitle };
static caption cppOptionsTitle = { 3, 8, 0, cppOptionsText };
static checkBox cppBoxes[] = {
	{ { 3, 9, 0, HC_OUT_LINE_INLINE_FUNCTIONS, hintOutLineInlineFunctions }, outLineInlineFunctionsText,
	  &OPTION_EXPAND_INLINES, 1, 0, 1, 1, 1, 1, 1 },
	{ { 3, 10, 0, HC_FAR_VIRTUAL_TABLES, hintFarVirtualTables }, farVirtualTablesText,
	  &OPTION_FLAG, 1, 1, 0, 0, 0, 0, 0 }
};
static checkGroup cppChecks = { 0, 2, cppBoxes, &cppOptionsTitle };
static button cppOk = { { 14, 12, 0, HC_OK, hintOk }, okText, pressedOk };
static button cppCancel = { { 26, 12, 0, HC_CANCEL, hintCancel }, cancelText, pressedCancel };
static button cppHelp = { { 38, 12, 0, HC_CPP_HELP, hintDialogHelp }, helpText, pressHelp };
static control cppControls[] = {
	{ CK_RADIO, &cppVirtualTablesGroup },
	{ CK_RADIO, &useCppCompilerGroup },
	{ CK_CHECKS, &cppChecks },
	{ CK_BUTTON, &cppOk },
	{ CK_BUTTON, &cppCancel },
	{ CK_BUTTON, &cppHelp }
};

static char cppWindowTitle[] = " C++ Options ";
dialog cppDialog = { DIALOG_SHAPE(cppWindowTitle, 48, 13),
	&cppOk, 6, cppControls };

#endif
