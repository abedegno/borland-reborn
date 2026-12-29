/* target: ovr094 */
/* opts: -mm -O -d -Y -Z */
/* also target: ovr095 ovr096 */
/* DISASM.C: the disassembler. It turns an instruction of the program into text, or finds out where it leads to, or records
   what it is going to change, so that the step can be taken back.

   This one source fills three overlays. #pragma codeseg puts the 8087's instructions into the second and those of the
   newer processors into the third; the rest is in the first, before and behind them.
   Everything works on the variables below, and disassemble() begins anew each time. The names of these are also
   chosen for the order in which the compiler lays them out, and those of the functions for the overlay's entries. */
#include "TD.H"
#include "E1.H"
#include "C1.H"
#include "F2.H"

/* ---- tables */
static unsigned char segmentOverride = 0xFF;	/* the prefix OP_ES to OP_GS, or the segment that is used without one */
#define NO_OVERRIDE	0xFF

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
	0xAC, OP386_SHRD, 0xAD, OP386_SHRD, 0x20, OP_MOV, 0x22, OP_MOV,
	0x21, OP_MOV, 0x23, OP_MOV, 0x24, OP_MOV, 0x26, OP_MOV,
	0xAF, OP_IMUL
};
unsigned char longForms[] = {
	15,
	OP_CBW, OP386_CWDE, OP_CWD, OP386_CDQ, OP_IRET, OP386_IRETD,
	OP186_POPA, OP386_POPAD, OP_POPF, OP386_POPFD, OP186_PUSHA, OP386_PUSHAD,
	OP_PUSHF, OP386_PUSHFD, OP_CMPSW, OP386_CMPSD, OP186_INSW, OP386_INSD,
	OP_LODSW, OP386_LODSD, OP_MOVSW, OP386_MOVSD, OP186_OUTSW, OP386_OUTSD,
	OP_SCASW, OP386_SCASD, OP_STOSW, OP386_STOSD, OP_JCXZ, OP386_JECXZ
};
#define LOW_WORD(r)	(char *)&programRegs.r
#define LOW_BYTE(r)	(char *)&programRegs.r
#define HIGH_BYTE(r)	(char *)&programRegs.r + 1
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

static address nextAt;				/* the next byte to read */

segmentPrefix segmentPrefixes[6] = {
	esText, &programRegs.es,
	ssText, &programRegs.ss,
	csText, &nextAt.segment,
	dsText, &programRegs.ds,
	fsText, &programRegs.fs,
	gsText, &programRegs.gs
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

unsigned char opcodeTable[256] = {
/* 00 */	OP_ADD, OP_ADD, OP_ADD, OP_ADD, OP_ADD, OP_ADD, OP_PUSH, OP_POP,
/* 08 */	OP_OR, OP_OR, OP_OR, OP_OR, OP_OR, OP_OR, OP_PUSH, OP_TWO_BYTES,
/* 10 */	OP_ADC, OP_ADC, OP_ADC, OP_ADC, OP_ADC, OP_ADC, OP_PUSH, OP_POP,
/* 18 */	OP_SBB, OP_SBB, OP_SBB, OP_SBB, OP_SBB, OP_SBB, OP_PUSH, OP_POP,
/* 20 */	OP_AND, OP_AND, OP_AND, OP_AND, OP_AND, OP_AND, OP_ES, OP_DAA,
/* 28 */	OP_SUB, OP_SUB, OP_SUB, OP_SUB, OP_SUB, OP_SUB, OP_CS, OP_DAS,
/* 30 */	OP_XOR, OP_XOR, OP_XOR, OP_XOR, OP_XOR, OP_XOR, OP_SS, OP_AAA,
/* 38 */	OP_CMP, OP_CMP, OP_CMP, OP_CMP, OP_CMP, OP_CMP, OP_DS, OP_AAS,
/* 40 */	OP_INC, OP_INC, OP_INC, OP_INC, OP_INC, OP_INC, OP_INC, OP_INC,
/* 48 */	OP_DEC, OP_DEC, OP_DEC, OP_DEC, OP_DEC, OP_DEC, OP_DEC, OP_DEC,
/* 50 */	OP_PUSH, OP_PUSH, OP_PUSH, OP_PUSH, OP_PUSH, OP_PUSH, OP_PUSH, OP_PUSH,
/* 58 */	OP_POP, OP_POP, OP_POP, OP_POP, OP_POP, OP_POP, OP_POP, OP_POP,
/* 60 */	OP186_PUSHA, OP186_POPA, OP186_BOUND, OP286_ARPL, OP_FS, OP_GS, OP_OPERAND_SIZE, OP_ADDRESS_SIZE,
/* 68 */	OP_PUSH, OP_IMUL, OP_PUSH, OP_IMUL, OP186_INSB, OP186_INSW, OP186_OUTSB, OP186_OUTSW,
/* 70 */	OP_JO, OP_JNO, OP_JB, OP_JNB, OP_JE, OP_JNE, OP_JBE, OP_JA,
/* 78 */	OP_JS, OP_JNS, OP_JP, OP_JNP, OP_JL, OP_JNL, OP_JLE, OP_JG,
/* 80 */	OP_IMMEDIATE, OP_IMMEDIATE, OP_IMMEDIATE, OP_IMMEDIATE, OP_TEST, OP_TEST, OP_XCHG, OP_XCHG,
/* 88 */	OP_MOV, OP_MOV, OP_MOV, OP_MOV, OP_MOV, OP_LEA, OP_MOV, OP_POP,
/* 90 */	OP_NOP, OP_XCHG, OP_XCHG, OP_XCHG, OP_XCHG, OP_XCHG, OP_XCHG, OP_XCHG,
/* 98 */	OP_CBW, OP_CWD, OP_CALL, OP_WAIT, OP_PUSHF, OP_POPF, OP_SAHF, OP_LAHF,
/* A0 */	OP_MOV, OP_MOV, OP_MOV, OP_MOV, OP_MOVSB, OP_MOVSW, OP_CMPSB, OP_CMPSW,
/* A8 */	OP_TEST, OP_TEST, OP_STOSB, OP_STOSW, OP_LODSB, OP_LODSW, OP_SCASB, OP_SCASW,
/* B0 */	OP_MOV, OP_MOV, OP_MOV, OP_MOV, OP_MOV, OP_MOV, OP_MOV, OP_MOV,
/* B8 */	OP_MOV, OP_MOV, OP_MOV, OP_MOV, OP_MOV, OP_MOV, OP_MOV, OP_MOV,
/* C0 */	OP_SHIFT_BY, OP_SHIFT_BY, OP_RET, OP_RET, OP_LES, OP_LDS, OP_MOV, OP_MOV,
/* C8 */	OP186_ENTER, OP186_LEAVE, OP_RETF, OP_RETF, OP_INT3, OP_INT, OP_INTO, OP_IRET,
/* D0 */	OP_SHIFT, OP_SHIFT, OP_SHIFT, OP_SHIFT, OP_AAM, OP_AAD, OP_DB, OP_XLAT,
/* D8 */	OP_ESC, OP_ESC, OP_ESC, OP_ESC, OP_ESC, OP_ESC, OP_ESC, OP_ESC,
/* E0 */	OP_LOOPNZ, OP_LOOPZ, OP_LOOP, OP_JCXZ, OP_IN, OP_IN, OP_OUT, OP_OUT,
/* E8 */	OP_CALL, OP_JMP, OP_JMP, OP_JMP, OP_IN, OP_IN, OP_OUT, OP_OUT,
/* F0 */	OP_LOCK, OP_DB, OP_REPNZ, OP_REP, OP_HLT, OP_CMC, OP_GROUP_F6, OP_GROUP_F6,
/* F8 */	OP_CLC, OP_STC, OP_CLI, OP_STI, OP_CLD, OP_STD, OP_GROUP_FE, OP_GROUP_FE
};

/* the instructions that share an opcode, by the middle bits of the second byte */
#define GROUP_IMMEDIATE	0
#define GROUP_SHIFT	1
#define GROUP_F6	2
#define GROUP_FE	3
static unsigned char groupNames[32] = {
/* 80 to 83 */	OP_ADD, OP_OR, OP_ADC, OP_SBB, OP_AND, OP_SUB, OP_XOR, OP_CMP,
/* C0, D0   */	OP_ROL, OP_ROR, OP_RCL, OP_RCR, OP_SHL, OP_SHR, OP_DW, OP_SAR,
/* F6, F7   */	OP_TEST, OP_DW, OP_NOT, OP_NEG, OP_MUL, OP_IMUL, OP_DIV, OP_IDIV,
/* FE, FF   */	OP_INC, OP_DEC, OP_CALL, OP_CALL, OP_JMP, OP_JMP, OP_PUSH, OP_DW
};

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

/* ---- the instruction that is being taken apart */
static char valueIsPointer;		/* a far pointer is in memory: contentValue shows two words */
static char recordEffects;		/* RECORD_ */
#define RECORD_NOT	0
#define RECORD_CHANGES	1		/* find out what the instruction changes */
#define RECORD_UNKNOWN	2		/* it is one that nobody knows the changes of */
static char mnemonicSeen;		/* there is a prefix in operation already: the name goes behind it */
static int flow;			/* FLOW_ */
static char noString;			/* no text is wanted */
static stepChanges changesOf;		/* what it changes */
static char bad;			/* bytes that could not be read. Nothing asks for it */
static char atJump;			/* JUMP_: only for the instruction at the program counter */
#define JUMP_NOT_HERE	0
#define JUMP_HERE	1
#define JUMP_TAKEN	2		/* it is a jump, and it will be taken: an arrow shows where to */
static char lowRegister;		/* the register in the last three bits of the opcode */
static unsigned char escapeOpcode;	/* of an instruction for the 8087, and its second byte */
static unsigned char fpuModrm;
char contentValue[40];
static int stackBytes;			/* memory that it writes; less than 0 when it takes this off the stack */
static address target;			/* where a jump leads to, or the operand in memory */
static char operation[20];		/* the text: the name, */
static char first[60];			/* and the operands */
static char second[60];
static char reversed;			/* second comes before first */
static char signByte;			/* a constant has one byte, to be extended with its sign */
static char wideData;			/* the operand is not a byte */
static unsigned char firstOpcode;
static address operandAddress;
static char bigAddresses;		/* prefix 67: addresses of 32 bits */
static char bigRegisters;		/* prefix 66: operands of 32 bits */

char far pascal rmText(unsigned char modrm);
char far nextModrmOperand(void);
void far pascal pointerTo(int size);
char far escapeOperands(unsigned char opcode);
int far opcode186(unsigned char opcode);
int far opcode286(unsigned char opcode);
int far opcode486(void);
int far opcode386(void);

/* the instruction has the changes of this kind, CH_ */
void far pascal noteChanges(register int n)
{
	changesOf.changes |= changeTable[n].changes;
	changesOf.segments |= changeTable[n].segments;
	if (recordEffects == RECORD_CHANGES && bigRegisters && changesOf.changes & SR_WORDS) {
		changesOf.changes &= ~SR_SET;
		changesOf.changes |= SR_LONGS;
	}
}

/* the segment register in bits 3 to 5 */
char * far pascal segmentText(register int code)
{
	register int n = REG(code);

	if (recordEffects == RECORD_CHANGES && changesOf.segments & SR_SEGMENT_IN_REG) {
		changesOf.segments = changesOf.segments & ~SR_SEGMENT_IN_REG;
		changesOf.segments |= segmentBits[n];
	}
	return segmentNames[n];
}

/* TO has room for SIZE characters in all */
void far pascal appendTo(register char *to, char *s, register int size)
{
	if (!noString)
		strncat(to, s, size - 1 - strlen(to));
}

/* the name of what is at an address, or 0 */
static char * far symbolName(register address *at)
{
	static char name[81];

	if (nameAddress(at, name, NAME_ANY) == 0)
		return 0;
	strcpy(scratch, name);
	return scratch;
}

void far pascal appendFirst(register char *s)
{
	appendTo(first, s, sizeof(first));
}

void far pascal addName(register char *name)
{
	if (!mnemonicSeen)
		operation[0] = 0;
	appendTo(operation, name, sizeof(operation));
	mnemonicSeen = 0;
}

void far pascal floatMnemonic(register int n)
{
	addName(floatNames[n]);
}

/* "word ptr" */
void far pascal pointerTo(register int size)
{
	appendFirst(sizeNames[size]);
	appendFirst(" ptr");
}

/* a register of the 8087 as an operand */
void far pascal stackRegisterOperand(register char *to)
{
	if (!noString) {
		strcpy(to, "st(0)");
		to[3] = RM(fpuModrm) + '0';
	}
}

void far tbyteModrm(void)
{
	pointerTo(ST_TBYTE);
	rmText(fpuModrm);
}

int far nextByte(void)
{
	register int b = (unsigned char)readByte(&nextAt);

	nextAt.offset++;
	if (memoryMissing)
		bad++;
	return b;
}

static int far nextWord(void)
{
	register int n = readWord(&nextAt);

	nextAt.offset += 2;
	if (memoryMissing)
		bad++;
	return n;
}

void far pascal appendHex(register char *to, unsigned char b)
{
	if (!noString)
		hexByte(to + strlen(to), b);
}

static void near pascal appendHexWord(register char *to, register unsigned n)
{
	if (!noString)
		hexWord(to + strlen(to), n);
}

char * far pascal generalRegisterText(register int n)
{
	if (bigRegisters)
		return longNames[n];
	return registerNames[wideData ? n : n + 8];
}

/* the instruction changes this register, which its second byte names */
void far changesIn(register int n)
{
	if (recordEffects == RECORD_CHANGES && changesOf.changes & SR_IN_REG) {
		changesOf.changes &= ~(SR_IN_REG | SR_SET);
		changesOf.changes |= wideData ? registerBits[n] | (bigRegisters ? SR_LONGS : SR_WORDS) : byteRegisterBits[n];
	}
}

/* the second byte: the first operand is what it addresses, the second one its register */
void far registerOfModrm(void)
{
	register int n;

	changesIn(n = REG(nextModrmOperand()));
	appendTo(second, generalRegisterText(n), sizeof(second));
}

static int near withSign(register unsigned char b)
{
	return b & 0x80 ? b | 0xFF00 : b;
}

/* the constant that is the next of the instruction */
void far pascal valueTo(register char *to)
{
	register int n;

	if (wideData && !signByte) {
		n = nextWord();
		if (bigRegisters)
			appendHexWord(to, nextWord());
		appendHexWord(to, n);
	} else if (signByte)
		appendHexWord(to, withSign(nextByte()));
	else
		appendHex(to, nextByte());
}

void far pascal addChar(register char *to, char c)
{
	if (!noString) {
		to += strlen(to);
		*to++ = c;
		*to = 0;
	}
}

/* what the second byte addresses, with "word ptr" before it when it is memory */
int far pascal sizedOperand(unsigned char modrm)
{
	if ((modrm & MOD) != MOD) {
		pointerTo(wideData ? bigRegisters ? ST_DWORD : ST_WORD : ST_BYTE);
		appendFirst(blankText);
	}
	return rmText(modrm);
}

/* the target of a jump or call that has it as a distance of 16 bits */
void far relativeTarget(void)
{
	address a;
	register char *name;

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

/* ---- the second overlay: the 8087 */
#pragma codeseg DISASM2_TEXT

/* a register of the 8087, after "st" if WITH_TOP, or memory */
static void near pascal floatOperand(char withTop)
{
	register int format;

	if ((fpuModrm & MOD) == MOD) {
		if (withTop) {
			reversed = escapeOpcode & 4;
			appendFirst(sizeNames[ST_STACK]);
			stackRegisterOperand(second);
		} else
			stackRegisterOperand(first);
	} else {
		format = escapeOpcode & 6;
		pointerTo(format == 4 ? ST_QWORD : format == 6 ? ST_WORD : ST_DWORD);
		rmText(fpuModrm);
	}
}

/* one of the instructions without an operand. 0 when there is none with this code */
static char far noOperand(register unsigned char *names, register unsigned char *effects)
{
	char n;
	char which;

	which = RM(fpuModrm);
	if ((n = names[which]) != 0)
		floatMnemonic(n);
	if (recordEffects == RECORD_CHANGES) {
		noteChanges(effects[which]);
		if (changesOf.changes & SR_IN_REG) {
			changesOf.changes &= ~(SR_IN_REG | SR_SET);
			changesOf.changes |= registerBits[n];	/* bug: N is the instruction, not a register. No table
								   that comes here has SR_IN_REG, so this never runs */
		}
	}
	return n;
}

/* an instruction for the 8087: the rest of it, its name and operands. 0 when there is none with this code */
char far escapeOperands(unsigned char opcode)
{
	static unsigned char namesD9E0[8] = {
	F87_FCHS, F87_FABS, F87_NONE, F87_NONE,
	F87_FTST, F87_FXAM, F87_NONE, F87_NONE
	};
	static unsigned char namesD9E8[8] = {
	F87_FLD1, F87_FLDL2T, F87_FLDL2E, F87_FLDPI,
	F87_FLDLG2, F87_FLDLN2, F87_FLDZ, F87_NONE
	};
	static unsigned char namesD9F0[8] = {
	F87_F2XM1, F87_FYL2X, F87_FPTAN, F87_FPATAN,
	F87_FXTRACT, F87_FPREM1, F87_FDECSTP, F87_FINCSTP
	};
	static unsigned char namesD9F8[8] = {
	F87_FPREM, F87_FYL2XP1, F87_FSQRT, F87_FSINCOS,
	F87_FRNDINT, F87_FSCALE, F87_FSIN, F87_FCOS
	};
	static unsigned char namesDBE0[8] = {
	F87_FENI, F87_FDISI, F87_FCLEX, F87_FINIT,
	F87_FSETPM, F87_NONE, F87_NONE, F87_NONE
	};
	unsigned char n;
	unsigned char index;

	reversed = 0;
	escapeOpcode = opcode;
	fpuModrm = nextByte();
	index = FLOAT_INDEX(escapeOpcode, fpuModrm);
	n = floatTable[index];
	if (recordEffects == RECORD_CHANGES)
		noteChanges(floatChanges[index]);
	stackBytes = 10;
	switch (n) {
	case F87_FLDCW:
	case F87_FSTCW:
	case F87_FSTSW:
		stackBytes = 2;
		if (index == FLOAT_INDEX(0xDF, 0xE0)) {
			appendFirst(axText);
			break;
		}
		pointerTo(ST_WORD);		/* bug: it goes on into the next case, so 14 bytes are recorded and not 2 */
	case F87_FLDENV:
	case F87_FSTENV:
		stackBytes = 14;
		rmText(fpuModrm);
		break;
	case F87_FRSTOR:
	case F87_FSAVE:
		stackBytes = 94;
		rmText(fpuModrm);
		break;
	case F87_FLD:
	case F87_FSTP:
		if (index == FLOAT_INDEX(0xDB, 0x28) || index == FLOAT_INDEX(0xDB, 0x38)) {
			tbyteModrm();
			break;
		}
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
			escapeOpcode = escapeOpcode & ~2;	/* 64 bits, not 16 */
			floatOperand(1);
			break;
		}
		floatOperand(1);
		break;
	case F87_FBLD:
	case F87_FBSTP:
		tbyteModrm();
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
		return noOperand(namesD9E0, changesD9E0);
	case F87_D9E8:
		return noOperand(namesD9E8, changesD9E8);
	case F87_D9F0:
		return noOperand(namesD9F0, changesD9F0);
	case F87_D9F8:
		return noOperand(namesD9F8, changesD9F8);
	case F87_DBE0:
		return noOperand(namesDBE0, changesDBE0);
	default:
		return 0;
	case F87_FNOP:
	case F87_FUCOMPP:
		break;
	}
	floatMnemonic(n);
	return 1;
}

/* ---- the third overlay: what came with the processors after the 8086. The functions give 0 when there is no such
   instruction */
#pragma codeseg DISASM3_TEXT

/* the name of an instruction of names186[] or names286[] */
static void near pascal addNewName(register int n, register char **names)
{
	addName(names[n - (names == names186 ? FIRST_186 : FIRST_286)]);
}

int far opcode186(unsigned char opcode)
{
	addNewName(opcodeTable[opcode] == OP_PUSH ? OP186_PUSH : opcodeTable[opcode], names186);
	switch (opcodeTable[opcode]) {
	case OP_PUSH:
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

/* ARPL, and those with 0F and 00, 01, 02, 03, 05 or 06: instructions for the protected mode */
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
	register int n;

	switch (opcodeTable[opcode]) {
	case OP286_ARPL:
		n = OP286_ARPL;
		wideData = 1;
		registerOfModrm();
		if (recordEffects == RECORD_CHANGES)
			noteChanges(arplChanges[0]);
		break;
	default:
		if (recordEffects == RECORD_CHANGES)
			recordEffects = RECORD_UNKNOWN;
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
	}
	addNewName(n, names286);
	return 1;
}

int far opcode486(void)
{
	unsigned char code;
	register unsigned n;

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
	if (recordEffects == RECORD_CHANGES)
		noteChanges(changes486[n - FIRST_486]);	/* bug: the table has three entries, for BSWAP, XADD and CMPXCHG */
	addName(names486[n - FIRST_486]);
	return 1;
}

int far opcode386(void)
{
	unsigned char code;
	char wasBig;
	register unsigned n;
	register int reg;

	code = nextByte();
	{						/* match: the array is laid out behind the variables of the function */
		char *special[] = { "cr", "dr", noText, noText, "tr" };	/* by bits 0 and 2 */

		if ((code & 0xF0) == 0x80) {
			addName(instructionNames[(code & 0xF) + OP_JO]);
			flow = FLOW_CONDITIONAL;
			relativeTarget();
		} else if ((code & 0xF6) == 0xA0) {
			addName(instructionNames[code & 1 ? OP_POP : OP_PUSH]);
			appendFirst(segmentText(code));
			if (recordEffects == RECORD_CHANGES) {
				stackBytes = code & 1 ? -2 : 2;
				noteChanges(segmentChanges[((code & 8) >> 2) + (code & 1)]);
			}
			return 1;
		} else {
			if ((n = lookUp(secondOpcodes, code)) == 0xFFFF) {
				nextAt.offset--;
				return 0;
			}
			if (recordEffects == RECORD_CHANGES)
				noteChanges(changes386[n - FIRST_386]);	/* bug: for OP_MOV and OP_IMUL this is before the table */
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
			case OP_IMUL:
				reversed++;
				registerOfModrm();
				addName(instructionNames[OP_IMUL]);
				return 1;
			case OP_MOV:
				reversed = code & 2;
				appendTo(second, special[code & 5], sizeof(second));
				code = nextByte();
				appendFirst(longNames[RM(code)]);
				addChar(second, REG(code) + '0');
				addName(instructionNames[OP_MOV]);
				return 1;
			case OP386_MOVSX:
			case OP386_MOVZX:
				reversed = 1;
				wideData = code & 1;
				wasBig = bigRegisters;
				bigRegisters = 0;
				code = nextByte();
				reg = REG(sizedOperand(code));
				wideData = 1;
				bigRegisters = wasBig;
				appendTo(second, generalRegisterText(reg), sizeof(second));
				changesIn(reg);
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

/* ---- the first overlay again */
#pragma codeseg

/* the text of the segment that the operand is in; operandAddress gets the segment */
static char * far operandSegment(void)
{
	static unsigned char prefixes[] = {
		6,
		OP_ES, SP_ES, OP_SS, SP_SS, OP_CS, SP_CS, OP_DS, SP_DS, OP_FS, SP_FS, OP_GS, SP_GS
	};
	register segmentPrefix *p = &segmentPrefixes[lookUp(prefixes, segmentOverride)];

	operandAddress.segment = *p->segment;
	return p->text;
}

/* "db" and the byte, for what is no instruction */
static void near pascal unknownOpcode(char opcode)
{
	addName(instructionNames[OP_DB]);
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
	register char *name;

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

static int far registerValue(register char n, register char isWord)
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
		OP_IMMEDIATE, GROUP_IMMEDIATE, OP_SHIFT_BY, GROUP_SHIFT, OP_SHIFT, GROUP_SHIFT, OP_GROUP_F6, GROUP_F6,
		OP_GROUP_FE, GROUP_FE
	};
	unsigned char modrm;
	unsigned char n;
	register int group, index;

	modrm = nextByte();
	group = lookUp(groups, opcodeTable[opcode]);
	if (recordEffects == RECORD_CHANGES && group > GROUP_SHIFT) {
		index = ((group - GROUP_F6) * 2 + (opcode - (group == GROUP_F6 ? 0xF6 : 0xFE))) << 3 | REG(modrm);
		noteChanges(groupChanges[index]);
	}
	addName(instructionNames[n = groupNames[group << 3 | REG(modrm)]]);
	switch (n) {
	case OP_ADC:
	case OP_ADD:
	case OP_AND:
	case OP_CMP:
	case OP_OR:
	case OP_SBB:
	case OP_SUB:
	case OP_TEST:
	case OP_XOR:
		sizedOperand(modrm);
		if (firstOpcode & 4)
			signByte = 0;
constant:
		valueTo(second);
		break;
	case OP_NOT:
	case OP_RCL:
	case OP_RCR:
	case OP_ROL:
	case OP_ROR:
	case OP_SAR:
	case OP_SHL:
	case OP_SHR:
		sizedOperand(modrm);
		if (n == OP_NOT)
			break;
		if (opcodeTable[opcode] == OP_SHIFT_BY) {
			wideData = 0;
			goto constant;
		}
		appendTo(second, firstOpcode & 2 ? clText : "1", sizeof(second));
		break;
	case OP_CALL:
		stackBytes = 2;
	case OP_JMP:
		if (firstOpcode == 0xFF) {
			if (n == OP_CALL)
				flow = FLOW_CALL | FLOW_INDIRECT;
			else {
				flow = FLOW_JUMP | FLOW_INDIRECT;
				atJump++;
			}
			if (modrm & 8) {
				if (recordEffects == RECORD_CHANGES && n == OP_CALL)
					stackBytes += 2;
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
				target.segment = modrm & 8 ? readWord(&a) : programRegs.cs;
			} else if (atJump == JUMP_TAKEN) {
				target.segment = programRegs.cs;
				target.offset = registerValue(RM(modrm), 1);
			}
			break;
		}
	case OP_DW:
		nextAt.offset--;
		unknownOpcode(firstOpcode);
		break;
	case OP_PUSH:
		stackBytes = bigRegisters ? 4 : 2;
		sizedOperand(modrm);
		break;
	case OP_DEC:
	case OP_INC:
		sizedOperand(modrm);
		break;
	case OP_DIV:
	case OP_IDIV:
	case OP_IMUL:
	case OP_MUL:
	case OP_NEG:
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
	register char *at;
	register int n;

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
		if (first[0]) {			/* bug: N lacks the blanks here, so the text may get longer than SIZE */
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
static void near pascal defaultSegment(register int prefix)
{
	if (segmentOverride == NO_OVERRIDE)
		segmentOverride = prefix;
}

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
	address a;
	register int high;
	char *name;

	switch (segmentOverride) {
	case OP_ES:
		a.segment = programRegs.es;
		break;
	case OP_SS:
		a.segment = programRegs.ss;
		break;
	case OP_CS:
		a.segment = programRegs.cs;
		break;
	case OP_FS:
		a.segment = programRegs.fs;
		break;
	case OP_GS:
		a.segment = programRegs.gs;
		break;
	default:
		a.segment = programRegs.ds;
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
	defaultSegment(OP_DS);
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
	static char segments[8] = { OP_DS, OP_DS, OP_SS, OP_SS, OP_DS, OP_DS, OP_SS, OP_DS };

	if (wideData && bigRegisters)			/* bug: this is right for addresses of 32 bits, not for operands. */
		defaultSegment(rm == BP ? OP_SS : OP_DS);	/* Here 5 is [di], and [bp+...] gets ds: */
	defaultSegment(segments[rm]);
	operandAddress.offset += WORD_REGISTER(base[rm]);
	if (rm <= 3)
		operandAddress.offset += WORD_REGISTER(index[rm]);
}

/* the same for an address of 32 bits, of which only the low word counts */
static void near pascal addLongRegister(char n)
{
	static char segments[8] = { OP_DS, OP_DS, OP_DS, OP_DS, OP_SS, OP_SS, OP_DS, OP_DS };

	defaultSegment(segments[n]);
	operandAddress.offset += WORD_REGISTER(n);
}

/* the number that is added to the registers of an address, with its sign */
static void near pascal displacement(register char *to, char isWord)
{
	long n;

	n = isWord ? nextWord() : withSign(nextByte());
	if (bigAddresses && isWord)
		n = (n & 0xFFFF) + ((long)nextWord() << 16);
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

static void near appendLowRegister(void)
{
	appendFirst(generalRegisterText(lowRegister));
}

/* The instruction at AT as text, which has room for SIZE characters. Gives the bytes it has. With TO = 0 only the variables
   are set. With size = 0 there is no text either, but contentValue is */
int far pascal disassemble(register address *at, char *to, register int size)
{
	static char emulated[4] = { SP_ES, SP_CS, SP_SS, SP_DS };	/* the prefix, by the first bits of the byte */
	unsigned char opcode;
	unsigned char n;
	int i;
	int longForm;

	valueIsPointer = noString = to == 0;
	flow = FLOW_NEXT;
	bigAddresses = bigRegisters = 0;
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
	if (recordEffects == RECORD_CHANGES)
		noteChanges(opcodeChanges[opcode]);
	if ((bigRegisters || (bigAddresses && n == OP_JCXZ)) && (longForm = lookUp(longForms, n)) != -1) {
		n = longForm;
		addName(names386[n - FIRST_386]);
		if (n == OP386_JECXZ)
			n = OP_JCXZ;
	} else if (n < OP_ADDRESS_SIZE)
		addName(instructionNames[n]);
	wideData = opcode & 1;
	reversed = 0;
	signByte = opcode & 2;
	lowRegister = opcode & 7;
	switch (n) {
	case OP_IMUL:				/* with a constant */
		i = (opcode & 2) == 0;
		opcode = nextByte();
		reversed = 1;
		if ((opcode & MOD) == MOD && REG(opcode) == RM(opcode))
			appendTo(second, generalRegisterText(RM(opcode)), sizeof(second));
		else {
			nextAt.offset--;
			registerOfModrm();
			appendFirst(commaText);
		}
		wideData = i;
		valueTo(first);
		break;
	case OP_DEC:
	case OP_INC:
		wideData = 1;
		appendLowRegister();
		break;
	case OP_XCHG:
		if (opcode & 0x10) {
			wideData = 1;
			appendFirst(generalRegisterText(lowRegister));
			appendTo(second, generalRegisterText(AX), sizeof(second));
		} else
			registerOfModrm();
		break;
	case OP_MOV:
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
	case OP_PUSH:
		stackBytes = bigRegisters ? 4 : 2;
		if (opcode == 0x68 || opcode == 0x6A) {
			if (!opcode186(opcode))
				unknownOpcode(opcode);
			break;
		}		/* bug: it goes on into the next case, and stackBytes is less than 0 at the end, as for POP */
	case OP_POP:
		if (opcode & 0x80)
			sizedOperand(nextByte());
		else if (opcode & 0x40) {
			wideData = 1;
			appendLowRegister();
		} else
			appendFirst(segmentText(opcode));
		stackBytes = bigRegisters ? -4 : -2;
		break;
	case OP_ESC:
		if (_8087)
			;
		if (escapeOperands(opcode))
			break;
		appendHex(second, RM(opcode) << 3 | REG(nextModrmOperand()));
		reversed = 1;
		break;
	case OP_ADC:
	case OP_ADD:
	case OP_AND:
	case OP_CMP:
	case OP_OR:
	case OP_SBB:
	case OP_SUB:
	case OP_TEST:
	case OP_XOR:
		reversed = opcode & 2;
		if (n == OP_TEST)
			opcode = ~opcode;		/* its opcodes are 84, 85, A8 and A9 */
		if (opcode & 4) {
			appendFirst(generalRegisterText(AX));
			valueTo(second);
		} else
			registerOfModrm();
		break;
	case OP_IN:
		reversed = 1;
	case OP_OUT:
		if (opcode & 8)
			appendFirst(dxText);
		else
			appendHex(first, nextByte());
		appendTo(second, generalRegisterText(AX), sizeof(second));
		break;
	case OP_CALL:
	case OP_JMP:
		if (n == OP_CALL) {
			stackBytes = 2;
			flow = FLOW_CALL;
		} else {
			flow = FLOW_JUMP;
			atJump++;
		}
		if (opcode & 2) {
			int high;
			char *name;
			address a;

			if (opcode & 1)				/* EB */
				goto byDistance;
			target.offset = nextWord();
			if (bigRegisters)
				high = nextWord();
			target.segment = nextWord();
			if (recordEffects == RECORD_CHANGES)
				stackBytes += 2;
			if (!noString) {
				a = target;
				behindStub(&a, flow);
				if ((name = symbolName(&a)) != 0) {
					appendFirst(farPrefix);
					appendFirst(name);
				} else {
					appendHexWord(first, target.segment);
					addChar(first, ':');
					if (bigAddresses)	/* bug: high was read if bigRegisters */
						appendHexWord(first, high);
					appendHexWord(first, target.offset);
				}
			}
		} else
			relativeTarget();
		break;
	case OP_JCXZ:
	case OP_JO:
	case OP_JNO:
	case OP_JB:
	case OP_JNB:
	case OP_JE:
	case OP_JNE:
	case OP_JBE:
	case OP_JA:
	case OP_JS:
	case OP_JNS:
	case OP_JP:
	case OP_JNP:
	case OP_JL:
	case OP_JNL:
	case OP_JLE:
	case OP_JG:
	case OP_LOOP:
	case OP_LOOPNZ:
	case OP_LOOPZ:
		if (atJump)
			switch (opcodeTable[opcode]) {
			case OP_LOOP:
			case OP_LOOPNZ:
			case OP_LOOPZ:
				if (REG16(ecx) == 1)
					break;
				if (opcodeTable[opcode] == OP_LOOPZ) {
					if (FLAGS16 & FLAG_ZERO)
						atJump++;
				} else if (opcodeTable[opcode] == OP_LOOPNZ) {
					if (!(FLAGS16 & FLAG_ZERO))
						atJump++;
				} else
					atJump++;
				break;
			case OP_JCXZ:
				if (REG16(ecx) == 0)
					atJump++;
				break;
			case OP_JE:
				if (FLAGS16 & FLAG_ZERO)
					atJump++;
				break;
			case OP_JLE:
				if (FLAGS16 & FLAG_ZERO) {
					atJump++;
					break;
				}
			case OP_JL:
				if (CONDITION.sign != CONDITION.overflow)
					atJump++;
				break;
			case OP_JBE:
				if (FLAGS16 & FLAG_ZERO) {
					atJump++;
					break;
				}
			case OP_JB:
				if (FLAGS16 & FLAG_CARRY)
					atJump++;
				break;
			case OP_JP:
				if (FLAGS16 & FLAG_PARITY)
					atJump++;
				break;
			case OP_JO:
				if (FLAGS16 & FLAG_OVERFLOW)
					atJump++;
				break;
			case OP_JS:
				if (FLAGS16 & FLAG_SIGN)
					atJump++;
				break;
			case OP_JNE:
				if (!(FLAGS16 & FLAG_ZERO))
					atJump++;
				break;
			case OP_JNL:
				if (CONDITION.sign == CONDITION.overflow)
					atJump++;
				break;
			case OP_JG:
				if (CONDITION.sign == CONDITION.overflow && !(FLAGS16 & FLAG_ZERO))
					atJump++;
				break;
			case OP_JNB:
				if (!(FLAGS16 & FLAG_CARRY))
					atJump++;
				break;
			case OP_JA:
				if (!(FLAGS16 & FLAG_CARRY) && !(FLAGS16 & FLAG_ZERO))
					atJump++;
				break;
			case OP_JNP:
				if (!(FLAGS16 & FLAG_PARITY))
					atJump++;
				break;
			case OP_JNO:
				if (!(FLAGS16 & FLAG_OVERFLOW))
					atJump++;
				break;
			case OP_JNS:
				if (!(FLAGS16 & FLAG_SIGN))
					atJump++;
				break;
			}
		flow = FLOW_CONDITIONAL;
byDistance:
		shortTarget();
		break;
	case OP_IRET:
		stackBytes = -4;			/* bug: it takes 6 bytes */
		break;
	case OP_RET:
	case OP_RETF:
		if (n == OP_RETF)
			stackBytes = -4;
		else
			stackBytes = -2;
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
		if (n == OP186_PUSHA)
			stackBytes = 16;
		else if (n == OP186_POPA)
			stackBytes = -16;
		if (!opcode186(opcode))
			unknownOpcode(opcode);
		break;
	case OP_TWO_BYTES:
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
	case OP_DB:
		unknownOpcode(opcode);
		break;
	case OP_INT3:
		stackBytes = 6;
		appendHex(first, 3);
		break;
	case OP_INT:
		stackBytes = 6;
		flow = FLOW_INT;
		i = nextByte();
		if (i >= 0x34 && i <= 0x3D) {		/* the 8087's emulator */
			unsigned char modrm;

			if (i == 0x3D) {
				floatMnemonic(F87_FWAIT);
				break;
			}
			if (i == 0x3C) {
				modrm = nextByte();
				i = RM(modrm);
				if ((modrm >>= 6) == 3)
					modrm = 0;
				segmentOverride = opcodeTable[emulated[modrm] * 8 + 0x26];	/* the prefix that it stands for */
				appendFirst(segmentPrefixes[modrm].text);
			} else
				i -= 0x34;
			escapeOperands(i);
		} else {
			appendHex(first, i);
			i *= 4;
			target.offset = wordAt(0, i);
			target.segment = wordAt(0, i + 2);
		}
		break;
	case OP_SHIFT_BY:
	case OP_GROUP_FE:
	case OP_GROUP_F6:
	case OP_SHIFT:
	case OP_IMMEDIATE:
		groupInstruction(opcode);
		break;
	case OP_LDS:
	case OP_LEA:
	case OP_LES:
		wideData = 1;
		registerOfModrm();
		reversed = 1;
		break;
	case OP_LOCK:
	case OP_REPNZ:
	case OP_REP:
		strcat(operation, blankText);
		mnemonicSeen++;
		goto again;
	case OP_ES:
	case OP_SS:
	case OP_CS:
	case OP_DS:
	case OP_FS:
	case OP_GS:
		segmentOverride = n;
		first[0] = 0;
		appendFirst(operation);
		goto newName;
	case OP_OPERAND_SIZE:
		bigRegisters++;
		goto again;
	case OP_ADDRESS_SIZE:
		bigAddresses++;
		goto again;
	case OP_AAD:
	case OP_AAM:
		if (nextByte() == 10)
			break;
		changesOf.changes = 0;
		changesOf.segments = 0;
		nextAt.offset--;
		n = OP_DB;
		unknownOpcode(opcode);
		break;
	case OP_STOSW:
		stackBytes = 1;
	case OP_STOSB:
		stackBytes++;
		operandAddress.segment = programRegs.es;
		operandAddress.offset = REG16(edi);
	case OP_SCASB:
	case OP_SCASW:
		flow = FLOW_ES;
		break;
	case OP_LODSB:
	case OP_LODSW:
		flow = FLOW_DS;
		break;
	case OP_MOVSW:
		stackBytes = 1;
	case OP_MOVSB:
		stackBytes++;
		operandAddress.segment = programRegs.es;
		operandAddress.offset = REG16(edi);
	case OP_CMPSB:
	case OP_CMPSW:
		flow = FLOW_DS_ES;
		break;
	case OP_XLAT:
		wideData = 0;
		defaultSegment(OP_DS);
		operandAddress.offset = REG16(ebx) + *(unsigned char *)&programRegs.eax;
		break;
	}
	if (!noString) {
		if (segmentOverride != NO_OVERRIDE) {
			strcpy(contentValue, operandSegment());
			appendHexWord(contentValue, operandAddress.offset);
			strcat(contentValue, " = ");
			if (wideData) {
				if (valueIsPointer || bigRegisters)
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
		if (segmentOverride == OP_ES)
			flow = FLOW_ES;
		else if (segmentOverride == OP_DS)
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
	char mod;
	unsigned char sib;
	char scale, index, hasBase, base;
	register unsigned scaled;

	mod = modrm >> 6;
	rm = RM(modrm);
	if (bigAddresses) {
		if (mod != 3 && rm == 4) {			/* another byte: base + scale * index */
			sib = nextByte();
			scale = sib >> 6;
			index = REG(sib);
			hasBase = 0;
			base = -1;
			scaled = 0;
			rm = RM(sib);
			openAddress();
			if (rm != 5 || mod != 0) {
				base = rm;
				appendFirst(longNames[rm]);
				hasBase++;
			}
			if (index != 4) {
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
			else if (mod == 2 || (mod == 0 && rm == 5))
				displacement(first, 1);
			closeAddress();
			addLongRegister(base);
			operandAddress.offset += scaled;
		} else
			switch (mod) {
			case 0:
				if (rm == 5)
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
				target.segment = programRegs.cs;
				if (recordEffects == RECORD_CHANGES && changesOf.changes & SR_IN_RM) {
					changesOf.changes &= ~(SR_IN_RM | SR_SET);
					changesOf.changes |= wideData ?
						registerBits[rm] | (bigRegisters ? SR_LONGS : SR_WORDS) : byteRegisterBits[rm];
				}
				return modrm;
			}
	} else
		switch (mod) {
		case 0:
			if (rm == 6)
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
			target.segment = programRegs.cs;
			if (recordEffects == RECORD_CHANGES && changesOf.changes & SR_IN_RM) {
				changesOf.changes &= ~(SR_IN_RM | SR_SET);
				changesOf.changes |= wideData ?
					registerBits[rm] | (bigRegisters ? SR_LONGS : SR_WORDS) : byteRegisterBits[rm];
			}
			return modrm;
		}
	operandSegment();
	target.offset = operandAddress.offset;
	target.segment = operandAddress.segment;
	if (recordEffects == RECORD_CHANGES && changesOf.changes & SR_IN_RM) {
		changesOf.changes &= ~SR_IN_RM;
		changesOf.segments = changesOf.segments | SR_MEMORY;
	}
	return modrm;
}

char far nextModrmOperand(void)
{
	return rmText(nextByte());
}

int far pascal targetOf(register address *a)
{
	char kind;

	disassemble(a, 0, 0);
	*a = target;
	kind = flow & FLOW_KIND;
	return kind >= FLOW_JUMP && kind <= FLOW_INT;
}

int far findFlow(register address *a, register int *to)
{
	int length;

	length = disassemble(a, 0, 0);
	*to = flow;
	*a = target;
	behindStub(a, flow);
	return length;
}

void far saveStep(void)
{
	address at;

	at = programCounter;
	recordEffects = RECORD_CHANGES;
	stackBytes = 0;
	changesOf.changes = 0;
	changesOf.segments = 0;
	at.offset += disassemble(&at, 0, 0);
	if (changesOf.segments & SR_SS)
		disassemble(&at, 0, 0);
	if (recordEffects == RECORD_UNKNOWN)
		clearHistory(0);
	else {
		if (stackBytes == 0) {
			if (wideData)
				stackBytes = bigRegisters ? 4 : 2;
			else
				stackBytes = 1;
		}
		logStep(&changesOf, &operandAddress, stackBytes);
	}
	recordEffects = RECORD_NOT;
}

int far pascal isCallTarget(register address *a)
{
	int length;

	length = disassemble(a, 0, 0);
	*a = target;
	if ((flow & FLOW_KIND) == FLOW_CALL)
		return length;
	return 0;
}
