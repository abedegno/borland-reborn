/* target: ovr182_C213UNIT */
/* Role: inline assembly: operand helpers for the encoder in INLINASM.ASM: decodes symbol
   operands, emits bytes, fixup operands and segment-override prefixes. Entry points:
   DECODE_ASM_SYMBOL, ASM_COLON_LABEL_STUB, EMIT_ASM_BYTE, EMIT_ASM_FIXUP_OPERAND,
   ASM_FLUSH_KIND2_STUB, EMIT_SEGMENT_PREFIX. Map of all sources: docs/SOURCE-MAP.md. */
/* opts: -mm -y -G -O -Z -p -Y */
/* Overview: the services BCC's resident inline assembler (INLINASM.ASM,
   ASM_ASSEMBLE_STATEMENT) calls back into while it assembles an asm statement straight
   to machine code (object mode).
   - DECODE_ASM_SYMBOL turns the coded name a front end put into the statement text in
     place of a C variable (C_ENCODE_ASM_SYMBOL in ASMENC.C, CPP_ENCODE_ASM_SYMBOL in
     ASMENC2.C) back into an operand: "@S" + 4 letters for a static or global symbol,
     "@V" + 4 letters for an auto or parameter (a variable table entry), each followed by a
     size letter. A letter stands for one hex digit ('a' = 0 ... 'p' = 15).
   - EMIT_ASM_BYTE, EMIT_ASM_FIXUP_OPERAND and EMIT_SEGMENT_PREFIX receive the assembled
     bytes, operands with fixups, and prefixed bytes.
   - ASM_COLON_LABEL_STUB and ASM_FLUSH_KIND2_STUB are entries that do nothing and return
     0 (success).
   A nonzero return value tells the assembler to stop with that error code. */
#ifndef TC101      /* 1.01 has no assembler of its own: asm needs TASM */
#include <dos.h>
#include "DATA.H"
#include "OPCODE.H"
#include "OMF.H"
#include "MSG.H"
#include "FIELDS.H"
#include "POOL.H"


/* What DECODE_ASM_SYMBOL gives the assembler for a coded name. */
struct Decoded { unsigned long zero;void far *operand;unsigned long value;int size,in_code_segment; };
extern unsigned int CODE_SEGMENT_ID; extern unsigned int VARIABLE_TABLE_SEG;
extern int (far pascal *SYMBOL_INDEX_HOOK)(unsigned int);
extern unsigned int (far pascal *GET_SYMBOL_SEGMENT_HOOK)(unsigned int);
extern void far cdecl REPORT_ERROR(unsigned int,char far *);
#define NIB(p,n) (((int)(signed char)(p)[n]-'a')&15)
#define HEX(p) ((NIB(p,0)<<12)|(NIB(p,1)<<8)|(NIB(p,2)<<4)|NIB(p,3))
/* DECODE_ASM_SYMBOL: text points one character before a coded name; out receives the
   operand. For "@S": operand = far pointer to the symbol's record in CSYM_POOL_SEG,
   value = its offset (SYMBOL_INDEX_HOOK), in_code_segment = 1 if it lies in the current
   code segment. For "@V" of a variable not in a register (VARF_IN_REGISTER clear):
   operand = -3 (marks a BP-relative operand), value = its frame offset, in_code_segment
   0; for a register variable these fields are left unchanged. size = the size letter's
   value, which is the low byte of the size of the variable's type (the encoders write
   it). Returns 0, or 5Ah after reporting "Undefined symbol" when the text is not a
   coded name. */
int far pascal DECODE_ASM_SYMBOL(char far *text,struct Decoded far *out)
{
    register unsigned int index;
    ++text;
    if(*text=='@') {
        out->zero=0L;
        ++text;
        if(*text++=='S') {
            index=HEX(text);
            out->operand=MK_FP(CSYM_POOL_SEG,index);
            out->value=(unsigned int)SYMBOL_INDEX_HOOK(index);
            out->in_code_segment=GET_SYMBOL_SEGMENT_HOOK(index)==CODE_SEGMENT_ID;
        } else {
            index=HEX(text);
            if(VAR_B(index,VAR_FLAGS)&VARF_IN_REGISTER)
                ;                       /* a register variable: nothing to do here */
            else {
                out->operand=(void far *)-3L;
                out->value=VAR_W(index,VAR_FRAME_OFFSET);
                out->in_code_segment=0;
            }
        }
        out->size=(unsigned char)text[4]-'a';
    } else {
        REPORT_ERROR(MSG_UNDEFINED_SYMBOL,text);
        return 0x5A;
    }
    return 0;
}
#undef NIB
#undef HEX


/* ASM_COLON_LABEL_STUB: the assembler calls it when a ':' follows the first word of a
   statement, with a far pointer into its work area (first the segment, second the
   offset). Does nothing; returns 0, and the assembler goes on. */
int far pascal ASM_COLON_LABEL_STUB(unsigned int first, unsigned int second)
{
    return 0;
}


extern void (far pascal *BYTE_HOOK)(unsigned char value);
extern unsigned int far pascal FIND_SEGMENT(unsigned int value);
extern void far pascal OBJ_PUT_CODE_BYTE(unsigned char value);

/* EMIT_ASM_BYTE: stores one assembled byte: to the data segment through BYTE_HOOK when
   the data segment is selected (an asm statement at file level), else into the code
   buffer. Returns 0. */
unsigned int far pascal EMIT_ASM_BYTE(unsigned char value)
{
    if (FIND_SEGMENT(DATA_SEGMENT_ID) == SELECTED_SEGDEF_ENTRY)
        BYTE_HOOK(value);
    else
        OBJ_PUT_CODE_BYTE(value);
    return 0;
}


extern void far pascal EMIT_CODE_WORD(unsigned int value);
extern void far pascal ADD_FIXUP(unsigned int, unsigned int);

/* EMIT_ASM_FIXUP_OPERAND: writes an operand that needs a fixup. form is the operand
   form: 0 or 1 gives FIX_OFFSET and one word, 2 gives FIX_SEGMENT and two words, 3 gives
   FIX_FAR_POINTER and one word (after a dd of a symbol the assembler sends the second
   word itself, as two bytes). symbol_segment:symbol is the far pointer
   DECODE_ASM_SYMBOL gave (symbol, its offset, is the symbol record; the segment is not
   used); value_low and value_high are the two words of the operand's value. Returns 0. */
unsigned int far pascal EMIT_ASM_FIXUP_OPERAND(char form, unsigned int symbol_segment,
                                 unsigned int symbol, unsigned int value_high,
                                 unsigned int value_low)
{
    /* kind is left unset when form is not 0..3. */
    register unsigned int kind;
    switch (form) {
    case 2:
        kind = FIX_SEGMENT;
        break;
    case 0:
        kind = FIX_OFFSET;
        break;
    case 1:
        kind = FIX_OFFSET;
        break;
    case 3:
        kind = FIX_FAR_POINTER;
        break;
    }
    ADD_FIXUP(kind, symbol);
    EMIT_CODE_WORD(value_low);
    if (kind == FIX_SEGMENT)
        EMIT_CODE_WORD(value_high);
    return 0;
}


/* ASM_FLUSH_KIND2_STUB: the assembler calls it for an output record of kind 2 (0 is a
   byte, for EMIT_ASM_BYTE; 1 an operand with a fixup, for EMIT_ASM_FIXUP_OPERAND; 3 a
   byte with prefixes, for EMIT_SEGMENT_PREFIX), with the record's first word and its
   far pointer. Does nothing; returns 0. */
int far pascal ASM_FLUSH_KIND2_STUB(unsigned int value, unsigned int pointer_segment, unsigned int pointer_offset)
{
    return 0;
}


extern void far pascal ADD_NAMED_FIXUP(char near *);
#define TEXT(n) ((char near *)(n))
/* EMIT_SEGMENT_PREFIX: writes the segment-override prefix byte prefix (3Eh DS, 26h ES,
   36h SS, 2Eh CS, or none) and then the instruction byte opcode. emulated set means
   an x87 instruction for the emulator: an FWAIT (9Bh) is written first, with fixups to
   the emulator symbols (FIARQQ/FJARQQ, FIERQQ, FISRQQ/FJSRQQ, FICRQQ/FJCRQQ, FIDRQQ
   without prefix) on the wait and prefix bytes, so the linker can patch them for the
   emulator. The assembler keeps prefix and emulated in one byte (emulated is bit 0).
   Returns 0. */
int far pascal EMIT_SEGMENT_PREFIX(unsigned char opcode,signed char prefix,unsigned char emulated)
{
    switch((int)prefix) {
    case 0x3E:
        if(emulated!=0) {
            ADD_NAMED_FIXUP(TEXT(STR_FIARQQ));OBJ_PUT_CODE_BYTE(0x9B);ADD_NAMED_FIXUP(TEXT(STR_FJARQQ));
        }
        OBJ_PUT_CODE_BYTE(0x3E);break;
    case 0x26:
        if(emulated!=0) {ADD_NAMED_FIXUP(TEXT(STR_FIERQQ));OBJ_PUT_CODE_BYTE(0x9B);}
        OBJ_PUT_CODE_BYTE(0x26);break;
    case 0x36:
        if(emulated!=0) {
            ADD_NAMED_FIXUP(TEXT(STR_FISRQQ));OBJ_PUT_CODE_BYTE(0x9B);ADD_NAMED_FIXUP(TEXT(STR_FJSRQQ));
        }
        OBJ_PUT_CODE_BYTE(0x36);break;
    case 0x2E:
        if(emulated!=0) {
            ADD_NAMED_FIXUP(TEXT(STR_FICRQQ));OBJ_PUT_CODE_BYTE(0x9B);ADD_NAMED_FIXUP(TEXT(STR_FJCRQQ));
        }
        OBJ_PUT_CODE_BYTE(0x2E);break;
    default:
        if(emulated!=0) {ADD_NAMED_FIXUP(TEXT(STR_FIDRQQ));OBJ_PUT_CODE_BYTE(0x9B);}
    }
    OBJ_PUT_CODE_BYTE(opcode);
    return 0;
}
#undef TEXT
#endif
