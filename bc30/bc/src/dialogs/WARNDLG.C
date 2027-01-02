/* in 3.0: 84 at 0000 */
/* opts in 3.0: -mm -zRWARNDLG_TEXT -zA@OVYDATA -zT@OVYDATA -zS */
/* WARNDLG.C: dialogs of Options|Compiler|Messages */
#include "NAMES30.H"
#include "DIALOG.H"
#include "HELPNUMS.H"
#include "HINTS.H"
#include "DIALOGS.H"
#include "DLGFUNCS.H"
#include "OPTIONS.H"
#include "WARNINGS.H"

/* ---- Options|Compiler|Messages|Display */
static char messagesWindowTitle[] = " Compiler Messages ";
static char errorsStopAfterText[] = "~Errors:   Stop After";
static char warningsStopAfterText[] = "~Warnings: Stop After";
static char displayWarningsBoxText[] = "Display warnings ";
static caption errorsStopAfterTitle = { 25, 3, 0, errorsStopAfterText };
static inputField errorsStopAfterField = { { 46, 3, 6, HC_ERRORS_STOP_AFTER, hintErrorsStopAfter },
	errorsText, 5, 0, checkErrorLimitSetting, 0, &errorsStopAfterTitle };
static caption warningsStopAfterTitle = { 25, 4, 0, warningsStopAfterText };
static inputField warningsStopAfterField = { { 46, 4, 6, HC_WARNINGS_STOP_AFTER, hintWarningsStopAfter },
	warningsText, 5, 0, checkWarningLimitValue, 0, &warningsStopAfterTitle };
static checkBox displayWarningsBox[] = {
	{ { 9, 4, 0, HC_DISPLAY_MESSAGES, hintDisplayMessages }, displayWarningsBoxText,
	  &warningsOn, 1, 1, 0, 0, 0, 0, 0 }
};
static char displayWarningsText[] = "Display warnings    ";
static char selectedText[] = " ~Selected      ";
static char allText[] = " ~All           ";
static char noneText[] = " ~None          ";
static choice displayWarningsChoices[] = {
	{ { 3, 3, 0, HC_DISPLAY_WARNINGS, hintWarningsAll }, allText, 2 },
	{ { 3, 4, 0, HC_DISPLAY_WARNINGS, hintWarningsSelected }, selectedText, 1 },
	{ { 3, 5, 0, HC_DISPLAY_WARNINGS, hintWarningsNone }, noneText, 0 }
};
static caption displayWarningsTitle = { 3, 2, 0, displayWarningsText };
static radioGroup displayWarningsGroup = { &warningsOn, 1, 3, displayWarningsChoices, &displayWarningsTitle };
button messagesOk = { { 21, 7, 0, HC_OK, hintOk }, okText, pressedOk };
static button messagesCancel = { { 32, 7, 0, HC_CANCEL, hintCancel }, cancelText, pressedCancel };
static button messagesHelp = { { 43, 7, 0, HC_MESSAGES_HELP, hintDialogHelp }, helpText, pressHelp };
static control messagesControls[] = {
	{ CK_RADIO, &displayWarningsGroup },
	{ CK_INPUT, &errorsStopAfterField },
	{ CK_INPUT, &warningsStopAfterField },
	{ CK_BUTTON, &messagesOk },
	{ CK_BUTTON, &messagesCancel },
	{ CK_BUTTON, &messagesHelp }
};
dialog messagesDialog = { DIALOG_SHAPE(messagesWindowTitle, 53, 8),
	&messagesOk, 6, messagesControls };

/* ---- Options|Compiler|Messages|Portability */

static char nonPortablePointerConversionText[] = "~Non-portable pointer conversion             ";
static char nonPortablePointerComparisonText[] = "Non-portable pointer ~comparison             ";
static char constantOutRangeComparisonText[] = "Constant out of ~range in comparison         ";
static char constantIsLongText[] = "Constant is ~long                            ";
static char conversionMayLoseSignificantText[] = "Conversion may lose ~significant digits      ";
static char mixingPointersSignedUnsignedText[] = "~Mixing pointers to signed and unsigned char ";
static checkBox portabilityBoxes[] = {
	{ { 3, 2, 0, HC_WARN_RPT, hintWarnRpt }, nonPortablePointerConversionText,
	  WARNING(WARN_RPT), 1, 1, 0, 5, 1, 5, 1 },
	{ { 3, 3, 0, HC_WARN_CPT, hintWarnCpt }, nonPortablePointerComparisonText,
	  WARNING(WARN_CPT), 1, 1, 0, 0, 2, 0, 2 },
	{ { 3, 4, 0, HC_WARN_RNG, hintWarnRng }, constantOutRangeComparisonText,
	  WARNING(WARN_RNG), 1, 1, 0, 1, 3, 1, 3 },
	{ { 3, 5, 0, HC_WARN_CLN, hintWarnCln }, constantIsLongText,
	  WARNING(WARN_CLN), 1, 1, 0, 2, 4, 2, 4 },
	{ { 3, 6, 0, HC_WARN_SIG, hintWarnSig }, conversionMayLoseSignificantText,
	  WARNING(WARN_SIG), 1, 1, 0, 3, 5, 3, 5 },
	{ { 3, 7, 0, HC_WARN_UCP, hintWarnUcp }, mixingPointersSignedUnsignedText,
	  WARNING(WARN_UCP), 1, 1, 0, 4, 0, 4, 0 }
};
static checkGroup portabilityChecks = { 0, 6, portabilityBoxes, 0 };
static button portabilityOk = { { 19, 9, 0, HC_OK, hintOk }, okText, pressedOk };
static button portabilityCancel = { { 31, 9, 0, HC_CANCEL, hintCancel }, cancelText, pressedCancel };
static button portabilityHelp = { { 43, 9, 0, HC_PORTABILITY_HELP, hintDialogHelp }, helpText, pressHelp };
static control portabilityControls[] = {
	{ CK_CHECKS, &portabilityChecks },
	{ CK_BUTTON, &portabilityOk },
	{ CK_BUTTON, &portabilityCancel },
	{ CK_BUTTON, &portabilityHelp }
};
static char portabilityWindowTitle[] = " Portability Warnings ";
dialog portabilityDialog = { DIALOG_SHAPE(portabilityWindowTitle, 53, 10),
	&portabilityOk, 4, portabilityControls, doneWarnings };

/* ---- ANSI violations */

static char voidFunctionsMayNotReturnAValueText[] = "~Void functions may not return a value         ";
static char bothReturnAndReturnOfAValueText[] = "~Both return and return of a value used        ";
static char suspiciousPointerConversionText[] = "~Suspicious pointer conversion                 ";
static char undefinedStructureIdentText[] = "~Undefined structure 'ident'                   ";
static char redefinitionOfIdentIsNotIdenticalText[] = "~Redefinition of 'ident' is not identical      ";
static char hexadecimalValueMoreThanThreeDigitsText[] = "~Hexadecimal value more than three digits      ";
static char bitFieldsMustBeSignedOrUnsignedText[] = "Bit ~fields must be signed or unsigned int     ";
static char identDeclaredAsBothExternalAndStaticText[] = "'ident' declared as both e~xternal and static  ";
static char declareIdentPriorToUseInPrototypeText[] = "~Declare 'ident' prior to use in prototype     ";
static char divisionByZeroText[] = "Division by ~zero                              ";
static char initializingIdentWithIdentText[] = "~Initializing 'ident' with 'ident'             ";
static char initializationIsOnlyPartiallyBracketedText[] = "Initialization is only ~partially bracketed    ";
static checkBox ansiBoxes[] = {
	{ { 3, 2, 0, HC_WARN_VOI, hintWarnVrt }, voidFunctionsMayNotReturnAValueText,
	  WARNING(WARN_VOI), 1, 1, 0, 11, 1, 11, 1 },
	{ { 3, 3, 0, HC_WARN_RET, hintWarnRet }, bothReturnAndReturnOfAValueText,
	  WARNING(WARN_RET), 1, 1, 0, 0, 2, 0, 2 },
	{ { 3, 4, 0, HC_WARN_SUS, hintWarnSus }, suspiciousPointerConversionText,
	  WARNING(WARN_SUS), 1, 1, 0, 1, 3, 1, 3 },
	{ { 3, 5, 0, HC_WARN_STU, hintWarnStu }, undefinedStructureIdentText,
	  WARNING(WARN_STU), 1, 1, 0, 2, 4, 2, 4 },
	{ { 3, 6, 0, HC_WARN_DUP, hintWarnDup }, redefinitionOfIdentIsNotIdenticalText,
	  WARNING(WARN_DUP), 1, 1, 0, 3, 5, 3, 5 },
	{ { 3, 7, 0, HC_WARN_BIG, hintWarnBig }, hexadecimalValueMoreThanThreeDigitsText,
	  WARNING(WARN_BIG), 1, 1, 0, 4, 6, 4, 6 },
	{ { 3, 8, 0, HC_WARN_BBF, hintWarnBbf }, bitFieldsMustBeSignedOrUnsignedText,
	  WARNING(WARN_BBF), 1, 1, 0, 5, 7, 5, 7 },
	{ { 3, 9, 0, HC_WARN_EXT, hintWarnExt }, identDeclaredAsBothExternalAndStaticText,
	  WARNING(WARN_EXT), 1, 1, 0, 6, 8, 6, 8 },
	{ { 3, 10, 0, HC_WARN_DPU, hintWarnDpu }, declareIdentPriorToUseInPrototypeText,
	  WARNING(WARN_DPU), 1, 1, 0, 7, 9, 7, 9 },
	{ { 3, 11, 0, HC_WARN_ZDI, hintWarnZdi }, divisionByZeroText,
	  WARNING(WARN_ZDI), 1, 1, 0, 8, 10, 8, 10 },
	{ { 3, 12, 0, HC_WARN_BEI, hintWarnBei }, initializingIdentWithIdentText,
	  WARNING(WARN_BEI), 1, 1, 0, 9, 11, 9, 11 },
	{ { 3, 13, 0, HC_WARN_PIN, hintInitializationIsOnlyPartiallyBracketed }, initializationIsOnlyPartiallyBracketedText,
	  WARNING(WARN_PIN), 1, 1, 0, 10, 0, 10, 0 }
};
static checkGroup ansiChecks = { 0, 12, ansiBoxes, 0 };
button ansiOk = { { 21, 15, 0, HC_OK, hintOk }, okText, pressedOk };
static button ansiCancel = { { 33, 15, 0, HC_CANCEL, hintCancel }, cancelText, pressedCancel };
static button ansiHelp = { { 45, 15, 0, HC_ANSI_HELP, hintDialogHelp }, helpText, pressHelp };
static control ansiControls[] = {
	{ CK_CHECKS, &ansiChecks },
	{ CK_BUTTON, &ansiOk },
	{ CK_BUTTON, &ansiCancel },
	{ CK_BUTTON, &ansiHelp }
};
static char ansiWindowTitle[] = " ANSI Violations ";
dialog ansiDialog = { DIALOG_SHAPE(ansiWindowTitle, 55, 16),
	&ansiOk, 4, ansiControls, doneWarnings };

/* ---- C++ warnings */

static char baseInitializationWithoutAClassNameIsText[] = "~Base initialization without a class name is obsolete       ";
static char functionsContainingIdentAreNotExpandedInlineText[] = "Functions containing 'ident' are not e~xpanded inline       ";
static char temporaryUsedToInitializeIdentText[] = "Temporary used to ~initialize 'ident'                       ";
static char temporaryUsedForParameterIdentText[] = "~Temporary used for parameter 'ident'                       ";
static char constantMemberIdentIsNotInitializedText[] = "Constant ~member 'ident' is not initialized                 ";
static char thisStyleOfFunctionDefinitionIsNowText[] = "This ~style of function definition is now obsolete          ";
static char useOfOverloadIsNowUnnecessaryAndText[] = "~Use of 'overload' is now unnecessary and obsolete          ";
static char assigningTypeToEnumerationText[] = "Assi~gning 'type' to 'enumeration'                          ";
static char function1HidesVirtualFunctionFunction2Text[] = "'function1' ~hides virtual function 'function2'             ";
static char nonConstFunctionIdentCalledForConstText[] = "~Non-const function 'ident' called for const object         ";
static char baseClassIdentIsInaccessibleBecauseAlsoText[] = "Base ~class 'ident' is inaccessible because also in 'ident' ";
static char overloadedPrefixOperatorUsedAsAPostfixText[] = "~Overloaded prefix operator used as a postfix operator      ";
static char arraySizeForDeleteIgnoredText[] = "Array size for '~delete' ignored                            ";
static char useQualifiedNameToAccessNestedTypeText[] = "Use ~qualified name to access nested type 'ident'           ";
static checkBox cppWarningsBoxes[] = {
	{ { 3, 2, 0, HC_WARN_OBI, hintBaseInitializationWithoutAClassNameIs }, baseInitializationWithoutAClassNameIsText,
	  WARNING(WARN_OBI), 1, 1, 0, 13, 1, 13, 1 },
	{ { 3, 3, 0, HC_WARN_INL, hintWarnInl }, functionsContainingIdentAreNotExpandedInlineText,
	  WARNING(WARN_INL), 1, 1, 0, 0, 2, 0, 2 },
	{ { 3, 4, 0, HC_WARN_LIN, hintWarnLin }, temporaryUsedToInitializeIdentText,
	  WARNING(WARN_LIN), 1, 1, 0, 1, 3, 1, 3 },
	{ { 3, 5, 0, HC_WARN_LVC, hintWarnLvc4 }, temporaryUsedForParameterIdentText,
	  WARNING(WARN_LVC), 1, 1, 0, 2, 4, 2, 4 },
	{ { 3, 6, 0, HC_WARN_NCI, hintConstantMemberIdentIsNotInitialized }, constantMemberIdentIsNotInitializedText,
	  WARNING(WARN_NCI), 1, 1, 0, 3, 5, 3, 5 },
	{ { 3, 7, 0, HC_WARN_OFP, hintWarnOfp }, thisStyleOfFunctionDefinitionIsNowText,
	  WARNING(WARN_OFP), 1, 1, 0, 4, 6, 4, 6 },
	{ { 3, 8, 0, HC_WARN_OVL, hintWarnOvl }, useOfOverloadIsNowUnnecessaryAndText,
	  WARNING(WARN_OVL), 1, 1, 0, 5, 7, 5, 7 },
	{ { 3, 9, 0, HC_WARN_EAS, hintAssigningTypeToEnumeration }, assigningTypeToEnumerationText,
	  WARNING(WARN_EAS), 1, 1, 0, 6, 8, 6, 8 },
	{ { 3, 10, 0, HC_WARN_HID, hintFunction1HidesVirtualFunctionFunction2 }, function1HidesVirtualFunctionFunction2Text,
	  WARNING(WARN_HID), 1, 1, 0, 7, 9, 7, 9 },
	{ { 3, 11, 0, HC_WARN_NCF, hintWarnNcf }, nonConstFunctionIdentCalledForConstText,
	  WARNING(WARN_NCF), 1, 1, 0, 8, 10, 8, 10 },
	{ { 3, 12, 0, HC_WARN_IBC, hintBaseClassIdentIsInaccessibleBecauseAlso }, baseClassIdentIsInaccessibleBecauseAlsoText,
	  WARNING(WARN_IBC), 1, 1, 0, 9, 11, 9, 11 },
	{ { 3, 13, 0, HC_WARN_PRE, hintOverloadedPrefixOperatorUsedAsAPostfix }, overloadedPrefixOperatorUsedAsAPostfixText,
	  WARNING(WARN_PRE), 1, 1, 0, 10, 12, 10, 12 },
	{ { 3, 14, 0, HC_WARN_DSZ, hintArraySizeForDeleteIgnored }, arraySizeForDeleteIgnoredText,
	  WARNING(WARN_DSZ), 1, 1, 0, 11, 13, 11, 13 },
	{ { 3, 15, 0, HC_WARN_NST, hintUseQualifiedNameToAccessNestedType }, useQualifiedNameToAccessNestedTypeText,
	  WARNING(WARN_NST), 1, 1, 0, 12, 0, 12, 0 }
};
static checkGroup cppWarningsChecks = { 0, 14, cppWarningsBoxes, 0 };
static button cppWarningsOk = { { 32, 17, 0, HC_OK, hintOk }, okText, pressedOk };
static button cppWarningsCancel = { { 45, 17, 0, HC_CANCEL, hintCancel }, cancelText, pressedCancel };
static button cppWarningsHelp = { { 58, 17, 0, HC_CPP_WARNINGS_HELP, hintDialogHelp }, helpText, pressHelp };
static control cppWarningsControls[] = {
	{ CK_CHECKS, &cppWarningsChecks },
	{ CK_BUTTON, &cppWarningsOk },
	{ CK_BUTTON, &cppWarningsCancel },
	{ CK_BUTTON, &cppWarningsHelp }
};
static char cppWarningsWindowTitle[] = " C++ Warnings ";
dialog cppWarningsDialog = { DIALOG_SHAPE(cppWarningsWindowTitle, 68, 18),
	&cppWarningsOk, 4, cppWarningsControls, doneWarnings };

/* ---- Frequent errors */

static char functionShouldReturnValueText[] = "~Function should return a value                  ";
static char unreachableCodeText[] = "~Unreachable code                                ";
static char codeHasNoEffectText[] = "~Code has no effect                              ";
static char possibleUseIdentBeforeText[] = "~Possible use of 'ident' before definition       ";
static char identAssignedValueWhichText[] = "'~ident' is assigned a value which is never used ";
static char parameterIdentNeverUsedText[] = "Parameter 'ident' is ~never used                 ";
static char possiblyIncorrectAssignmentText[] = "Possibly incorrect ~assignment                   ";
static checkBox frequentBoxes[] = {
	{ { 3, 2, 0, HC_WARN_RVL, hintWarnRvl }, functionShouldReturnValueText,
	  WARNING(WARN_RVL), 1, 1, 0, 6, 1, 6, 1 },
	{ { 3, 3, 0, HC_WARN_RCH, hintWarnRch }, unreachableCodeText,
	  WARNING(WARN_RCH), 1, 1, 0, 0, 2, 0, 2 },
	{ { 3, 4, 0, HC_WARN_EFF, hintWarnEff }, codeHasNoEffectText,
	  WARNING(WARN_EFF), 1, 1, 0, 1, 3, 1, 3 },
	{ { 3, 5, 0, HC_WARN_DEF, hintWarnDef }, possibleUseIdentBeforeText,
	  WARNING(WARN_DEF), 1, 1, 0, 2, 4, 2, 4 },
	{ { 3, 6, 0, HC_WARN_AUS, hintWarnAus }, identAssignedValueWhichText,
	  WARNING(WARN_AUS), 1, 1, 0, 3, 5, 3, 5 },
	{ { 3, 7, 0, HC_WARN_PAR, hintWarnPar }, parameterIdentNeverUsedText,
	  WARNING(WARN_PAR), 1, 1, 0, 4, 6, 4, 6 },
	{ { 3, 8, 0, HC_WARN_PIA, hintWarnPia }, possiblyIncorrectAssignmentText,
	  WARNING(WARN_PIA), 1, 1, 0, 5, 0, 5, 0 }
};
static checkGroup frequentChecks = { 0, 7, frequentBoxes, 0 };
button frequentOk = { { 23, 10, 0, HC_OK, hintOk }, okText, pressedOk };
static button frequentCancel = { { 35, 10, 0, HC_CANCEL, hintCancel }, cancelText, pressedCancel };
static button frequentHelp = { { 47, 10, 0, HC_FREQUENT_HELP, hintDialogHelp }, helpText, pressHelp };
static control frequentControls[] = {
	{ CK_CHECKS, &frequentChecks },
	{ CK_BUTTON, &frequentOk },
	{ CK_BUTTON, &frequentCancel },
	{ CK_BUTTON, &frequentHelp }
};
static char frequentWindowTitle[] = " Frequent Errors ";
dialog frequentDialog = { DIALOG_SHAPE(frequentWindowTitle, 57, 11),
	&frequentOk, 4, frequentControls, doneWarnings };

/* ---- Less frequent errors */

static char superfluousWithFunctionText[] = "~Superfluous & with function            ";
static char ambiguousOperatorsNeedParenthesesText[] = "~Ambiguous operators need parentheses   ";
static char structurePassedByValueText[] = "Structure passed by ~value              ";
static char noDeclarationForFunctionIdentText[] = "~No declaration for function 'ident'    ";
static char callToFunctionWithNoPrototypeText[] = "Call to function with no ~prototype     ";
static char unknownAssemblerInstructionText[] = "~Unknown assembler instruction          ";
static char illFormedPragmaText[] = "I~ll-formed pragma                      ";
static char conditionIsAlwaysTrueFalseText[] = "C~ondition is always (true/false)       ";
static char arrayVariableIdentIsNearText[] = "A~rray variable 'ident' is near         ";
static char identDeclaredButNeverUsedText[] = "'~ident' declared but never used        ";
static checkBox moreFrequentBoxes[] = {
	{ { 3, 2, 0, HC_WARN_AMP, hintWarnAmp }, superfluousWithFunctionText,
	  WARNING(WARN_AMP), 1, 1, 0, 9, 1, 9, 1 },
	{ { 3, 3, 0, HC_WARNINGS, hintWarnAmb }, ambiguousOperatorsNeedParenthesesText,
	  WARNING(WARN_AMB), 1, 1, 0, 0, 2, 0, 2 },
	{ { 3, 4, 0, HC_WARN_STV, hintWarnStv }, structurePassedByValueText,
	  WARNING(WARN_STV), 1, 1, 0, 1, 3, 1, 3 },
	{ { 3, 5, 0, HC_WARN_NOD, hintWarnNod }, noDeclarationForFunctionIdentText,
	  WARNING(WARN_NOD), 1, 1, 0, 2, 4, 2, 4 },
	{ { 3, 6, 0, HC_WARN_PRO, hintWarnPro2 }, callToFunctionWithNoPrototypeText,
	  WARNING(WARN_PRO), 1, 1, 0, 3, 5, 3, 5 },
	{ { 3, 7, 0, HC_WARN_ASM, hintWarnAsm }, unknownAssemblerInstructionText,
	  WARNING(WARN_ASM), 1, 1, 0, 4, 6, 4, 6 },
	{ { 3, 8, 0, HC_WARN_ILL, hintIllFormedPragma }, illFormedPragmaText,
	  WARNING(WARN_ILL), 1, 1, 0, 5, 7, 5, 7 },
	{ { 3, 9, 0, HC_WARN_CCC, hintConditionIsAlwaysTrueFalse }, conditionIsAlwaysTrueFalseText,
	  WARNING(WARN_CCC), 1, 1, 0, 6, 8, 6, 8 },
	{ { 3, 10, 0, HC_WARN_IAS, hintWarnIas }, arrayVariableIdentIsNearText,
	  WARNING(WARN_IAS), 1, 1, 0, 7, 9, 7, 9 },
	{ { 3, 11, 0, HC_WARN_USE, hintWarnUse }, identDeclaredButNeverUsedText,
	  WARNING(WARN_USE), 1, 1, 0, 8, 0, 8, 0 }
};
static checkGroup moreFrequentChecks = { 0, 10, moreFrequentBoxes, 0 };
static button moreFrequentOk = { { 14, 13, 0, HC_OK, hintOk }, okText, pressedOk };
static button moreFrequentCancel = { { 26, 13, 0, HC_CANCEL, hintCancel }, cancelText, pressedCancel };
static button moreFrequentHelp = { { 38, 13, 0, HC_FREQUENT_MORE_HELP, hintDialogHelp }, helpText, pressHelp };
static control moreFrequentControls[] = {
	{ CK_CHECKS, &moreFrequentChecks },
	{ CK_BUTTON, &moreFrequentOk },
	{ CK_BUTTON, &moreFrequentCancel },
	{ CK_BUTTON, &moreFrequentHelp }
};
static char moreFrequentWindowTitle[] = " Less Frequent Errors ";
dialog moreFrequentDialog = { DIALOG_SHAPE(moreFrequentWindowTitle, 48, 14),
	&moreFrequentOk, 4, moreFrequentControls, doneWarnings };
