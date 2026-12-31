/* target: seg033 */
/* tdw: seg017_0000 */
/* td286: seg056 */
/* td286 bc30: seg059 */
/* opts: -mm -O -d -Y -Z */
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

int far pascal isTemporary(address *at)
{
	if (temporary.passCount == 0)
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

/* the global ones are the first in the list */
int far hasNumber(breakpoint *b, int hardware)
{
	if (!b->isGlobal)
		return -1;
	return !isOff(b) && b->u.hardware == hardware;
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
		setBreakpoint(at);
}

int far isBehind(breakpoint *b, address *at)
{
	return compareAddresses(&b->at, at) > 0;
}

/* put a new breakpoint into the list; its number */
static int near pascal insertBreakpoint(breakpoint *b)
{
	int n;

	b->nameKind = NAME_ANY;
	b->passCount = 1;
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

int far memoryForBreakpoint(void)
{
	if (!enoughMemory(256)) {
		outOfMemory();
		return 0;
	}
	return 1;
}

/* a new breakpoint at an address, in the place of one that is there */
int far pascal setBreakpoint(address *at)
{
	breakpoint *b;

	if (!canBreakAt(at))
		return 0;
	if (memoryForBreakpoint()) {
		clearBreakpoint(at);
		b = newZeroed(sizeof(breakpoint));
		if (b) {
			b->at = *at;
			if (placeOf(at, &b->u.place) <= 0)
				setmem(&b->u.place, sizeof(sourcePlace), 0);
			return insertBreakpoint(b);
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
			b->condition = BC_NOT_SET;
			b->at.offset = freeNumber();
			b->u.hardware = NO_HARDWARE;
			return insertBreakpoint(b);
		}
	}
	return 0;
}

static int near pascal isInHardware(breakpoint *b)
{
	return b->isGlobal && b->u.hardware != NO_HARDWARE;
}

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
	if (temporary.passCount) {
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
	if (temporary.passCount)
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
	temporary.passCount = 0;
}

void far pascal setTemporary(address *at)
{
	temporary.passCount = 1;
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

/* its line in the list of breakpoints */
void far breakpointText(char *to, breakpoint *b)
{
	if (!b->isGlobal)
		b->nameKind = symbolicAddress(&b->at, to, b->nameKind);
	else
		sprintf(to, "Global_%d%c", b->at.offset, b->u.hardware == NO_HARDWARE ? ' ' : '*');
}

int far isStepped(breakpoint *b)
{
	if (!isOff(b) && b->isGlobal && b->u.hardware == NO_HARDWARE)
		return 1;
	if (!b->isGlobal)
		return -1;
	return 0;
}

int far needsStepping(void)
{
	return findBreakpoint((breakpointTest)isStepped, 0);
}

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

/* these are for findBreakpoint(), and give 0 so that it goes through all */
int far plantIfIn(breakpoint *b, unsigned segment)
{
	if (b->at.segment == segment)
		plantBreakpoint(b);
	return 0;
}

void far pascal plantTemporaryIn(unsigned segment)
{
	if (temporary.passCount)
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

void far pascal liftTemporaryIn(unsigned segment)
{
	if (temporary.passCount)
		liftIfIn(&temporary, segment);
}

void far pascal liftFrom(unsigned segment)
{
	programCounter.segment = 0;
	findBreakpoint((breakpointTest)liftIfIn, (void *)segment);
	liftTemporaryIn(segment);
}

/* remember what the memory of a BC_CHANGED holds now */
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

int far keepAllContents(void)
{
	return findBreakpoint((breakpointTest)keepIfWatched, 0);
}

#ifndef TD286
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
