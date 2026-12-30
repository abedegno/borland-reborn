/* target: ovr180_C102UNIT */
/* Role: assembly text output (-S). Entry points: ASM_SELECT_SEGMENT, ASM_ALIGN_SEGMENT,
   ASM_PUT_DATA_BYTE, ASM_DEFINE_SYMBOL, ASM_END_PROC, ASM_DEFINE_LOCAL_LABEL,
   ASM_JUMP_TO_BLOCK, ASM_ADD_LINE_NUMBER (+2 more). Map of all sources:
   docs/SOURCE-MAP.md. */
/* opts: -mm -G -O -Z -p -Y */
/* Overview: small writers of the assembly-text output (BCC's .asm file under -S or -B),
   reached mostly through the back end's hook table. They keep the segment records
   (SEGDEF_POOL_SEG, FIELDS.H SEGDEF_*) up to date while writing, so the assembly path
   tracks segment sizes the same way the object path does.
   - ASM_SELECT_SEGMENT switches the text to another segment: "name ends" for the open one
     (EMIT_SEGMENT_END), then "name\tsegment byte|word|para public 'class'". A virtual
     segment (SEGDEF_PARENT_ID set) is opened inside its parent code segment as
     "name\tsegment\tvirtual".
   - ASM_RESERVE_BYTES, ASM_PUT_DATA_BYTE, ASM_PUT_NEAR_ADDRESS, ASM_PUT_FAR_ADDRESS
     write db/dw/dd data and grow the segment's size, with the fatal "Too much global
     data defined in file" past 64 KB. SEGDEF_FIRST_BLOCK is used here only as a "has
     initialized data" mark: reserved space is written as "dup (0)" after real data,
     "dup (?)" before.
   - ASM_DEFINE_SYMBOL writes the label line of a public or static symbol: for a
     function "assume cs:group" and "name\tproc\tfar|near", else "name\tlabel\ttype".
   - ASM_DEFINE_LOCAL_LABEL writes a jump label "@<function serial>@C<n>\tlabel\tword" ;
     ASM_ADD_LINE_NUMBER a source-line marker.
   - EMIT_DECIMAL and EMIT_SIGNED_DECIMAL print numbers.
   PUT_FAR_STRING takes the offset of a name and the address of the word that holds its
   segment, here STRING_POOL_SEG. */
#include <dos.h>
#include "DATA.H"
#include "KIND.H"
#include "SYMCLASS.H"
#include "OMF.H"
#include "OPCODE.H"
#include "MSG.H"
#include "POOL.H"


static void near pascal EMIT_SEGMENT_END(void);
extern unsigned int STRING_POOL_SEG;
extern int DEBUG_STATE;
extern void far pascal EMIT_ASM_HEADER_FAR(void);
extern unsigned int far pascal OBJ_SELECT_SEGMENT(unsigned int);
extern unsigned int far pascal FIND_SEGMENT(unsigned int);
extern void far pascal PUT_CODE_STRING(char far *);
extern void far pascal PUT_CODE_CHAR(unsigned int);
extern void far pascal PUT_FAR_STRING(unsigned int,unsigned int);
#define TEXT(n) ((char near *)(n))
/* ASM_SELECT_SEGMENT: makes segment (an id) the one the text is written into, writing
   the segment header first (and the file header on first use, ASMF_HEADER_DONE).
   segment 0 only closes the open segment. DEBUG_STATE is -1 during the switch and then
   holds the new segment's index. Returns the id selected (by OBJ_SELECT_SEGMENT), or
   the previous id when segment is 0. */
unsigned int far pascal ASM_SELECT_SEGMENT(register unsigned int segment)
{
#ifdef TC101       /* 1.01 declares the outer segment first */
    unsigned int outer,old;
#else
    unsigned int old,outer;
#endif
    register unsigned int entry;
    if (!(ASM_OUTPUT_FLAGS&ASMF_HEADER_DONE)) EMIT_ASM_HEADER_FAR();
    if (SELECTED_SEGMENT_ID==segment)
        return segment;
    DEBUG_STATE=-1;
    EMIT_SEGMENT_END();
    old=SELECTED_SEGMENT_ID;
    if (segment==0) {
        SELECTED_SEGMENT_ID=0;
        return old;
    }
    segment=OBJ_SELECT_SEGMENT(segment);
    entry=SELECTED_SEGDEF_ENTRY;
    outer=SEGDEF_W(entry,SEGDEF_PARENT_ID)&0x7FFF;
    if (outer) entry=FIND_SEGMENT(outer);
    PUT_FAR_STRING(SEGDEF_W(entry,SEGDEF_NAME),(unsigned)&STRING_POOL_SEG);
    PUT_CODE_STRING(TEXT(STR_SEGMENT));
    if (SEGDEF_B(entry,SEGDEF_ALIGN)==16) PUT_CODE_STRING(TEXT(STR_PARA));
    else if (SEGDEF_SC(entry,SEGDEF_ALIGN)>1) PUT_CODE_STRING(TEXT(STR_WORD));
#ifdef TC101
    else PUT_CODE_STRING(TEXT(STR_BYTE));
#else
    else PUT_CODE_STRING(TEXT(STR_BYTE+1));
#endif
    PUT_CODE_STRING(TEXT(STR_PUBLIC));
    if (FAR_B(STRING_POOL_SEG,SEGDEF_W(entry,SEGDEF_CLASS_NAME),STRPOOL_CHAR)) {
        PUT_CODE_CHAR('\'');
        PUT_FAR_STRING(SEGDEF_W(entry,SEGDEF_CLASS_NAME),(unsigned)&STRING_POOL_SEG);
        PUT_CODE_CHAR('\'');
    }
    PUT_CODE_STRING(TEXT(STR_CRLF_3));
    DEBUG_STATE=SEGDEF_W(entry,SEGDEF_INDEX);
    if (outer) {
        PUT_FAR_STRING(SEGDEF_W(SELECTED_SEGDEF_ENTRY,SEGDEF_NAME),(unsigned)&STRING_POOL_SEG);
        PUT_CODE_STRING(TEXT(STR_SEGMENT_VIRTUAL));
    }
    return segment;
}
#undef TEXT


void far pascal EMIT_DECIMAL(register unsigned int value);
void far pascal ASM_RESERVE_BYTES(unsigned int amount);
extern void far cdecl REPORT_FATAL(unsigned int,unsigned int);
#define TEXT(n) ((char near *)(n))
/* ASM_RESERVE_BYTES: writes "\tdb\t<amount> dup (0)" (or "dup (?)" if the segment has
   no initialized data yet) and grows the segment. More than 64 KB in a segment is
   fatal. */
void far pascal ASM_RESERVE_BYTES(unsigned int amount)
{
    register unsigned int record=SELECTED_SEGDEF_ENTRY;
    long total;
    total=SEGDEF_L(record,SEGDEF_SIZE)+amount;
    if(total>0x10000L) REPORT_FATAL(MSG_TOO_MUCH_GLOBAL_DATA,SEGDEF_W(record,SEGDEF_NAME));
    SEGDEF_L(record,SEGDEF_SIZE)=total;
    PUT_CODE_STRING(TEXT(STR_DB_2));
    EMIT_DECIMAL(amount);
    PUT_CODE_STRING(SEGDEF_W(record,SEGDEF_FIRST_BLOCK)!=0 ? TEXT(STR_DUP_0) : TEXT(STR_DUP));
}
#undef TEXT


void far pascal ASM_ALIGN_SEGMENT(int value);

/* ASM_ALIGN_SEGMENT: for an alignment of 2 or more, adds one byte when the segment size is odd. */
void far pascal ASM_ALIGN_SEGMENT(int alignment)
{
#ifdef TC101       /* 1.01 keeps the selected segment entry in a register */
    register unsigned int entry;

    if (alignment < 2)
        return;
    entry = SELECTED_SEGDEF_ENTRY;
    if ((*(unsigned long far *)MK_FP(SEGDEF_POOL_SEG, entry + SEGDEF_SIZE) & 1UL) != 0)
        ASM_RESERVE_BYTES(1);
#else
    if (alignment < 2)
        return;
    if ((*(unsigned long far *)MK_FP(SEGDEF_POOL_SEG, SELECTED_SEGDEF_ENTRY + SEGDEF_SIZE) & 1UL) != 0)
        ASM_RESERVE_BYTES(1);
#endif
}


void far pascal ASM_PUT_DATA_BYTE(unsigned char value);
void far pascal EMIT_SIGNED_DECIMAL(int value);

/* ASM_PUT_DATA_BYTE: writes "\tdb\t<value>" for one data byte and marks the segment as holding data. */
void far pascal ASM_PUT_DATA_BYTE(unsigned char value)
{
    register unsigned int node = SELECTED_SEGDEF_ENTRY;
#ifdef TC101       /* 1.01 writes the byte first and checks the size after it */
    *((unsigned int far *)MK_FP(SEGDEF_POOL_SEG, node + SEGDEF_FIRST_BLOCK)) = 1;
    PUT_CODE_STRING((char near *)(STR_DB_2));
    EMIT_SIGNED_DECIMAL((unsigned int)value);
    PUT_CODE_STRING((char near *)(STR_CRLF_3));
    if (*((long far *)MK_FP(SEGDEF_POOL_SEG, node + SEGDEF_SIZE)) >= 0x10000L) {
            REPORT_FATAL(MSG_TOO_MUCH_GLOBAL_DATA, *((unsigned int far *)MK_FP(SEGDEF_POOL_SEG, node + SEGDEF_NAME)));
    }
    *((unsigned long far *)MK_FP(SEGDEF_POOL_SEG, node + SEGDEF_SIZE)) += 1;
#else
    if (*((long far *)MK_FP(SEGDEF_POOL_SEG, node + SEGDEF_SIZE)) >= 0x10000L) {
            REPORT_FATAL(MSG_TOO_MUCH_GLOBAL_DATA, *((unsigned int far *)MK_FP(SEGDEF_POOL_SEG, node + SEGDEF_NAME)));
    }
    *((unsigned long far *)MK_FP(SEGDEF_POOL_SEG, node + SEGDEF_SIZE)) += 1;
    *((unsigned int far *)MK_FP(SEGDEF_POOL_SEG, node + SEGDEF_FIRST_BLOCK)) = 1;
    PUT_CODE_STRING((char near *)(STR_DB_2));
    EMIT_SIGNED_DECIMAL((unsigned int)value);
    PUT_CODE_STRING((char near *)(STR_CRLF_3));
#endif
}


void far pascal ASM_DEFINE_SYMBOL(unsigned int value);
extern unsigned int CODE_SEGMENT_ID;
extern char far *ASM_TYPE_NAME_TABLE[];
extern unsigned int (far pascal *GET_SYMBOL_KIND_HOOK)(unsigned int);
extern unsigned char (far pascal *SYMBOL_ELEMENT_KIND_HOOK)(unsigned int);
extern unsigned int (far pascal *TYPE_HOOK)(unsigned int);
extern unsigned int (far pascal *FLAG_HOOK)(unsigned int);
extern void (far pascal *NAME_HOOK)(unsigned int);
extern void far pascal OBJ_DEFINE_SYMBOL(unsigned int);
#define TEXT(n) ((char near *)(n))
/* ASM_DEFINE_SYMBOL: places symbol at the current position and, when it is public or
   static, writes its label: a function gets "\tassume\tcs:<group or code segment>" and
   "name\tproc\tfar" or "near" (FLAG_HOOK bit 0 = far); data gets "name\tlabel\t<type>".
   It writes no extrn line. */
void far pascal ASM_DEFINE_SYMBOL(register unsigned int symbol)
{
        register unsigned int segment;
        OBJ_DEFINE_SYMBOL(symbol);
    if (GET_SYMBOL_KIND_HOOK(symbol)==SC_GLOBAL || GET_SYMBOL_KIND_HOOK(symbol)==SC_STATIC) {
        if (SYMBOL_ELEMENT_KIND_HOOK(symbol)==TK_FUNCTION) {
            PUT_CODE_STRING(TEXT(STR_ASSUME_CS));
            segment=FIND_SEGMENT(CODE_SEGMENT_ID);
            if ((int)SEGDEF_W(segment,SEGDEF_PARENT_ID)>0) segment=FIND_SEGMENT(SEGDEF_W(segment,SEGDEF_PARENT_ID));
            PUT_FAR_STRING(SEGDEF_W(segment,SEGDEF_GROUP) ? SEGDEF_W(SEGDEF_W(segment,SEGDEF_GROUP),SEGGRP_NAME) : SEGDEF_W(segment,SEGDEF_NAME),(unsigned)&STRING_POOL_SEG);
            PUT_CODE_STRING(TEXT(STR_CRLF_3));
            NAME_HOOK(symbol);
            PUT_CODE_STRING(TEXT(STR_PROC));
            if (FLAG_HOOK(TYPE_HOOK(symbol))&1) PUT_CODE_STRING(TEXT(STR_FAR_2));
            else { PUT_CODE_STRING(TEXT(STR_NEAR_2)); segment=segment; }
        } else {
            NAME_HOOK(symbol);
            PUT_CODE_STRING(TEXT(STR_LABEL));
#ifdef TC101       /* 1.01's type name table holds near pointers */
            PUT_CODE_STRING((char far *)((char near * near *)ASM_TYPE_NAME_TABLE)[SYMBOL_ELEMENT_KIND_HOOK(symbol)]);
#else
            PUT_CODE_STRING(ASM_TYPE_NAME_TABLE[SYMBOL_ELEMENT_KIND_HOOK(symbol)]);
#endif
        }
        PUT_CODE_STRING(TEXT(STR_CRLF_3));
    }
}
#undef TEXT


void far pascal ASM_END_PROC(void);

/* ASM_END_PROC: writes "name endp" for the function being generated (CODEGEN_FUNCTION_SYMBOL). */
void far pascal ASM_END_PROC(void)
{
    NAME_HOOK(CODEGEN_FUNCTION_SYMBOL);
    PUT_CODE_STRING(&STR_ENDP);
}


void far pascal ASM_PUT_NEAR_ADDRESS(register unsigned int name,register unsigned int value);
extern void far pascal EMIT_GROUP_PREFIX(unsigned int);
/* ASM_PUT_NEAR_ADDRESS: writes "\tdw\t[group:]symbol[+offset]", a near address, and grows the segment by 2. */
#ifdef TC101       /* 1.01 writes the address without the size check */
void far pascal ASM_PUT_NEAR_ADDRESS(unsigned int symbol,unsigned int offset)
{
    SEGDEF_L(SELECTED_SEGDEF_ENTRY,SEGDEF_SIZE)+=2;
    SEGDEF_W(SELECTED_SEGDEF_ENTRY,SEGDEF_FIRST_BLOCK)=1;
    PUT_CODE_STRING((char near *)(STR_DW_2));
    EMIT_GROUP_PREFIX(symbol);
    NAME_HOOK(symbol);
    if(offset) {
        PUT_CODE_CHAR('+');
        EMIT_DECIMAL(offset);
    }
    PUT_CODE_STRING((char near *)(STR_CRLF_3));
}
#else
void far pascal ASM_PUT_NEAR_ADDRESS(register unsigned int symbol,register unsigned int offset)
{
    SEGDEF_L(SELECTED_SEGDEF_ENTRY,SEGDEF_SIZE)+=2;
    if(SEGDEF_L(SELECTED_SEGDEF_ENTRY,SEGDEF_SIZE)>0x10000L)
        REPORT_FATAL(MSG_TOO_MUCH_GLOBAL_DATA,SEGDEF_W(SELECTED_SEGDEF_ENTRY,SEGDEF_NAME));
    SEGDEF_W(SELECTED_SEGDEF_ENTRY,SEGDEF_FIRST_BLOCK)=1;
    PUT_CODE_STRING((char near *)(STR_DW_2));
    EMIT_GROUP_PREFIX(symbol);
    NAME_HOOK(symbol);
    if(offset) {
        PUT_CODE_CHAR('+');
        EMIT_DECIMAL(offset);
    }
    PUT_CODE_STRING((char near *)(STR_CRLF_3));
}
#endif


void far pascal ASM_PUT_FAR_ADDRESS(register unsigned int name,register unsigned int value);
/* ASM_PUT_FAR_ADDRESS: writes "\tdd\t[group:]symbol[+offset]", a far address, and grows the segment by 4. */
#ifdef TC101       /* 1.01 writes the address without the size check */
void far pascal ASM_PUT_FAR_ADDRESS(unsigned int symbol,unsigned int offset)
{
    SEGDEF_L(SELECTED_SEGDEF_ENTRY,SEGDEF_SIZE)+=4;
    SEGDEF_W(SELECTED_SEGDEF_ENTRY,SEGDEF_FIRST_BLOCK)=1;
    PUT_CODE_STRING((char near *)(STR_DD));
    EMIT_GROUP_PREFIX(symbol);
    NAME_HOOK(symbol);
    if(offset) {
        PUT_CODE_CHAR('+');
        EMIT_DECIMAL(offset);
    }
    PUT_CODE_STRING((char near *)(STR_CRLF_3));
}
#else
void far pascal ASM_PUT_FAR_ADDRESS(register unsigned int symbol,register unsigned int offset)
{
    SEGDEF_L(SELECTED_SEGDEF_ENTRY,SEGDEF_SIZE)+=4;
    if(SEGDEF_L(SELECTED_SEGDEF_ENTRY,SEGDEF_SIZE)>0x10000L)
        REPORT_FATAL(MSG_TOO_MUCH_GLOBAL_DATA,SEGDEF_W(SELECTED_SEGDEF_ENTRY,SEGDEF_NAME));
    SEGDEF_W(SELECTED_SEGDEF_ENTRY,SEGDEF_FIRST_BLOCK)=1;
    PUT_CODE_STRING((char near *)(STR_DD));
    EMIT_GROUP_PREFIX(symbol);
    NAME_HOOK(symbol);
    if(offset) {
        PUT_CODE_CHAR('+');
        EMIT_DECIMAL(offset);
    }
    PUT_CODE_STRING((char near *)(STR_CRLF_3));
}
#endif


void far pascal ASM_DEFINE_LOCAL_LABEL(unsigned int value);

/* ASM_DEFINE_LOCAL_LABEL: writes the definition of local jump label of the current
   function: "@<FUNCTION_SERIAL>@C<label>\tlabel\tword". */
void far pascal ASM_DEFINE_LOCAL_LABEL(unsigned int label)
{
    PUT_CODE_CHAR('@');
    EMIT_DECIMAL(FUNCTION_SERIAL);
    PUT_CODE_STRING((char near *)(STR_C_5));
    EMIT_DECIMAL(label);
    PUT_CODE_STRING((char near *)(STR_LABEL_WORD));
}


void far pascal ASM_JUMP_TO_BLOCK(unsigned int value);
extern unsigned int FLOW_BLOCK_POOL_SEG;
extern void far pascal ADD_JUMP(unsigned int first, unsigned int second,
                               unsigned int third);
extern void far pascal START_NEXT_FRAGMENT(void);

/* ASM_JUMP_TO_BLOCK: writes the address of a flow block (a jump of kind JUMP_ADDRESS),
   passing on the block's BLOCKF_JUMP_FIXED, and starts a new code fragment. */
void far pascal ASM_JUMP_TO_BLOCK(unsigned int block)
{
    register unsigned int node = block;

    ADD_JUMP(JUMP_ADDRESS, node,
            ((unsigned int far *)MK_FP(FLOW_BLOCK_POOL_SEG, node))[CNODE_FLAGS/2] & BLOCKF_JUMP_FIXED);
    START_NEXT_FRAGMENT();
}


void far pascal ASM_ADD_LINE_NUMBER(unsigned int node,register unsigned int value);
extern unsigned char OPTION_SOURCE_DEBUG;
extern unsigned int far pascal FIND_NODE_BY_SERIAL(unsigned int);
extern void far pascal OBJ_WRITE_FILE_ENTRY(unsigned int);
/* ASM_ADD_LINE_NUMBER: marks source line "line" of the file with serial file
   (SRCSEGS.C) in the code text: a 7-byte marker FFh, 01h, the line as four letters
   'a'..'p' (one per hex digit) and '1' if file is the function's own file
   (FUNCTION_SOURCE_FILE), else '0'. Code text is buffered by PUT_CODE_CHAR, so the
   marker is probably turned into a line directive when the buffer is written. With -v a
   file-name record is written first when the file changes (OBJ_WRITE_FILE_ENTRY). */
void far pascal ASM_ADD_LINE_NUMBER(unsigned int file,register unsigned int line)
{
    register unsigned int found;
    found=FIND_NODE_BY_SERIAL(file);
    if (found) {
        if (OPTION_SOURCE_DEBUG && LINE_MARK_LAST_FILE!=found) {
            OBJ_WRITE_FILE_ENTRY(found);
            LINE_MARK_LAST_FILE=found;
        }
        PUT_CODE_CHAR(0xFF);
        PUT_CODE_CHAR(1);
        PUT_CODE_CHAR(((line>>12)&15)+'a');
        PUT_CODE_CHAR(((line>>8)&15)+'a');
        PUT_CODE_CHAR(((line>>4)&15)+'a');
        PUT_CODE_CHAR((line&15)+'a');
        PUT_CODE_CHAR((file==FUNCTION_SOURCE_FILE)+'0');
    }
}


/* EMIT_SEGMENT_END: closes the open segment: "name ends", and "parent ends" for a
   virtual segment. It ends a segment, not a procedure. */
static void near pascal EMIT_SEGMENT_END(void)
{
    register unsigned int selected;
    if (SELECTED_SEGDEF_ENTRY == 0)
        return;
    PUT_FAR_STRING(SEGDEF_W(SELECTED_SEGDEF_ENTRY, SEGDEF_NAME), (unsigned)&STRING_POOL_SEG);
    PUT_CODE_STRING((char far *)STR_ENDS);
    if (SEGDEF_W(SELECTED_SEGDEF_ENTRY, SEGDEF_PARENT_ID) != 0) {
        selected = FIND_SEGMENT(SEGDEF_W(SELECTED_SEGDEF_ENTRY, SEGDEF_PARENT_ID) & 0x7FFF);
        PUT_FAR_STRING(SEGDEF_W(selected, SEGDEF_NAME), (unsigned)&STRING_POOL_SEG);
        PUT_CODE_STRING((char far *)STR_ENDS);
    }
    SELECTED_SEGDEF_ENTRY = 0;
    DEBUG_STATE = 0;
}


/* EMIT_SIGNED_DECIMAL: writes a number in decimal with a '-' when negative. */
void far pascal EMIT_SIGNED_DECIMAL(int value)
{
    if (value < 0) {
        PUT_CODE_CHAR('-');
        value = -value;
    }
    EMIT_DECIMAL(value);
}


/* EMIT_DECIMAL: writes a number in decimal (recursive, most significant digit first). */
void far pascal EMIT_DECIMAL(register unsigned int value)
{
    if (value / 10)
        EMIT_DECIMAL(value / 10);
    PUT_CODE_CHAR(value % 10 + '0');
}
