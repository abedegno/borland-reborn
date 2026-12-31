/* target: ovr097 */
/* tdw: seg039_0EB2 */
/* td286: seg050 */
/* td286 bc30: seg052 */
/* opts: -mm -O -d -Y -Z */
/* tdw bc30: seg051_0E94 */
/* td bc30: ovr099 */
/* HWDIALOG.C: the dialog "Hardware breakpoint options" */
#include "COMMANDS.H"
#include "ASK.H"
#include "HWBREAK.H"
#include "BREAKWIN.H"
#include "CONFIG.H"
#include "TEXTS.H"
#include "HINTTEXT.H"

/* the condition that the dialog works on, and its fields for the hardware */
#ifdef BC30
typedef struct {
	breakCondition *condition;
	breakpoint *b;
	int passCount;
} hardwareRequested;
#define CONDITION	r->condition
#define KIND		kind
#define HARDWARE	hardware
#else
#define CONDITION	b
#define KIND		condition
#define HARDWARE	u.hardware
#endif
#define DRAFT		draft.when.hardware

/* Windows gives no linear addresses: DRBREAK.C takes an address with its selector, and in the place of the last address a size */
#if defined(TDW) && defined(BC30)
#define SET_ADDRESS(low, at)	*(address *)&(low) = (at)
#else
#define SET_ADDRESS(low, at)	(low) = ((unsigned long)(at).segment << 4) + (at).offset
#endif

/* the texts that the user typed are kept in the new breakpoint while the old one still has its own */
static hardwareMatch *matchPointer;		/* the value of the text that is worked out now goes here ... */
static char **stringAt;			/* ... and the text here */
static char *addressAtStart;			/* the breakpoint's own when the dialog was opened */
static char *dataAtStart;

char aboveText[] = "Above";
char belowText[] = "Below";
char insideText[] = "Range";
char outsideText[] = "Not range";
char notAboveText[] = "Less or equal";
char notBelowText[] = "Greater or equal";
char equalText[] = "Equal";
char notEqualText[] = "Unequal";
char anyText[] = "Match all";
char readText[] = "Read memory";
char writeText[] = "Write memory";
char accessText[] = "Access memory";
char inputPortText[] = "Input I/O";
char outputPortText[] = "Output I/O";
char anyPortText[] = "Both I/O";
char fetchText[] = "Fetch instruction";
char *accessTexts[] = {			/* by HA_ */
	readText, writeText, accessText, inputPortText, outputPortText, anyPortText, fetchText
};
char *matchTexts[] = {			/* by HM_ */
	anyText, equalText, notEqualText, aboveText, belowText, notAboveText, notBelowText, insideText, outsideText
};

extern dialogItem hardwareItems[];
dialog hardwareDialog = { { 0, 0 }, { 75, 14 }, 1, 0, 1, 0, "Hardware breakpoint options", hardwareItems };
dialogItem hardwareItems[] = {
	{ DI_TEXT, { 1, 0 }, { 23, 7 }, BOX, "Cycle" },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, DF_STOP | DF_GROUP, readText, 'R', { 0 }, BY_VERSION(509, 519), HT_HARDWARE_CYCLE },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, writeText, 'W', { 0 }, BY_VERSION(509, 519), HT_HARDWARE_CYCLE },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, accessText, 'A', { 0 }, BY_VERSION(509, 519), HT_HARDWARE_CYCLE },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, inputPortText, 'I', { 0 }, BY_VERSION(509, 519), HT_HARDWARE_CYCLE },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, outputPortText, 'O', { 0 }, BY_VERSION(509, 519), HT_HARDWARE_CYCLE },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, anyPortText, 'B', { 0 }, BY_VERSION(509, 519), HT_HARDWARE_CYCLE },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, fetchText, 'F', { 0 }, BY_VERSION(509, 519), HT_HARDWARE_CYCLE },
	{ DI_TEXT, { 27, 0 }, { 21, 9 }, BOX, "Address match" },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, DF_STOP | DF_GROUP, anyText, 0, { 0 }, BY_VERSION(584, 598), HT_HARDWARE_ADDRESS_MATCH },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, equalText, 0, { 0 }, BY_VERSION(584, 598), HT_HARDWARE_ADDRESS_MATCH },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, notEqualText, 0, { 0 }, BY_VERSION(584, 598), HT_HARDWARE_ADDRESS_MATCH },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, aboveText, 0, { 0 }, BY_VERSION(584, 598), HT_HARDWARE_ADDRESS_MATCH },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, belowText, 0, { 0 }, BY_VERSION(584, 598), HT_HARDWARE_ADDRESS_MATCH },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, notAboveText, 0, { 0 }, BY_VERSION(584, 598), HT_HARDWARE_ADDRESS_MATCH },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, notBelowText, 0, { 0 }, BY_VERSION(584, 598), HT_HARDWARE_ADDRESS_MATCH },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, insideText, 0, { 0 }, BY_VERSION(584, 598), HT_HARDWARE_ADDRESS_MATCH },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, outsideText, 0, { 0 }, BY_VERSION(584, 598), HT_HARDWARE_ADDRESS_MATCH },
	{ DI_INPUT, { 28, 11 }, { 19, 1 }, DF_STOP | DF_GROUP, "Address value", 'v', INPUT_OF(0, PASTE_ANY), BY_VERSION(510, 520), HT_HARDWARE_ADDRESS },
	{ DI_TEXT, { 51, 0 }, { 21, 9 }, BOX, "Data match" },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, DF_STOP | DF_GROUP, anyText, 0, { 0 }, BY_VERSION(585, 599), HT_HARDWARE_DATA_MATCH },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, equalText, 0, { 0 }, BY_VERSION(585, 599), HT_HARDWARE_DATA_MATCH },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, notEqualText, 0, { 0 }, BY_VERSION(585, 599), HT_HARDWARE_DATA_MATCH },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, aboveText, 0, { 0 }, BY_VERSION(585, 599), HT_HARDWARE_DATA_MATCH },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, belowText, 0, { 0 }, BY_VERSION(585, 599), HT_HARDWARE_DATA_MATCH },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, notAboveText, 0, { 0 }, BY_VERSION(585, 599), HT_HARDWARE_DATA_MATCH },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, notBelowText, 0, { 0 }, BY_VERSION(585, 599), HT_HARDWARE_DATA_MATCH },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, insideText, 0, { 0 }, BY_VERSION(585, 599), HT_HARDWARE_DATA_MATCH },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, outsideText, 0, { 0 }, BY_VERSION(585, 599), HT_HARDWARE_DATA_MATCH },
	{ DI_INPUT, { 52, 11 }, { 19, 1 }, DF_STOP | DF_GROUP, "Data value", 'D', INPUT_OF(0, PASTE_ANY), BY_VERSION(511, 521), HT_HARDWARE_DATA },
	{ DI_BUTTON, { 2, 9 }, { 6, 0 }, DF_DEFAULT | DF_AT_START | DF_STOP | DF_GROUP, okText, BY_VERSION('k', 'K'), { 0 }, HELP_OK, HT_OK },
	{ DI_BUTTON, { 14, 9 }, { 0, 0 }, DF_CANCEL | DF_STOP | DF_GROUP, cancelText, 0, { 0 }, HELP_CANCEL, HT_CANCEL },
	{ DI_BUTTON, { 2, 11 }, { 6, 0 }, DF_HELP | DF_STOP | DF_GROUP, helpTitle, 0, { 0 }, BY_VERSION(508, 518), HT_HELP },
	{ DI_END }
};
#define ITEM_ACCESS	1		/* seven buttons, by HA_ */
#define ITEM_ADDRESSES	9		/* nine, by HM_ */
#define ITEM_ADDRESS	18
#define ITEM_DATA_MATCH	20		/* nine, by HM_ */
#define ITEM_DATA	29
#define ITEM_OK		30

/* give DRAFT to the driver, and make B the same; 0 when the driver does not take it.
   bug (read, not run): the driver answers HS_NO_MORE when it has no breakpoint left, but this looks for 2, a number that the
   driver does not give; so the user reads that this kind of breakpoint is not possible */
#ifdef BC30
static int far useDraft(breakpoint *of, breakCondition *b, int passCount)
{
	draft.KIND = BC_HARDWARE;
	useHardwareFor(of, &draft, passCount);
#else
static int near pascal useDraft(breakpoint *b)
{
	draft.KIND = BC_HARDWARE;
	useHardware(&draft);
#endif
	if (draft.HARDWARE < 0) {
		showMessage(&errors[draft.HARDWARE == -2 ? NO_MORE_HARDWARE : NOT_IN_HARDWARE]);
		if (addressAtStart != DRAFT.addressText) {
			dispose(DRAFT.addressText);
			DRAFT.addressText = addressAtStart;
		}
		if (dataAtStart != DRAFT.dataText) {
			dispose(DRAFT.dataText);
			DRAFT.dataText = dataAtStart;
		}
		return 0;
	}
	if (addressAtStart != DRAFT.addressText)
		dispose(addressAtStart);
	if (dataAtStart != DRAFT.dataText)
		dispose(dataAtStart);
	if (b->KIND != BC_HARDWARE)
		setExpression(&b->when.test, 0, 0, 0);
	*b = draft;
	showsDraft = DRAFT_OFF;
	return 1;
}

/* TEXT, a new block, is an address or a number for *matchPointer; 0 when it is wrong */
static int near pascal useValue(char *text)
{
	int where = 0;
	address at;
	char *typed = text;

	if (nextAddress(&text, &at, 0, &where)) {
		if (where > BW_MEMORY)
			showMessage(&errors[NOT_IN_MEMORY]);
		else {
			if (*stringAt != addressAtStart && *stringAt != dataAtStart)
				dispose(*stringAt);
			*stringAt = typed;
			SET_ADDRESS(matchPointer->low, at);
			showsDraft = DRAFT_ON;
			return 1;
		}
	}
	dispose(typed);
	return 0;
}

/* the same for HM_INSIDE and HM_OUTSIDE: "address, count".
   bug (read, not run): the text that *stringAt had before is not given back, as the second test of WHERE is never true */
static int near pascal useRange(char *text)
{
	int where = 0;
	long count = 1;
	int size;
	union {
		address at;
		unsigned long n;
	} u;

	{					/* match: the block gives COPY and NUMBER the registers */
		char *copy = copyText(text);
		char *number;

		if ((number = strchr(text, ',')) != 0) {
			*number++ = 0;
			number = copyText(number);
			if (!readNumber(number, &u.n)) {
				dispose(text);
				goto wrong;
			}
			count = u.n;
		}
		if ((size = placeAndSize(text, &u.at, 0, &where)) != 0) {
			if (where > BW_MEMORY)
				showMessage(&errors[NOT_IN_MEMORY]);
			else {
				if (where > BW_MEMORY && *stringAt != addressAtStart && *stringAt != dataAtStart)
					dispose(*stringAt);
				*stringAt = copy;
				SET_ADDRESS(matchPointer->low, u.at);
#if defined(TDW) && defined(BC30)
				matchPointer->high = count * (unsigned)size;
#else
				matchPointer->high = (unsigned long)matchPointer->low + count * (unsigned)size - 1;
#endif
				showsDraft = DRAFT_ON;
				return 1;
			}
		}
wrong:
		dispose(copy);
	}
	return 0;
}

/* bug (read, not run): showsDraft stays on when an address was right, something else wrong, and the user gives up then. The
   Breakpoints window describes DRAFT from there on, whichever breakpoint is selected */
#ifdef BC30
int far hardwareBreakAnswer(dialog *d, int item, int event, hardwareRequested *r, int key)
#else
int far hardwareBreakAnswer(dialog *d, int item, int event, breakpoint *b, int key)
#endif
{
	switch (event) {
	case DE_PREPARE:
		d->first = CONDITION->when.hardware.access + ITEM_ACCESS;
		selectRadioButton(d, ITEM_ACCESS, CONDITION->when.hardware.access);
		selectRadioButton(d, ITEM_ADDRESSES, CONDITION->when.hardware.address.match);
		if (CONDITION->when.hardware.address.match)
			setInputString(d, ITEM_ADDRESS, CONDITION->when.hardware.addressText ? CONDITION->when.hardware.addressText : noText, 0);
		else
			setInputString(d, ITEM_ADDRESS, noText, DF_HIDDEN);
		selectRadioButton(d, ITEM_DATA_MATCH, CONDITION->when.hardware.data.match);
		if (CONDITION->when.hardware.data.match)
			setInputString(d, ITEM_DATA, CONDITION->when.hardware.dataText ? CONDITION->when.hardware.dataText : noText, 0);
		else
			setInputString(d, ITEM_DATA, noText, DF_HIDDEN);
		break;
	case DE_CHANGED:
		switch (item) {
		case ITEM_ADDRESSES + HM_ANY:
		case ITEM_ADDRESSES + HM_EQUAL:
		case ITEM_ADDRESSES + HM_NOT_EQUAL:
		case ITEM_ADDRESSES + HM_ABOVE:
		case ITEM_ADDRESSES + HM_BELOW:
		case ITEM_ADDRESSES + HM_NOT_ABOVE:
		case ITEM_ADDRESSES + HM_NOT_BELOW:
		case ITEM_ADDRESSES + HM_INSIDE:
		case ITEM_ADDRESSES + HM_OUTSIDE:
			if (item == ITEM_ADDRESSES + HM_ANY)
				setItemOff(d, ITEM_ADDRESS);
			else
				refreshItem(d, ITEM_ADDRESS);
			break;
		case ITEM_DATA_MATCH + HM_ANY:
		case ITEM_DATA_MATCH + HM_EQUAL:
		case ITEM_DATA_MATCH + HM_NOT_EQUAL:
		case ITEM_DATA_MATCH + HM_ABOVE:
		case ITEM_DATA_MATCH + HM_BELOW:
		case ITEM_DATA_MATCH + HM_NOT_ABOVE:
		case ITEM_DATA_MATCH + HM_NOT_BELOW:
		case ITEM_DATA_MATCH + HM_INSIDE:
		case ITEM_DATA_MATCH + HM_OUTSIDE:
			if (item == ITEM_DATA_MATCH + HM_ANY)
				setItemOff(d, ITEM_DATA);
			else
				refreshItem(d, ITEM_DATA);
			break;
		}
		break;
	case DE_DONE:
		if (item == ITEM_OK) {
			int match;
			int right;
			char *text;

			draft = *CONDITION;
			DRAFT.access = whichIsOn(d, ITEM_ACCESS);
			addressAtStart = DRAFT.addressText;
			dataAtStart = DRAFT.dataText;
			match = DRAFT.address.match = whichIsOn(d, ITEM_ADDRESSES);
			if (match) {
				text = itemText(d, ITEM_ADDRESS);
				matchPointer = &DRAFT.address;
				stringAt = &DRAFT.addressText;
				if (match == HM_INSIDE || match == HM_OUTSIDE)
					right = useRange(text);
				else
					right = useValue(text);
				if (!right)
					return GO_TO(ITEM_ADDRESS);
			}
			match = DRAFT.data.match = whichIsOn(d, ITEM_DATA_MATCH);
			if (match) {
				text = itemText(d, ITEM_DATA);
				matchPointer = &DRAFT.data;
				stringAt = &DRAFT.dataText;
				if (match == HM_INSIDE || match == HM_OUTSIDE)
					right = useRange(text);
				else
					right = useValue(text);
				if (!right)
					return GO_TO(ITEM_DATA);
			}
#ifdef BC30
			if (!useDraft(r->b, r->condition, r->passCount))
#else
			if (!useDraft(b))
#endif
				return GO_TO(key);
			updateScreen(0);
		}
		break;
	case DE_CLOSED:
		changeOfKind(frontWindow, W_BREAKPOINTS);
	}
	return 0;
}

#ifdef BC30
int far setHardwareOptions(breakpoint *b, breakCondition *c, int passCount)
{
	hardwareRequested r;

#ifdef TD286				/* match: each compiler shows which way it was */
	if (!hasHardware) {
		showMessage(&errors[NO_HARDWARE_DEBUGGING]);
		return 0;
	}
	r.condition = c;
	r.b = b;
	r.passCount = passCount;
	return runDialogBox((dialog *)&hardwareDialog, (dialogHandler)hardwareBreakAnswer, &r);
#else
	if (!hasHardware)
		showMessage(&errors[NO_HARDWARE_DEBUGGING]);
	else {
		r.condition = c;
		r.b = b;
		r.passCount = passCount;
		return runDialogBox((dialog *)&hardwareDialog, (dialogHandler)hardwareBreakAnswer, &r);
	}
	return 0;
#endif
}

/* a new global breakpoint, with one rule and one condition */
void far addHardwareBreakpoint(void)
{
#ifndef TD286
	breakpoint *b;
	breakRule *rule;
	breakCondition *c;
	hardwareRequested r;
#else
	hardwareRequested r;
	breakpoint *b;
	breakRule *rule;
	breakCondition *c;
#endif

	if (!hasHardware)
		showMessage(&errors[NO_HARDWARE_DEBUGGING]);
	else {
		b = listItem(breakpointList(), newGlobalBreakpoint());
		rule = newZeroed(sizeof(breakRule));
		c = newZeroed(sizeof(breakCondition));
		if (b && rule && c) {
			addItem(b->rules = newList(1), rule);
			addItem(rule->conditions = newList(0), c);
			c->kind = BC_HARDWARE;
			r.condition = c;
			r.b = b;
			r.passCount = rule->passCount = 1;
			if (!runDialogBox((dialog *)&hardwareDialog, (dialogHandler)hardwareBreakAnswer, &r))
				clearBreakpoint(&b->at);
			else
				changeOfKind(frontWindow, W_BREAKPOINTS);
		}
	}
}
#else
int far setHardwareOptions(void)
{
	breakpoint *b;

	b = selectedBreakpoint(frontWindow);
	if (b) {
		if (!hasHardware)
			showMessage(&errors[NO_HARDWARE_DEBUGGING]);
		else if (!b->isGlobal || b->condition != BC_HARDWARE && b->condition != BC_NOT_SET)
			showMessage(&errors[NOT_A_GLOBAL_ONE]);
		else
			runDialogBox((dialog *)&hardwareDialog, (dialogHandler)hardwareBreakAnswer, b);
	}
	return 0;
}

void far addHardwareBreakpoint(void)
{
	breakpoint *b;

	if (!hasHardware)
		showMessage(&errors[NO_HARDWARE_DEBUGGING]);
	else {
		b = listItem(breakpointList(), newGlobalBreakpoint());
		if (b) {
			if (!runDialogBox((dialog *)&hardwareDialog, (dialogHandler)hardwareBreakAnswer, b))
				clearBreakpoint(&b->at);
			else
				changeOfKind(frontWindow, W_BREAKPOINTS);
		}
	}
}
#endif
