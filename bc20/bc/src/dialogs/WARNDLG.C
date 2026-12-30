/* target: ovr132 */
/* opts: -mm -p -Y -O -Z -d -y -zRWARNDLG_TEXT -zA@OVYDATA -zT@OVYDATA -zS */
/* WARNDLG.C: dialogs of Options|Compiler|Messages: the limits, and a switch for each warning */
#include "DIALOG.H"
#include "HELPNUMS.H"
#include "HINTS.H"
#include "OPTIONS.H"
#include "WARNINGS.H"
#include "DLGFUNCS.H"
#include "DIALOGS.H"

#ifdef TC101
/* ---- Options|Compiler|Messages in the short menus. The dialog for the full ones has its fields, too */
static char messagesWindowTitle[] = " Compiler Messages ";
static char errorsStopAfterText[] = "  ~Errors: Stop After";
static char warningsStopAfterText[] = "~Warnings: Stop After";
static char displayWarningsText[] = "~Display warnings ";
static caption errorsStopAfterTitle = { 6, 2, 0, errorsStopAfterText };
static inputField errorsStopAfterField = { { 27, 2, 6, HC_ERRORS_STOP_AFTER, hintErrorsStopAfter },
	errorsText, 5, 0, checkErrorLimitSetting, 0, &errorsStopAfterTitle };
static caption warningsStopAfterTitle = { 6, 3, 0, warningsStopAfterText };
static inputField warningsStopAfterField = { { 27, 3, 6, HC_WARNINGS_STOP_AFTER, hintWarningsStopAfter },
	warningsText, 5, 0, checkWarningLimitValue, 0, &warningsStopAfterTitle };
static checkBox messagesBoxes[] = {
	{ { 9, 4, 0, HC_DISPLAY_WARNINGS, hintDisplayWarnings }, displayWarningsText,
	  &warningsOn, 1, 1, 0, 0, 0, 0, 0 }
};
static button shortMessagesOk = { { 3, 6, 0, HC_OK, hintOk }, okText, pressedOk };
static button shortMessagesCancel = { { 15, 6, 0, HC_CANCEL, hintCancel }, cancelText, pressedCancel };
static button shortMessagesHelp = { { 26, 6, 0, HC_SHORT_MESSAGES_HELP, hintDialogHelp }, helpText, pressHelp };
static control shortMessagesControls[] = {
	{ CK_INPUT, &errorsStopAfterField },
	{ CK_INPUT, &warningsStopAfterField },
	{ CK_CHECK, messagesBoxes },
	{ CK_BUTTON, &shortMessagesOk },
	{ CK_BUTTON, &shortMessagesCancel },
	{ CK_BUTTON, &shortMessagesHelp }
};
dialog shortMessagesDialog = { DIALOG_SHAPE(messagesWindowTitle, 36, 8),
	&shortMessagesOk, 6, shortMessagesControls };

/* ---- Options|Compiler|Messages. The buttons lead to the other dialogs */
static char portabilityText[] = " ~Portability...     ";
static char ansiViolationsText[] = " ~ANSI violations... ";
static char cppWarningsText[] = " ~C++ warnings...    ";
static char frequentErrorsText[] = " ~Frequent errors... ";
button messagesPortability = { { 8, 6, 0, HC_PORTABILITY, hintPortability }, portabilityText, pressedPortability };
button messagesAnsiViolations = { { 8, 8, 0, HC_ANSI_VIOLATIONS, hintAnsiViolations }, ansiViolationsText, chosenAnsiWarningsButton };
button messagesCppWarnings = { { 8, 10, 0, HC_CPP_WARNINGS, hintCppWarnings }, cppWarningsText, pushedCppButton };
button messagesFrequentErrors = { { 8, 12, 0, HC_FREQUENT_ERRORS, hintFrequentErrors }, frequentErrorsText, pressFrequentButton };
button messagesOk = { { 3, 15, 0, HC_OK, hintOk }, okText, pressedOk };
static button messagesCancel = { { 15, 15, 0, HC_CANCEL, hintCancel }, cancelText, pressedCancel };
static button messagesHelp = { { 27, 15, 0, HC_MESSAGES_HELP, hintDialogHelp }, helpText, pressHelp };
static ownControl messagesOwn = { hitsWarningCheck, letterOfWarningsBox, enterWarningsBox, paintWarnings, messagesBoxes };
static control messagesControls[] = {
	{ CK_INPUT, &errorsStopAfterField },
	{ CK_INPUT, &warningsStopAfterField },
	{ CK_OWN, &messagesOwn },
	{ CK_BUTTON, &messagesPortability },
	{ CK_BUTTON, &messagesAnsiViolations },
	{ CK_BUTTON, &messagesCppWarnings },
	{ CK_BUTTON, &messagesFrequentErrors },
	{ CK_BUTTON, &messagesOk },
	{ CK_BUTTON, &messagesCancel },
	{ CK_BUTTON, &messagesHelp }
};
dialog messagesDialog = { DIALOG_SHAPE(messagesWindowTitle, 37, 16),
	&messagesOk, 10, messagesControls, doneMessages };

/* ---- Portability Warnings */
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
	&portabilityOk, 4, portabilityControls };

/* ---- ANSI Violations */
static char voidFunctionsMayReturnText[] = "~Void functions may not return a value    ";
static char bothReturnReturnValueText[] = "~Both return and return of a value used   ";
static char suspiciousPointerConversionText[] = "~Suspicious pointer conversion            ";
static char undefinedStructureIdentText[] = "~Undefined structure 'ident'              ";
static char redefinitionIdentIdenticalText[] = "~Redefinition of 'ident' is not identical ";
static char hexadecimalValueMoreThanText[] = "~Hexadecimal value more than three digits ";
static char moreText[] = " ~More... ";
static checkBox ansiBoxes[] = {
	{ { 3, 2, 0, HC_WARN_VRT, hintWarnVrt }, voidFunctionsMayReturnText,
	  WARNING(WARN_VRT), 1, 1, 0, 5, 1, 5, 1 },
	{ { 3, 3, 0, HC_WARN_RET, hintWarnRet }, bothReturnReturnValueText,
	  WARNING(WARN_RET), 1, 1, 0, 0, 2, 0, 2 },
	{ { 3, 4, 0, HC_WARN_SUS, hintWarnSus }, suspiciousPointerConversionText,
	  WARNING(WARN_SUS), 1, 1, 0, 1, 3, 1, 3 },
	{ { 3, 5, 0, HC_WARN_STU, hintWarnStu }, undefinedStructureIdentText,
	  WARNING(WARN_STU), 1, 1, 0, 2, 4, 2, 4 },
	{ { 3, 6, 0, HC_WARN_DUP, hintWarnDup }, redefinitionIdentIdenticalText,
	  WARNING(WARN_DUP), 1, 1, 0, 3, 5, 3, 5 },
	{ { 3, 7, 0, HC_WARN_BIG, hintWarnBig }, hexadecimalValueMoreThanText,
	  WARNING(WARN_BIG), 1, 1, 0, 4, 0, 4, 0 }
};
static checkGroup ansiChecks = { 0, 6, ansiBoxes, 0 };
static button ansiMore = { { 3, 9, 0, HC_ANSI_MORE, hintAnsiMore }, moreText, chosenMoreAnsiButton };
button ansiOk = { { 16, 9, 0, HC_OK, hintOk }, okText, pressedOk };
static button ansiCancel = { { 28, 9, 0, HC_CANCEL, hintCancel }, cancelText, pressedCancel };
static button ansiHelp = { { 40, 9, 0, HC_ANSI_HELP, hintDialogHelp }, helpText, pressHelp };
static control ansiControls[] = {
	{ CK_CHECKS, &ansiChecks },
	{ CK_BUTTON, &ansiMore },
	{ CK_BUTTON, &ansiOk },
	{ CK_BUTTON, &ansiCancel },
	{ CK_BUTTON, &ansiHelp }
};

static char ansiWindowTitle[] = " ANSI Violations ";
dialog ansiDialog = { DIALOG_SHAPE(ansiWindowTitle, 50, 10),
	&ansiOk, 5, ansiControls };

/* ---- its button More... */
static char caseBypassesInitializationLocalText[] = "~Case bypasses initialization of a local variable    ";
static char gotoBypassesInitializationLocalText[] = "~Goto bypasses initialization of a local variable    ";
static char untypedBitFieldAssumedText[] = "~Untyped bit field assumed signed int                ";
static char identDeclaredBothExternalText[] = "'ident' declared as both e~xternal and static        ";
static char declareIdentPriorUseText[] = "~Declare 'ident' prior to use in prototype           ";
static char divisionByZeroText[] = "Division by ~zero                                    ";
static char initializingIdentWithIdentText[] = "~Initializing 'ident' with 'ident'                   ";
static char thisInitializationOnlyPartiallyText[] = "This initialization is only ~partially bracketed     ";
static char bitFieldsMustBeText[] = "~Bit fields must be signed or unsigned int           ";
static char declarationDoesNotSpecifyText[] = "Declaration does not ~specify a tag or an identifier ";
static checkBox moreAnsiBoxes[] = {
	{ { 3, 2, 0, HC_WARN_BCS, hintWarnBcs }, caseBypassesInitializationLocalText,
	  WARNING(WARN_BCS), 1, 1, 0, 9, 1, 9, 1 },
	{ { 3, 3, 0, HC_WARN_BGT, hintWarnBgt }, gotoBypassesInitializationLocalText,
	  WARNING(WARN_BGT), 1, 1, 0, 0, 2, 0, 2 },
	{ { 3, 4, 0, HC_WARN_BFS, hintWarnBfs }, untypedBitFieldAssumedText,
	  WARNING(WARN_BFS), 1, 1, 0, 1, 3, 1, 3 },
	{ { 3, 5, 0, HC_WARN_EXT, hintWarnExt }, identDeclaredBothExternalText,
	  WARNING(WARN_EXT), 1, 1, 0, 2, 4, 2, 4 },
	{ { 3, 6, 0, HC_WARN_DPU, hintWarnDpu }, declareIdentPriorUseText,
	  WARNING(WARN_DPU), 1, 1, 0, 3, 5, 3, 5 },
	{ { 3, 7, 0, HC_WARN_ZDI, hintWarnZdi }, divisionByZeroText,
	  WARNING(WARN_ZDI), 1, 1, 0, 4, 6, 4, 6 },
	{ { 3, 8, 0, HC_WARN_BEI, hintWarnBei }, initializingIdentWithIdentText,
	  WARNING(WARN_BEI), 1, 1, 0, 5, 7, 5, 7 },
	{ { 3, 9, 0, HC_WARN_PIN, hintWarnPin }, thisInitializationOnlyPartiallyText,
	  WARNING(WARN_PIN), 1, 1, 0, 6, 8, 6, 8 },
	{ { 3, 10, 0, HC_WARN_BBF, hintWarnBbf }, bitFieldsMustBeText,
	  WARNING(WARN_BBF), 1, 1, 0, 7, 9, 7, 9 },
	{ { 3, 11, 0, HC_WARN_DCL, hintWarnDcl }, declarationDoesNotSpecifyText,
	  WARNING(WARN_DCL), 1, 1, 0, 8, 0, 8, 0 }
};
static checkGroup moreAnsiChecks = { 0, 10, moreAnsiBoxes, 0 };
static button moreAnsiOk = { { 27, 13, 0, HC_OK, hintOk }, okText, pressedOk };
static button moreAnsiCancel = { { 39, 13, 0, HC_CANCEL, hintCancel }, cancelText, pressedCancel };
static button moreAnsiHelp = { { 51, 13, 0, HC_MORE_ANSI_HELP, hintDialogHelp }, helpText, pressHelp };
static control moreAnsiControls[] = {
	{ CK_CHECKS, &moreAnsiChecks },
	{ CK_BUTTON, &moreAnsiOk },
	{ CK_BUTTON, &moreAnsiCancel },
	{ CK_BUTTON, &moreAnsiHelp }
};

static char moreAnsiWindowTitle[] = " More ANSI Violations ";
dialog moreAnsiDialog = { DIALOG_SHAPE(moreAnsiWindowTitle, 61, 14),
	&moreAnsiOk, 4, moreAnsiControls };

/* ---- C++ Warnings */
static char assignmentThisObsoleteText[] = "~Assignment to 'this' is obsolete                     ";
static char baseInitializationWithoutClassText[] = "~Base initialization without a class name             ";
static char functionsContainingIdentExpandedText[] = "Functions containing 'ident' are not e~xpanded inline ";
static char functionIdentShouldHaveText[] = "~Function 'ident' should have a prototype             ";
static char identBothStructureTagText[] = "'ident' is both a structure tag and a ~name           ";
static char temporaryUsedInitializeIdentText[] = "Temporary used to ~initialize 'ident'                 ";
static char temporaryUsedParameterIdentText[] = "~Temporary used for parameter 'ident'                 ";
static char constantMemberIdentInitializedText[] = "The constant ~member 'ident' is not initialized       ";
static char thisStyleFunctionDefinitionText[] = "This ~style of function definition is now obsolete    ";
static char useOverloadNowUnnecessaryText[] = "~Use of 'overload' is now unnecessary and obsolete    ";
static char obsoleteSyntaxUseColonColonText[] = "~Obsolete syntax, use '::' instead                    ";
static char assigningIdentToIdentText[] = "Assi~gning 'ident' to 'ident'                         ";
static char identHidesVirtualFunctionText[] = "'ident' ~hides virtual function 'ident'               ";
static char nonConstFunctionIdentText[] = "Non-const function 'ident' called for ~const object   ";
static checkBox cppWarningsBoxes[] = {
	{ { 3, 2, 0, HC_WARN_ATT, hintWarnAtt }, assignmentThisObsoleteText,
	  WARNING(WARN_ATT), 1, 1, 0, 13, 1, 13, 1 },
	{ { 3, 3, 0, HC_WARN_OBI, hintWarnObi }, baseInitializationWithoutClassText,
	  WARNING(WARN_OBI), 1, 1, 0, 0, 2, 0, 2 },
	{ { 3, 4, 0, HC_WARN_INL, hintWarnInl }, functionsContainingIdentExpandedText,
	  WARNING(WARN_INL), 1, 1, 0, 1, 3, 1, 3 },
	{ { 3, 5, 0, HC_WARN_BDF, hintWarnBdf }, functionIdentShouldHaveText,
	  WARNING(WARN_BDF), 1, 1, 0, 2, 4, 2, 4 },
	{ { 3, 6, 0, HC_WARN_SCP, hintWarnScp }, identBothStructureTagText,
	  WARNING(WARN_SCP), 1, 1, 0, 3, 5, 3, 5 },
	{ { 3, 7, 0, HC_WARN_LIN, hintWarnLin }, temporaryUsedInitializeIdentText,
	  WARNING(WARN_LIN), 1, 1, 0, 4, 6, 4, 6 },
	{ { 3, 8, 0, HC_WARN_LVC4, hintWarnLvc4 }, temporaryUsedParameterIdentText,
	  WARNING(WARN_LVC4), 1, 1, 0, 5, 7, 5, 7 },
	{ { 3, 9, 0, HC_WARN_NCI, hintWarnNci }, constantMemberIdentInitializedText,
	  WARNING(WARN_NCI), 1, 1, 0, 6, 8, 6, 8 },
	{ { 3, 10, 0, HC_WARN_OFP, hintWarnOfp }, thisStyleFunctionDefinitionText,
	  WARNING(WARN_OFP), 1, 1, 0, 7, 9, 7, 9 },
	{ { 3, 11, 0, HC_WARN_OVL, hintWarnOvl }, useOverloadNowUnnecessaryText,
	  WARNING(WARN_OVL), 1, 1, 0, 8, 10, 8, 10 },
	{ { 3, 12, 0, HC_WARN_OMF, hintWarnOmf }, obsoleteSyntaxUseColonColonText,
	  WARNING(WARN_OMF), 1, 1, 0, 9, 11, 9, 11 },
	{ { 3, 13, 0, HC_WARN_EAS, hintWarnEas }, assigningIdentToIdentText,
	  WARNING(WARN_EAS), 1, 1, 0, 10, 12, 10, 12 },
	{ { 3, 14, 0, HC_WARN_HID, hintWarnHid }, identHidesVirtualFunctionText,
	  WARNING(WARN_HID), 1, 1, 0, 11, 13, 11, 13 },
	{ { 3, 15, 0, HC_WARN_NCF, hintWarnNcf }, nonConstFunctionIdentText,
	  WARNING(WARN_NCF), 1, 1, 0, 12, 0, 12, 0 }
};
static checkGroup cppWarningsChecks = { 0, 14, cppWarningsBoxes, 0 };
static button cppWarningsOk = { { 26, 18, 0, HC_OK, hintOk }, okText, pressedOk };
static button cppWarningsCancel = { { 39, 18, 0, HC_CANCEL, hintCancel }, cancelText, pressedCancel };
static button cppWarningsHelp = { { 52, 18, 0, HC_CPP_WARNINGS_HELP, hintDialogHelp }, helpText, pressHelp };
static control cppWarningsControls[] = {
	{ CK_CHECKS, &cppWarningsChecks },
	{ CK_BUTTON, &cppWarningsOk },
	{ CK_BUTTON, &cppWarningsCancel },
	{ CK_BUTTON, &cppWarningsHelp }
};

static char cppWarningsWindowTitle[] = " C++ Warnings ";
dialog cppWarningsDialog = { DIALOG_SHAPE(cppWarningsWindowTitle, 62, 19),
	&cppWarningsOk, 4, cppWarningsControls };

/* ---- Frequent Errors */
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
static button frequentMore = { { 8, 10, 0, HC_FREQUENT_MORE, hintFrequentMore }, moreText, showMoreFrequentWarnings };
button frequentOk = { { 21, 10, 0, HC_OK, hintOk }, okText, pressedOk };
static button frequentCancel = { { 33, 10, 0, HC_CANCEL, hintCancel }, cancelText, pressedCancel };
static button frequentHelp = { { 45, 10, 0, HC_FREQUENT_HELP, hintDialogHelp }, helpText, pressHelp };
static control frequentControls[] = {
	{ CK_CHECKS, &frequentChecks },
	{ CK_BUTTON, &frequentMore },
	{ CK_BUTTON, &frequentOk },
	{ CK_BUTTON, &frequentCancel },
	{ CK_BUTTON, &frequentHelp }
};

static char frequentWindowTitle[] = " Frequent Errors ";
dialog frequentDialog = { DIALOG_SHAPE(frequentWindowTitle, 57, 11),
	&frequentOk, 5, frequentControls };

/* ---- its button More... */
static char superfluousAndWithFunctionText[] = "~Superfluous & with function                            ";
static char identDeclaredButNeverText[] = "'ident' declared but ~never used                        ";
static char ambiguousOperatorsNeedParenthesesText[] = "~Ambiguous operators need parentheses                   ";
static char structurePassedByValueText[] = "Structure ~passed by value                              ";
static char noDeclarationFunctionIdentText[] = "No ~declaration for function 'ident'                    ";
static char callFunctionNoPrototypeText[] = "~Call to function with no prototype                     ";
static char restartingCompileUsingAssemblyText[] = "~Restarting compile using assembly                      ";
static char unknownAssemblerInstructionText[] = "~Unknown assembler instruction                          ";
static char functionDefinitionCannotTypedefedText[] = "~Function definition cannot be a typedef'ed declaration ";
static char illFormedPragmaText[] = "~Ill formed pragma                                      ";
static checkBox moreFrequentBoxes[] = {
	{ { 3, 2, 0, HC_WARN_AMP, hintWarnAmp }, superfluousAndWithFunctionText,
	  WARNING(WARN_AMP), 1, 1, 0, 9, 1, 9, 1 },
	{ { 3, 3, 0, HC_WARN_USE, hintWarnUse }, identDeclaredButNeverText,
	  WARNING(WARN_USE), 1, 1, 0, 0, 2, 0, 2 },
	{ { 3, 4, 0, HC_WARN_AMB, hintWarnAmb }, ambiguousOperatorsNeedParenthesesText,
	  WARNING(WARN_AMB), 1, 1, 0, 1, 3, 1, 3 },
	{ { 3, 5, 0, HC_WARN_STV, hintWarnStv }, structurePassedByValueText,
	  WARNING(WARN_STV), 1, 1, 0, 2, 4, 2, 4 },
	{ { 3, 6, 0, HC_WARN_NOD, hintWarnNod }, noDeclarationFunctionIdentText,
	  WARNING(WARN_NOD), 1, 1, 0, 3, 5, 3, 5 },
	{ { 3, 7, 0, HC_WARN_PRO2, hintWarnPro2 }, callFunctionNoPrototypeText,
	  WARNING(WARN_PRO2), 1, 1, 0, 4, 6, 4, 6 },
	{ { 3, 8, 0, HC_WARN_ASC, hintWarnAsc }, restartingCompileUsingAssemblyText,
	  WARNING(WARN_ASC), 1, 1, 0, 5, 7, 5, 7 },
	{ { 3, 9, 0, HC_WARN_ASM, hintWarnAsm }, unknownAssemblerInstructionText,
	  WARNING(WARN_ASM), 1, 1, 0, 6, 8, 6, 8 },
	{ { 3, 10, 0, HC_WARN_FDT, hintWarnFdt }, functionDefinitionCannotTypedefedText,
	  WARNING(WARN_FDT), 1, 1, 0, 7, 9, 7, 9 },
	{ { 3, 11, 0, HC_WARN_ILL, hintWarnIll }, illFormedPragmaText,
	  WARNING(WARN_ILL), 1, 1, 0, 8, 0, 8, 0 }
};
static checkGroup moreFrequentChecks = { 0, 10, moreFrequentBoxes, 0 };
static button moreFrequentOk = { { 30, 13, 0, HC_OK, hintOk }, okText, pressedOk };
static button moreFrequentCancel = { { 42, 13, 0, HC_CANCEL, hintCancel }, cancelText, pressedCancel };
static button moreFrequentHelp = { { 54, 13, 0, HC_MORE_FREQUENT_HELP, hintDialogHelp }, helpText, pressHelp };
static control moreFrequentControls[] = {
	{ CK_CHECKS, &moreFrequentChecks },
	{ CK_BUTTON, &moreFrequentOk },
	{ CK_BUTTON, &moreFrequentCancel },
	{ CK_BUTTON, &moreFrequentHelp }
};

static char moreFrequentWindowTitle[] = " More Frequent Errors ";
dialog moreFrequentDialog = { DIALOG_SHAPE(moreFrequentWindowTitle, 64, 14),
	&moreFrequentOk, 4, moreFrequentControls };

#else		/* TC101 */

/* ---- Options|Compiler|Messages. The buttons lead to the other dialogs */
static char messagesWindowTitle[] = " Compiler Messages ";
static char errorsStopAfterText[] = "  ~Errors: Stop After";
static char warningsStopAfterText[] = "~Warnings: Stop After";
static char displayWarningsText[] = "~Display warnings ";
static caption errorsStopAfterTitle = { 6, 2, 0, errorsStopAfterText };
static inputField errorsStopAfterField = { { 27, 2, 6, HC_ERRORS_STOP_AFTER, hintErrorsStopAfter },
	errorsText, 5, 0, checkErrorLimitSetting, 0, &errorsStopAfterTitle };
static caption warningsStopAfterTitle = { 6, 3, 0, warningsStopAfterText };
static inputField warningsStopAfterField = { { 27, 3, 6, HC_WARNINGS_STOP_AFTER, hintWarningsStopAfter },
	warningsText, 5, 0, checkWarningLimitValue, 0, &warningsStopAfterTitle };
static checkBox messagesBoxes[] = {
	{ { 9, 4, 0, HC_DISPLAY_WARNINGS, hintDisplayWarnings }, displayWarningsText,
	  &warningsOn, 1, 1, 0, 0, 0, 0, 0 }
};

static char portabilityText[] = " ~Portability...     ";
static char ansiViolationsText[] = " ~ANSI violations... ";
static char cppWarningsText[] = " ~C++ warnings...    ";
static char frequentErrorsText[] = " ~Frequent errors... ";
button messagesPortability = { { 8, 6, 0, HC_PORTABILITY, hintPortability }, portabilityText, pressedPortability };
button messagesAnsiViolations = { { 8, 8, 0, HC_ANSI_VIOLATIONS, hintAnsiViolations }, ansiViolationsText, chosenAnsiWarningsButton };
button messagesCppWarnings = { { 8, 10, 0, HC_CPP_WARNINGS, hintCppWarnings }, cppWarningsText, pushedCppButton };
button messagesFrequentErrors = { { 8, 12, 0, HC_FREQUENT_ERRORS, hintFrequentErrors }, frequentErrorsText, pressFrequentButton };
button messagesOk = { { 3, 15, 0, HC_OK, hintOk }, okText, pressedOk };
static button messagesCancel = { { 15, 15, 0, HC_CANCEL, hintCancel }, cancelText, pressedCancel };
static button messagesHelp = { { 27, 15, 0, HC_MESSAGES_HELP, hintDialogHelp }, helpText, pressHelp };
static ownControl messagesOwn = { hitsWarningCheck, letterOfWarningsBox, enterWarningsBox, paintWarnings, messagesBoxes };
static control messagesControls[] = {
	{ CK_INPUT, &errorsStopAfterField },
	{ CK_INPUT, &warningsStopAfterField },
	{ CK_OWN, &messagesOwn },
	{ CK_BUTTON, &messagesPortability },
	{ CK_BUTTON, &messagesAnsiViolations },
	{ CK_BUTTON, &messagesCppWarnings },
	{ CK_BUTTON, &messagesFrequentErrors },
	{ CK_BUTTON, &messagesOk },
	{ CK_BUTTON, &messagesCancel },
	{ CK_BUTTON, &messagesHelp }
};
dialog messagesDialog = { DIALOG_SHAPE(messagesWindowTitle, 37, 16),
	&messagesOk, 10, messagesControls, doneMessages };

/* ---- Portability Warnings */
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
	&portabilityOk, 4, portabilityControls };

/* ---- ANSI Violations */
static char voidFunctionsMayReturnText[] = "~Void functions may not return a value    ";
static char bothReturnReturnValueText[] = "~Both return and return of a value used   ";
static char suspiciousPointerConversionText[] = "~Suspicious pointer conversion            ";
static char undefinedStructureIdentText[] = "~Undefined structure 'ident'              ";
static char redefinitionIdentIdenticalText[] = "~Redefinition of 'ident' is not identical ";
static char hexadecimalValueMoreThanText[] = "~Hexadecimal value more than three digits ";
static char moreText[] = " ~More... ";
static checkBox ansiBoxes[] = {
	{ { 3, 2, 0, HC_WARN_VRT, hintWarnVrt }, voidFunctionsMayReturnText,
	  WARNING(WARN_VRT), 1, 1, 0, 5, 1, 5, 1 },
	{ { 3, 3, 0, HC_WARN_RET, hintWarnRet }, bothReturnReturnValueText,
	  WARNING(WARN_RET), 1, 1, 0, 0, 2, 0, 2 },
	{ { 3, 4, 0, HC_WARN_SUS, hintWarnSus }, suspiciousPointerConversionText,
	  WARNING(WARN_SUS), 1, 1, 0, 1, 3, 1, 3 },
	{ { 3, 5, 0, HC_WARN_STU, hintWarnStu }, undefinedStructureIdentText,
	  WARNING(WARN_STU), 1, 1, 0, 2, 4, 2, 4 },
	{ { 3, 6, 0, HC_WARN_DUP, hintWarnDup }, redefinitionIdentIdenticalText,
	  WARNING(WARN_DUP), 1, 1, 0, 3, 5, 3, 5 },
	{ { 3, 7, 0, HC_WARN_BIG, hintWarnBig }, hexadecimalValueMoreThanText,
	  WARNING(WARN_BIG), 1, 1, 0, 4, 0, 4, 0 }
};
static checkGroup ansiChecks = { 0, 6, ansiBoxes, 0 };
static button ansiMore = { { 3, 9, 0, HC_ANSI_MORE, hintAnsiMore }, moreText, chosenMoreAnsiButton };
button ansiOk = { { 16, 9, 0, HC_OK, hintOk }, okText, pressedOk };
static button ansiCancel = { { 28, 9, 0, HC_CANCEL, hintCancel }, cancelText, pressedCancel };
static button ansiHelp = { { 40, 9, 0, HC_ANSI_HELP, hintDialogHelp }, helpText, pressHelp };
static control ansiControls[] = {
	{ CK_CHECKS, &ansiChecks },
	{ CK_BUTTON, &ansiMore },
	{ CK_BUTTON, &ansiOk },
	{ CK_BUTTON, &ansiCancel },
	{ CK_BUTTON, &ansiHelp }
};

static char ansiWindowTitle[] = " ANSI Violations ";
dialog ansiDialog = { DIALOG_SHAPE(ansiWindowTitle, 50, 10),
	&ansiOk, 5, ansiControls };

/* ---- its button More... */
static char caseBypassesInitializationLocalText[] = "~Case bypasses initialization of a local variable    ";
static char gotoBypassesInitializationLocalText[] = "~Goto bypasses initialization of a local variable    ";
static char untypedBitFieldAssumedText[] = "~Untyped bit field assumed signed int                ";
static char identDeclaredBothExternalText[] = "'ident' declared as both e~xternal and static        ";
static char declareIdentPriorUseText[] = "~Declare 'ident' prior to use in prototype           ";
static char divisionByZeroText[] = "Division by ~zero                                    ";
static char initializingIdentWithIdentText[] = "~Initializing 'ident' with 'ident'                   ";
static char thisInitializationOnlyPartiallyText[] = "This initialization is only ~partially bracketed     ";
static checkBox moreAnsiBoxes[] = {
	{ { 3, 2, 0, HC_WARN_BCS, hintWarnBcs }, caseBypassesInitializationLocalText,
	  WARNING(WARN_BCS), 1, 1, 0, 7, 1, 7, 1 },
	{ { 3, 3, 0, HC_WARN_BGT, hintWarnBgt }, gotoBypassesInitializationLocalText,
	  WARNING(WARN_BGT), 1, 1, 0, 0, 2, 0, 2 },
	{ { 3, 4, 0, HC_WARN_BFS, hintWarnBfs }, untypedBitFieldAssumedText,
	  WARNING(WARN_BFS), 1, 1, 0, 1, 3, 1, 3 },
	{ { 3, 5, 0, HC_WARN_EXT, hintWarnExt }, identDeclaredBothExternalText,
	  WARNING(WARN_EXT), 1, 1, 0, 2, 4, 2, 4 },
	{ { 3, 6, 0, HC_WARN_DPU, hintWarnDpu }, declareIdentPriorUseText,
	  WARNING(WARN_DPU), 1, 1, 0, 3, 5, 3, 5 },
	{ { 3, 7, 0, HC_WARN_ZDI, hintWarnZdi }, divisionByZeroText,
	  WARNING(WARN_ZDI), 1, 1, 0, 4, 6, 4, 6 },
	{ { 3, 8, 0, HC_WARN_BEI, hintWarnBei }, initializingIdentWithIdentText,
	  WARNING(WARN_BEI), 1, 1, 0, 5, 7, 5, 7 },
	{ { 3, 9, 0, HC_WARN_PIN, hintWarnPin }, thisInitializationOnlyPartiallyText,
	  WARNING(WARN_PIN), 1, 1, 0, 6, 0, 6, 0 }
};
static checkGroup moreAnsiChecks = { 0, 8, moreAnsiBoxes, 0 };
static button moreAnsiOk = { { 27, 11, 0, HC_OK, hintOk }, okText, pressedOk };
static button moreAnsiCancel = { { 39, 11, 0, HC_CANCEL, hintCancel }, cancelText, pressedCancel };
static button moreAnsiHelp = { { 51, 11, 0, HC_MORE_ANSI_HELP, hintDialogHelp }, helpText, pressHelp };
static control moreAnsiControls[] = {
	{ CK_CHECKS, &moreAnsiChecks },
	{ CK_BUTTON, &moreAnsiOk },
	{ CK_BUTTON, &moreAnsiCancel },
	{ CK_BUTTON, &moreAnsiHelp }
};

static char moreAnsiWindowTitle[] = " More ANSI Violations ";
dialog moreAnsiDialog = { DIALOG_SHAPE(moreAnsiWindowTitle, 61, 14),
	&moreAnsiOk, 4, moreAnsiControls };

/* ---- C++ Warnings */
static char assignmentThisObsoleteText[] = "~Assignment to 'this' is obsolete                     ";
static char baseInitializationWithoutClassText[] = "~Base initialization without a class name             ";
static char functionsContainingIdentExpandedText[] = "Functions containing 'ident' are not e~xpanded inline ";
static char functionIdentShouldHaveText[] = "~Function 'ident' should have a prototype             ";
static char identBothStructureTagText[] = "'ident' is both a structure tag and a ~name           ";
static char temporaryUsedInitializeIdentText[] = "Temporary used to ~initialize 'ident'                 ";
static char temporaryUsedParameterIdentText[] = "~Temporary used for parameter 'ident'                 ";
static char constantMemberIdentInitializedText[] = "The constant ~member 'ident' is not initialized       ";
static char thisStyleFunctionDefinitionText[] = "This ~style of function definition is now obsolete    ";
static char useOverloadNowUnnecessaryText[] = "~Use of 'overload' is now unnecessary and obsolete    ";
static char obsoleteSyntaxUseColonColonText[] = "~Obsolete syntax; use '::' instead                    ";
static char assigningIdentToIdentText[] = "Assi~gning 'ident' to 'ident'                         ";
static char identHidesVirtualFunctionText[] = "'ident' ~hides virtual function 'ident'               ";
static char nonConstFunctionIdentText[] = "Non-const function 'ident' called for ~const object   ";
static checkBox cppWarningsBoxes[] = {
	{ { 3, 2, 0, HC_WARN_ATT, hintWarnAtt }, assignmentThisObsoleteText,
	  WARNING(WARN_ATT), 1, 1, 0, 13, 1, 13, 1 },
	{ { 3, 3, 0, HC_WARN_OBI, hintWarnObi }, baseInitializationWithoutClassText,
	  WARNING(WARN_OBI), 1, 1, 0, 0, 2, 0, 2 },
	{ { 3, 4, 0, HC_WARN_INL, hintWarnInl }, functionsContainingIdentExpandedText,
	  WARNING(WARN_INL), 1, 1, 0, 1, 3, 1, 3 },
	{ { 3, 5, 0, HC_WARN_BDF, hintWarnBdf }, functionIdentShouldHaveText,
	  WARNING(WARN_BDF), 1, 1, 0, 2, 4, 2, 4 },
	{ { 3, 6, 0, HC_WARN_SCP, hintWarnScp }, identBothStructureTagText,
	  WARNING(WARN_SCP), 1, 1, 0, 3, 5, 3, 5 },
	{ { 3, 7, 0, HC_WARN_LIN, hintWarnLin }, temporaryUsedInitializeIdentText,
	  WARNING(WARN_LIN), 1, 1, 0, 4, 6, 4, 6 },
	{ { 3, 8, 0, HC_WARN_LVC4, hintWarnLvc4 }, temporaryUsedParameterIdentText,
	  WARNING(WARN_LVC4), 1, 1, 0, 5, 7, 5, 7 },
	{ { 3, 9, 0, HC_WARN_NCI, hintWarnNci }, constantMemberIdentInitializedText,
	  WARNING(WARN_NCI), 1, 1, 0, 6, 8, 6, 8 },
	{ { 3, 10, 0, HC_WARN_OFP, hintWarnOfp }, thisStyleFunctionDefinitionText,
	  WARNING(WARN_OFP), 1, 1, 0, 7, 9, 7, 9 },
	{ { 3, 11, 0, HC_WARN_OVL, hintWarnOvl }, useOverloadNowUnnecessaryText,
	  WARNING(WARN_OVL), 1, 1, 0, 8, 10, 8, 10 },
	{ { 3, 12, 0, HC_WARN_OMF, hintWarnOmf }, obsoleteSyntaxUseColonColonText,
	  WARNING(WARN_OMF), 1, 1, 0, 9, 11, 9, 11 },
	{ { 3, 13, 0, HC_WARN_EAS, hintWarnEas }, assigningIdentToIdentText,
	  WARNING(WARN_EAS), 1, 1, 0, 10, 12, 10, 12 },
	{ { 3, 14, 0, HC_WARN_HID, hintWarnHid }, identHidesVirtualFunctionText,
	  WARNING(WARN_HID), 1, 1, 0, 11, 13, 11, 13 },
	{ { 3, 15, 0, HC_WARN_NCF, hintWarnNcf }, nonConstFunctionIdentText,
	  WARNING(WARN_NCF), 1, 1, 0, 12, 0, 12, 0 }
};
static checkGroup cppWarningsChecks = { 0, 14, cppWarningsBoxes, 0 };
static button cppWarningsOk = { { 26, 18, 0, HC_OK, hintOk }, okText, pressedOk };
static button cppWarningsCancel = { { 39, 18, 0, HC_CANCEL, hintCancel }, cancelText, pressedCancel };
static button cppWarningsHelp = { { 52, 18, 0, HC_CPP_WARNINGS_HELP, hintDialogHelp }, helpText, pressHelp };
static control cppWarningsControls[] = {
	{ CK_CHECKS, &cppWarningsChecks },
	{ CK_BUTTON, &cppWarningsOk },
	{ CK_BUTTON, &cppWarningsCancel },
	{ CK_BUTTON, &cppWarningsHelp }
};

static char cppWarningsWindowTitle[] = " C++ Warnings ";
dialog cppWarningsDialog = { DIALOG_SHAPE(cppWarningsWindowTitle, 62, 19),
	&cppWarningsOk, 4, cppWarningsControls };

/* ---- Frequent Errors */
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
static button frequentMore = { { 8, 10, 0, HC_FREQUENT_MORE, hintFrequentMore }, moreText, showMoreFrequentWarnings };
button frequentOk = { { 21, 10, 0, HC_OK, hintOk }, okText, pressedOk };
static button frequentCancel = { { 33, 10, 0, HC_CANCEL, hintCancel }, cancelText, pressedCancel };
static button frequentHelp = { { 45, 10, 0, HC_FREQUENT_HELP, hintDialogHelp }, helpText, pressHelp };
static control frequentControls[] = {
	{ CK_CHECKS, &frequentChecks },
	{ CK_BUTTON, &frequentMore },
	{ CK_BUTTON, &frequentOk },
	{ CK_BUTTON, &frequentCancel },
	{ CK_BUTTON, &frequentHelp }
};

static char frequentWindowTitle[] = " Frequent Errors ";
dialog frequentDialog = { DIALOG_SHAPE(frequentWindowTitle, 57, 11),
	&frequentOk, 5, frequentControls };

/* ---- its button More... */
static char superfluousAndWithFunctionText[] = "~Superfluous & with function                            ";
static char identDeclaredButNeverText[] = "'ident' declared but ~never used                        ";
static char ambiguousOperatorsNeedParenthesesText[] = "~Ambiguous operators need parentheses                   ";
static char structurePassedByValueText[] = "Structure ~passed by value                              ";
static char noDeclarationFunctionIdentText[] = "No ~declaration for function 'ident'                    ";
static char callFunctionNoPrototypeText[] = "~Call to function with no prototype                     ";
static char restartingCompileUsingAssemblyText[] = "~Restarting compile using assembly                      ";
static char unknownAssemblerInstructionText[] = "~Unknown assembler instruction                          ";
static char functionDefinitionCannotTypedefedText[] = "~Function definition cannot be a typedef'ed declaration ";
static char illFormedPragmaText[] = "~Ill formed pragma                                      ";
static char arrayVariableIdentNearText[] = "Array ~variable 'ident' is near                         ";
static checkBox moreFrequentBoxes[] = {
	{ { 3, 2, 0, HC_WARN_AMP, hintWarnAmp }, superfluousAndWithFunctionText,
	  WARNING(WARN_AMP), 1, 1, 0, 10, 1, 10, 1 },
	{ { 3, 3, 0, HC_WARN_USE, hintWarnUse }, identDeclaredButNeverText,
	  WARNING(WARN_USE), 1, 1, 0, 0, 2, 0, 2 },
	{ { 3, 4, 0, HC_WARN_AMB, hintWarnAmb }, ambiguousOperatorsNeedParenthesesText,
	  WARNING(WARN_AMB), 1, 1, 0, 1, 3, 1, 3 },
	{ { 3, 5, 0, HC_WARN_STV, hintWarnStv }, structurePassedByValueText,
	  WARNING(WARN_STV), 1, 1, 0, 2, 4, 2, 4 },
	{ { 3, 6, 0, HC_WARN_NOD, hintWarnNod }, noDeclarationFunctionIdentText,
	  WARNING(WARN_NOD), 1, 1, 0, 3, 5, 3, 5 },
	{ { 3, 7, 0, HC_WARN_PRO2, hintWarnPro2 }, callFunctionNoPrototypeText,
	  WARNING(WARN_PRO2), 1, 1, 0, 4, 6, 4, 6 },
	{ { 3, 8, 0, HC_WARN_ASC, hintWarnAsc }, restartingCompileUsingAssemblyText,
	  WARNING(WARN_ASC), 1, 1, 0, 5, 7, 5, 7 },
	{ { 3, 9, 0, HC_WARN_ASM, hintWarnAsm }, unknownAssemblerInstructionText,
	  WARNING(WARN_ASM), 1, 1, 0, 6, 8, 6, 8 },
	{ { 3, 10, 0, HC_WARN_FDT, hintWarnFdt }, functionDefinitionCannotTypedefedText,
	  WARNING(WARN_FDT), 1, 1, 0, 7, 9, 7, 9 },
	{ { 3, 11, 0, HC_WARN_ILL, hintWarnIll }, illFormedPragmaText,
	  WARNING(WARN_ILL), 1, 1, 0, 8, 10, 8, 10 },
	{ { 3, 12, 0, HC_WARN_IAS, hintWarnIas }, arrayVariableIdentNearText,
	  WARNING(WARN_IAS), 1, 1, 0, 9, 0, 9, 0 }
};
static checkGroup moreFrequentChecks = { 0, 11, moreFrequentBoxes, 0 };
static button moreFrequentOk = { { 30, 14, 0, HC_OK, hintOk }, okText, pressedOk };
static button moreFrequentCancel = { { 42, 14, 0, HC_CANCEL, hintCancel }, cancelText, pressedCancel };
static button moreFrequentHelp = { { 54, 14, 0, HC_MORE_FREQUENT_HELP, hintDialogHelp }, helpText, pressHelp };
static control moreFrequentControls[] = {
	{ CK_CHECKS, &moreFrequentChecks },
	{ CK_BUTTON, &moreFrequentOk },
	{ CK_BUTTON, &moreFrequentCancel },
	{ CK_BUTTON, &moreFrequentHelp }
};

static char moreFrequentWindowTitle[] = " More Frequent Errors ";
dialog moreFrequentDialog = { DIALOG_SHAPE(moreFrequentWindowTitle, 64, 15),
	&moreFrequentOk, 4, moreFrequentControls };

#endif
