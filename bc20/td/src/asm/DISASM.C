/* target: ovr094 */
/* tprof: seg021 seg022 seg023 */
/* tdw: seg014_0000 */
/* td286: seg042 */
/* td286 bc30: seg044 */
/* opts: -mm -O -d -Y -Z */
/* also target: ovr095 ovr096 */
/* tprof bc30: seg026 seg027 seg028 */
/* tdw bc30: seg015_0000 */
/* tprofw bc30: seg021_0000 */
/* td bc30: ovr096 ovr097 ovr098 */
/* DISASM.C: the disassembler. It turns an instruction of the program into text, or finds out where it leads to, or records
   what it is going to change, so that the step can be taken back.

   This one source fills three overlays. #pragma codeseg puts the 8087's instructions into the second and those of the
   newer processors into the third; the rest is in the first. TDW.EXE has no overlays, and there one can see how the functions stood.
   Everything works on the variables below, and disassemble() begins anew each time.
   match: the names of these variables and of the functions also decide in which order they lie in the program */
#if defined(BC30) && defined(TDW) && !defined(PROFILER)
extern char contentValue[];		/* match: before the headers, for the order of the variables */
#endif
#include "EXPRASM.H"
#include "DISASM.H"
#include "HISTORY.H"
#include "OVERLAYS.H"
#include "TOOLS.H"
#include "TEXTS.H"

#ifdef TD286
#undef register		/* match: in this file Turbo C 2.01 needs the keyword (README.md, `register') */
/* match: Turbo C 2.01 lays uninitialised variables out by a key of the name, and TD286.EXE has them in another order than
   TD.EXE. The names on the right are ours and have that order; only the order is proved. DISASM.H has contentValue's.
   first, changesOf, firstOpcode and stackBytes fit as they are */
#define lowRegister	opReg
#define escapeOpcode	escape
#define fpuModrm	fpuRm
#define operation	opName
#define second		latter
#define bigAddresses	bigAddr
#define with32Bits	dwordSize
#define reversed	isReversed
#define signByte	signExtend
#define wideData	wordOrMore
#define recordEffects	recordState
#define nextAt		readingFrom
#define operandAddress	whereOperand
#define target		jumpAddress
#define atJump		jumpDecision
#define noString	textNotWanted
#define flow		flowOfControl
#define valueIsPointer	showsPointer
#define mnemonicSeen	prefixPresent
#endif

/* what is recorded for the execution history. Turbo Profiler has none, and nothing there asks for it */
#ifdef PROFILER
#define RECORD(statement)
#define EFFECTS(table)		0
#else
#define RECORD(statement)	statement
#define EFFECTS(table)		table
#endif

/* ---- tables */
static unsigned char segmentOverride = 0xFF;	/* the prefix INS_ES to INS_GS, or the segment that is used without one */
#define NO_OVERRIDE	0xFF

/* pairs for lookUp(), behind their number: the byte behind 0F, and the instruction */
unsigned char secondOpcodes[] = {
	41,
	0xBC, OP386_BSF, 0xBD, OP386_BSR, 0xBA, OP386_BT, 0xBB, OP386_BTC,
	0xB3, OP386_BTR, 0xA3, OP386_BTS, 0xAB, OP386_BTR, 0xB2, OP386_LSS,
	0xB4, OP386_LFS, 0xB5, OP386_LGS, 0xBE, OP386_MOVSX, 0xBF, OP386_MOVSX,
	0xB6, OP386_MOVZX, 0xB7, OP386_MOVZX, 0x97, OP386_SETA, 0x92, OP386_SETB,
	0x96, OP386_SETBE, 0x94, OP386_SETE, 0x9F, OP386_SETG, 0x9C, OP386_SETL,
	0x9E, OP386_SETLE, 0x93, OP386_SETNB, 0x95, OP386_SETNE, 0x9D, OP386_SETNL,
	0x91, OP386_SETNO, 0x9B, OP386_SETNP, 0x99, OP386_SETNS, 0x90, OP386_SETO,
	0x9A, OP386_SETP, 0x98, OP386_SETS, 0xA4, OP386_SHLD, 0xA5, OP386_SHLD,
	0xAC, OP386_SHRD, 0xAD, OP386_SHRD, 0x20, INS_MOV, 0x22, INS_MOV,
	0x21, INS_MOV, 0x23, INS_MOV, 0x24, INS_MOV, 0x26, INS_MOV,
	0xAF, INS_IMUL
};
/* the same: an instruction, and what it is with prefix 66, or JCXZ with 67 */
unsigned char longForms[] = {
	15,
	INS_CBW, OP386_CWDE, INS_CWD, OP386_CDQ, INS_IRET, OP386_IRETD,
	OP186_POPA, OP386_POPAD, INS_POPF, OP386_POPFD, OP186_PUSHA, OP386_PUSHAD,
	INS_PUSHF, OP386_PUSHFD, INS_CMPSW, OP386_CMPSD, OP186_INSW, OP386_INSD,
	INS_LODSW, OP386_LODSD, INS_MOVSW, OP386_MOVSD, OP186_OUTSW, OP386_OUTSD,
	INS_SCASW, OP386_SCASD, INS_STOSW, OP386_STOSD, INS_JCXZ, OP386_JECXZ
};
#define LOW_WORD(r)	(char *)&regsOfDebuggee.r
#define LOW_BYTE(r)	(char *)&regsOfDebuggee.r
#define HIGH_BYTE(r)	(char *)&regsOfDebuggee.r + 1
char *wordRegisters[8] = {
	LOW_WORD(eax), LOW_WORD(ecx), LOW_WORD(edx), LOW_WORD(ebx),
	LOW_WORD(esp), LOW_WORD(ebp), LOW_WORD(esi), LOW_WORD(edi)
};
char *byteRegisters[8] = {
	LOW_BYTE(eax), LOW_BYTE(ecx), LOW_BYTE(edx), LOW_BYTE(ebx),
	HIGH_BYTE(eax), HIGH_BYTE(ecx), HIGH_BYTE(edx), HIGH_BYTE(ebx)
};
#define WORD_REGISTER(n)	(*(unsigned *)wordRegisters[n])
#define BYTE_REGISTER(n)	(*(unsigned char *)byteRegisters[n])

char *names186[] = {
	"bound", "enter", "insb", "insw", "leave", "outsb", "outsw", "popa",
	"pusha", "push", 0
};
char *names286[] = {
	"arpl", "clts", "lar", "lgdt", "lidt", "lldt", "lmsw", "lsl",
	"ltr", "sgdt", "sidt", "sldt", "smsw", "str", "verr", "verw",
	"loadall", 0
};
char *names386[] = {
	"bsf", "bsr", "bt", "btc", "btr", "bts", "cdq", "cwde",
	"iretd", "lfs", "lgs", "lss", "movsx", "movzx", "popad", "popfd",
	"pushad", "pushfd", "seta", "setb", "setbe", "sete", "setg", "setl",
	"setle", "setnb", "setne", "setnl", "setno", "setnp", "setns", "seto",
	"setp", "sets", "shld", "shrd", "cmpsd", "stosd", "lodsd", "movsd",
	"scasd", "insd", "outsd", "jecxz", 0
};
char *names486[] = {				/* without the 0: the first entry of floatNames[] serves */
	"bswap", "xadd", "cmpxchg", "invd", "wbinvd", "invlpg"
};
char *floatNames[] = {
	0,
	"fabs", "fadd", "faddp", "fbld", "fbstp", "fchs", "fclex", "fcom",
	"fcomp", "fcompp", "fdecstp", "fdisi", "fdiv", "fdivp", "fdivr", "fdivrp",
	"feni", "ffree", "fiadd", "ficom", "ficomp", "fidiv", "fidivr", "fild",
	"fimul", "fincstp", "finit", "fist", "fistp", "fisub", "fisubr", "fld",
	"fldcw", "fldenv", "fldlg2", "fldln2", "fldl2e", "fldl2t", "fldpi", "fldz",
	"fld1", "fmul", "fmulp", "fnop", "fpatan", "fprem", "fptan", "frndint",
	"frstor", "fsave", "fscale", "fsqrt", "fst", "fstcw", "fstenv", "fstp",
	"fstsw", "fsub", "fsubp", "fsubr", "fsubrp", "ftst", "fwait", "fxam",
	"fxch", "fxtract", "fyl2x", "fyl2xp1", "f2xm1", "fsetpm", "fcos", "fsin",
	"fprem1", "fsincos", "fucom", "fucomp", "fucompp", 0
};

static char farPrefix[] = "far ";
static char esText[] = "es:";
static char ssText[] = "ss:";
static char csText[] = "cs:";
static char dsText[] = "ds:";
static char fsText[] = "fs:";
static char gsText[] = "gs:";

/* ---- the instruction that is being taken apart */
char contentValue[40];
static char bigAddresses;		/* prefix 67: addresses of 32 bits */
static char with32Bits;			/* prefix 66: operands of 32 bits */
#ifdef BC30
static char is386Segment;		/* 32 bits are the rule and the prefixes mean 16 (inferred) */
#endif
#if (!defined(PROFILER) || defined(BC30)) && !defined(TD286)
static char bad;			/* bytes that could not be read. Nothing asks for it */
#endif
static char valueIsPointer;		/* a far pointer is in memory: contentValue shows two words */
static char signByte;			/* a constant has one byte, to be extended with its sign */
static address nextAt;			/* the next byte to read */
static char wideData;			/* the operand is not a byte */
static char reversed;			/* second comes before first */
static char lowRegister;		/* the register in the last three bits of the opcode */
static unsigned char firstOpcode;
static address operandAddress;
static unsigned char escapeOpcode;	/* of an instruction for the 8087, and its second byte */
static unsigned char fpuModrm;
static int flow;			/* FLOW_ */
static char noString;			/* no text is wanted */
static char atJump;			/* JUMP_: only for the instruction at the program counter */
#define JUMP_NOT_HERE	0
#define JUMP_HERE	1
#define JUMP_TAKEN	2		/* it is a jump, and it will be taken: an arrow shows where to */
static address target;			/* where a jump leads to, or the operand in memory */
static char operation[20];		/* the text: the name, */
static char first[60];			/* and the operands */
static char second[60];
static char mnemonicSeen;		/* there is a prefix in operation already: the name goes behind it */
#ifndef PROFILER
static int stackBytes;			/* memory that it writes; less than 0 when it takes this off the stack */
static char recordEffects;		/* RECORD_ */
static stepChanges changesOf;		/* what it changes */
#endif
#define RECORD_NOT	0
#define RECORD_CHANGES	1		/* find out what the instruction changes */
#define RECORD_UNKNOWN	2		/* it is one that nobody knows the changes of */

segmentPrefix segmentPrefixes[6] = {
	esText, &regsOfDebuggee.es,
	ssText, &regsOfDebuggee.ss,
	csText, &nextAt.segment,
	dsText, &regsOfDebuggee.ds,
	fsText, &regsOfDebuggee.fs,
	gsText, &regsOfDebuggee.gs
};

char *instructionNames[] = {
	"aaa", "aad", "aam", "aas", "adc", "add", andText, "call",
	"cbw", "clc", "cld", "cli", "cmc", "cmp", "cmpsb", "cwd",
	"daa", "das", "dec", divText, "esc", "hlt", "idiv", "imul",
	inText, "inc", "int", "into", "iret", "jcxz", "jmp", "jo",
	"jno", "jb", "jnb", "je", "jne", "jbe", "ja", "js",
	"jns", "jp", "jnp", "jl", "jnl", "jle", "jg", "lahf",
	"lds", "lea", "les", "lock", "lodsb", "loop", "loopnz", "loopz",
	"mov", "movsb", "mul", "neg", "nop", notText, orText, "out",
	"pop", "popf", "push", "pushf", "rcl", "rcr", "repnz", "ret",
	"rol", "ror", "sahf", "sar", "sbb", "scasb", shlText, shrText,
	"stc", "std", "sti", "stosb", "sub", "test", "wait", "xchg",
	"xlat", xorText, esText, ssText, csText, dsText, "int", "movsw",
	"lodsw", "scasw", "cmpsw", "stosw", "db", "dw", "rep", "retf",
	fsText, gsText, 0
};

static char *baseNames[8] = {			/* addresses of 16 bits, by the last bits of the second byte */
	"bx+si", "bx+di", "bp+si", "bp+di", siText, diText, bpText, bxText
};

/* what the first byte of an instruction means */
unsigned char opcodeTable[256] = {
/* 00 */	INS_ADD, INS_ADD, INS_ADD, INS_ADD, INS_ADD, INS_ADD, INS_PUSH, INS_POP,
/* 08 */	INS_OR, INS_OR, INS_OR, INS_OR, INS_OR, INS_OR, INS_PUSH, INS_TWO_BYTES,
/* 10 */	INS_ADC, INS_ADC, INS_ADC, INS_ADC, INS_ADC, INS_ADC, INS_PUSH, INS_POP,
/* 18 */	INS_SBB, INS_SBB, INS_SBB, INS_SBB, INS_SBB, INS_SBB, INS_PUSH, INS_POP,
/* 20 */	INS_AND, INS_AND, INS_AND, INS_AND, INS_AND, INS_AND, INS_ES, INS_DAA,
/* 28 */	INS_SUB, INS_SUB, INS_SUB, INS_SUB, INS_SUB, INS_SUB, INS_CS, INS_DAS,
/* 30 */	INS_XOR, INS_XOR, INS_XOR, INS_XOR, INS_XOR, INS_XOR, INS_SS, INS_AAA,
/* 38 */	INS_CMP, INS_CMP, INS_CMP, INS_CMP, INS_CMP, INS_CMP, INS_DS, INS_AAS,
/* 40 */	INS_INC, INS_INC, INS_INC, INS_INC, INS_INC, INS_INC, INS_INC, INS_INC,
/* 48 */	INS_DEC, INS_DEC, INS_DEC, INS_DEC, INS_DEC, INS_DEC, INS_DEC, INS_DEC,
/* 50 */	INS_PUSH, INS_PUSH, INS_PUSH, INS_PUSH, INS_PUSH, INS_PUSH, INS_PUSH, INS_PUSH,
/* 58 */	INS_POP, INS_POP, INS_POP, INS_POP, INS_POP, INS_POP, INS_POP, INS_POP,
/* 60 */	OP186_PUSHA, OP186_POPA, OP186_BOUND, OP286_ARPL, INS_FS, INS_GS, INS_OPERAND_SIZE, INS_ADDRESS_SIZE,
/* 68 */	INS_PUSH, INS_IMUL, INS_PUSH, INS_IMUL, OP186_INSB, OP186_INSW, OP186_OUTSB, OP186_OUTSW,
/* 70 */	INS_JO, INS_JNO, INS_JB, INS_JNB, INS_JE, INS_JNE, INS_JBE, INS_JA,
/* 78 */	INS_JS, INS_JNS, INS_JP, INS_JNP, INS_JL, INS_JNL, INS_JLE, INS_JG,
/* 80 */	INS_IMMEDIATE, INS_IMMEDIATE, INS_IMMEDIATE, INS_IMMEDIATE, INS_TEST, INS_TEST, INS_XCHG, INS_XCHG,
/* 88 */	INS_MOV, INS_MOV, INS_MOV, INS_MOV, INS_MOV, INS_LEA, INS_MOV, INS_POP,
/* 90 */	INS_NOP, INS_XCHG, INS_XCHG, INS_XCHG, INS_XCHG, INS_XCHG, INS_XCHG, INS_XCHG,
/* 98 */	INS_CBW, INS_CWD, INS_CALL, INS_WAIT, INS_PUSHF, INS_POPF, INS_SAHF, INS_LAHF,
/* A0 */	INS_MOV, INS_MOV, INS_MOV, INS_MOV, INS_MOVSB, INS_MOVSW, INS_CMPSB, INS_CMPSW,
/* A8 */	INS_TEST, INS_TEST, INS_STOSB, INS_STOSW, INS_LODSB, INS_LODSW, INS_SCASB, INS_SCASW,
/* B0 */	INS_MOV, INS_MOV, INS_MOV, INS_MOV, INS_MOV, INS_MOV, INS_MOV, INS_MOV,
/* B8 */	INS_MOV, INS_MOV, INS_MOV, INS_MOV, INS_MOV, INS_MOV, INS_MOV, INS_MOV,
/* C0 */	INS_SHIFT_BY, INS_SHIFT_BY, INS_RET, INS_RET, INS_LES, INS_LDS, INS_MOV, INS_MOV,
/* C8 */	OP186_ENTER, OP186_LEAVE, INS_RETF, INS_RETF, INS_INT3, INS_INT, INS_INTO, INS_IRET,
/* D0 */	INS_SHIFT, INS_SHIFT, INS_SHIFT, INS_SHIFT, INS_AAM, INS_AAD, INS_DB, INS_XLAT,
/* D8 */	INS_ESC, INS_ESC, INS_ESC, INS_ESC, INS_ESC, INS_ESC, INS_ESC, INS_ESC,
/* E0 */	INS_LOOPNZ, INS_LOOPZ, INS_LOOP, INS_JCXZ, INS_IN, INS_IN, INS_OUT, INS_OUT,
/* E8 */	INS_CALL, INS_JMP, INS_JMP, INS_JMP, INS_IN, INS_IN, INS_OUT, INS_OUT,
/* F0 */	INS_LOCK, INS_DB, INS_REPNZ, INS_REP, INS_HLT, INS_CMC, INS_GROUP_F6, INS_GROUP_F6,
/* F8 */	INS_CLC, INS_STC, INS_CLI, INS_STI, INS_CLD, INS_STD, INS_GROUP_FE, INS_GROUP_FE
};

/* the instructions that share an opcode: by GROUP_ and the middle bits of the second byte */
unsigned char groupNames[32] = {
/* 80 to 83 */	INS_ADD, INS_OR, INS_ADC, INS_SBB, INS_AND, INS_SUB, INS_XOR, INS_CMP,
/* C0, D0   */	INS_ROL, INS_ROR, INS_RCL, INS_RCR, INS_SHL, INS_SHR, INS_DW, INS_SAR,
/* F6, F7   */	INS_TEST, INS_DW, INS_NOT, INS_NEG, INS_MUL, INS_IMUL, INS_DIV, INS_IDIV,
/* FE, FF   */	INS_INC, INS_DEC, INS_CALL, INS_CALL, INS_JMP, INS_JMP, INS_PUSH, INS_DW
};

/* the instructions of the 8087, by FLOAT_INDEX() */
unsigned char floatTable[128] = {
/* D8 memory   */	F87_FADD, F87_FMUL, F87_FCOM, F87_FCOMP, F87_FSUB, F87_FSUBR, F87_FDIV, F87_FDIVR,
/* D9 memory   */	F87_FLD, F87_INVALID, F87_FST, F87_FSTP, F87_FLDENV, F87_FLDCW, F87_FSTENV, F87_FSTCW,
/* DA memory   */	F87_FIADD, F87_FIMUL, F87_FICOM, F87_FICOMP, F87_FISUB, F87_FISUBR, F87_FIDIV, F87_FIDIVR,
/* DB memory   */	F87_FILD, F87_INVALID, F87_FIST, F87_FISTP, F87_INVALID, F87_FLD, F87_INVALID, F87_FSTP,
/* DC memory   */	F87_FADD, F87_FMUL, F87_FCOM, F87_FCOMP, F87_FSUB, F87_FSUBR, F87_FDIV, F87_FDIVR,
/* DD memory   */	F87_FLD, F87_INVALID, F87_FST, F87_FSTP, F87_FRSTOR, F87_INVALID, F87_FSAVE, F87_FSTSW,
/* DE memory   */	F87_FIADD, F87_FIMUL, F87_FICOM, F87_FICOMP, F87_FISUB, F87_FISUBR, F87_FIDIV, F87_FIDIVR,
/* DF memory   */	F87_FILD, F87_INVALID, F87_FIST, F87_FISTP, F87_FBLD, F87_FILD, F87_FBSTP, F87_FISTP,
/* D8 register */	F87_FADD, F87_FMUL, F87_FCOM, F87_FCOMP, F87_FSUB, F87_FSUBR, F87_FDIV, F87_FDIVR,
/* D9 register */	F87_FLD, F87_FXCH, F87_FNOP, F87_FSTP, F87_D9E0, F87_D9E8, F87_D9F0, F87_D9F8,
/* DA register */	F87_INVALID, F87_INVALID, F87_INVALID, F87_INVALID, F87_INVALID, F87_FUCOMPP, F87_INVALID, F87_INVALID,
/* DB register */	F87_INVALID, F87_INVALID, F87_INVALID, F87_INVALID, F87_DBE0, F87_INVALID, F87_INVALID, F87_INVALID,
/* DC register */	F87_FADD, F87_FMUL, F87_FCOM, F87_FCOMP, F87_FSUBR, F87_FSUB, F87_FDIVR, F87_FDIV,
/* DD register */	F87_FFREE, F87_INVALID, F87_FST, F87_FSTP, F87_FUCOM, F87_FUCOMP, F87_INVALID, F87_INVALID,
/* DE register */	F87_FADDP, F87_FMULP, F87_INVALID, F87_FCOMPP, F87_FSUBRP, F87_FSUBP, F87_FDIVRP, F87_FDIVP,
/* DF register */	F87_INVALID, F87_INVALID, F87_INVALID, F87_INVALID, F87_FSTSW, F87_INVALID, F87_INVALID, F87_INVALID
};

/* the interrupts that programs with Borland's emulator have in place of the 8087's instructions */
#define EMULATOR_FIRST	0x34		/* up to 3Bh: for opcodes D8 to DF */
#define EMULATOR_PREFIX	0x3C		/* the next byte has a segment in its first two bits, and the opcode in the last three */
#define EMULATOR_WAIT	0x3D

/* these two are called before they are defined. match: in TD286.EXE such a call is push cs and a near call, which Turbo C 2.01
   makes only for a function that it knows to be in this segment, so they are static there (inferred from the calls) */
#ifdef TD286
#define FORWARD	static
#else
#define FORWARD
#endif
FORWARD char far pascal rmText(unsigned char modrm);
FORWARD char far nextModrmOperand(void);
#ifndef BC30
void far pascal appendMemorySize(int size);
#endif
char far escapeOperands(unsigned char opcode);
int far opcode186(unsigned char opcode);
int far opcode286(unsigned char opcode);
int far opcode486(void);
int far opcode386(void);

#ifndef PROFILER
/* the instruction has the changes of kind N, CH_. With prefix 66 words become dwords */
void far pascal noteChanges(int n)
{
	changesOf.changes |= changeTable[n].changes;
	changesOf.segments |= changeTable[n].segments;
	if (recordEffects == RECORD_CHANGES && with32Bits && changesOf.changes & SR_WORDS) {
		changesOf.changes &= ~SR_SET;
		changesOf.changes |= SR_LONGS;
	}
}
#endif

/* the name of the segment register in bits 3 to 5 of CODE. When it is to be changed, that is noted */
char * far pascal segmentText(int code)
{
	int n = REG(code);

#ifndef PROFILER
	if (recordEffects == RECORD_CHANGES && changesOf.segments & SR_SEGMENT_IN_REG) {
		changesOf.segments &= ~SR_SEGMENT_IN_REG;
		changesOf.segments |= segmentBits[n];
	}
#endif
	return segmentNames[n];
}

/* adds S to the text TO, which has room for SIZE characters in all. Like the functions below it does nothing while no text is
   wanted */
void far pascal appendTo(char *to, char *s, int size)
{
	if (!noString)
		strncat(to, s, size - 1 - strlen(to));
}

/* the name of what is at an address, in scratch, or 0 */
static char * far symbolName(address *at)
{
	static char name[NAME_SIZE];

	if (nameAddress(at, name, NAME_ANY) == 0)
		return 0;
	strcpy(scratch, name);
	return scratch;
}

/* the same for the first operand */
void far pascal appendFirst(char *s)
{
	appendTo(first, s, sizeof(first));
}

/* NAME is the name of the instruction. Behind a prefix, which has a name too, it is added to that one */
void far pascal addName(char *name)
{
	if (!mnemonicSeen)
		operation[0] = 0;
	appendTo(operation, name, sizeof(operation));
	mnemonicSeen = 0;
}

/* the same for an instruction of the 8087: F87_ */
void far pascal addNameOfFloat(int n)
{
	addName((&floatNames[1])[n - 1]);	/* match: so Turbo C 2.01 counts N down itself. The first entry is 0 */
}

/* adds "word ptr", or another size, ST_, to the first operand */
void far pascal appendMemorySize(int size)
{
	appendFirst(sizeNames[size]);
	appendFirst(" ptr");
}

/* TO becomes the register of the 8087 that the second byte names */
void far pascal stackRegisterOperand(char *to)
{
	if (!noString) {
		strcpy(to, "st(0)");
		to[3] = RM(fpuModrm) + '0';
	}
}

/* an operand of 10 bytes in memory */
void far appendTbyteOperand(void)
{
	appendMemorySize(ST_TBYTE);
	rmText(fpuModrm);
}

#ifndef TDW
#pragma codeseg DISASM2_TEXT
#endif

/* a register of the 8087, after "st" if WITH_TOP, or memory */
static void near pascal floatOperand(char withTop)
{
	int format;

	if ((fpuModrm & MOD) == MOD) {
		if (withTop) {
			reversed = escapeOpcode & 4;	/* DC to DF: st(n) comes first */
			appendFirst(sizeNames[ST_STACK]);
			stackRegisterOperand(second);
		} else
			stackRegisterOperand(first);
	} else {
		format = escapeOpcode & 6;		/* DC, DD: 64 bits; DE, DF: 16 */
		appendMemorySize(format == 4 ? ST_QWORD : format == 6 ? ST_WORD : ST_DWORD);
		rmText(fpuModrm);
	}
}

#ifndef TDW
#pragma codeseg
#endif

/* the next byte of the instruction */
int far nextByte(void)
{
#ifndef BC30
	register				/* match: register */
#endif
	int b = (unsigned char)readByte(&nextAt);

	nextAt.offset++;
#if (!defined(PROFILER) || defined(BC30)) && !defined(TD286)
	if (memoryMissing)
		bad++;
#endif
#if !defined(PROFILER) || defined(BC30)
	return b;
#endif
	/* match: 2.0's Turbo Profiler has no return here and in nextWord(); the result is still in AX */
}

/* and the next word */
static int far nextWord(void)
{
#ifndef BC30
	register				/* match: register */
#endif
	int n = readWord(&nextAt);

	nextAt.offset += 2;
#if (!defined(PROFILER) || defined(BC30)) && !defined(TD286)
	if (memoryMissing)
		bad++;
#endif
#if !defined(PROFILER) || defined(BC30)
	return n;
#endif
}

/* adds B with two digits to TO */
void far pascal appendHex(char *to, unsigned char b)
{
	if (!noString)
		hexByte(to + strlen(to), b);
}

/* adds N with four digits to TO */
static void near pascal appendHexWord(char *to, unsigned n)
{
	if (!noString)
		hexWord(to + strlen(to), n);
}

#ifndef TDW
#pragma codeseg DISASM2_TEXT
#endif

/* one of the instructions without an operand. 0 when there is none with this code */
static char far noOperand(unsigned char *names, unsigned char *effects)
{
	char n;
	char which;

	if ((n = names[which = RM(fpuModrm)]) != 0)
		addNameOfFloat(n);
#ifndef PROFILER
	if (recordEffects == RECORD_CHANGES) {
		noteChanges(effects[which]);
		if (changesOf.changes & SR_IN_REG) {
			changesOf.changes &= ~(SR_IN_REG | SR_SET);
			changesOf.changes |= registerBits[n];	/* bug (read, not run): N is the instruction, not a register. No
								   table that comes here has SR_IN_REG, so this never runs */
		}
	}
#endif
	return n;
}

/* those without an operand, by the last three bits of the second byte */
unsigned char namesD9E0[8] = {
	F87_FCHS, F87_FABS, F87_NONE, F87_NONE,
	F87_FTST, F87_FXAM, F87_NONE, F87_NONE
};
unsigned char namesD9E8[8] = {
	F87_FLD1, F87_FLDL2T, F87_FLDL2E, F87_FLDPI,
	F87_FLDLG2, F87_FLDLN2, F87_FLDZ, F87_NONE
};
unsigned char namesD9F0[8] = {
	F87_F2XM1, F87_FYL2X, F87_FPTAN, F87_FPATAN,
	F87_FXTRACT, F87_FPREM1, F87_FDECSTP, F87_FINCSTP
};
unsigned char namesD9F8[8] = {
	F87_FPREM, F87_FYL2XP1, F87_FSQRT, F87_FSINCOS,
	F87_FRNDINT, F87_FSCALE, F87_FSIN, F87_FCOS
};
unsigned char namesDBE0[8] = {
	F87_FENI, F87_FDISI, F87_FCLEX, F87_FINIT,
	F87_FSETPM, F87_NONE, F87_NONE, F87_NONE
};

/* an instruction for the 8087: the rest of it, its name and operands. 0 when there is none with this code */
char far escapeOperands(unsigned char opcode)
{
	unsigned char n;
	unsigned char index;

	reversed = 0;
	escapeOpcode = opcode;
	fpuModrm = nextByte();
	n = floatTable[index = FLOAT_INDEX(escapeOpcode, fpuModrm)];
#ifndef PROFILER
	if (recordEffects == RECORD_CHANGES)
		noteChanges(floatChanges[index]);
	stackBytes = 10;
#endif
	switch (n) {
	case F87_FLDCW:
	case F87_FSTCW:
	case F87_FSTSW:
		RECORD(stackBytes = 2;)
		if (index == FLOAT_INDEX(0xDF, 0xE0)) {		/* fstsw ax */
			appendFirst(axText);
			break;
		}
		appendMemorySize(ST_WORD);		/* bug (read, not run): it goes on into the next case, so 14 bytes are
							   recorded and not 2 */
	case F87_FLDENV:
	case F87_FSTENV:
		RECORD(stackBytes = 14;)
		rmText(fpuModrm);
		break;
	case F87_FRSTOR:
	case F87_FSAVE:
		RECORD(stackBytes = 94;)
		rmText(fpuModrm);
		break;
	case F87_FLD:
	case F87_FSTP:
		if (index == FLOAT_INDEX(0xDB, 0x28) || index == FLOAT_INDEX(0xDB, 0x38)) {
			appendTbyteOperand();
			break;
		}
		/* fall through */
	case F87_FCOM:
	case F87_FCOMP:
	case F87_FICOM:
	case F87_FICOMP:
	case F87_FIST:
	case F87_FST:
		floatOperand(0);
		break;
	case F87_FCOMPP:
	case F87_FFREE:
	case F87_FXCH:
	case F87_FUCOM:
	case F87_FUCOMP:
		stackRegisterOperand(first);
		break;
	case F87_FILD:
	case F87_FISTP:
		if (fpuModrm & 0x20) {
			escapeOpcode &= ~2;	/* 64 bits, not 16 */
			floatOperand(1);
			break;
		}
		floatOperand(1);
		break;
	case F87_FBLD:
	case F87_FBSTP:
		appendTbyteOperand();
		break;
	case F87_FADD:
	case F87_FADDP:
	case F87_FDIV:
	case F87_FDIVP:
	case F87_FDIVR:
	case F87_FDIVRP:
	case F87_FIADD:
	case F87_FIDIV:
	case F87_FIDIVR:
	case F87_FIMUL:
	case F87_FISUB:
	case F87_FISUBR:
	case F87_FMUL:
	case F87_FMULP:
	case F87_FSUB:
	case F87_FSUBP:
	case F87_FSUBR:
	case F87_FSUBRP:
		floatOperand(1);
		break;
	case F87_D9E0:
		return noOperand(namesD9E0, EFFECTS(changesD9E0));
	case F87_D9E8:
		return noOperand(namesD9E8, EFFECTS(changesD9E8));
	case F87_D9F0:
		return noOperand(namesD9F0, EFFECTS(changesD9F0));
	case F87_D9F8:
		return noOperand(namesD9F8, EFFECTS(changesD9F8));
	case F87_DBE0:
		return noOperand(namesDBE0, EFFECTS(changesDBE0));
	default:
		return 0;
	case F87_FNOP:
	case F87_FUCOMPP:
		break;
	}
	addNameOfFloat(n);
	return 1;
}

#ifndef TDW
#pragma codeseg
#endif

/* the name of register N, with the size that the operands have */
char * far pascal generalRegisterText(int n)
{
	if (with32Bits)
		return longNames[n];
	return registerNames[wideData ? n : n + 8];
}

#ifndef PROFILER
/* the instruction changes this register, which its second byte names */
void far changesIn(int n)
{
	if (recordEffects == RECORD_CHANGES && changesOf.changes & SR_IN_REG) {
		changesOf.changes &= ~(SR_IN_REG | SR_SET);
		changesOf.changes |= wideData ? registerBits[n] | (with32Bits ? SR_LONGS : SR_WORDS) : byteRegisterBits[n];
	}
}
#endif

/* the second byte: the first operand is what it addresses, the second one its register */
void far registerOfModrm(void)
{
#ifdef BC30
	register				/* match: register */
#endif
	int n;

	n = REG(nextModrmOperand());
	RECORD(changesIn(n);)
	appendTo(second, generalRegisterText(n), sizeof(second));
}

/* B as a number with a sign */
static int near withSign(unsigned char b)
{
	return b & 0x80 ? b | 0xFF00 : b;
}

/* adds the constant that comes next in the instruction to TO */
void far pascal valueTo(char *to)
{
	if (wideData && !signByte) {
		int n = nextWord();

		if (with32Bits)
			appendHexWord(to, nextWord());
		appendHexWord(to, n);
	} else if (signByte)
		appendHexWord(to, withSign(nextByte()));
	else
		appendHex(to, nextByte());
}

/* ---- the third overlay: what came with the processors after the 8086. The functions give 0 when there is no such
   instruction */
#ifndef TDW
#pragma codeseg DISASM3_TEXT
#endif

/* the name of an instruction of names186[] or names286[] */
static void near pascal addNewName(int n, char **names)
{
	addName(names[n - (names == names186 ? FIRST_186 : FIRST_286)]);
}

/* an instruction of the 80186, or the push of a constant: its name and operands. Always gives 1 */
int far opcode186(unsigned char opcode)
{
	addNewName(opcodeTable[opcode] == INS_PUSH ? OP186_PUSH : opcodeTable[opcode], names186);
	switch (opcodeTable[opcode]) {
	case INS_PUSH:
		wideData = opcode & 2 ? 0 : 1;
		valueTo(first);
		break;
	case OP186_ENTER:
		wideData = 1;
		valueTo(first);
		wideData = 0;
		valueTo(second);
		break;
	case OP186_BOUND:
		reversed = 1;
		wideData = 1;
		registerOfModrm();
		break;
	}
	return 1;
}

/* ARPL, and those with 0F and 00, 01, 02, 03, 05 or 06: instructions for the protected mode. 0 when it is
   another one; some of its bytes may have been read then */
int far opcode286(unsigned char opcode)
{
	/* the middle bits of the third byte, and the second byte */
	static unsigned char protectedOpcodes[] = {
	12,
	0x11, OP286_LGDT, 0x01, OP286_SGDT, 0x19, OP286_LIDT,
	0x09, OP286_SIDT, 0x10, OP286_LLDT, 0x00, OP286_SLDT,
	0x18, OP286_LTR, 0x08, OP286_STR, 0x31, OP286_LMSW,
	0x21, OP286_SMSW, 0x20, OP286_VERR, 0x28, OP286_VERW
	};
	unsigned char code;
	unsigned char modrm;
	int n;

	switch (opcodeTable[opcode]) {
	case OP286_ARPL:
		n = OP286_ARPL;
		wideData = 1;
		registerOfModrm();
#ifndef PROFILER
		if (recordEffects == RECORD_CHANGES)
			noteChanges(arplChanges[0]);
#endif
		break;
	default:
#ifndef PROFILER
		if (recordEffects == RECORD_CHANGES)
			recordEffects = RECORD_UNKNOWN;
#endif
		code = nextByte();
		if (code & 0xF8)
			return 0;
		switch (code & 7) {
		case 5:
			n = OP286_LOADALL;
			break;
		case 6:
			n = OP286_CLTS;
			break;
		case 2:
			n = OP286_LAR;
			registerOfModrm();
			reversed = 1;
			break;
		case 3:
			n = OP286_LSL;
			registerOfModrm();
			reversed = 1;
			break;
		case 4:
		default:
			modrm = nextByte();
			if ((n = lookUp(protectedOpcodes, modrm & 0x38 | code)) == -1)
				return 0;
			rmText(modrm);
			break;
		}
		break;
	}
	addNewName(n, names286);
	return 1;
}

#ifndef TDW
#pragma codeseg
#endif

/* adds C to the text TO */
void far pascal addChar(char *to, char c)
{
	if (!noString) {
		to += strlen(to);
		*to++ = c;
		*to = 0;
	}
}

/* what the second byte addresses becomes the first operand, with "word ptr" before it when it is memory. Gives the byte back */
int far pascal sizedOperand(unsigned char modrm)
{
	if ((modrm & MOD) != MOD) {
		appendMemorySize(wideData ? with32Bits ? ST_DWORD : ST_WORD : ST_BYTE);
		appendFirst(blankText);
	}
	return rmText(modrm);
}

/* the target of a jump or call that has it as a distance of 16 bits */
void far relativeTarget(void)
{
	char *name;
	address a;

	target.segment = nextAt.segment;
	target.offset = nextAt.offset + nextWord();
	if (!noString) {
		a = target;
		behindStub(&a, flow);
		if ((name = symbolName(&a)) != 0)
			appendFirst(name);
		else
			appendHexWord(first, a.offset);
	}
}

#ifndef TDW
#pragma codeseg DISASM3_TEXT
#endif

/* 0F and an instruction of the 80486. 0 when it is another one; the byte behind 0F is unread again then */
int far opcode486(void)
{
	unsigned char code;
	unsigned n;

	code = nextByte();
	wideData = code & 1;
	switch (code) {
	case 8:
		n = OP486_INVD;
		break;
	case 9:
		n = OP486_WBINVD;
		break;
	case 1:
		n = OP486_INVLPG;
		nextModrmOperand();
		break;
	case 0xC0:
	case 0xC1:
		n = OP486_XADD;
		registerOfModrm();
		break;
	case 0xA6:
	case 0xA7:
		n = OP486_CMPXCHG;
		registerOfModrm();
		break;
	default:
		if ((code & 0xF8) == 0xC8) {
			n = OP486_BSWAP;
			wideData = 1;
			appendFirst(generalRegisterText(code & 7));
		} else {
			nextAt.offset--;
			return 0;
		}
	}
#ifndef PROFILER
	if (recordEffects == RECORD_CHANGES)
		noteChanges(changes486[n - FIRST_486]);	/* bug (read, not run): the table has three entries, for BSWAP, XADD and
							   CMPXCHG */
#endif
	addName(names486[n - FIRST_486]);
	return 1;
}

/* the same for the 80386, with push fs and so on, and the long forms of the conditional jumps */
int far opcode386(void)
{
	unsigned char code;
	char wasBig;
	register unsigned n;	/* match: register */
#ifndef BC30
	register int reg;	/* match: register */
#endif

	code = nextByte();
	{						/* match: the array is laid out behind the variables of the function */
		char *special[] = { "cr", "dr", noText, noText, "tr" };	/* by bits 0 and 2 */
#ifdef BC30
		int reg;
#endif

		if ((code & 0xF0) == 0x80) {
			addName(instructionNames[(code & 0xF) + INS_JO]);
			flow = FLOW_CONDITIONAL;
			relativeTarget();
			return 1;
		} else if ((code & 0xF6) == 0xA0) {
			addName(instructionNames[code & 1 ? INS_POP : INS_PUSH]);
			appendFirst(segmentText(code));
#ifndef PROFILER
			if (recordEffects == RECORD_CHANGES) {
				stackBytes = code & 1 ? -2 : 2;
				noteChanges(segmentChanges[((code & 8) >> 2) + (code & 1)]);
			}
#endif
			return 1;
		} else {
			if ((n = lookUp(secondOpcodes, code)) == 0xFFFF) {	/* -1 */
				nextAt.offset--;
				return 0;
			}
#ifndef PROFILER
			if (recordEffects == RECORD_CHANGES)
				noteChanges(changes386[n - FIRST_386]);	/* bug (read, not run): INS_MOV and INS_IMUL are before
									   the table */
#endif
			switch (n) {
			case OP386_SHLD:
			case OP386_SHRD:
				wideData = 1;
				reversed = 0;
				appendTo(second, generalRegisterText(REG(nextModrmOperand())), sizeof(second));
				addChar(second, ',');
				if (code & 1) {
					if (!noString)
						strcat(second, clText);
				} else
					appendHex(second, nextByte());
				break;
			case INS_IMUL:
				reversed++;
				registerOfModrm();
				addName(instructionNames[INS_IMUL]);
				return 1;
			case INS_MOV:
				reversed = code & 2;
				appendTo(second, special[code & 5], sizeof(second));
				code = nextByte();
				appendFirst(longNames[RM(code)]);
				addChar(second, REG(code) + '0');
				addName(instructionNames[INS_MOV]);
				return 1;
			case OP386_MOVSX:
			case OP386_MOVZX:
				reversed = 1;
				wideData = code & 1;
				wasBig = with32Bits;
				with32Bits = 0;
				reg = REG(sizedOperand(code = nextByte()));
				wideData = 1;
				with32Bits = wasBig;
				appendTo(second, generalRegisterText(reg), sizeof(second));
				RECORD(changesIn(reg);)
				break;
			case OP386_BSF:
			case OP386_BSR:
				wideData = 1;
				reversed = 1;
				registerOfModrm();
				break;
			case OP386_BT:			/* 0F BA: BT to BTC with a constant */
				code = nextByte();
				wideData = 1;
				reversed = 0;
				switch (REG(code)) {
				case 5:
					n = OP386_BTS;
					break;
				case 6:
					n = OP386_BTR;
					break;
				case 7:
					n = OP386_BTC;
					break;
				}
				sizedOperand(code);
				appendHex(second, nextByte());
				break;
			case OP386_BTC:
			case OP386_BTR:
			case OP386_BTS:
				wideData = 1;
				reversed = 0;
				switch (REG(code)) {
				case 4:
					n = OP386_BT;
					break;
				case 5:
					n = OP386_BTS;
					break;
				case 7:
					n = OP386_BTC;
					break;
				}
				registerOfModrm();
				break;
			case OP386_LFS:
			case OP386_LGS:
			case OP386_LSS:
				wideData = 1;
				registerOfModrm();
				reversed = 1;
#ifdef BC30
				with32Bits = 1;
#endif
				break;
			default:
				wideData = 0;
				sizedOperand(nextByte());
			}
			addName(names386[n - FIRST_386]);
		}
	}
	return 1;
}

#ifndef TDW
#pragma codeseg
#endif

/* the text of the segment that the operand is in; operandAddress gets the segment */
static char * far operandSegment(void)
{
	static unsigned char prefixes[] = {
		6,
		INS_ES, SP_ES, INS_SS, SP_SS, INS_CS, SP_CS, INS_DS, SP_DS, INS_FS, SP_FS, INS_GS, SP_GS
	};
	segmentPrefix *p = &segmentPrefixes[lookUp(prefixes, segmentOverride)];

	operandAddress.segment = *p->segment;
	return p->text;
}

/* "db" and the byte, for what is no instruction */
static void near pascal unknownOpcode(char opcode)
{
	addName(instructionNames[INS_DB]);
	if (segmentOverride != NO_OVERRIDE) {
		segmentOverride = NO_OVERRIDE;
		nextAt.offset -= 2;
		opcode = nextByte();
	}
	appendHex(first, opcode);
}

/* the target of a jump that has it as a distance of 8 bits */
static void near shortTarget(void)
{
	address a;
	char *name;

	target.segment = nextAt.segment;
	target.offset = nextAt.offset + withSign(nextByte());
	if (!noString) {
		a = target;
		behindStub(&a, flow);
		if ((name = symbolName(&a)) != 0) {
			appendFirst(name);
			appendFirst(" (");
		}
		appendHexWord(first, target.offset);
		if (name)
			appendFirst(closeText);
	}
}

/* what is in register N of the program, by the number that the processor gives it */
static int far registerValue(register char n, char isWord)	/* match: register */
{
	if (isWord)
		return WORD_REGISTER(n);
	return BYTE_REGISTER(n);
}

/* the opcodes whose second byte selects the instruction */
static void near pascal groupInstruction(unsigned char opcode)
{
	static unsigned char groups[] = {
		5,
		INS_IMMEDIATE, GROUP_IMMEDIATE, INS_SHIFT_BY, GROUP_SHIFT, INS_SHIFT, GROUP_SHIFT, INS_GROUP_F6, GROUP_F6,
		INS_GROUP_FE, GROUP_FE
	};
	unsigned char modrm;
	unsigned char n;
	register int group;	/* match: register */
#ifndef PROFILER
	int index;
#endif

	modrm = nextByte();
	group = lookUp(groups, opcodeTable[opcode]);
#ifndef PROFILER
	if (recordEffects == RECORD_CHANGES && group > GROUP_SHIFT) {
		index = ((group - GROUP_F6) * 2 + (opcode - (group == GROUP_F6 ? 0xF6 : 0xFE))) << 3 | REG(modrm);
		noteChanges(groupChanges[index]);
	}
#endif
	n = groupNames[group << 3 | REG(modrm)];
	addName(instructionNames[n]);
	switch (n) {
	case INS_ADC:
	case INS_ADD:
	case INS_AND:
	case INS_CMP:
	case INS_OR:
	case INS_SBB:
	case INS_SUB:
	case INS_TEST:
	case INS_XOR:
		sizedOperand(modrm);
		if (firstOpcode & 4)
			signByte = 0;
		valueTo(second);
		break;
	case INS_NOT:
	case INS_RCL:
	case INS_RCR:
	case INS_ROL:
	case INS_ROR:
	case INS_SAR:
	case INS_SHL:
	case INS_SHR:
		sizedOperand(modrm);
		if (n == INS_NOT)
			break;
		if (opcodeTable[opcode] == INS_SHIFT_BY) {
			wideData = 0;
			valueTo(second);
#if defined(BC30) && !defined(TD286)
		} else
			appendTo(second, firstOpcode & 2 ? clText : "1", sizeof(second));
		break;
#else
			break;
		}
		appendTo(second, firstOpcode & 2 ? clText : "1", sizeof(second));
		break;
#endif
	case INS_CALL:
		RECORD(stackBytes = 2;)
		/* fall through */
	case INS_JMP:
		if (firstOpcode == 0xFF) {
			if (n == INS_CALL)
				flow = FLOW_CALL | FLOW_INDIRECT;
			else {
				flow = FLOW_JUMP | FLOW_INDIRECT;
				atJump++;
			}
			if (modrm & 8) {			/* far */
#ifndef PROFILER
				if (recordEffects == RECORD_CHANGES && n == INS_CALL)
					stackBytes += 2;
#endif
				valueIsPointer++;
				appendFirst(farPrefix);
			}
			rmText(modrm);
			if ((modrm & MOD) != MOD) {
				address a;

				a.segment = target.segment;
				a.offset = target.offset;
				target.offset = readWord(&a);
				a.offset += 2;
				target.segment = modrm & 8 ? readWord(&a) : regsOfDebuggee.cs;
			} else if (atJump == JUMP_TAKEN) {
				target.segment = regsOfDebuggee.cs;
				target.offset = registerValue(RM(modrm), 1);
			}
			break;
		}
		/* fall through */
	case INS_DW:
		nextAt.offset--;
		unknownOpcode(firstOpcode);
		break;
	case INS_PUSH:
		RECORD(stackBytes = with32Bits ? 4 : 2;)
		sizedOperand(modrm);
		break;
	case INS_DEC:
	case INS_INC:
		sizedOperand(modrm);
		break;
	case INS_DIV:
	case INS_IDIV:
	case INS_IMUL:
	case INS_MUL:
	case INS_NEG:
		sizedOperand(modrm);
		break;
	}
}

/* puts the parts together. AT is behind the text, and N counts it, but without the blanks that COLUMN asks for */
#define COPY(from) \
	for (s = from; size - 3 > n && (*at = *s++) != 0; at++, n++) \
		;
#define COLUMN	7			/* where the operands begin */

static void near pascal putTogether(char *to, int size)
{
	char *s;
	register char *at;	/* match: register */
	int n;

	at = to;
	n = at - to;
	COPY(operation)
	if (!reversed) {
		if (first[0]) {
			do
				*at++ = ' ';
			while (to + COLUMN > at);
			COPY(first)
		}
		if (second[0]) {
			n = at - to;
			*at++ = ',';
			COPY(second)
		}
	} else {
		if (second[0]) {
			do
				*at++ = ' ';
			while (to + COLUMN > at);
			COPY(second)
		}
		if (first[0]) {			/* bug (read, not run): N lacks the blanks here, so the text may get longer than
						   SIZE */
			*at++ = ',';
			COPY(first)
		}
	}
	if (atJump == JUMP_TAKEN) {
		*at++ = ' ';
		*at++ = compareAddresses(&target, &programCounter) < 0 ? '\x18' : '\x19';	/* an arrow up or down */
	}
	*at = 0;
}

/* the segment that is used when no prefix has said otherwise */
static void near pascal defaultSegment(int prefix)
{
	if (segmentOverride == NO_OVERRIDE)
		segmentOverride = prefix;
}

/* the brackets round an address in the first operand */
static void near openAddress(void)
{
	addChar(first, '[');
}

static void near closeAddress(void)
{
	addChar(first, ']');
}

/* an address that is in the instruction itself */
static void near directAddress(char inBrackets)
{
	char *name;
	address a;
	int high;

	switch (segmentOverride) {
	case INS_ES:
		a.segment = regsOfDebuggee.es;
		break;
	case INS_SS:
		a.segment = regsOfDebuggee.ss;
		break;
	case INS_CS:
		a.segment = regsOfDebuggee.cs;
		break;
	case INS_FS:
		a.segment = regsOfDebuggee.fs;
		break;
	case INS_GS:
		a.segment = regsOfDebuggee.gs;
		break;
	default:
		a.segment = regsOfDebuggee.ds;
	}
	a.offset = operandAddress.offset = nextWord();
	if (bigAddresses)
		high = nextWord();
	if (!noString) {
		if (inBrackets)
			openAddress();
		if ((name = symbolName(&a)) != 0)
			appendFirst(name);
		else {
			if (bigAddresses)
				appendHexWord(first, high);
			appendHexWord(first, operandAddress.offset);
		}
		if (inBrackets)
			closeAddress();
	}
	defaultSegment(INS_DS);
}

/* adds the registers of an address of 16 bits to operandAddress */
#define AX	0			/* numbers of registers */
#define BX	3
#define BP	5
#define SI	6
#define DI	7
static void near pascal addRegisters(char rm)
{
	static char base[8] = { BX, BX, BP, BP, SI, DI, BP, BX };
	static char index[4] = { SI, DI, SI, DI };
	static char segments[8] = { INS_DS, INS_DS, INS_SS, INS_SS, INS_DS, INS_DS, INS_SS, INS_DS };

	/* bug (read, not run): this is right for addresses of 32 bits, not for operands. Here 5 is [di], and [bp+...] gets ds:
	   */
	if (wideData && with32Bits)
		defaultSegment(rm == BP ? INS_SS : INS_DS);
	defaultSegment(segments[rm]);
	operandAddress.offset += WORD_REGISTER(base[rm]);
	if (rm <= 3)
		operandAddress.offset += WORD_REGISTER(index[rm]);
}

/* the same for an address of 32 bits, of which only the low word counts */
static void near pascal addLongRegister(char n)
{
	static char segments[8] = { INS_DS, INS_DS, INS_DS, INS_DS, INS_SS, INS_SS, INS_DS, INS_DS };

	defaultSegment(segments[n]);
	operandAddress.offset += WORD_REGISTER(n);
}

/* the number that is added to the registers of an address, with its sign */
static void near pascal displacement(char *to, char isWord)
{
	long n;

	n = isWord ? nextWord() : withSign(nextByte());
	if (bigAddresses && isWord)
#if defined(BC30) && !defined(TD286)
		n = (unsigned)n + ((long)nextWord() << 16);
#else
		n = (n & 0xFFFF) + ((long)nextWord() << 16);
#endif
	if (n) {
		addChar(to, n < 0 ? '-' : '+');
		operandAddress.offset = n;
		if (n < 0)
			n = -n;
		if (isWord) {
			if (bigAddresses)
				appendHexWord(to, n >> 16);
			appendHexWord(to, n);
		} else
			appendHex(to, n);
	}
}

/* the register whose number is in the opcode becomes an operand */
static void near appendLowRegister(void)
{
	appendFirst(generalRegisterText(lowRegister));
}

/* The instruction at AT as text, which has room for SIZE characters. Gives the bytes it has. With TO = 0 only the variables
   are set. With size = 0 there is no text either, but contentValue is */
int far pascal disassemble(address *at, char *to, int size)
{
	static char emulated[4] = { 0, 2, 1, 3 };	/* es, ss, cs, ds, by SP_: the middle bits of their prefixes */
	unsigned char opcode;
	unsigned char n;
	register int i;	/* match: register */
	int longForm;

	valueIsPointer = noString = to == 0;
	flow = FLOW_NEXT;
#ifdef BC30
	bigAddresses = with32Bits = is386Segment;
#else
	bigAddresses = with32Bits = 0;
#endif
	contentValue[0] = 0;
	operandAddress.offset = 0;
	nextAt = *at;
	atJump = !noString && compareAddresses(at, &programCounter) == 0;
	first[0] = 0;
	second[0] = 0;
newName:
	mnemonicSeen = 0;
again:
	firstOpcode = opcode = nextByte();
	n = opcodeTable[opcode];
#ifndef PROFILER
	if (recordEffects == RECORD_CHANGES)
		noteChanges(opcodeChanges[opcode]);
#endif
	if ((with32Bits || (bigAddresses && n == INS_JCXZ)) && (longForm = lookUp(longForms, n)) != -1) {
		n = longForm;
		addName(names386[n - FIRST_386]);
		if (n == OP386_JECXZ)
			n = INS_JCXZ;
	} else if (n < INS_ADDRESS_SIZE)
		addName(instructionNames[n]);
	wideData = opcode & 1;
	reversed = 0;
	signByte = opcode & 2;
	lowRegister = opcode & 7;
	switch (n) {
	case INS_IMUL:				/* with a constant */
		i = (opcode & 2) == 0;
		opcode = nextByte();
		reversed = 1;
		if ((opcode & MOD) == MOD && RM(opcode) == REG(opcode))
			appendTo(second, generalRegisterText(RM(opcode)), sizeof(second));
		else {
			nextAt.offset--;
			registerOfModrm();
			appendFirst(commaText);
		}
		wideData = i;
		valueTo(first);
		break;
	case INS_DEC:
	case INS_INC:
		wideData = 1;
		appendLowRegister();
		break;
	case INS_XCHG:
		if (opcode & 0x10) {			/* 91 to 97 */
			wideData = 1;
			appendFirst(generalRegisterText(lowRegister));
			appendTo(second, generalRegisterText(AX), sizeof(second));
		} else
			registerOfModrm();
		break;
	case INS_MOV:
		if ((opcode & 0xFD) == 0x8C) {			/* a segment register */
			wideData = 1;
			reversed = opcode & 2;
			appendTo(second, segmentText(nextModrmOperand()), sizeof(second));
		} else if ((opcode & 0xF0) == 0xA0) {		/* AL or AX and an address */
			reversed = !(opcode & 2);
			directAddress(1);
			appendTo(second, generalRegisterText(AX), sizeof(second));
		} else if ((opcode & 0xFC) == 0x88) {
			reversed = opcode & 2;
			registerOfModrm();
		} else if ((opcode & 0xF0) == 0xB0) {		/* a register and a constant */
			wideData = opcode & 8;
			signByte = 0;
			valueTo(second);
			appendFirst(generalRegisterText(lowRegister));
		} else if ((opcode & 0xF0) == 0xC0) {		/* memory and a constant */
			sizedOperand(nextByte());
			signByte = 0;
			valueTo(second);
		}
		break;
	case INS_PUSH:
		RECORD(stackBytes = with32Bits ? 4 : 2;)
		if (opcode == 0x68 || opcode == 0x6A) {
			if (!opcode186(opcode))
				unknownOpcode(opcode);
			break;
		}		/* bug (read, not run): it goes on into the next case, and stackBytes is less than 0 at the end,
				   as for POP */
	case INS_POP:
		if (opcode & 0x80)			/* 8F */
			sizedOperand(nextByte());
		else if (opcode & 0x40) {		/* 50 to 5F */
			wideData = 1;
			appendLowRegister();
		} else
			appendFirst(segmentText(opcode));
		RECORD(stackBytes = with32Bits ? -4 : -2;)
		break;
	case INS_ESC:
#if !defined(BC30) || defined(TD286)
		if (_8087)			/* match: it is looked at, but nothing depends on it */
			;
#endif
		if (escapeOperands(opcode))
			break;
		appendHex(second, RM(opcode) << 3 | REG(nextModrmOperand()));
		reversed = 1;
		break;
	case INS_ADC:
	case INS_ADD:
	case INS_AND:
	case INS_CMP:
	case INS_OR:
	case INS_SBB:
	case INS_SUB:
	case INS_TEST:
	case INS_XOR:
		reversed = opcode & 2;
		if (n == INS_TEST)
			opcode = ~opcode;		/* its opcodes are 84, 85, A8 and A9 */
		if (opcode & 4) {
			appendFirst(generalRegisterText(AX));
			valueTo(second);
		} else
			registerOfModrm();
		break;
	case INS_IN:
		reversed = 1;
		/* fall through */
	case INS_OUT:
		if (opcode & 8)				/* EC to EF */
			appendFirst(dxText);
		else
			appendHex(first, nextByte());
		appendTo(second, generalRegisterText(AX), sizeof(second));
		break;
	case INS_CALL:
	case INS_JMP:
		if (n == INS_CALL) {
			RECORD(stackBytes = 2;)
			flow = FLOW_CALL;
		} else {
			flow = FLOW_JUMP;
			atJump++;
		}
		if (opcode & 2) {			/* 9A, EA and EB */
			int high;
			char *name;

			if (opcode & 1) {			/* EB */
#ifdef TD286
shortJump:
#endif
				shortTarget();
				break;
			}
			target.offset = nextWord();
			if (with32Bits)
				high = nextWord();
			target.segment = nextWord();
#ifndef PROFILER
			if (recordEffects == RECORD_CHANGES)
				stackBytes += 2;
#endif
			if (!noString) {
				address a;

				a = target;
				behindStub(&a, flow);
				if ((name = symbolName(&a)) != 0) {
					appendFirst(farPrefix);
					appendFirst(name);
				} else {
					appendHexWord(first, target.segment);
					addChar(first, ':');
					if (bigAddresses)	/* bug (read, not run): high was read if with32Bits */
						appendHexWord(first, high);
					appendHexWord(first, target.offset);
				}
			}
		} else
			relativeTarget();
		break;
	case INS_JCXZ:
	case INS_JO:
	case INS_JNO:
	case INS_JB:
	case INS_JNB:
	case INS_JE:
	case INS_JNE:
	case INS_JBE:
	case INS_JA:
	case INS_JS:
	case INS_JNS:
	case INS_JP:
	case INS_JNP:
	case INS_JL:
	case INS_JNL:
	case INS_JLE:
	case INS_JG:
	case INS_LOOP:
	case INS_LOOPNZ:
	case INS_LOOPZ:
		if (atJump)
			switch (opcodeTable[opcode]) {
			case INS_LOOP:
			case INS_LOOPNZ:
			case INS_LOOPZ:
				if (REG16(ecx) == 1)
					break;
#ifdef TD286
				if (opcodeTable[opcode] == INS_LOOPZ) {
					if (FLAGS16 & FLAG_ZERO)
taken:
						atJump++;
				} else if (opcodeTable[opcode] == INS_LOOPNZ)
					goto notZero;		/* match: see INS_JA below */
				else
					goto taken;
#else
				if (opcodeTable[opcode] == INS_LOOPZ) {
					if (FLAGS16 & FLAG_ZERO)
						atJump++;
				} else if (opcodeTable[opcode] == INS_LOOPNZ) {
					if (!(FLAGS16 & FLAG_ZERO))
						atJump++;
				} else
					atJump++;
#endif
				break;
			case INS_JCXZ:
				if (REG16(ecx) == 0)
					atJump++;
				break;
			case INS_JE:
				if (FLAGS16 & FLAG_ZERO)
					atJump++;
				break;
			case INS_JLE:
				if (FLAGS16 & FLAG_ZERO) {
					atJump++;
					break;
				}
				/* fall through */
			case INS_JL:
				if (CONDITION.sign != CONDITION.overflow)
					atJump++;
				break;
			case INS_JBE:
				if (FLAGS16 & FLAG_ZERO) {
					atJump++;
					break;
				}
				/* fall through */
			case INS_JB:
				if (FLAGS16 & FLAG_CARRY)
					atJump++;
				break;
			case INS_JP:
				if (FLAGS16 & FLAG_PARITY)
					atJump++;
				break;
			case INS_JO:
				if (FLAGS16 & FLAG_OVERFLOW)
					atJump++;
				break;
			case INS_JS:
				if (FLAGS16 & FLAG_SIGN)
					atJump++;
				break;
#ifndef TD286
			case INS_JNE:
				if (!(FLAGS16 & FLAG_ZERO))
					atJump++;
				break;
#endif
			case INS_JNL:
				if (CONDITION.sign == CONDITION.overflow)
					atJump++;
				break;
			case INS_JG:
#ifdef TD286
				if (CONDITION.sign != CONDITION.overflow)
					break;
				goto notZero;			/* match: see INS_JA below */
#else
				if (CONDITION.sign == CONDITION.overflow && !(FLAGS16 & FLAG_ZERO))
					atJump++;
#endif
				break;
			case INS_JNB:
				if (!(FLAGS16 & FLAG_CARRY))
					atJump++;
				break;
#ifdef TD286
			/* match: TD286.EXE tests the zero flag for "not zero" in one place only, at the end of JA, and LOOPNZ and JG
			   jump there. Both compilers join equal ends, each in its own way; no form without a goto gave Turbo C 2.01's
			   (tried: the cases as TD.EXE has them). The form is inferred from the code */
			case INS_JA:
				if (FLAGS16 & FLAG_CARRY)
					break;
				/* fall through */
			case INS_JNE:
notZero:
				if (!(FLAGS16 & FLAG_ZERO))
					atJump++;
				break;
#else
			case INS_JA:
				if (!(FLAGS16 & FLAG_CARRY) && !(FLAGS16 & FLAG_ZERO))
					atJump++;
				break;
#endif
			case INS_JNP:
				if (!(FLAGS16 & FLAG_PARITY))
					atJump++;
				break;
			case INS_JNO:
				if (!(FLAGS16 & FLAG_OVERFLOW))
					atJump++;
				break;
			case INS_JNS:
				if (!(FLAGS16 & FLAG_SIGN))
					atJump++;
				break;
			}
		flow = FLOW_CONDITIONAL;
#ifdef TD286
		goto shortJump;		/* match: both compilers join the two equal ends, but Turbo C 2.01 keeps the first one here
					   and TD.EXE's compiler the second. No form without a goto gave both */
#else
		shortTarget();
		break;
#endif
#if !defined(PROFILER) || !defined(BC30)		/* match: 3.0's compiler shows that the profiler has no case for it */
	case INS_IRET:
		RECORD(stackBytes = -4;)			/* bug (read, not run): it takes 6 bytes */
		break;
#endif
	case INS_RET:
	case INS_RETF:
#ifndef PROFILER
		if (n == INS_RETF)
			stackBytes = -4;
		else
			stackBytes = -2;
#endif
		flow = FLOW_RETURN;
		if (!wideData) {
			wideData = 1;
			signByte = 0;
			valueTo(first);
		}
		break;
	case OP186_BOUND:
	case OP186_ENTER:
	case OP186_INSB:
	case OP186_INSW:
	case OP186_LEAVE:
	case OP186_OUTSB:
	case OP186_OUTSW:
	case OP186_POPA:
	case OP186_PUSHA:
#ifndef PROFILER
		if (n == OP186_PUSHA)
			stackBytes = 16;
		else if (n == OP186_POPA)
			stackBytes = -16;
#endif
		if (!opcode186(opcode))
			unknownOpcode(opcode);
		break;
	case INS_TWO_BYTES:
	case OP286_ARPL:
		{
			unsigned start = nextAt.offset;

			if (opcode286(opcode))
				break;
			nextAt.offset = start;
			if (n != OP286_ARPL) {
				if (opcode386())
					break;
				if (opcode486())
					break;
			}
		}
		/* fall through */
	case INS_DB:
		unknownOpcode(opcode);
		break;
	case INS_INT3:
		RECORD(stackBytes = 6;)
		appendHex(first, 3);
		break;
	case INS_INT:
		RECORD(stackBytes = 6;)
		flow = FLOW_INT;
		i = nextByte();
		if (i >= EMULATOR_FIRST && i <= EMULATOR_WAIT) {
			unsigned char modrm;

			if (i == EMULATOR_WAIT)
				addNameOfFloat(F87_FWAIT);
			else {
				if (i == EMULATOR_PREFIX) {
					modrm = nextByte();
					i = RM(modrm);
					if ((modrm >>= 6) == 3)
						modrm = 0;	/* es, too */
					segmentOverride = opcodeTable[emulated[modrm] * 8 + 0x26];
					appendFirst(segmentPrefixes[modrm].text);
				} else
					i -= EMULATOR_FIRST;
				escapeOperands(i);
			}
#if defined(BC30) && !defined(TD286)
			break;
#endif
		} else {
			appendHex(first, i);
			i *= 4;
			target.offset = wordAt(0, i);
			target.segment = wordAt(0, i + 2);
#if defined(BC30) && !defined(TD286)
			break;
		}
#else
		}
		break;
#endif
	case INS_SHIFT_BY:
	case INS_GROUP_FE:
	case INS_GROUP_F6:
	case INS_SHIFT:
	case INS_IMMEDIATE:
		groupInstruction(opcode);
		break;
	case INS_LDS:
	case INS_LEA:
	case INS_LES:
		wideData = 1;
		registerOfModrm();
		reversed = 1;
#ifdef BC30
		with32Bits = 1;			/* the operand in memory has two words */
#endif
		break;
	case INS_LOCK:
	case INS_REPNZ:
	case INS_REP:
		strcat(operation, blankText);
		mnemonicSeen++;
		goto again;
	case INS_ES:
	case INS_SS:
	case INS_CS:
	case INS_DS:
	case INS_FS:
	case INS_GS:
		segmentOverride = n;
		first[0] = 0;
		appendFirst(operation);
		goto newName;
	case INS_OPERAND_SIZE:
#ifdef BC30
		with32Bits = is386Segment ? 0 : 1;
#else
		with32Bits++;
#endif
		goto again;
	case INS_ADDRESS_SIZE:
#ifdef BC30
		bigAddresses = is386Segment ? 0 : 1;
#else
		bigAddresses++;
#endif
		goto again;
	case INS_AAD:
	case INS_AAM:
		if (nextByte() != 10) {
#ifndef PROFILER
			changesOf.changes = 0;
			changesOf.segments = 0;
#endif
			nextAt.offset--;
			n = INS_DB;
			unknownOpcode(opcode);
		}
		break;
	case INS_STOSW:
		RECORD(stackBytes = 1;)
		/* fall through */
	case INS_STOSB:
#ifndef PROFILER
		stackBytes++;
		operandAddress.segment = regsOfDebuggee.es;
		operandAddress.offset = REG16(edi);
#endif
		/* fall through */
	case INS_SCASB:
	case INS_SCASW:
		flow = FLOW_ES;
		break;
	case INS_LODSB:
	case INS_LODSW:
		flow = FLOW_DS;
		break;
	case INS_MOVSW:
		RECORD(stackBytes = 1;)
		/* fall through */
	case INS_MOVSB:
#ifndef PROFILER
		stackBytes++;
		operandAddress.segment = regsOfDebuggee.es;
		operandAddress.offset = REG16(edi);
#endif
		/* fall through */
	case INS_CMPSB:
	case INS_CMPSW:
		flow = FLOW_DS_ES;
		break;
	case INS_XLAT:
		wideData = 0;
		defaultSegment(INS_DS);
		operandAddress.offset = REG16(ebx) + *(unsigned char *)&regsOfDebuggee.eax;
		break;
#if defined(BC30) && !defined(TD286)
	default:
		break;
#endif
	}
	if (!noString) {
		if (segmentOverride != NO_OVERRIDE) {
			strcpy(contentValue, operandSegment());
			appendHexWord(contentValue, operandAddress.offset);
			strcat(contentValue, " = ");
			if (wideData) {
				if (valueIsPointer || with32Bits)
					appendHexWord(contentValue, wordAt(operandAddress.segment, operandAddress.offset + 2));
				if (valueIsPointer)
					strcat(contentValue, colonText);
				appendHexWord(contentValue, readWord(&operandAddress));
			} else
				appendHex(contentValue, readByte(&operandAddress));
		}
		if (size > 0)
			putTogether(to, size);
	} else if (flow == FLOW_NEXT) {
		if (segmentOverride == INS_ES)
			flow = FLOW_ES;
		else if (segmentOverride == INS_DS)
			flow = FLOW_DS;
	}
	segmentOverride = NO_OVERRIDE;
	return nextAt.offset - at->offset;
}

/* what the second byte of an instruction addresses becomes the first operand. Gives the byte back */
char far pascal rmText(unsigned char modrm)
{
	static char scales[4] = { '1', '2', '4', '8' };
	char rm;
	register char mod;	/* match: register */

	mod = modrm >> 6;
	rm = RM(modrm);
	if (bigAddresses) {
		if (mod != 3 && rm == RM_SIB) {			/* another byte: base + scale * index */
			unsigned char sib;
			char scale, index, hasBase, base;
			unsigned scaled;

			sib = nextByte();
			scale = sib >> 6;
			index = REG(sib);
			hasBase = 0;
			base = -1;
			scaled = 0;
			rm = RM(sib);
			openAddress();
			if (rm != RM_NUMBER32 || mod != 0) {
				base = rm;
				appendFirst(longNames[rm]);
				hasBase++;
			}
			if (index != NO_INDEX) {
				if (hasBase)
					appendFirst(plusText);
				if (scale > 0) {
					addChar(first, scales[scale]);
					addChar(first, '*');
				}
				scaled = (1 << scale) * WORD_REGISTER(index);
				if (base == -1) {
					base = index;
					scaled -= WORD_REGISTER(index);
				}
				appendFirst(longNames[index]);
			}
			if (mod == 1)
				displacement(first, 0);
			else if (mod == 2 || (mod == 0 && rm == RM_NUMBER32))
				displacement(first, 1);
			closeAddress();
			addLongRegister(base);
			operandAddress.offset += scaled;
		} else
			switch (mod) {
			case 0:
				if (rm == RM_NUMBER32)
					directAddress(1);
				else {
					openAddress();
					appendFirst(longNames[rm]);
					closeAddress();
					operandAddress.offset = 0;
					addLongRegister(rm);
				}
				break;
			case 1:
				openAddress();
				appendFirst(longNames[rm]);
				displacement(first, 0);
				closeAddress();
				addLongRegister(rm);
				break;
			case 2:
				openAddress();
				appendFirst(longNames[rm]);
				displacement(first, 1);
				closeAddress();
				addLongRegister(rm);
				break;
			case 3:
				appendFirst(longNames[rm]);
				target.offset = registerValue(rm, wideData);
				target.segment = regsOfDebuggee.cs;
#ifndef PROFILER
				if (recordEffects == RECORD_CHANGES && changesOf.changes & SR_IN_RM) {
					changesOf.changes &= ~(SR_IN_RM | SR_SET);
					changesOf.changes |= wideData ?
						registerBits[rm] | (with32Bits ? SR_LONGS : SR_WORDS) : byteRegisterBits[rm];
				}
#endif
				return modrm;
			}
	} else
		switch (mod) {
		case 0:
			if (rm == RM_NUMBER16)
				directAddress(1);
			else {
				openAddress();
				operandAddress.offset = 0;
				appendFirst(baseNames[rm]);
				addRegisters(rm);
				closeAddress();
			}
			break;
		case 1:
			openAddress();
			appendFirst(baseNames[rm]);
			displacement(first, 0);
			closeAddress();
			addRegisters(rm);
			break;
		case 2:
			openAddress();
			appendFirst(baseNames[rm]);
			displacement(first, 1);
			closeAddress();
			addRegisters(rm);
			break;
		case 3:
			appendFirst(generalRegisterText(rm));
			target.offset = registerValue(rm, wideData);
			target.segment = regsOfDebuggee.cs;
#ifndef PROFILER
			if (recordEffects == RECORD_CHANGES && changesOf.changes & SR_IN_RM) {
				changesOf.changes &= ~(SR_IN_RM | SR_SET);
				changesOf.changes |= wideData ?
					registerBits[rm] | (with32Bits ? SR_LONGS : SR_WORDS) : byteRegisterBits[rm];
			}
#endif
			return modrm;
		}
	operandSegment();
	target.offset = operandAddress.offset;
	target.segment = operandAddress.segment;
#ifndef PROFILER
	if (recordEffects == RECORD_CHANGES && changesOf.changes & SR_IN_RM) {
		changesOf.changes &= ~SR_IN_RM;
		changesOf.segments |= SR_MEMORY;
	}
#endif
	return modrm;
}

/* the same with the next byte of the instruction */
char far nextModrmOperand(void)
{
	return rmText(nextByte());
}

/* 1 when the instruction at *A is a jump, a call or an interrupt. *A becomes its target, or the operand in memory */
int far pascal targetOf(address *a)
{
	char kind;

	disassemble(a, 0, 0);
	*a = target;
	kind = flow & FLOW_KIND;
	return kind >= FLOW_JUMP && kind <= FLOW_INT;
}

/* the length of the instruction at *A. *TO gets its FLOW_, and *A the target, in the code itself when that is a stub */
int far findFlow(address *a, int *to)
{
	int length;

	length = disassemble(a, 0, 0);
	*to = flow;
	*a = target;
	behindStub(a, flow);
	return length;
}

#ifdef BC30
/* takes the code for that of a segment of 32 bits, or of 16 again. Nothing calls it */
void far switchSegmentSize(void)
{
	is386Segment = 1 - is386Segment;
}
#endif

#ifndef PROFILER
/* writes what the instruction at the program counter is going to change into the execution history. With one whose changes are
   not known the history begins anew */
void far saveStep(void)
{
	address at;

	at = programCounter;
	recordEffects = RECORD_CHANGES;
	stackBytes = 0;
	changesOf.changes = 0;
	changesOf.segments = 0;
	at.offset += disassemble(&at, 0, 0);
	if (changesOf.segments & SR_SS)		/* the next one is done in the same step (inferred) */
		disassemble(&at, 0, 0);
	if (recordEffects == RECORD_UNKNOWN)
		clearHistory(0);
	else {
		if (stackBytes == 0) {
			if (wideData)
				stackBytes = with32Bits ? 4 : 2;
			else
				stackBytes = 1;
		}
		logStep(&changesOf, &operandAddress, stackBytes);
	}
	recordEffects = RECORD_NOT;
}

/* when the instruction at *A is a call: its length, and *A becomes the target. Else 0, but *A is changed, too */
int far pascal followCall(address *a)
{
	int length;

	length = disassemble(a, 0, 0);
	*a = target;
	if ((flow & FLOW_KIND) == FLOW_CALL)
		return length;
	return 0;
}
#endif
