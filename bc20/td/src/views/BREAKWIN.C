/* target: ovr120 */
/* tdw: seg018_0000 */
/* td286: seg057 */
/* td286 bc30: seg061 */
/* opts: -mm -O -d -Y -Z */
/* also target: ovr121 */
/* BREAKWIN.C: the Breakpoints window, and the dialog "Breakpoint options". The functions of the window's panes are in an
   overlay of their own */
#include "DIALOG.H"
#include "COMMANDS.H"
#include "ASK.H"
#include "LOGWIN.H"
#include "EXPR.H"
#include "OVERLAYS.H"
#include "HWBREAK.H"
#include "BREAKWIN.H"
#include "WATCHES.H"
#include "INSPECT.H"
#include "CPUWIN.H"
#include "MODWIN.H"
#include "STACKWIN.H"
#include "CONFIG.H"
#include "TEXTS.H"
#include "HINTTEXT.H"

static list *conditionTyped;			/* what was typed into the dialog before */
static list *actionHistory;
breakpoint draft;

#define DETAILS_PANE	2		/* the first one is the list */
#define NARROWER	3		/* the list gets this part of the width */
#define BREAKPOINTS_HELP	BY_VERSION(157, 159)

signed char showsDraft = DRAFT_OFF;
char alwaysText[] = "Always";

void far addBreakpointDialog(void);
int far removeThisBreak(window *w);
int far removeAllBreakpoints(window *w);
int far inspectBreakpoint(window *w);
extern menuItem breakpointCommands[];
menu breakpointMenu = { breakpointCommands, 0, 0, 0, ML_FIRST, 'A' - '@' };
menuItem breakpointCommands[] = {
	{ "Set options", 'S', (menuCommand)editBreakpointOptions, 0, MF_ASKS, BY_VERSION(556, 566), 0, 0, MI_CLOSES, HT_BREAK_OPTIONS },
#ifndef TDW
	{ "Hardware options", 'H', (menuCommand)setHardwareOptions, 0, MF_ASKS, BY_VERSION(557, 567), 0, 1, MI_CLOSES, HT_HARDWARE_OPTIONS },
#endif
	{ "Add", 'A', (menuCommand)addBreakpointDialog, 0, MF_ASKS, BY_VERSION(173, 175), 0, 0, MI_CLOSES, HT_BREAK_ADD },
	{ removeText, 'R', removeThisBreak, 0, 0, BY_VERSION(174, 176), 0, 0, MI_CLOSES, HT_BREAK_REMOVE },
	{ deleteAllText, 'D', removeAllBreakpoints, 0, 0, BY_VERSION(175, 177), 0, 0, MI_CLOSES, HT_BREAK_DELETE_ALL },
	{ inspectText, 'I', inspectBreakpoint, 0, 0, BY_VERSION(315, 317), 0, 0, MI_CLOSES, HT_BREAK_INSPECT },
	{ 0 }
};
#ifndef TDW
#define HARDWARE_COMMAND	1
#endif

/* writes "At PLACE EXPRESSION = VALUE" to the log.
   bug (read, not run): there is room for 127 characters, but the name of the place, the expression and the value can each
   have 80 */
void far pascal logAction(breakpoint *b)
{
	char line[128];
	char text[82];

	symbolicAddress(&programCounter, text, b->nameKind);
	sprintf(line, "At %s", text);
	if (*b->action.text) {
		savedAsString(b->action.code, b->action.steps, b->action.types, b->action.typeCount, text, b->format);
		sprintf(line + strlen(line), " %s = %s", b->action.text, text);
	}
	recordLine(line);
}

/* ---- the second pane: what the selected breakpoint does */

char *actionTexts[] = { breakpointWord, "Execute \"%s\"", "Log \"%s\"", "Call", "Return" };	/* by BA_. No action
							   uses the last two */
char *conditionTexts[] = { alwaysText, "Data changed \"%s\" @%s, %d bytes", "Expression true \"%s\"", 0, "Not set" };	/* BC_ */
char *enabledTexts[] = { "Enabled", "Disabled" };

paneType detailsPane = { describeBreakpoint };
paneType breakpointsPane = { drawBreakpoints, breakpointKey, allowBreakpointClicks, markSelectedBreakpoint, &breakpointMenu,
	BREAKPOINTS_HELP };
place leastBreakpoints = { 30, 7 }, breakpointsSize = { 50, 7 };
void far splitBreakpointPane(window *w);
void far breaksClosed(window *w);
windowType breakpointsWindow = { &leastBreakpoints, SET_OTHER, WB_SINGLE, splitBreakpointPane, breaksClosed, W_BREAKPOINTS,
	sizeof(listPane *), BREAKPOINTS_HELP };

breakpoint * far pascal selectedBreakpoint(window *w)
{
	return breakpointNumbered((*(listPane **)w->data)->line);
}

void far breaksClosed(window *w)
{
	listPane **l;

	if (w && (l = w->data) != 0)
		dispose(*l);
}

#ifndef TDW
#pragma codeseg BRKPANES_TEXT
#endif
/* describes the breakpoint, or `draft' while the dialog for hardware breakpoints is at work.
   bug (read, not run): a line of it is made in 100 bytes, but "Data changed" with an expression of 80 characters can have 117 */
void far describeBreakpoint(window *w)
{
	breakpoint *selected;
	char text[100];

	selectPane(w, DETAILS_PANE);
	w->attribute = w->colours->text | w->colours->background;
	clearInside(w);
	if ((selected = selectedBreakpoint(w)) != 0) {
		char where[10];
		place at;
		breakpoint *b;

		b = showsDraft != DRAFT_OFF ? &draft : selected;
		WHOLE(at) = 1;
		sprintf(text, actionTexts[b->actionKind], b->action.text);
		putText(w, &at, text);
		at.row++;
#ifndef TDW
		if (b->condition == BC_HARDWARE || showsDraft != DRAFT_OFF) {
			sprintf(text, "Hardware %s", accessTexts[b->when.hardware.access]);
			putText(w, &at, text);
			at.row++;
			sprintf(text, "Addr: %s %s", matchTexts[b->when.hardware.address.match],
				b->when.hardware.address.match == HM_ANY ? noText : b->when.hardware.addressText);
			putText(w, &at, text);
			at.row++;
			sprintf(text, "Data: %s %s", matchTexts[b->when.hardware.data.match],
				b->when.hardware.data.match == HM_ANY ? noText : b->when.hardware.dataText);
			if (b->condition != BC_HARDWARE) {
				putText(w, &at, text);
				at.row++;
			}
		}
#endif
		if (b->condition != BC_HARDWARE) {
			if (b->condition == BC_CHANGED) {
				if (b->when.memory.where < BW_REGISTER)
					sprintf(where, "%.4x:%.4x", b->when.memory.at.segment, b->when.memory.at.offset);
				else
					strcpy(where, registerText);
			} else
				where[0] = 0;
			sprintf(text, conditionTexts[b->condition], b->when.test.text, where, b->when.memory.size);
		}
		putText(w, &at, text);
		if (b->passCount > 1) {
			at.row++;
			sprintf(text, "After %d times", b->passCount);
			putText(w, &at, text);
		}
		at.row++;
		putText(w, &at, enabledTexts[b->disabled]);
	}
	showLines(w);
}

void far pascal drawDetails(window *w)
{
	describeBreakpoint(w);
	selectPane(w, 1);
}

/* ---- the first pane: the list */

int far breakpointKey(window *w, int key)
{
	listPane **l = w->data;
	int answer;

	answer = 1;
	if (isDeleteKey(key))
		removeThisBreak(w);
	else if (key == K_ENTER)
		inspectBreakpoint(w);
	else {
		answer = listKey(w, *l, key);
		drawDetails(w);
		listKey(w, *l, K_INS);		/* no key of a list: only draws the line that is selected now */
	}
	return answer;
}

void far drawBreakpoints(window *w, int what)
{
	listPane **l = w->data;

	selectPane(w, 1);
	if (what == PS_LEAVE)
		(*l)->marked = (*l)->line;
	else if (what == PS_ENTER)
		(*l)->marked = 0;
	showList(w, *l, what);
}

int far markSelectedBreakpoint(window *w, int what)
{
	int before;
	int answer;
	listPane **l = w->data;

	before = (*l)->line;
	answer = markCurrentItem(w, *l, what, 0);
	if ((*l)->line != before)
		drawDetails(w);
	return answer;
}

int far allowBreakpointClicks(void)
{
	return 1;
}
#ifndef TDW
#pragma codeseg
#endif

/* ---- the window */

void far splitBreakpointPane(window *w)
{
	int width;

	width = insideWidth(w) / NARROWER;
	addPane(w, 1, (place *)&width, &detailsPane);
	addPane(w, 0, 0, &breakpointsPane);
}

static void near pascal redrawPanes(window *w)
{
	drawBreakpoints(w, PS_DRAW);
	drawDetails(w);
	drawBreakpoints(w, PS_ENTER);
}

static void near pascal selectNumber(window *w, int n)
{
	listPane *l = *(listPane **)w->data;

	selectPane(w, 1);
	changeOfKind(w, W_BREAKPOINTS);
	highlightALine(l, n);
	listKey(w, l, K_INS);
	drawDetails(w);
}

int far pascal openBreakpointWindow(int n, place *size)
{
	rectangle frame;
	place *wanted;
	window *w;

	if (!showKind(W_BREAKPOINTS)) {
		wanted = size ? size : &breakpointsSize;
		placeAtCursor(&frame, wanted);
		if ((w = buildWindow(&frame, &breakpointsWindow)) != 0) {
			listPane **l;

#ifndef TDW
			if (useRemote)
				breakpointMenu.items[HARDWARE_COMMAND].flags |= MF_DISABLED;
#endif
			redraw = 1;
			l = w->data;
			if ((*l = buildListPane((lineFormatter)breakpointText, breakpointList(), LP_LIST)) == 0)
				return noRoomForWindow(w);
			selectNumber(w, n);
			setCurrentTitle(w, breakpointsTitle);
			addWindow(w);
			changePane(w, 1);
		} else
			return 0;
	} else {
		drawBreakpoints(frontWindow, PS_LEAVE);
		selectNumber(frontWindow, n);
	}
	return 1;
}

void far showBreakpointList(void)
{
	address at;
	int n;

	scopeOfNames(&at);
	if ((n = breakpointAt(&at)) == 0)
		n = 1;
	openBreakpointWindow(n, 0);
}

int far removeThisBreak(window *w)
{
	breakpoint *b;

	b = selectedBreakpoint(w);
	if (b) {
		clearBreakpoint(&b->at);
		showBreakpoints();
		redrawPanes(w);
	} else
		shortBeep();
	return 1;
}

int far removeAllBreakpoints(window *w)
{
	clearAllBreakpoints();
	redrawPanes(w);
	return 1;
}

int far pascal addressOfCurrentEntry(window *w, address *to)
{
	breakpoint *b;

	b = selectedBreakpoint(w);
	if (b && !b->isGlobal) {
		*to = b->at;
		return 1;
	}
	return 0;
}

int far inspectBreakpoint(window *w)
{
	address at;

	if (addressOfCurrentEntry(w, &at))
		showCode(&at, 0);
	else
		shortBeep();
	return 1;
}

/* ---- the texts of the dialog become parts of a breakpoint. All dispose of TEXT, or keep it; 0 when it is wrong */

/* for BA_EXECUTE and BA_LOG */
static int near pascal setAction(char *text, breakpoint *b)
{
	char *copy;
	void *code;
	typeBuffer *types;
	int done;
	char *format;

	format = lastComma(text);
	copy = copyText(text);
	types = 0;
	done = 0;
	if (format)
		format[-1] = 0;
	if ((code = keepExpression(text, &b->action.steps, &types, &b->action.typeCount, b->isGlobal ? 0 : &b->at)) != 0) {
		setExpression(&b->action, copy, code, types);
		b->format = copyText(format);
		done = 1;
	} else
		dispose(copy);
	dispose(text);
	return done;
}

#define MOST_BYTES	255

int far breakOnMemory(char *text, breakpoint *b)
{
	address at;
	int count;
	int size;
	int where;

	{					/* match: the block gives TYPED a register */
		char *typed = text;

		where = 0;
		if ((size = nextAddress(&text, &at, programDs, &where)) != 0) {
			char *contents;

			if (text && *text) {
				unsigned long number;
				char *behind;

				if (!readNumber(behind = copyText(text), &number))
					goto wrong;
				count = number;
			} else
				count = 1;
			if (where > BW_MEMORY)
				count = 1;
			if ((unsigned long)(unsigned)count * (unsigned)size < MOST_BYTES)
				count *= size;
			else
				count = MOST_BYTES;
			if ((contents = newZeroed(count)) != 0) {
				dropHardware(b);
				dispose(b->when.memory.contents);
				setExpression(&b->when.memory.what, typed, 0, 0);
				b->when.memory.contents = contents;
				b->when.memory.size = count;
				b->condition = BC_CHANGED;
				b->when.memory.at = at;
				b->when.memory.where = where;
				keepContents(b);
				if (b->when.memory.where < BW_REGISTER)
					useHardware(b);
				return 1;
			}
		}
wrong:
		dispose(typed);
	}
	return 0;
}

int far setConditionTrue(char *text, breakpoint *b)
{
	typeBuffer *types;
	void *code;

	types = 0;
	code = keepExpression(text, &b->when.test.steps, &types, &b->when.test.typeCount, b->isGlobal ? 0 : &b->at);
	if (code) {
		dropHardware(b);
		setExpression(&b->when.test, text, code, types);
		b->condition = BC_TRUE;
		return 1;
	}
	dispose(text);
	return 0;
}

static void near pascal takeBack(breakpoint *b)
{
	clearBreakpoint(&b->at);
	redraw = 1;
	showBreakpoints();
	updateScreen(0);
}

void far pascal codeAtHere(address *to)
{
	to->offset = to->segment = 0;
	if (frontWindow)
		switch (frontWindow->kind) {
		case W_CPU:
			instructionAddress(frontWindow, to);
			codeToStubSegment(to);
			break;
		case W_MODULE:
			if (!codeAtCursor(frontWindow, to))
				to->offset = to->segment = 0;
			break;
		case W_VARIABLES:
			hasFunctionLine(frontWindow, to);
			break;
		case W_STACK:
			placeOfCall(frontWindow, to);
		}
}

/* ---- the dialog */

typedef struct {
	breakpoint *b;			/* for a new one this is only a model */
	char isNew;
} request;

extern dialogItem optionsItems[];
dialog optionsDialog = { { 0, 0 }, { 59, 15 }, 1, 0, 1, 0, "Breakpoint options", optionsItems };
dialogItem optionsItems[] = {
	{ DI_INPUT, { 2, 0 }, { 28, 1 }, DF_STOP | DF_GROUP, "Address", 'A', { 0 }, BY_VERSION(177, 179), HT_BREAK_ADDRESS },
	{ DI_CHECK, { 34, 1 }, { 0, 0 }, DF_STOP | DF_GROUP, "Global ", 'G', { 0 }, BY_VERSION(354, 365), HT_BREAK_ADD_GLOBAL },
	{ DI_TEXT, { 1, 3 }, { 20, 3 }, BOX, "Action" },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, DF_STOP | DF_GROUP, "Break", 'B', { 0 }, BY_VERSION(178, 180), HT_BREAK_ACTION },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, "Execute", 'E', { 0 }, BY_VERSION(178, 180), HT_BREAK_ACTION },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, logTitle, 'L', { 0 }, BY_VERSION(178, 180), HT_BREAK_ACTION },
	{ DI_INPUT, { 2, 9 }, { 18, 1 }, DF_STOP | DF_GROUP, "Action expression", 't', { &actionHistory }, BY_VERSION(159, 161), HT_BREAK_EXECUTE },
#ifdef TDW
	{ DI_TEXT, { 24, 3 }, { 21, 3 }, BOX, "Condition" },
#else
	{ DI_TEXT, { 24, 3 }, { 21, 4 }, BOX, "Condition" },
#endif
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, DF_STOP | DF_GROUP, alwaysText, 'w', { 0 }, BY_VERSION(179, 181), HT_BREAK_CONDITION },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, "Changed memory", 'C', { 0 }, BY_VERSION(179, 181), HT_BREAK_CONDITION },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, "Expression true", 'r', { 0 }, BY_VERSION(179, 181), HT_BREAK_CONDITION },
#ifndef TDW
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, "Hardware", 'H', { 0 }, BY_VERSION(179, 181), HT_BREAK_CONDITION },
#endif
	{ DI_INPUT, { 25, 9 }, { 23, 1 }, DF_STOP | DF_GROUP, "Condition expression", 'n', { &conditionTyped }, BY_VERSION(160, 162), HT_BREAK_EXPRESSION },
	{ DI_INPUT, { 2, 12 }, { 18, 1 }, DF_STOP | DF_GROUP, "Pass count", 'P', { 0 }, BY_VERSION(176, 178), HT_BREAK_PASS_COUNT },
	{ DI_CHECK, { 25, 13 }, { 0, 0 }, DF_STOP | DF_GROUP, "Breakpoint disabled ", 'd', { 0 }, BY_VERSION(381, 392), HT_BREAK_DISABLED },
	{ DI_BUTTON, { 49, 1 }, { 6, 0 }, DF_DEFAULT | DF_AT_START | DF_STOP | DF_GROUP, okText, 'k', { 0 }, HELP_OK, HT_OK },
	{ DI_BUTTON, { 49, 4 }, { 6, 0 }, DF_CANCEL | DF_STOP | DF_GROUP, cancelText, 0, { 0 }, HELP_CANCEL, HT_CANCEL },
	{ DI_BUTTON, { 49, 7 }, { 6, 0 }, DF_HELP | DF_STOP | DF_GROUP, helpTitle, 0, { 0 }, BY_VERSION(556, 566), HT_HELP },
	{ DI_END }
};
#define ITEM_ADDRESS	0
#define ITEM_GLOBAL	1
#define ITEM_ACTIONS	3		/* three buttons, by BA_ */
#define ITEM_ACTION	6
#define ITEM_CONDITIONS	8		/* three or four, by BC_ */
#ifdef TDW
#define CONDITION_BUTTONS	3		/* no hardware breakpoints there */
#else
#define CONDITION_BUTTONS	4
#endif
#define ITEM_CONDITION	(ITEM_CONDITIONS + CONDITION_BUTTONS)
#define ITEM_PASS_COUNT	(ITEM_CONDITION + 1)
#define ITEM_DISABLED	(ITEM_CONDITION + 2)
#define ITEM_OK		(ITEM_CONDITION + 3)

/* which way the text for ITEM_ADDRESS was made */
#define MADE_FROM_BREAKPOINT	0
#define MADE_FROM_WINDOW	1
#define MADE_BY_MODULE		2

/* bugs (read, not run): DE_DONE compares the address that was typed with `text', which DE_PREPARE has filled in; but that
   was another call, and `text' is what lies on the stack now. And when a breakpoint is made a global one, b->isGlobal is
   read after the memory of B was given back */
int far breakpointAnswer(dialog *d, int item, int event, request *r, int key)
{
	char text[81];

	switch (event) {
	case DE_PREPARE:
#ifndef TDW
		if (useRemote)
			setItemOff(d, ITEM_CONDITIONS + BC_HARDWARE);
#endif
		switchBoxOn(d, ITEM_GLOBAL, r->b->isGlobal);
		if (r->isNew)
			d->first = ITEM_ADDRESS;
		else
			d->first = r->b->actionKind + ITEM_ACTIONS;
		if (!r->b->isGlobal) {
			int kind = r->b->nameKind;
			int made = MADE_FROM_BREAKPOINT;

			if (kind == NAME_ANY) {
				address at;
				char *name;

				if ((name = symbolNameInModule(frontWindow)) != 0) {
					strcpy(text, name);
					made = MADE_BY_MODULE;
					dispose(name);
				} else {
					codeAtHere(&at);
					r->b->at = at;
					kind = symbolicAddress(&at, text, NAME_ANY);
					made = MADE_FROM_WINDOW;
				}
			}
			if (made != MADE_BY_MODULE) {
				if (kind) {
					if (made == MADE_FROM_BREAKPOINT)
						symbolicAddress(&r->b->at, text, kind);
				} else if (r->b->at.segment == 0 && r->b->at.offset == 0)
					text[0] = 0;
				else
					putAddressAsText(&r->b->at, text);
			}
			refreshItem(d, ITEM_ADDRESS);
			setInputString(d, ITEM_ADDRESS, text, 0);
		} else {
			text[0] = 0;
			setInputString(d, ITEM_ADDRESS, text, DF_HIDDEN);
		}
		selectRadioButton(d, ITEM_ACTIONS, r->b->actionKind);
		if (r->b->actionKind)
			setInputString(d, ITEM_ACTION, r->b->action.text ? r->b->action.text : noText, 0);
		else
			setInputString(d, ITEM_ACTION, noText, DF_HIDDEN);
		enterNumber(d, ITEM_PASS_COUNT, r->b->passCount);
		switchBoxOn(d, ITEM_DISABLED, r->b->disabled);
		selectRadioButton(d, ITEM_CONDITIONS, r->b->condition & 3);	/* BC_NOT_SET: "Always" */
		if (r->b->condition == BC_TRUE || r->b->condition == BC_CHANGED)
			setInputString(d, ITEM_CONDITION, r->b->when.test.text ? r->b->when.test.text : noText, 0);
		else
			setInputString(d, ITEM_CONDITION, noText, DF_HIDDEN);
		break;
	case DE_CHANGED:
		switch (item) {
		case ITEM_ACTIONS + BA_BREAK:
			setItemOff(d, ITEM_ACTION);
			break;
		case ITEM_GLOBAL:
			if (isChecked(d, ITEM_GLOBAL))
				setItemOff(d, ITEM_ADDRESS);
			else
				refreshItem(d, ITEM_ADDRESS);
			break;
		case ITEM_ACTIONS + BA_EXECUTE:
		case ITEM_ACTIONS + BA_LOG:
			refreshItem(d, ITEM_ACTION);
			break;
		case ITEM_CONDITIONS + BC_ALWAYS:
#ifndef TDW					/* there "Always" leaves the line on */
		case ITEM_CONDITIONS + BC_HARDWARE:
			setItemOff(d, ITEM_CONDITION);
			break;
#endif
		case ITEM_CONDITIONS + BC_CHANGED:
		case ITEM_CONDITIONS + BC_TRUE:
			refreshItem(d, ITEM_CONDITION);
			break;
		}
		break;
	case DE_DONE:
		if (item == ITEM_OK) {
			address at;
			breakpoint *b = r->b;
			int isGlobal;
			int n = 0;
			int passCount;
			int disabled;
			int condition;
			int action;

			isGlobal = isChecked(d, ITEM_GLOBAL);
#ifndef TDW
			if (whichIsOn(d, ITEM_CONDITIONS) == BC_HARDWARE) {
				if (!hasHardware) {
					showMessage(&errors[NO_HARDWARE_DEBUGGING]);
					return GO_TO(ITEM_CONDITIONS + BC_HARDWARE);
				}
				if (!isGlobal) {
					showMessage(&errors[NOT_A_GLOBAL_ONE]);
					return GO_TO(ITEM_GLOBAL);
				}
			}
#endif
			if (isGlobal) {
				if (!r->isNew && !b->isGlobal) {
					clearBreakpoint(&b->at);
					redraw = 1;
					showBreakpoints();
				}
				if (r->isNew || !b->isGlobal)
					n = newGlobalBreakpoint();
				updateScreen(0);
			} else {
				char *typed;

				typed = itemText(d, ITEM_ADDRESS);
				if (r->isNew || strcmp(typed, text) || b->isGlobal) {
					if (evaluateAddress(typed, &at, programCs)) {
						toStubAddress(&at);
						if (r->isNew)
							n = setBreakpoint(&at);
						else {
							b->isGlobal = 0;
							b->at = at;
						}
					} else
						return GO_TO(ITEM_ADDRESS);
				} else
					dispose(typed);
			}
			if (r->isNew) {
				listPane *l;
				window *w;

				if (n == 0)
					return isGlobal ? GO_TO(ITEM_GLOBAL) : GO_TO(ITEM_ADDRESS);
				if ((w = findKind(W_BREAKPOINTS)) != 0) {
					l = *(listPane **)w->data;
					highlightALine(l, n);
					redraw = 1;
					changeOfKind(w, W_BREAKPOINTS);
					updateScreen(0);
				}
			}
			if (n)
				b = breakpointNumbered(n);
			if ((passCount = inputNumber(d, ITEM_PASS_COUNT)) < 1) {
				showMessage(&errors[BAD_PASS_COUNT]);
				if (r->isNew)
					takeBack(b);
				return GO_TO(ITEM_PASS_COUNT);
			}
			disabled = isChecked(d, ITEM_DISABLED);
			action = whichIsOn(d, ITEM_ACTIONS);
			condition = whichIsOn(d, ITEM_CONDITIONS);
			b->passCount = passCount;
			if (condition == BC_CHANGED && !breakOnMemory(itemText(d, ITEM_CONDITION), b)
				|| condition == BC_TRUE && !setConditionTrue(itemText(d, ITEM_CONDITION), b)) {
				setInputString(d, ITEM_CONDITION, 0, KEEP_TEXT);
				if (r->isNew)
					takeBack(b);
				return GO_TO(ITEM_CONDITION);
			}
			if ((action == BA_LOG || action == BA_EXECUTE) && !setAction(itemText(d, ITEM_ACTION), b)) {
				setInputString(d, ITEM_ACTION, 0, KEEP_TEXT);
				if (r->isNew)
					takeBack(b);
				return GO_TO(ITEM_ACTION);
			}
			b->disabled = disabled;
			b->actionKind = action;
			b->condition = condition;
			redraw = 1;
			showBreakpoints();
			updateScreen(0);
		}
		break;
	case DE_CLOSED:
		changeOfKind(frontWindow, W_BREAKPOINTS);
	}
	return 0;
}

int far editBreakpointOptions(void)
{
	request r;
	breakpoint *b;

	if ((b = selectedBreakpoint(frontWindow)) != 0) {
		r.isNew = 0;
		r.b = b;
		return runDialogBox((dialog *)&optionsDialog, (dialogHandler)breakpointAnswer, &r);
	}
	return 0;
}

void far changeBreakpointDialog(int n)
{
	request r;
	breakpoint model;
	breakpoint *b;

	if (n) {
		b = breakpointNumbered(n);
		if (!b->isGlobal && b->nameKind == NAME_ANY)
			b->nameKind = symbolicAddress(&b->at, scratch, NAME_ANY);
		model = *b;
	} else {
		setmem(&model, sizeof(breakpoint), 0);
		model.nameKind = NAME_ANY;
		model.passCount = 1;
	}
	r.isNew = 1;
	r.b = &model;
	runDialogBox((dialog *)&optionsDialog, (dialogHandler)breakpointAnswer, &r);
}

void far addBreakpointDialog(void)
{
	changeBreakpointDialog(0);
}
