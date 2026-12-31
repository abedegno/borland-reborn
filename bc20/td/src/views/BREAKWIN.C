/* target: ovr120 */
/* tdw: seg018_0000 */
/* td286: seg057 */
/* td286 bc30: seg061 */
/* opts: -mm -O -d -Y -Z */
/* also target: ovr121 */
/* tdw bc30: seg021_0000 */
/* td bc30: ovr127 ovr128 */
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
#ifdef BC30
#include "CLIPBRD.H"
#include "BRKGROUP.H"
#endif

#if defined(BC30) && !defined(TD286)		/* match: the order of the variables */
static list *actionHistory;
static list *conditionTyped;
#else
static list *conditionTyped;			/* what was typed into the dialog before */
static list *actionHistory;
#endif
#ifdef BC30
static int before;				/* the item of the dialog for a rule that was the current one */
breakCondition draft;
#ifdef TD286
static
#endif
breakpoint draftOwner;				/* bug (read, not run): nothing fills it in, so it has no rule, and the window shows
						   "Always" while the dialog for hardware breakpoints is at work */
#else
breakpoint draft;
#endif

#define DETAILS_PANE	2		/* the first one is the list */
#define NARROWER	3		/* the list gets this part of the width */
#define BREAKPOINTS_HELP	BY_VERSION(157, 159)

signed char showsDraft = DRAFT_OFF;
char alwaysText[] = "Always";

void far addBreakpointDialog(void);
int far removeThisBreak(window *w);
int far removeAllBreakpoints(window *w);
int far inspectBreakpoint(window *w);
extern menuItem MENU_FAR breakpointCommands[];
menu MENU_FAR breakpointMenu = { breakpointCommands, 0, 0, 0, ML_FIRST, 'A' - '@' };
menuItem MENU_FAR breakpointCommands[] = {
	{ "Set options", 'S', (menuCommand)editBreakpointOptions, 0, MF_ASKS, BY_VERSION(556, 566), 0, 0, MI_CLOSES, HT_BREAK_OPTIONS },
#if !defined(TDW) && !defined(BC30)
	{ "Hardware options", 'H', (menuCommand)setHardwareOptions, 0, MF_ASKS, BY_VERSION(557, 567), 0, 1, MI_CLOSES, HT_HARDWARE_OPTIONS },
#endif
	{ "Add", 'A', (menuCommand)addBreakpointDialog, 0, MF_ASKS, BY_VERSION(173, 175), 0, 0, MI_CLOSES, HT_BREAK_ADD },
	{ removeText, 'R', removeThisBreak, 0, 0, BY_VERSION(174, 176), 0, 0, MI_CLOSES, HT_BREAK_REMOVE },
	{ deleteAllText, 'D', removeAllBreakpoints, 0, 0, BY_VERSION(175, 177), 0, 0, MI_CLOSES, HT_BREAK_DELETE_ALL },
	{ inspectText, 'I', inspectBreakpoint, 0, 0, BY_VERSION(315, 317), 0, 0, MI_CLOSES, HT_BREAK_INSPECT },
#ifdef BC30
	{ "Group", 'G', (menuCommand)askGroups, 0, MF_ASKS, 318, 0, 0, MI_CLOSES, HT_BREAK_GROUP },
#endif
	{ 0 }
};
#ifndef TDW
#define HARDWARE_COMMAND	1		/* bug (read, not run) of 3.0: that is "Add" now, so with a remote link nothing can be
						   added here */
#endif

/* writes "At PLACE EXPRESSION = VALUE" to the log.
   bug (read, not run): there is room for 127 characters, but the name of the place, the expression and the value can each
   have 80 */
#ifdef BC30
void far pascal logAction(breakpoint *b, breakAction *a)
{
	char line[128];
	char text[82];

	symbolicAddress(&programAt, text, b->nameKind);
	sprintf(line, "At %s", text);
	if (*a->what.text) {
		savedAsString(a->what.code, a->what.steps, a->what.types, a->what.typeCount, text, a->format);
		sprintf(line + strlen(line), " %s = %s", a->what.text, text);
	}
	recordLine(line);
}
#else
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
#endif

/* ---- the second pane: what the selected breakpoint does */

#ifdef BC30
char *actionTexts[] = { breakpointWord, "Execute \"%s\"", "Log \"%s\"", "Enable group %d", "Disable group %d", "Call", "Return" };
							/* by BA_. No action uses the last two */
#else
char *actionTexts[] = { breakpointWord, "Execute \"%s\"", "Log \"%s\"", "Call", "Return" };	/* by BA_. No action
							   uses the last two */
#endif
char *conditionTexts[] = { alwaysText, "Data changed \"%s\" @%s, %d bytes", "Expression true \"%s\"", 0, "Not set" };	/* BC_ */
char *enabledTexts[] = { "Enabled", "Disabled" };

#ifdef BC30
#ifndef TD286			/* match: the order of the entries */
int far copyBreakpoint(int n);
#endif
void far copyBreakpoints(window *w, int what);
#endif
paneType detailsPane = { describeBreakpoint };
paneType breakpointsPane = { drawBreakpoints, breakpointKey, BY_VERSION(allowBreakpointClicks, copyBreakpoints), markSelectedBreakpoint,
	&breakpointMenu, CLICK_AND_HELP(0, BREAKPOINTS_HELP) };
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
#if !defined(BC30) || !defined(TD286)
#pragma codeseg BRKPANES_TEXT
#endif
#endif
#ifdef BC30
void far actionLine(breakAction *a, char *to)
{
	int kind;

#ifndef TD286
	kind = a ? a->kind : BA_BREAK;
#else
	if (a)
		kind = a->kind;
	else
		kind = BA_BREAK;
#endif
	if (kind == BA_ENABLE || kind == BA_DISABLE)
		sprintf(to, actionTexts[kind], a->group);
	else
		sprintf(to, actionTexts[kind], kind ? a->what.text : 0);
}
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
#ifdef BC30			/* only the first condition and the first action of the first rule */
		breakpoint *b;
		char where[10];
		place at;
		breakRule *rule;
		breakAction *action;
		breakCondition *c;

		b = showsDraft != DRAFT_OFF ? &draftOwner : selected;
#ifndef TD286
		rule = listItem(b->rules, 1);
		c = rule ? listItem(rule->conditions, 1) : 0;
#else
		if ((rule = listItem(b->rules, 1)) != 0)
			c = listItem(rule->conditions, 1);
		else
			c = 0;
#endif
		action = rule ? listItem(rule->actions, 1) : 0;
		WHOLE(at) = 1;
		actionLine(action, text);
		putText(w, &at, text);
		at.row++;
		if (c) {
			if (c->kind == BC_HARDWARE || showsDraft != DRAFT_OFF) {
				sprintf(text, "Hardware %s", accessTexts[c->when.hardware.access]);
				putText(w, &at, text);
				at.row++;
				sprintf(text, "Addr: %s %s", matchTexts[c->when.hardware.address.match],
					c->when.hardware.address.match == HM_ANY ? noText : c->when.hardware.addressText);
				putText(w, &at, text);
				at.row++;
				sprintf(text, "Data: %s %s", matchTexts[c->when.hardware.data.match],
					c->when.hardware.data.match == HM_ANY ? noText : c->when.hardware.dataText);
				if (c->kind != BC_HARDWARE) {
					putText(w, &at, text);
					at.row++;
				}
			}
			if (c->kind != BC_HARDWARE) {
				if (c->kind == BC_CHANGED) {
					if (c->when.memory.where < BW_REGISTER)
						sprintf(where, "%.4x:%.4x", c->when.memory.at.segment, c->when.memory.at.offset);
					else
						strcpy(where, registerText);
				} else
					where[0] = 0;
				sprintf(text, conditionTexts[c->kind], c->when.test.text, where, c->when.memory.size);
			}
		} else
			sprintf(text, conditionTexts[BC_ALWAYS], 0);
		putText(w, &at, text);
		if (rule && rule->passCount > 1) {
			at.row++;
			sprintf(text, "After %d times", rule->passCount);
			putText(w, &at, text);
		}
#else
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
#endif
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
		listKey(w, *l, BY_VERSION(K_INS, K_COPY));	/* no key of a list: only draws the line that is selected now */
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

#ifdef BC30
/* bug (read, not run): N is the number of the line, from 1 on, so this is the breakpoint in the line above it */
int far copyBreakpoint(int n)
{
	clip *c;
	breakpoint *b;

	if ((c = newZeroed(sizeof(clip))) != 0) {
		b = breakpointNumbered(n - 1);
		if (b && !b->isGlobal) {
			c->kind = CK_ADDRESS;
			c->of.place.at = b->at;
			c->of.place.nameKind = NAME_ANY;
			addToClipboard(c);
		} else
			dispose(c);
		return 1;
	}
	return 0;
}

void far copyBreakpoints(window *w, int what)
{
	listPane **l = w->data;

	if (what == PC_COPY)
		forSelectedLines(w, *l, (int (far *)(int, void *))copyBreakpoint, 0);
}
#else
int far allowBreakpointClicks(void)
{
	return 1;
}
#endif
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
	listKey(w, l, BY_VERSION(K_INS, K_COPY));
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
#if defined(BC30) && !defined(TD286)
			return 1;
		}
		return 0;
	}
	drawBreakpoints(frontWindow, PS_LEAVE);
	selectNumber(frontWindow, n);
#else
		} else
			return 0;
	} else {
		drawBreakpoints(frontWindow, PS_LEAVE);
		selectNumber(frontWindow, n);
	}
#endif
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

#ifdef BC30
/* for BA_EXECUTE and BA_LOG. N: the number of the action that is changed, or 0 for a new one, here and below.
   bug (read, not run): of a changed one the old format is never given back */
static int near pascal setAction(char *text, rulePlace *p, int n)
{
#ifndef TD286
	int done;
	char *format;
	char *copy;
	void *code;
	typeBuffer *types;
#else
	char *format;
	char *copy;
	void *code;
	typeBuffer *types;
	int done;
#endif
	breakAction *a;

	done = 0;
	if (text && *text) {
		if (n)
			a = listItem(p->rule->actions, n);
		else
			a = newZeroed(sizeof(breakAction));
		if (a) {
			format = lastComma(text);
			copy = copyText(text);
			types = 0;
			if (format)
				format[-1] = 0;
#ifndef TD286
			code = keepExpression(text, &a->what.steps, &types, &a->what.typeCount, p->b->isGlobal ? 0 : &p->b->at);
			if (code) {
#else
			if ((code = keepExpression(text, &a->what.steps, &types, &a->what.typeCount, p->b->isGlobal ? 0 : &p->b->at)) != 0) {
#endif
				setExpression(&a->what, copy, code, types);
				a->group = 0;
				a->format = copyText(format);
				if (n == 0) {
					if (p->rule->actions == 0)
						p->rule->actions = newList(1);
					addItem(p->rule->actions, a);
				}
				done = 1;
			} else {
				dispose(copy);
				if (n == 0)
					disposeAction(a);
			}
		}
	}
	dispose(text);
	return done;
}

#define MOST_BYTES	255

int far breakOnMemory(char *text, rulePlace *p, int n)
{
#ifdef TD286
	unsigned long number;
	char *behind;
#endif
	address at;
	char *typed = text;
	int count;
	int size;
	int where;

	where = 0;
	if ((size = nextAddress(&text, &at, programDs, &where)) != 0) {
		char *contents = 0;
		breakCondition *c = 0;

		if (text && *text) {
#ifndef TD286
			unsigned long number;
			char *behind;

#endif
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
		contents = newZeroed(count);
		if (n)
			c = listItem(p->rule->conditions, n);
		else
			c = newZeroed(sizeof(breakCondition));
		if (contents && c) {
			if (n)
				dispose(c->when.memory.contents);
			c->when.memory.contents = contents;
			c->when.memory.size = count;
			c->kind = BC_CHANGED;
			c->when.memory.at = at;
			c->when.memory.where = where;
			c->when.memory.what.text = typed;
			keepContents(c);
			if (c->when.memory.where < BW_REGISTER)
				useHardwareFor(p->b, c, p->rule->passCount);
			else
				c->hardware = NO_HARDWARE;
			if (n == 0) {
				if (p->rule->conditions == 0)
					p->rule->conditions = newList(1);
				addItem(p->rule->conditions, c);
			}
			return 1;
		}
		dispose(contents);
		if (n == 0)
			disposeCondition(c);
	}
wrong:
	dispose(typed);
	return 0;
}

int far setConditionTrue(char *text, rulePlace *p, int n)
{
	typeBuffer *types;
	void *code;
	breakCondition *c;

#ifndef TD286
	c = n ? listItem(p->rule->conditions, n) : newZeroed(sizeof(breakCondition));
#else
	if (n)
		c = listItem(p->rule->conditions, n);
	else
		c = newZeroed(sizeof(breakCondition));
#endif
	if (c) {
		types = 0;
#ifndef TD286
		code = keepExpression(text, &c->when.test.steps, &types, &c->when.test.typeCount, p->b->isGlobal ? 0 : &p->b->at);
		if (code) {
#else
		if ((code = keepExpression(text, &c->when.test.steps, &types, &c->when.test.typeCount, p->b->isGlobal ? 0 : &p->b->at)) != 0) {
#endif
			dropHardwareOf(p->b, c);
			setExpression(&c->when.test, text, code, types);
			c->kind = BC_TRUE;
			if (n == 0) {
				if (p->rule->conditions == 0)
					p->rule->conditions = newList(1);
				addItem(p->rule->conditions, c);
			}
			return 1;
		}
		if (n == 0)
			dispose(c);
	}
	dispose(text);
	return 0;
}
#else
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
#endif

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

#ifdef BC30
/* ---- the dialog for one rule: its conditions, its actions and its pass count */

typedef struct {
	rulePlace place;
	list *conditionLines;		/* a text for each condition, and an empty one at the end for a new one */
	list *actionLines;
	char isNew;
	char canUseHardware;
} ruleRequest;

extern dialogItem ruleItems[];
dialog ruleDialog = { { 0, 0 }, { 64, 17 }, 1, 0, 1, 0, "Conditions and actions", ruleItems };
dialogItem ruleItems[] = {
	{ DI_TEXT, { 1, 0 }, { 23, 4 }, BOX, "Condition" },
#define RULE_CONDITIONS		1	/* four buttons, by BC_ */
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, DF_STOP | DF_GROUP, "Always", 'w', { 0 }, 181, HT_BREAK_CONDITION },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, "Changed memory", 'C', { 0 }, 181, HT_BREAK_CONDITION },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, "Expression true", 's', { 0 }, 181, HT_BREAK_CONDITION },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, hardwareText, 'H', { 0 }, 181, HT_BREAK_CONDITION },
#define RULE_CONDITION		5
	{ DI_INPUT, { 2, 7 }, { 21, 3 }, DF_STOP | DF_GROUP, "Condition expression", 'o', INPUT_OF(&conditionTyped, PASTE_ANY), 162, HT_BREAK_EXPRESSION },
#define ADD_CONDITION		6
	{ DI_BUTTON, { 2, 12 }, { 6, 0 }, DF_STOP | DF_GROUP, "Add", 'A', { 0 }, 319, HT_BREAK_ADD_CONDITION },
#define DELETE_CONDITION	7
	{ DI_BUTTON, { 14, 12 }, { 6, 0 }, DF_STOP | DF_GROUP, "Delete", 'e', { 0 }, 320, HT_BREAK_DELETE_CONDITION },
#define RULE_HARDWARE		8
	{ DI_BUTTON, { 2, 15 }, { 11, 0 }, DF_STOP | DF_GROUP, "Hardware...", 'r', { 0 }, 321, HT_BREAK_HARDWARE_OPTIONS },
	{ DI_TEXT, { 27, 0 }, { 23, 5 }, BOX, "Action" },
#define RULE_ACTIONS		10	/* five buttons, by BA_ */
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, DF_STOP | DF_GROUP, breakText, 'B', { 0 }, 180, HT_BREAK_ACTION },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, "Execute", 'x', { 0 }, 180, HT_BREAK_ACTION },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, logTitle, 'L', { 0 }, 180, HT_BREAK_ACTION },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, "Enable group", 'n', { 0 }, 180, HT_BREAK_ACTION },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, "Disable group", 'g', { 0 }, 180, HT_BREAK_ACTION },
#define RULE_ACTION		15
	{ DI_INPUT, { 28, 7 }, { 21, 3 }, DF_STOP | DF_GROUP, "Action expression", 'i', INPUT_OF(&actionHistory, PASTE_ANY), 161, HT_BREAK_EXECUTE },
#define ADD_ACTION		16
	{ DI_BUTTON, { 28, 12 }, { 6, 0 }, DF_STOP | DF_GROUP, "Add", 'd', { 0 }, 322, HT_BREAK_ADD_ACTION },
#define DELETE_ACTION		17
	{ DI_BUTTON, { 40, 12 }, { 6, 0 }, DF_STOP | DF_GROUP, "Delete", 't', { 0 }, 323, HT_BREAK_DELETE_ACTION },
#define RULE_PASS_COUNT		18
	{ DI_INPUT, { 28, 14 }, { 21, 1 }, DF_STOP | DF_GROUP, "Pass count", 'P', INPUT_OF(0, PASTE_ANY), 178, HT_BREAK_PASS_COUNT },
	{ DI_BUTTON, { 54, 1 }, { 6, 0 }, DF_DEFAULT | DF_AT_START | DF_STOP | DF_GROUP, okText, 'K', { 0 }, HELP_OK, HT_OK },
	{ DI_BUTTON, { 54, 4 }, { 6, 0 }, DF_CANCEL | DF_STOP | DF_GROUP, cancelText, 0, { 0 }, HELP_CANCEL, HT_CANCEL },
	{ DI_BUTTON, { 54, 7 }, { 6, 0 }, DF_HELP | DF_STOP | DF_GROUP, helpTitle, 0, { 0 }, 324, HT_HELP },
	{ DI_END }
};

int far addConditionLine(breakCondition *c, list *lines)
{
	switch (c->kind) {
	case BC_CHANGED:
	case BC_TRUE:
		addItem(lines, copyText(c->when.test.text));
		break;
	case BC_HARDWARE:
		addItem(lines, copyText(hardwareText));
		break;
	}
	return 1;
}

/* a new text for the line of the action.
   bug (read, not run): a BA_BREAK runs on into the next case, so its line has the text of an expression that was there before, or
   nothing; "Break" is never seen and never given back */
#ifndef TD286
static
#endif
char * far newActionLine(breakAction *a)
{
	char *text;

	switch (a->kind) {
	case BA_BREAK:
		text = copyText(breakText);
	case BA_EXECUTE:
	case BA_LOG:
		text = copyText(a->what.text);
		break;
	case BA_ENABLE:
	case BA_DISABLE:
		sprintf(scratch, "%d", a->group);
		text = copyText(scratch);
#ifndef TD286
#else
		break;
#endif
	}
	return text;
}

int far addActionLine(breakAction *a, list *lines)
{
	addItem(lines, newActionLine(a));
	return 1;
}

/* "Always": a condition has no text */
static void near setConditionOff(dialog *d)
{
	setItemOff(d, RULE_CONDITION);
	setItemOff(d, ADD_CONDITION);
	setItemOff(d, DELETE_CONDITION);
	setItemOff(d, RULE_HARDWARE);
}

static void near setConditionOn(dialog *d, char canUseHardware)
{
	refreshItem(d, RULE_CONDITION);
	refreshItem(d, ADD_CONDITION);
	refreshItem(d, DELETE_CONDITION);
	if (canUseHardware)
		refreshItem(d, RULE_HARDWARE);
	else
		setItemOff(d, RULE_HARDWARE);
}

#define NO_KIND		(-1)		/* the buttons stay as they are */

static void near pascal showKinds(dialog *d, int condition, int action, char canUseHardware)
{
	if (condition != NO_KIND) {
		selectRadioButton(d, RULE_CONDITIONS, condition);
		if (condition) {
			setConditionOn(d, canUseHardware);
			if (condition != BC_HARDWARE || useRemote)
				setItemOff(d, RULE_HARDWARE);
		} else
			setConditionOff(d);
		if (canUseHardware)
			refreshItem(d, RULE_CONDITIONS + BC_HARDWARE);
		else
			setItemOff(d, RULE_CONDITIONS + BC_HARDWARE);
	}
	if (action != NO_KIND)
		selectRadioButton(d, RULE_ACTIONS, action);
}

/* the kinds of the condition and the action in the selected lines.
   bug (read, not run): when a line has none and USUAL is 1, these are the numbers of the first buttons instead of the kinds: the
   condition becomes "Changed memory", and no button at all is on for the action */
static void near pascal showSelectedKinds(breakRule *rule, dialog *d, char canUseHardware, int usual)
{
#ifndef TD286
	breakCondition *c;
	breakAction *a;
	int action;
	int condition;
#else
	int action;
	int condition;
	breakCondition *c;
	breakAction *a;
#endif

	c = listItem(rule->conditions, chosenNumber(d, RULE_CONDITION));
	a = listItem(rule->actions, chosenNumber(d, RULE_ACTION));
	condition = c ? c->kind : usual ? RULE_CONDITIONS : NO_KIND;
	action = a ? a->kind : usual ? RULE_ACTIONS : NO_KIND;
	showKinds(d, condition, action, canUseHardware);
}

/* bugs (read, not run): DE_DONE puts the kind of the action through `action', which only other calls have set. "Hardware..." on the
   empty line looks at the kind of a condition that is not there; and it writes over a condition that it has just given back */
int far ruleAnswer(dialog *d, int item, int event, ruleRequest *r, int key)
{
	breakRule *rule;
	breakCondition *condition;
	breakAction *action;
	int actionKind;
	int conditionKind;
	int n;
	int isNew;
	int ok;
	char *text;

	rule = r->place.rule;
	switch (event) {
	case DE_PREPARE:
		condition = listItem(rule->conditions, 1);
		r->conditionLines = newList(listCount(rule->conditions) + 1);
		forEach(rule->conditions, (visitor)addConditionLine, r->conditionLines);
		addItem(r->conditionLines, copyText(noText));
		d->items[RULE_CONDITION].of.input.history = &r->conditionLines;
		d->items[RULE_CONDITION].of.input.initial = listItem(r->conditionLines, 1);
		d->items[RULE_CONDITION].flags |= DF_FIXED_LINES;
		action = listItem(rule->actions, 1);
		r->actionLines = newList(listCount(rule->actions) + 1);
		if (listCount(rule->actions))
			forEach(rule->actions, (visitor)addActionLine, r->actionLines);
		else
			addItem(r->actionLines, copyText(breakText));
		addItem(r->actionLines, copyText(noText));
		d->items[RULE_ACTION].of.input.history = &r->actionLines;
		d->items[RULE_ACTION].of.input.initial = listItem(r->actionLines, 1);
		d->items[RULE_ACTION].flags |= DF_FIXED_LINES;
		conditionKind = condition ? condition->kind : BC_ALWAYS;
		d->first = conditionKind + RULE_CONDITIONS;
		showKinds(d, conditionKind, action ? action->kind : BA_BREAK, r->canUseHardware);
		setInputString(d, RULE_CONDITION, listItem(r->conditionLines, 1), 0);
		setInputString(d, RULE_ACTION, listItem(r->actionLines, 1), 0);
		enterNumber(d, RULE_PASS_COUNT, rule->passCount);
		before = NO_ITEM;
		break;
	case DE_CHANGED:
		condition = listItem(rule->conditions, chosenNumber(d, RULE_CONDITION));
		action = listItem(rule->actions, n = chosenNumber(d, RULE_ACTION));
		switch (item) {
		case RULE_ACTIONS + BA_BREAK:
			if (action)
				action->kind = BA_BREAK;
			removeRange(r->actionLines, n, 1, 1);
			insertItem(r->actionLines, action ? newActionLine(action) : copyText(breakText), n - 1);
			refreshItem(d, RULE_ACTION);
			break;
		case RULE_ACTIONS + BA_ENABLE:
		case RULE_ACTIONS + BA_DISABLE:
			if (action && action->group == 0)
				action->group = numberOf(listItem(r->actionLines, n));
		case RULE_ACTIONS + BA_EXECUTE:
		case RULE_ACTIONS + BA_LOG:
			if (action)
				action->kind = item - RULE_ACTIONS;
			removeRange(r->actionLines, n, 1, 1);
			insertItem(r->actionLines, action ? newActionLine(action) : copyText(noText), n - 1);
			refreshItem(d, RULE_ACTION);
			break;
		case RULE_CONDITIONS + BC_ALWAYS:
			if (condition)
				condition->kind = BC_ALWAYS;
			setConditionOff(d);
			break;
		case RULE_CONDITIONS + BC_HARDWARE:
			if (condition)
				condition->kind = item - RULE_CONDITIONS;
			setConditionOn(d, r->canUseHardware);
			setItemOff(d, RULE_CONDITION);
			refreshItem(d, RULE_HARDWARE);
			break;
		case RULE_CONDITIONS + BC_CHANGED:
		case RULE_CONDITIONS + BC_TRUE:
			if (condition)
				condition->kind = item - RULE_CONDITIONS;
			setConditionOn(d, r->canUseHardware);
			refreshItem(d, RULE_CONDITION);
			setItemOff(d, RULE_HARDWARE);
			break;
		}
		break;
	case DE_IDLE:			/* an expression is entered when the user leaves its line */
		if (before == RULE_CONDITION && item != RULE_CONDITION)
			ruleAnswer(d, ADD_CONDITION, DE_PRESSED, r, 0);
		else if (before == RULE_ACTION && item != RULE_ACTION)
			ruleAnswer(d, ADD_ACTION, DE_PRESSED, r, 0);
		before = item;
		break;
	case DE_ENTERED:
		if (item == RULE_CONDITION || item == RULE_ACTION)
			showSelectedKinds(rule, d, r->canUseHardware, 0);
		break;
	case DE_PRESSED:
		conditionKind = whichIsOn(d, RULE_CONDITIONS);
		actionKind = whichIsOn(d, RULE_ACTIONS);
		switch (item) {
		case ADD_CONDITION:
			n = chosenNumber(d, RULE_CONDITION);
			isNew = listCount(rule->conditions) < n;
			text = itemText(d, RULE_CONDITION);
			ok = 1;
			if (conditionKind == BC_CHANGED) {
				ok = breakOnMemory(text, &r->place, isNew ? 0 : n);
				text = itemText(d, RULE_CONDITION);
			} else if (conditionKind == BC_TRUE) {
				ok = setConditionTrue(text, &r->place, isNew ? 0 : n);
				text = itemText(d, RULE_CONDITION);
			} else if (conditionKind == BC_HARDWARE)
				text = copyText(hardwareText);
			replaceLine(d, RULE_CONDITION, text, n);
			if (isNew)
				addItem(r->conditionLines, copyText(noText));
			refreshItem(d, RULE_CONDITION);
			if (key && ok)
				return 0;
			if (before == RULE_CONDITION)
				return GO_TO(before);
#ifndef TD286
			break;
#else
			return GO_TO(item);
#endif
		case DELETE_CONDITION:
			if ((n = chosenNumber(d, RULE_CONDITION)) <= listCount(rule->conditions)) {
				removeLine(d, RULE_CONDITION, n);
				disposeCondition(listItem(rule->conditions, n));
				removeRange(rule->conditions, n, 1, 0);
				showSelectedKinds(rule, d, r->canUseHardware, 1);
				refreshItem(d, RULE_CONDITION);
			}
			if (before == RULE_CONDITION)
				return GO_TO(before);
			break;
		case RULE_HARDWARE: {
			breakCondition made;
			breakCondition *c;

			c = listItem(rule->conditions, chosenNumber(d, RULE_CONDITION));
			if (c->kind == BC_HARDWARE)
				made = *c;
			else {
				memset(&made, 0, sizeof(breakCondition));
				made.kind = BC_HARDWARE;
			}
			if (setHardwareOptions(r->place.b, &made, rule->passCount)) {
				if (c) {
					if (c->kind != BC_HARDWARE)
						disposeCondition(c);
					*c = made;
				} else if ((c = newZeroed(sizeof(breakCondition))) != 0) {
					*c = made;
					if (rule->conditions == 0)
						rule->conditions = newList(1);
					addItem(rule->conditions, c);
					insertItem(r->conditionLines, copyText(hardwareText), 0);
				}
				refreshItem(d, RULE_CONDITION);
			}
			if (before == RULE_CONDITION)
				return GO_TO(before);
			break;
		}
		case ADD_ACTION:
			n = chosenNumber(d, RULE_ACTION);
			isNew = listCount(rule->actions) < n;
			text = 0;
			ok = 1;
			if (actionKind == BA_LOG || actionKind == BA_EXECUTE) {
				if (setAction(itemText(d, RULE_ACTION), &r->place, isNew ? 0 : n)) {
					action = listItem(rule->actions, n);
					action->kind = actionKind;
				} else
					ok = 0;
				text = itemText(d, RULE_ACTION);
			} else if (actionKind == BA_BREAK)
				text = copyText(breakText);
			else if (actionKind == BA_ENABLE || actionKind == BA_DISABLE) {
				int group;

				text = itemText(d, RULE_ACTION);
				group = numberOf(text);
				dispose(text);
				text = 0;
				if (group > 0) {
					if (isNew) {
						if (rule->actions == 0)
							rule->actions = newList(1);
						addItem(rule->actions, action = newZeroed(sizeof(breakAction)));
					} else {
						action = listItem(rule->actions, n);
						setExpression(&action->what, 0, 0, 0);
					}
					action->kind = actionKind;
					action->group = group;
					sprintf(scratch, "%d", group);
					text = copyText(scratch);
				}
			}
			if (text)
				replaceLine(d, RULE_ACTION, text, n);
			if (isNew)
				addItem(r->actionLines, copyText(noText));
			refreshItem(d, RULE_ACTION);
			if (key && ok)
				return 0;
			if (before == RULE_ACTION)
				return GO_TO(before);
			break;
		case DELETE_ACTION:
			if ((n = chosenNumber(d, RULE_ACTION)) <= listCount(rule->actions)) {
				removeLine(d, RULE_ACTION, n);
				disposeAction(listItem(rule->actions, n));
				removeRange(rule->actions, n, 1, 0);
				showSelectedKinds(rule, d, r->canUseHardware, 1);
				refreshItem(d, RULE_ACTION);
			}
			if (before == RULE_ACTION)
				return GO_TO(before);
			break;
		}
		return GO_TO(item);
	case DE_DONE:
		if (item != NO_ITEM) {
#ifndef TD286
			int answer;
			int passCount;
#else
			int passCount;
			int answer;
#endif

			if (key == RULE_CONDITION) {
				if ((answer = ruleAnswer(d, ADD_CONDITION, DE_PRESSED, r, -1)) != 0)
					return answer;
			} else if (key == RULE_ACTION) {
				if ((answer = ruleAnswer(d, ADD_ACTION, DE_PRESSED, r, -1)) != 0)
					return answer;
			}
			if (whichIsOn(d, RULE_CONDITIONS + 1) + 1 == BC_HARDWARE) {
				if (!hasHardware) {
					showMessage(&errors[NO_HARDWARE_DEBUGGING]);
					return GO_TO(RULE_CONDITIONS + BC_HARDWARE);
				}
				if (!r->place.b->isGlobal) {
					showMessage(&errors[NOT_A_GLOBAL_ONE]);
					return GO_TO(RULE_CONDITIONS + BC_HARDWARE);
				}
			}
			if ((passCount = inputNumber(d, RULE_PASS_COUNT)) < 1) {
				showMessage(&errors[BAD_PASS_COUNT]);
				return GO_TO(RULE_PASS_COUNT);
			}
			actionKind = whichIsOn(d, RULE_ACTIONS);
			if (whichIsOn(d, RULE_CONDITIONS) == BC_ALWAYS) {
				forEach(rule->conditions, (visitor)disposeCondition, 0);
				disposeList(rule->conditions);
				rule->conditions = 0;
			}
			rule->passCount = passCount;
			action->kind = actionKind;
		}
		break;
	case DE_CLOSED:
		disposeListAndItems(r->conditionLines);
		disposeListAndItems(r->actionLines);
	}
	return 0;
}

/* 0 when Esc closed it.
   bug (read, not run): the breakpoint becomes a global one here already, and stays so when this dialog or the next one is given up */
#ifndef TD286
static
#endif
int far askRule(breakpoint *b, breakRule *rule, char isNew, char isGlobal)
{
	ruleRequest r;

	b->isGlobal = isGlobal;
	r.place.b = b;
	r.place.rule = rule;
	r.isNew = isNew;
	r.canUseHardware = hasHardware && isGlobal && !useRemote;
	return runDialogBox(&ruleDialog, (dialogHandler)ruleAnswer, &r);
}

/* ---- the dialog for a breakpoint */

typedef struct {
	listSource rules;		/* the lines of its list */
	breakpoint *b;			/* for a new one this is only a model */
	char *addressText;		/* what the line for the address had at the start */
	char isNew;
} request;

extern dialogItem optionsItems[];
dialog optionsDialog = { { 0, 0 }, { 60, 13 }, 1, 0, 1, 0, "Breakpoint options", optionsItems };
dialogItem optionsItems[] = {
#define ITEM_ADDRESS	0
	{ DI_INPUT, { 2, 0 }, { 28, 1 }, DF_STOP | DF_GROUP, "Address", 'A', INPUT_OF(0, PASTE_ANY), 179, HT_BREAK_ADDRESS },
#define ITEM_GLOBAL	1
	{ DI_CHECK, { 34, 1 }, { 0, 0 }, DF_STOP | DF_GROUP, "Global   ", 'G', { 0 }, 365, HT_BREAK_ADD_GLOBAL },
#define ITEM_GROUP	2
	{ DI_INPUT, { 2, 3 }, { 28, 1 }, DF_STOP | DF_GROUP, "Group ID", 'r', INPUT_OF(0, PASTE_ANY), 325, HT_BREAK_GROUP_ID },
#define ITEM_DISABLED	3
	{ DI_CHECK, { 34, 4 }, { 0, 0 }, DF_STOP | DF_GROUP, "Disabled ", 'i', { 0 }, 392, HT_BREAK_DISABLED },
#define ITEM_RULES	4
	{ DI_LIST, { 2, 6 }, { 44, 3 }, DF_STOP | DF_GROUP, "Conditions and actions", 'C', { 0 }, 326, HT_BREAK_CONDITIONS },
#define ITEM_CHANGE	5
	{ DI_BUTTON, { 2, 11 }, { 0, 0 }, DF_STOP | DF_GROUP, "Change...", 'h', { 0 }, 327, HT_BREAK_CHANGE_CONDITIONS },
#define ITEM_ADD	6
	{ DI_BUTTON, { 17, 11 }, { 0, 0 }, DF_STOP | DF_GROUP, "Add...", 'd', { 0 }, 328, HT_BREAK_NEW_CONDITIONS },
#define ITEM_DELETE	7
	{ DI_BUTTON, { 29, 11 }, { 0, 0 }, DF_STOP | DF_GROUP, "Delete", 'e', { 0 }, 329, HT_BREAK_DELETE_CONDITIONS },
#define ITEM_OK		8
	{ DI_BUTTON, { 50, 1 }, { 6, 0 }, DF_DEFAULT | DF_AT_START | DF_STOP | DF_GROUP, okText, 'K', { 0 }, HELP_OK, HT_OK },
	{ DI_BUTTON, { 50, 4 }, { 6, 0 }, DF_CANCEL | DF_STOP | DF_GROUP, cancelText, 0, { 0 }, HELP_CANCEL, HT_CANCEL },
	{ DI_BUTTON, { 50, 7 }, { 6, 0 }, DF_HELP | DF_STOP | DF_GROUP, helpTitle, 0, { 0 }, 566, HT_HELP },
	{ DI_END }
};
char *conditionNames[] = { "Always", "Changed data", "Expression true", hardwareText };		/* BC_ */

/* a breakpoint stays a global one as long as the hardware watches a condition of it */
static void near pascal showGlobal(dialog *d, breakpoint *b)
{
	if (isInHardware(b))
		setItemOff(d, ITEM_GLOBAL);
	else
		refreshItem(d, ITEM_GLOBAL);
}

/* which way the text for ITEM_ADDRESS was made */
#define MADE_FROM_BREAKPOINT	0
#define MADE_FROM_WINDOW	1
#define MADE_BY_MODULE		2

/* bugs (read, not run): "Change..." on the empty line behind the rules works on a rule that is not there. And a wrong number of a group
   is found when a new breakpoint is set already: it stays, and OK sets a second one */
int far breakpointAnswer(dialog *d, int item, int event, request *r)
{
	breakRule *rule;
	char text[82];
	int n;

	switch (event) {
	case DE_PREPARE:
		{
			dialogItem *i = &d->items[ITEM_RULES];

			i->of.choice.flags = FIND_NOTHING;
			i->of.choice.source = &r->rules;
		}
		switchBoxOn(d, ITEM_GLOBAL, r->b->isGlobal);
		d->first = ITEM_ADDRESS;
		if (!r->b->isGlobal) {
#ifndef TD286
			int kind = r->b->nameKind;
			int made = MADE_FROM_BREAKPOINT;
			address at;
			char *name;
#else
			address at;
			char *name;
			int kind = r->b->nameKind;
			int made = MADE_FROM_BREAKPOINT;
#endif

			if (kind == NAME_ANY) {
#ifndef TD286
				name = symbolNameInModule(frontWindow);
				if (name && r->isNew) {
#else
				if ((name = symbolNameInModule(frontWindow)) != 0 && r->isNew) {
#endif
					strcpy(text, name);
					made = MADE_BY_MODULE;
				} else {
					codeAtHere(&at);
					r->b->at = at;
					kind = symbolicAddress(&at, text, NAME_ANY);
					made = MADE_FROM_WINDOW;
				}
				dispose(name);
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
			r->addressText = copyText(text);
		} else {
			text[0] = 0;
			setInputString(d, ITEM_ADDRESS, text, DF_HIDDEN);
			d->first = ITEM_RULES;
		}
		switchBoxOn(d, ITEM_DISABLED, r->b->disabled);
		enterNumber(d, ITEM_GROUP, r->b->group);
		showGlobal(d, r->b);
		break;
	case DE_CHANGED:
		switch (item) {
		case ITEM_GLOBAL:
			if (isChecked(d, ITEM_GLOBAL))
				setItemOff(d, ITEM_ADDRESS);
			else
				refreshItem(d, ITEM_ADDRESS);
			break;
		}
		break;
	case DE_PRESSED:
		switch (item) {
		case ITEM_CHANGE:
			n = chosenNumber(d, ITEM_RULES);
			if ((rule = listItem(r->b->rules, n)) != 0 || n > 1) {
				askRule(r->b, rule, 0, isChecked(d, ITEM_GLOBAL));
				refreshItem(d, ITEM_RULES);
				item = ITEM_RULES;
				break;
			}
		case ITEM_ADD:
			rule = newZeroed(sizeof(breakRule));
			rule->passCount = 1;
			if (askRule(r->b, rule, 1, isChecked(d, ITEM_GLOBAL))) {
				if (r->b->rules == 0) {
					r->b->rules = newList(1);
					n = 0;
				} else
					n = chosenNumber(d, ITEM_RULES) - 1;
				insertItem(r->b->rules, rule, n);
				refreshItem(d, ITEM_RULES);
			} else
				disposeRule(rule);
			item = ITEM_RULES;
			break;
		case ITEM_DELETE:
			n = chosenNumber(d, ITEM_RULES);
			disposeRule(rule = listItem(r->b->rules, n));
			removeItem(r->b->rules, rule);
			refreshItem(d, ITEM_RULES);
			break;
		}
		showGlobal(d, r->b);
		return GO_TO(item);
	case DE_DONE:
		if (item == NO_ITEM) {
			if (r->isNew)
				disposeBreakpoint(r->b);
		} else if (item == ITEM_CHANGE) {
			breakpointAnswer(d, ITEM_CHANGE, DE_PRESSED, r);
			return GO_TO(ITEM_CHANGE);
		} else if (item == ITEM_OK) {
			address at;
			breakpoint *b = r->b;
			int isGlobal;
			int made = 0;
			int group;
			int disabled;

			isGlobal = isChecked(d, ITEM_GLOBAL);
			if (isGlobal) {
				if (!r->isNew && !b->isGlobal) {
					clearBreakpoint(&b->at);
					redraw = 1;
					showBreakpoints();
				}
				if (r->isNew || !b->isGlobal)
					made = newGlobalBreakpoint();
				updateScreen(0);
			} else {
				char *typed;

				typed = itemText(d, ITEM_ADDRESS);
				if (r->isNew || strcmp(typed, r->addressText) || b->isGlobal) {
					if (evaluateAddress(typed, &at, programCs)) {
						toStubAddress(&at);
						if (r->isNew)
							made = setBreakpoint(&at, 0);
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

				if (made == 0)
					return isGlobal ? GO_TO(ITEM_GLOBAL) : GO_TO(ITEM_ADDRESS);
				if ((w = findKind(W_BREAKPOINTS)) != 0) {
					l = *(listPane **)w->data;
					highlightALine(l, made);
					redraw = 1;
					changeOfKind(w, W_BREAKPOINTS);
					updateScreen(0);
				}
			}
			if (made)
				b = breakpointNumbered(made);
			if ((group = inputNumber(d, ITEM_GROUP)) < 1)
				return GO_TO(ITEM_GROUP);
			b->group = group;
			if ((disabled = isChecked(d, ITEM_DISABLED)) != b->disabled)
				b->disabled = disabled;
			b->rules = r->b->rules;
			redraw = 1;
			showBreakpoints();
			updateScreen(0);
		}
		break;
	case DE_CLOSED:
		dispose(r->addressText);
		changeOfKind(frontWindow, W_BREAKPOINTS);
	}
	return 0;
}

/* a line of the list: the first action and the first condition, each with "+..." when there are more; the line behind them is empty */
char * far ruleLine(int n, breakpoint *b)
{
	breakAction *action;
	int kind;
	breakRule *rule;
	breakCondition *condition;

	rule = listItem(b->rules, n);
	if (rule == 0 && n > 1)
		scratch[0] = 0;
	else {
#ifndef TD286
		condition = rule ? listItem(rule->conditions, 1) : 0;
#else
		if (rule)
			condition = listItem(rule->conditions, 1);
		else
			condition = 0;
#endif
		action = rule ? listItem(rule->actions, 1) : 0;
		kind = condition ? condition->kind : BC_ALWAYS;
		actionLine(action, scratch);
		if (rule && listCount(rule->actions) > 1)
			strcat(scratch, "+...");
		strcat(scratch, ", ");
		strcat(scratch, conditionNames[kind]);
		if (rule && listCount(rule->conditions) > 1)
			strcat(scratch, "+...");
	}
	return scratch;
}

int far countRules(breakpoint *b)
{
	return listCount(b->rules) + 1;
}

#ifndef TD286
static
#endif
int far askOptions(request *r)
{
	r->rules.text = (lineText)ruleLine;
	r->rules.count = (lineCounter)countRules;
	r->rules.colour = 0;
	r->rules.context = r->b;
	r->rules.key = 0;
	r->addressText = 0;
	return runDialogBox(&optionsDialog, (dialogHandler)breakpointAnswer, r);
}

int far editBreakpointOptions(void)
{
	request r;
	breakpoint *b;

	if ((b = selectedBreakpoint(frontWindow)) != 0) {
		r.isNew = 0;
		r.b = b;
		return askOptions(&r);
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
		r.isNew = 0;
		r.b = b;
	} else {
		setmem(&model, sizeof(breakpoint), 0);
		model.nameKind = NAME_ANY;
		model.group = freeGroup();
		r.isNew = 1;
		r.b = &model;
	}
	askOptions(&r);
}

void far addBreakpointDialog(void)
{
	changeBreakpointDialog(0);
}
#else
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
#endif
