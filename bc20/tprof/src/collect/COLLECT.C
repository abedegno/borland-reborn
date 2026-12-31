/* tprof: seg008 */
/* opts: -mm -O -d -Y -Z */
/* tprof bc30: seg010 */
/* tprofw bc30: seg012_08BA */
/* COLLECT.C: counts how often the areas of the program are reached and how long it stays in them.

   In active mode an INT 3 is where each area begins. At each of them the time since the last stop goes to the area that
   was current, and the new one becomes current. If it is a function, another INT 3 is put where it returns to, and callStack
   remembers what is to go on then. The byte of an INT 3 comes back for one instruction (stepping), after which
   stepHandler() in TIMER.C or plantAgain() puts the INT 3 there again.
   In passive mode the program runs without breakpoints, and the timer's interrupt calls sampleProgram() */
#include <dos.h>
#include "ACTIVITY.H"
#include "AREALIST.H"
#include "AREAS.H"
#include "BREAKS.H"
#include "COLLECT.H"
#include "CONFIG.H"
#ifdef BC30
#include "COVERAGE.H"
#include "MSGCOUNT.H"
#include "TOOLS.H"
#include "WINPROG.H"
#endif
#include "DISASM.H"
#include "EMS.H"
#include "LISTS.H"
#include "LOADPROG.H"
#include "OVERLAYS.H"
#include "OVERWIN.H"
#include "REMOTE.H"
#define OLD_ADDRESSTEXT			/* see ROUTINES.H */
#include "ROUTINES.H"
#include "RUN.H"
#include "RUNNING.H"
#include "SYMBOLS.H"
#include "VECTORS.H"

#define I_INT		0xCD
#define I_CALL		0xE8
#define I_CALL_FAR	0x9A
#define I_PUSH_CS	0x0E
#define I_GROUP		0xFF		/* calls and jumps through memory, and others */
#define MR_OPERATION	0x38		/* the parts of its second byte */
#define MR_CALL		0x10
#define MR_CALL_FAR	0x18
#define EMULATOR_FIRST	0x34		/* interrupts of the 8087 emulator */
#define EMULATOR_LAST	0x3D
#define PATH_BYTES	4096
#define LONGEST_CALLERS	160		/* listCallers() begins no other name behind so many characters */
#define UNKNOWN_CALLER	"<Unknown>"

/* match: Borland C++ 3.0 gives these their places in memory from the last to the first, the first three from COLLECT.H; for the older
   compiler their names have to give the order, too. TIMER.H also has some of them, so it comes behind them */
area far *currentTimed;			/* the area that gets the time */
counter far *timeCounter;		/* of currentTimed */
#ifdef TDW
#include "PROGVECT.H"
#define TIMER_INTERRUPT	8
interruptHandler timerBefore;
#endif
int ownSP;				/* the profiler's stack, for the time when the program stops */
#ifdef BC30
int blockNow;				/* the block that was reached last, with MODE_COVERAGE */
#endif
address noneAt;				/* always 0 */
address backAddress;			/* where the innermost area returns to */
address replantPlace;			/* the area whose INT 3 has to come back at the next stop */
address stepAt;				/* the INT 3 that is away while the instruction there runs */
char originalByte;			/* what was put back at stepAt for one instruction */
unsigned areaStack;			/* SP must be higher than this, or it is another call that returns to backAddress */
address resumePlace;			/* behind an interrupt of the 8087 emulator that the program runs */
char resumeByte;			/* what was at resumePlace */
char stopPlanted;			/* the program is to stop at resumePlace, too */
area far *enteredArea;			/* the area that was reached last */
char stepping;				/* the instruction at stepAt runs */
callFrame *callsBottom;
callFrame *callsNext;			/* the first free one */
char timingOn;				/* areas have their own time now; 0 inside one with TIMING_ACTIVE */
char pathSpace[PATH_BYTES];
#ifndef BC30
address deadAddress;			/* nothing uses it */
#endif

#ifdef BC30
/* for searchTables(): the area or the block at an address, in the first symbol table that has one */
struct search {
	address at;
	union {
		area far *area;
		int block;
	} found;
} blockSearch;
#endif
#include "TIMER.H"

static area noArea = { 0 };		/* before the first area is reached */
static counter noCounter = { 0 };
static callFrame callStack[CALL_FRAMES + 1] = {
	{ &noArea, &noArea, { 0xFFFF, 0xFFFF }, 0xFFFF }	/* the bottom: nothing returns to it */
};
static char *freePath = 0;		/* in pathSpace */
countedKinds wantedKinds = { 0, 1, 0, 0 };
BY_VERSION(long, unsigned long) totalTime = 0;

/* ---- the clock */

/* how long the program has run since it was let go on; at least 1 */
#define MEASURE(t) \
	t = endTicks - startTicks; \
	if (t <= readingCost) \
		t = 1; \
	else \
		t -= readingCost;

/* adds the time since the last stop to the area that is current */
#ifdef BC30
void far pascal addTime(unsigned long t);
#define ADD_TIME() { \
	long t; \
	MEASURE(t) \
	addTime(t); \
}
#else
#define ADD_TIME() { \
	long t; \
	MEASURE(t) \
	totalTime += t; \
	timeCounter->time += t; \
}
#endif

/* a call of the area is over: was it the longest? */
#define NOTE_LONGEST() { \
	unsigned long t; \
	LONGEST(t) \
}
#define LONGEST(t) \
	if ((t = timeCounter->time - timeCounter->timeBefore) > timeCounter->longest) { \
		timeCounter->longest = t; \
		timeCounter->longestCall = timeCounter->calls; \
	}

void far clearTotalTime(void)
{
	totalTime = 0;
}

/* a tick in passive mode. On the profiler's stack */
void far sampleProgram(void)
{
	area far *a;

	if (!collectingOff && profileMode == MODE_PASSIVE) {
		totalTime++;
		if (!linkOpen) {
			programAt = programCounter;
			codeToStubSegment(&programAt);
		}
		if ((a = areaAround(&programAt)) != 0)
			runCounters[a->counter].time++;
		countAtAddress(&programAt);
	}
}

void far startProfiling(void)
{
#ifdef TDW
	if (profileMode == MODE_PASSIVE) {
		timerBefore = setProgramVector(TIMER_INTERRUPT, (interruptHandler)timerHandler);
		setTimer(ticksPerSecond);
	} else {
		setTimer(1);
		measureFromHere = 1;
		useTimerForClock();
	}
#else
	if (!linkOpen) {
		plantHandlers();
		if (profileMode == MODE_PASSIVE)
			setTimer(ticksPerSecond);
		else {
			setTimer(1);
			measureFromHere = 1;
			useTimerForClock();
		}
		hookTimer();
		if (!monitorRuns)
			useProgramVectors();
	} else
		askTicks(ticksPerSecond);
	startInterruptCounts();
#endif
}

void far stopProfiling(void)
{
#ifdef TDW
	setTimer(1);
	if (profileMode == MODE_PASSIVE) {
		if (timerBefore)
			if (programState != PS_ENDED)
				setProgramVector(TIMER_INTERRUPT, timerBefore);
			else
				setvect(TIMER_INTERRUPT, timerBefore);
	} else
		useTimerForBios();
#else
	useTimerForBios();
	stopInterruptCounts();
	if (!linkOpen) {
		setTimer(1);
		if (!monitorRuns) {
			saveProgramVectors();
			useOwnVectors();
		}
	}
#endif
}

/* ---- the calls that the program is in, and the paths of callers */

void far forgetCalls(void)
{
	callsBottom = callsNext = callStack + 1;
	timingOn = 1;
	currentTimed = enteredArea = &noArea;
	timeCounter = &noCounter;
	replantPlace = backAddress = noneAt;
	areaStack = 0;
	forgetPaths();
}

void far forgetPaths(void)
{
	freePath = pathSpace;
}

callerRecord * far pascal newPath(int size)
{
	char *p = freePath;

	freePath += size;
	if (freePath > pathSpace + PATH_BYTES)
		return 0;
	return (callerRecord *)p;
}

/* ---- the program's memory. Where the program shares it with the profiler this is quicker than readByte() */
#ifndef TDW
#define ELSEWHERE	(linkOpen != 0 || monitorRuns != 0)
#endif

static char near pascal byteOf(address *a)
{
#ifdef TDW
	return readByte(a);
#else
	if (ELSEWHERE)
		return readByte(a);
	return *(char far *)POINTER(*a);
#endif
}

static void near pascal setByte(address *a, char c)
{
#ifdef TDW
	writeByte(a, c);
#else
	if (ELSEWHERE)
		writeByte(a, c);
	else
		*(char far *)POINTER(*a) = c;
#endif
}

static char near pascal peekByte(unsigned segment, unsigned offset)
{
	address a;

#ifndef TDW
	if (ELSEWHERE) {
#endif
		a.segment = segment;
		a.offset = offset;
		return readByte(&a);
#ifndef TDW
	}
	return *(char far *)MK_FP(segment, offset);
#endif
}

static int near pascal peekWord(unsigned segment, unsigned offset)
{
	address a;

#ifndef TDW
	if (ELSEWHERE || offset == 0xFFFF) {		/* a word there is an exception on a 286 */
#endif
		a.segment = segment;
		a.offset = offset;
		return readWord(&a);
#ifndef TDW
	}
	return *(int far *)MK_FP(segment, offset);
#endif
}

/* ---- going on with the program */

/* an INT 3 that is there already is handled without running it */
void far continueProgram(void)
{
	if (byteOf(&programCounter) == (char)INT3) {
		if (!regsOfDebuggee.flags.trap) {
			programState = PS_BREAKPOINT;
#ifdef BC30
			if (!isWindows())
#endif
			programCounter.offset++;
		} else
			programState = PS_STEP;
		startTicks = endTicks + readingCost + 1;
		reachedBreakpoint();
	}
	callTarget();
}

void far runWithSwitch(void)
{
	restoreEmsMap();
	allowNmi();
	switchPsp(pspNow);
	continueProgram();
}

void far runMeasured(void)
{
	measureFromHere = 1;
	regsOfDebuggee.flags.trap = 0;
	continueProgram();
}

/* writes to an address that has the segment of an overlay's stub; not when the overlay is out of memory */
static void near pascal setCodeByte(address *a, unsigned char c)
{
	address at;

	if (!withOverlays)
		setByte(a, c);
	else {
		at = *a;
		if (adjustSegment(&at.segment))
			setByte(&at, c);
	}
}

/* the instruction that was behind an INT 3 has run: the INT 3 comes back */
static void near plantAgain(void)
{
	address at;
	char c;

	if (!stepping) {
#ifdef BC30
		at = profileMode == MODE_COVERAGE ? stepAt : currentTimed->at;
#else
		at = currentTimed->at;
#endif
		if (!withOverlays || adjustSegment(&at.segment)) {
			c = byteOf(&at);
			if (c != (char)INT3) {
#ifdef BC30
				c = byteOf(&at);
				if (profileMode == MODE_COVERAGE)
					setByteOfBlock(blockNow, c);
				else
					currentTimed->instruction = c;
#else
				currentTimed->instruction = byteOf(&at);
#endif
				setByte(&at, INT3);
			}
		}
	} else {
		c = byteOf(&stepAt);
		setByte(&stepAt, INT3);
	}
	runMeasured();
}

/* ---- areas that return */

/* the program leaves the innermost area */
static void near leaveArea(void)
{
	if (enteredArea->options.timing == TIMING_ACTIVE) {
		timingOn = 1;
		enteredArea->options.timing = TIMING_COMBINED;
	}
	if (timingOn != 0 && !collectingOff) {
		NOTE_LONGEST()
	}
	callsNext--;
	setCodeByte(&backAddress, callsNext->instruction);
	if (timingOn != 0) {
		currentTimed = callsNext->timedBefore;
		timeCounter = &runCounters[callsNext->timedBefore->counter];
	}
	enteredArea = callsNext->caller;
	backAddress = callsNext[-1].returnTo;
	areaStack = callsNext[-1].sp;
	replantPlace = currentTimed->at;
}

/* and goes on where that was called */
static void near goOnAfterReturn(void)
{
	if (callsNext->instruction != (char)INT3)
		runMeasured();
	else if (callsNext->again != 0) {
		setByte(&programCounter, originalByte = callsNext->instruction);
		stepAt = programCounter;
		stepping = 1;
		regsOfDebuggee.flags.trap = 1;
		measureFromHere = 0;
		continueProgram();
	}
}

/* an INT 3 that is no area: if one of the areas returns there, those above it have ended without returning */
static void near pascal unwindTo(address *a)
{
	callFrame *f;

	for (f = callsNext; f > callsBottom; f--)
		if (a->segment == f[-1].returnTo.segment && a->offset == f[-1].returnTo.offset) {
			while (callsNext >= f)
				leaveArea();
			goOnAfterReturn();
		}
}

/* the true byte where an INT 3 is because an area returns there; 0: none does */
static char near pascal byteUnderReturn(address *a)
{
	callFrame *f;

	for (f = callsNext; f > callsBottom; f--)
		if (a->segment == f[-1].returnTo.segment && a->offset == f[-1].returnTo.offset)
			return f[-1].instruction;
	return 0;
}

/* the program is in A. The caller has filled in where it returns to */
static void near pascal enterArea(area far *a)
{
	char c;

	if (callsBottom + CALL_FRAMES - 1 < callsNext)
		stopForUser(PS_TOO_DEEP);
	callsNext->caller = enteredArea;
	if (timingOn != 0) {
		callsNext->timedBefore = currentTimed;
		currentTimed = a;
		timeCounter = &runCounters[a->counter];
	}
	enteredArea = a;
	if (a->options.timing == TIMING_COMBINED) {
		timingOn = 0;
		a->options.timing = TIMING_ACTIVE;
	}
	backAddress = callsNext->returnTo;
	areaStack = callsNext->sp;
	callsNext->again = 0;
	if (callsNext->instruction == (char)INT3 && (c = byteUnderReturn(&backAddress)) != 0) {
		callsNext->again = 1;
		callsNext->instruction = c;
	}
	callsNext++;
}

/* ---- the program's stack */

static void near pascal pushWord(int word)
{
	address at;

	at.segment = programStack;
	at.offset = programSp -= 2;
	writeBlock(&word, &at, sizeof(word));
}

static void near pushFlags(void)
{
	regsOfDebuggee.flags.trap = 0;
	pushWord(FLAGS16);
}

/* is a call through memory or a register before the address? Two to four bytes long */
static int near pascal afterIndirectCall(unsigned segment, unsigned offset, int isFar)
{
	int i;

	for (i = 2; i <= 4; i++)
		if (peekByte(segment, offset - i) == (char)I_GROUP
		    && ((unsigned char)peekByte(segment, offset - i + 1) & MR_OPERATION) == (isFar ? MR_CALL_FAR : MR_CALL))
			return 1;
	return 0;
}

/* RETURNS_UNKNOWN: the program stands at the start of the area; the call that has led here says how it returns */
static void near pascal findReturn(area far *a)
{
	char c;
	address target;
	char isFar, isNear;
	unsigned offset, segment;

#ifndef TDW
	if (linkOpen != 0) {
		if (reportedFlow == -1)
			stopForUser(PS_NO_CALL);
		a->options.returns = reportedFlow;
		return;
	}
#endif
	isFar = 0;
	isNear = 0;
	if (((c = peekByte(programCs, (offset = peekWord(programStack, programSp)) - 3)) == (char)I_CALL || c == (char)INT3) && peekWord(programCs, offset - 2) + offset == programCounter.offset) {
		if (peekByte(programCs, offset - 4) == I_PUSH_CS)
			isFar = 1;
		else
			isNear = 1;
	} else {
		if ((c = peekByte(segment = peekWord(programStack, programSp + 2), (offset = peekWord(programStack, programSp)) - 5))
		    == (char)I_CALL_FAR || c == (char)INT3) {
			target.offset = peekWord(segment, offset - 4);
			target.segment = peekWord(segment, offset - 2);
			if (POINTER(target) == POINTER(programCounter))
				isFar = 1;
		} else if (withOverlays && peekWord(segment, offset) == overlayInstruction && inStub(segment))
			isFar = 1;
	}
	if (!isFar && !isNear) {
		/* bug (read, not run): target may have no value here */
		if (withOverlays && inStub(target.segment)) {
			if (peekWord(target.segment, target.offset) == overlayInstruction)
				target.offset += 2;
			else
				target.offset++;		/* a jump */
			target.offset = peekWord(target.segment, target.offset);
			if (POINTER(target) == POINTER(programAt))
				isFar = 1;
		}
		if (!isNear && !isFar) {
			if (afterIndirectCall(programCs, offset, 0))
				isNear = 1;
			else if (afterIndirectCall(segment, offset, 1))
				isFar = 1;
		}
	}
	if (isFar ^ isNear)
		a->options.returns = isFar ? RETURNS_FAR : RETURNS_NEAR;
	else if (!isFar && !isNear)
		a->options.returns = RETURNS_NEVER;
	else
		stopForUser(PS_NO_CALL);
}

#ifdef BC30
/* the program is at an interrupt, whose INSTRUCTION an INT 3 of the profiler hides */
static void near runInterrupt(char instruction)
{
	unsigned char number;
	address next;

	next = programCounter;
	next.offset++;
#ifdef TDW
	/* any other runs in its place */
	if ((number = readByte(&next)) >= EMULATOR_FIRST && number <= EMULATOR_LAST && !stopPlanted) {
#else
	if ((number = readByte(&next)) < EMULATOR_FIRST || number > EMULATOR_LAST) {
		/* does what the instruction does */
		pushFlags();
		pushWord(next.segment);
		pushWord(next.offset + 1);
		if (linkOpen != 0) {
			address vector;

			vector.segment = 0;
			vector.offset = number * 4;
			readBlock(&programCounter, &vector, 4);
		} else
			POINTER(programCounter) = (void far *)programVector(number);
		regsOfDebuggee.flags.interrupts = 0;
		plantAgain();
	} else if (!stopPlanted) {
#endif
		/* the emulator writes over its interrupts */
		setByte(&programCounter, instruction);
		resumePlace.segment = programCounter.segment;
		resumePlace.offset = programCounter.offset + disassemble(&programCounter, 0, 0);
		resumeByte = byteOf(&resumePlace);
		writeByte(&resumePlace, INT3);
		stopPlanted = 1;
		measureFromHere = 1;
	}
}

/* to the total and to the current area; a counter that is full stays so */
void far pascal addTime(unsigned long t)
{
	if (0xFFFFFFFF - totalTime > t)
		totalTime += t;
	else
		totalTime = 0xFFFFFFFF;
	if (0xFFFFFFFF - timeCounter->time > t)
		timeCounter->time += t;
	else
		timeCounter->time = 0xFFFFFFFF;
}

int far lookForArea(struct search *s)
{
	return (s->found.area = areaFrom(&s->at)) == 0;
}

int far lookForBlock(struct search *s)
{
	return (s->found.block = blockAt(&s->at, 1)) == 0;
}
#endif

/* an INT 3 of the profiler has been reached in active mode, and programCounter is at it. Does not return: it goes on with
   the program or stops for the user */
static void near atBreakpoint(void)
{
	char c;
	area far *a;
	counter far *itsCounter;
	address at, last;
	char returns;
	areaOptions options;

	if (withOverlays)
		codeToStubSegment(&programAt);
	at = programAt;
#ifdef BC30
	if (profileMode == MODE_COVERAGE) {
		unsigned offset = at.offset;
		char instruction;

		if (stopPlanted != 0 && resumePlace.offset == programCounter.offset && resumePlace.segment == programCounter.segment) {
			stopPlanted = 0;
			writeByte(&resumePlace, resumeByte);
			plantAgain();
		}
		saveEmsMap();
		blockNow = blockAt(&at, 1);
		restoreEmsMap();
		if (blockNow == 0 || offset != at.offset) {
			blockSearch.at = at;
			blockSearch.found.area = 0;
			searchTables((int (far *)(void *))lookForBlock, 0, &blockSearch);
			if ((blockNow = blockSearch.found.block) == 0) {
#ifndef TDW
				if (linkOpen == 0 || windowsProgram == 0) {
					programCounter.offset++;
					programAt.offset++;
				}
#endif
				stopForUser(PS_NO_AREA);
			}
		}
		if (countBlock(blockNow)) {
			liftBlock(blockNow, &at);
			runMeasured();
		} else {
			instruction = byteOfBlock(blockNow);
			if (instruction == (char)I_INT)
				runInterrupt(instruction);
			setByte(&programCounter, originalByte = instruction);
			stepAt = programCounter;
			if (!stopPlanted)
				regsOfDebuggee.flags.trap = 1;
			continueProgram();
		}
	}
#endif
	if (!collectingOff)
		ADD_TIME()
	if (stopPlanted != 0 && resumePlace.offset == programCounter.offset && resumePlace.segment == programCounter.segment) {
		stopPlanted = 0;
		writeByte(&resumePlace, resumeByte);
		plantAgain();
	}
	if (at.offset == backAddress.offset && at.segment == backAddress.segment && programSp > areaStack) {
		leaveArea();
		goOnAfterReturn();
	}
	if ((a = areaFrom(&at)) == 0) {
#ifdef BC30
		struct search s;

		unwindTo(&at);
		s.at = at;
		s.found.area = 0;
		searchTables((int (far *)(void *))lookForArea, 0, &s);
		if ((a = s.found.area) == 0) {
#ifndef TDW
			if (linkOpen == 0 || windowsProgram == 0) {
				programCounter.offset++;
				programAt.offset++;
			}
#endif
			stopForUser(PS_NO_AREA);
		}
#else
		unwindTo(&at);
		programCounter.offset++;
		programAt.offset++;
		stopForUser(PS_NO_AREA);
#endif
	}
	switch (a->options.action) {
	case ACTION_ENABLE:
		collectingOff = 0;
		break;
	case ACTION_DISABLE:
		collectingOff = 1;
		break;
	}
	itsCounter = &runCounters[a->counter];
	if (timingOn != 0 && !collectingOff) {
#ifdef BC30
		unsigned long t;
#endif

		itsCounter->calls++;
#ifdef BC30
		LONGEST(t)
#else
		NOTE_LONGEST()
#endif
		itsCounter->timeBefore = itsCounter->time;
#ifdef BC30
		if (currentTimed->options.isWindowProcedure != 0)
			countMessageTime(t, currentTimed);
#endif
	}
	last = replantPlace;
	if (replantPlace.segment != 0 && (!withOverlays || adjustSegment(&last.segment)) && (c = byteOf(&last)) != (char)INT3) {
		area far *before;

		if ((before = areaFrom(&replantPlace)) != 0) {
			before->instruction = c;
			setByte(&last, INT3);
		}
	}
	replantPlace = programAt;
again:
	options = a->options;
	if ((returns = options.returns) == RETURNS_NEVER || callsNext[-1].sp == programSp) {
		if (timingOn != 0) {
			currentTimed = a;
			timeCounter = &runCounters[a->counter];
		}
	} else {
		switch (returns) {
		case RETURNS_FAR: {
			unsigned offset, segment;

			callsNext->instruction = peekByte(segment = callsNext->returnTo.segment = peekWord(programStack, programSp + 2),
				offset = peekWord(programStack, programSp));
			if (withOverlays) {
				if (peekWord(segment, offset) == overlayInstruction) {
					address there;

					callsNext->returnTo.offset = peekWord(segment, offset + 2);
					there = callsNext->returnTo;
					adjustSegment(&there.segment);
					callsNext->instruction = byteOf(&there);
				} else {
					callsNext->returnTo.offset = offset;
					codeToStubSegment(&callsNext->returnTo);
				}
			} else
				callsNext->returnTo.offset = offset;
			callsNext->sp = programSp;
			break;
		}
		case RETURNS_NEAR:
			callsNext->returnTo.segment = programAt.segment;
			callsNext->instruction = peekByte(programCs, callsNext->returnTo.offset = peekWord(programStack, programSp));
			callsNext->sp = programSp;
			break;
		case RETURNS_UNKNOWN:
			findReturn(a);
			goto again;
		}
		enterArea(a);
		setCodeByte(&backAddress, INT3);
	}
	if (!collectingOff && wantedKinds.callers != 0 && options.returns != RETURNS_NEVER && callsNext != callsBottom) {
		callerRecord * far *link;
		area far **from;
		callerRecord *path;
		callFrame *f;

		switch (options.callers) {
		case CALLERS_ONE:
			for (link = &itsCounter->callers; *link != 0; link = &(*link)->next)
				if ((*link)->from[0] == callsNext[-1].caller) {
					(*link)->calls++;
					break;
				}
			if (*link == 0) {
				if ((path = newPath(sizeof(callerRecord))) == 0)
					stopForUser(PS_FULL);
				*link = path;
				path->calls = 1;
				path->depth = 1;
				path->next = 0;
				path->from[0] = callsNext[-1].caller;
			}
			break;
		case CALLERS_ALL:
			for (link = &itsCounter->callers; *link != 0; link = &(*link)->next) {
				from = (*link)->from;
				for (f = callsBottom + 1; f < callsNext; f++, from++)
					if (*from != f->caller)
						break;
				if (f == callsNext) {
					(*link)->calls++;
					goto counted;
				}
			}
			if (*link == 0) {
				/* one more than is needed */
				if ((path = newPath((callsNext - callsBottom) * sizeof(area far *) + sizeof(callerRecord))) == 0)
					stopForUser(PS_FULL);
				*link = path;
				path->calls = 1;
				path->next = 0;
				from = path->from;
				for (f = callsBottom + 1; f < callsNext; f++)
					*from++ = f->caller;
				path->depth = callsNext - callsBottom - 1;
			}
#ifdef BC30
			break;
#endif
		}
	}
counted:
#ifdef BC30
	if (a->options.isWindowProcedure != 0 && !collectingOff)
		countMessage(wordAt(programStack, programSp + 10), a);	/* behind the return address, lParam and wParam */
#endif
	if (options.action == ACTION_STOP) {
		statusToShow = 1;
		stopForUser(PS_LINE);
	}
#ifdef BC30
	if (a->instruction == (char)I_INT)
		runInterrupt(a->instruction);
#else
	if (a->instruction == (char)I_INT) {
		unsigned char number;
		address next;

		next = programCounter;
		next.offset++;
		number = readByte(&next);
		if (number < EMULATOR_FIRST || number > EMULATOR_LAST) {
			/* does what the instruction does */
			pushFlags();
			pushWord(next.segment);
			pushWord(next.offset + 1);
			if (linkOpen != 0) {
				address vector;

				vector.segment = 0;
				vector.offset = number * 4;
				readBlock(&programCounter, &vector, 4);
			} else
				POINTER(programCounter) = (void far *)programVector(number);
			regsOfDebuggee.flags.interrupts = 0;
			plantAgain();
		} else if (!stopPlanted) {
			/* the emulator writes over its interrupts.
			   bug (read, not run): no INT 3 is written to resumePlace, so the program does not stop there */
			resumePlace.segment = programCounter.segment;
			resumePlace.offset = programCounter.offset + disassemble(&programCounter, 0, 0);
			resumeByte = byteOf(&resumePlace);
			stopPlanted = 1;
			measureFromHere = 1;
		}
	}
#endif
	setByte(&programCounter, originalByte = a->instruction);
	stepAt = programCounter;
	if (!stopPlanted) {
		regsOfDebuggee.flags.trap = 1;
		measureFromHere = 0;
	}
	continueProgram();
}

/* the program stops for the user: the current area gets its time */
static void near finishTimes(void)
{
	if (profileMode == MODE_ACTIVE && !collectingOff) {
		ADD_TIME()
		NOTE_LONGEST()
	}
}

/* TIMER.C and the link come here when the program has stopped */
void far reachedBreakpoint(void)
{
	programAt = programCounter;
	switch (programState) {
	case PS_BREAK_KEY2:
		finishTimes();
		stopForUser(PS_ARRIVED);
	case PS_STEP:
		plantAgain();
	case PS_BREAKPOINT:
#ifdef BC30
#ifndef TDW
		if (linkOpen == 0 || windowsProgram == 0) {
			programCounter.offset--;
			programAt.offset--;
		}
#endif
#else
		programCounter.offset--;
		programAt.offset--;
#endif
		atBreakpoint();
	}
	finishTimes();
	stopForUser(programState);
}

/* ---- the paths of callers for the windows */

/* a line for each path to the area: how often, and the names of the callers */
void far pascal listCallers(pairs *list, area far *a)
{
	int number, i;
	char text[LONGEST_CALLERS + 40];
#ifdef BC30
	char name[82];
#endif
	callerRecord *path;
	char *to;

	path = runCounters[a->counter].callers;
	for (number = 1; path != 0; number++) {
		sprintf(text, "%6lu", path->calls);
		to = text + strlen(text);
		*to++ = ' ';
		*to++ = ' ';
		if (path->depth == 0)
			strcpy(to, UNKNOWN_CALLER);
		else {
			for (i = 0; text + LONGEST_CALLERS > to && path->depth > i; i++) {
				if (path->from[i] == &noArea)
					strcpy(to, UNKNOWN_CALLER);
#ifdef BC30
				else {
					addressText(&path->from[i]->at, name, path->from[i]->kind);
					if (!*name)
						strcpy(to, "PROGRAM");
					else {
						strncpy(to, name, sizeof(text) - (to - text) - 40);
						to[sizeof(text) - (to - text) - 40] = 0;
					}
				}
#else
				else {
					addressText(&path->from[i]->at, to, path->from[i]->kind);
					if (!*to)
						strcpy(to, "PROGRAM");
				}
#endif
				to += strlen(to);
				*to++ = ' ';
			}
			*to = 0;
		}
		addPair(list, copyText(text), (void *)number);
		path = path->next;
	}
}

/* paths are counted from 1. 0: there are not so many */
area far ** far pascal callersOfPath(area far *a, int number)
{
	callerRecord *path;
	int i = 0;

	for (path = runCounters[a->counter].callers; path != 0; path = path->next) {
		i++;
		if (number == i)
			return path->from;
	}
	return 0;
}

int far pascal depthOfPath(area far *a, int number)
{
	callerRecord *path;
	int i = 0;

	for (path = runCounters[a->counter].callers; path != 0; path = path->next) {
		i++;
		if (number == i)
			return path->depth;
	}
	return 0;
}

/* ---- overlays */

/* the program's overlay manager has moved the overlay with this stub: INT 3 is not to be left in memory that gets
   something else, and has to be put into the code that has come */
void far pascal overlayMoved(int kind, unsigned segment, unsigned offset)
{
	address at;
	callFrame *f;

#ifndef TDW
	if (!linkOpen) {
		pspNow = getPsp();
		switchPsp(ourPsp);
	}
	if (!collectingOff)
		noteTheOverlay(segment);
#endif
	if (BY_VERSION(profileMode == MODE_ACTIVE, profileMode == MODE_ACTIVE || profileMode == MODE_COVERAGE)) {
		f = callsBottom;
		if (kind == OVERLAY_GOES) {
			liftAreasIn(segment);
			for (; f < callsNext; f++)
				if (f->returnTo.segment == segment)
					setCodeByte(&f->returnTo, f->instruction);
		} else if (kind != 0) {
			at.segment = segment;
			adjustSegment(&at.segment);
			plantAreasIn(segment);
			for (; f < callsNext; f++)
				if (f->returnTo.segment == segment) {
					f->instruction = peekByte(at.segment, at.offset = f->returnTo.offset);
					setByte(&at, INT3);
				}
		}
	}
#ifndef TDW
	if (!linkOpen)
		switchPsp(pspNow);
#endif
}

/* the INT 3 where the areas return to, for all that the program is in */
#ifdef BC30
void far pascal exchangeReturns(int how, segmentMove *move)
#else
void far exchangeReturns(int how)
#endif
{
	address at;
	callFrame *f;
	int isThere;

	if (callsNext != 0 && callsNext != callsBottom)
		for (f = callsNext - 1; f >= callsBottom; f--) {
			at = f->returnTo;
			isThere = 1;
			if (withOverlays)
				isThere = adjustSegment(&at.segment);
			if (isThere)
				switch (how) {
				case PLANT_RETURNS:
					f->instruction = byteOf(&at);
					setByte(&at, INT3);
					break;
				case LIFT_RETURNS:
					setByte(&at, f->instruction);
				}
		}
}
