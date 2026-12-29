/* HISTORY.H: the execution history: what an instruction changes, so that it can be taken back. HISTORY.C (ovr108) keeps the old
   contents, UNDOSTEP.C (ovr109) writes them back, CHANGES.C has the tables */
#ifndef HISTORY_H
#define HISTORY_H

#include "TD.H"

/* ---- a ring of bytes with a record for every instruction that can be taken back. Behind the record are the old contents of
   all that the instruction changed, in the order of the SR_ here */

typedef struct {
	unsigned changes;		/* SR_. The low byte has a bit for each register of the set in SR_SET */
	unsigned char segments;		/* a bit for each segment register, of segmentBits[], and more */
} stepChanges;

typedef struct {
	stepChanges what;
	address at;			/* the instruction */
	unsigned previous;		/* where in the ring the record before this one is */
} stepRecord;
#define PREVIOUS_AT	7		/* the offset of previous */
#define SR_SET		0x700		/* which registers they are: */
#define SR_FPU		0		/* ST(0) to ST(7) */
#define SR_WORDS	0x100
#define SR_LONGS	0x200		/* EAX to EDI */
#define SR_LOW_BYTES	0x500		/* AL, CL, DL, BL */
#define SR_HIGH_BYTES	0x600		/* AH, CH, DH, BH */
#define SR_FLAGS	0x800
#define SR_FPU_STATE	0x1000
#define SR_TWO_BLOCKS	0x2000		/* two places in memory: the top of the stack, and what the operand addresses */
#define SR_REG(n)	(1 << (n))
#define SR_AX		SR_REG(0)
#define SR_CX		SR_REG(1)
#define SR_DX		SR_REG(2)
#define SR_BX		SR_REG(3)
#define SR_SP		SR_REG(4)
#define SR_BP		SR_REG(5)
#define SR_SI		SR_REG(6)
#define SR_DI		SR_REG(7)
#define SR_ALL		0xFF
#define SR_BYTES	0x400		/* in SR_SET: only in the table: SR_LOW_BYTES or SR_HIGH_BYTES take its place */
#define SR_IN_RM	0x4000		/* only in the table: the operand that the second byte addresses, */
#define SR_IN_REG	0x8000		/* and the register that its middle bits name */
#define SR_ES		2		/* segments */
#define SR_CS		0
#define SR_SS		4		/* the next instruction runs at once, and is recorded with this one */
#define SR_DS		1
#define SR_FS		8
#define SR_GS		0x10
#define SR_SEGMENT_IN_REG 0x20		/* only in the table: the one that the middle bits name */
#define SR_PORT		0x40		/* it reads or writes a port. Nothing was found that asks for this */

/* kinds of changes: places in changeTable[]. PUSH and POP change SP and the stack, and so do CALL and RET */
enum {
	CH_MEMORY, CH_RM_FLAGS, CH_REG8_FLAGS, CH_REG16_FLAGS, CH_AL_FLAGS, CH_AX_FLAGS, CH_PUSH,
	CH_POP_ES, CH_NONE, CH_POP_SS, CH_POP_DS, CH_CX_FLAGS, CH_DX_FLAGS, CH_BX_FLAGS,
	CH_SP_FLAGS, CH_BP_FLAGS, CH_SI_FLAGS, CH_DI_FLAGS, CH_POP_AX, CH_POP_CX, CH_POP_DX,
	CH_POP_BX, CH_SP, CH_POP_BP, CH_POP_SI, CH_POP_DI, CH_POPA, CH_INS,
	CH_OUTS, CH_RM, CH_FLAGS, CH_XCHG8, CH_XCHG16, CH_REG8, CH_REG16,
	CH_SREG, CH_AX, CH_AX_CX, CH_AX_DX, CH_AX_BX, CH_AX_SP, CH_AX_BP,
	CH_AX_SI, CH_AX_DI, CH_POPF, CH_LAHF, CH_AL, CH_MOVS, CH_CMPS,
	CH_STOS, CH_LODSB, CH_LODSW, CH_SCAS, CH_CL, CH_DL, CH_BL,
	CH_AH, CH_CH, CH_DH, CH_BH, CH_CX, CH_DX, CH_BX,
	CH_BP, CH_SI, CH_DI, CH_LES, CH_LDS, CH_ENTER, CH_IN8,
	CH_IN16, CH_OUT, CH_DIVIDE, CH_FPU, CH_FPU_ST, CH_FPU_ST_REG, CH_FPU_RM,
	CH_FPU_MEMORY, CH_FPU_REG, CH_FPU_ALL, CH_FPU_ST_ST1, CH_POP_FS, CH_POP_GS, CH_POP_RM,
	CH_MOVSD, CH_CMPSD, CH_STOSD, CH_LODSD, CH_SCASD, CH_LSS, CH_LFS,
	CH_LGS, CH_REG_FLAGS, CH_INSD, CH_EAX, CH_EAX_EDX
};

/* ---- the tables (CHANGES.C), 32E0h to 3638h of DGROUP */
extern stepChanges changeTable[96];	/* 32E0h: by CH_ */
extern unsigned char opcodeChanges[256];	/* 3400h: CH_ by the first byte */
extern unsigned char groupChanges[32];	/* 3500h: F6, F7, FE and FF, 8 for each */
extern unsigned char floatChanges[131];	/* 3520h: as floatTable[]. The last three are not used */
extern unsigned char changesD9E0[8], changesD9E8[8], changesD9F0[8], changesD9F8[8], changesDBE0[8];	/* 35A3h */
extern unsigned char arplChanges[1];	/* 35CBh */
extern unsigned char segmentChanges[4];	/* 35CCh: PUSH FS, POP FS, PUSH GS, POP GS */
extern unsigned char changes386[44];	/* 35D0h: by OP386_, less FIRST_386 */
extern unsigned char changes486[3];	/* 35FCh: there are none for the last three instructions */
extern unsigned byteRegisterBits[8];	/* 3623h: SR_LOW_BYTES or SR_HIGH_BYTES, and the register's bit */

/* ---- the execution history (HISTORY.C, ovr108): a ring of bytes with a record for every instruction that can be taken
   back. Behind the record are the old contents of all that the instruction changed, in the order of the SR_ here */

#define SR_MEMORY	0x80		/* in segments */
#define FPU_REGISTER_BYTES	10
#define FPU_ENVIRONMENT_BYTES	14	/* what FSAVE writes before the registers */
#define SEGMENT_REGISTERS	6

int far numberOfSteps(void);
void far logStep(stepChanges *what, address *to, int n);
int far distanceToSource(void);
void far mapHistoryInFrame(void);
int far pascal isInHistory(char far *record, int n);
void far pascal stepAddress(address *to, int number);
void far pascal clearHistory(int show);
void far startHistory(void);
/* match: HISTORY.C should define these ten, for no other file comes before it; but the names that they have in other
   sources do not give the original's order */
extern int historyCount;		/* 9360h: instructions that can be taken back; -1: not counted yet */
extern unsigned historyOffset;		/* 9362h: of the memory that was got for the ring */
extern unsigned historySegment;		/* 9364h */
extern int historyExists;		/* 9366h */
extern unsigned historyEnd;		/* 9368h: where the newest bytes meet the oldest */
extern unsigned historyPages;		/* 936Ah: of expanded memory */
extern unsigned historySize;		/* 936Ch: bytes in the ring */
extern unsigned historyStart;		/* 936Eh: offset of the first one */
extern char far *lastStep;		/* 9370h: the newest record */
extern unsigned historyLast;		/* 9374h: offset of its last byte */
extern char *fpuRegisters[];		/* 35FFh: ST(0) to ST(7) in savedFpu */
extern char *segmentRegisters[];	/* 360Fh: ES, CS, SS, DS, FS, GS in programRegs */
extern unsigned char registerBits[];	/* 361Bh: 1, 2, 4 ... */
extern char segmentBits[];		/* 3633h */
void far pascal takeBytes(char far *record, unsigned *at, int n, void *to, int wraps);
int far undoInstruction(void);

#define historyBlock	(*(char far **)&historyOffset)

#endif
