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

/* variables that the headers declare */
int historyRecords;
unsigned undoOffset, recordSegment;
int historyExists;
unsigned endOfSteps, pagesOfHistory, roomForSteps, oldestStep;
char far *lastStep;
unsigned historyLast;
int historyInEms;
int spareHistoryWord;		/* nothing was found that uses it */

#define EMS_PAGES	2
#define EMS_BYTES	0x8000
#define NEAR_BYTES	0x1000		/* without expanded memory */

/* 1 when the N bytes from RECORD on do not go over the place where the newest bytes meet the oldest */
int far pascal isInHistory(char far *record, register int n)
{
	return record && (FP_OFF(record) > endOfSteps || FP_OFF(record) + n - 1 <= endOfSteps);
}

/* the byte AT bytes behind RECORD, which may be at the start of the ring again */
static void near pascal putByte(char far *record, register unsigned at, char c)
{
	FP_OFF(record) = ((long)FP_OFF(record) + at - oldestStep) % (long)roomForSteps + oldestStep;
	*record = c;
}

/* write N bytes at *AT, and move *AT behind them */
static void near pascal putBytes(char far *record, register unsigned *at, register int n, char *from)
{
	int wraps;

	wraps = (long)FP_OFF(record) + *at + n > (long)oldestStep + roomForSteps;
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
		for (page = 0; page < pagesOfHistory; page++)
			mapPage(historyEms, page, page, pagesOfHistory);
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

	meetsOldest = historyLast <= endOfSteps;
	at = 0;
	changes = what->changes;
	segments = what->segments;
	page = holdPageOrMark();
	historyRecords = -1;
	mapHistoryInFrame();
	record = MK_FP(recordSegment, oldestStep + (historyLast + 1 - oldestStep) % roomForSteps);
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
		putBytes(record, &at, 2, (char *)&regsOfDebuggee.flags);
	if (changes & SR_FPU_STATE)
		putBytes(record, &at, FPU_ENVIRONMENT_BYTES, (char *)&savedFpu);
	if (segments & SR_MEMORY && n) {
		putMemory(record, &at, &from, &n);
		if (changes & SR_TWO_BLOCKS)
			putMemory(record, &at, to, &n);
	}
	historyLast += at;
	if (oldestStep + roomForSteps <= historyLast) {
		register int passed;

		passed = 0;
		if (meetsOldest && historyLast > endOfSteps)
			passed = 1;
		historyLast = oldestStep + (historyLast - oldestStep) % roomForSteps;
		if (passed)
			endOfSteps = historyLast;
		else if (historyLast > endOfSteps)
			meetsOldest = 1;
	}
	if (meetsOldest && historyLast > endOfSteps)
		endOfSteps = historyLast;
	lastStep = record;
	switchToPage(page);
}

/* SHOW: the History window shows that there is nothing any more */
void far pascal clearHistory(register int show)
{
	historyLast = endOfSteps = FP_OFF(historyBlock) + roomForSteps - 1;
	lastStep = 0;
	historyRecords = 0;
	if (show)
		updateHistoryCounts();
}

void far startHistory(void)
{
	if ((historyInEms = emsForHistory(pagesOfHistory = EMS_PAGES)) == 0) {
		historyBlock = farmalloc((long)NEAR_BYTES);
		roomForSteps = NEAR_BYTES;
	} else {
		historyBlock = MK_FP(emsSegment, 0);
		roomForSteps = EMS_BYTES;
	}
	if (historyBlock) {
		historyExists = 1;
		oldestStep = FP_OFF(historyBlock);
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
	number = historyRecords - number;
	while (number-- && isInHistory(record, sizeof(stepRecord))) {
		at = PREVIOUS_AT;
		takeBytes(record, &at, 2, &previous, 1);
		record = MK_FP(recordSegment, previous);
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

	if (historyRecords == -1) {
		last = historyLast;
		record = lastStep;
		historyRecords = 0;
		mapHistoryInFrame();
		while (isInHistory(record, last - FP_OFF(record) + 1)) {
			historyRecords++;
			at = PREVIOUS_AT;
			takeBytes(record, &at, 2, &previous, 1);
			last = FP_OFF(record) - 1;
			if (last < oldestStep)
				last = last + roomForSteps;
			record = MK_FP(recordSegment, previous);
			if (last == endOfSteps)
				break;
		}
	}
	return historyRecords;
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
		left = historyRecords;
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
			if (last < oldestStep)
				last = last + roomForSteps;
			record = MK_FP(recordSegment, step.previous);
		}
	}
	return left;
}
