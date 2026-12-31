/* target: ovr091 */
/* tdw: seg038_0000 */
/* td286: seg040 */
/* td286 bc30: seg042 */
/* opts: -mm -O -d -Y -Z */
/* also target: ovr092 */
/* tdw bc30: seg050_0000 */
/* td bc30: ovr093 ovr094 */
/* ASSEMBLE.C: the built-in assembler. assemble() reads a line, looks its instruction up in the disassembler's tables of names
   and finds the opcode for its operands. The bytes go into assembledBytes[].

   This one source fills two overlays: with #pragma codeseg the second one gets what came with the processors from the 80286
   on; the few instructions of the 80186 are in the first.
   match: the names of the variables and functions also decide in which order they lie in the program */
#include "PRIVATE.H"
#include "ASSEMBLE.H"

#ifdef TD286
#undef register		/* match: in this file Turbo C 2.01 needs the keyword (README.md, `register') */
/* match: Turbo C 2.01 lays uninitialised variables out by a key of the name, and TD286.EXE has them in another order than
   TD.EXE. The names on the right are ours and have that order; only the order is proved. ASSEMBLE.H has the public ones */
#define fpuStart	fpuLead
#define startOffset	atOffset
#define endAt		endOfBytes
#define inputError	encodeError
#define pairIndex	positionOfPair
#endif

/* ---- other names for instructions, and what they stand for */
static char *setAliases[] = {
	"setnbe", "setnae", "setna", "setz", "setnle", "setnge", "setng", "setae",
	"setnz", "setge", "setpo", "setpe", 0
};
static unsigned char setNumbers[] = {			/* OP386_, less FIRST_386 */
	OP386_SETA - FIRST_386, OP386_SETB - FIRST_386, OP386_SETBE - FIRST_386, OP386_SETE - FIRST_386,
	OP386_SETG - FIRST_386, OP386_SETL - FIRST_386, OP386_SETLE - FIRST_386, OP386_SETNB - FIRST_386,
	OP386_SETNE - FIRST_386, OP386_SETNL - FIRST_386, OP386_SETNP - FIRST_386, OP386_SETP - FIRST_386
};
static char *synonyms[] = {
	"jnae", "jc", "jna", "jz", "jnge", "jng", "jae", "jnc",
	"jnbe", "jnz", "jge", "jnle", "jpo", "jpe", "retn", "repne",
	"repe", "repz", "loope", "loopne", "xlatb", 0
};
static unsigned char synonymNumbers[] = {
	INS_JB, INS_JB, INS_JBE, INS_JE, INS_JL, INS_JLE, INS_JNB, INS_JNB,
	INS_JA, INS_JNE, INS_JNL, INS_JG, INS_JNP, INS_JP, INS_RET, INS_REPNZ,
	INS_REP, INS_REP, INS_LOOPZ, INS_LOOPNZ, INS_XLAT
};

/* ---- tables with two numbers in each byte */
#define TWO(first, second)	((first) | (second) << 4)
#define HALF(table, n)		(table[(n) / 2] >> ((n) & 1 ? 4 : 0) & 0xF)

#ifdef BC30				/* of a near call or jump: it counts from behind its last byte, and prefixes can come first */
#define DISPLACEMENT	(operand1.number - startOffset - (endAt - assembledBytes) - 2)
#else
#define DISPLACEMENT	(operand1.number - startOffset - 3)
#endif

/* by the places in floatTable[]: which operands the instruction has there */
#define FF_NOT		0
#define FF_ALONE	1			/* none */
#define FF_REGISTER	2			/* st(n) */
#define FF_ST_REGISTER	3			/* st, st(n) */
#define FF_REGISTER_ST	4			/* st(n), st; or none, which means st(1), st */
#define FF_WORD		5			/* memory of this size */
#define FF_DWORD	6
#define FF_QWORD	7
#define FF_TBYTE	8
#define FF_NO_SIZE	9
#define FF_AX		0x0A			/* FSTSW AX, or memory */
static unsigned char floatForms[64] = {
/* D8 memory   */	TWO(FF_DWORD, FF_DWORD), TWO(FF_DWORD, FF_DWORD), TWO(FF_DWORD, FF_DWORD), TWO(FF_DWORD, FF_DWORD),
/* D9 memory   */	TWO(FF_DWORD, FF_NOT), TWO(FF_DWORD, FF_DWORD), TWO(FF_NO_SIZE, FF_WORD), TWO(FF_NO_SIZE, FF_WORD),
/* DA memory   */	TWO(FF_DWORD, FF_DWORD), TWO(FF_DWORD, FF_DWORD), TWO(FF_DWORD, FF_DWORD), TWO(FF_DWORD, FF_DWORD),
/* DB memory   */	TWO(FF_DWORD, FF_NOT), TWO(FF_DWORD, FF_DWORD), TWO(FF_NOT, FF_TBYTE), TWO(FF_NOT, FF_TBYTE),
/* DC memory   */	TWO(FF_QWORD, FF_QWORD), TWO(FF_QWORD, FF_QWORD), TWO(FF_QWORD, FF_QWORD), TWO(FF_QWORD, FF_QWORD),
/* DD memory   */	TWO(FF_QWORD, FF_NOT), TWO(FF_QWORD, FF_QWORD), TWO(FF_NO_SIZE, FF_NOT), TWO(FF_NO_SIZE, FF_AX),
/* DE memory   */	TWO(FF_WORD, FF_WORD), TWO(FF_WORD, FF_WORD), TWO(FF_WORD, FF_WORD), TWO(FF_WORD, FF_WORD),
/* DF memory   */	TWO(FF_WORD, FF_NOT), TWO(FF_WORD, FF_WORD), TWO(FF_TBYTE, FF_QWORD), TWO(FF_TBYTE, FF_QWORD),
/* D8 register */	TWO(FF_ST_REGISTER, FF_ST_REGISTER), TWO(FF_REGISTER, FF_REGISTER),
			TWO(FF_ST_REGISTER, FF_ST_REGISTER), TWO(FF_ST_REGISTER, FF_ST_REGISTER),
/* D9 register */	TWO(FF_REGISTER, FF_REGISTER), TWO(FF_ALONE, FF_DWORD), TWO(FF_NOT, FF_NOT), TWO(FF_NOT, FF_NOT),
/* DA register */	TWO(FF_NOT, FF_NOT), TWO(FF_NOT, FF_NOT), TWO(FF_NOT, FF_NOT), TWO(FF_NOT, FF_NOT),
/* DB register */	TWO(FF_NOT, FF_NOT), TWO(FF_NOT, FF_NOT), TWO(FF_NOT, FF_NOT), TWO(FF_NOT, FF_NOT),
/* DC register */	TWO(FF_REGISTER_ST, FF_REGISTER_ST), TWO(FF_REGISTER_ST, FF_REGISTER_ST),
			TWO(FF_REGISTER_ST, FF_REGISTER_ST), TWO(FF_REGISTER_ST, FF_REGISTER_ST),
/* DD register */	TWO(FF_REGISTER, FF_NOT), TWO(FF_REGISTER, FF_REGISTER), TWO(FF_NOT, FF_NOT), TWO(FF_NOT, FF_NOT),
/* DE register */	TWO(FF_REGISTER_ST, FF_REGISTER_ST), TWO(FF_REGISTER_ST, FF_ALONE),
			TWO(FF_REGISTER_ST, FF_REGISTER_ST), TWO(FF_REGISTER_ST, FF_REGISTER_ST),
/* DF register */	TWO(FF_NOT, FF_NOT), TWO(FF_NOT, FF_NOT), TWO(FF_NOT, FF_NOT), TWO(FF_NOT, FF_NOT)
};

static unsigned char prefixBytes[6] = {0x26, 0x2E, 0x36, 0x3E, 0x64, 0x65};	/* es: cs: ss: ds: fs: gs: */

/* the instructions of names186[] and names286[]: their operands, OK_, and the opcode */
typedef struct {
	char first, second;
	unsigned char opcode;
} simpleForm;
static simpleForm forms186[] = {
	{OK_REG16, OK_MEMORY, 0x62},		/* bound */
	{OK_CONSTANT, OK_CONSTANT, 0xC8},	/* enter */
	{OK_NONE, OK_NONE, 0x6C},		/* insb */
	{OK_NONE, OK_NONE, 0x6D},		/* insw */
	{OK_NONE, OK_NONE, 0xC9},		/* leave */
	{OK_NONE, OK_NONE, 0x6E},		/* outsb */
	{OK_NONE, OK_NONE, 0x6F},		/* outsw */
	{OK_NONE, OK_NONE, 0x61},		/* popa */
	{OK_NONE, OK_NONE, 0x60},		/* pusha */
	{OK_CONSTANT, OK_NONE, 0x68}		/* push */
};
/* for most of them the opcode is the byte behind 0F, 0 or 1, and the middle bits of the byte that follows.
   bug (read, not run): there is none for LOADALL, the last one of names286[]. What it finds are the bytes behind the table, and since
   no operand fits these, the answer is "Invalid operand(s)" */
#define GROUP_286(middle, opcode)	((middle) << 3 | (opcode))
#define ARPL		0x63
#define CLTS		6
#define LAR		2
#define LSL		3
static simpleForm forms286[] = {
	{OK_RM16_286, OK_REG16, ARPL},
	{OK_NONE, OK_NONE, CLTS},
	{OK_REG16, OK_RM16_286, LAR},
	{OK_MEMORY, OK_NONE, GROUP_286(2, 1)},		/* lgdt */
	{OK_MEMORY, OK_NONE, GROUP_286(3, 1)},		/* lidt */
	{OK_RM16_286, OK_NONE, GROUP_286(2, 0)},	/* lldt */
	{OK_RM16_286, OK_NONE, GROUP_286(6, 1)},	/* lmsw */
	{OK_REG16, OK_RM16_286, LSL},
	{OK_RM16_286, OK_NONE, GROUP_286(3, 0)},	/* ltr */
	{OK_MEMORY, OK_NONE, GROUP_286(0, 1)},		/* sgdt */
	{OK_MEMORY, OK_NONE, GROUP_286(1, 1)},		/* sidt */
	{OK_RM16_286, OK_NONE, GROUP_286(0, 0)},	/* sldt */
	{OK_RM16_286, OK_NONE, GROUP_286(4, 1)},	/* smsw */
	{OK_RM16_286, OK_NONE, GROUP_286(1, 0)},	/* str */
	{OK_RM16_286, OK_NONE, GROUP_286(4, 0)},	/* verr */
	{OK_RM16_286, OK_NONE, GROUP_286(5, 0)}		/* verw */
};
static unsigned char opcodes486[] = {0xC8, 0xC0, 0xA6, 8, 9, 1};	/* behind 0F, by OP486_ */

/* the operands of the instructions of the 80386 */
#define F3_REGISTER_RM	0
#define F3_BIT		1			/* bt ...: the bit is a constant or in a register */
#define F3_FAR_POINTER	2			/* lfs ... */
#define F3_EXTEND_BYTE	3			/* movsx, movzx */
#define F3_SET		4
#define F3_DOUBLE_SHIFT	5
#define F3_EXTEND_WORD	6
static struct {
	char first, second;
} operands386[] = {
	{OK_REG16, OK_RM16}, {OK_RM16, OK_WIDE}, {OK_REG16, OK_MEMORY}, {OK_REG16, OK_RM8},
	{OK_RM8, OK_NONE}, {OK_RM16, OK_REG16}, {OK_REG16, OK_RM16}
};
static unsigned char forms386[] = {		/* by the places of the pairs in secondOpcodes[] */
	F3_REGISTER_RM, F3_REGISTER_RM, F3_BIT, F3_BIT, F3_BIT, F3_BIT, F3_BIT, F3_FAR_POINTER,
	F3_FAR_POINTER, F3_FAR_POINTER, F3_EXTEND_BYTE, F3_EXTEND_BYTE, F3_EXTEND_BYTE, F3_EXTEND_BYTE, F3_SET, F3_SET,
	F3_SET, F3_SET, F3_SET, F3_SET, F3_SET, F3_SET, F3_SET, F3_SET,
	F3_SET, F3_SET, F3_SET, F3_SET, F3_SET, F3_SET, F3_DOUBLE_SHIFT, F3_DOUBLE_SHIFT,
	F3_DOUBLE_SHIFT, F3_DOUBLE_SHIFT
};
static unsigned char bitCodes[] = {4, 7, 6, 5};	/* bt, btc, btr, bts: the middle bits behind 0F BA */

/* ---- the 8086: by the opcode, which operands it takes. The names are those of OK_, shorter */
#define NONE		OK_NONE
#define REG8		OK_REG8
#define R16		OK_REG16
#define SEGMENT		OK_SEGMENT
#define CONSTANT	OK_CONSTANT
#define MEMORY		OK_MEMORY
#define FAR		OK_FAR
#define AL		OK_AL
#define AX		OK_AX
#define DIRECT		OK_DIRECT
#define DX		OK_DX
#define CL		OK_CL
#define RM8		OK_RM8
#define RM16		OK_RM16
#define NEVER		OK_NEVER
static unsigned char firstOperands[128] = {
/* 00 */	TWO(RM8, RM16), TWO(REG8, R16), TWO(AL, AX), TWO(SEGMENT, SEGMENT),
/* 08 */	TWO(RM8, RM16), TWO(REG8, R16), TWO(AL, AX), TWO(SEGMENT, NEVER),
/* 10 */	TWO(RM8, RM16), TWO(REG8, R16), TWO(AL, AX), TWO(SEGMENT, SEGMENT),
/* 18 */	TWO(RM8, RM16), TWO(REG8, R16), TWO(AL, AX), TWO(SEGMENT, SEGMENT),
/* 20 */	TWO(RM8, RM16), TWO(REG8, R16), TWO(AL, AX), TWO(NONE, NONE),
/* 28 */	TWO(RM8, RM16), TWO(REG8, R16), TWO(AL, AX), TWO(NONE, NONE),
/* 30 */	TWO(RM8, RM16), TWO(REG8, R16), TWO(AL, AX), TWO(NONE, NONE),
/* 38 */	TWO(RM8, RM16), TWO(REG8, R16), TWO(AL, AX), TWO(NONE, NONE),
/* 40 */	TWO(R16, R16), TWO(R16, R16), TWO(R16, R16), TWO(R16, R16),
/* 48 */	TWO(R16, R16), TWO(R16, R16), TWO(R16, R16), TWO(R16, R16),
/* 50 */	TWO(R16, R16), TWO(R16, R16), TWO(R16, R16), TWO(R16, R16),
/* 58 */	TWO(R16, R16), TWO(R16, R16), TWO(R16, R16), TWO(R16, R16),
/* 60 */	TWO(NEVER, NEVER), TWO(NEVER, NEVER), TWO(NEVER, NEVER), TWO(NEVER, NEVER),
/* 68 */	TWO(CONSTANT, NEVER), TWO(NEVER, NEVER), TWO(NEVER, NEVER), TWO(NEVER, NEVER),
/* 70 */	TWO(CONSTANT, CONSTANT), TWO(CONSTANT, CONSTANT), TWO(CONSTANT, CONSTANT), TWO(CONSTANT, CONSTANT),
/* 78 */	TWO(CONSTANT, CONSTANT), TWO(CONSTANT, CONSTANT), TWO(CONSTANT, CONSTANT), TWO(CONSTANT, CONSTANT),
/* 80 */	TWO(NEVER, NEVER), TWO(NEVER, NEVER), TWO(RM8, RM16), TWO(RM8, RM16),
/* 88 */	TWO(RM8, RM16), TWO(REG8, R16), TWO(RM16, R16), TWO(SEGMENT, RM16),
/* 90 */	TWO(NONE, R16), TWO(R16, R16), TWO(R16, R16), TWO(R16, R16),
/* 98 */	TWO(NONE, NONE), TWO(FAR, NONE), TWO(NONE, NONE), TWO(NONE, NONE),
/* A0 */	TWO(AL, AX), TWO(DIRECT, DIRECT), TWO(NONE, NONE), TWO(NONE, NONE),
/* A8 */	TWO(AL, AX), TWO(NONE, NONE), TWO(NONE, NONE), TWO(NONE, NONE),
/* B0 */	TWO(REG8, REG8), TWO(REG8, REG8), TWO(REG8, REG8), TWO(REG8, REG8),
/* B8 */	TWO(R16, R16), TWO(R16, R16), TWO(R16, R16), TWO(R16, R16),
/* C0 */	TWO(NEVER, NEVER), TWO(CONSTANT, NONE), TWO(R16, R16), TWO(RM8, RM16),
/* C8 */	TWO(NEVER, NEVER), TWO(CONSTANT, NONE), TWO(NONE, CONSTANT), TWO(NONE, NONE),
/* D0 */	TWO(NEVER, NEVER), TWO(NEVER, NEVER), TWO(NONE, NONE), TWO(NEVER, NONE),
/* D8 */	TWO(CONSTANT, CONSTANT), TWO(CONSTANT, CONSTANT), TWO(CONSTANT, CONSTANT), TWO(CONSTANT, CONSTANT),
/* E0 */	TWO(CONSTANT, CONSTANT), TWO(CONSTANT, CONSTANT), TWO(AL, AX), TWO(CONSTANT, CONSTANT),
/* E8 */	TWO(CONSTANT, CONSTANT), TWO(FAR, CONSTANT), TWO(AL, AX), TWO(DX, DX),
/* F0 */	TWO(NONE, NEVER), TWO(NONE, NONE), TWO(NONE, NONE), TWO(NEVER, NEVER),
/* F8 */	TWO(NONE, NONE), TWO(NONE, NONE), TWO(NONE, NONE), TWO(NEVER, NEVER)
};
static unsigned char secondOperands[128] = {
/* 00 */	TWO(REG8, R16), TWO(RM8, RM16), TWO(CONSTANT, CONSTANT), TWO(NONE, NONE),
/* 08 */	TWO(REG8, R16), TWO(RM8, RM16), TWO(CONSTANT, CONSTANT), TWO(NONE, NEVER),
/* 10 */	TWO(REG8, R16), TWO(RM8, RM16), TWO(CONSTANT, CONSTANT), TWO(NONE, NONE),
/* 18 */	TWO(REG8, R16), TWO(RM8, RM16), TWO(CONSTANT, CONSTANT), TWO(NONE, NONE),
/* 20 */	TWO(REG8, R16), TWO(RM8, RM16), TWO(CONSTANT, CONSTANT), TWO(NONE, NONE),
/* 28 */	TWO(REG8, R16), TWO(RM8, RM16), TWO(CONSTANT, CONSTANT), TWO(NONE, NONE),
/* 30 */	TWO(REG8, R16), TWO(RM8, RM16), TWO(CONSTANT, CONSTANT), TWO(NONE, NONE),
/* 38 */	TWO(REG8, R16), TWO(RM8, RM16), TWO(CONSTANT, CONSTANT), TWO(NONE, NONE),
/* 40 */	TWO(NONE, NONE), TWO(NONE, NONE), TWO(NONE, NONE), TWO(NONE, NONE),
/* 48 */	TWO(NONE, NONE), TWO(NONE, NONE), TWO(NONE, NONE), TWO(NONE, NONE),
/* 50 */	TWO(NONE, NONE), TWO(NONE, NONE), TWO(NONE, NONE), TWO(NONE, NONE),
/* 58 */	TWO(NONE, NONE), TWO(NONE, NONE), TWO(NONE, NONE), TWO(NONE, NONE),
/* 60 */	TWO(NEVER, NEVER), TWO(NEVER, NEVER), TWO(NEVER, NEVER), TWO(NEVER, NEVER),
/* 68 */	TWO(NONE, NEVER), TWO(NEVER, NEVER), TWO(NEVER, NEVER), TWO(NEVER, NEVER),
/* 70 */	TWO(NONE, NONE), TWO(NONE, NONE), TWO(NONE, NONE), TWO(NONE, NONE),
/* 78 */	TWO(NONE, NONE), TWO(NONE, NONE), TWO(NONE, NONE), TWO(NONE, NONE),
/* 80 */	TWO(NEVER, NEVER), TWO(NEVER, NEVER), TWO(REG8, R16), TWO(REG8, R16),
/* 88 */	TWO(REG8, R16), TWO(RM8, RM16), TWO(SEGMENT, MEMORY), TWO(RM16, NONE),
/* 90 */	TWO(NONE, AX), TWO(AX, AX), TWO(AX, AX), TWO(AX, AX),
/* 98 */	TWO(NONE, NONE), TWO(NONE, NONE), TWO(NONE, NONE), TWO(NONE, NONE),
/* A0 */	TWO(DIRECT, DIRECT), TWO(AL, AX), TWO(NONE, NONE), TWO(NONE, NONE),
/* A8 */	TWO(CONSTANT, CONSTANT), TWO(NONE, NONE), TWO(NONE, NONE), TWO(NONE, NONE),
/* B0 */	TWO(CONSTANT, CONSTANT), TWO(CONSTANT, CONSTANT), TWO(CONSTANT, CONSTANT), TWO(CONSTANT, CONSTANT),
/* B8 */	TWO(CONSTANT, CONSTANT), TWO(CONSTANT, CONSTANT), TWO(CONSTANT, CONSTANT), TWO(CONSTANT, CONSTANT),
/* C0 */	TWO(NEVER, NEVER), TWO(NONE, NONE), TWO(MEMORY, MEMORY), TWO(CONSTANT, CONSTANT),
/* C8 */	TWO(NEVER, NEVER), TWO(NONE, NONE), TWO(NONE, NONE), TWO(NONE, NONE),
/* D0 */	TWO(NEVER, NEVER), TWO(NEVER, NEVER), TWO(NONE, NONE), TWO(NEVER, NONE),
/* D8 */	TWO(RM8, RM8), TWO(RM8, RM8), TWO(RM8, RM8), TWO(RM8, RM8),
/* E0 */	TWO(NONE, NONE), TWO(NONE, NONE), TWO(CONSTANT, CONSTANT), TWO(AL, AX),
/* E8 */	TWO(NONE, NONE), TWO(NONE, NONE), TWO(DX, DX), TWO(AL, AX),
/* F0 */	TWO(NONE, NEVER), TWO(NONE, NONE), TWO(NONE, NONE), TWO(NEVER, NEVER),
/* F8 */	TWO(NONE, NONE), TWO(NONE, NONE), TWO(NONE, NONE), TWO(NEVER, NEVER)
};
/* and what follows the opcode */
#define F_MODRM		1			/* the byte that says how the operands are addressed */
#define F_ADDRESS	2
#define F_GROUP		3			/* that byte, with the middle bits from GROUP() */
#define F_BYTE		4			/* a constant */
#define F_WORD		5
#define F_ALONE		6
#define F_REGISTER	7			/* nothing, but a register's number is in the opcode */
#define F_SEGMENT	8			/* a segment register's number is in it */
#define F_GROUP_BYTE	9
#define F_GROUP_WORD	0x0A
#define F_SHORT		0x0B			/* a distance of 8 bits */
#define F_FAR		0x0C
#define F_REG_BYTE	0x0D			/* a register's number in the opcode, and a constant */
#define F_REG_WORD	0x0E
#define F_CALL		0x0F
#define F_JMP		0x10
#define F_ESCAPE	0x11
#define F_CONDITIONAL	0x12
#define F_IMUL		0x13
#define F_IMUL_BY	0x14			/* with a constant */
#define FORM		0x1F
#define GROUP(n)	((n) << 5)
#define GROUP_OF(form)	((form) >> 5)
static unsigned char operandForms[256] = {
/* 00 */	F_MODRM, F_MODRM, F_MODRM, F_MODRM, F_BYTE, F_WORD, F_SEGMENT, F_SEGMENT,
/* 08 */	F_MODRM, F_MODRM, F_MODRM, F_MODRM, F_BYTE, F_WORD, F_SEGMENT, 0,
/* 10 */	F_MODRM, F_MODRM, F_MODRM, F_MODRM, F_BYTE, F_WORD, F_SEGMENT, F_SEGMENT,
/* 18 */	F_MODRM, F_MODRM, F_MODRM, F_MODRM, F_BYTE, F_WORD, F_SEGMENT, F_SEGMENT,
/* 20 */	F_MODRM, F_MODRM, F_MODRM, F_MODRM, F_BYTE, F_WORD, F_ALONE, F_ALONE,
/* 28 */	F_MODRM, F_MODRM, F_MODRM, F_MODRM, F_BYTE, F_WORD, F_ALONE, F_ALONE,
/* 30 */	F_MODRM, F_MODRM, F_MODRM, F_MODRM, F_BYTE, F_WORD, F_ALONE, F_ALONE,
/* 38 */	F_MODRM, F_MODRM, F_MODRM, F_MODRM, F_BYTE, F_WORD, F_ALONE, F_ALONE,
/* 40 */	F_REGISTER, F_REGISTER, F_REGISTER, F_REGISTER, F_REGISTER, F_REGISTER, F_REGISTER, F_REGISTER,
/* 48 */	F_REGISTER, F_REGISTER, F_REGISTER, F_REGISTER, F_REGISTER, F_REGISTER, F_REGISTER, F_REGISTER,
/* 50 */	F_REGISTER, F_REGISTER, F_REGISTER, F_REGISTER, F_REGISTER, F_REGISTER, F_REGISTER, F_REGISTER,
/* 58 */	F_REGISTER, F_REGISTER, F_REGISTER, F_REGISTER, F_REGISTER, F_REGISTER, F_REGISTER, F_REGISTER,
/* 60 */	0, 0, 0, 0, 0, 0, 0, 0,
/* 68 */	F_WORD, 0, 0, 0, 0, 0, 0, 0,
/* 70 */	F_CONDITIONAL, F_CONDITIONAL, F_CONDITIONAL, F_CONDITIONAL, F_CONDITIONAL, F_CONDITIONAL, F_CONDITIONAL, F_CONDITIONAL,
/* 78 */	F_CONDITIONAL, F_CONDITIONAL, F_CONDITIONAL, F_CONDITIONAL, F_CONDITIONAL, F_CONDITIONAL, F_CONDITIONAL, F_CONDITIONAL,
/* 80 */	0, 0, 0, 0, F_MODRM, F_MODRM, F_MODRM, F_MODRM,
/* 88 */	F_MODRM, F_MODRM, F_MODRM, F_MODRM, F_MODRM, F_MODRM, F_MODRM, F_GROUP,
/* 90 */	F_ALONE, F_REGISTER, F_REGISTER, F_REGISTER, F_REGISTER, F_REGISTER, F_REGISTER, F_REGISTER,
/* 98 */	F_ALONE, F_ALONE, F_FAR, F_ALONE, F_ALONE, F_ALONE, F_ALONE, F_ALONE,
/* A0 */	F_ADDRESS, F_ADDRESS, F_ADDRESS, F_ADDRESS, F_ALONE, F_ALONE, F_ALONE, F_ALONE,
/* A8 */	F_BYTE, F_WORD, F_ALONE, F_ALONE, F_ALONE, F_ALONE, F_ALONE, F_ALONE,
/* B0 */	F_REG_BYTE, F_REG_BYTE, F_REG_BYTE, F_REG_BYTE, F_REG_BYTE, F_REG_BYTE, F_REG_BYTE, F_REG_BYTE,
/* B8 */	F_REG_WORD, F_REG_WORD, F_REG_WORD, F_REG_WORD, F_REG_WORD, F_REG_WORD, F_REG_WORD, F_REG_WORD,
/* C0 */	0, 0, F_WORD, F_ALONE, F_MODRM, F_MODRM, F_GROUP_BYTE, F_GROUP_WORD,
/* C8 */	0, 0, F_WORD, F_ALONE, F_ALONE, F_BYTE, F_ALONE, F_ALONE,
/* D0 */	0, 0, 0, 0, F_ALONE, F_ALONE, 0, F_ALONE,
/* D8 */	F_ESCAPE, F_ESCAPE, F_ESCAPE, F_ESCAPE, F_ESCAPE, F_ESCAPE, F_ESCAPE, F_ESCAPE,
/* E0 */	F_SHORT, F_SHORT, F_SHORT, F_SHORT, F_BYTE, F_BYTE, F_BYTE, F_BYTE,
/* E8 */	F_CALL, F_JMP, F_FAR, F_SHORT, F_ALONE, F_ALONE, F_ALONE, F_ALONE,
/* F0 */	F_ALONE, 0, F_ALONE, F_ALONE, F_ALONE, F_ALONE, 0, 0,
/* F8 */	F_ALONE, F_ALONE, F_ALONE, F_ALONE, F_ALONE, F_ALONE, 0, 0
};

/* ---- the instruction that is being put together */
#if defined(BC30) && !defined(TD286)
ONLY_HERE operand operand1, operand2, operand3;
ONLY_HERE int inputError;				/* ERROR_, or NO_ERROR */
#else
static int inputError;				/* ERROR_, or NO_ERROR */
static operand operand1, operand2, operand3;
#endif
static char *endAt;				/* the next free byte of assembledBytes */
#ifdef BC30
static unsigned startOffset;			/* where it is going to be */
#endif
char longAddress;
char dwordOperands;
int instructionNumber;
static unsigned char fpuStart, fpuModrm;	/* its two bytes, for the 8087 */
char assembledBytes[10];
int instructionSegment;
#ifndef BC30
static unsigned startOffset;			/* where it is going to be */
#endif
static char pairIndex;				/* findKeyByValue(): the number of the pair, from 0 on */

#define BYTES_SO_FAR	(endAt - assembledBytes)
#define RESULT		(inputError >= 0 ? 0 : BYTES_SO_FAR)

/* reads the next token; gives its TK_ */
static int far readToken(void)
{
	return (*assemblerTokenReader())();
}

/* one more byte of the instruction */
static void near pascal emitByte(unsigned char b)
{
	*endAt++ = b;
}

static void near pascal emitWord(int n)
{
	emitByte(n);
	emitByte(((char *)&n)[1]);
}

/* a word, or a dword when the operands have 32 bits */
static void near pascal emitWide(long n)
{
	emitWord(n);
	if (dwordOperands)
		emitWord(n >> 16);
}

/* the bytes for the 8087, with the number of a register. Gives how many they are */
static int near pascal emitFloat(char reg)
{
	emitByte(fpuStart);
	emitByte(fpuModrm | reg);
	return 2;
}

/* only the first error stays */
void far pascal setError(int error)
{
	if (inputError < 0)
		inputError = error;
}

typedef int (far pascal *encoder)(int n);

/* when NAME is in NAMES, ENCODE gets its number. Gives the result, or less than 0 */
static int near pascal encodeName(char **names, char *name, encoder encode)
{
	int n = findTextIgnoringCase(names, name);

	if (n < 0)
		return n;
	return (*encode)(n);
}

/* the second byte of an instruction, with REG in the middle, and what belongs to it: the third byte and the displacement.
   bug (read, not run): 6 in the last bits is an address without registers only when it has 16 bits. With 32 bits it is [esi], and
   gets two bytes more than it should have */
void far pascal emitModrmBytes(operand *o, int reg)
{
	emitByte(o->modrm | reg << 3);
	if (longAddress && RM(o->modrm) == RM_SIB) {
		emitByte(o->sib);
		if (RM(o->sib) == RM_NUMBER32 && !(o->modrm & MOD))
			o->modrm |= MOD_WORD;		/* no base: a displacement of 32 bits has to follow */
	}
	switch (o->modrm & MOD) {
	case 0:
		if (RM(o->modrm) == RM_NUMBER16)
			emitWord(o->number);
		break;
	case MOD_BYTE:
		emitByte(o->number);
		break;
	case MOD_WORD:
		emitWord(o->number);
		if (longAddress)
			emitWord(o->number >> 16);
		break;
	}
}

/* what comes before the opcode: the segment that was named, and the prefixes for 32 bits. NO_PREFIX has all bits set */
void far emitPrefixes(void)
{
	if ((operand1.prefix | operand2.prefix) != NO_PREFIX)
		setError(ERROR_OVERRIDES);
	if ((operand1.prefix & operand2.prefix) != NO_PREFIX)
		emitByte(prefixBytes[operand1.prefix == NO_PREFIX ? operand2.prefix : operand1.prefix]);
	if (longAddress)
		emitByte(0x67);
	if (dwordOperands)
		emitByte(0x66);
}

/* instruction N of the 8087, counted from the second entry of floatNames[] on */
int far pascal encodeCoprocessor(int n)
{
	int i;
#ifndef BC30
	unsigned char form, name;
	unsigned char *names;
#endif

	n++;
	endAt = assembledBytes;
	emitPrefixes();
	for (i = 0; i < 128; i++) {
#ifdef BC30
		unsigned char form, name;

		form = HALF(floatForms, i);
		name = floatTable[i];
		if (name == n && operand1.kind == OK_NONE && form == FF_REGISTER_ST) {	/* fadd without operands means faddp */
			unsigned char popping = F87_INVALID;	/* its twin that pops the stack */

			switch (n) {
			case F87_FADD:
				popping = F87_FADDP;
				break;
			case F87_FMUL:
				popping = F87_FMULP;
				break;
			case F87_FDIV:
				popping = F87_FDIVP;
				break;
			case F87_FSUB:
				popping = F87_FSUBP;
				break;
			case F87_FDIVR:
				popping = F87_FDIVRP;
				break;
			case F87_FSUBR:
				popping = F87_FSUBRP;
				break;
			case F87_FUCOM:
				popping = F87_FUCOMP;
				break;
			case F87_FCOM:
				popping = F87_FCOMP;
				break;
			case F87_FCOMP:
				popping = F87_FCOMPP;
				break;
			case F87_FICOM:
				popping = F87_FICOMP;
				break;
			}
			if (popping != F87_INVALID)
				for (; floatTable[i] != popping; i++)
					;
		}
#endif
		fpuStart = 0xD8 | i >> 3 & 7;
		fpuModrm = (i & 7) << 3;
		if (i >= FLOAT_REGISTER)
			fpuModrm |= MOD;
#ifndef BC30
		form = HALF(floatForms, i);
		name = floatTable[i];
#endif
		if (name >= F87_END && name != F87_INVALID) {
			unsigned char code;
#ifdef BC30
			unsigned char *names;
#endif

			switch (name) {
			case F87_D9E0:
				names = namesD9E0;
				break;
			case F87_D9E8:
				names = namesD9E8;
				break;
			case F87_D9F0:
				names = namesD9F0;
				break;
			case F87_D9F8:
				names = namesD9F8;
				break;
			case F87_DBE0:
				names = namesDBE0;
				break;
			}
			for (code = 0; code < 8; code++)
				if (*names++ == n) {
					name = n;
					form = FF_ALONE;
					fpuModrm |= code;
					break;
				}
		}
		if (name == n)
			switch (form) {
			case FF_ALONE:
				if (operand1.kind == OK_NONE && operand2.kind == OK_NONE)
					return emitFloat(name == F87_FCOMPP ? 1 : 0);
				break;
			case FF_REGISTER:
				if (operand1.kind == OK_ST && operand2.kind == OK_NONE)
					return emitFloat(operand1.number);
				break;
			case FF_ST_REGISTER:
				if (operand1.kind == OK_ST && operand2.kind == OK_ST && operand1.number == 0)
					return emitFloat(operand2.number);
				break;
			case FF_REGISTER_ST:
				if (operand1.kind == OK_NONE)
					return emitFloat(1);
				if (operand1.kind == OK_ST && operand2.kind == OK_ST && operand2.number == 0)
					return emitFloat(operand1.number);
				break;
			case FF_AX:
				if (operand1.kind == OK_REG16 && operand1.number == 0 && operand2.kind == OK_NONE) {
					emitByte(0xDF);		/* fstsw ax */
					emitByte(0xE0);
					return 2;
				}
				form = operand1.size == 0 ? FF_NO_SIZE : FF_WORD;
				/* fall through */
			case FF_WORD:
			case FF_DWORD:
			case FF_QWORD:
			case FF_TBYTE:
			case FF_NO_SIZE:
				if ((operand1.size == AK_WORD && form == FF_WORD || operand1.size == AK_DWORD && form == FF_DWORD
				     || operand1.size == AK_QWORD && form == FF_QWORD || operand1.size == AK_TBYTE && form == FF_TBYTE
				     || operand1.size == 0 && form == FF_NO_SIZE)
				    && operand1.kind == OK_MEMORY && operand2.kind == OK_NONE) {
					emitByte(fpuStart);
					emitModrmBytes(&operand1, i & 7);
					return BYTES_SO_FAR;
				}
				break;
			}
	}
	if (i == 128)
		setError(ERROR_OPERANDS);
	return RESULT;
}

/* operand1 and operand2 change places */
static void near swapOperands(void)
{
	operand old;

	old = operand1;
	operand1 = operand2;
	operand2 = old;
}

/* instruction N of names186[]. Like the other encoders it gives how many bytes the instruction has, or 0 after an error */
int far pascal encode186(int n)
{
	simpleForm *f = &forms186[n];

	if (f->first == operand1.kind && f->second == operand2.kind) {
		emitByte(f->opcode);
		switch (n) {
		case OP186_BOUND - FIRST_186:
			emitModrmBytes(&operand2, operand1.number);
			break;
		case OP186_ENTER - FIRST_186:
			emitWord(operand1.number);
			emitByte(operand2.number);
			break;
		}
	} else
		setError(ERROR_OPERANDS);
	return RESULT;
}

/* lookUp() the other way: the key of the first pair with this value, or -1 */
int far pascal findKeyByValue(unsigned char *pairs, unsigned char value)
{
	register int n;	/* match: register */

	pairIndex = 0;
	n = *pairs++;
	while (n--) {
		if (pairs[1] == value)
			return *pairs;
		pairs += 2;
		pairIndex++;
	}
	return -1;
}

/* 1 when O can be used where an instruction takes KIND, OK_ */
int far pascal servesAs(operand *o, unsigned char kind)
{
	if (o->kind == kind)
		return 1;
	if (o->kind == OK_MEMORY && (o->size != AK_BYTE && kind == OK_RM16
				     || o->size != AK_WORD && o->size != AK_DWORD && kind == OK_RM8))
		return 1;
	if (o->kind == OK_REG8 && (kind == OK_RM8 || kind == OK_AL && o->number == 0 || kind == OK_CL && o->number == 1))
		return 1;
	if (o->kind == OK_REG16 && (kind == OK_RM16 || kind == OK_WIDE || kind == OK_AX && o->number == 0
				    || kind == OK_DX && o->number == 2))
		return 1;
	if (kind == OK_DIRECT && o->kind == OK_MEMORY && o->modrm == RM_NUMBER16 && !longAddress)
		return 1;
	if (o->kind == OK_CONSTANT && kind == OK_WIDE)
		return 1;
	return 0;
}

/* a distance of 8 bits to operand1. When it is too far away, or a size was given, gives the distance, else 0 */
#ifdef CORRECTED
int far emitShort(void)			/* encode386() calls it from the other overlay */
#else
static int near emitShort(void)
#endif
{
	register int distance;	/* match: register */

	distance = operand1.number - startOffset - BYTES_SO_FAR - 1;
	if (operand1.size)
		return distance;
	if (distance > 0x7F || distance < -0x80)
		return distance;
	emitByte(distance);
	return 0;
}

/* ---- the second overlay */
#ifndef TDW
#pragma codeseg ASSEMBL2_TEXT
#endif

/* emitByte() again: that one is near, and cannot be called from here */
static void near pascal emitNewByte(unsigned char b)
{
	*endAt++ = b;
}

/* instruction N of names486[] */
int far pascal encode486(int n)
{
	unsigned char code = opcodes486[n];
	char wrong = 0;

	emitPrefixes();
	emitNewByte(0x0F);
	switch (n) {
	case OP486_BSWAP - FIRST_486:
		if (operand1.kind == OK_REG16 && operand2.kind == OK_NONE)
			emitNewByte(0xC8 | operand1.number);
		else
			wrong++;
		break;
	case OP486_XADD - FIRST_486:
	case OP486_CMPXCHG - FIRST_486:
		if (servesAs(&operand1, OK_RM8) && servesAs(&operand2, OK_REG8))
			emitNewByte(code);
		else if (servesAs(&operand1, OK_RM16) && servesAs(&operand2, OK_REG16))
			emitNewByte(code | 1);
		else
			wrong++;
		emitModrmBytes(&operand1, operand2.number);
		break;
	case OP486_INVD - FIRST_486:
	case OP486_WBINVD - FIRST_486:
		if (operand1.kind != OK_NONE)
			wrong++;
		emitNewByte(code);
		break;
	case OP486_INVLPG - FIRST_486:
		if (operand1.kind == OK_MEMORY && operand2.kind == OK_NONE) {
			emitNewByte(1);
			emitModrmBytes(&operand1, 7);
		} else
			wrong++;
		break;
	}
	if (wrong)
		setError(ERROR_OPERANDS);
	return RESULT;
}

/* instruction N of names386[].
   bug (run): JECXZ calls emitShort(), which is a near function of the other overlay. The call goes to the same offset in this one,
   behind its end, and Turbo Debugger ends with "Invalid Opcode". With CORRECTED defined emitShort() is a far function.
   A second bug (run) is hidden by it: the prefix is counted in startOffset and in BYTES_SO_FAR, so the jump goes one byte too low */
int far pascal encode386(int n)
{
	int old;
	unsigned char opcode;
	char wrong = 0;

	n += FIRST_386;
	if ((old = findKeyByValue(longForms, n)) != -1) {	/* one of the 8086, with a prefix */
		unsigned char *p;

		for (p = opcodeTable; *p != old; p++)
			;
		opcode = p - opcodeTable;
		if (old == INS_JCXZ)
			longAddress++;
		else
			dwordOperands++;
	}
	emitPrefixes();
	if (old != -1) {
		unsigned char code;

		code = OK_NONE;
		emitNewByte(opcode);
		if (old == INS_JCXZ) {
#ifndef CORRECTED
			startOffset++;
#endif
			emitShort();
			code = OK_CONSTANT;
		}
		if (operand1.kind != code)
			wrong++;
	} else if ((old = findKeyByValue(secondOpcodes, n)) != -1) {
		unsigned char code;
		unsigned char form;

		emitNewByte(0x0F);
		emitNewByte(old);
		form = forms386[pairIndex];
		if (form == F3_EXTEND_BYTE && operand2.size != AK_BYTE)
			form = F3_EXTEND_WORD;
		if (!servesAs(&operand1, operands386[form].first) || !servesAs(&operand2, operands386[form].second))
			wrong++;
		switch (form) {
		case F3_REGISTER_RM:
			emitModrmBytes(&operand2, operand1.number);
			break;
		case F3_BIT:
			endAt--;
			code = bitCodes[n - OP386_BT];
			if (operand2.kind == OK_CONSTANT) {
				emitNewByte(0xBA);
				emitModrmBytes(&operand1, code);
				emitNewByte(operand2.number);
			} else {
				emitNewByte(0x83 | code << 3);
				emitModrmBytes(&operand1, operand2.number);
			}
			break;
		case F3_FAR_POINTER:
			emitModrmBytes(&operand2, operand1.number);
			break;
		case F3_EXTEND_BYTE:
		case F3_EXTEND_WORD:
			if (operand2.size == AK_WORD)
				endAt[-1] |= 1;
			emitModrmBytes(&operand2, operand1.number);
			break;
		case F3_SET:
			emitModrmBytes(&operand1, 0);
			break;
		case F3_DOUBLE_SHIFT:
			switch (operand3.kind) {
			case OK_CONSTANT:
				emitModrmBytes(&operand1, operand2.number);
				emitNewByte(operand3.number);
				break;
			case OK_REG8:
				endAt[-1] |= 1;
				emitModrmBytes(&operand1, operand2.number);
				if (operand3.number != 1)	/* cl */
					wrong++;
				break;
			default:
				wrong++;
			}
			break;
		}
	} else
		wrong++;
	if (wrong)
		setError(ERROR_OPERANDS);
	return RESULT;
}

/* 1 when an operand of KIND can be used where an instruction takes WANTED */
static int near pascal kindServes(char kind, char wanted)
{
	return kind == wanted || wanted == OK_RM16_286 && (kind == OK_REG16 || kind == OK_MEMORY || kind == OK_RM16);
}

/* instruction N of names286[] */
int far pascal encode286(int n)
{
	simpleForm *f = &forms286[n];
	unsigned char code = f->opcode;

	emitPrefixes();
	if (kindServes(operand1.kind, f->first) && kindServes(operand2.kind, f->second))
		switch (code) {
		case ARPL:
			emitNewByte(code);
			emitModrmBytes(&operand1, operand2.number);
			break;
		case CLTS:
			emitNewByte(0x0F);
			emitNewByte(CLTS);
			break;
		case LAR:
		case LSL:
			emitNewByte(0x0F);
			emitNewByte(code);
			emitModrmBytes(&operand2, operand1.number);
			break;
		default:
			emitNewByte(0x0F);
			emitNewByte(code & 3);
			emitModrmBytes(&operand1, code >> 3);
			break;
		}
	else
		setError(ERROR_OPERANDS);
	return RESULT;
}

/* ---- the first overlay again */
#ifndef TDW
#pragma codeseg
#endif

/* a far address */
static void near emitFar(void)
{
	emitWord(operand1.number);
	emitWord(operand1.number >> 16);
}

/* 1 when O is memory at a number, without registers */
static int near pascal isDirect(operand *o)
{
	return o->kind == OK_MEMORY && o->modrm == RM_NUMBER16 && !longAddress;
}

/* 1 when O is AL, AX or EAX */
static int near pascal isAccumulator(operand *o)
{
	return (o->kind == OK_REG8 || o->kind == OK_REG16) && o->number == 0;
}

#define FROM_GROUPS	0x100
/* the opcode; from FROM_GROUPS on it is a place in groupNames[] and the opcode is chosen here. But encode8086() does that itself,
   and so this only gets such a number after an error */
static void near pascal emitOpcode(int opcode)
{
	unsigned char b;
	char isWord;

	if (opcode < FROM_GROUPS)
		emitByte(opcode);
	else {
		isWord = operand1.kind == OK_REG16 || operand1.kind == OK_MEMORY && operand1.size == AK_WORD;
		switch ((opcode - FROM_GROUPS) >> 3) {
		case GROUP_IMMEDIATE:
			if (isWord)
				b = 0x81;
			else if (operand2.number >= 0 && operand2.number <= 0xFF)
				b = 0x80;
			else if (operand2.number >= -0x80 && operand2.number <= 0x7F)
				b = 0x83;
			else
				setError(ERROR_CONSTANT);
			break;
		case GROUP_SHIFT:
			b = operand2.kind == OK_CONSTANT ? 0xD0 : 0xD2;
			if (isWord)
				b |= 1;
			break;
		case GROUP_F6:
			b = 0xF6;
			if (isWord)
				b |= 1;
			break;
		case GROUP_FE:
			b = 0xFE;
			/* call and jmp, near and far, have only the second opcode */
			if (isWord || opcode >= FROM_GROUPS + (GROUP_FE << 3) + 2 && opcode <= FROM_GROUPS + (GROUP_FE << 3) + 5)
				b |= 1;
			break;
		}
		emitByte(b);
	}
}

/* instruction N of instructionNames[]. The first opcode that fits the operands is taken: from opcodeTable[], or else from
   the groups.
   bug (seen by running): a constant below -80h is pushed as one byte, too: push -200d becomes push 38h.
   bug (seen by running): imul takes the form with one byte for every constant below 100h, but the processor extends that with its
   sign. So imul ax,bx,200d multiplies by -56 */
int far pascal encode8086(int n)
{
	operand *address = &operand1;
	int form;
	operand *other;
	int opcode;

	if (operand2.kind == OK_MEMORY) {
		address = &operand2;
		other = &operand1;
	} else
		other = &operand2;
	if (n == INS_DB)
		emitByte(operand1.number);
	else if (n == INS_DW)
		emitWord(operand1.number);
	else {
		form = -1;
		for (opcode = 0; opcode < 256; opcode++) {
			if (opcodeTable[opcode] == n) {
				if (opcode >= 0x91 && opcode <= 0x97 && operand1.kind == OK_REG16 && operand1.number == 0
				    && operand2.kind == OK_REG16
				    || (opcode == 0x86 && operand1.kind == OK_REG8 || opcode == 0x87 && operand1.kind == OK_REG16)
				    && operand2.kind == OK_MEMORY) {
					swapOperands();			/* XCHG */
					form = operandForms[opcode];
					break;
				}
				if (!servesAs(&operand1, HALF(firstOperands, opcode)) || !servesAs(&operand2, HALF(secondOperands, opcode)))
					continue;
				if (opcode == 0xC6 && operand2.kind == OK_CONSTANT && operand2.number > 0xFF)
					continue;
				/* with two registers the opcode for reg, rm is taken, not the one for rm, reg */
				if (opcode < 0x40 && !(opcode & 6) && (operand1.kind == OK_REG16 || operand1.kind == OK_REG8))
					continue;
				if ((opcode & 0xFE) == 0x88 && (operand1.kind == OK_REG16 || operand1.kind == OK_REG8))
					continue;
				if (opcode == 0x8E && operand1.number == 1)	/* mov cs */
					continue;
				/* there are shorter ones with the accumulator */
				if (opcode >= 0x88 && opcode <= 0x8B && (isDirect(&operand1) && isAccumulator(&operand2)
									 || isDirect(&operand2) && isAccumulator(&operand1)))
					continue;
				if ((opcode == 0x86 || opcode == 0x87) && (isAccumulator(&operand1) && operand2.kind == OK_REG16
									   || isAccumulator(&operand2) && operand1.kind == OK_REG16))
					continue;
				form = operandForms[opcode];
				break;
			}
		}
		if (form == -1 && operand1.kind != OK_NONE) {
			for (opcode = 0; opcode < 32; opcode++) {
				if (groupNames[opcode] == n) {
					form = GROUP(opcode & 7);
					switch (opcode >> 3) {
					case GROUP_IMMEDIATE:	/* add, or, adc, sbb, and, sub, xor, cmp */
						if ((operand1.kind == OK_MEMORY || operand1.kind == OK_REG16 || operand1.kind == OK_REG8)
						    && operand2.kind == OK_CONSTANT) {
							if (operand1.size == 0 && operand2.number > 0xFF)
								operand1.size = AK_WORD;
							if (operand1.size == 0)
								setError(ERROR_SIZE);
							if (operand1.size == AK_BYTE && (operand2.number > 0xFF || operand2.number < -0x7F))
								setError(ERROR_CONSTANT);
							opcode = operand1.size == AK_BYTE ? 0x80
								: operand2.number >= -0x80 && operand2.number <= 0x7F ? 0x83 : 0x81;
							form |= opcode == 0x81 ? F_GROUP_WORD : F_GROUP_BYTE;
							goto found;
						}
						break;
					case GROUP_SHIFT:	/* rol ... sar */
						/* bug (read, not run): dword ptr gets the opcode for a byte, and every byte register
						   counts as cl */
						if (operand2.number < 0x100 && (operand2.kind == OK_REG8 || operand2.kind == OK_CONSTANT)
						    && (operand1.kind == OK_MEMORY || operand1.kind == OK_REG8 || operand1.kind == OK_REG16)) {
							if (operand1.size == 0)
								setError(ERROR_SIZE);
							if (operand2.kind == OK_CONSTANT && operand2.number != 1) {
								form |= F_GROUP_BYTE;
								opcode = 0xC0;
							} else {
								form |= F_GROUP;
								opcode = 0xD0;
							}
							if (operand1.size == AK_WORD)
								opcode |= 1;
							if (operand2.kind == OK_REG8)
								opcode |= 2;
							goto found;
						}
						break;
					case GROUP_F6:	/* test, not, neg, mul, imul, div, idiv */
						if (operand1.size == 0 && operand2.size == 0)
							setError(ERROR_SIZE);
						opcode = operand1.size == AK_WORD ? 0xF7 : 0xF6;
						if (form == GROUP(5) && operand1.kind == OK_REG16
						    && (operand3.kind == OK_CONSTANT && (operand2.kind == OK_REG16 || operand2.kind == OK_MEMORY)
							&& operand2.size != AK_BYTE
							|| operand3.kind == OK_NONE && (operand2.kind == OK_CONSTANT
											|| operand2.kind == OK_REG16 || operand2.kind == OK_MEMORY))) {
							form = operand2.kind == OK_CONSTANT || operand3.kind == OK_CONSTANT ? F_IMUL_BY : F_IMUL;
							goto found;
						}
						if (operand1.kind == OK_MEMORY || operand1.kind == OK_REG8 || operand1.kind == OK_REG16) {
							if (form && operand2.kind == OK_NONE) {
								form |= F_GROUP;
								goto found;
							}
							if (operand2.kind == OK_CONSTANT) {
								form |= operand1.size == AK_BYTE ? F_GROUP_BYTE : F_GROUP_WORD;
								goto found;
							}
						}
						break;
					case GROUP_FE:	/* inc, dec, call, jmp, push */
						if (operand2.kind == OK_NONE)
							switch (opcode & 7) {
							case 2:		/* call and jmp, near */
							case 4:
								if (operand1.kind == OK_MEMORY && (operand1.size == 0 || operand1.size == AK_WORD)
								    || operand1.kind == OK_REG16) {
									form |= F_GROUP;
									opcode = 0xFF;
									goto found;
								}
								break;
							case 3:		/* the same, far */
							case 5:
								if (operand1.kind == OK_MEMORY && operand1.size == AK_DWORD) {
									form |= F_GROUP;
									opcode = 0xFF;
									goto found;
								}
								break;
							case 0:		/* inc, dec */
							case 1:
								if (operand1.size == 0 && operand1.kind != OK_SEGMENT)
									setError(ERROR_SIZE);
								if (operand1.kind == OK_MEMORY || operand1.kind == OK_REG8 || operand1.kind == OK_REG16)
									goto wordOrByte;
								break;
							case 6:		/* push */
								if (operand1.size != AK_BYTE) {
	wordOrByte:
									form |= F_GROUP;
									opcode = (opcode & 7) == 6 || operand1.size == AK_WORD ? 0xFF : 0xFE;
									if (operand1.size == AK_DWORD)
										dwordOperands++;
									goto found;
								}
								break;
							}
#if !defined(BC30) || defined(TD286)
						break;
#endif
					}
				}
			}
			form = -1;
		}
found:
		if ((opcode == 0x8F || opcode == 0xC7) && operand1.size == AK_DWORD)
			dwordOperands++;
		emitPrefixes();
		if (opcode == 0x68 && operand1.number < 0x80) {
			opcode = 0x6A;
			form = F_BYTE;
		}
		if (form != F_REGISTER && form != F_SEGMENT && form != F_REG_BYTE && form != F_REG_WORD && form != F_IMUL
		    && form != F_IMUL_BY && form != F_ESCAPE)
			emitOpcode(opcode);
		switch (opcodeTable[opcode]) {
		case INS_INT:
			if (operand1.number > 0xFF)
				setError(ERROR_CONSTANT);
			if (operand1.number == 3 && (form & FORM) == F_BYTE) {
				assembledBytes[0] = 0xCC;
				form = F_ALONE;
			}
			break;
		case INS_XCHG:
			opcode &= ~1;
			break;
		case INS_AAD:
		case INS_AAM:
			emitByte(10);
			break;
		}
		switch (form & FORM) {
		case F_IMUL:
			emitByte(0x0F);
			emitByte(0xAF);
			emitModrmBytes(&operand2, operand1.number);
			break;
		case F_IMUL_BY: {
			int factor;
			operand *o;

			if (operand2.kind == OK_CONSTANT) {
				factor = operand2.number;
				o = &operand1;
			} else {
				factor = operand3.number;
				o = &operand2;
			}
			if (factor < 0x100) {
				emitByte(0x6B);
				emitModrmBytes(o, operand1.number);
				emitByte(factor);
			} else {
				emitByte(0x69);
				emitModrmBytes(o, operand1.number);
				emitWord(factor);
			}
			break;
		}
		case F_MODRM:
			if (operand2.kind == OK_MEMORY || operand1.kind == OK_SEGMENT || opcode < 0x40 && opcode & 2
			    || (opcode & 0xFE) == 0x8A)
				emitModrmBytes(&operand2, operand1.number);
			else
				emitModrmBytes(&operand1, operand2.number);
			break;
		case F_ADDRESS:
			emitWord(address->number);
			break;
		case F_GROUP:
			emitModrmBytes(&operand1, GROUP_OF(form));
			break;
		case F_BYTE:
			emitByte(operand1.kind == OK_CONSTANT ? operand1.number : operand2.number);
			break;
		case F_WORD:
			emitWide(operand1.kind == OK_CONSTANT ? operand1.number : operand2.number);
			break;
		case F_ALONE:
			break;
		case F_REGISTER:
			emitByte(opcode | operand1.number);
			break;
		case F_SEGMENT:
			if (operand1.number > 3) {		/* fs, gs */
				emitByte(0x0F);
				emitByte(0xA0 | opcode & 1 | (operand1.number == 4 ? 0 : 8));
			} else {
				emitByte(opcode | operand1.number << 3);
				if (assembledBytes[0] == 0x0F)	/* pop cs */
					setError(ERROR_INSTRUCTION);
			}
			break;
		case F_GROUP_BYTE:
			emitModrmBytes(&operand1, GROUP_OF(form));
			emitByte(other->number);
			break;
		case F_GROUP_WORD:
			emitModrmBytes(&operand1, GROUP_OF(form));
			emitWide(other->number);
			break;
		case F_CONDITIONAL:
			if ((opcode = emitShort()) != 0) {	/* too far: 0F 80 to 0F 8F, for the 80386 */
				emitByte((endAt[-1] & 0xF) + 0x80);
				endAt[-2] = 0x0F;
				emitWord(opcode - 2);
			}
			break;
		case F_SHORT:
			if (emitShort())
				setError(ERROR_TOO_FAR);
			break;
		case F_FAR:
			emitFar();
			break;
		case F_REG_BYTE:
			emitByte(opcode | operand1.number);
			emitByte(operand2.number);
			break;
		case F_REG_WORD:
			emitByte(opcode | operand1.number);
			emitWide(operand2.number);
			break;
		case F_ESCAPE:
			emitByte(opcode | operand1.number >> 3);
			emitModrmBytes(&operand2, operand1.number & 7);
			break;
		case F_CALL:
			if (operand1.size == AK_DWORD) {
				assembledBytes[0] = 0x9A;
				emitFar();
			} else
				emitWord(DISPLACEMENT);
			break;
		case F_JMP:
			if (!emitShort())
				assembledBytes[0] = 0xEB;
			else if (operand1.size == AK_DWORD) {
				assembledBytes[0] = 0xEA;
				emitFar();
			} else
				emitWord(DISPLACEMENT);
			break;
		default:
			setError(ERROR_OPERANDS);
		}
	}
	return RESULT;
}

/* number N of setAliases[] */
int far pascal encodeSetAlias(int n)
{
	return encode386(setNumbers[n]);
}

/* number N of synonyms[] */
int far pascal encodeJumpSynonym(int n)
{
	return encode8086(synonymNumbers[n]);
}

/* reads a comma and an operand. 0 when there is none */
static int near pascal nextOperand(operand *o)
{
	if (currentKind != TK_END) {
		if (currentKind == TK_OPERATOR && operatorOfToken == OP_COMMA) {
			readToken();
			readInstructionOperand(o);
			return 1;
		}
#ifndef BC30					/* there the caller finds that something is left over */
		setError(ERROR_SEPARATOR);
#endif
	}
	return 0;
}

/* the whole line, from the current token on. Gives the bytes the instruction has */
static int near encodeLine(void)
{
	char *start;
	int n;

	operand1.kind = OK_NONE;
	operand2.kind = OK_NONE;
	operand3.kind = OK_NONE;
	operand1.prefix = NO_PREFIX;
	operand2.prefix = NO_PREFIX;
	operand3.prefix = NO_PREFIX;
again:
	if (currentKind == TK_NAME) {
		char name[NAME_SIZE + 1];

#if defined(BC30) && !defined(TD286)
		instructionNumber = findTextIgnoringCase(instructionNames, nameOfToken);
		if (instructionNumber < 0) {
			instructionNumber = findTextIgnoringCase(synonyms, nameOfToken);
			if (instructionNumber >= 0)
				instructionNumber = synonymNumbers[instructionNumber];
		}
#else
		if ((instructionNumber = findTextIgnoringCase(instructionNames, nameOfToken)) < 0
		    && (instructionNumber = findTextIgnoringCase(synonyms, nameOfToken)) >= 0)
			instructionNumber = synonymNumbers[instructionNumber];
#endif
		if (instructionNumber == INS_REPNZ || instructionNumber == INS_REP || instructionNumber == INS_LOCK) {
			int length;

			length = encode8086(instructionNumber);
			readToken();
#if defined(BC30) && !defined(TD286)
			if (currentKind == TK_END)
				return length;
			goto again;
#else
			if (currentKind != TK_END)
				goto again;
			return length;
#endif
		}
		strcpy(name, nameOfToken);
		start = exprText;
		readToken();
		if (currentKind != TK_END) {
			char isSegment;

			isSegment = 0;
			if (currentKind == TK_REGISTER && operatorOfToken >= FIRST_SEGMENT_REGISTER
			    && operatorOfToken <= LAST_SEGMENT_REGISTER) {
				char segment;

				segment = operatorOfToken - FIRST_SEGMENT_REGISTER;	/* movsb es: */
				readToken();
				if (currentKind == TK_OPERATOR && operatorOfToken == OP_COLON) {
					readToken();
					if (currentKind == TK_END) {
						operand1.prefix = segment;
						isSegment++;
					}
				}
			}
			if (!isSegment) {
				exprText = start;
				readToken();
				readInstructionOperand(&operand1);
			}
		}
		if (nextOperand(&operand2))
			nextOperand(&operand3);
		if (currentKind != TK_END)
			setError(ERROR_EXTRA_INPUT);
		if ((n = encodeName(instructionNames, name, encode8086)) >= 0)
			return n;
		if ((n = encodeName(synonyms, name, encodeJumpSynonym)) >= 0)
			return n;
		if ((n = encodeName(names186, name, encode186)) >= 0)
			return n;
		if ((n = encodeName(names286, name, encode286)) >= 0)
			return n;
		if ((n = encodeName(names386, name, encode386)) >= 0)
			return n;
		if ((n = encodeName(setAliases, name, encodeSetAlias)) >= 0)
			return n;
		if ((n = encodeName(names486, name, encode486)) >= 0)
			return n;
		if ((n = encodeName(&floatNames[1], name, encodeCoprocessor)) >= 0)
			return n;
	}
	setError(ERROR_MNEMONIC);
	return 0;
}

/* translates the instruction in TEXT for the address AT into assembledBytes[]. Gives the bytes it has, or 0. *ERROR gets its
   ERROR_, or NO_ERROR */
int far pascal assemble(address *at, char *text, int *error)
{
	char oldLanguage = language;
	register int n;	/* match: register */

	language = LANGUAGE_ASM;
	commaIsOperator = 1;
	lookInVisibleOnly();
	dollarAt = at;
	instructionSegment = at->segment;
	startOffset = at->offset;
	endAt = assembledBytes;
	inputError = NO_ERROR;
	dwordOperands = longAddress = 0;
	startAssemblerText(text);
	wordsAreNames++;
	readToken();
	wordsAreNames = 0;
	n = encodeLine();
	if (operand3.kind != OK_NONE)
		setError(ERROR_EXTRA_INPUT);	/* also for the instructions that have three. The caller only looks at it when
						   this gives 0 */
	*error = inputError;
	lookEverywhere();
	language = oldLanguage;
	commaIsOperator = 0;
	return n;
}
