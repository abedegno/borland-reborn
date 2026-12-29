/* F2.H: package F2: the disassembler (DISASM.C, which is ovr094, ovr095 and ovr096), and its tables of instructions, which the
   assembler uses, too. Include it after TD.H, E1.H and C1.H */
#ifndef F2_H
#define F2_H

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

extern char *instructionNames[];	/* 12CCh: OP_. This table and the next ones end with 0 */
extern char *names186[];		/* 1159h: OP186_, less FIRST_186 */
extern char *names286[];		/* 116Fh */
extern char *names386[];		/* 1193h */
extern char *names486[];		/* 11EDh: the 0 behind it is the first entry of floatNames[] */
extern char *floatNames[];		/* 11F9h: F87_; the first one is 0 */
extern unsigned char opcodeTable[256];	/* 13B2h: OP_ or OP186_ for the first byte of an instruction */
extern unsigned char floatTable[128];	/* 14D2h: F87_, see FLOAT_INDEX */
extern unsigned char secondOpcodes[];	/* 10C7h: pairs for lookUp(): the byte behind 0F, and OP386_ */
extern unsigned char groupNames[32];	/* 14B2h: INS_ by the opcode's group and the middle bits of the second byte */
extern unsigned char namesD9E0[8], namesD9E8[8], namesD9F0[8], namesD9F8[8], namesDBE0[8];	/* 1552h: F87_ */
extern unsigned char longForms[];	/* 111Ah: pairs: an instruction, and what it is with 32 bits */

/* the place of an escape in floatTable[]: opcode D8 to DF, and the second byte */
#define FLOAT_REGISTER	0x40		/* the operand is not in memory */
#define FLOAT_INDEX(opcode, modrm) \
	(((opcode) & 7) << 3 | ((modrm) >> 3 & 7) + (((modrm) & MOD) == MOD ? FLOAT_REGISTER : 0))

/* ---- the second byte of many instructions: how the operand is addressed */
#define MOD		0xC0		/* all of these bits: the operand is a register */
#define REG(modrm)	(((modrm) >> 3) & 7)
#define RM(modrm)	((modrm) & 7)

/* ---- prefixes for a segment: also in the interrupts of the 8087's emulator */
typedef struct {
	char *text;			/* "es:" */
	unsigned *segment;		/* where its value is */
} segmentPrefix;
extern segmentPrefix segmentPrefixes[6];	/* 12B4h: SP_. For cs: it is that of the instruction */
#define SP_ES		0
#define SP_SS		1
#define SP_CS		2
#define SP_DS		3
#define SP_FS		4
#define SP_GS		5

/* ---- the program's registers by the numbers that the processor gives them */
extern char *wordRegisters[8];		/* 1139h: AX, CX, DX, BX, SP, BP, SI, DI; EAX to EDI begin there, too */
extern char *byteRegisters[8];		/* 1149h: AL, CL, DL, BL, AH, CH, DH, BH */

/* ---- names of registers and sizes, which lie among the texts that many files use */
extern char *registerNames[16];		/* 598Fh: "ax" to "di", and from 8 on "al" to "bh" */
extern char *longNames[8];		/* 59DFh: "eax" to "edi" */
extern char *segmentNames[6];		/* 59B1h: es, cs, ss, ds, fs, gs */
extern char *sizeNames[];		/* 5146h: ST_ */
#define ST_STACK	0		/* "st" */
#define ST_BYTE		1
#define ST_WORD		2
#define ST_DWORD	3
#define ST_QWORD	4
#define ST_TBYTE	5
extern char axText[], bxText[], bpText[], siText[], diText[], clText[], dxText[];	/* 595Ch to 5989h */
extern char plusText[], colonText[], commaText[], closeText[];	/* 5B55h, 5B45h, 5B47h, 5B4Bh */
extern char notText[], divText[], andText[], shlText[], shrText[], orText[], xorText[], inText[];	/* 587Eh to 5899h:
				   they are operators of Pascal, too */
extern char noText[];			/* 5736h: "" */

/* ---- the execution history: what an instruction changes, so that it can be taken back. ovr108 keeps the old contents and
   UNDOSTEP.C writes them back */
#ifndef SR_SET				/* C3.H has these, too */
typedef struct {
	unsigned changes;		/* SR_. The low byte has a bit for each register of the set in SR_SET */
	unsigned char segments;		/* a bit for each segment register, of segmentBits[], and more */
} stepChanges;
#define SR_SET		0x700		/* which registers they are: */
#define SR_FPU		0		/* ST(0) to ST(7) */
#define SR_WORDS	0x100
#define SR_LONGS	0x200		/* EAX to EDI */
#define SR_LOW_BYTES	0x500		/* AL, CL, DL, BL */
#define SR_HIGH_BYTES	0x600		/* AH, CH, DH, BH */
#define SR_FLAGS	0x800
#define SR_FPU_STATE	0x1000
#define SR_TWO_BLOCKS	0x2000		/* two places in memory: the top of the stack, and what the operand addresses */
#define SR_MEMORY	0x80		/* in segments */
void far logStep(stepChanges *what, address *to, int n);	/* HISTORY.C: writes a record. TO is the memory that the
								   instruction writes, N its bytes */
void far pascal clearHistory(int show);
extern char *fpuRegisters[];		/* 35FFh: ST(0) to ST(7) in savedFpu */
extern char *segmentRegisters[];	/* 360Fh: ES, CS, SS, DS, FS, GS in programRegs */
extern unsigned char registerBits[];	/* 361Bh: 1, 2, 4 ... C3.H has it as char, but DISASM.C shows that it is not */
extern char segmentBits[];		/* 3633h */
#endif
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

/* The tables of the changes lie at 32E0h to 3638h of DGROUP, far from those of DISASM.C and between the data of other
   files. So they come from a source of their own, or of a file that was not found yet. That source has them when it
   defines CHANGE_TABLES before it includes this */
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

#ifdef CHANGE_TABLES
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
#define FPU_REGISTER(n)	&savedFpu.state[14 + 10 * (n)]
char *fpuRegisters[8] = {
	FPU_REGISTER(0), FPU_REGISTER(1), FPU_REGISTER(2), FPU_REGISTER(3),
	FPU_REGISTER(4), FPU_REGISTER(5), FPU_REGISTER(6), FPU_REGISTER(7)
};
char *segmentRegisters[6] = {
	(char *)&programRegs.es, (char *)&programRegs.cs, (char *)&programRegs.ss,
	(char *)&programRegs.ds, (char *)&programRegs.fs, (char *)&programRegs.gs
};
unsigned char registerBits[8] = { SR_AX, SR_CX, SR_DX, SR_BX, SR_SP, SR_BP, SR_SI, SR_DI };
unsigned byteRegisterBits[8] = {
	SR_LOW_BYTES | SR_REG(0), SR_LOW_BYTES | SR_REG(1), SR_LOW_BYTES | SR_REG(2), SR_LOW_BYTES | SR_REG(3),
	SR_HIGH_BYTES | SR_REG(0), SR_HIGH_BYTES | SR_REG(1), SR_HIGH_BYTES | SR_REG(2), SR_HIGH_BYTES | SR_REG(3)
};
char segmentBits[6] = { SR_ES, SR_CS, SR_SS, SR_DS, SR_FS, SR_GS };
#endif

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
#define CONDITION	(*(struct conditionFlags *)&programRegs.flags)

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
int far findFlow(address *a, int *flow);	/* the same with FLOW_; gives the length */
int far pascal isCallTarget(address *a);	/* the length of a call, or 0; A is its target then */
void far saveStep(void);			/* writes the instruction at programCounter into the execution history */
extern char contentValue[40];			/* 885Eh: "ds:1234 = 5678", an operand in memory and what is there */

/* ---- of other packages */
void far pascal behindStub(address *at, int flow);	/* ovr152: from the stub of an overlaid function to its code */
int far pascal lookUp(unsigned char *pairs, unsigned char key);	/* seg022_0253: how many, and pairs of a key and a value;
								   -1 when it is not there */
void far pascal hexByte(char *to, char c);		/* seg022_01E2 */
void far pascal hexWord(char *to, unsigned n);			/* seg022_0214 */
int far pascal wordAt(unsigned segment, unsigned offset);	/* seg022_002C: of the program's memory. As in A4.H */
extern int memoryMissing;		/* 79DEh: memory that was asked for is not there (inferred): the CPU window shows ?? */
#endif
