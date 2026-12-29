/* tprof: seg010 */
/* opts: -mm -O -d -Z -k- -Tm5 */
/* also at: 030F 034B 0387 03C3 03FF 0221 0555 */
/* INTCOUNT.C: counts the interrupts that the program calls, and measures how long each of them takes. Up to five can be
   watched; each has a slot with a handler of its own, which calls the old one between beforeInterrupt() and afterInterrupt().
   The handler of INT 21h also tells the File activity window (FILESWIN.C) about the files.
   -Tm5: see KEYHOOK.C */
#include <dos.h>
#include "ACTIVITY.H"
#include "COLLECT.H"
#include "CONFIG.H"
#include "PROGRAM.H"
#include "REMOTE.H"
#include "TIMER.H"
#include "VECTORS.H"


/* functions of DOS */
#define DOS_CREATE	0x3C
#define DOS_OPEN	0x3D
#define DOS_CLOSE	0x3E
#define DOS_READ	0x3F
#define DOS_WRITE	0x40
#define DOS_END		0		/* these three end the program */
#define DOS_STAY	0x31
#define DOS_EXIT	0x4C
#define DOS_EXEC	0x4B		/* starts another */

#define LONGEST_NAME	81		/* of a file, with its end */
#define FREE_FOR_COUNT	3072		/* bytes of memory that must be left for a new record */

void far interrupt0(void), far interrupt1(void), far interrupt2(void), far interrupt3(void), far interrupt4(void);
void far dosInterrupt(void);

watchedInterrupt interrupts[SLOTS + 1] = {
	{ interrupt0 }, { interrupt1 }, { interrupt2 }, { interrupt3 }, { interrupt4 },
	{ dosInterrupt, 0, 0, INT_DOS }
};

interruptEvent recentEvents[MOST_CALLS];
char onlyFirst;				/* 1: events are not kept when the ring is full. Nothing sets it */
unsigned char eventCount;
list *functionCounts;			/* of subfunctionCount, in the order of compareSubfunctions() */
char _cs *dosSlot;			/* this one, oldOnes, interruptNesting, slotFunctionAt and hookedInterrupts point to the data
					   in afterInterrupt() */
handler _cs *oldOnes;			/* the handlers before these, by slots */
char interruptCount;
address dosFileName;			/* of the call of DOS, DS:DX */
int axOfDos;				/* AX after it */
unsigned callersDs;
struct {
	unsigned carry : 1;		/* an error */
} dosFlagsAfter;
char _cs *interruptNesting;		/* calls of watched interrupts that the program is in now */
char _cs *slotFunctionAt;		/* AH of the call that is inside of each interrupt */
unsigned char nextFree;		/* in recentEvents[] */
unsigned long callTimes[SLOTS + 1];
char outerTotal;			/* calls that the last group was inside of: see newEvent() */
unsigned char _cs *hookedInterrupts;	/* the numbers, by slots; for the monitor */
unsigned callerStackSS, interruptedStackPointer;	/* of the program, while the profiler has its own */
char outerUnused;			/* those of them that have not ended yet */
unsigned long callEndTime;		/* of the call that is being counted */
char finishedSlot;			/* its slot */
unsigned handlerError;			/* what measureHooks() has found: ticks to take off from each time */

/* findSorted() of SEARCH.C, here a second time, perhaps because this one is always in memory */
void far * far pascal findCount(void *key, char far *array, int count, int size, comparison compare)
{
	register int left = count, half;
	char far *base, far *probe;
	int order;

	lastProbe = 0;
	if (left > 0)
		base = array;
	while (left > 0) {
		half = left >> 1;
		probe = base + half * size;
		lastProbe = probe;
		order = compare(key, probe);
		if (order == 0)
			return probe;
		if (order < 0)
			left = half;
		else {
			base = probe + size;
			left = left - half - 1;
		}
	}
	return 0;
}

static void near pascal interruptDone(int slot);

/* the end of all handlers, with the slot in AX. Under the return address are AX as the interrupt has left it and what the INT of
   the program has pushed: it goes back to the program itself */
static void near afterInterrupt(void)
{
	asm	pop	di			/* the compiler pushed them */
	asm	pop	si
	asm	push	bx
	asm	push	dx
	asm	push	ds
	asm	push	es
	asm	mov	dx, DGROUP
	asm	mov	ds, dx
	asm	mov	DGROUP:finishedSlot, al
	if (programRunning) {
		programRunning = 0;
		asm	mov	DGROUP:callerStackSS, ss
		asm	mov	DGROUP:interruptedStackPointer, sp
		if (monitorRuns == 0) {
			asm	mov	ss, dx
			asm	mov	sp, DGROUP:ownSP
		}
		asm	push	cx
		asm	push	si
		asm	push	di
		interruptDone(finishedSlot);
		asm	pop	di
		asm	pop	si
		asm	pop	cx
		asm	mov	ss, DGROUP:callerStackSS
		asm	mov	sp, DGROUP:interruptedStackPointer
		programRunning = 1;
	}
	asm	mov	bx, offset slotDepth
	asm	add	bl, DGROUP:finishedSlot	/* BL is enough: no multiple of 256 is near. SAME_256 of ../td/tools/link.py checks it */
#ifdef CORRECTED
	asm	adc	bh, 0
#endif
	asm	cmp	byte ptr cs:[bx], 0
	asm	je	slotIsFree
	asm	dec	byte ptr cs:[bx]
slotIsFree:
	asm	mov	bx, offset depthNow
	asm	cmp	byte ptr cs:[bx], 0
	asm	je	noneRuns
	asm	dec	byte ptr cs:[bx]
noneRuns:
	asm	cmp	DGROUP:monitorRuns, 0
	asm	pop	es
	asm	pop	ds
	asm	pop	dx
	asm	pop	bx
	asm	pop	ax			/* the return address */
	asm	pop	ax
	asm	je	toProgram
	asm	push	bx
	asm	mov	bx, MONITOR_RETURN
	asm	int	MONITOR
toProgram:
	asm	iret
	/* match: with `6 dup (0)' TASM would write a record of another kind, and the relocations would have another order */
	asm	oldHandlerTable		dd	0, 0, 0, 0, 0, 0	/* the handlers before these, by slots */
	asm	public	slotDepth
	asm	slotDepth	db	0, 0, 0, 0, 0, 0	/* calls of each interrupt that the program is in */
	asm	slotInt		db	0, 0, 0, 0, 0	/* the numbers, for the monitor */
	asm	slotFunction	db	0, 0, 0, 0, 0, 0	/* AH of each when it was called */
	asm	hasMonitor	db	0		/* monitorRuns */
	asm	depthNow	db	0		/* the sum of slotDepth[] */
	asm	slotOfDos	db	0		/* the slot of INT 21h: DOS_SLOT, or the one it is watched in */
	asm	dosCounts	db	0		/* this call of DOS is measured */
}

/* a watched interrupt is called: AX its slot, DH its function. Keeps the registers but AX. Only the outermost of the calls of the
   same interrupt is measured */
static void far beforeInterrupt(void)
{
	asm	pushf
	asm	push	bx
	asm	mov	bx, ax
	asm	add	bx, offset slotDepth
	asm	cmp	byte ptr cs:[bx], 0
	asm	jne	isInside
	asm	push	bx
	asm	mov	bx, ax
	asm	add	bx, offset slotFunction
	asm	mov	cs:[bx], dh
	asm	mov	bx, ax
	asm	shl	bx, 1
	asm	shl	bx, 1
	asm	push	ds
	asm	mov	ax, DGROUP
	asm	mov	ds, ax
	asm	add	bx, offset DGROUP:callTimes
	asm	mov	word ptr DGROUP:clockTarget, bx
	if (!profileMode)
		readClock();
	else {
		asm	mov	bx, word ptr DGROUP:clockTarget
		asm	mov	ax, word ptr DGROUP:totalTime + 2
		asm	mov	[bx + 2], ax
		asm	mov	ax, word ptr DGROUP:totalTime
		asm	mov	[bx], ax
	}
	asm	pop	ds
	asm	pop	bx
isInside:
	asm	inc	byte ptr cs:[bx]
	asm	mov	bx, offset depthNow
	asm	inc	byte ptr cs:[bx]
	asm	pop	bx
	asm	popf
}

/* the flags that the program's INT has pushed, behind this return address */
static void near getProgramsFlags(void)
{
	asm	push	bp
	asm	mov	bp, sp
	asm	push	word ptr [bp + 8]
	asm	popf
	asm	pop	bp
}

/* the other way round, when AX has been pushed */
static void near setProgramsFlags(void)
{
	asm	push	bp
	asm	pushf
	asm	pop	ax
	asm	mov	bp, sp
	asm	mov	[bp + 10], ax
	asm	pop	bp
}

#define HIGH_BYTE(n)	(((unsigned char *)&(n))[1])

/* DOS is called: tells FILESWIN.C. regsOfDebuggee has its registers */
static void near fileCallBegins(void)
{
	if (!collectingOff && profileMode != MODE_COVERAGE)
		switch (HIGH_BYTE(regsOfDebuggee.eax)) {
		case DOS_CREATE:
		case DOS_OPEN:
			dosFileName.segment = callersDs;
			dosFileName.offset = REG16(edx);
			fileOpens();
			break;
		case DOS_CLOSE:
			fileCloses(REG16(ebx));
			break;
		case DOS_READ:
			fileReads(REG16(ebx));
			break;
		case DOS_WRITE:
			fileWrites(REG16(ebx));
		}
}

/* INT 21h, for every slot. The functions that do not come back in the usual way, or not soon, are not
   measured */
void far dosInterrupt(void)
{
	asm	pop	di			/* the compiler pushed them */
	asm	pop	si
	asm	call	near ptr getProgramsFlags
	asm	pushf
	asm	mov	byte ptr cs:dosCounts, 0
	asm	cmp	ah, DOS_END
	asm	je	toOldDos
	asm	cmp	ah, DOS_STAY
	asm	je	toOldDos
	asm	cmp	ah, DOS_EXEC
	asm	je	toOldDos
	asm	cmp	ah, DOS_EXIT
	asm	je	toOldDos
	asm	mov	byte ptr cs:dosCounts, 1
	asm	push	ax
	asm	push	bx
	asm	push	cx
	asm	push	dx
	asm	push	si
	asm	push	di
	asm	push	ds
	asm	push	es
	asm	push	ds
	asm	mov	cx, DGROUP
	asm	mov	ds, cx
	asm	pop	word ptr DGROUP:callersDs
	asm	cmp	DGROUP:programRunning, 0
	asm	jne	measured
	asm	mov	byte ptr cs:dosCounts, 0
	asm	jmp	short popAll
toOldDos:
	asm	jmp	short callDos
measured:
	asm	mov	DGROUP:programRunning, 0
	asm	mov	word ptr DGROUP:regsOfDebuggee.edx, dx
	asm	mov	word ptr DGROUP:regsOfDebuggee.ebx, bx
	asm	mov	word ptr DGROUP:regsOfDebuggee.eax, ax
	asm	mov	DGROUP:callerStackSS, ss
	asm	mov	DGROUP:interruptedStackPointer, sp
	asm	cmp	DGROUP:monitorRuns, 0
	asm	jne	ownStack
	asm	mov	ss, cx
	asm	mov	sp, DGROUP:ownSP
ownStack:
	asm	mov	dx, ax
	asm	xor	ah, ah
	asm	mov	al, byte ptr cs:slotOfDos
	asm	call	far ptr beforeInterrupt
	asm	call	near ptr fileCallBegins
	asm	mov	ss, DGROUP:callerStackSS
	asm	mov	sp, DGROUP:interruptedStackPointer
	asm	mov	DGROUP:programRunning, 1
popAll:
	asm	pop	es
	asm	pop	ds
	asm	pop	di
	asm	pop	si
	asm	pop	dx
	asm	pop	cx
	asm	pop	bx
	asm	pop	ax
callDos:
	asm	cmp	byte ptr cs:hasMonitor, 0
	asm	jne	dosByMonitor
	asm	popf
	asm	pushf
	asm	cli
	asm	call	dword ptr cs:oldHandlerTable + DOS_SLOT * 4
	asm	jmp	short dosReturns
dosByMonitor:
	asm	popf
	asm	push	bx
	asm	mov	bl, MONITOR_CALL
	asm	mov	bh, INT_DOS
	asm	int	MONITOR
dosReturns:
	asm	push	ax
	asm	push	ds
	asm	push	ax
	asm	pushf
	asm	mov	ax, DGROUP
	asm	mov	ds, ax
	asm	pop	word ptr DGROUP:dosFlagsAfter
	asm	pop	word ptr DGROUP:axOfDos
	asm	pop	ds
	asm	call	near ptr setProgramsFlags
	asm	cmp	byte ptr cs:dosCounts, 0
	asm	jne	countDos
	asm	push	ds
	asm	mov	ax, DGROUP
	asm	mov	ds, ax
	asm	cmp	DGROUP:monitorRuns, 0
	asm	pop	ds
	asm	pop	ax
	asm	je	backToProgram
	asm	push	bx
	asm	mov	bx, MONITOR_RETURN
	asm	int	MONITOR
backToProgram:
	asm	iret
countDos:
	asm	xor	ah, ah
	asm	mov	al, byte ptr cs:slotOfDos
	asm	call	near ptr afterInterrupt	/* does not come back */
}

/* the handler of a slot */
#define SLOT_HANDLER(name, slot)			\
void far name(void)					\
{							\
	asm	call	near ptr getProgramsFlags;	\
	asm	push	ax;				\
	asm	push	dx;				\
	asm	mov	dx, ax;				\
	asm	mov	ax, 0;				\
	asm	mov	al, slot;			\
	asm	call	far ptr beforeInterrupt;	\
	asm	pop	dx;				\
	asm	pop	ax;				\
	asm	pushf;					\
	asm	cmp	byte ptr cs:hasMonitor, 0;	\
	asm	jne	byMonitor;			\
	asm	popf;					\
	asm	pushf;					\
	asm	cli;					\
	asm	call	dword ptr cs:oldHandlerTable + slot * 4; \
	asm	jmp	short returned;			\
byMonitor:						\
	asm	popf;					\
	asm	push	bx;				\
	asm	mov	bl, MONITOR_CALL;		\
	asm	mov	bh, byte ptr cs:slotInt + slot;	\
	asm	int	MONITOR;			\
returned:						\
	asm	push	ax;				\
	asm	call	near ptr setProgramsFlags;	\
	asm	mov	ax, slot;			\
	asm	call	near ptr afterInterrupt;	\
}
SLOT_HANDLER(interrupt0, 0)
SLOT_HANDLER(interrupt1, 1)
SLOT_HANDLER(interrupt2, 2)
SLOT_HANDLER(interrupt3, 3)
SLOT_HANDLER(interrupt4, 4)

/* ---- the last calls */

int far pascal eventIndex(register int n)
{
	register int index = nextFree - eventCount + n - 1;

	return index < 0 ? index + MOST_CALLS : index;
}

/* the place for the call that has just ended. Calls inside of others end before them but have begun later, and the ring is in the
   order of the beginnings: when the innermost ends, places are kept for all that it is inside of. 0: the ring is full */
interruptEvent * far newEvent(void)
{
	register int index = nextFree;

	if (!outerUnused) {
		if (*interruptNesting > 1) {
			index += outerUnused = outerTotal = *interruptNesting - 1;
			nextFree += outerUnused;
		}
		nextFree++;
	} else
		index -= outerTotal - --outerUnused + 1;
	if (eventCount < MOST_CALLS)
		eventCount++;
	else if (onlyFirst)
		return 0;
	if (index < 0)
		index += MOST_CALLS;
	if (nextFree >= MOST_CALLS)
		nextFree -= MOST_CALLS;
	return &recentEvents[index % MOST_CALLS];
}

static void near pascal addEvent(int number, unsigned long at, unsigned long took, char function)
{
	register interruptEvent *e;

	if ((e = newEvent()) != 0) {
		e->number = number;
		e->took = took;
		e->at = at;
		if (!profileMode)
			e->at += totalTime - startTicks;
		e->function = function;
		e->level = *interruptNesting - 1;
	}
}

/* ---- the counts */

int far pascal compareSubfunctions(register subfunctionCount *a, subfunctionCount * far *element)
{
	register subfunctionCount *b = *element;
	int difference;

	if ((difference = a->number - b->number) == 0)
		difference = a->function - b->function;
	return difference;
}

/* 0 when too little memory is left */
void * far newCount(register int size)
{
	return freeMemory() >= FREE_FOR_COUNT ? newZeroed(size) : 0;
}

/* the counts of a subfunction, which may be new; or 0.
   bug (read, not run): when there is no memory for its place in the list, it is given back all the same, after dispose() */
subfunctionCount * far countOf(char number, char function)
{
	subfunctionCount key;
	void **found;
	list *one;
	register subfunctionCount *s = 0;
	register int at;

	found = functionCounts->items;
	at = listCount(functionCounts);
	key.number = number;
	key.function = function;
	found = (void **)findCount(&key, (char far *)functionCounts->items, at, sizeof(void *), (comparison)compareSubfunctions);
	if (found)
		s = *found;
	else if ((s = newCount(sizeof(subfunctionCount))) != 0) {
		if ((one = newList(1)) != 0) {
			key.calls = key.time = 0;
			*s = key;
			if (at && lastProbe)
				at = ((int)lastProbe - (int)functionCounts->items) / (int)sizeof(void *)
					+ (compareSubfunctions(&key, lastProbe) > 0);
			if (addItem(one, s) && insertList(functionCounts, one, at))
				return s;
			disposeList(one);
		}
		dispose(s);
	}
	return s;
}

/* DOS has done its work: tells FILESWIN.C.
   bug (read, not run): for a close it is an error when AX is not 0, but DOS leaves AX as it likes. Nothing looks at it */
static void near pascal fileCallEnds(register int slot, register int function)
{
	char name[LONGEST_NAME];

	if (!collectingOff && interrupts[slot].number == INT_DOS && wantedKinds.files && profileMode != MODE_COVERAGE)
		switch (function) {
		case DOS_CREATE:
		case DOS_OPEN:
			readBlock(name, &dosFileName, sizeof(name));
			fileOpened(axOfDos, name, !dosFlagsAfter.carry ? function == DOS_OPEN ? FO_OPENED : FO_CREATED : FO_FAILED);
			break;
		case DOS_CLOSE:
			fileClosed(axOfDos == 0 ? 1 : 0);
			break;
		case DOS_READ:
			fileWasRead(axOfDos, !dosFlagsAfter.carry ? 1 : 0);
			break;
		case DOS_WRITE:
			fileWasWritten(axOfDos, !dosFlagsAfter.carry ? 1 : 0);
		}
}

/* counts a call that has ended, on the profiler's stack */
static void near pascal interruptDone(register int slot)
{
	unsigned long took;
	char function;
	register subfunctionCount *s;

	if (!collectingOff) {
		if (!profileMode) {
			clockTarget = (long *)&callEndTime;
			readClock();
			took = callEndTime - callTimes[slot];
			if (handlerError >= took) {
				took = 1;
				callEndTime = callTimes[slot] + 1;
			} else {
				took -= handlerError;
				callEndTime -= handlerError;
			}
		} else
			took = (*clockTarget = totalTime) - callTimes[slot];
		function = slotFunctionAt[slot];
		if (slot != DOS_SLOT) {
			interrupts[slot].time += took;
			interrupts[slot].calls++;
			if (interrupts[slot].bySubfunction)
				if ((s = countOf(interrupts[slot].number, function)) != 0) {
					s->calls++;
					s->time += took;
				}
			addEvent(interrupts[slot].number, callTimes[slot], took, function);
		}
		fileCallEnds(slot, function);
	}
}

void far clearInterruptCounts(void)
{
	register int i;
	register window *w;

	for (i = 0; i < SLOTS; i++)
		interrupts[i].calls = interrupts[i].time = 0;
	disposeListAndItems(functionCounts);
	functionCounts = newList(SLOTS);
	*interruptNesting = 0;
	outerTotal = outerUnused = nextFree = eventCount = 0;
	if ((w = findKind(W_INTERRUPTS)) != 0)
		renewInterruptCounts(w);
}

/* the number of the interrupt that is to be hooked for a slot, or 0 */
static int near pascal wantedNumber(register int slot)
{
	return interrupts[slot].collects ? interrupts[slot].number : 0;
}

/* sets the pointers to the data in afterInterrupt(), as C has no names for them */
void far startInterruptLists(void)
{
	asm	push	si
	asm	push	di
	asm	mov	word ptr DGROUP:oldOnes, offset oldHandlerTable
	asm	mov	word ptr DGROUP:interruptNesting, offset depthNow
	asm	mov	word ptr DGROUP:slotFunctionAt, offset slotFunction
	asm	mov	word ptr DGROUP:hookedInterrupts, offset slotInt
	asm	mov	word ptr DGROUP:dosSlot, offset slotOfDos
	asm	mov	al, DGROUP:monitorRuns
	asm	mov	byte ptr cs:hasMonitor, al
	functionCounts = newList(SLOTS);
	inInterrupt = interruptNesting;
	asm	pop	di
	asm	pop	si
}

/* ---- hooking them, each time when the program goes on */

static void near pascal hookInterrupt(register int slot, register int number)
{
	if (!linkOpen) {
		if (monitorRuns)
			setMonitorVector(number, (handler)interrupts[slot].handler);
		else {
			farMemmove(&oldOnes[slot], (void far *)(unsigned long)(unsigned)(number * 4), sizeof(handler));
			setVector(number, (handler)interrupts[slot].handler);
		}
	} else
		countInterruptCalls(number);
}

void far startInterruptCounts(void)
{
	int slot;
	register int number, wantsDos;

	wantsDos = wantedKinds.files;
	*dosSlot = DOS_SLOT;
	if (wantedKinds.interrupts)
		for (slot = 0; slot < interruptCount; slot++)
			if ((number = wantedNumber(slot)) > 0)
				if (number == INT_DOS) {
					*dosSlot = slot;
					wantsDos = 1;
				} else
					hookInterrupt(slot, number);
	if (wantsDos)
		hookInterrupt(DOS_SLOT, INT_DOS);
}

/* the program may have a handler of its own there now; then it stays */
static void near pascal unhookInterrupt(register int slot, register int number)
{
	if (!linkOpen) {
		if (monitorRuns)
			clearMonitorVector(number);
		else if (vectorOf(number) == (handler)interrupts[slot].handler)
			setVector(number, oldOnes[slot]);
	} else
		finishCounting(number);
}

void far stopInterruptCounts(void)
{
	int number;
	register int slot, wantsDos;

	wantsDos = wantedKinds.files;
	if (wantedKinds.interrupts)
		for (slot = 0; slot < interruptCount; slot++)
			if ((number = wantedNumber(slot)) > 0)
				if (number != INT_DOS)
					unhookInterrupt(slot, number);
				else
					wantsDos = 1;
	if (wantsDos)
		unhookInterrupt(DOS_SLOT, INT_DOS);
}

/* ---- for the window */

int far subfunctionsSeen(void)
{
	return listCount(functionCounts);
}

void far pascal interruptName(char *to, register int n)
{
	unsigned char number;
	register numberName *p = commonInterrupts;

	number = interrupts[n - 1].number;
	while (p->name) {
		if (p->number == number) {
			strcpy(to, p->name);
			return;
		}
		p++;
	}
	sprintf(to, "INT %XH", interrupts[n - 1].number);
}

/* in the order of the numbers: callName() needs it */
numberName dosFunctions[] = {
	{ "SetVec", 0x25 }, { "GetDate", 0x2A }, { "SetDate", 0x2B }, { "GetTime", 0x2C }, { "SetTime", 0x2D },
	{ "GetVec", 0x35 }, { "MkDir", 0x39 }, { "RmDir", 0x3A }, { "ChDir", 0x3B }, { "Creat", 0x3C }, { "Open", 0x3D },
	{ "Close", 0x3E }, { "Read", 0x3F }, { "Write", 0x40 }, { "Del", 0x41 }, { "Move", 0x42 }, { "ChMod", 0x43 },
	{ "Ioctl", 0x44 }, { "Dup", 0x45 }, { "CDup", 0x46 }, { "CurDir", 0x47 }, { "Alloc", 0x48 }, { "FreeMem", 0x49 },
	{ "SetBlk", 0x4A }, { "FindFst", 0x4E }, { "FindNxt", 0x4F }, { "Rename", 0x56 },
	{ 0 }
};

void far pascal callName(char *to, int number, register int function)
{
	int found = 0;
	register numberName *p;

	if (number == INT_DOS)
		for (p = dosFunctions; p->name; p++) {
			if (p->number == function) {
				strcpy(to, p->name);
				found = 1;
				break;
			}
			if (p->number > function)
				break;
		}
	if (!found)
		sprintf(to, "INT %.2XH/%.2XH", number, function);
}

void far pascal subfunctionLine(register char *to, int n, unsigned long *time, unsigned long *calls)
{
	char name[12];
	register subfunctionCount *s;

	if ((s = listItem(functionCounts, n)) != 0) {
		callName(name, s->number, s->function);
		sprintf(to, "%-11s", name);
		*calls = s->calls;
		*time = s->time;
	} else
		*to = 0;
}

/* ---- from TDREMOTE */

/* bug (read, not run): a NUMBER from 80h on is a negative int, which watchedBy() does not find */
void far pascal interruptPacket(register remoteCall *p)
{
	subfunctionCount *s;
	register int slot;

	slot = watchedBy(p->number) - 1;
	if (slot == -1 && p->number == INT_DOS)
		slot = DOS_SLOT;
	if (!collectingOff && slot != -1) {
		*interruptNesting = p->depth;
		axOfDos = p->answer;
		REG16(ebx) = p->bx;
		dosFileName = p->name;
		*(unsigned *)&dosFlagsAfter = p->flags;
		if (wantedKinds.interrupts) {
			interrupts[slot].time += p->took;
			interrupts[slot].calls++;
			if (interrupts[slot].bySubfunction)
				if ((s = countOf(interrupts[slot].number, p->function)) != 0) {
					s->calls++;
					s->time += p->took;
				}
			addEvent(interrupts[slot].number, totalTime + p->at, p->took, p->function);
		}
		fileCallEnds(slot, p->function);
	}
}

void far pascal filePacket(register int ax, register int bx)
{
	programAx = ax;
	REG16(ebx) = bx;
	fileCallBegins();
}

/* ---- records in files, as in the configuration file (CONFFILE.C): an id, a length and the data */

/* in a file .tfa: which interrupts are watched. The first is WATCHED_BEGIN */
#define WI_INTERRUPT	0x7001		/* a watchedInterrupt */
#define WI_END		0x7002

int far pascal writeInterrupts(register int file)
{
	register int i;

	writeRecordToFile(file, WATCHED_BEGIN, 0, 0);
	for (i = 0; i < interruptCount; i++)
		writeRecordToFile(file, WI_INTERRUPT, sizeof(watchedInterrupt), &interrupts[i]);
	writeRecordToFile(file, WI_END, 0, 0);
}

/* bug (read, not run): more than five in the file go over the end of interrupts[] */
int far pascal readInterrupts(int file)
{
	unsigned id;
	int length;
	watchedInterrupt record;
	register int failed = 0, n;

	clearInterruptCounts();
	interruptCount = 0;
	while ((id = readHeader(file, &length)) != WI_END) {
		n = 0;
		if (id == WI_INTERRUPT) {
			readRecordFromFile(file, n = smaller(length, sizeof(watchedInterrupt)), &record);
			hookedInterrupts[interruptCount] = interrupts[interruptCount].number = record.number;
			if (n == sizeof(watchedInterrupt)) {
				wantedKinds.interrupts = 1;
				interrupts[interruptCount].collects = record.collects;
				interrupts[interruptCount].bySubfunction = record.bySubfunction;
			}
			interruptCount++;
		} else {
			failed = 1;
			break;
		}
		if (!skipRecord(file, length - n))
			failed = 1;
	}
	return failed;
}

/* in a file .tfs: the counts. The first is COUNTS_BEGIN */
#define IC_CALLS	0x5001
#define IC_TIME		0x5002
#define IC_FUNCTION	0x5003		/* only of a subfunction */
#define IC_NUMBER	0x5004		/* the last one of the interrupt or the subfunction */
#define IC_EVENT	0x5005
#define IC_END		0x5006

void far pascal writeInterruptCounts(register int file)
{
	int count;
	register int i;

	count = listCount(functionCounts);
	writeRecordToFile(file, COUNTS_BEGIN, 0, 0);
	for (i = 0; i < interruptCount; i++) {
		writeRecordToFile(file, IC_CALLS, sizeof(long), &interrupts[i].calls);
		writeRecordToFile(file, IC_TIME, sizeof(long), &interrupts[i].time);
		writeRecordToFile(file, IC_NUMBER, sizeof(char), &interrupts[i].number);
	}
	for (i = 1; i <= count; i++) {
		subfunctionCount *s = listItem(functionCounts, i);

		writeRecordToFile(file, IC_CALLS, sizeof(long), &s->calls);
		writeRecordToFile(file, IC_TIME, sizeof(long), &s->time);
		writeRecordToFile(file, IC_FUNCTION, sizeof(char), &s->function);
		writeRecordToFile(file, IC_NUMBER, sizeof(char), &s->number);
	}
	for (i = 1; i <= eventCount; i++) {
		interruptEvent *e = &recentEvents[eventIndex(i)];

		writeRecordToFile(file, IC_EVENT, sizeof(interruptEvent), e);
	}
	writeRecordToFile(file, IC_END, 0, 0);
}

/* bugs (read, not run): as in interruptPacket(), the counts of a NUMBER from 80h on are lost; and nothing is done against no
   memory for a subfunction, whose counts go to address 0 then */
int far pascal readInterruptCounts(register int file)
{
	window *w;
	int failed = 0;
	int done = 0;
	int length;
	int isSubfunction = 0;
	unsigned long time = 0;
	unsigned long calls = 0;
	char number;
	char function;
	interruptEvent *e;
	int n;

	clearInterruptCounts();
	while (!done) {
		n = 0;
		switch (readHeader(file, &length)) {
		case IC_NUMBER:
			readRecordFromFile(file, n = smaller(length, sizeof(char)), &number);
			if (!isSubfunction) {
				int slot;

				if ((slot = watchedBy(number) - 1) != -1) {
					interrupts[slot].time = time;
					interrupts[slot].calls = calls;
				}
			} else {
				subfunctionCount *s;

				s = countOf(number, function);
				s->calls = calls;
				s->time = time;
				isSubfunction = 0;
			}
			time = calls = 0;
			break;
		case IC_TIME:
			readRecordFromFile(file, n = smaller(length, sizeof(long)), &time);
			break;
		case IC_CALLS:
			readRecordFromFile(file, n = smaller(length, sizeof(long)), &calls);
			break;
		case IC_FUNCTION:
			readRecordFromFile(file, n = smaller(length, sizeof(char)), &function);
			isSubfunction = 1;
			break;
		case IC_EVENT: {
			interruptEvent record;

			readRecordFromFile(file, n = smaller(length, sizeof(interruptEvent)), &record);
			if ((e = newEvent()) != 0)
				*e = record;
			break;
		}
		case IC_END:
			done = 1;
			break;
		default:
			failed = 1;
		}
		if (!skipRecord(file, length - n))
			failed = 1;
	}
	if ((w = findKind(W_INTERRUPTS)) != 0)
		renewInterruptCounts(w);
	return failed;
}

/* ---- the list of watched interrupts */

/* bug (read, not run): the numbers for the monitor, hookedInterrupts[], stay where they were: with TD386 a slot then calls
   the old handler of another interrupt */
void far pascal removeInterrupt(register int slot)
{
	register int i;
	void (far *own)(void);

	if (interruptCount != 0) {
		for (i = slot; i < SLOTS - 1; i++) {
			own = interrupts[i].handler;
			interrupts[i] = interrupts[i + 1];
			interrupts[i].handler = own;
		}
		interrupts[SLOTS - 1].number = 0;
		interruptCount--;
	}
}

void far pascal addInterrupt(int number)
{
	register watchedInterrupt *p;

	if (!watchedBy(number)) {
		p = &interrupts[interruptCount];
		hookedInterrupts[interruptCount] = p->number = number;
		p->time = p->calls = 0;
		p->collects = 1;
		p->bySubfunction = 1;
		interruptCount++;
	}
}

int far watchedBy(register int number)
{
	register int i;

	for (i = 0; i < interruptCount; i++)
		if (interrupts[i].number == number)
			return i + 1;
	return 0;
}

int far interruptsWatched(void)
{
	return interruptCount;
}

void far removeAllInterrupts(void)
{
	clearInterruptCounts();
	interruptCount = 0;
}

/* ---- the time that the counting takes. measureHooks() runs through a copy of what the handlers do between the two
   readings of the clock: instructions without effect stand for those that would do harm */

static void near pascal copyOfInterruptDone(int slot)
{
	unsigned long now;

	if (!collectingOff && !profileMode)
		asm	jmp	short $+2
	now = *(clockTarget = &startTicks);
	readClockHere();
}

static void near copyOfSetFlags(void)
{
	asm	push	bp
	asm	pushf
	asm	pop	ax
	asm	mov	bp, sp
	asm	mov	[bp - 2], ax
	asm	pop	bp
}

static void far copyOfAfterInterrupt(void)
{
	asm	push	ax
	asm	pop	ax
	asm	push	ax
	asm	pop	ax
	asm	push	ax
	asm	pop	ax
	asm	push	ax
	asm	pop	ax
	asm	mov	dx, DGROUP
	asm	mov	ds, dx
	asm	mov	DGROUP:finishedSlot, al
	asm	cmp	DGROUP:programRunning, 0
	asm	je	$+2
	programRunning = 0;
	asm	mov	DGROUP:callerStackSS, ss
	asm	mov	DGROUP:interruptedStackPointer, sp
	if (monitorRuns == 0) {
		asm	mov	ax, dx
		asm	mov	ax, DGROUP:ownSP
	}
	copyOfInterruptDone(finishedSlot);
}

void far measureHooks(void)
{
	char again;

	if (linkOpen == 0) {
		measureFromHere = 1;
		useTimerForClock();
		do {
			again = 0;
			clockTarget = &endTicks;
			asm	cli
			readClockHere();
			asm	push	ax
			asm	pop	ax
			asm	mov	dx, ax
			asm	mov	ax, 0
			asm	mov	al, 0
			asm	push	ax
			asm	pop	ax
			asm	mov	bx, ax
			asm	add	bx, offset slotDepth
			asm	cmp	byte ptr cs:[bx], 0
			asm	jne	next
next:
			asm	push	bx
			asm	pop	bx
			asm	mov	bx, ax
			asm	add	bx, offset slotFunction
			asm	mov	cs:[bx], al
			asm	mov	bx, ax
			asm	shl	bx, 1
			asm	shl	bx, 1
			asm	add	bx, offset DGROUP:callTimes
			asm	mov	word ptr DGROUP:clockTarget, bx
			asm	mov	ax, DGROUP
			asm	mov	ds, ax
			if (monitorRuns != 0) {
				asm	xor	di, di
				asm	mov	ax, 8000h
				asm	mov	es, ax
				asm	mov	bx, MONITOR_PEEK
				asm	int	MONITOR
				asm	xor	di, di
				asm	mov	es, ax
				asm	mov	bx, MONITOR_PEEK
				asm	int	MONITOR
			}
			asm	call	near ptr copyOfSetFlags
			asm	mov	ax, 0
			copyOfAfterInterrupt();
			asm	and	al, 1			/* the clock has just gone on by a tick: not a good value */
			asm	mov	again, al
			asm	sti
		} while (again);
		handlerError = startTicks - endTicks;
		useTimerForBios();
	}
}
