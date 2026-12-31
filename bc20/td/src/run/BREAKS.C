/* target: seg033 */
/* tdw: seg017_0000 */
/* td286: seg056 */
/* td286 bc30: seg059 */
/* opts: -mm -O -d -Y -Z */
/* tdw bc30: seg019_0000 */
/* td bc30: ovr125 */
/* BREAKS.C: breakpoints: the list of them, and the INT3s in the program */
#include "EXPR.H"
#include "OVERLAYS.H"
#include "MSGWIN.H"
#include "HWBREAK.H"
#include "LINESCAN.H"
#include "TOOLS.H"

#define CANNOT_BREAK_HERE	BY_VERSION(20, 17)		/* errors: "Can't set a breakpoint here" */

typedef int (far *breakpointTest)(breakpoint *b, void *context);

static char planted = 0;			/* the INT3s are in the program */
static breakpoint temporary = { 0 };		/* where the program has to come back to the debugger */
static list *breakpoints = 0;
#ifdef BC30
#define IS_SET	group				/* what tells that there is a temporary breakpoint */
#else
#define IS_SET	passCount
#endif

void far startBreakpoints(void)
{
	temporary.nameKind = NAME_ANY;
	breakpoints = newList(5);
}

/* the number of the first breakpoint for which TEST gives 1. -1 ends the search */
static int near pascal findBreakpoint(breakpointTest test, void *context)
{
	int count;
	int n;

	count = listCount(breakpoints);
	for (n = 1; n <= count; n++) {
		int result;

		if ((result = test(breakpointNumbered(n), context)) == 1)
			return n;
		if (result == -1)
			break;
	}
	return 0;
}

#ifdef BC30
/* ---- through all conditions, or all actions, of a breakpoint, until one gives 0 */

static visitor visitEach;
static breakpoint *ownerOfRule;		/* for tryHardware(), as the next one */
static breakRule *visitedRule;

int far visitConditions(breakRule *r, void *context)
{
	visitedRule = r;
	return forEach(r->conditions, visitEach, context);
}

/* each of these two calls VISIT until it gives 0; the answer is 1 when it did */
static int far stopsAtCondition(breakpoint *b, visitor visit, void *context)
{
	visitEach = visit;
	ownerOfRule = b;
	return !forEach(b->rules, (visitor)visitConditions, context);
}

int far visitActions(breakRule *r, void *context)
{
	return forEach(r->actions, visitEach, context);
}

static int far stopsAtAction(breakpoint *b, visitor visit, void *context)
{
	visitEach = visit;
	return !forEach(b->rules, (visitor)visitActions, context);
}

static int near pascal isOff(breakpoint *b)
{
	return b->disabled != 0;
}

int far isAt(breakpoint *b, address *at)
{
	return !b->isGlobal && compareAddresses(&b->at, at) == 0;
}

int far pascal breakpointOrDisabledAt(address *at)
{
	return findBreakpoint((breakpointTest)isAt, at);
}

int far pascal breakpointAt(address *at)
{
	int n;

	n = breakpointOrDisabledAt(at);
	if (n && !isOff(breakpointNumbered(n)))
		return n;
	return 0;
}
#else
static int near pascal isOff(breakpoint *b)
{
	return b->disabled || b->condition == BC_NOT_SET;
}

int far isAt(breakpoint *b, address *at)
{
	return !isOff(b) && !b->isGlobal && compareAddresses(&b->at, at) == 0;
}

int far pascal breakpointAt(address *at)
{
	return findBreakpoint((breakpointTest)isAt, at);
}
#endif

int far pascal isTemporary(address *at)
{
	if (temporary.IS_SET == 0)
		return 0;
	return isAt(&temporary, at);
}

int far isAtPlace(breakpoint *b, sourcePlace *place)
{
	return !isOff(b) && !b->isGlobal && memcmp(&b->u.place, place, sizeof(sourcePlace)) == 0
#ifndef TD286
		&& (!isWindows() || moduleNumberOfCode(&b->at) == place->module)
#endif
		;
}

int far pascal breakpointAtPlace(sourcePlace *place)
{
	return findBreakpoint((breakpointTest)isAtPlace, place);
}

#ifdef BC30
int far hasOtherNumber(breakCondition *c, int hardware)
{
	return c->hardware != hardware;
}

#endif
/* the global ones are the first in the list */
int far hasNumber(breakpoint *b, int hardware)
{
	if (!b->isGlobal)
		return -1;
#ifdef BC30
	return !isOff(b) && stopsAtCondition(b, (visitor)hasOtherNumber, (void *)hardware);
#else
	return !isOff(b) && b->u.hardware == hardware;
#endif
}

int far pascal breakpointOfHardware(int hardware)
{
	return findBreakpoint((breakpointTest)hasNumber, (void *)hardware);
}

void far pascal toggleBreakpoint(address *at)
{
	if (breakpointAt(at))
		clearBreakpoint(at);
	else
#ifdef BC30
		setBreakpoint(at, 0);
#else
		setBreakpoint(at);
#endif
}

int far isBehind(breakpoint *b, address *at)
{
	return compareAddresses(&b->at, at) > 0;
}

/* put a new breakpoint into the list; its number */
#ifdef BC30
static int near pascal insertBreakpoint(breakpoint *b, int group)
#else
static int near pascal insertBreakpoint(breakpoint *b)
#endif
{
	int n;

	b->nameKind = NAME_ANY;
#ifdef BC30
	b->rules = 0;
	b->group = group ? group : freeGroup();
#else
	b->passCount = 1;
#endif
	if ((n = findBreakpoint((breakpointTest)isBehind, b)) == 0)
		n = breakpoints->count + 1;
	if (insertItem(breakpoints, b, n - 1)) {
		changedKind(W_BREAKPOINTS);
		return n;
	}
	dispose(b);
	outOfMemory();
	return 0;
}

int far pascal canBreakAt(address *at)
{
	if (!isWritable(at)) {
		showMessage(&errors[CANNOT_BREAK_HERE]);
		return 0;
	}
	return 1;
}

#ifdef BC30
static
#endif
int far memoryForBreakpoint(void)
{
	if (!enoughMemory(256)) {
		outOfMemory();
		return 0;
	}
	return 1;
}

/* a new breakpoint at an address, in the place of one that is there */
#ifdef BC30
int far pascal setBreakpoint(address *at, int group)
#else
int far pascal setBreakpoint(address *at)
#endif
{
	breakpoint *b;

	if (!canBreakAt(at))
		return 0;
	if (memoryForBreakpoint()) {
		clearBreakpoint(at);
		b = newZeroed(sizeof(breakpoint));
		if (b) {
			b->at = *at;
			if (PLACE_OF(at, &b->u.place) <= 0)
				setmem(&b->u.place, sizeof(sourcePlace), 0);
#ifdef BC30
			return insertBreakpoint(b, group);
#else
			return insertBreakpoint(b);
#endif
		}
	}
	return 0;
}

int far passNumber(breakpoint *b, int *n)
{
	if (b->isGlobal && b->at.offset <= *n) {
		(*n)++;
		return 1;
	}
	return 0;
}

/* a number for "Global_" that none has yet, or at least none of the first ones */
static int near freeNumber(void)
{
	int n;

	n = 1;
	forEach(breakpoints, (visitor)passNumber, &n);
	return n;
}

int far newGlobalBreakpoint(void)
{
	breakpoint *b;

	if (memoryForBreakpoint()) {
		b = newZeroed(sizeof(breakpoint));
		if (b) {
			b->isGlobal = 1;
#ifdef BC30
			b->at.offset = freeNumber();
			b->u.hardware = NO_HARDWARE;
			return insertBreakpoint(b, 0);
#else
			b->condition = BC_NOT_SET;
			b->at.offset = freeNumber();
			b->u.hardware = NO_HARDWARE;
			return insertBreakpoint(b);
#endif
		}
	}
	return 0;
}

#ifndef BC30
static int near pascal isInHardware(breakpoint *b)
{
	return b->isGlobal && b->u.hardware != NO_HARDWARE;
}

#endif
/* the old parts are disposed of. The caller sets the two counts */
void far pascal setExpression(expression *e, char *text, void *code, void *types)
{
	dispose(e->text);
	dispose(e->code);
	dispose(e->types);
	e->text = text;
	e->code = code;
	e->types = types;
}

#ifdef BC30
int far disposeAction(breakAction *a)
{
	setExpression(&a->what, 0, 0, 0);
	dispose(a->format);
	dispose(a);
	return 1;
}

static void far dropHardware(breakCondition *c)
{
	dropHardwareBreak(c->hardware);
	c->hardware = NO_HARDWARE;
}

int far isWithoutHardware(breakCondition *c)
{
	return c->kind != BC_HARDWARE && c->kind != BC_CHANGED || c->hardware == NO_HARDWARE;
}

int far disposeCondition(breakCondition *c)
{
	if (c) {
		if (!isWithoutHardware(c))
			dropHardware(c);
		if (c->kind == BC_HARDWARE) {
			dispose(c->when.hardware.addressText);
			dispose(c->when.hardware.dataText);
		} else {
			setExpression(&c->when.test, 0, 0, 0);
			dispose(c->when.memory.contents);
		}
		dispose(c);
	}
	return 1;
}

int far disposeRuleParts(breakRule *r)
{
	forEach(r->actions, (visitor)disposeAction, 0);
	disposeList(r->actions);
	forEach(r->conditions, (visitor)disposeCondition, 0);
	disposeList(r->conditions);
	return 1;
}

/* bug (read, not run): the records of the rules are never given back */
int far disposeBreakpoint(breakpoint *b)
{
	forEach(b->rules, (visitor)disposeRuleParts, 0);
	disposeList(b->rules);
	return 1;
}
#else
/* dispose of what a breakpoint points to, and of its hardware; the record itself is left.
   bug (read, not run): format is never given back. And a BC_CHANGED that the hardware watches is taken for a BC_HARDWARE, so
   the text and the contents of it are not given back either */
int far disposeBreakpoint(breakpoint *b)
{
	setExpression(&b->action, 0, 0, 0);
	if (isInHardware(b)) {
		dispose(b->when.hardware.addressText);
		dispose(b->when.hardware.dataText);
	} else {
		setExpression(&b->when.test, 0, 0, 0);
		dispose(b->when.memory.contents);
	}
	dropHardware(b);
	return 1;
}
#endif

int far clearIfAt(breakpoint *b, address *at, int n)
{
	if (compareAddresses(&b->at, at) == 0) {
		disposeBreakpoint(b);
		removeRange(breakpoints, n, 1, 1);
		changedKind(W_BREAKPOINTS);
		return 0;
	}
	return 1;
}

void far pascal clearBreakpoint(address *at)
{
	forEach(breakpoints, (visitor)clearIfAt, at);
}

void far showBreakpoints(void)
{
	changedKind(W_MODULE);
	changedKind(W_CPU);
}

int far clearAllBreakpoints(void)
{
	forEach(breakpoints, (visitor)disposeBreakpoint, 0);
	disposeItems(breakpoints);
	changedKind(W_BREAKPOINTS);
	showBreakpoints();
	return 1;
}

/* write the INT3. Where the program stands there is none, or it could not go on; its byte is kept all the same */
int far plantBreakpoint(breakpoint *b)
{
	address at;

	at = b->at;
	if (!b->isGlobal && !isOff(b) && adjustSegment(&at.segment)) {
		b->savedByte = readByte(&at);
		if (compareAddresses(&at, &programCounter))
			writeByte(&at, INT3);
	}
	return 1;
}

void far plantBreakpoints(void)
{
	int n;

	forEach(breakpoints, (visitor)plantBreakpoint, 0);
	if (temporary.IS_SET) {
		if ((n = breakpointAt(&temporary.at)) != 0)
			temporary.savedByte = breakpointNumbered(n)->savedByte;
		else
			plantBreakpoint(&temporary);
	} else
		temporary.at.offset = temporary.at.segment = 0xFFFF;
	planted = 1;
#ifndef TD286
	plantMessageBreaks();
#endif
}

int far liftBreakpoint(breakpoint *b)
{
	address at;

	at = b->at;
	if (!b->isGlobal && !isOff(b) && adjustSegment(&at.segment) && readByte(&at) == (char)INT3)
		writeByte(&at, b->savedByte);
	return 1;
}

void far liftTemporary(void)
{
	if (temporary.IS_SET)
		liftBreakpoint(&temporary);
}

void far liftBreakpoints(void)
{
#ifndef TD286
	liftMessageBreaks();
#endif
	if (planted) {
		forEach(breakpoints, (visitor)liftBreakpoint, 0);
		liftTemporary();
		planted = 0;
	}
	temporary.IS_SET = 0;
}

void far pascal setTemporary(address *at)
{
	temporary.IS_SET = 1;
	temporary.at = *at;
}

breakpoint * far temporaryBreakpoint(void)
{
	return &temporary;
}

list * far breakpointList(void)
{
	return breakpoints;
}

breakpoint * far pascal breakpointNumbered(int n)
{
	return listItem(breakpoints, n);
}

#ifdef BC30
int far isInHardware(breakpoint *b)
{
	if (!isOff(b) && b->isGlobal && b->u.hardware == NO_HARDWARE)
		return stopsAtCondition(b, (visitor)isWithoutHardware, 0);
	return 0;
}

/* for stopsAtCondition(): give it to the hardware, or take it away */
int far tryHardware(breakCondition *c, int off)
{
	if (off) {
		if (c->hardware != NO_HARDWARE)
			dropHardware(c);
	} else if (c->kind == BC_HARDWARE || c->kind == BC_CHANGED)
		useHardwareFor(ownerOfRule, c, visitedRule->passCount);
	return 1;
}

void far switchHardware(breakpoint *b, int off)
{
	if (b->isGlobal && b->u.hardware == NO_HARDWARE)
		stopsAtCondition(b, (visitor)tryHardware, (void *)off);
}

#endif
/* its line in the list of breakpoints */
void far breakpointText(char *to, breakpoint *b)
{
	if (!b->isGlobal)
#ifdef BC30
		b->nameKind = symbolicAddressWithClass(&b->at, to, b->nameKind);
	else
		sprintf(to, "Global_%d%c", b->at.offset, isInHardware(b) ? '*' : ' ');
#else
		b->nameKind = symbolicAddress(&b->at, to, b->nameKind);
	else
		sprintf(to, "Global_%d%c", b->at.offset, b->u.hardware == NO_HARDWARE ? ' ' : '*');
#endif
}

#ifdef BC30
int far isWithHardware(breakCondition *c)
{
	return !isWithoutHardware(c);
}

#endif
int far isStepped(breakpoint *b)
{
	if (!isOff(b) && b->isGlobal && b->u.hardware == NO_HARDWARE) {
#ifdef BC30
		if (listCount(b->rules))
			return stopsAtCondition(b, (visitor)isWithHardware, 0);
#endif
		return 1;
	}
	if (!b->isGlobal)
		return -1;
	return 0;
}

int far needsStepping(void)
{
	return findBreakpoint((breakpointTest)isStepped, 0);
}

#ifdef BC30
void far pascal dropHardwareOf(breakpoint *b, breakCondition *c)
{
	if (b->isGlobal && c->hardware != NO_HARDWARE)
		dropHardware(c);
}

/* 0 when the driver does not take it */
static int far useHardware(breakCondition *c, int passCount)
{
	dropHardware(c);
	if (c->kind == BC_CHANGED && c->when.memory.where < BW_REGISTER)
		c->hardware = watchMemoryBreak(c, passCount);
	else if (c->kind == BC_HARDWARE)
		c->hardware = setInHardware(c);
	return c->hardware >= 0;
}

void far pascal useHardwareFor(breakpoint *b, breakCondition *c, int passCount)
{
	if (hasHardware && b->isGlobal && b->disabled != 1)
		useHardware(c, passCount);
	else
		c->hardware = NO_HARDWARE;
}
#else
void far pascal dropHardware(breakpoint *b)
{
	if (isInHardware(b)) {
		dropHardwareBreak(b->u.hardware);
		b->u.hardware = NO_HARDWARE;
	}
}

void far pascal useHardware(breakpoint *b)
{
	if (hasHardware && b->isGlobal && b->condition != BC_NOT_SET && b->disabled != 1) {
		dropHardware(b);
		if (b->condition == BC_CHANGED && b->when.memory.where < BW_REGISTER)
			b->u.hardware = watchMemoryBreak(b);
		else if (b->condition == BC_HARDWARE)
			b->u.hardware = setInHardware(b);
	}
}
#endif

/* these are for findBreakpoint(), and give 0 so that it goes through all */
int far plantIfIn(breakpoint *b, unsigned segment)
{
	if (b->at.segment == segment)
		plantBreakpoint(b);
	return 0;
}

void far pascal plantTemporaryIn(unsigned segment)
{
	if (temporary.IS_SET)
		plantIfIn(&temporary, segment);
}

/* without a CS the program stands nowhere, and all INT3s are written */
void far pascal plantIn(unsigned segment)
{
	programCounter.segment = 0;
	findBreakpoint((breakpointTest)plantIfIn, (void *)segment);
	plantTemporaryIn(segment);
}

#ifdef TD286
int far relocate(breakpoint *b, segmentMove *move)
{
	if (b->at.segment == move->from)
		b->at.segment = move->to;
	return 0;
}

/* nothing calls it */
void far breakpointsMoved(unsigned from, unsigned to)
{
	segmentMove move;

	move.from = from;
	move.to = to;
	findBreakpoint((breakpointTest)relocate, &move);
	relocate(&temporary, &move);
	moveScanPoints(from, to);
	putPointsIn(to);
}

#endif
int far liftIfIn(breakpoint *b, unsigned segment)
{
	if (b->at.segment == segment)
		liftBreakpoint(b);
	return 0;
}

#ifdef BC30
static
#endif
void far pascal liftTemporaryIn(unsigned segment)
{
	if (temporary.IS_SET)
		liftIfIn(&temporary, segment);
}

void far pascal liftFrom(unsigned segment)
{
	programCounter.segment = 0;
	findBreakpoint((breakpointTest)liftIfIn, (void *)segment);
	liftTemporaryIn(segment);
}

/* remember what the memory of a BC_CHANGED holds now */
#ifdef BC30
void far keepContents(breakCondition *c)
{
	readMemoryOrRegisters(c->when.memory.contents, &c->when.memory.at, c->when.memory.where > BW_MEMORY, c->when.memory.size);
}

int far keepIfWatched(breakCondition *c)
{
	if (c->kind == BC_CHANGED)
		keepContents(c);
	return 1;
}

int far keepContentsOf(breakpoint *b)
{
	return stopsAtCondition(b, (visitor)keepIfWatched, 0);
}
#else
void far keepContents(breakpoint *b)
{
	if (b->when.memory.where > BW_MEMORY)
		movmem((void *)b->when.memory.at.offset, b->when.memory.contents, b->when.memory.size);
	else
		readBlock(b->when.memory.contents, &b->when.memory.at, b->when.memory.size);
}

int far keepIfWatched(breakpoint *b)
{
	if (b->condition == BC_CHANGED)
		keepContents(b);
	return 0;
}
#endif

int far keepAllContents(void)
{
#ifdef BC30
	return findBreakpoint((breakpointTest)keepContentsOf, 0);
#else
	return findBreakpoint((breakpointTest)keepIfWatched, 0);
#endif
}

#ifndef TD286
#ifdef BC30
/* ---- the same for an action, a condition and a whole breakpoint: 1 always, to go on with the next one */

int far relocateAction(breakAction *a, segmentMove *move)
{
	if (a->kind == BA_EXECUTE || a->kind == BA_LOG && *a->what.text)
		moveSegment(a->what.code, a->what.steps, move);
	return 1;
}

int far relocateCondition(breakCondition *c, segmentMove *move)
{
	if (c->kind == BC_TRUE)
		moveSegment(c->when.test.code, c->when.test.steps, move);
	else if (c->kind == BC_CHANGED && c->when.memory.at.segment == move->from)
		c->when.memory.at.segment = move->to;
	return 1;
}

int far relocate(breakpoint *b, segmentMove *move)
{
	if (b->at.segment == move->from)
		b->at.segment = move->to;
	stopsAtAction(b, (visitor)relocateAction, move);
	stopsAtCondition(b, (visitor)relocateCondition, move);
	return 1;
}
#else
int far relocate(breakpoint *b, segmentMove *move)
{
	if (b->at.segment == move->from)
		b->at.segment = move->to;
	if (b->condition == BC_TRUE)
		moveSegment(b->when.test.code, b->when.test.steps, move);
	else if (b->condition == BC_CHANGED && b->when.memory.at.segment == move->from)
		b->when.memory.at.segment = move->to;
	if (b->actionKind == BA_EXECUTE || b->actionKind == BA_LOG && *b->action.text)
		moveSegment(b->action.code, b->action.steps, move);
	return 1;
}
#endif

/* for forEachSegment(): what the breakpoints have in SEGMENT they have under NUMBER from now on, which stays the same when Windows
   loads the program again; with BACK the other way round (rememberDlls(), forgetDlls()) */
void far breakpointsMoved(int segment, int number, int back)
{
	segmentMove move;

	if (back) {
		move.from = number;
		move.to = segment;
	} else {
		move.from = segment;
		move.to = number;
	}
	forEach(breakpoints, (visitor)relocate, &move);
	relocate(&temporary, &move);
}
#endif

#ifdef BC30
void far addRule(breakpoint *b)
{
	breakRule *r;

	r = newZeroed(sizeof(breakRule));
	r->passCount = 1;
	if (b->rules == 0)
		b->rules = newList(1);
	addItem(b->rules, r);
}

void far disposeRule(breakRule *r)
{
	if (r) {
		disposeRuleParts(r);
		dispose(r);
	}
}

/* ---- groups of breakpoints */

int far enableIfIn(breakpoint *b, int group)
{
	if (b->group == group)
		b->disabled = 0;
	return 0;
}

int far disableIfIn(breakpoint *b, int group)
{
	if (b->group == group)
		b->disabled = 1;
	return 0;
}

void far clearGroup(int group)
{
	int n;
	int count;

	count = listCount(breakpoints);
	for (n = count; n > 0; n--) {
		breakpoint *b;

		b = breakpointNumbered(n);
		if (b->group == group) {
			disposeBreakpoint(b);
			removeRange(breakpoints, n, 1, 1);
		}
	}
	changedKind(W_BREAKPOINTS);
}

/* bug (read, not run): the hardware is not told, so it goes on watching for a breakpoint that is disabled here */
void far enableGroup(int group)
{
	findBreakpoint((breakpointTest)enableIfIn, (void *)group);
}

void far disableGroup(int group)
{
	findBreakpoint((breakpointTest)disableIfIn, (void *)group);
}

/* the N-th breakpoint goes into the list of its group, which is made if it is the first one */
#ifdef TD286
static void near pascal addToGroup(int n, list *groups)
#else
static void near pascal addToGroup(n, groups)
int n;
register list *groups;			/* match: register works for a parameter only when it is declared in this way */
#endif
{
#ifndef TD286
	breakpoint *b;
	unsigned i;
#else
	unsigned i;
	breakpoint *b;
#endif

	b = breakpointNumbered(n);
	if (groups) {
		breakGroup **next;

		next = (breakGroup **)groups->items;
		for (i = 0; i < groups->count; i++, next++)
			if ((*next)->number == b->group) {
				addItem((*next)->members, (void *)n);
				break;
			}
		if (i == groups->count) {
			register breakGroup *g;

			g = newZeroed(sizeof(breakGroup));
			g->number = b->group;
#ifdef TD286
			g->members = newList(1);
			addItem(g->members, (void *)n);
#else
			addItem(g->members = newList(1), (void *)n);
#endif
			addItem(groups, g);
		}
	}
}

int far compareGroups(breakGroup **a, breakGroup **b)
{
	return (*a)->number - (*b)->number;
}

list * far groupsOfBreakpoints(void)
{
	list *groups;
	int n;
	int count;

	groups = newList(5);
	count = listCount(breakpoints);
	for (n = 1; n <= count; n++)
		addToGroup(n, groups);
	sortList(groups, (int (far *)(void *, void *))compareGroups);
	return groups;
}

int far disposeGroup(breakGroup *g)
{
	disposeList(g->members);
	dispose(g);
	return 1;
}

void far disposeGroups(list *groups)
{
	forEach(groups, (visitor)disposeGroup, 0);
	disposeList(groups);
}

int far freeGroup(void)
{
#ifndef TD286
	list *groups;
	int n;
#else
	int n;
	list *groups;
#endif
	breakGroup **next;

	groups = groupsOfBreakpoints();
	next = (breakGroup **)groups->items;
	for (n = 1; groups->count >= n; n++, next++)
		if ((*next)->number != n)
			break;
	disposeGroups(groups);
	return n;
}
#endif
