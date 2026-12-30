/* target: ovr179_C107UNIT */
/* Role: assembly text output (-S): instruction and operand text. Entry points:
   EMIT_HEX_BYTE, ASM_ENTER_SCOPE, ASM_LEAVE_SCOPE, ASM_DEFINE_LABEL,
   ASM_ADD_JUMP, ASM_THIS_ADJUST_THUNK, ASM_FINISH_OUTPUT, ASM_SWITCH_JUMP (+8
   more). Map of all sources: docs/SOURCE-MAP.md. */
/* opts: -mm -y -G -O -Z -p -Y */
/* Overview: the core of BCC's assembly-text output, used when COMPILER_MODE is set (-S,
   or -B where TASM assembles the result). The back end calls everything through a table
   of output hooks: for assembly output ASM_OPEN_OUTPUT copies ASM_TEXT_DEFAULT_HOOKS
   (96 bytes of far function pointers) over the live table that starts at
   EMIT_DEPENDENCY_HOOK (BEGIN_SESSION in INITPOOL.C installs the default table, probably
   the object-file one). So most functions here have an object-file twin with the same
   job.
   What is written, in file order:
   - ASM_OPEN_OUTPUT: creates <name>.asm, writes .286/.287 or .286p for the CPU and
     float options and the header (a dummy ?debug macro for assemblers other than TASM,
     then ?debug S "file"); ASM_WRITE_DEPENDENCY adds a ?debug C E9 line (file time
     and name) per source file unless auto-dependencies are off.
   - EMIT_ASM_HEADER (on first output): group directives, "assume cs:..,ds:..", and the
     d@/d@w and b@/b@w base labels of the data and BSS segments.
   - per instruction: ASM_PUT_INSTRUCTION writes one line from the opcode number and the
     two operands FIRST_ASM_OPERAND / SECOND_ASM_OPERAND, and adds the instruction's
     length (INSTRUCTION_SIZE) to the segment size, since the assembly path must know
     offsets without assembling.
   - ASM_FINISH_OUTPUT (end): the string-literal block "s@ label byte" with every literal
     byte as db lines (printable runs quoted, up to 61 characters), extrn DGROUP@ and
     __turboFloat when needed, then "end".
   PUT_FAR_STRING takes the offset of a name and the address of the word that holds its
   segment, here STRING_POOL_SEG. Opcode numbers index OPCODE_DESCRIPTOR_TABLE (19-byte
   entries: mnemonic, length class, flags; OPF_FPU marks x87 instructions). */
#include <dos.h>
#include "DATA.H"
#include "KIND.H"
#include "OMF.H"
#include "OPCODE.H"
#include "SYMCLASS.H"
#include "MSG.H"
#include "POOL.H"
#include "VERSION.H"
/* the ")" and line break at the end of STR_ST_0 */
#ifdef TC101
#define STR_CLOSE_PAREN (STR_ST_0+6)
#else
#define STR_CLOSE_PAREN (STR_ST_0+8)
#endif


extern void far pascal PUT_CODE_CHAR(unsigned int value);

/* EMIT_HEX_BYTE: writes value's low byte as two upper-case hex digits. */
void far pascal EMIT_HEX_BYTE(unsigned int value)
{
    register int digit;

    digit = (value >> 4) & 0x0F;
    PUT_CODE_CHAR(digit < 10 ? digit + '0' : digit + 'A'-10);
    digit = value & 0x0F;
    PUT_CODE_CHAR(digit < 10 ? digit + '0' : digit + 'A'-10);
}


extern void far pascal PUT_CODE_STRING(char far *text);

/* ASM_ENTER_SCOPE: writes the STR_DEBUG_B text, probably the "?debug B" line that opens
   a block's debug scope. */
void far pascal ASM_ENTER_SCOPE(void)
{
    PUT_CODE_STRING(&STR_DEBUG_B);
}


void far pascal ASM_LEAVE_SCOPE(unsigned int value);
extern void far pascal OBJ_LEAVE_SCOPE(unsigned int value);

/* ASM_LEAVE_SCOPE: marks code node scope in the fragment list, then writes STR_DEBUG_E,
   probably the matching "?debug E" line. */
void far pascal ASM_LEAVE_SCOPE(unsigned int scope)
{
    OBJ_LEAVE_SCOPE(scope);
    PUT_CODE_STRING(&STR_DEBUG_E);
}


extern void far pascal DEFINE_LABEL(unsigned int value);

/* ASM_DEFINE_LABEL: assembly-output hook entries that just pass on to the common code:
   DEFINE_LABEL and, below, ADD_JUMP. */
void far pascal ASM_DEFINE_LABEL(unsigned int label)
{
    DEFINE_LABEL(label);
}


void far pascal ASM_ADD_JUMP( unsigned int first, unsigned int second, unsigned int third);
extern void far pascal ADD_JUMP(
    unsigned int first, unsigned int second, unsigned int third);
/* ASM_ADD_JUMP: assembly-output hook: passes a jump on to ADD_JUMP. */
void far pascal ASM_ADD_JUMP(
    unsigned int kind, unsigned int block, unsigned int fixed)
{
    ADD_JUMP(kind, block, fixed);
}


void far pascal ASM_THIS_ADJUST_THUNK(unsigned int first, unsigned int second, unsigned int third, unsigned int fourth);
extern void (far pascal *NAME_HOOK)(unsigned int value);
extern void far pascal EMIT_DECIMAL(unsigned int value);

/* ASM_THIS_ADJUST_THUNK: writes a C++ thunk that adjusts "this" on the stack and jumps
     to the real function: mov bx,sp / add ss:[bx+<this_offset + 4 or 2>],<adjustment> /
     jmp far|near ptr <function>. is_far means a far function (the return address is 4
     bytes, the jump far); this_offset is the offset of this among the arguments. */
void far pascal ASM_THIS_ADJUST_THUNK(unsigned int function, unsigned int adjustment,
                         unsigned int is_far, unsigned int this_offset)
{
    PUT_CODE_STRING((char near *)(STR_MOV_BX_SP));
    PUT_CODE_STRING((char near *)(STR_ADD_SS_BX));
    EMIT_DECIMAL(this_offset + (is_far ? 4 : 2));
    PUT_CODE_STRING((char near *)(STR_RBRACKET_COMMA));
    EMIT_DECIMAL(adjustment);
    PUT_CODE_STRING(is_far ? (char near *)(STR_JMP_FAR_PTR) : (char near *)(STR_JMP_NEAR_PTR));
    NAME_HOOK(function);
    PUT_CODE_STRING((char near *)&STR_DB_LINE_CRLF);
}


static void far pascal ASM_OPEN_OUTPUT(char far *filename);
#ifdef IDE
extern int far pascal FNSPLIT(char far *,char far *,char far *,char far *,char far *);
#endif
extern unsigned char OPTION_TARGET_CPU;
extern unsigned int STRING_POOL_SEG;
struct HookTable { unsigned char bytes[96]; };
extern struct HookTable EMIT_DEPENDENCY_HOOK,ASM_TEXT_DEFAULT_HOOKS;
extern char far *far pascal STRING_COPY(char far *,char far *);
extern void far pascal STRING_APPEND(char far *,char far *);
extern unsigned int far pascal STRING_LENGTH(char far *);
extern unsigned int far pascal POOL_ALLOC(unsigned int far *,unsigned int);
extern int far pascal CREATE_OUTPUT_FILE(char far *);
extern void far cdecl REPORT_FATAL(unsigned int,char far *);
extern void far pascal PUT_CODE_STRING(char far *);
#define TEXT(n) ((char near *)(n))
/* ASM_OPEN_OUTPUT: installs the assembly hook table and opens the .asm file.
   ASM_OUTPUT_PATH gets ".asm" added unless CODEF_PATH_GIVEN is set. A file that cannot
   be created is fatal. filename is the source name written into the header. */
static void far pascal ASM_OPEN_OUTPUT(char far *filename)
{
    char path[80];
    STRING_COPY(path,(char far *)MK_FP(STRING_POOL_SEG,ASM_OUTPUT_PATH));
    /* the output layer's functions for assembly text */
    EMIT_DEPENDENCY_HOOK=ASM_TEXT_DEFAULT_HOOKS;
#if defined(IDE) && !defined(TC101)
    if(!(FNSPLIT(path,0,0,0,0)&2)) {        /* no extension */
#else
    if(!(CODE_OUTPUT_FLAGS&CODEF_PATH_GIVEN)) {
#endif
        STRING_APPEND(path,TEXT(STR_ASM_2));
#ifndef TC101
        ASM_OUTPUT_PATH=POOL_ALLOC(&STRING_POOL_SEG,STRING_LENGTH(path)+1);
        STRING_COPY((char far *)MK_FP(STRING_POOL_SEG,ASM_OUTPUT_PATH),path);
#endif
    }
    if(CREATE_OUTPUT_FILE(path)==-1) REPORT_FATAL(MSG_UNABLE_CREATE_OUTPUT,path);
#ifdef TC101        /* 1.01 writes the longer name over the old one */
    STRING_COPY((char far *)MK_FP(STRING_POOL_SEG,ASM_OUTPUT_PATH),path);
#endif
    if(OPTION_TARGET_CPU==1) {
        PUT_CODE_STRING(TEXT(STR_286));
        if(OPTION_FLOAT_MODE==2) PUT_CODE_STRING(TEXT(STR_287));
    } else if(OPTION_TARGET_CPU==2) {
        PUT_CODE_STRING(TEXT(STR_286P));
        if(OPTION_FLOAT_MODE==2) PUT_CODE_STRING(TEXT(STR_287));
    }
    PUT_CODE_STRING(TEXT(STR_IFNDEF_VERSION_DEBUG_MACRO_E));
    PUT_CODE_STRING(filename);
    PUT_CODE_STRING(TEXT(STR_QUOTE_CR_NL));
}
#undef TEXT


extern unsigned int SEGMENT_LIST_HEAD;
extern void far pascal PUT_FAR_STRING(unsigned int position, unsigned int segment);

/* EMIT_GROUP_DEFINITION: writes "NAME\tgroup\tseg1,seg2,..." for a group record,
   listing every segment whose SEGDEF_GROUP is that group. */
static void near pascal EMIT_GROUP_DEFINITION(unsigned int group)
{
    register unsigned int node;
    unsigned int emitted;
#ifndef TC101
    emitted = 0;
    node = SEGMENT_LIST_HEAD;
#endif
    PUT_FAR_STRING(*(unsigned int far *)MK_FP(SEGDEF_POOL_SEG, group + SEGDEF_INDEX), (unsigned)&STRING_POOL_SEG);
    PUT_CODE_STRING((char near *)(STR_GROUP));
#ifdef TC101
    emitted = 0;
    node = SEGMENT_LIST_HEAD;
#endif
    for (; node != 0; node = *(unsigned int far *)MK_FP(SEGDEF_POOL_SEG, node)) {
        if (*(unsigned int far *)MK_FP(SEGDEF_POOL_SEG, node + SEGDEF_GROUP) != group)
            continue;
        if (emitted != 0)
            PUT_CODE_CHAR(',');
        PUT_FAR_STRING(*(unsigned int far *)MK_FP(SEGDEF_POOL_SEG, node + SEGDEF_NAME), (unsigned)&STRING_POOL_SEG);
        emitted = 1;
    }
    PUT_CODE_STRING((char near *)&STR_DB_LINE_CRLF);
}


static void far pascal EMIT_ASM_HEADER(void);
extern unsigned int CODE_SEGMENT_ID;
extern unsigned int far pascal ASM_SELECT_SEGMENT(unsigned int);
extern unsigned int far pascal FIND_SEGMENT(unsigned int);
extern void far pascal PUT_FAR_STRING(unsigned int,unsigned int);
/* EMIT_ASM_HEADER: the first part of the file body (ASMF_HEADER_DONE): opens and closes
   the code segment once, writes the groups (clearing each group record's own group word
   first), the assume line, and the d@/b@ labels at the start of the data and BSS
   segments; resets LINE_MARK_LAST_FILE. */
static void far pascal EMIT_ASM_HEADER(void)
{
    register unsigned int group;
    register unsigned int node;
    ASM_OUTPUT_FLAGS|=ASMF_HEADER_DONE;
    ASM_SELECT_SEGMENT(CODE_SEGMENT_ID);
    ASM_SELECT_SEGMENT(0);
    for(group=GROUP_LIST_HEAD;group!=0;group=SEGDEF_W(group,SEGDEF_NEXT)) {
        SEGDEF_W(group,SEGDEF_GROUP)=0;
        EMIT_GROUP_DEFINITION(group);
    }
    PUT_CODE_STRING((char near *)(STR_ASSUME_CS_2));
    node=FIND_SEGMENT(CODE_SEGMENT_ID);
    PUT_FAR_STRING(SEGDEF_W(node,SEGDEF_GROUP)!=0 ? SEGDEF_W(SEGDEF_W(node,SEGDEF_GROUP),SEGDEF_INDEX) : SEGDEF_W(node,SEGDEF_NAME),(unsigned)&STRING_POOL_SEG);
    PUT_CODE_STRING((char near *)(STR_DS));
    node=FIND_SEGMENT(DATA_SEGMENT_ID);
    PUT_FAR_STRING(SEGDEF_W(node,SEGDEF_GROUP)!=0 ? SEGDEF_W(SEGDEF_W(node,SEGDEF_GROUP),SEGDEF_INDEX) : SEGDEF_W(node,SEGDEF_NAME),(unsigned)&STRING_POOL_SEG);
    PUT_CODE_STRING((char near *)&STR_DB_LINE_CRLF);
    ASM_SELECT_SEGMENT(DATA_SEGMENT_ID);
    PUT_CODE_STRING((char near *)(STR_D_LABEL_BYTE_D_W_LABEL_WORD));
    ASM_SELECT_SEGMENT(BSS_SEGMENT_ID);
    PUT_CODE_STRING((char near *)(STR_B_LABEL_BYTE_B_W_LABEL_WORD));
    LINE_MARK_LAST_FILE=0;
}


void far pascal ASM_FINISH_OUTPUT(void);
extern unsigned int DATA_BYTE_POOL_SEG; extern unsigned int CODE_SEGMENT_ID;
extern void (far pascal *ASM_TRAILER_HOOK)(void);
extern void far pascal PUT_CODE_CHAR(unsigned int);
extern void far pascal EMIT_SIGNED_DECIMAL(unsigned int);
#define C(n) (*((signed char far *)MK_FP(DATA_BYTE_POOL_SEG,offset+(n))))
#define TEXT(n) ((char near *)(n))
/* ASM_FINISH_OUTPUT: end of the file: "?debug C E9" (end of dependency list), groups
   that belong to another group, the literal block (DATA_BYTE_POOL_SEG,
   DATA_BYTE_POOL_LENGTH bytes) under "s@ label byte", "extrn DGROUP@:word" if a DS load
   needed it (ASMF_NEEDS_DGROUP), "extrn __turboFloat:word" if floating point was used,
   ASM_TRAILER_HOOK, and "\tend" followed by ^Z. */
void far pascal ASM_FINISH_OUTPUT(void)
{
#ifdef TC101
    int count;
    register unsigned int offset;
    REGISTER_NOT_TC unsigned int index;
    unsigned int group;
#else
    register unsigned int group;
    register unsigned int offset,index;
    int count;
#endif
    PUT_CODE_STRING(TEXT(STR_DEBUG_C_E9));
    for(group=GROUP_LIST_HEAD;group;group=SEGDEF_W(group,SEGDEF_NEXT)) {
        if(SEGDEF_W(group,SEGDEF_GROUP)) EMIT_GROUP_DEFINITION(group);
    }
    ASM_SELECT_SEGMENT(DATA_SEGMENT_ID);
    PUT_CODE_STRING(TEXT(STR_S_LABEL_BYTE));
    offset=0;
    index=0;
    while(index<DATA_BYTE_POOL_LENGTH) {
        PUT_CODE_STRING(TEXT(&STR_DB));
            /* A printable byte starts a quoted run; it ends at a non-printable byte, a
               quote, the end, or after 60 more characters. Other bytes are written as
               signed decimal numbers. */
        if(C(0)>=0x20 && C(0)<=0x7E && C(0)!='\'') {
            PUT_CODE_CHAR('\'');
            PUT_CODE_CHAR((int)C(0));
            for(count=0;count<60;++count) {
                if(index+1==DATA_BYTE_POOL_LENGTH || C(1)<0x20 || C(1)>0x7E || C(1)=='\'')
                    break;
                ++offset;
                ++index;
                PUT_CODE_CHAR((int)C(0));
            }
            PUT_CODE_CHAR('\'');
        } else {
            EMIT_SIGNED_DECIMAL((int)C(0));
        }
        PUT_CODE_STRING(TEXT(&STR_DB_LINE_CRLF));
        ++offset;
        ++index;
    }
    ASM_SELECT_SEGMENT(CODE_SEGMENT_ID);
    if(ASM_OUTPUT_FLAGS&ASMF_NEEDS_DGROUP) PUT_CODE_STRING(TEXT(STR_EXTRN_DGROUP_WORD));
    ASM_SELECT_SEGMENT(0);
    if(CODE_OUTPUT_FLAGS&CODEF_FLOAT_USED) PUT_CODE_STRING(TEXT(STR_EXTRN_TURBOFLOAT_WORD));
    ASM_TRAILER_HOOK();
    PUT_CODE_STRING(TEXT(STR_END_CRLF_EOF));
}
#undef C
#undef TEXT


void far pascal ASM_SWITCH_JUMP(unsigned int value);

/* ASM_SWITCH_JUMP: switch dispatch through a jump table: "\tjmp\tword ptr
   cs:@<serial>@C<label>[bx]"; the segment size grows by 5 (the instruction's length). */
void far pascal ASM_SWITCH_JUMP(unsigned int label)
{
    PUT_CODE_STRING((char near *)(STR_JMP_WORD_PTR_CS));
    EMIT_DECIMAL(FUNCTION_SERIAL);
    PUT_CODE_STRING((char near *)(STR_C_6));
    EMIT_DECIMAL(label);
    PUT_CODE_STRING((char near *)(STR_BX));
    *(unsigned long far *)MK_FP(SEGDEF_POOL_SEG, SELECTED_SEGDEF_ENTRY + SEGDEF_SIZE) += 5;
}


void far pascal ASM_LOAD_SWITCH_TABLE(unsigned int value);

/* ASM_LOAD_SWITCH_TABLE: "\tmov\tbx,offset @<serial>@C<label>": loads the address of a switch
   table. */
void far pascal ASM_LOAD_SWITCH_TABLE(unsigned int label)
{
    PUT_CODE_STRING((char near *)(STR_MOV_BX_OFFSET));
    PUT_CODE_CHAR('@');
    EMIT_DECIMAL(FUNCTION_SERIAL);
    PUT_CODE_STRING((char near *)(STR_C_6));
    EMIT_DECIMAL(label);
    PUT_CODE_STRING((char near *)&STR_DB_LINE_CRLF);
}


void far pascal ASM_LOAD_DATA_SEGMENT(unsigned char value);
extern unsigned char OPTION_MEMORY_MODEL;
extern char far * far pascal REGISTER_NAME(unsigned char,unsigned char);
#define TEXT(n) ((char near *)(n))
/* ASM_LOAD_DATA_SEGMENT: loads DS's value into register reg: tiny model "mov
   reg,cs:DGROUP@" (and notes that DGROUP@ must be declared extrn), else "mov reg,<data
   group or segment>". */
void far pascal ASM_LOAD_DATA_SEGMENT(unsigned char reg)
{
    register unsigned int entry;
    if (OPTION_MEMORY_MODEL==MM_TINY) {
        PUT_CODE_STRING(TEXT(STR_MOV));
        PUT_CODE_STRING(REGISTER_NAME(reg,TK_UINT));
        PUT_CODE_STRING(TEXT(STR_CS_DGROUP));
        ASM_OUTPUT_FLAGS|=ASMF_NEEDS_DGROUP;
    } else {
        PUT_CODE_STRING(TEXT(STR_MOV));
        PUT_CODE_STRING(REGISTER_NAME(reg,TK_UINT));
        PUT_CODE_STRING(TEXT(STR_RBRACKET_COMMA+1));
        entry=FIND_SEGMENT(DATA_SEGMENT_ID);
        if (SEGDEF_W(entry,SEGDEF_GROUP))
            PUT_FAR_STRING(SEGDEF_W(SEGDEF_W(entry,SEGDEF_GROUP),SEGDEF_INDEX),(unsigned)&STRING_POOL_SEG);
        else
            PUT_FAR_STRING(SEGDEF_W(entry,SEGDEF_NAME),(unsigned)&STRING_POOL_SEG);
        PUT_CODE_STRING(TEXT(&STR_DB_LINE_CRLF));
    }
}
#undef TEXT


void far pascal ASM_JUMP_CS_BX(unsigned int value);

/* ASM_JUMP_CS_BX: "\tjmp\tword ptr cs:[bx+<displacement>]", 5 bytes. */
void far pascal ASM_JUMP_CS_BX(unsigned int displacement)
{
    PUT_CODE_STRING((char near *)(STR_JMP_WORD_PTR_CS_BX));
    EMIT_DECIMAL(displacement);
    PUT_CODE_STRING((char near *)(STR_BX+3));
    *(unsigned long far *)MK_FP(SEGDEF_POOL_SEG, SELECTED_SEGDEF_ENTRY + SEGDEF_SIZE) += 5;
}


void far pascal ASM_PUSH_RETURN_ADDRESS(void);

/* ASM_PUSH_RETURN_ADDRESS: pushes a return address that points past the next
   instruction: on an 8086 through CX (STR_MOV_CX_OFFSET_7_PUSH), from the 186 on with
   push immediate (STR_PUSH_OFFSET_6), as the string names say. */
void far pascal ASM_PUSH_RETURN_ADDRESS(void)
{
    if (OPTION_TARGET_CPU == 0)
        PUT_CODE_STRING(&STR_MOV_CX_OFFSET_7_PUSH);
    else
        PUT_CODE_STRING(&STR_PUSH_OFFSET_6);
}


void far pascal ASM_WRITE_DEPENDENCY(char far *text);
extern unsigned int DEBUG_STATE;
extern long far pascal FILE_TIME(char far *);
/* ASM_WRITE_DEPENDENCY: writes "\t?debug\tC E9" + the file time of source file text (4
   bytes) + name length + the name, in hex, continued every 21 bytes; the same bytes a
   COMENT class E9h dependency record holds in an object file. Not written with
   OPTION_NO_AUTODEPEND. DEBUG_STATE is -1 while writing. */
void far pascal ASM_WRITE_DEPENDENCY(char far *text)
{
    long timestamp;
    unsigned int saved;
    char far *cursor;
    unsigned int length;
    register int count;
    if(OPTION_NO_AUTODEPEND!=0) return;
    length=STRING_LENGTH(text);
    saved=DEBUG_STATE;
    DEBUG_STATE=-1;
    PUT_CODE_STRING((char near *)(STR_DEBUG_C_3));
    EMIT_HEX_BYTE(0xE9);
    timestamp=FILE_TIME(text);
    EMIT_HEX_BYTE(((char near *)&timestamp)[0]);
    EMIT_HEX_BYTE(((char near *)&timestamp)[1]);
    EMIT_HEX_BYTE(((char near *)&timestamp)[2]);
    EMIT_HEX_BYTE(((char near *)&timestamp)[3]);
    EMIT_HEX_BYTE(length);
    cursor=text;
    count=0;
    for(;;) {
        EMIT_HEX_BYTE(*cursor);
        cursor++;
        if(*cursor==0) break;
        count++;
        if(count>20) {
            PUT_CODE_STRING((char near *)(STR_DEBUG_C_4));
            count=0;
        }
    }
    PUT_CODE_STRING((char near *)&STR_DB_LINE_CRLF);
    DEBUG_STATE=saved;
}


STATIC_20 int near pascal INSTRUCTION_SIZE(unsigned int kind);
struct Descriptor { char near *name; unsigned char pad; long flags; unsigned char tail[12]; };
extern struct Descriptor OPCODE_DESCRIPTOR_TABLE[];
struct Operand { unsigned int kind; signed char index,scale,reg; unsigned int offset,symbol; };
static int near pascal OPERAND_SIZE(register struct Operand near *operand,unsigned int type);
extern struct Operand FIRST_ASM_OPERAND,SECOND_ASM_OPERAND;
/* INSTRUCTION_SIZE: returns the length in bytes of instruction kind with the current
   operands: the descriptor's base length plus the operand bytes (OPERAND_SIZE). Length
   class -1: 1 extra byte for a register operand, else 2 (ModRM form); -2: 2 or 3 bytes
   for the short accumulator-immediate form, else operands + 2. OP_FWAIT under the float
   emulator (OPTION_FLOAT_MODE 1) gets one byte more. */
STATIC_20 int near pascal INSTRUCTION_SIZE(unsigned int kind)
{
    register unsigned int count;
    int length;
    struct Descriptor near *entry;
    entry=&OPCODE_DESCRIPTOR_TABLE[kind];
    count=OPERAND_SIZE(&FIRST_ASM_OPERAND,kind)+OPERAND_SIZE(&SECOND_ASM_OPERAND,kind);
    if(kind==OP_FWAIT && OPTION_FLOAT_MODE==1) count++;
    length=(signed char)entry->pad;
    if(length==-1) {
        if(FIRST_ASM_OPERAND.kind==OPK_REGISTER)
            return count+1;
        else
            return count+2;
    } else if(length==-2) {
        if(SECOND_ASM_OPERAND.kind==OPK_IMMEDIATE && FIRST_ASM_OPERAND.kind==OPK_REGISTER && FIRST_ASM_OPERAND.reg==0) {
            if(entry->tail[0]==2)
                return 3;
            else
                return 2;
        } else
            return count+2;
    } else
        return count+length;
}


/* OPERAND_SIZE: bytes an operand adds to instruction type: an immediate 1 or 2 bytes (1
   when the instruction takes a byte, or a sign-extended byte fits); the offset or
   segment of a symbol 2; a memory operand its displacement, 0, 1 or 2 bytes, plus 1 for
   a segment override (index set). Registers add nothing. */
static int near pascal OPERAND_SIZE(register struct Operand near *operand,unsigned int type)
{
    register int length;
    unsigned char near *entry;
    entry=CODE_OP_INFO_TABLE-OP_INFO_FLAGS+type*OP_INFO_SIZE;
    switch(operand->kind) {
    case OPK_IMMEDIATE:
        if(entry[OP_INFO(7)]==0) return 1;
        if((*((unsigned long near *)(entry+OP_INFO_FLAGS))&0x8000L)==0L) return 2;
        if((int)operand->offset>127 || (int)operand->offset< -128)
            return 2;
        else
            return 1;
    case OPK_OFFSET: case OPK_SEGMENT:
        return 2;
    case OPK_MEMORY:
        length=0;
        if(operand->index!=-1) length++;
        if(operand->symbol!=0) length+=2;
        else if(operand->reg==-1 && operand->scale==-1) length+=2;
        else if((int)operand->offset< -128 || (int)operand->offset>127) length+=2;
        else if(operand->offset!=0) length++;
        return length;
    default:
        return 0;
    }
}


void far pascal ASM_PUT_INSTRUCTION(int opcode);
static int near pascal INSN_OPERAND_FORMAT(int index);
static void near pascal EMIT_ASM_OPERAND(register struct Operand near *operand,int type);
void far pascal EMIT_GROUP_PREFIX(unsigned int value);

extern unsigned int (far pascal *GET_SYMBOL_KIND_HOOK)(unsigned int);
extern unsigned int (far pascal *GET_SYMBOL_SEGMENT_HOOK)(unsigned int);
extern void far pascal EMIT_DECIMAL(unsigned int);
#define TEXT(n) ((char near *)(n))
#define FORMAT(n) EMIT_ASM_OPERAND(&FIRST_ASM_OPERAND,(n))
#define END_LINE() PUT_CODE_STRING(TEXT(&STR_DB_LINE_CRLF))
/* ASM_PUT_INSTRUCTION: writes one instruction line "\tmnemonic\toperands". Special
   cases before the normal form: OP_CALL_FAR to a function in the same code segment
   becomes "push cs / call"; OP_RETF in a near function is written as "db 0cbh" (a far
   return); OP_REP to OP_REPNZ are prefixes written with a space and no line end; x87
   forms are "FCOMPP" or "nameP st(n),st(0)". Operands follow in the switch, by opcode. */
void far pascal ASM_PUT_INSTRUCTION(int opcode)
{
    struct Descriptor near *descriptor;
    int format;
    *((long far *)MK_FP(SEGDEF_POOL_SEG,SELECTED_SEGDEF_ENTRY+SEGDEF_SIZE))+=(int)INSTRUCTION_SIZE(opcode);
    descriptor=&OPCODE_DESCRIPTOR_TABLE[opcode];
    PUT_CODE_CHAR('\t');
    if(opcode==OP_CALL_FAR) {
        unsigned int symbol;
        symbol=FIRST_ASM_OPERAND.symbol;
        if(OPTION_MEMORY_MODEL==MM_TINY || (symbol!=0 && GET_SYMBOL_KIND_HOOK(symbol)!=SC_EXTERN && GET_SYMBOL_SEGMENT_HOOK(symbol)==FUNCTION_CODE_SEGMENT)) {
            PUT_CODE_STRING(TEXT(STR_PUSH_CS_CALL));
            FORMAT(TK_FUNCTION);
            END_LINE();
            return;
        }
    } else if(opcode==OP_RETF && !(CODEGEN_FUNCTION_FLAGS&1)) {
        PUT_CODE_STRING(TEXT(STR_DB_0CBH));
        return;
    } else if(opcode>=OP_REP && opcode<=OP_REPNZ) {
        PUT_CODE_STRING(descriptor->name);
        PUT_CODE_CHAR(' ');
        return;
    } else if(descriptor->flags&OPF_FPU) {
        if(opcode>=OP_FCOMP_FLT && opcode<=OP_FCOMP_LDBL && FIRST_ASM_OPERAND.kind==OPK_NONE) {
            PUT_CODE_STRING(TEXT(STR_FCOMPP));
            return;
        } else if(SECOND_ASM_OPERAND.kind==OPK_REGISTER) {
            PUT_CODE_STRING(descriptor->name);
            PUT_CODE_STRING(TEXT(STR_P_ST));
            EMIT_DECIMAL((int)FIRST_ASM_OPERAND.reg);
            PUT_CODE_STRING(TEXT(STR_ST_0));
            return;
        }
    }
    PUT_CODE_STRING(descriptor->name);
    PUT_CODE_CHAR('\t');
    switch(opcode) {
    case OP_RETF: case OP_RET:
        if(SECOND_ASM_OPERAND.kind) EMIT_DECIMAL(SECOND_ASM_OPERAND.offset);
        END_LINE();
        return;
    case OP_DW_ADDRESS: case OP_DD_ADDRESS: case OP_DW_SEGMENT: case OP_DW_OFFSET:
        if(FIRST_ASM_OPERAND.kind!=OPK_IMMEDIATE) EMIT_GROUP_PREFIX(FIRST_ASM_OPERAND.symbol);
        FORMAT(TK_UNDEFINED);
        END_LINE();
        return;
    case OP_FLD1:
        break;
    case OP_FLD_ST: case OP_FFREE:
        PUT_CODE_STRING(TEXT(STR_P_ST+2));
        EMIT_DECIMAL((int)FIRST_ASM_OPERAND.reg);
        PUT_CODE_STRING(TEXT(STR_CLOSE_PAREN));
        return;
    case OP_FDIVR_LDBL: case OP_FCOMP_FLT: case OP_FCOMP_DBL: case OP_FCOMP_LDBL:
    case OP_FADD_FLT: case OP_FADD_DBL: case OP_FADD_LDBL:
    case OP_FSUB_FLT: case OP_FSUB_DBL: case OP_FSUB_LDBL: case OP_FSUBR_FLT: case OP_FSUBR_DBL: case OP_FSUBR_LDBL:
    case OP_FMUL_FLT: case OP_FMUL_DBL: case OP_FMUL_LDBL:
    case OP_FDIV_FLT: case OP_FDIV_DBL: case OP_FDIV_LDBL: case OP_FDIVR_FLT: case OP_FDIVR_DBL:
        if(FIRST_ASM_OPERAND.kind==OPK_REGISTER) {
            PUT_CODE_STRING(TEXT(STR_ST_0_ST));
            EMIT_DECIMAL((int)FIRST_ASM_OPERAND.reg);
            PUT_CODE_STRING(TEXT(STR_CLOSE_PAREN));
            return;
        }
        break;
    case OP_ENTER:
        EMIT_DECIMAL(SECOND_ASM_OPERAND.offset);
        PUT_CODE_STRING(TEXT(STR_0));
        return;
    case OP_INT:
        EMIT_DECIMAL(FIRST_ASM_OPERAND.offset);
        END_LINE();
        return;
    case OP_IMUL_W:
        if(FIRST_ASM_OPERAND.kind==OPK_IMMEDIATE) PUT_CODE_STRING(TEXT(STR_AX_AX));
        /* fall through */
    case OP_IMUL_B: case OP_IDIV_B: case OP_IDIV_W:
    case OP_DIV_W: case OP_MOD_W: case OP_IMOD_B: case OP_IMOD_W:
        EMIT_ASM_OPERAND(&SECOND_ASM_OPERAND,INSN_OPERAND_FORMAT(opcode));
        END_LINE();
        return;
    case OP_CALL_FAR_PTR:
        FORMAT(TK_LONG);
        END_LINE();
        return;
    case OP_CALL_FAR:
        FORMAT(TK_ENUM);
        END_LINE();
        return;
    case OP_CALL_NEAR:
        FORMAT(TK_FUNCTION);
        END_LINE();
        return;
    }
    if(opcode==OP_FILD_D) format=TK_LONG;
    else format=INSN_OPERAND_FORMAT(opcode);
    if(OPCODE_DESCRIPTOR_TABLE[opcode].tail[2]==TK_CHAR) FORMAT(TK_CHAR);
    else FORMAT(format);
    if(SECOND_ASM_OPERAND.kind) {
        PUT_CODE_CHAR(',');
        if(OPCODE_DESCRIPTOR_TABLE[opcode].tail[3]==TK_LONG || OPCODE_DESCRIPTOR_TABLE[opcode].tail[3]==TK_CHAR) format=TK_CHAR;
        EMIT_ASM_OPERAND(&SECOND_ASM_OPERAND,format);
    }
    END_LINE();
}
#undef END_LINE
#undef TEXT
#undef FORMAT


/* INSN_OPERAND_FORMAT: operand type (a type kind, used for "byte ptr" and register
   width) of instruction index, from its descriptor through ASM_OPERAND_FORMAT_MAP. */
static int near pascal INSN_OPERAND_FORMAT(int index)
{
    return ASM_OPERAND_FORMAT_MAP[OPCODE_DESC_BYTE8[index * OP_INFO_SIZE]];
}


extern unsigned char (far pascal *SYMBOL_ELEMENT_KIND_HOOK)(unsigned int);
extern void (far pascal *NAME_HOOK)(unsigned int);
#define S(n) ((char far *)MK_FP(_DS,(n)))
/* EMIT_ASM_OPERAND: writes one operand. A register is written by name (or "st(n)" for
   x87 types); an immediate as a number; an OPK_OFFSET as "offset [group:]name[+n]"; an
   OPK_SEGMENT as the segment of a symbol (its group or segment name, or "seg name");
   memory with "byte/word/dword/qword/tbyte/far/near ptr" when type is given, an
   optional segment override, then name, [base+index+disp] or "ds:[n]" for an absolute
   address. Struct Operand: kind, index (segment register), scale (second address
   register), reg (register or base), offset, symbol. */
static void near pascal EMIT_ASM_OPERAND(register struct Operand near *operand,int type)
{
#ifndef TC101
    int owner;
#endif
    unsigned int node;
    int printed;
    printed=0;
    switch(operand->kind) {
    case OPK_REGISTER:
        if(EXPR_FLAGS[type]&REAL_KIND) {
            PUT_CODE_STRING(S(STR_P_ST+2));
            EMIT_DECIMAL(operand->reg);
            PUT_CODE_STRING(S(STR_RPAREN));
        } else PUT_CODE_STRING(REGISTER_NAME(operand->reg,type<=TK_UCHAR ? TK_UCHAR : TK_UINT));
        break;
    case OPK_IMMEDIATE:
        if(type>TK_UCHAR) EMIT_DECIMAL(operand->offset);
        else EMIT_DECIMAL(operand->offset&255);
        break;
    case OPK_OFFSET:
        PUT_CODE_STRING(S(STR_MOV_BX_OFFSET+8));
        EMIT_GROUP_PREFIX(operand->symbol);
        if(operand->symbol!=0) {
            NAME_HOOK(operand->symbol);
            printed=1;
        }
        if(operand->offset!=0) {
            if(printed && operand->offset!=0) PUT_CODE_CHAR('+');
            EMIT_DECIMAL(operand->offset);
        }
        break;
    case OPK_SEGMENT:
#ifdef TC101
        if(GET_SYMBOL_KIND_HOOK(operand->symbol)==SC_STATIC && SYMBOL_ELEMENT_KIND_HOOK(operand->symbol)!=TK_FUNCTION) {
            if(GET_SYMBOL_SEGMENT_HOOK(operand->symbol)==0) node=FIND_SEGMENT(DATA_SEGMENT_ID);
            else node=FIND_SEGMENT(GET_SYMBOL_SEGMENT_HOOK(operand->symbol));
#else
        owner=GET_SYMBOL_SEGMENT_HOOK(operand->symbol);
        if(GET_SYMBOL_KIND_HOOK(operand->symbol)==SC_STATIC && SYMBOL_ELEMENT_KIND_HOOK(operand->symbol)!=TK_FUNCTION && owner!=-1) {
            node=owner==0 ? FIND_SEGMENT(DATA_SEGMENT_ID) : FIND_SEGMENT(owner);
#endif
            if(SEGDEF_W(node,SEGDEF_GROUP)!=0)
                PUT_FAR_STRING(SEGDEF_W(SEGDEF_W(node,SEGDEF_GROUP),SEGGRP_NAME),(unsigned)&STRING_POOL_SEG);
            else
                PUT_FAR_STRING(SEGDEF_W(node,SEGDEF_NAME),(unsigned)&STRING_POOL_SEG);
        } else {
            PUT_CODE_STRING(S(STR_SEG));
#ifdef TC101
            EMIT_GROUP_PREFIX(operand->symbol);
#endif
            if(operand->symbol!=0) NAME_HOOK(operand->symbol);
        }
        break;
    case OPK_MEMORY:
        if(type!=TK_UNDEFINED) {
            switch(type) {
            case TK_CHAR: case TK_UCHAR:PUT_CODE_STRING(S(STR_BYTE_2));break;
            case TK_DOUBLE:PUT_CODE_STRING(S(STR_QWORD));break;
            case TK_FLOAT:PUT_CODE_STRING(S(STR_DWORD));break;
            case TK_LDOUBLE:PUT_CODE_STRING(S(STR_TBYTE));break;
            case TK_ENUM:PUT_CODE_STRING(S(STR_FAR_5));break;
            case TK_FUNCTION:PUT_CODE_STRING(S(STR_NEAR_6));break;
            case TK_LONG:PUT_CODE_STRING(S(STR_DWORD));break;
            default:PUT_CODE_STRING(S(STR_QWORD+1));break;
            }
            PUT_CODE_STRING(S(STR_JMP_FAR_PTR+10));
        }
        if(operand->index!=-1) {
            PUT_CODE_STRING(REGISTER_NAME(operand->index,TK_UINT));
            PUT_CODE_CHAR(':');
        } else EMIT_GROUP_PREFIX(operand->symbol);
        if(operand->symbol!=0) {
            NAME_HOOK(operand->symbol);
            printed=1;
        } else if(operand->reg==-1 && operand->scale==-1) {
            if(operand->index==-1) PUT_CODE_STRING(S(STR_DS+1));
            PUT_CODE_CHAR('[');
            EMIT_DECIMAL(operand->offset);
            PUT_CODE_CHAR(']');
            break;
        }
        if(operand->reg!=-1 || operand->scale!=-1) {
            PUT_CODE_CHAR('[');
            printed=0;
            if(operand->reg!=-1) {
                PUT_CODE_STRING(REGISTER_NAME(operand->reg,TK_UINT));
                printed=1;
            }
            if(operand->scale!=-1) {
                if(printed) PUT_CODE_CHAR('+');
                PUT_CODE_STRING(REGISTER_NAME(operand->scale,TK_UINT));
                printed=1;
            }
            if(operand->offset!=0) {
                if(printed && (int)operand->offset>0) PUT_CODE_CHAR('+');
                EMIT_SIGNED_DECIMAL(operand->offset);
            }
            PUT_CODE_CHAR(']');
        } else if(operand->offset!=0) {
            if(printed) PUT_CODE_CHAR('+');
            EMIT_DECIMAL(operand->offset);
        }
    }
}
#undef S


extern unsigned int far pascal FIND_SEGMENT(unsigned int value);

/* EMIT_GROUP_PREFIX: writes "GROUP:" before a reference to symbol when its segment
   belongs to a group. */
void far pascal EMIT_GROUP_PREFIX(unsigned int symbol)
{
    register unsigned int entry;

    if(!symbol)
        return;
    entry = FIND_SEGMENT(GET_SYMBOL_SEGMENT_HOOK(symbol));
    if (entry) {
        if (((unsigned int far *)MK_FP(SEGDEF_POOL_SEG, entry))[1]) {
            PUT_FAR_STRING(((unsigned int far *)MK_FP(SEGDEF_POOL_SEG,
                ((unsigned int far *)MK_FP(SEGDEF_POOL_SEG, entry))[1]))[2],
                (unsigned)&STRING_POOL_SEG);
            PUT_CODE_CHAR(':');
        }
    }
}


void far pascal ASM_PUT_CODE_BYTE(unsigned char value);
extern void far pascal EMIT_SIGNED_DECIMAL(unsigned int value);

/* ASM_PUT_CODE_BYTE: writes one "db value" line. */
void far pascal ASM_PUT_CODE_BYTE(unsigned char value)
{
    PUT_CODE_STRING(&STR_DB);
    EMIT_SIGNED_DECIMAL(value);
    PUT_CODE_STRING(&STR_DB_LINE_CRLF);
}


#ifndef TC101       /* 1.01 has no communal variables */
extern char far *ASM_TYPE_NAME_TABLE[];
#define TEXT(n) ((char near *)(n))
/* EMIT_COMM_DECLARATION: communal variable: "\tcomm\tfar|near name:type" for a single
   scalar of size 1, 2, 4, 8 or 10; otherwise "\t$comm\tname,far|near,width,count"
   (count in hex with H when it is 64K or more). indirect set selects far. */
void far pascal EMIT_COMM_DECLARATION(unsigned int node,unsigned int indirect,unsigned int width,unsigned long count)
{
    if(count==1L && (width==1 || width==2 || width==4 || width==8 || width==10)) {
        PUT_CODE_STRING(TEXT(STR_COMM));
        PUT_CODE_STRING(indirect!=0 ? TEXT(STR_FAR_3) : TEXT(STR_NEAR_4));
        NAME_HOOK(node);
        PUT_CODE_CHAR(':');
        PUT_CODE_STRING(ASM_TYPE_NAME_TABLE[SYMBOL_ELEMENT_KIND_HOOK(node)]);
    } else {
        PUT_CODE_STRING(TEXT(STR_COMM_2));
        NAME_HOOK(node);
        PUT_CODE_CHAR(',');
        PUT_CODE_STRING(indirect!=0 ? TEXT(STR_FAR_4) : TEXT(STR_NEAR_5));
        EMIT_DECIMAL(width);
        PUT_CODE_CHAR(',');
        if(count>=0x10000L) {
            EMIT_HEX_BYTE((unsigned int)(count>>24));
            EMIT_HEX_BYTE((unsigned int)(count>>16));
            EMIT_HEX_BYTE((unsigned int)(count>>8));
            EMIT_HEX_BYTE((unsigned int)count);
            PUT_CODE_CHAR('H');
        } else EMIT_DECIMAL((unsigned int)count);
    }
}
#undef TEXT
#endif
