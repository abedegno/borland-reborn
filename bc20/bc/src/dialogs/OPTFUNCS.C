/* target: ovr123 */
/* opts: -mm -p -Y -O -Z -d -y */
/* in 3.0: 4 at 0000 */
/* OPTFUNCS.C: what the dialogs of Options do: Compiler Messages with its five dialogs of warnings, and the fields with a number */
#include "HANDLES.H"
#include "OPTIONS.H"
#include "LINKER.H"
#include "IDEMAIN.H"
#include "DIALOG.H"
#include "DIALOGS.H"
#include "INPUTLIN.H"
#include "DLGFUNCS.H"

extern unsigned char OPTION_ERROR_LIMIT;
extern unsigned char OPTION_WARNING_LIMIT;
extern unsigned char NAME_LIMIT;
extern unsigned FAR_DATA_THRESHOLD;

#define NOT_SAVED	(-1)
/* warningsOn as the dialog Compiler Messages found it: its check box changes the variable at once, to show the buttons grey */
static int warningsBefore = NOT_SAVED;

/* the check box in the control of our own */
#define BOX_OF(control)		(((ownControl far *)farAddress(control))->data)

/* ---- the buttons that open another dialog */
int pressedPortability(void)
{
	showDialog(&portabilityDialog);
	selectThisControl(&messagesOk);
	return 0;
}

int chosenAnsiWarningsButton(void)
{
	showDialog(&ansiDialog);
	selectThisControl(&messagesOk);
	return 0;
}

int chosenMoreAnsiButton(void)
{
	showDialog(&moreAnsiDialog);
	selectThisControl(&ansiOk);
	return 0;
}

int pressFrequentButton(void)
{
	showDialog(&frequentDialog);
	selectThisControl(&messagesOk);
	return 0;
}

int showMoreFrequentWarnings(void)
{
	showDialog(&moreFrequentDialog);
	selectThisControl(&frequentOk);
	return 0;
}

int pushedCppButton(void)
{
	showDialog(&cppWarningsDialog);
	selectThisControl(&messagesOk);
	return 0;
}

/* ---- Compiler Messages: without warnings the buttons to their dialogs are grey */
void enableControl(void far *record, int on)
{
	controlHead far *head;

	head = (controlHead far *)farAddress(record);
	if (on) head->state &= ~CS_GREY;
	else head->state |= CS_GREY;
}

void switchWarningButtons(register int on)
{
	if (warningsBefore == NOT_SAVED) warningsBefore = warningsOn;
	enableControl(&messagesPortability, on);
	enableControl(&messagesAnsiViolations, on);
	enableControl(&messagesCppWarnings, on);
	enableControl(&messagesFrequentErrors, on);
}

int hitsWarningCheck(void far *control, int column, int row)
{
	return (*controlHits[CK_CHECK])(BOX_OF(control), column, row);
}

int letterOfWarningsBox(void far *control, char key)
{
	int before = warningsOn;
	int found;

	found = (*controlLetters[CK_CHECK])(BOX_OF(control), key);
	if (warningsOn != before) paintControls();
	return found;
}

int enterWarningsBox(void far *control)
{
	int key;
	int before = warningsOn;

	key = (*controlRuns[CK_CHECK])(BOX_OF(control));
	if (warningsOn != before) paintControls();
	return key;
}

void paintWarnings(void far *control, int event)
{
	(*controlDraws[CK_CHECK])(BOX_OF(control), event);
	switchWarningButtons(warningsOn == 1);
}

int doneMessages(register int answer)
{
	if (answer == ANSWER_LEFT || answer == -1) warningsOn = warningsBefore;
	warningsBefore = NOT_SAVED;
	takeOptions();
	return answer;
}

/* ---- the fields with a number: a wrong one keeps the user in the field */
int acceptNameLengthValue(void far *field, int key, int event)
{
	if (!(event & CD_END)) return key;
	if (checkByteInField(&NAME_LIMIT, identifierText, 1, 32)) return key;
	return 0;
}

int checkErrorLimitSetting(void far *field, int key, int event)
{
	if (!(event & CD_END)) return key;
	if (checkByteInField(&OPTION_ERROR_LIMIT, errorsText, 0, 255)) return key;
	return 0;
}

int checkWarningLimitValue(void far *field, int key, int event)
{
	if (!(event & CD_END)) return key;
	if (checkByteInField(&OPTION_WARNING_LIMIT, warningsText, 0, 255)) return key;
	return 0;
}

#ifndef TC101
int checkFarThresholdText(void far *field, int key, int event)
{
	if (!(event & CD_END)) return key;
	if (checkWordInField(&FAR_DATA_THRESHOLD, farThresholdText, 0, 0xFFFF)) return key;
	return 0;
}

int checkCodePackSize(void far *field, int key, int event)
{
	if (!(event & CD_END)) return key;
	if (checkWordInField(&codePackSize, codePackSizeText, 0, 0xFFFF)) return key;
	return 0;
}

int checkSegmentAlignEntry(void far *field, int key, int event)
{
	if (!(event & CD_END)) return key;
	if (checkWordInField(&segmentAlign, segmentAlignText, 2, 0xFFFF)) return key;
	return 0;
}
#endif

/* ---- Code Generation */
int pressedMoreCodeGen(void)
{
	showDialog(&moreCodeDialog);
	selectThisControl(&codeGenOk);
	return 0;
}

#ifndef TC101
/* Entry/Exit Code and Linker */
int closeOptionsDialog(int answer)
{
	takeOptions();
	return answer;
}
#endif
