/* in 3.0: 77 at 0000 */
/* opts in 3.0: -mm -zRCODEDLG_TEXT -zA@OVYDATA -zT@OVYDATA -zS */
/* CODEDLG.C: dialogs of Options|Compiler: code generation and C++ */
#include "NAMES30.H"
#include "DIALOG.H"
#include "HELPNUMS.H"
#include "HINTS.H"
#include "DIALOGS.H"
#include "DLGFUNCS.H"
#include "OPTIONS.H"

/* ---- Options|Compiler|Code generation */
static char codeGenModelText[] = "Model         ";
char tinyText[] = "~Tiny     ";
char smallText[] = "~Small    ";
char mediumText[] = "~Medium   ";
char compactText[] = "~Compact  ";
char largeText[] = "~Large    ";
char hugeText[] = "~Huge     ";
static char optionsText[] = "Options                        ";
static char treatEnumsAsIntsText[] = "Treat ~enums as ints       ";
static char wordAlignmentText[] = "~Word alignment            ";
static char duplicateStringsMergedText[] = "Du~plicate strings merged  ";
static char unsignedCharactersText[] = "~Unsigned characters       ";
static char preCompiledHeadersText[] = "Pre-c~ompiled headers      ";
static char generateAssemblerSourceText[] = "~Generate assembler source ";
static char compileViaAssemblerText[] = "Compile ~via assembler     ";
static char assumeSSEqualsDSText[] = "Assume SS Equals DS           ";
char defaultForMemoryModelText[] = "De~fault for memory model ";
char neverText[] = "~Never                    ";
char alwaysText[] = "Alwa~ys                   ";
static char codeGenDefinesText[] = "~Defines";
static caption modelTitle = { 3, 2, 0, codeGenModelText };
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
	  &ENUMS_ARE_INT, 1, 1, 0, 6, 1, 6, 1 },
	{ { 19, 4, 0, HC_WORD_ALIGNMENT, hintWordAlignment }, wordAlignmentText,
	  &OPTION_ALIGN, 1, 1, 0, 0, 2, 0, 2 },
	{ { 19, 5, 0, HC_MERGE_STRINGS, hintMergeStrings }, duplicateStringsMergedText,
	  &MERGE_STRINGS, 1, 1, 0, 1, 3, 1, 3 },
	{ { 19, 6, 0, HC_UNSIGNED_CHARACTERS, hintUnsignedCharacters }, unsignedCharactersText,
	  &UNSIGNED_CHAR, 1, 1, 0, 2, 4, 2, 4 },
	{ { 19, 7, 0, HC_PRE_COMPILED_HEADERS, hintPreCompiledHeaders }, preCompiledHeadersText,
	  &HEADER_MODE, 1, 2, 0, 3, 5, 3, 5 },
	{ { 19, 8, 0, HC_GENERATE_ASSEMBLER_SOURCE, hintGenerateAssemblerSource }, generateAssemblerSourceText,
	  &ASSEMBLY_OUTPUT, 1, 1, 0, 4, 6, 4, 6 },
	{ { 19, 9, 0, HC_COMPILE_VIA_ASSEMBLER, hintCompileViaAssembler }, compileViaAssemblerText,
	  &COMPILE_VIA_ASSEMBLY, 1, 1, 0, 5, 0, 5, 0 }
};
static checkGroup codeGenChecks = { 0, 7, codeGenBoxes, &optionsTitle };
static caption assumeSSEqualsDSTitle = { 3, 11, 0, assumeSSEqualsDSText };
static choice assumeSSEqualsDSChoices[] = {
	{ { 3, 12, 0, HC_SS_BY_MODEL, hintSsByModel }, defaultForMemoryModelText, 0 },
	{ { 3, 13, 0, HC_SS_BY_MODEL, hintSsNeverDs }, neverText, 1 },
	{ { 3, 14, 0, HC_SS_BY_MODEL, hintSsAlwaysDs }, alwaysText, 0x100 }
};
static radioGroup assumeSSEqualsDSGroup = { &assumeSsIsDs, 2, 3, assumeSSEqualsDSChoices, &assumeSSEqualsDSTitle };
static caption definesTitle = { 3, 16, 0, codeGenDefinesText };
static inputField definesField = { { 11, 16, 39, HC_DEFINES, hintDefines },
	definesText, 127, 0, 0, 0, &definesTitle };
button codeGenOk = { { 17, 18, 0, HC_OK, hintOk }, okText, pressedOk };
static button codeGenCancel = { { 29, 18, 0, HC_CANCEL, hintCancel }, cancelText, pressedCancel };
static button codeGenHelp = { { 41, 18, 0, HC_CODE_GEN_HELP, hintDialogHelp }, helpText, pressHelp };
static control codeGenControls[] = {
	{ CK_RADIO, &modelGroup },
	{ CK_CHECKS, &codeGenChecks },
	{ CK_RADIO, &assumeSSEqualsDSGroup },
	{ CK_INPUT, &definesField },
	{ CK_BUTTON, &codeGenOk },
	{ CK_BUTTON, &codeGenCancel },
	{ CK_BUTTON, &codeGenHelp }
};
static char codeGenWindowTitle[] = " Code Generation ";
dialog codeGenDialog = { DIALOG_SHAPE(codeGenWindowTitle, 51, 19),
	&codeGenOk, 7, codeGenControls, closeOptionsDialog };

/* ---- Options|Compiler|Advanced Code Generation */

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
static char browserInfoInOBJsText[] = "~Browser info in OBJs    ";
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
static radioGroup instructionSetGroup = { &TARGET_CPU, 1, 3, instructionSetChoices, &instructionSetTitle };
static caption moreCodeOptionsTitle = { 21, 2, 0, moreCodeOptionsText };
static checkBox moreCodeBoxes[] = {
	{ { 21, 3, 0, HC_GENERATE_UNDERBARS, hintGenerateUnderbars }, generateUnderbarsText,
	  &OPTION_UNDERSCORES, 1, 1, 0, 7, 1, 7, 1 },
	{ { 21, 4, 0, HC_LINE_NUMBERS_DEBUG_INFO, hintLineNumbersDebugInfo }, lineNumbersDebugInfoText,
	  &OPTION_LINE_NUMBERS, 1, 1, 0, 0, 2, 0, 2 },
	{ { 21, 5, 0, HC_DEBUG_INFO_IN_OBJS, hintDebugInfoInOBJs }, debugInfoInOBJsText,
	  &OPTION_DEBUG, 1, 1, 0, 1, 3, 1, 3 },
	{ { 21, 6, 0, HC_BROWSER_INFO_IN_OBJS, hintBrowserInfo }, browserInfoInOBJsText,
	  &BROWSER_INFO, 1, 1, 0, 2, 4, 2, 4 },
	{ { 21, 7, 0, HC_FAST_FLOATING_POINT, hintFastFloatingPoint }, fastFloatingPointText,
	  &FAST_FLOAT, 1, 1, 0, 3, 5, 3, 5 },
	{ { 21, 8, 0, HC_FAST_HUGE_POINTERS, hintFastHugePointers }, fastHugePointersText,
	  &HUGE_POINTER_CALLS, 1, 1, 0, 4, 6, 4, 6 },
	{ { 21, 9, 0, HC_GENERATE_COMDEFS, hintGenerateCOMDEFs }, generateCOMDEFsText,
	  &COMDEF_VARIABLES, 1, 1, 0, 5, 7, 5, 7 },
	{ { 21, 10, 0, HC_AUTOMATIC_FAR_DATA, hintAutomaticFarData }, automaticFarDataText,
	  &AUTO_FAR_DATA, 1, 1, 0, 6, 0, 6, 0 }
};
static checkGroup moreCodeChecks = { 0, 8, moreCodeBoxes, &moreCodeOptionsTitle };
static caption farDataThresholdTitle = { 21, 12, 0, farDataThresholdText };
static inputField farDataThresholdField = { { 41, 12, 9, HC_FAR_DATA_THRESHOLD, hintFarDataThreshold },
	farThresholdText, 6, 0, checkFarThresholdText, 0, &farDataThresholdTitle };
static button moreCodeOk = { { 17, 14, 0, HC_OK, hintOk }, okText, pressedOk };
static button moreCodeCancel = { { 29, 14, 0, HC_CANCEL, hintCancel }, cancelText, pressedCancel };
static button moreCodeHelp = { { 41, 14, 0, HC_MORE_CODE_HELP, hintDialogHelp }, helpText, pressHelp };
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
dialog moreCodeDialog = { DIALOG_SHAPE(moreCodeWindowTitle, 51, 15),
	&moreCodeOk, 7, moreCodeControls, closeOptionsDialog };

/* ---- Options|Compiler|C++ options */

static char cVirtualTablesText[] = "C++ Virtual Tables  ";
static char smartText[] = "~Smart          ";
static char localText[] = "~Local          ";
static char externalText[] = "~External       ";
static char publicText[] = "~Public         ";
static char templateGenerationText[] = "Template Generation ";
static char cppSmartText[] = "S~mart          ";
static char cppExternalText[] = "Ex~ternal       ";
static char globalText[] = "~Global         ";
static char useCCompilerText[] = "Use C++ Compiler    ";
static char cppExtensionText[] = "CPP e~xtension  ";
static char cAlwaysText[] = "~C++ always     ";
static char cppOptionsText[] = "Options                                  ";
static char outOfLineInlineFunctionsText[] = "~Out-of-line inline functions        ";
static char farVirtualTablesText[] = "~Far virtual tables                  ";
static caption cVirtualTablesTitle = { 25, 2, 0, cVirtualTablesText };
static choice cVirtualTablesChoices[] = {
	{ { 25, 3, 0, HC_CPP_VIRTUAL_TABLES, hintVtablesSmart }, smartText, 3 },
	{ { 25, 4, 0, HC_CPP_VIRTUAL_TABLES, hintVtablesLocal }, localText, 0 },
	{ { 25, 5, 0, HC_CPP_VIRTUAL_TABLES, hintVtablesExternal }, externalText, 1 },
	{ { 25, 6, 0, HC_CPP_VIRTUAL_TABLES, hintVtablesPublic }, publicText, 2 }
};
static radioGroup cVirtualTablesGroup = { &VTABLE_MODE, 1, 4, cVirtualTablesChoices, &cVirtualTablesTitle };
static caption templateGenerationTitle = { 3, 6, 0, templateGenerationText };
static choice templateGenerationChoices[] = {
	{ { 3, 7, 0, HC_TEMPLATES, hintTemplatesSmart }, cppSmartText, 0 },
	{ { 3, 8, 0, HC_TEMPLATES, hintTemplatesGlobal }, globalText, 1 },
	{ { 3, 9, 0, HC_TEMPLATES, hintTemplatesExternal }, cppExternalText, 2 }
};
static radioGroup templateGenerationGroup = { &TEMPLATE_MODE, 1, 3, templateGenerationChoices, &templateGenerationTitle };
static caption useCCompilerTitle = { 3, 2, 0, useCCompilerText };
static choice useCCompilerChoices[] = {
	{ { 3, 3, 0, HC_USE_CPP_COMPILER, hintCppByExtension }, cppExtensionText, 0 },
	{ { 3, 4, 0, HC_USE_CPP_COMPILER, hintCppAlways }, cAlwaysText, 1 }
};
static radioGroup useCCompilerGroup = { &alwaysCpp, 2, 2, useCCompilerChoices, &useCCompilerTitle };
static caption cppOptionsTitle = { 3, 11, 0, cppOptionsText };
static checkBox cppBoxes[] = {
	{ { 3, 12, 0, HC_OUT_LINE_INLINE_FUNCTIONS, hintOutLineInlineFunctions }, outOfLineInlineFunctionsText,
	  &EXPAND_INLINES, 1, 0, 1, 1, 1, 1, 1 },
	{ { 3, 13, 0, HC_FAR_VIRTUAL_TABLES, hintFarVirtualTables }, farVirtualTablesText,
	  &FAR_VTABLES, 1, 1, 0, 0, 0, 0, 0 }
};
static checkGroup cppChecks = { 0, 2, cppBoxes, &cppOptionsTitle };
static button cppOk = { { 12, 15, 0, HC_OK, hintOk }, okText, pressedOk };
static button cppCancel = { { 24, 15, 0, HC_CANCEL, hintCancel }, cancelText, pressedCancel };
static button cppHelp = { { 36, 15, 0, HC_CPP_HELP, hintDialogHelp }, helpText, pressHelp };
static control cppControls[] = {
	{ CK_RADIO, &useCCompilerGroup },
	{ CK_RADIO, &cVirtualTablesGroup },
	{ CK_RADIO, &templateGenerationGroup },
	{ CK_CHECKS, &cppChecks },
	{ CK_BUTTON, &cppOk },
	{ CK_BUTTON, &cppCancel },
	{ CK_BUTTON, &cppHelp }
};
static char cppWindowTitle[] = " C++ Options ";
dialog cppDialog = { DIALOG_SHAPE(cppWindowTitle, 46, 16),
	&cppOk, 7, cppControls, closeOptionsDialog };

/* ---- Options|Compiler|Advanced C++ options */

static char cMemberPointersText[] = "C++ Member Pointers                      ";
static char supportAllCasesText[] = "Support ~all cases                   ";
static char supportMultipleInheritanceText[] = "Support ~multiple inheritance        ";
static char supportSingleInheritanceText[] = "Support ~single inheritance          ";
static char smallestForClassText[] = "Smallest for ~class                  ";
static char virtualBasePointersText[] = "Virtual Base Pointers                    ";
static char alwaysNearText[] = "Always ~near                         ";
static char sameSizeAsThisPointerText[] = "Same size as '~this' pointer         ";
static char advancedCppOptionsText[] = "Options                                  ";
static char deepVirtualBasesText[] = "'deep' ~virtual bases                ";
static char truePascalMemberFunctionsText[] = "True '~pascal' member functions      ";
static char honorPrecisionOfMemberPointersText[] = "~Honor precision of member pointers  ";
static char disableConstructorDisplacementsText[] = "Disable c~onstructor displacements   ";
static char passClassValuesViaReferenceText[] = "Pass class values via ~reference     ";
static char vtablePointerFollowsDataMembersText[] = "Vta~ble pointer follows data members ";
static caption cMemberPointersTitle = { 3, 2, 0, cMemberPointersText };
static choice cMemberPointersChoices[] = {
	{ { 3, 3, 0, HC_MEMBER_POINTERS, hintMembersAllCases }, supportAllCasesText, 3 },
	{ { 3, 4, 0, HC_MEMBER_POINTERS, hintMembersMultiple }, supportMultipleInheritanceText, 2 },
	{ { 3, 5, 0, HC_MEMBER_POINTERS, hintMembersSingle }, supportSingleInheritanceText, 1 },
	{ { 3, 6, 0, HC_MEMBER_POINTERS, hintMembersSmallest }, smallestForClassText, 0 }
};
static radioGroup cMemberPointersGroup = { &MEMBER_POINTERS, 1, 4, cMemberPointersChoices, &cMemberPointersTitle };
static caption virtualBasePointersTitle = { 3, 8, 0, virtualBasePointersText };
static choice virtualBasePointersChoices[] = {
	{ { 3, 9, 0, HC_VIRTUAL_BASE_POINTERS, hintVirtualBaseNear }, alwaysNearText, 0 },
	{ { 3, 10, 0, HC_VIRTUAL_BASE_POINTERS, hintVirtualBaseAsThis }, sameSizeAsThisPointerText, 1 }
};
static radioGroup virtualBasePointersGroup = { &THIS_SIZED_BASES, 1, 2, virtualBasePointersChoices, &virtualBasePointersTitle };
static caption advancedCppOptionsTitle = { 3, 12, 0, advancedCppOptionsText };
static checkBox advancedCppBoxes[] = {
	{ { 3, 13, 0, HC_DEEP_VIRTUAL_BASES, hintDeepVirtualBases }, deepVirtualBasesText,
	  &DEEP_VIRTUAL_BASES, 1, 1, 0, 5, 1, 5, 1 },
	{ { 3, 14, 0, HC_PASCAL_MEMBERS, hintPascalMembers }, truePascalMemberFunctionsText,
	  &PASCAL_THIS_FIRST, 1, 1, 0, 0, 2, 0, 2 },
	{ { 3, 15, 0, HC_MEMBER_POINTER_PRECISION, hintMemberPointerPrecision }, honorPrecisionOfMemberPointersText,
	  &EXACT_MEMBER_POINTERS, 1, 1, 0, 1, 3, 1, 3 },
	{ { 3, 16, 0, HC_CONSTRUCTOR_DISPLACEMENTS, hintConstructorDisplacements }, disableConstructorDisplacementsText,
	  &NO_HIDDEN_MEMBERS, 1, 1, 0, 2, 4, 2, 4 },
	{ { 3, 17, 0, HC_CLASS_VALUES_BY_REFERENCE, hintClassValuesByReference }, passClassValuesViaReferenceText,
	  &CLASS_ARGUMENTS_BY_ADDRESS, 1, 1, 0, 3, 5, 3, 5 },
	{ { 3, 18, 0, HC_VTABLE_POINTER_AT_END, hintVtablePointerAtEnd }, vtablePointerFollowsDataMembersText,
	  &VTABLE_POINTER_LAST, 1, 1, 0, 4, 0, 4, 0 }
};
static checkGroup advancedCppChecks = { 0, 6, advancedCppBoxes, &advancedCppOptionsTitle };
static button advancedCppOk = { { 46, 3, 0, HC_OK, hintOk }, okText, pressedOk };
static button advancedCppCancel = { { 46, 9, 0, HC_CANCEL, hintCancel }, cancelText, pressedCancel };
static button advancedCppHelp = { { 46, 15, 0, HC_ADVANCED_CPP_HELP, hintDialogHelp }, helpText, pressHelp };
static control advancedCppControls[] = {
	{ CK_RADIO, &cMemberPointersGroup },
	{ CK_RADIO, &virtualBasePointersGroup },
	{ CK_CHECKS, &advancedCppChecks },
	{ CK_BUTTON, &advancedCppOk },
	{ CK_BUTTON, &advancedCppCancel },
	{ CK_BUTTON, &advancedCppHelp }
};
static char advancedCppWindowTitle[] = " Advanced C++ Options ";
dialog advancedCppDialog = { DIALOG_SHAPE(advancedCppWindowTitle, 56, 19),
	&advancedCppOk, 6, advancedCppControls, closeOptionsDialog };
