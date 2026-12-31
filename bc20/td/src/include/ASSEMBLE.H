/* ASSEMBLE.H: the built-in assembler of the CPU window (ASSEMBLE.C and ASMOPER.C) */
#ifndef ASSEMBLE_H
#define ASSEMBLE_H

#include "TDWNAMES.H"
#include "DISASM.H"
#include "EXPRASM.H"

/* ---- an operand of the instruction */
typedef struct {
	char kind;			/* OK_ */
	unsigned char modrm;		/* the second byte of the instruction, for this operand; its middle bits are 0 */
	unsigned char sib;		/* and the third one, for an address of 32 bits */
	long number;			/* the constant, the number of the register, the displacement or the offset */
	int segment;			/* of a far address */
	unsigned char prefix;		/* the segment that was named, by its place in segmentNames, or NO_PREFIX */
	char size;			/* AK_BYTE ... AK_TBYTE, or 0 when it is not known */
} operand;
#define NO_PREFIX	0xFF

/* operand.kind */
#define OK_NONE		0
#define OK_REG8		1
#define OK_REG16	2		/* or of 32 bits */
#define OK_SEGMENT	3		/* a segment register */
#define OK_CONSTANT	4
#define OK_MEMORY	5
#define OK_FAR		6		/* an address in another segment, for a far jump or call */
#define OK_ST		0x0E		/* a register of the coprocessor */
/* what an instruction can ask for besides: see servesAs() */
#define OK_AL		7
#define OK_AX		8
#define OK_DIRECT	9		/* memory at a number, without registers */
#define OK_DX		0x0A
#define OK_CL		0x0B
#define OK_RM8		0x0C		/* a register or memory */
#define OK_RM16		0x0D
#define OK_NEVER	0x0F		/* this opcode is not found in this way */
#define OK_WIDE		0x10		/* a word register or a constant */
#define OK_RM16_286	0x11		/* the same as OK_RM16, but only for encode286() */

#define LAST_SEGMENT_REGISTER	23	/* as FIRST_SEGMENT_REGISTER in EXPR.H */

/* ---- what can be wrong with an instruction: places in errors[] (MESSAGES.H) */
#define ERROR_OPERANDS		0	/* "Invalid operand(s)" */
#define ERROR_MNEMONIC		1	/* "Invalid instruction mnemonic" */
#define ERROR_EXTRA_INPUT	2	/* "Extra input after expression" */
#define ERROR_SEPARATOR		3	/* "Invalid operand separator" */
#define ERROR_REGISTER_USE	BY_VERSION(4, 3)	/* "Register cannot be used with this operator" */
#define ERROR_REGISTERS		BY_VERSION(8, 6)	/* "Invalid register combination in address expression" */
#define ERROR_OVERRIDES		BY_VERSION(0x0B, 0x08)	/* "Can't have more than one segment override" */
#define ERROR_SIZE		BY_VERSION(0x10, 0x0D)	/* "Operand size unknown" */
#define ERROR_CONSTANT		BY_VERSION(0x11, 0x0E)	/* "Immediate operand out of range" */
#define ERROR_TOO_FAR		BY_VERSION(0x12, 0x0F)	/* "Destination too far away" */
#define ERROR_INSTRUCTION	BY_VERSION(0x13, 0x10)	/* "Invalid instruction" */

/* ---- ASSEMBLE.C */
int far pascal assemble(address *at, char *text, int *error);	/* the instruction in TEXT, as it has to be at AT, into
								   assembledBytes. Gives the bytes it has, or 0. ERROR gets its
								   place in errors[], or NO_ERROR */
void far pascal setError(int error);				/* only the first one stays */
void far pascal emitModrmBytes(operand *o, int reg);
void far emitPrefixes(void);
#ifdef BC30
int far pascal encodeCoprocessor(int n);			/* the first of the encoders: see below */
int far pascal encode186(int n);
#endif
int far pascal findKeyByValue(unsigned char *pairs, unsigned char value);
int far pascal servesAs(operand *o, unsigned char kind);
/* instruction N of names486[], names386[] and names286[], counted from 0 on, and INS_ N of the 8086.
   match: the first three names have the same hash, so the linker keeps the order in which they are declared */
/* match: the linker sees the name on the right, which has the right place in the order of the overlay's functions */
#define encode8086	encode8086Opcode

#ifdef TD286
/* match: Turbo C 2.01 lays uninitialised variables out by a key of the name, and TD286.EXE has ASSEMBLE.C's in another order
   than TD.EXE. The names on the right are ours and have that order; only the order is proved */
#define assembledBytes		asmBytes
#define instructionSegment	atSegment
#define instructionNumber	nameNumber
#endif
#ifdef BC30
extern char dwordOperands;		/* match: the two in this order */
#endif
extern char longAddress;		/* the instruction needs prefix 67: addresses of 32 bits */
extern char dwordOperands;		/* and prefix 66: operands of 32 bits */
extern int instructionNumber;		/* INS_ of DISASM.H */
extern int instructionSegment;		/* where the instruction is going to be */
#if defined(BC30) && !defined(TD286)
#if !defined(TDW) || defined(PROFILER)	/* static in TDW.EXE */
extern operand operand1, operand2, operand3;	/* match: declared here for the order of the variables of ASSEMBLE.C */
#endif
#if !defined(TDW) || defined(PROFILER)	/* static in TDW.EXE */
extern int inputError;			/* ERROR_, or NO_ERROR */
#endif
#endif
extern char assembledBytes[10];

/* ---- ASMOPER.C */
void far pascal readInstructionOperand(operand *o);	/* from the current token on */

#endif
