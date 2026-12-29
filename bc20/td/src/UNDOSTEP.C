/* target: ovr109 */
/* opts: -mm -O -d -Y -Z */
/* UNDOSTEP.C: takes back one instruction with the help of the execution history. ovr108 writes a record of every
   instruction into a ring of bytes: a stepRecord, and behind it the old contents of all that the instruction changed */
#include <dos.h>
#include "TD.H"
#include "E1.H"
#include "C1.H"
#include "C2.H"

typedef struct {
	unsigned changes;		/* SR_ */
	unsigned char segments;		/* a bit for each segment register, of segmentBits[]; SR_MEMORY */
	address at;			/* the instruction */
	unsigned previous;		/* where in the ring the record before this one is */
} stepRecord;

/* changes: the low byte has a bit for each register of the set in SR_SET */
#define SR_SET		0x700
#define SR_WORDS	0x100		/* AX, CX, DX, BX, SP, BP, SI, DI */
#define SR_LONGS	0x200		/* EAX to EDI */
#define SR_LOW_BYTES	0x500		/* AL, CL, DL, BL */
#define SR_HIGH_BYTES	0x600		/* AH, CH, DH, BH */
#define SR_FPU		0		/* registers of the 8087 */
#define SR_FLAGS	0x800
#define SR_FPU_STATE	0x1000
#define SR_TWO_BLOCKS	0x2000		/* two places in memory, not one */
#define SR_MEMORY	0x80		/* in segments */

#define FPU_REGISTER_BYTES	10
#define FPU_ENVIRONMENT_BYTES	14	/* what FSAVE writes before the registers */
#define SEGMENT_REGISTERS	6

/* the history (ovr108) */
#define mapHistory	mapHistoryInFrame
extern int historyCount;		/* 9360h: instructions that can be taken back; -1: not counted yet */
extern unsigned historySegment;		/* 9364h */
extern unsigned historySize;		/* 936Ch: bytes in the ring */
extern unsigned historyStart;		/* 936Eh: offset of the first one */
extern char far *lastStep;		/* 9370h: the newest record */
extern unsigned historyLast;		/* 9374h: offset of its last byte */
void far mapHistory(void);		/* mapHistoryInFrame: its pages into the frame of the expanded memory */
int far pascal isInHistory(char far *record, int n);	/* isInHistory: these bytes have not been written over */
void far pascal clearHistory(int show);			/* clearHistory */

/* where the registers are in programRegs and savedFpu, by the numbers that the processor gives them */
extern char *wordRegisters[];		/* 1139h */
extern char *byteRegisters[];		/* 1149h */
extern char *fpuRegisters[];		/* 35FFh */
extern char *segmentRegisters[];	/* 360Fh: ES, CS, SS, DS, FS, GS */
extern char registerBits[];		/* 361Bh: 1, 2, 4 ... */
extern char segmentBits[];		/* 3633h */

/* the byte AT bytes behind RECORD, which may be at the start of the ring again */
static char near pascal byteOfRecord(char far *record, register unsigned at)
{
	FP_OFF(record) = ((long)FP_OFF(record) - historyStart + at) % (long)historySize + historyStart;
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
		changes = step.changes;
		segments = step.segments;
		set = changes & SR_SET;
		programCounter = step.at;
		for (i = 0; i < 8; i++)
			if (registerBits[i] & (char)changes)
				takeRegister(i, set, lastStep, &at, wraps);
		for (i = 0; i < SEGMENT_REGISTERS; i++)
			if (segmentBits[i] & segments)
				takeSegmentRegister(i, lastStep, &at, wraps);
		if (changes & SR_FLAGS)
			takeBytes(lastStep, &at, 2, &programRegs.flags, wraps);
		if (changes & SR_FPU_STATE)
			takeBytes(lastStep, &at, FPU_ENVIRONMENT_BYTES, &savedFpu, wraps);
		if (segments & SR_MEMORY) {
			takeMemory(lastStep, &at, wraps);
			if (changes & SR_TWO_BLOCKS)
				takeMemory(lastStep, &at, wraps);
		}
		historyLast = FP_OFF(lastStep) - 1;
		if (historyLast < historyStart)
			historyLast += historySize;
		lastStep = MK_FP(historySegment, step.previous);
		if (historyCount != -1)
			historyCount--;
		return 1;
	}
	clearHistory(1);
	return 0;
}
