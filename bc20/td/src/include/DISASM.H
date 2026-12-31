/* DISASM.H: the disassembler (DISASM.C), and its tables of instructions, which the assembler uses, too */
#ifndef DISASM_H
#define DISASM_H

#include "PROGRAM.H"

/* ---- the numbers of the instructions: their places in instructionNames[]. In opcodeTable[] they are also what an opcode
   is, so there are numbers without a name behind them, and those of the other tables */
enum {
	INS_AAA, INS_AAD, INS_AAM, INS_AAS, INS_ADC, INS_ADD, INS_AND, INS_CALL,
	INS_CBW, INS_CLC, INS_CLD, INS_CLI, INS_CMC, INS_CMP, INS_CMPSB, INS_CWD,
	INS_DAA, INS_DAS, INS_DEC, INS_DIV, INS_ESC, INS_HLT, INS_IDIV, INS_IMUL,
	INS_IN, INS_INC, INS_INT, INS_INTO, INS_IRET, INS_JCXZ, INS_JMP, INS_JO,
	INS_JNO, INS_JB, INS_JNB, INS_JE, INS_JNE, INS_JBE, INS_JA, INS_JS,
	INS_JNS, INS_JP, INS_JNP, INS_JL, INS_JNL, INS_JLE, INS_JG, INS_LAHF,
	INS_LDS, INS_LEA, INS_LES, INS_LOCK, INS_LODSB, INS_LOOP, INS_LOOPNZ, INS_LOOPZ,
	INS_MOV, INS_MOVSB, INS_MUL, INS_NEG, INS_NOP, INS_NOT, INS_OR, INS_OUT,
	INS_POP, INS_POPF, INS_PUSH, INS_PUSHF, INS_RCL, INS_RCR, INS_REPNZ, INS_RET,
	INS_ROL, INS_ROR, INS_SAHF, INS_SAR, INS_SBB, INS_SCASB, INS_SHL, INS_SHR,
	INS_STC, INS_STD, INS_STI, INS_STOSB, INS_SUB, INS_TEST, INS_WAIT, INS_XCHG,
	INS_XLAT, INS_XOR, INS_ES, INS_SS, INS_CS, INS_DS, INS_INT3, INS_MOVSW,
	INS_LODSW, INS_SCASW, INS_CMPSW, INS_STOSW, INS_DB, INS_DW, INS_REP, INS_RETF,
	INS_FS, INS_GS, INS_ADDRESS_SIZE, INS_OPERAND_SIZE
};
#define INS_SHIFT_BY	0x79		/* C0, C1: groups of instructions that the middle bits of the second byte select */
#define INS_TWO_BYTES	0x7A		/* 0F */
#define INS_GROUP_FE	0x7B		/* FE, FF */
#define INS_GROUP_F6	0x7C		/* F6, F7 */
#define INS_SHIFT	0x7D		/* D0 to D3 */
#define INS_IMMEDIATE	0x7E		/* 80 to 83 */
enum {
	OP186_BOUND = 0x80, OP186_ENTER, OP186_INSB, OP186_INSW, OP186_LEAVE,
	OP186_OUTSB, OP186_OUTSW, OP186_POPA, OP186_PUSHA, OP186_PUSH
};
#define FIRST_186	0x80		/* names186[] begins with it, and so on */
enum {
	OP286_ARPL = 0x90, OP286_CLTS, OP286_LAR, OP286_LGDT, OP286_LIDT,
	OP286_LLDT, OP286_LMSW, OP286_LSL, OP286_LTR, OP286_SGDT,
	OP286_SIDT, OP286_SLDT, OP286_SMSW, OP286_STR, OP286_VERR,
	OP286_VERW, OP286_LOADALL
};
#define FIRST_286	0x90
enum {
	OP386_BSF = 0xA0, OP386_BSR, OP386_BT, OP386_BTC, OP386_BTR, OP386_BTS,
	OP386_CDQ, OP386_CWDE, OP386_IRETD, OP386_LFS, OP386_LGS, OP386_LSS,
	OP386_MOVSX, OP386_MOVZX, OP386_POPAD, OP386_POPFD, OP386_PUSHAD, OP386_PUSHFD,
	OP386_SETA, OP386_SETB, OP386_SETBE, OP386_SETE, OP386_SETG, OP386_SETL,
	OP386_SETLE, OP386_SETNB, OP386_SETNE, OP386_SETNL, OP386_SETNO, OP386_SETNP,
	OP386_SETNS, OP386_SETO, OP386_SETP, OP386_SETS, OP386_SHLD, OP386_SHRD,
	OP386_CMPSD, OP386_STOSD, OP386_LODSD, OP386_MOVSD, OP386_SCASD, OP386_INSD,
	OP386_OUTSD, OP386_JECXZ
};
#define FIRST_386	0xA0		/* the same number as OP286_LOADALL */
enum {
	OP486_BSWAP = 0xE0, OP486_XADD, OP486_CMPXCHG, OP486_INVD, OP486_WBINVD, OP486_INVLPG
};
#define FIRST_486	0xE0

/* ---- the instructions of the 8087: places in floatNames[] */
enum {
	F87_NONE, F87_FABS, F87_FADD, F87_FADDP, F87_FBLD, F87_FBSTP, F87_FCHS,
	F87_FCLEX, F87_FCOM, F87_FCOMP, F87_FCOMPP, F87_FDECSTP, F87_FDISI, F87_FDIV,
	F87_FDIVP, F87_FDIVR, F87_FDIVRP, F87_FENI, F87_FFREE, F87_FIADD, F87_FICOM,
	F87_FICOMP, F87_FIDIV, F87_FIDIVR, F87_FILD, F87_FIMUL, F87_FINCSTP, F87_FINIT,
	F87_FIST, F87_FISTP, F87_FISUB, F87_FISUBR, F87_FLD, F87_FLDCW, F87_FLDENV,
	F87_FLDLG2, F87_FLDLN2, F87_FLDL2E, F87_FLDL2T, F87_FLDPI, F87_FLDZ, F87_FLD1,
	F87_FMUL, F87_FMULP, F87_FNOP, F87_FPATAN, F87_FPREM, F87_FPTAN, F87_FRNDINT,
	F87_FRSTOR, F87_FSAVE, F87_FSCALE, F87_FSQRT, F87_FST, F87_FSTCW, F87_FSTENV,
	F87_FSTP, F87_FSTSW, F87_FSUB, F87_FSUBP, F87_FSUBR, F87_FSUBRP, F87_FTST,
	F87_FWAIT, F87_FXAM, F87_FXCH, F87_FXTRACT, F87_FYL2X, F87_FYL2XP1, F87_F2XM1,
	F87_FSETPM, F87_FCOS, F87_FSIN, F87_FPREM1, F87_FSINCOS, F87_FUCOM, F87_FUCOMP,
	F87_FUCOMPP, F87_END
};
#define F87_D9E0	0x4F		/* in floatTable[]: the last three bits select the instruction, */
#define F87_D9E8	0x50		/* and it has no operand */
#define F87_D9F0	0x51
#define F87_D9F8	0x52
#define F87_DBE0	0x53
#define F87_INVALID	0x54

extern char *instructionNames[];	/* INS_. This table and the next ones end with 0 */
extern char *names186[];		/* OP186_, less FIRST_186 */
extern char *names286[];
extern char *names386[];
extern char *names486[];		/* the 0 behind it is the first entry of floatNames[] */
extern char *floatNames[];		/* F87_; the first one is 0 */
extern unsigned char opcodeTable[256];	/* INS_ or OP186_ for the first byte of an instruction */
extern unsigned char floatTable[128];	/* F87_, see FLOAT_INDEX */
extern unsigned char secondOpcodes[];	/* pairs for lookUp(): the byte behind 0F, and OP386_ */
extern unsigned char groupNames[32];	/* INS_ by the opcode's group and the middle bits of the second byte */
extern unsigned char namesD9E0[8], namesD9E8[8], namesD9F0[8], namesD9F8[8], namesDBE0[8];	/* F87_ */
extern unsigned char longForms[];	/* pairs: an instruction, and what it is with 32 bits */

/* the opcodes whose second byte selects the instruction: groups of eight in groupNames[] */
#define GROUP_IMMEDIATE	0		/* 80 to 83 */
#define GROUP_SHIFT	1		/* C0, C1, D0 to D3 */
#define GROUP_F6	2
#define GROUP_FE	3

/* the place of an escape in floatTable[]: opcode D8 to DF, and the second byte */
#define FLOAT_REGISTER	0x40		/* the operand is not in memory */
#define FLOAT_INDEX(opcode, modrm) \
	(((opcode) & 7) << 3 | ((modrm) >> 3 & 7) + (((modrm) & MOD) == MOD ? FLOAT_REGISTER : 0))

/* ---- the second byte of many instructions: how the operand is addressed */
#define MOD		0xC0		/* all of these bits: the operand is a register */
#define REG(modrm)	(((modrm) >> 3) & 7)
#define RM(modrm)	((modrm) & 7)
#define MOD_BYTE	0x40		/* in memory, and a displacement of 8 bits follows */
#define MOD_WORD	0x80		/* one of 16 bits, or of 32 when the address has 32 bits */
#define RM_NUMBER16	6		/* without a displacement: no register, but the address itself follows. With 16 bits, */
#define RM_NUMBER32	5		/* and with 32 */
#define RM_SIB		4		/* 32 bits only: a third byte says which registers are added: scale, index, base */
#define NO_INDEX	4		/* in its middle bits */

/* ---- prefixes for a segment: also in the interrupts of the 8087's emulator */
typedef struct {
	char *text;			/* "es:" */
	unsigned *segment;		/* where its value is */
} segmentPrefix;
extern segmentPrefix segmentPrefixes[6];	/* SP_. For cs: it is that of the instruction */
#define SP_ES		0
#define SP_SS		1
#define SP_CS		2
#define SP_DS		3
#define SP_FS		4
#define SP_GS		5

/* ---- the program's registers by the numbers that the processor gives them */
extern char *wordRegisters[8];		/* AX, CX, DX, BX, SP, BP, SI, DI; EAX to EDI begin there, too */
extern char *byteRegisters[8];		/* AL, CL, DL, BL, AH, CH, DH, BH */

/* ---- the flags, bit by bit, for conditional jumps */
struct conditionFlags {
	unsigned carry : 1;
	unsigned : 1;
	unsigned parity : 1;
	unsigned : 1;
	unsigned adjust : 1;
	unsigned : 1;
	unsigned zero : 1;
	unsigned sign : 1;
	unsigned trap : 1;
	unsigned interrupts : 1;
	unsigned direction : 1;
	unsigned overflow : 1;
	unsigned : 4;
};
#define FLAG_CARRY	1		/* the same in FLAGS16 */
#define FLAG_PARITY	4
#define FLAG_ZERO	0x40
#define FLAG_SIGN	0x80
#define FLAG_OVERFLOW	0x800
#define CONDITION	(*(struct conditionFlags *)&regsOfDebuggee.flags)

/* ---- how the program goes on after an instruction, or what memory it uses */
#define FLOW_NEXT	0
#define FLOW_RETURN	1
#define FLOW_JUMP	2
#define FLOW_CONDITIONAL 3
#define FLOW_CALL	4
#define FLOW_INT	5
#define FLOW_DS		6		/* it goes on with the next one, but has an operand in memory: at DS, */
#define FLOW_ES		7		/* at ES, */
#define FLOW_DS_ES	8		/* or both, as MOVS and CMPS */
#define FLOW_KIND	0x3F
#define FLOW_INDIRECT	0x80		/* with FLOW_JUMP and FLOW_CALL: the target is in a register or in memory */

/* ---- DISASM.C */
int far pascal disassemble(address *at, char *to, int size);	/* the bytes it has; TO may be 0 */
int far pascal targetOf(address *a);		/* 1 for a jump, a call or an interrupt: A is its target then */
#if defined(BC30) && defined(TD286)
void far switchSegmentSize(void);
#endif
#if !defined(BC30) || defined(TD286)	/* match: the stubs of TD.EXE 3.0 have the two in the other order */
void far saveStep(void);			/* writes the instruction at programCounter into the execution history */
#endif
/* match: the linker sees the name on the right, which has the right place in the order of the overlay's functions */
#define followCall	isCallTarget
int far pascal followCall(address *a);		/* the length of a call, or 0; A is its target then */
#if defined(BC30) && !defined(TD286)
void far saveStep(void);
#else
int far findFlow(address *a, int *flow);	/* the same with FLOW_; gives the length. match: 3.0 has no prototype; only LINESCAN.ASM calls it */
#endif
#ifdef TD286
#define contentValue	contentsText		/* match: its name there has to fit another order of the variables (DISASM.C) */
#endif
extern char contentValue[40];			/* "ds:1234 = 5678", an operand in memory and what is there */

#endif
