/* target: ovr109 */
/* opts: -mm -O -d -Y -Z */
/* UNDOSTEP.C: takes back one instruction with the help of the execution history. ovr108 writes a record of every
   instruction into a ring of bytes: a stepRecord, and behind it the old contents of all that the instruction changed */
#include <dos.h>
#include "DISASM.H"
#include "HISTORY.H"

/* the history (ovr108) */
#define mapHistory	mapHistoryInFrame
void far mapHistory(void);		/* mapHistoryInFrame: its pages into the frame of the expanded memory */

/* the byte AT bytes behind RECORD, which may be at the start of the ring again */
static char near pascal byteOfRecord(char far *record, register unsigned at)
{
	FP_OFF(record) = ((long)FP_OFF(record) - oldestStep + at) % (long)roomForSteps + oldestStep;
	return *record;
}

/* copy N bytes from *AT on, and move *AT behind them. WRAPS: they may go over the end of the ring */
void far pascal takeBytes(char far *record, register unsigned *at, int n, register void *to, int wraps)
{
	if (!wraps) {
		farMemmove(to, record + *at, n);
		*at += n;
	} else
		while (n--)
			*((char *)to)++ = byteOfRecord(record, (*at)++);
}

static void near pascal takeRegister(unsigned number, int set, char far *record, unsigned *at, int wraps)
{
	register int n;
	register char *to;

	switch (set) {
	case SR_FPU:
		n = FPU_REGISTER_BYTES;
		to = fpuRegisters[number];
		break;
	case SR_LOW_BYTES:
		n = 1;
		to = byteRegisters[number];
		break;
	case SR_HIGH_BYTES:
		n = 1;
		to = byteRegisters[number + 4];
		break;
	case SR_WORDS:
		n = 2;
		to = wordRegisters[number];
		break;
	case SR_LONGS:
		n = 4;
		to = wordRegisters[number];
		break;
	}
	takeBytes(record, at, n, to, wraps);
}

static void near pascal takeSegmentRegister(int number, char far *record, register unsigned *at, register int wraps)
{
	takeBytes(record, at, 2, segmentRegisters[number], wraps);
}

/* an address, a length and the bytes that were there */
static void near pascal takeMemory(char far *record, register unsigned *at, register int wraps)
{
	address to;
	int n;
	char c;

	takeBytes(record, at, sizeof(address), &to, wraps);
	takeBytes(record, at, 2, &n, wraps);
	while (n--) {
		takeBytes(record, at, 1, &c, wraps);
		writeByte(&to, c);
		to.offset++;
	}
}

/* 1, or 0 when the history goes back no further; it is cleared then */
int far undoInstruction(void)
{
	stepRecord step;
	unsigned changes, at;
	char segments;
	int set;
	register int i, wraps;

	mapHistory();
	if (isInHistory(lastStep, historyLast - FP_OFF(lastStep) + 1)) {
		at = 0;
		wraps = FP_OFF(lastStep) > historyLast;
		takeBytes(lastStep, &at, sizeof(stepRecord), &step, wraps);
		changes = step.what.changes;
		segments = step.what.segments;
		set = changes & SR_SET;
		programCounter = step.at;
		for (i = 0; i < 8; i++)
			if (registerBits[i] & (char)changes)
				takeRegister(i, set, lastStep, &at, wraps);
		for (i = 0; i < SEGMENT_REGISTERS; i++)
			if (segmentBits[i] & segments)
				takeSegmentRegister(i, lastStep, &at, wraps);
		if (changes & SR_FLAGS)
			takeBytes(lastStep, &at, 2, &regsOfDebuggee.flags, wraps);
		if (changes & SR_FPU_STATE)
			takeBytes(lastStep, &at, FPU_ENVIRONMENT_BYTES, &savedFpu, wraps);
		if (segments & SR_MEMORY) {
			takeMemory(lastStep, &at, wraps);
			if (changes & SR_TWO_BLOCKS)
				takeMemory(lastStep, &at, wraps);
		}
		historyLast = FP_OFF(lastStep) - 1;
		if (historyLast < oldestStep)
			historyLast += roomForSteps;
		lastStep = MK_FP(recordSegment, step.previous);
		if (historyRecords != -1)
			historyRecords--;
		return 1;
	}
	clearHistory(1);
	return 0;
}
