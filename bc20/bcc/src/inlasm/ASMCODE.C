/* target: ovr142_C84UNIT */
/* Role: code-byte emitter and inline-asm instruction encoder. Entry points: OBJ_PUT_CODE_BYTE,
   EMIT_CODE_WORD, OBJ_DEFINE_LABEL, OBJ_ADD_JUMP, OBJ_THIS_ADJUST_THUNK, OBJ_OPEN_OUTPUT,
   OBJ_SWITCH_JUMP, OBJ_LOAD_SWITCH_TABLE (+5 more). Map of all sources:
   docs/SOURCE-MAP.md. */
/* opts: -mm -y -G -O -Z -p -Y -B -TjNOSMART -Tm2 */
#include <dos.h>
#include "BUILD.H"
#include "DATA.H"
#include "OPCODE.H"
#include "OMF.H"
#include "SYMCLASS.H"
#include "MSG.H"
#include "FIELDS.H"
#include "VERSION.H"

/* Overview: the machine-code side of instruction output, used when BCC writes an object
   file directly. The code generator (EMITINSN.C) and the inline assembler describe each
   instruction the same way: an opcode number (an index into OPCODE_DESCRIPTOR_TABLE)
   and two operand records, FIRST_ASM_OPERAND (LEFT) and SECOND_ASM_OPERAND (RIGHT). In
   object mode the output hook table points here and OBJ_PUT_INSTRUCTION turns that
   description into bytes; in assembly mode the same calls reach ASMTEXT.C, which prints
   the instruction instead. Most functions here have such a text twin (OBJ_SWITCH_JUMP
   and ASM_SWITCH_JUMP, OBJ_OPEN_OUTPUT and ASM_OPEN_OUTPUT, ...).
   Code bytes go to the code buffer CODE_BYTE_POOL_SEG (OBJ_PUT_CODE_BYTE/WORD), which grows
   past OUTPUT_BUFFER_LIMIT through POOL_ALLOC, and the selected segment's size grows
   with them. Addresses not known yet become fixups (ADD_FIXUP, with a kind FIX_ of
   OMF.H).
   Operand record: kind (OPK_ of OPCODE.H), segment (segment override register), index
   (index register), reg (register, or base register), offset (immediate or
   displacement), symbol. The registers are the REG_ numbers of OPCODE.H, -1 for none;
   REGISTER_ENCODING_TABLE maps a register number to its 3-bit machine encoding.
   x87 instructions (descriptor flag OPF_FPU) under the emulator get an FWAIT (9Bh) and named
   fixups to FIDRQQ, FIERQQ, FIARQQ/FJARQQ and similar symbols in front, so that the
   emulator library can patch them at link time. */
struct Operand { unsigned int kind; signed char segment,index,reg; unsigned int offset,symbol; };
struct Descriptor { char near *name; unsigned char pad; long flags; unsigned char reserved7[6]; unsigned int prefix,opcode,mode; };
struct HookTable { unsigned char bytes[96]; };

extern unsigned int CODE_BYTE_POOL_SEG;
extern unsigned int STRING_POOL_SEG;
extern unsigned char OPTION_MEMORY_MODEL,OPTION_TARGET_CPU;
extern struct HookTable EMIT_DEPENDENCY_HOOK,OBJ_OUTPUT_DEFAULT_HOOKS;
extern struct Descriptor OPCODE_DESCRIPTOR_TABLE[];
extern struct Operand FIRST_ASM_OPERAND,SECOND_ASM_OPERAND;
extern unsigned int (far pascal *DECLARE_NAMED_GLOBAL_HOOK)(char near *,unsigned int);
extern unsigned int (far pascal *GET_SYMBOL_KIND_HOOK)(unsigned int);
extern unsigned int (far pascal *GET_SYMBOL_SEGMENT_HOOK)(unsigned int);

extern unsigned int far pascal POOL_ALLOC(unsigned int far *,unsigned int);
extern void far pascal DEFINE_LABEL(unsigned int);
extern void far pascal ADD_JUMP(unsigned int,unsigned int,unsigned int);
extern void far pascal ADD_FIXUP(unsigned int,unsigned int);
extern void far pascal OBJ_PUT_DATA_BYTE(unsigned char);
extern void far pascal ADD_RELOCATION(unsigned int,unsigned int);
extern void far pascal OBJ_PUT_NEAR_ADDRESS(unsigned int,unsigned int);
extern void far pascal OBJ_PUT_FAR_ADDRESS(unsigned int,unsigned int);
extern char far * far pascal STRING_COPY(char far *,char far *);
extern void far pascal STRING_APPEND(char far *,char far *);
extern int far pascal CREATE_OUTPUT_FILE(char far *);
extern void far cdecl REPORT_FATAL(unsigned int,char far *);
extern void far pascal OBJ_WRITE_MODULE_HEADER(char far *);
extern void far pascal EMIT_INSN_REG(unsigned int,unsigned char);

static void near pascal ADD_FIXUP_KIND(signed char kind,unsigned int node);
static signed char near pascal OPERAND_SEGMENT_OVERRIDE(struct Operand near *operand);
static int near pascal SEGMENT_PREFIX_OFFSET(signed char kind);
static int near pascal ENCODE_IMMEDIATE_FORM(int instruction,struct Descriptor far *desc);
static void near pascal EMIT_IMMEDIATE_OPERAND(int mode);
static void near pascal EMIT_MODRM(struct Operand near *operand,unsigned int modrm);

/* OBJ_PUT_CODE_BYTE: appends one byte to the code buffer and grows the selected segment's size by 1. */
void far pascal OBJ_PUT_CODE_BYTE(unsigned char value)
{
    if(OUTPUT_BUFFER_POS>=OUTPUT_BUFFER_LIMIT)
        *(unsigned char far *)MK_FP(CODE_BYTE_POOL_SEG,POOL_ALLOC(&CODE_BYTE_POOL_SEG,1))=value;
    else {
        ((unsigned char far *)MK_FP(CODE_BYTE_POOL_SEG,0))[OUTPUT_BUFFER_POS]=value;
        ++OUTPUT_BUFFER_POS;
    }
    ++*(unsigned long far *)MK_FP(SEGDEF_POOL_SEG,SELECTED_SEGDEF_ENTRY+SEGDEF_SIZE);
}

/* EMIT_CODE_WORD: appends a little-endian word to the code buffer; segment size grows by 2. */
void far pascal EMIT_CODE_WORD(REGISTER_20 unsigned int value)
{
    if((unsigned int)(OUTPUT_BUFFER_POS+1)>=OUTPUT_BUFFER_LIMIT) {
        *(unsigned int far *)MK_FP(CODE_BYTE_POOL_SEG,POOL_ALLOC(&CODE_BYTE_POOL_SEG,2))=value;
    } else {
        *(unsigned int far *)MK_FP(CODE_BYTE_POOL_SEG,OUTPUT_BUFFER_POS)=value;
        OUTPUT_BUFFER_POS+=2;
    }
    *(unsigned long far *)MK_FP(SEGDEF_POOL_SEG,SELECTED_SEGDEF_ENTRY+SEGDEF_SIZE)+=2;
}

/* REGISTER_ENCODING: machine encoding (0..7) of register number reg. */
static int near pascal REGISTER_ENCODING(signed char reg)
{
    return REGISTER_ENCODING_TABLE[reg];
}

/* OBJ_DEFINE_LABEL: object-mode hook: passes a label on to DEFINE_LABEL. */
void far pascal OBJ_DEFINE_LABEL(unsigned int node)
{
    DEFINE_LABEL(node);
}
/* OBJ_ADD_JUMP: object-mode hook: passes a jump on to ADD_JUMP. */
void far pascal OBJ_ADD_JUMP(unsigned int kind,unsigned int node,unsigned int flag)
{
    ADD_JUMP(kind,node,flag);
}
/* ADD_OFFSET_FIXUP: records an offset fixup to symbol node. */
static void near pascal ADD_OFFSET_FIXUP(unsigned int node)
{
    ADD_FIXUP_KIND(FIX_OFFSET,node);
}
/* ADD_FAR_CALL_FIXUP: records a far address fixup, of a far call, to symbol node. */
static void near pascal ADD_FAR_CALL_FIXUP(unsigned int node)
{
    ADD_FIXUP_KIND(FIX_FAR_POINTER,node);
}
/* ADD_NEAR_CALL_FIXUP: records a self-relative fixup, of a near call, to symbol node. */
static void near pascal ADD_NEAR_CALL_FIXUP(unsigned int node)
{
    ADD_FIXUP_KIND(FIX_RELATIVE,node);
}
/* ADD_SEGMENT_FIXUP: records a segment fixup to symbol node. */
static void near pascal ADD_SEGMENT_FIXUP(unsigned int node)
{
    ADD_FIXUP_KIND(FIX_SEGMENT,node);
}
/* ADD_FIXUP_KIND: records a fixup of kind (FIX_ of OMF.H) to symbol node at the current position. */
static void near pascal ADD_FIXUP_KIND(signed char kind,unsigned int node)
{
    ADD_FIXUP((int)kind,node);
}

/* OBJ_THIS_ADJUST_THUNK: writes a C++ "this"-adjusting thunk as data bytes into the
     current segment: mov bx,sp / add word ptr ss:[bx+offset+2 or 4],addend / jmp
     near|far target using the short (83h, 8-bit) or long (81h) add and an 8- or 16-bit
     displacement as the values need. far_jump selects the far jump (EAh with a far
     address) and the 4-byte return address; the near jump (E9h) gets a self-relative
     fixup. Text twin: ASM_THIS_ADJUST_THUNK. */
void far pascal OBJ_THIS_ADJUST_THUNK(REGISTER_20 unsigned int target,int addend,REGISTER_20 int far_jump,int offset)
{
    OBJ_PUT_DATA_BYTE(0x8B);
    OBJ_PUT_DATA_BYTE(0xDC);
    OBJ_PUT_DATA_BYTE(0x36);
    if(addend>127 || addend<-128)
        OBJ_PUT_DATA_BYTE(0x81);
    else
        OBJ_PUT_DATA_BYTE(0x83);
    offset+=far_jump ? 4 : 2;
    if(offset>127) {
        OBJ_PUT_DATA_BYTE(0x87);
        OBJ_PUT_DATA_BYTE((unsigned char)offset);
        OBJ_PUT_DATA_BYTE((unsigned char)(offset>>8));
    } else {
        OBJ_PUT_DATA_BYTE(0x47);
        OBJ_PUT_DATA_BYTE((unsigned char)offset);
    }
    if(addend>127 || addend<-128) {
        OBJ_PUT_DATA_BYTE((unsigned char)addend);
        OBJ_PUT_DATA_BYTE((unsigned char)(addend>>8));
    } else OBJ_PUT_DATA_BYTE((unsigned char)addend);
    if(far_jump) {
        OBJ_PUT_DATA_BYTE(0xEA);
        OBJ_PUT_FAR_ADDRESS(target,0);
    } else {
        OBJ_PUT_DATA_BYTE(0xE9);
        ADD_RELOCATION(FIX_RELATIVE,target);
        OBJ_PUT_DATA_BYTE(0);
        OBJ_PUT_DATA_BYTE(0);
    }
}

/* OBJ_OPEN_OUTPUT: installs the object-file hook table (OBJ_OUTPUT_DEFAULT_HOOKS over
   the live table, which begins at EMIT_DEPENDENCY_HOOK), creates <name>.obj (".obj"
   added unless the name was given on the command line, CODEF_PATH_GIVEN; the IDE: unless
   the name has an extension), stores the final name back in ASM_OUTPUT_PATH and
   writes the module header (THEADR, translator name) for source filename. Failing to
   create it is fatal. */
#ifdef IDE
extern int far pascal FNSPLIT(char far *,char far *,char far *,char far *,char far *);
#endif
void far pascal OBJ_OPEN_OUTPUT(char far *filename)
{
    char path[80];
    STRING_COPY(path,(char far *)MK_FP(STRING_POOL_SEG,ASM_OUTPUT_PATH));
    EMIT_DEPENDENCY_HOOK=OBJ_OUTPUT_DEFAULT_HOOKS;
#if defined(IDE) && !defined(TC101)    /* the IDE looks for an extension in the name itself */
    if(!(FNSPLIT(path,0,0,0,0)&2)) STRING_APPEND(path,(char near *)(STR_OBJ_3));
#elif defined(IDE)                     /* 1.01's always adds one */
    STRING_APPEND(path,(char near *)(STR_OBJ_3));
#else
    if(!(CODE_OUTPUT_FLAGS&CODEF_PATH_GIVEN)) STRING_APPEND(path,(char near *)(STR_OBJ_3));
#endif
    if(CREATE_OUTPUT_FILE(path)==-1) REPORT_FATAL(MSG_UNABLE_CREATE_OUTPUT,path);
    STRING_COPY((char far *)MK_FP(STRING_POOL_SEG,ASM_OUTPUT_PATH),path);
    OBJ_WRITE_MODULE_HEADER(filename);
}

/* OBJ_SWITCH_JUMP: jmp word ptr cs:[bx+table] (2Eh FFh A7h disp16) through switch table node. */
void far pascal OBJ_SWITCH_JUMP(unsigned int node)
{
    OBJ_PUT_CODE_BYTE(0x2E);
    OBJ_PUT_CODE_BYTE(0xFF);
    OBJ_PUT_CODE_BYTE(0xA7);
    ADD_FIXUP_KIND(FIX_BLOCK_OFFSET,node);
    EMIT_CODE_WORD(0);
}

/* OBJ_LOAD_SWITCH_TABLE: mov bx,offset table (BBh imm16) for switch table node. */
void far pascal OBJ_LOAD_SWITCH_TABLE(unsigned int node)
{
    OBJ_PUT_CODE_BYTE(0xBB);
    ADD_FIXUP_KIND(FIX_BLOCK_OFFSET,node);
    EMIT_CODE_WORD(0);
}

/* OBJ_LOAD_DATA_SEGMENT: loads the data segment's value into BP (reg is REG_BP) or AX
   (any other reg): in the tiny model from the word DGROUP@ in the code segment (mov
   reg,cs:DGROUP@), else as an immediate fixed up to the data group (mov reg,seg DGROUP,
   FIX_DATA_SEGMENT). */
void far pascal OBJ_LOAD_DATA_SEGMENT(unsigned char reg)
{
    if(OPTION_MEMORY_MODEL==MM_TINY) {
        OBJ_PUT_CODE_BYTE(0x2e);
        OBJ_PUT_CODE_BYTE(0x8b);
        OBJ_PUT_CODE_BYTE((reg==REG_BP ? 0x28 : 0)+6);
        ADD_OFFSET_FIXUP(DECLARE_NAMED_GLOBAL_HOOK((char near *)(STR_DGROUP_2),1));
        EMIT_CODE_WORD(0);
    } else {
        OBJ_PUT_CODE_BYTE(reg==REG_BP ? 0xbd : 0xb8);
        ADD_FIXUP_KIND(FIX_DATA_SEGMENT,0);
        EMIT_CODE_WORD(0);
    }
}

/* OBJ_PUSH_RETURN_ADDRESS: pushes the address just past the following jump as a return
   address: on an 8086 "mov cx,offset $+6 / push cx", else "push offset $+5" (FIX_HERE
   adds the location's own offset). */
void far pascal OBJ_PUSH_RETURN_ADDRESS(void)
{
    if(OPTION_TARGET_CPU==0) {
        OBJ_PUT_CODE_BYTE(0xB9);
        ADD_FIXUP_KIND(FIX_HERE,0);
        EMIT_CODE_WORD(6);
        EMIT_INSN_REG(OP_PUSH_W,REG_CX);
    } else {
        OBJ_PUT_CODE_BYTE(0x68);
        ADD_FIXUP_KIND(FIX_HERE,0);
        EMIT_CODE_WORD(5);
    }
}

/* OBJ_JUMP_CS_BX: jmp word ptr cs:[bx+value], with an 8-bit displacement when value is below 80h. */
void far pascal OBJ_JUMP_CS_BX(int value)
{
    OBJ_PUT_CODE_BYTE(0x2E);
    OBJ_PUT_CODE_BYTE(0xFF);
    if(value<0x80) {
        OBJ_PUT_CODE_BYTE(0x67);
        OBJ_PUT_CODE_BYTE((unsigned char)value);
    } else {
        OBJ_PUT_CODE_BYTE(0xA7);
        EMIT_CODE_WORD(value);
    }
}

/* ADD_NAMED_FIXUP: adds a fixup (FIX_EMULATOR) to the external called name, declaring it on
   first use (DECLARE_NAMED_GLOBAL_HOOK); used for the floating-point emulator symbols. */
#ifdef TC101
static void near pascal ADD_NAMED_FIXUP(char near *name)
#else
void far pascal ADD_NAMED_FIXUP(char near *name)
#endif
{
    ADD_FIXUP_KIND(FIX_EMULATOR,DECLARE_NAMED_GLOBAL_HOOK(name,1));
}

#define LEFT FIRST_ASM_OPERAND
#define RIGHT SECOND_ASM_OPERAND
#define OUT(n) OBJ_PUT_CODE_BYTE(n)
#define WORD(n) EMIT_CODE_WORD(n)
#define TEXT(n) ((char near *)(n))
/* the strings of the emulator's names, by their labels in DGROUP.ASM */
#if defined(IDE) || defined(TC101)      /* without -O a name gives the same code as the number */
extern char near EMU_FIARQQ[],EMU_FJARQQ[],EMU_FIERQQ[],EMU_FISRQQ[],EMU_FJSRQQ[],EMU_FICRQQ[],EMU_FJCRQQ[],
    EMU_FIDRQQ[],EMU_FIWRQQ[];
#define EMU_FIXUP(name) ADD_NAMED_FIXUP(name)
#else
#define EMU_FIARQQ 0x54E7
#define EMU_FJARQQ 0x54EE
#define EMU_FIERQQ 0x54F5
#define EMU_FISRQQ 0x54FC
#define EMU_FJSRQQ 0x5503
#define EMU_FICRQQ 0x550A
#define EMU_FJCRQQ 0x5511
#define EMU_FIDRQQ 0x5518
#define EMU_FIWRQQ 0x551F
#define EMU_FIXUP(place) ADD_NAMED_FIXUP(TEXT(DS_NUM(place)))
#endif
#define MODRM(p,n) EMIT_MODRM((p),(n))
/* OBJ_PUT_INSTRUCTION: encodes instruction number instruction with the operands LEFT
   and RIGHT into the code buffer. A memory operand's segment override becomes a prefix
   byte (26h + offset), and the descriptor's own prefix follows, except for x87
   instructions, which handle their prefixes in their own case. The switch then has one
   case group per encoding pattern. Of note: OP_INT writes CCh for int 3; OP_CALL_FAR
   becomes "push cs; call near" when the target is in the function's own code segment
   (or the model is tiny); OP_DW_ADDRESS and OP_DD_ADDRESS are addresses with a
   relocation, OP_DB a single byte; the instructions with an empty case (OP_REP,
   OP_CLI and the like) are the descriptor's prefix byte alone, written before the
   switch. EMU_FIXUP adds an emulator fixup named by the string at
   that place (FIDRQQ etc.). */
void far pascal OBJ_PUT_INSTRUCTION(REGISTER_20 int instruction)
{
    unsigned int symbol;
    int value,bits;
    signed char segment;
    register struct Descriptor near *description;
    description=&OPCODE_DESCRIPTOR_TABLE[instruction];
    segment=OPERAND_SEGMENT_OVERRIDE(&LEFT);
    if(segment==-1) segment=OPERAND_SEGMENT_OVERRIDE(&RIGHT);
    if(!(description->flags&OPF_FPU)) {
        if(segment!=-1) OUT(SEGMENT_PREFIX_OFFSET(segment)+0x26);
        if(description->prefix) OUT(description->prefix);
    }
    /* Descriptor fields: prefix, opcode and mode are opcode bytes or ModRM /digit values,
       used differently per case. */
    switch(instruction) {
    case OP_NOP:
        OUT(0x90);
        break;
    case OP_DW_SEGMENT: case OP_DW_OFFSET:
        EMIT_IMMEDIATE_OPERAND(1);
        break;
    case OP_DW_ADDRESS:
        OBJ_PUT_NEAR_ADDRESS(LEFT.symbol,LEFT.offset);
        break;
    case OP_DD_ADDRESS:
        OBJ_PUT_FAR_ADDRESS(LEFT.symbol,LEFT.offset);
        break;
    case OP_PUSHF: case OP_LEAVE: case OP_IRET: case OP_CLI: case OP_STI: case OP_SAHF:
    case OP_CBW: case OP_CWD:
    case OP_REP: case OP_REPZ: case OP_REPNZ: case OP_SCASB: case OP_MOVSB: case OP_MOVSW:
    case OP_CMPSB: case OP_STOSB: case OP_STOSW: case OP_STD: case OP_CLD:
        break;
    case OP_DB:
        OUT(LEFT.offset);
        break;
    case OP_INT:
        if(LEFT.offset==3) OUT(0xcc);
        else { OUT(0xcd);OUT(LEFT.offset); }
        break;
#ifdef TC101       /* bug: 1.01 writes the byte form for the word instructions too */
    case OP_IN_B: case OP_IN_W:
        if(RIGHT.kind==OPK_IMMEDIATE) {
            OUT(0xe4);
            OUT(RIGHT.offset);
        } else OUT(0xec);
        break;
    case OP_OUT_B: case OP_OUT_W:
        if(LEFT.kind!=OPK_REGISTER) {
            OUT(0xe6);
            OUT(LEFT.offset);
        } else OUT(0xee);
        break;
#else
    case OP_IN_B: case OP_IN_W:
        if(RIGHT.kind==OPK_IMMEDIATE) {
            OUT(instruction==OP_IN_B ? 0xe4 : 0xe5);
            OUT(RIGHT.offset);
        } else OUT(instruction==OP_IN_B ? 0xec : 0xed);
        break;
    case OP_OUT_B: case OP_OUT_W:
        if(LEFT.kind!=OPK_REGISTER) {
            OUT(instruction==OP_OUT_B ? 0xe6 : 0xe7);
            OUT(LEFT.offset);
        } else OUT(instruction==OP_OUT_B ? 0xee : 0xef);
        break;
#endif
    case OP_FADD_FLT: case OP_FADD_DBL: case OP_FADD_LDBL: case OP_FSUB_FLT: case OP_FSUB_DBL:
    case OP_FSUB_LDBL: case OP_FSUBR_FLT: case OP_FSUBR_DBL: case OP_FSUBR_LDBL:
    case OP_FMUL_FLT: case OP_FMUL_DBL: case OP_FMUL_LDBL: case OP_FDIV_FLT: case OP_FDIV_DBL:
    case OP_FDIV_LDBL: case OP_FDIVR_FLT: case OP_FDIVR_DBL: case OP_FDIVR_LDBL: case OP_FCHS:
    case OP_FILD_W: case OP_FILD_D: case OP_FILD_Q: case OP_FISTP_W: case OP_FISTP_D:
    case OP_FISTP_Q: case OP_FIST_W: case OP_FIST_D: case OP_FIST_Q: case OP_FLD_FLT:
    case OP_FLD_DBL: case OP_FLD_LDBL: case OP_FST_FLT: case OP_FST_DBL: case OP_FSTP_FLT:
    case OP_FSTP_DBL: case OP_FSTP_LDBL: case OP_FCOMP_FLT: case OP_FCOMP_DBL:
    case OP_FCOMP_LDBL: case OP_FTST_FLT: case OP_FTST_DBL: case OP_FTST_LDBL: case OP_FLDZ:
    case OP_FLD1: case OP_FLD_ST: case OP_FFREE: case OP_FDECSTP: case OP_FSTSW: case OP_FPOP:
    case OP_FXCH: case OP_FABS:
        /* match: EMU_FIXUP's arguments are the places of the emulator fixup names FIARQQ..FIWRQQ
           in BCC.EXE (DS:54E7..551F). There they stay numbers: with names (fixups) BC no longer
           merges these arms' common tails. The modding build patches them
           (map/code-numbers.tsv); the IDE has names. */
        switch(segment) {
        case REG_DS:
            EMU_FIXUP(EMU_FIARQQ);OUT(0x9b);EMU_FIXUP(EMU_FJARQQ);OUT(0x3e);break;
        case REG_ES:
            EMU_FIXUP(EMU_FIERQQ);OUT(0x9b);OUT(0x26);break;
        case REG_SS:
            EMU_FIXUP(EMU_FISRQQ);OUT(0x9b);EMU_FIXUP(EMU_FJSRQQ);OUT(0x36);break;
        case REG_CS:
            EMU_FIXUP(EMU_FICRQQ);OUT(0x9b);EMU_FIXUP(EMU_FJCRQQ);OUT(0x2e);break;
        default:EMU_FIXUP(EMU_FIDRQQ);OUT(0x9b);
        }
        if(LEFT.kind==OPK_NONE) WORD(description->prefix);
        else if(LEFT.kind==OPK_REGISTER) {
            if(RIGHT.kind==OPK_REGISTER) WORD(description->prefix-0x100+(LEFT.reg<<8));
            else WORD(description->opcode+(LEFT.reg<<8));
        } else {
            OUT(description->mode);
            MODRM(&LEFT,description->mode>>8);
        }
        break;
    case OP_FWAIT:
        EMU_FIXUP(EMU_FIWRQQ);WORD(0x9b90);
        break;
    case OP_ENTER:
        WORD(RIGHT.offset);OUT(0);
        break;
    case OP_DEC_B:
        OUT(0xfe);MODRM(&LEFT,8);
        break;
    case OP_DEC_W:
        if(LEFT.kind==OPK_REGISTER) OUT(REGISTER_ENCODING(LEFT.reg)+0x48);
        else { OUT(0xff);MODRM(&LEFT,8); }
        break;
    case OP_INC_B:
        OUT(0xfe);MODRM(&LEFT,0);
        break;
    case OP_INC_W:
        if(LEFT.kind==OPK_REGISTER) OUT(REGISTER_ENCODING(LEFT.reg)+0x40);
        else { OUT(0xff);MODRM(&LEFT,0); }
        break;
    case OP_POP:
        if(LEFT.kind==OPK_REGISTER) {
            if(LEFT.reg>=REG_ES && LEFT.reg<=REG_SS) OUT(SEGMENT_PREFIX_OFFSET(LEFT.reg)+7);
            else OUT(REGISTER_ENCODING(LEFT.reg)+0x58);
        } else { OUT(0x8f);MODRM(&LEFT,0); }
        break;
    case OP_PUSH_W:
        if(LEFT.kind==OPK_REGISTER) {
            if(LEFT.reg>=REG_ES && LEFT.reg<=REG_SS) OUT(SEGMENT_PREFIX_OFFSET(LEFT.reg)+6);
            else OUT(REGISTER_ENCODING(LEFT.reg)+0x50);
        } else if(LEFT.kind==OPK_IMMEDIATE) {
            value=LEFT.offset;
            if(value<=127 && value>=-128) { OUT(0x6a);OUT(value&0xff); }
            else { OUT(0x68);WORD(value); }
        } else if(LEFT.kind==OPK_OFFSET || LEFT.kind==OPK_SEGMENT) {
            OUT(0x68);RIGHT=LEFT;EMIT_IMMEDIATE_OPERAND(0);
        } else { OUT(0xff);MODRM(&LEFT,0x30); }
        break;
    case OP_NEG_B: case OP_NEG_W: case OP_NOT_B: case OP_NOT_W:
        MODRM(&LEFT,description->opcode);
        break;
    case OP_IMUL_B: case OP_IDIV_B: case OP_IDIV_W: case OP_DIV_B: case OP_DIV_W: case OP_MOD_B:
    case OP_MOD_W: case OP_IMOD_B: case OP_IMOD_W:
        MODRM(&RIGHT,description->opcode);
        break;
    case OP_IMUL_W:
        if(LEFT.kind==OPK_IMMEDIATE) {
            value=LEFT.offset;
            if(value<=127 && value>=-128) { OUT(0x6b);OUT(0xc0);OUT(value&0xff); }
            else { OUT(0x69);OUT(0xc0);WORD(value); }
            break;
        }
        OUT(0xf7);MODRM(&RIGHT,description->opcode);
        break;
    case OP_MOV_B:
        if(RIGHT.kind==OPK_IMMEDIATE) {
            if(LEFT.kind==OPK_REGISTER) OUT(REGISTER_ENCODING(LEFT.reg)+0xb0);
            else { OUT(0xc6);MODRM(&LEFT,0); }
            EMIT_IMMEDIATE_OPERAND(0);
            break;
        }
        value=0x88;
        if(LEFT.kind==OPK_REGISTER) {
            if(RIGHT.kind==OPK_REGISTER && RIGHT.reg>=REG_ES && RIGHT.reg<=REG_SS) {
                OUT(0x8c);MODRM(&LEFT,SEGMENT_PREFIX_OFFSET(RIGHT.reg));break;
            }
            if(LEFT.reg==REG_AX && RIGHT.kind!=OPK_REGISTER && RIGHT.reg==-1 && RIGHT.index==-1) {
                MODRM(&RIGHT,0x9a);break;
            }
            value+=2;
            bits=REGISTER_ENCODING(LEFT.reg)<<3;
        } else {
            if(RIGHT.reg==REG_AX && LEFT.reg==-1 && LEFT.index==-1) {
                MODRM(&LEFT,0x9c);break;
            }
            bits=REGISTER_ENCODING(RIGHT.reg)<<3;
            RIGHT=LEFT;
        }
        OUT(value);MODRM(&RIGHT,bits);
        break;
    case OP_MOV_W:
        if(RIGHT.kind==OPK_IMMEDIATE || RIGHT.kind==OPK_OFFSET || RIGHT.kind==OPK_SEGMENT) {
            if(LEFT.kind==OPK_REGISTER) { value=REGISTER_ENCODING(LEFT.reg)+0xb8;OUT(value); }
            else { OUT(0xc7);MODRM(&LEFT,0); }
            EMIT_IMMEDIATE_OPERAND(1);
            break;
        }
        value=0x89;
        if(LEFT.kind==OPK_REGISTER) {
            if(LEFT.reg>=REG_ES && LEFT.reg<=REG_SS) {
                OUT(0x8e);MODRM(&RIGHT,SEGMENT_PREFIX_OFFSET(LEFT.reg));break;
            }
            if(RIGHT.kind==OPK_REGISTER && RIGHT.reg>=REG_ES && RIGHT.reg<=REG_SS) {
                OUT(0x8c);MODRM(&LEFT,SEGMENT_PREFIX_OFFSET(RIGHT.reg));break;
            }
            if(LEFT.reg==REG_AX && RIGHT.kind!=OPK_REGISTER && RIGHT.reg==-1 && RIGHT.index==-1) {
                MODRM(&RIGHT,0x9b);break;
            }
            value+=2;
            bits=REGISTER_ENCODING(LEFT.reg)<<3;
        } else {
            if(RIGHT.reg>=REG_ES && RIGHT.reg<=REG_SS) {
                OUT(0x8c);MODRM(&LEFT,SEGMENT_PREFIX_OFFSET(RIGHT.reg));break;
            }
            if(RIGHT.reg==REG_AX && LEFT.reg==-1 && LEFT.index==-1) {
                MODRM(&LEFT,0x9d);break;
            }
            bits=REGISTER_ENCODING(RIGHT.reg)<<3;
            RIGHT=LEFT;
        }
        OUT(value);MODRM(&RIGHT,bits);
        break;
    case OP_TEST_B: case OP_TEST_W:
        if(ENCODE_IMMEDIATE_FORM(instruction,description)) break;
        OUT(description->opcode);
        if(LEFT.kind==OPK_REGISTER) MODRM(&RIGHT,REGISTER_ENCODING(LEFT.reg)<<3);
        else MODRM(&LEFT,REGISTER_ENCODING(RIGHT.reg)<<3);
        break;
    case OP_ADD_B_CARRY: case OP_ADD_W_CARRY: case OP_ADD_B: case OP_ADD_W: case OP_ADC_B:
    case OP_ADC_W: case OP_SUB_B_CARRY: case OP_SUB_W_CARRY: case OP_SUB_B: case OP_SUB_W:
    case OP_SBB_B: case OP_SBB_W: case OP_AND_B: case OP_AND_W: case OP_OR_B: case OP_OR_W:
    case OP_XOR_B: case OP_XOR_W: case OP_CMP_B: case OP_CMP_W: case OP_XCHG:
        if(ENCODE_IMMEDIATE_FORM(instruction,description)) break;
        value=description->opcode;
        if(LEFT.kind==OPK_REGISTER) {
            OUT(value+2);MODRM(&RIGHT,REGISTER_ENCODING(LEFT.reg)<<3);
        } else {
            OUT(value);MODRM(&LEFT,REGISTER_ENCODING(RIGHT.reg)<<3);
        }
        break;
    case OP_LEA: case OP_LES:
        MODRM(&RIGHT,REGISTER_ENCODING(LEFT.reg)<<3);
        break;
    case OP_SHL_B: case OP_SHL_W: case OP_SHR_B: case OP_SHR_W: case OP_SAR_B: case OP_SAR_W:
    case OP_RCR_W: case OP_RCL_W: case OP_ROL_W: case OP_ROR_W:
        if(RIGHT.kind==OPK_IMMEDIATE && RIGHT.offset!=1) value=0xc0;
        else {
            value=0xd0;
            if(RIGHT.kind!=OPK_IMMEDIATE) value+=2;
        }
        OUT(value+description->opcode);
        MODRM(&LEFT,description->mode);
        if(RIGHT.kind==OPK_IMMEDIATE && RIGHT.offset!=1) OUT(RIGHT.offset&0xff);
        break;
    case OP_RETF: case OP_RET:
        if(RIGHT.kind!=OPK_NONE) { OUT(description->opcode);WORD(RIGHT.offset); }
        else OUT(description->mode);
        break;
    case OP_CALL_NEAR_PTR: case OP_CALL_FAR_PTR:
        if(LEFT.kind==OPK_REGISTER) OUT(REGISTER_ENCODING(LEFT.reg)+0xd0);
        else MODRM(&LEFT,description->opcode);
        break;
    case OP_CALL_NEAR:
        symbol=LEFT.symbol;OUT(0xe8);ADD_NEAR_CALL_FIXUP(symbol);WORD(0);
        break;
    case OP_CALL_FAR:
        symbol=LEFT.symbol;
        if(OPTION_MEMORY_MODEL && (!symbol || GET_SYMBOL_KIND_HOOK(symbol)==2 || GET_SYMBOL_SEGMENT_HOOK(symbol)!=FUNCTION_CODE_SEGMENT)) {
            OUT(0x9a);ADD_FAR_CALL_FIXUP(symbol);WORD(0);WORD(0);
        } else {
            OUT(0x0e);OUT(0xe8);ADD_NEAR_CALL_FIXUP(symbol);WORD(0);
        }
        break;
    }
}

/* OPERAND_SEGMENT_OVERRIDE: the segment-override register of a memory operand, or -1. */
static signed char near pascal OPERAND_SEGMENT_OVERRIDE(register struct Operand near *operand)
{
    if(operand->kind==OPK_MEMORY)
        return operand->segment;
    else
        return -1;
}

/* SEGMENT_PREFIX_OFFSET: offset of segment register reg in the segment-register opcode
   pattern: ES 0, CS 8, SS 16, DS 24 (any other register gives 8). Added to 26h it gives the override prefix, to
   06h/07h push/pop, and as a ModRM reg field it selects the register in mov to/from
   segment registers. */
static int near pascal SEGMENT_PREFIX_OFFSET(signed char reg)
{
    switch(reg) {
    case REG_ES:return 0;
    case REG_SS:return 16;
    case REG_DS:return 24;
    case REG_CS:return 8;
    default:
        return 8;
    }
}

/* ENCODE_IMMEDIATE_FORM: if RIGHT is an immediate (or a symbol's offset or segment),
   encodes an arithmetic instruction in its immediate form and returns 1; else returns
   0. With AL/AX as LEFT the short accumulator form (desc->mode) is used; otherwise
   80h/81h/83h (83h, a sign-extended byte, when the descriptor allows it, flag 8000h,
   and the value fits), or F6h/F7h for the instructions from OP_TEST_B on (test).
   instruction is the instruction's number, desc its descriptor. */
static int near pascal ENCODE_IMMEDIATE_FORM(int instruction,struct Descriptor far *desc)
{
    int mode;
    switch(SECOND_ASM_OPERAND.kind) {
    case OPK_OFFSET: case OPK_SEGMENT: case OPK_IMMEDIATE:
        /* match: the same test twice (probably written once for AL and once for AX,
           which are both register 0). */
        if(FIRST_ASM_OPERAND.kind==OPK_REGISTER && (FIRST_ASM_OPERAND.reg==REG_AX || FIRST_ASM_OPERAND.reg==REG_AX)) {
            OBJ_PUT_CODE_BYTE(desc->mode);
            mode=desc->opcode&1;
        } else {
            mode=SECOND_ASM_OPERAND.offset&0xFF80;
            if(SECOND_ASM_OPERAND.kind==OPK_IMMEDIATE && (desc->flags&0x8000L)!=0L && (mode==0 || mode==-128))
                mode=2;
            else mode=0;
            mode=mode+(desc->opcode&1);
            if(instruction>=OP_TEST_B) {
                OBJ_PUT_CODE_BYTE((unsigned char)mode+0xF6);
                EMIT_MODRM(&FIRST_ASM_OPERAND,0);
            } else {
                OBJ_PUT_CODE_BYTE((unsigned char)mode+0x80);
                EMIT_MODRM(&FIRST_ASM_OPERAND,desc->opcode&0xFFFE);
            }
        }
        EMIT_IMMEDIATE_OPERAND(mode);
        return 1;
    }
    return 0;
}

/* EMIT_IMMEDIATE_OPERAND: writes RIGHT as an immediate: a byte, or a word when mode is
   1; a symbol's offset (with an offset fixup); a memory operand's address; or a symbol's
   segment (with a segment fixup). */
static void near pascal EMIT_IMMEDIATE_OPERAND(int mode)
{
    switch(SECOND_ASM_OPERAND.kind) {
    case OPK_IMMEDIATE:
        OBJ_PUT_CODE_BYTE(SECOND_ASM_OPERAND.offset&0xFF);
        if(mode==1) OBJ_PUT_CODE_BYTE((int)SECOND_ASM_OPERAND.offset>>8);
        break;
    case OPK_OFFSET:
        ADD_OFFSET_FIXUP(SECOND_ASM_OPERAND.symbol);
        EMIT_CODE_WORD(SECOND_ASM_OPERAND.offset);
        break;
    case OPK_MEMORY:
        if(SECOND_ASM_OPERAND.symbol) ADD_OFFSET_FIXUP(SECOND_ASM_OPERAND.symbol);
        EMIT_CODE_WORD(SECOND_ASM_OPERAND.offset);
        break;
    default:
        ADD_SEGMENT_FIXUP(SECOND_ASM_OPERAND.symbol);
        EMIT_CODE_WORD(0);
    }
}

/* EMIT_MODRM: writes the ModRM byte for operand, with modrm already holding the reg
   field (or the /digit), and any displacement. A register gives mod 11. A direct
   address gives r/m 110 with a 16-bit displacement (and a fixup if it names a symbol).
   Otherwise mod is 10 (16-bit displacement: a symbol or a large value), 01 (8-bit, also
   for a plain [bp]) or 00, and r/m is built from the base (reg: REG_BX or REG_BP) and
   index (index: REG_SI or REG_DI) registers: [bx+si] 0, [bx+di] 1, [bp+si] 2, [bp+di]
   3, [si] 4, [di] 5, [bp] 6, [bx] 7. */
static void near pascal EMIT_MODRM(struct Operand near *operand,unsigned int modrm)
{
    register struct Operand near *current=operand;
    register unsigned int mod;
    if(current->kind==OPK_REGISTER) {
        OBJ_PUT_CODE_BYTE(REGISTER_ENCODING(current->reg)+modrm+0xC0);
    } else {
        if(current->reg==-1 && current->index==-1) {
            modrm+=6;
            mod=0x80;
        } else {
            if(current->symbol || (int)current->offset>127 || (int)current->offset<-128)
                mod=0x80;
            else if(current->offset) mod=0x40;
            else if(current->reg==REG_BP && current->index==-1) mod=0x40;
            else mod=0;
            modrm|=mod;
            if(current->index==REG_DI) modrm|=1;
            if(current->reg==REG_BP) modrm|=2;
            if(current->index==-1 || current->reg==-1) {
                modrm|=4;
                if(current->reg==REG_BX) modrm|=3;
            }
        }
        OBJ_PUT_CODE_BYTE(modrm);
        if(mod==0x80) {
            if(current->symbol) ADD_OFFSET_FIXUP(current->symbol);
            EMIT_CODE_WORD(current->offset);
        } else if(mod==0x40) OBJ_PUT_CODE_BYTE(current->offset);
    }
}
