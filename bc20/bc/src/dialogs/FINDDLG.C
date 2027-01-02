/* target: ovr156 */
/* opts: -mm -p -Y -O -Z -d -y -zRFINDDLG_TEXT -zA@OVYDATA -zT@OVYDATA -zS */
/* in 3.0: 91 at 0000 */
/* opts in 3.0: -mm -zRFINDDLG_TEXT -zA@OVYDATA -zT@OVYDATA -zS */
/* FINDDLG.C: dialogs of the Search menu */
#include "DIALOG.H"
#include "HELPNUMS.H"
#include "HINTS.H"
#include "DLGVARS.H"
#include "DLGFUNCS.H"
#include "DIALOGS.H"

/* ---- Search|Go to line number */
static char enterNewLineNumberText[] = "~Enter New Line Number";
static caption enterNewLineNumberTitle = { 3, 2, 0, enterNewLineNumberText };
inputField enterNewLineNumberField = { { 25, 2, 8, HC_ENTER_NEW_LINE_NUMBER, hintEnterNewLineNumber },
	0, 0, 3, 0, IF_CAPITALS, &enterNewLineNumberTitle };
static button goToLineOk = { { 3, 4, 0, HC_OK, hintOk }, okText, okForLine };
static button goToLineCancel = { { 15, 4, 0, HC_CANCEL, hintCancel }, cancelText, pressedCancel };
static button goToLineHelp = { { 27, 4, 0, HC_GO_TO_LINE_HELP, hintDialogHelp }, helpText, pressHelp };
static control goToLineControls[] = {
	{ CK_INPUT, &enterNewLineNumberField },
	{ CK_BUTTON, &goToLineOk },
	{ CK_BUTTON, &goToLineCancel },
	{ CK_BUTTON, &goToLineHelp }
};

static char goToLineWindowTitle[] = " Go to Line Number ";
dialog goToLineDialog = { DIALOG_SHAPE(goToLineWindowTitle, 37, 5),
	&goToLineOk, 4, goToLineControls };

/* ---- texts of Search|Find and Search|Replace */
static char textToFindText[] = "~Text to Find";
static char optionsText[] = "Options                  ";
static char caseSensitiveText[] = "~Case-sensitive      ";
static char wholeWordsOnlyText[] = "~Whole words only    ";
static char regularExpressionText[] = "~Regular expression  ";

static char promptOnReplaceText[] = "~Prompt on replace   ";
static char directionText[] = "Direction             ";
static char forwardText[] = "Forwar~d          ";
static char backwardText[] = "~Backward         ";
static char scopeText[] = "Scope                    ";
static char globalText[] = "~Global              ";
static char selectedTextText[] = "~Selected text       ";
static char originText[] = "Origin                ";
static char fromCursorText[] = "~From cursor      ";
static char entireScopeText[] = "~Entire scope     ";

static char changeAllText[] = " Change ~All ";

/* ---- Search|Find */
static caption textToFindTitle = { 3, 2, 0, textToFindText };
inputField textToFindField = { { 16, 2, 33, HC_TEXT_TO_FIND, hintTextToFind },
	0, 0, 6, 0, IF_WORD | IF_BLANKS | IF_LITERAL, &textToFindTitle };
static caption optionsTitle = { 3, 4, 0, optionsText };
static checkBox findBoxes[] = {
	{ { 3, 5, 0, HC_CASE_SENSITIVE, hintCaseSensitive }, caseSensitiveText,
	  &findCase, 2, 0, 1, 2, 1, 2, 1 },
	{ { 3, 6, 0, HC_WHOLE_WORDS_ONLY, hintWholeWordsOnly }, wholeWordsOnlyText,
	  &onlyWholeWord, 2, 1, 0, 0, 2, 0, 2 },
	{ { 3, 7, 0, HC_REGULAR_EXPRESSION, hintRegularExpression }, regularExpressionText,
	  &findRegularExpression, 2, 1, 0, 1, 0, 1, 0 }
};
static checkGroup findChecks = { 0, 3, findBoxes, &optionsTitle };
static caption directionTitle = { 30, 4, 0, directionText };
static choice directionChoices[] = {
	{ { 30, 5, 0, HC_DIRECTION, hintForward }, forwardText, 0 },
	{ { 30, 6, 0, HC_DIRECTION, hintBackward }, backwardText, 1 }
};
static radioGroup directionGroup = { &findBack, 2, 2, directionChoices, &directionTitle };
static caption scopeTitle = { 3, 9, 0, scopeText };
static choice scopeChoices[] = {
	{ { 3, 10, 0, HC_SCOPE, hintGlobal }, globalText, 0 },
	{ { 3, 11, 0, HC_SCOPE, hintSelectedText }, selectedTextText, 1 }
};
static radioGroup scopeGroup = { &findWithinSelection, 2, 2, scopeChoices, &scopeTitle };
static caption originTitle = { 30, 9, 0, originText };
static choice originChoices[] = {
	{ { 30, 10, 0, HC_ORIGIN, hintFromCursor }, fromCursorText, 0 },
	{ { 30, 11, 0, HC_ORIGIN, hintEntireScope }, entireScopeText, 1 }
};
static radioGroup originGroup = { &searchFromBeginning, 2, 2, originChoices, &originTitle };
static button findOk = { { 20, 13, 0, HC_OK, hintOk }, okText, pressedOk };
static button findCancel = { { 31, 13, 0, HC_CANCEL, hintCancel }, cancelText, pressedCancel };
static button findHelp = { { 43, 13, 0, HC_FIND_HELP, hintDialogHelp }, helpText, pressHelp };
static control findControls[] = {
	{ CK_INPUT, &textToFindField },
	{ CK_CHECKS, &findChecks },
	{ CK_RADIO, &directionGroup },
	{ CK_RADIO, &scopeGroup },
	{ CK_RADIO, &originGroup },
	{ CK_BUTTON, &findOk },
	{ CK_BUTTON, &findCancel },
	{ CK_BUTTON, &findHelp }
};

#ifdef BC30
static char findWindowTitle[] = " Find Text ";
#else
static char findWindowTitle[] = " Find ";
#endif
dialog findDialog = { DIALOG_SHAPE(findWindowTitle, 53, 14),
	&findOk, 8, findControls };

#ifndef TC101
/* ---- the question at each text that Replace finds */
static char replaceThisOccurrenceText[] = "Replace this occurrence?";
static caption replaceThisOccurrenceTitle = { 4, 2, 25, replaceThisOccurrenceText };
static button replaceAskYes = { { 4, 4, 0, HC_YES, hintYes }, yesText, pressedOk };
static button replaceAskChangeAll = { { 16, 4, 0, HC_REPLACE_OK, hintReplaceAskChangeAll }, changeAllText, chosenTheRest };
static button replaceAskNo = { { 32, 4, 0, HC_NO, hintNo }, noText, skipThis };
static button replaceAskCancel = { { 44, 4, 0, HC_CANCEL, hintCancel }, cancelText, pressedCancel };
static control replaceAskControls[] = {
	{ CK_TEXT, &replaceThisOccurrenceTitle },
	{ CK_BUTTON, &replaceAskYes },
	{ CK_BUTTON, &replaceAskChangeAll },
	{ CK_BUTTON, &replaceAskNo },
	{ CK_BUTTON, &replaceAskCancel }
};

static char replaceAskWindowTitle[] = " Replace Prompt ";
dialog replaceAskDialog = { DIALOG_SHAPE(replaceAskWindowTitle, 53, 5),
	&replaceAskYes, 5, replaceAskControls };
#endif

/* ---- Search|Replace */
static char newTextText[] = "    ~New Text";
static caption newTextTitle = { 3, 4, 0, newTextText };
inputField newTextField = { { 16, 4, 33, HC_NEW_TEXT, hintNewText },
	0, 0, 6, 0, IF_WORD | IF_BLANKS | IF_LITERAL, &newTextTitle };
static caption replaceOptionsTitle = { 3, 6, 0, optionsText };
static checkBox replaceBoxes[] = {
	{ { 3, 7, 0, HC_CASE_SENSITIVE, hintCaseSensitive }, caseSensitiveText,
	  &findCase, 2, 0, 1, 3, 1, 3, 1 },
	{ { 3, 8, 0, HC_WHOLE_WORDS_ONLY, hintWholeWordsOnly }, wholeWordsOnlyText,
	  &onlyWholeWord, 2, 1, 0, 0, 2, 0, 2 },
	{ { 3, 9, 0, HC_REGULAR_EXPRESSION, hintRegularExpression }, regularExpressionText,
	  &findRegularExpression, 2, 1, 0, 1, 3, 1, 3 },
	{ { 3, 10, 0, HC_PROMPT_ON_REPLACE, hintPromptOnReplace }, promptOnReplaceText,
	  &confirmEveryChange, 2, 1, 0, 2, 0, 2, 0 }
};
static checkGroup replaceChecks = { 0, 4, replaceBoxes, &replaceOptionsTitle };
static caption replaceDirectionTitle = { 30, 6, 0, directionText };
static choice replaceDirectionChoices[] = {
	{ { 30, 7, 0, HC_DIRECTION, hintForward }, forwardText, 0 },
	{ { 30, 8, 0, HC_DIRECTION, hintBackward }, backwardText, 1 }
};
static radioGroup replaceDirectionGroup = { &findBack, 2, 2, replaceDirectionChoices, &replaceDirectionTitle };
static caption replaceScopeTitle = { 3, 12, 0, scopeText };
static choice replaceScopeChoices[] = {
	{ { 3, 13, 0, HC_SCOPE, hintGlobal }, globalText, 0 },
	{ { 3, 14, 0, HC_SCOPE, hintSelectedText }, selectedTextText, 1 }
};
static radioGroup replaceScopeGroup = { &findWithinSelection, 2, 2, replaceScopeChoices, &replaceScopeTitle };
static caption replaceOriginTitle = { 30, 12, 0, originText };
static choice replaceOriginChoices[] = {
	{ { 30, 13, 0, HC_ORIGIN, hintFromCursor }, fromCursorText, 0 },
	{ { 30, 14, 0, HC_ORIGIN, hintEntireScope }, entireScopeText, 1 }
};
static radioGroup replaceOriginGroup = { &searchFromBeginning, 2, 2, replaceOriginChoices, &replaceOriginTitle };
static button replaceOk = { { 3, 16, 0, HC_REPLACE_OK, hintReplaceOk }, okText, pressedReplaceOne };
static button replaceChangeAll = { { 15, 16, 0, HC_REPLACE_OK, hintReplaceChangeAll }, changeAllText, choseReplaceAll };
static button replaceCancel = { { 31, 16, 0, HC_CANCEL, hintCancel }, cancelText, pressedCancel };
static button replaceHelp = { { 43, 16, 0, HC_REPLACE_HELP, hintDialogHelp }, helpText, pressHelp };
static control replaceControls[] = {
	{ CK_INPUT, &textToFindField },
	{ CK_INPUT, &newTextField },
	{ CK_CHECKS, &replaceChecks },
	{ CK_RADIO, &replaceDirectionGroup },
	{ CK_RADIO, &replaceScopeGroup },
	{ CK_RADIO, &replaceOriginGroup },
	{ CK_BUTTON, &replaceOk },
	{ CK_BUTTON, &replaceChangeAll },
	{ CK_BUTTON, &replaceCancel },
	{ CK_BUTTON, &replaceHelp }
};

#ifdef BC30
static char replaceWindowTitle[] = " Replace Text ";
#else
static char replaceWindowTitle[] = " Replace ";
#endif
dialog replaceDialog = { DIALOG_SHAPE(replaceWindowTitle, 53, 17),
	&replaceOk, 10, replaceControls };

/* ---- Search|Locate function */
#ifdef BC30
static char functionNameText[] = "~Function Name               ";
#else
static char functionNameText[] = "~Function name               ";
#endif
static caption functionNameTitle = { 3, 2, 0, functionNameText };
inputField functionNameField = { { 3, 3, 28, HC_FUNCTION_NAME, hintFunctionName },
	0, 0, 3, 0, IF_WORD, &functionNameTitle };
static button locateOk = { { 3, 5, 0, HC_OK, hintOk }, okText, pressedOk };
static button locateCancel = { { 14, 5, 0, HC_CANCEL, hintCancel }, cancelText, pressedCancel };
static button locateHelp = { { 25, 5, 0, HC_LOCATE_HELP, hintDialogHelp }, helpText, pressHelp };
static control locateControls[] = {
	{ CK_INPUT, &functionNameField },
	{ CK_BUTTON, &locateOk },
	{ CK_BUTTON, &locateCancel },
	{ CK_BUTTON, &locateHelp }
};

static char locateWindowTitle[] = " Locate Function ";
dialog locateDialog = { DIALOG_SHAPE(locateWindowTitle, 35, 6),
	&locateOk, 4, locateControls };
