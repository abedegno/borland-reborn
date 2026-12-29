/* target: ovr109 */
/* opts: -mm -O -d -Y -Z */
/* UNDOSTEP.C: takes back one instruction with the help of the execution history. HISTORY.C writes a record of
   every instruction into a ring of bytes: a stepRecord, and behind it the old contents of all that the instruction changed */
#include <dos.h>
#include "DISASM.H"
#include "HISTORY.H"
#include "PROGRAM.H"

/* the history (HISTORY.C) */
#define mapHistory	mapHistoryInFrame
void far mapHistory(void);		/* mapHistoryInFrame: its pages into the frame of the expanded memory */

/* ---- what each instruction changes. The disassembler looks here when a step is recorded, so that HISTORY.C can keep the
   old contents and this file can write them back. HISTORY.H has the names of the entries */
stepChanges changeTable[96] = {
	/* MEMORY     */ 0, SR_MEMORY,
	/* RM_FLAGS   */ SR_FLAGS | SR_IN_RM, 0,
	/* REG8_FLAGS */ SR_BYTES | SR_FLAGS | SR_IN_REG, 0,
	/* REG16_FLAGS */ SR_WORDS | SR_FLAGS | SR_IN_REG, 0,
	/* AL_FLAGS   */ SR_LOW_BYTES | SR_REG(0) | SR_FLAGS, 0,
	/* AX_FLAGS   */ SR_WORDS | SR_AX | SR_FLAGS, 0,
	/* PUSH       */ SR_WORDS | SR_SP | SR_TWO_BLOCKS, 0,
	/* POP_ES     */ SR_WORDS | SR_SP | SR_TWO_BLOCKS, SR_ES,
	/* NONE       */ 0, 0,
	/* POP_SS     */ SR_WORDS | SR_SP | SR_TWO_BLOCKS, SR_SS,
	/* POP_DS     */ SR_WORDS | SR_SP | SR_TWO_BLOCKS, SR_DS,
	/* CX_FLAGS   */ SR_WORDS | SR_CX | SR_FLAGS, 0,
	/* DX_FLAGS   */ SR_WORDS | SR_DX | SR_FLAGS, 0,
	/* BX_FLAGS   */ SR_WORDS | SR_BX | SR_FLAGS, 0,
	/* SP_FLAGS   */ SR_WORDS | SR_SP | SR_FLAGS, 0,
	/* BP_FLAGS   */ SR_WORDS | SR_BP | SR_FLAGS, 0,
	/* SI_FLAGS   */ SR_WORDS | SR_SI | SR_FLAGS, 0,
	/* DI_FLAGS   */ SR_WORDS | SR_DI | SR_FLAGS, 0,
	/* POP_AX     */ SR_WORDS | SR_AX | SR_SP | SR_TWO_BLOCKS, 0,
	/* POP_CX     */ SR_WORDS | SR_CX | SR_SP | SR_TWO_BLOCKS, 0,
	/* POP_DX     */ SR_WORDS | SR_DX | SR_SP | SR_TWO_BLOCKS, 0,
	/* POP_BX     */ SR_WORDS | SR_BX | SR_SP | SR_TWO_BLOCKS, 0,
	/* SP         */ SR_WORDS | SR_SP, 0,
	/* POP_BP     */ SR_WORDS | SR_SP | SR_BP | SR_TWO_BLOCKS, 0,
	/* POP_SI     */ SR_WORDS | SR_SP | SR_SI | SR_TWO_BLOCKS, 0,
	/* POP_DI     */ SR_WORDS | SR_SP | SR_DI | SR_TWO_BLOCKS, 0,
	/* POPA       */ SR_WORDS | SR_ALL | SR_TWO_BLOCKS, 0,
	/* INS        */ SR_WORDS | SR_DI, SR_PORT | SR_MEMORY,
	/* OUTS       */ SR_WORDS | SR_SI, SR_PORT,
	/* RM         */ SR_IN_RM, 0,
	/* FLAGS      */ SR_FLAGS, 0,
	/* XCHG8      */ SR_BYTES | SR_IN_RM | SR_IN_REG, 0,
	/* XCHG16     */ SR_WORDS | SR_IN_RM | SR_IN_REG, 0,
	/* REG8       */ SR_BYTES | SR_IN_REG, 0,
	/* REG16      */ SR_WORDS | SR_IN_REG, 0,
	/* SREG       */ 0, SR_SEGMENT_IN_REG,
	/* AX         */ SR_WORDS | SR_AX, 0,
	/* AX_CX      */ SR_WORDS | SR_AX | SR_CX, 0,
	/* AX_DX      */ SR_WORDS | SR_AX | SR_DX, 0,
	/* AX_BX      */ SR_WORDS | SR_AX | SR_BX, 0,
	/* AX_SP      */ SR_WORDS | SR_AX | SR_SP, 0,
	/* AX_BP      */ SR_WORDS | SR_AX | SR_BP, 0,
	/* AX_SI      */ SR_WORDS | SR_AX | SR_SI, 0,
	/* AX_DI      */ SR_WORDS | SR_AX | SR_DI, 0,
	/* POPF       */ SR_WORDS | SR_SP | SR_FLAGS | SR_TWO_BLOCKS, 0,
	/* LAHF       */ SR_HIGH_BYTES | SR_REG(0) | SR_FLAGS, 0,
	/* AL         */ SR_LOW_BYTES | SR_REG(0), 0,
	/* MOVS       */ SR_WORDS | SR_SI | SR_DI, SR_MEMORY,
	/* CMPS       */ SR_WORDS | SR_SI | SR_DI | SR_FLAGS, 0,
	/* STOS       */ SR_WORDS | SR_DI, SR_MEMORY,
	/* LODSB      */ SR_WORDS | SR_AX | SR_SI, 0,
	/* LODSW      */ SR_WORDS | SR_AX | SR_SI, 0,
	/* SCAS       */ SR_WORDS | SR_DI | SR_FLAGS, 0,
	/* CL         */ SR_LOW_BYTES | SR_REG(1), 0,
	/* DL         */ SR_LOW_BYTES | SR_REG(2), 0,
	/* BL         */ SR_LOW_BYTES | SR_REG(3), 0,
	/* AH         */ SR_HIGH_BYTES | SR_REG(0), 0,
	/* CH         */ SR_HIGH_BYTES | SR_REG(1), 0,
	/* DH         */ SR_HIGH_BYTES | SR_REG(2), 0,
	/* BH         */ SR_HIGH_BYTES | SR_REG(3), 0,
	/* CX         */ SR_WORDS | SR_CX, 0,
	/* DX         */ SR_WORDS | SR_DX, 0,
	/* BX         */ SR_WORDS | SR_BX, 0,
	/* BP         */ SR_WORDS | SR_BP, 0,
	/* SI         */ SR_WORDS | SR_SI, 0,
	/* DI         */ SR_WORDS | SR_DI, 0,
	/* LES        */ SR_WORDS | SR_IN_REG, SR_ES,
	/* LDS        */ SR_WORDS | SR_IN_REG, SR_DS,
	/* ENTER      */ SR_WORDS | SR_SP | SR_BP, 0,
	/* IN8        */ SR_LOW_BYTES | SR_REG(0), SR_PORT,
	/* IN16       */ SR_WORDS | SR_AX, SR_PORT,
	/* OUT        */ 0, SR_PORT,
	/* DIVIDE     */ SR_WORDS | SR_AX | SR_DX | SR_FLAGS, 0,
	/* FPU        */ SR_FPU_STATE, 0,
	/* FPU_ST     */ SR_REG(0) | SR_FPU_STATE, 0,
	/* FPU_ST_REG */ SR_REG(0) | SR_FPU_STATE | SR_IN_REG, 0,
	/* FPU_RM     */ SR_FPU_STATE | SR_IN_RM, 0,
	/* FPU_MEMORY */ SR_FPU_STATE, SR_MEMORY,
	/* FPU_REG    */ SR_FPU_STATE | SR_IN_REG, 0,
	/* FPU_ALL    */ SR_ALL | SR_FPU_STATE, 0,
	/* FPU_ST_ST1 */ SR_REG(0) | SR_REG(1) | SR_FPU_STATE, 0,
	/* POP_FS     */ SR_WORDS | SR_SP | SR_TWO_BLOCKS, SR_FS,
	/* POP_GS     */ SR_WORDS | SR_SP | SR_TWO_BLOCKS, SR_GS,
	/* POP_RM     */ SR_WORDS | SR_SP | SR_TWO_BLOCKS | SR_IN_RM, 0,
	/* MOVSD      */ SR_LONGS | SR_SI | SR_DI, SR_MEMORY,
	/* CMPSD      */ SR_LONGS | SR_SI | SR_DI | SR_FLAGS, 0,
	/* STOSD      */ SR_LONGS | SR_DI, SR_MEMORY,
	/* LODSD      */ SR_LONGS | SR_AX | SR_SI, 0,
	/* SCASD      */ SR_LONGS | SR_DI | SR_FLAGS, 0,
	/* LSS        */ SR_WORDS | SR_IN_REG, SR_SS,
	/* LFS        */ SR_WORDS | SR_IN_REG, SR_FS,
	/* LGS        */ SR_WORDS | SR_IN_REG, SR_GS,
	/* REG_FLAGS  */ SR_FLAGS | SR_IN_REG, 0,
	/* INSD       */ SR_LONGS | SR_DI, SR_PORT | SR_MEMORY,
	/* EAX        */ SR_LONGS | SR_AX, 0,
	/* EAX_EDX    */ SR_LONGS | SR_AX | SR_DX, 0
};
unsigned char opcodeChanges[256] = {
/* 00 */	CH_RM_FLAGS, CH_RM_FLAGS, CH_REG8_FLAGS, CH_REG16_FLAGS, CH_AL_FLAGS, CH_AX_FLAGS, CH_PUSH, CH_POP_ES,
/* 08 */	CH_RM_FLAGS, CH_RM_FLAGS, CH_REG8_FLAGS, CH_REG16_FLAGS, CH_AL_FLAGS, CH_AX_FLAGS, CH_PUSH, CH_NONE,
/* 10 */	CH_RM_FLAGS, CH_RM_FLAGS, CH_REG8_FLAGS, CH_REG16_FLAGS, CH_AL_FLAGS, CH_AX_FLAGS, CH_PUSH, CH_POP_SS,
/* 18 */	CH_RM_FLAGS, CH_RM_FLAGS, CH_REG8_FLAGS, CH_REG16_FLAGS, CH_AL_FLAGS, CH_AX_FLAGS, CH_PUSH, CH_POP_DS,
/* 20 */	CH_RM_FLAGS, CH_RM_FLAGS, CH_REG8_FLAGS, CH_REG16_FLAGS, CH_AL_FLAGS, CH_AX_FLAGS, CH_NONE, CH_AL_FLAGS,
/* 28 */	CH_RM_FLAGS, CH_RM_FLAGS, CH_REG8_FLAGS, CH_REG16_FLAGS, CH_AL_FLAGS, CH_AX_FLAGS, CH_NONE, CH_AL_FLAGS,
/* 30 */	CH_RM_FLAGS, CH_RM_FLAGS, CH_REG8_FLAGS, CH_REG16_FLAGS, CH_AL_FLAGS, CH_AX_FLAGS, CH_NONE, CH_AX_FLAGS,
/* 38 */	CH_RM_FLAGS, CH_RM_FLAGS, CH_REG8_FLAGS, CH_REG16_FLAGS, CH_AL_FLAGS, CH_AX_FLAGS, CH_NONE, CH_AX_FLAGS,
/* 40 */	CH_AX_FLAGS, CH_CX_FLAGS, CH_DX_FLAGS, CH_BX_FLAGS, CH_SP_FLAGS, CH_BP_FLAGS, CH_SI_FLAGS, CH_DI_FLAGS,
/* 48 */	CH_AX_FLAGS, CH_CX_FLAGS, CH_DX_FLAGS, CH_BX_FLAGS, CH_SP_FLAGS, CH_BP_FLAGS, CH_SI_FLAGS, CH_DI_FLAGS,
/* 50 */	CH_PUSH, CH_PUSH, CH_PUSH, CH_PUSH, CH_PUSH, CH_PUSH, CH_PUSH, CH_PUSH,
/* 58 */	CH_POP_AX, CH_POP_CX, CH_POP_DX, CH_POP_BX, CH_SP, CH_POP_BP, CH_POP_SI, CH_POP_DI,
/* 60 */	CH_PUSH, CH_POPA, CH_NONE, CH_NONE, CH_NONE, CH_NONE, CH_NONE, CH_NONE,
/* 68 */	CH_PUSH, CH_REG16_FLAGS, CH_PUSH, CH_REG16_FLAGS, CH_INS, CH_INS, CH_OUTS, CH_OUTS,
/* 70 */	CH_NONE, CH_NONE, CH_NONE, CH_NONE, CH_NONE, CH_NONE, CH_NONE, CH_NONE,
/* 78 */	CH_NONE, CH_NONE, CH_NONE, CH_NONE, CH_NONE, CH_NONE, CH_NONE, CH_NONE,
/* 80 */	CH_RM_FLAGS, CH_RM_FLAGS, CH_RM_FLAGS, CH_RM_FLAGS, CH_FLAGS, CH_FLAGS, CH_XCHG8, CH_XCHG16,
/* 88 */	CH_RM, CH_RM, CH_REG8, CH_REG16, CH_RM, CH_REG16, CH_SREG, CH_POP_RM,
/* 90 */	CH_NONE, CH_AX_CX, CH_AX_DX, CH_AX_BX, CH_AX_SP, CH_AX_BP, CH_AX_SI, CH_AX_DI,
/* 98 */	CH_AX, CH_AX_DX, CH_PUSH, CH_NONE, CH_PUSH, CH_POPF, CH_FLAGS, CH_LAHF,
/* A0 */	CH_AL, CH_AX, CH_MEMORY, CH_MEMORY, CH_MOVS, CH_MOVS, CH_CMPS, CH_CMPS,
/* A8 */	CH_FLAGS, CH_FLAGS, CH_STOS, CH_STOS, CH_LODSB, CH_LODSW, CH_SCAS, CH_SCAS,
/* B0 */	CH_AL, CH_CL, CH_DL, CH_BL, CH_AH, CH_CH, CH_DH, CH_BH,
/* B8 */	CH_AX, CH_CX, CH_DX, CH_BX, CH_SP, CH_BP, CH_SI, CH_DI,
/* C0 */	CH_RM_FLAGS, CH_RM_FLAGS, CH_PUSH, CH_PUSH, CH_LES, CH_LDS, CH_RM_FLAGS, CH_RM_FLAGS,
/* C8 */	CH_ENTER, CH_ENTER, CH_PUSH, CH_PUSH, CH_PUSH, CH_PUSH, CH_PUSH, CH_POPF,
/* D0 */	CH_RM_FLAGS, CH_RM_FLAGS, CH_RM_FLAGS, CH_RM_FLAGS, CH_AX_FLAGS, CH_AX_FLAGS, CH_NONE, CH_AL,
/* D8 */	CH_NONE, CH_NONE, CH_NONE, CH_NONE, CH_NONE, CH_NONE, CH_NONE, CH_NONE,
/* E0 */	CH_CX, CH_CX, CH_CX, CH_NONE, CH_IN8, CH_IN16, CH_OUT, CH_OUT,
/* E8 */	CH_PUSH, CH_NONE, CH_NONE, CH_NONE, CH_IN8, CH_IN16, CH_OUT, CH_OUT,
/* F0 */	CH_NONE, CH_NONE, CH_CX, CH_CX, CH_NONE, CH_FLAGS, CH_NONE, CH_NONE,
/* F8 */	CH_FLAGS, CH_FLAGS, CH_FLAGS, CH_FLAGS, CH_FLAGS, CH_FLAGS, CH_NONE, CH_NONE
};
unsigned char groupChanges[32] = {
/* F6 */	CH_FLAGS, CH_NONE, CH_RM, CH_RM_FLAGS, CH_AX_FLAGS, CH_AX_FLAGS, CH_AX_FLAGS, CH_AX_FLAGS,
/* F7 */	CH_FLAGS, CH_NONE, CH_RM, CH_RM_FLAGS, CH_DIVIDE, CH_DIVIDE, CH_DIVIDE, CH_DIVIDE,
/* FE */	CH_RM_FLAGS, CH_RM_FLAGS, CH_NONE, CH_NONE, CH_NONE, CH_NONE, CH_NONE, CH_NONE,
/* FF */	CH_RM_FLAGS, CH_RM_FLAGS, CH_PUSH, CH_PUSH, CH_NONE, CH_NONE, CH_PUSH, CH_NONE
};
unsigned char floatChanges[131] = {
/* D8 memory   */	CH_FPU_ST, CH_FPU_ST, CH_FPU, CH_FPU, CH_FPU_ST, CH_FPU_ST, CH_FPU_ST, CH_FPU_ST,
/* D9 memory   */	CH_FPU_ST, CH_NONE, CH_FPU_MEMORY, CH_FPU_MEMORY, CH_FPU, CH_FPU, CH_FPU_MEMORY, CH_FPU_MEMORY,
/* DA memory   */	CH_FPU_ST, CH_FPU_ST, CH_FPU, CH_FPU, CH_FPU_ST, CH_FPU_ST, CH_FPU_ST, CH_FPU_ST,
/* DB memory   */	CH_FPU_ST, CH_NONE, CH_FPU_MEMORY, CH_FPU_MEMORY, CH_NONE, CH_FPU_ST, CH_NONE, CH_FPU_MEMORY,
/* DC memory   */	CH_FPU_ST, CH_FPU_ST, CH_FPU, CH_FPU, CH_FPU_ST, CH_FPU_ST, CH_FPU_ST, CH_FPU_ST,
/* DD memory   */	CH_FPU_ST, CH_NONE, CH_FPU_ST, CH_FPU_ST, CH_FPU_ALL, CH_NONE, CH_FPU_MEMORY, CH_FPU_MEMORY,
/* DE memory   */	CH_FPU_ST, CH_FPU_ST, CH_FPU, CH_FPU, CH_FPU_ST, CH_FPU_ST, CH_FPU_ST, CH_FPU_ST,
/* DF memory   */	CH_FPU_ST, CH_NONE, CH_FPU_MEMORY, CH_FPU_MEMORY, CH_FPU_ST, CH_FPU_ST, CH_FPU_MEMORY, CH_FPU_MEMORY,
/* D8 register */	CH_FPU_ST, CH_FPU_ST, CH_FPU, CH_FPU, CH_FPU_ST, CH_FPU_ST, CH_FPU_ST, CH_FPU_ST,
/* D9 register */	CH_FPU_ST, CH_FPU_ST_REG, CH_NONE, CH_FPU_ST, CH_NONE, CH_NONE, CH_NONE, CH_NONE,
/* DA register */	CH_NONE, CH_NONE, CH_NONE, CH_NONE, CH_NONE, CH_FPU, CH_NONE, CH_NONE,
/* DB register */	CH_NONE, CH_NONE, CH_NONE, CH_NONE, CH_NONE, CH_NONE, CH_NONE, CH_NONE,
/* DC register */	CH_NONE, CH_NONE, CH_FPU_REG, CH_FPU_REG, CH_FPU, CH_FPU, CH_FPU_REG, CH_FPU_REG,
/* DD register */	CH_FPU_REG, CH_FPU_REG, CH_FPU, CH_FPU_ST_REG, CH_FPU_REG, CH_FPU_REG, CH_FPU, CH_FPU,
/* DE register */	CH_NONE, CH_NONE, CH_FPU_REG, CH_FPU_REG, CH_NONE, CH_FPU, CH_FPU_REG, CH_FPU_REG,
/* DF register */	CH_FPU_REG, CH_FPU_REG, CH_NONE, CH_NONE, CH_NONE, CH_NONE, CH_FPU_MEMORY, CH_NONE,
	CH_NONE, CH_NONE, CH_NONE
};
unsigned char changesD9E0[8] = {
	CH_FPU_ST, CH_FPU_ST, CH_NONE, CH_NONE,
	CH_FPU, CH_FPU, CH_NONE, CH_NONE
};
unsigned char changesD9E8[8] = {
	CH_FPU_ST, CH_FPU_ST, CH_FPU_ST, CH_FPU_ST,
	CH_FPU_ST, CH_FPU_ST, CH_FPU_ST, CH_NONE
};
unsigned char changesD9F0[8] = {
	CH_FPU_ST, CH_FPU_ST, CH_FPU_ST, CH_FPU_ST,
	CH_FPU_ST_ST1, CH_FPU_ST, CH_FPU, CH_FPU
};
unsigned char changesD9F8[8] = {
	CH_FPU_ST, CH_FPU_ST, CH_FPU_ST, CH_FPU_ST,
	CH_FPU_ST, CH_FPU_ST, CH_FPU_ST, CH_FPU_ST
};
unsigned char changesDBE0[8] = {
	CH_FPU, CH_FPU, CH_FPU, CH_FPU_ALL,
	CH_FPU, CH_NONE, CH_NONE, CH_NONE
};
unsigned char arplChanges[1] = { CH_RM_FLAGS };
unsigned char segmentChanges[4] = { CH_PUSH, CH_POP_FS, CH_PUSH, CH_POP_GS };
unsigned char changes386[44] = {
	CH_REG16_FLAGS, CH_REG16_FLAGS, CH_RM_FLAGS, CH_RM_FLAGS, CH_RM_FLAGS, CH_RM_FLAGS,
	CH_EAX, CH_EAX_EDX, CH_POPF, CH_LFS, CH_LGS, CH_LSS,
	CH_REG16_FLAGS, CH_REG16_FLAGS, CH_POPF, CH_POPF, CH_PUSH, CH_PUSH,
	CH_RM, CH_RM, CH_RM, CH_RM, CH_RM, CH_RM,
	CH_RM, CH_RM, CH_RM, CH_RM, CH_RM, CH_RM,
	CH_RM, CH_RM, CH_RM, CH_RM, CH_RM_FLAGS, CH_RM_FLAGS,
	CH_CMPSD, CH_STOSD, CH_LODSD, CH_MOVSD, CH_SCASD, CH_INSD,
	CH_OUTS, CH_NONE
};
unsigned char changes486[3] = { CH_XCHG8, CH_REG_FLAGS, CH_REG_FLAGS };
#define FPU_REGISTER(n)	(char *)&savedFpu.registers[n]
char *fpuRegisters[8] = {
	FPU_REGISTER(0), FPU_REGISTER(1), FPU_REGISTER(2), FPU_REGISTER(3),
	FPU_REGISTER(4), FPU_REGISTER(5), FPU_REGISTER(6), FPU_REGISTER(7)
};
char *segmentRegisters[6] = {
	(char *)&regsOfDebuggee.es, (char *)&regsOfDebuggee.cs, (char *)&regsOfDebuggee.ss,
	(char *)&regsOfDebuggee.ds, (char *)&regsOfDebuggee.fs, (char *)&regsOfDebuggee.gs
};
unsigned char registerBits[8] = { SR_AX, SR_CX, SR_DX, SR_BX, SR_SP, SR_BP, SR_SI, SR_DI };
unsigned byteRegisterBits[8] = {
	SR_LOW_BYTES | SR_REG(0), SR_LOW_BYTES | SR_REG(1), SR_LOW_BYTES | SR_REG(2), SR_LOW_BYTES | SR_REG(3),
	SR_HIGH_BYTES | SR_REG(0), SR_HIGH_BYTES | SR_REG(1), SR_HIGH_BYTES | SR_REG(2), SR_HIGH_BYTES | SR_REG(3)
};
char segmentBits[6] = { SR_ES, SR_CS, SR_SS, SR_DS, SR_FS, SR_GS };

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
