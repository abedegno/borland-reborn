/* target: ovr108 */
/* opts: -mm -O -d -Y -Z */
/* HISTORY.C: the execution history, from which the debugger can take instructions back (UNDOSTEP.C). It is a ring of bytes,
   32 KB of expanded memory or 4 KB without. For each instruction there is a stepRecord with the registers and the memory
   that it is going to change */
#include <dos.h>
#include <alloc.h>
#include "SYMBOLS.H"
#include "DISASM.H"
#include "HISTORY.H"
#include "OVERLAYS.H"
#include "HISTWIN.H"
#include "TOOLS.H"

#define EMS_PAGES	2
#define EMS_BYTES	0x8000
#define NEAR_BYTES	0x1000		/* without expanded memory */

/* 1 when the N bytes from RECORD on do not go over the place where the newest bytes meet the oldest */
int far pascal isInHistory(char far *record, register int n)
{
	return record && (FP_OFF(record) > historyEnd || FP_OFF(record) + n - 1 <= historyEnd);
}

/* the byte AT bytes behind RECORD, which may be at the start of the ring again */
static void near pascal putByte(char far *record, register unsigned at, char c)
{
	FP_OFF(record) = ((long)FP_OFF(record) + at - historyStart) % (long)historySize + historyStart;
	*record = c;
}

/* write N bytes at *AT, and move *AT behind them */
static void near pascal putBytes(char far *record, register unsigned *at, register int n, char *from)
{
	int wraps;

	wraps = (long)FP_OFF(record) + *at + n > (long)historyStart + historySize;
	if (!wraps) {
		farMemmove(record + *at, from, n);
		*at += n;
	} else
		while (n--)
			putByte(record, (*at)++, *from++);
}

static void near pascal putRegister(unsigned number, int set, char far *record, unsigned *at)
{
	register int n;
	register char *from;

	switch (set) {
	case SR_FPU:
		n = FPU_REGISTER_BYTES;
		from = fpuRegisters[number];
		break;
	case SR_LOW_BYTES:
		n = 1;
		from = byteRegisters[number];
		break;
	case SR_HIGH_BYTES:
		n = 1;
		from = byteRegisters[number + 4];
		break;
	case SR_WORDS:
		n = 2;
		from = wordRegisters[number];
		break;
	case SR_LONGS:
		n = 4;
		from = wordRegisters[number];
		break;
	}
	putBytes(record, at, n, from);
}

static void near pascal putSegmentRegister(register int number, char far *record, register unsigned *at)
{
	putBytes(record, at, 2, segmentRegisters[number]);
}

/* bring the ring into the page frame */
void far mapHistoryInFrame(void)
{
	unsigned page;

	if (historyInEms) {
		for (page = 0; page < historyPages; page++)
			mapPage(historyEms, page, page, historyPages);
		forgetSymbolPage();
	}
}

/* an address, a length and the bytes that are there */
static void near pascal putMemory(char far *record, unsigned *at, register address *place, register int *n)
{
	address from;
	int left;
	char c;

	from = *place;
	left = *n;
	putBytes(record, at, sizeof(address), (char *)place);
	putBytes(record, at, 2, (char *)n);
	while (left--) {
		c = readByte(&from);
		from.offset++;
		putBytes(record, at, 1, &c);
	}
}

/* write a record for the instruction that is going to run. WHAT are its registers, for F2; TO and N are the memory that it
   writes. With SR_TWO_BLOCKS N bytes of the stack are written, too: below SP, or from SP on when N is negative */
void far logStep(register stepChanges *what, address *to, int n)
{
	address from;
	stepRecord step;
	char far *record;
	int meetsOldest;		/* the ring is full, and new bytes go over the oldest ones */
	unsigned set;
	unsigned at;
	unsigned changes;
	char segments;
	int page;
	register int i;

	meetsOldest = historyLast <= historyEnd;
	at = 0;
	changes = what->changes;
	segments = what->segments;
	page = holdPageOrMark();
	historyCount = -1;
	mapHistoryInFrame();
	record = MK_FP(historySegment, historyStart + (historyLast + 1 - historyStart) % historySize);
	if (changes & SR_TWO_BLOCKS) {
		from.segment = programStack;
		from.offset = REG16(esp);
		if (n < 0)
			n = -n;
		else
			from.offset -= n;
		what->segments = segments |= SR_MEMORY;
	} else
		from = *to;
	set = changes & SR_SET;
	step.what = *what;
	step.at = programCounter;
	step.previous = FP_OFF(lastStep);
	putBytes(record, &at, sizeof(stepRecord), (char *)&step);
	for (i = 0; i < 8; i++)
		if (registerBits[i] & (char)changes)
			putRegister(i, set, record, &at);
	for (i = 0; i < SEGMENT_REGISTERS; i++)
		if (segmentBits[i] & segments)
			putSegmentRegister(i, record, &at);
	if (changes & SR_FLAGS)
		putBytes(record, &at, 2, (char *)&programRegs.flags);
	if (changes & SR_FPU_STATE)
		putBytes(record, &at, FPU_ENVIRONMENT_BYTES, (char *)&savedFpu);
	if (segments & SR_MEMORY && n) {
		putMemory(record, &at, &from, &n);
		if (changes & SR_TWO_BLOCKS)
			putMemory(record, &at, to, &n);
	}
	historyLast += at;
	if (historyStart + historySize <= historyLast) {
		register int passed;

		passed = 0;
		if (meetsOldest && historyLast > historyEnd)
			passed = 1;
		historyLast = historyStart + (historyLast - historyStart) % historySize;
		if (passed)
			historyEnd = historyLast;
		else if (historyLast > historyEnd)
			meetsOldest = 1;
	}
	if (meetsOldest && historyLast > historyEnd)
		historyEnd = historyLast;
	lastStep = record;
	switchToPage(page);
}

/* SHOW: the History window shows that there is nothing any more */
void far pascal clearHistory(register int show)
{
	historyLast = historyEnd = FP_OFF(historyBlock) + historySize - 1;
	lastStep = 0;
	historyCount = 0;
	if (show)
		updateHistoryCounts();
}

void far startHistory(void)
{
	if ((historyInEms = emsForHistory(historyPages = EMS_PAGES)) == 0) {
		historyBlock = farmalloc((long)NEAR_BYTES);
		historySize = NEAR_BYTES;
	} else {
		historyBlock = MK_FP(emsSegment, 0);
		historySize = EMS_BYTES;
	}
	if (historyBlock) {
		historyExists = 1;
		historyStart = FP_OFF(historyBlock);
		clearHistory(0);
	}
}

/* the address of an instruction in the history; number 1 is the oldest */
void far pascal stepAddress(register address *to, register int number)
{
	char far *record;
	stepRecord step;
	unsigned at;
	unsigned previous;

	record = lastStep;
	mapHistoryInFrame();
	number = historyCount - number;
	while (number-- && isInHistory(record, sizeof(stepRecord))) {
		at = PREVIOUS_AT;
		takeBytes(record, &at, 2, &previous, 1);
		record = MK_FP(historySegment, previous);
	}
	at = 0;
	takeBytes(record, &at, sizeof(stepRecord), &step, 1);
	*to = step.at;
}

/* how many instructions can be taken back */
int far numberOfSteps(void)
{
	char far *record;
	unsigned at;
	unsigned previous;
	register unsigned last;

	if (historyCount == -1) {
		last = historyLast;
		record = lastStep;
		historyCount = 0;
		mapHistoryInFrame();
		while (isInHistory(record, last - FP_OFF(record) + 1)) {
			historyCount++;
			at = PREVIOUS_AT;
			takeBytes(record, &at, 2, &previous, 1);
			last = FP_OFF(record) - 1;
			if (last < historyStart)
				last = last + historySize;
			record = MK_FP(historySegment, previous);
			if (last == historyEnd)
				break;
		}
	}
	return historyCount;
}

/* how many instructions have to be taken back to be at the start of a line, or inside one; -1 when there is no such, and 0
   when there is no history */
int far distanceToSource(void)
{
	unsigned last;
	char far *record;
	stepRecord step;
	unsigned at;
	address place;
	sourcePlace line;
	register int left;
	register int n;

	left = 0;
	if (numberOfSteps()) {
		last = historyLast;
		n = 0;
		record = lastStep;
		left = historyCount;
		while (left-- > 0) {
			at = 0;
			mapHistoryInFrame();
			takeBytes(record, &at, sizeof(stepRecord), &step, 1);
			place = step.at;
			n++;
			codeToStubSegment(&place);
			if (placeOf(&place, &line) > 0) {
				left = n;
				break;
			}
			if (isWindows() && loadSymbolsFor(place.segment) && placeOf(&place, &line) > 0) {
				left = n;
				break;
			}
			last = FP_OFF(record) - 1;
			if (last < historyStart)
				last = last + historySize;
			record = MK_FP(historySegment, step.previous);
		}
	}
	return left;
}
