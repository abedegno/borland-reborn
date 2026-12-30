/* target: ovr169_C218UNIT */
/* Role: assembly text output (-S): externals and COMM declarations, function debug
   information, hex byte lists, symbol names. Entry points: C_WRITE_DEBUG_BYTES,
   C_WRITE_ASM_EXTERNALS, C_PUT_SYMBOL_NAME. Map of all sources: docs/SOURCE-MAP.md. */
/* opts: -mm -G -O -Z -p -Y */
#include <dos.h>
#include "RTL.H"
#include "DATA.H"
#include "OMF.H"
#include "SYMCLASS.H"
#include "KIND.H"
#include "POOL.H"


/* Overview: pieces of the assembly-text writer used when BCC writes a .asm file (-S, or
   -B where TASM assembles it). They are reached through the back end's hook table, not
   called by name. ASMSYMS.C does the same work on the C++ symbol records; this file
   reads the C front end's records (CSYM_POOL_SEG). Text goes out through
   PUT_CODE_STRING/PUT_CODE_CHAR;
   - C_WRITE_DEBUG_BYTES writes a debug record as "?debug C xx,xx,..." lines, the TASM
     directive that copies bytes into an object COMENT record.
   - C_WRITE_ASM_EXTERNALS walks the module's symbol records (the C_GLOBAL_SCOPE list in
     CSYM_POOL_SEG) at the end of the file and writes extrn, COMM, public, publicdll and
     equ lines, then the per-function ?debug lines when -v is on.
   - C_PUT_SYMBOL_NAME writes how a symbol is spelled in the assembly text. CSYM_CLASS
   holds an SC_ number: SC_STATIC is written under its plain name, SC_BLOCK_STATIC is
   data addressed from the d@ / b@ base labels. CSYM_FLAGS bits used: CFLAG_USED,
   CFLAG_ASSIGNED, CFLAG_PASCAL (name in upper case), CFLAG_TENTATIVE (COMM),
   CFLAG_AT_NAME (name written with a leading '@'). ES_W/ES_B read a word or byte at
   ES:offset. */

extern unsigned int DEBUG_STATE;
extern unsigned int far pascal OBJ_RECORD_BUFFER(void);
extern void far pascal PUT_CODE_STRING(char far *text);
extern void far pascal EMIT_HEX_BYTE(int value);

/* C_WRITE_DEBUG_BYTES: writes the bytes of the current object record buffer
   (OBJ_RECORD_BUFFER, skipping its first byte) as hex values after "\t?debug\tC ", 20
   per line, continued with "+\r\n\t?debug\tC ", ending with "\r\n". count is the record
   length (OBJ_WRITE_RECORD calls this through OBJ_RECORD_HOOK in assembly mode); the
   first byte, the COMENT attribute, is skipped, so count - 1 bytes are written. Unless
   the first byte written (the comment class) is E6h, DEBUG_STATE is set to FFFFh while
   the bytes are written, and restored after. */
void far pascal C_WRITE_DEBUG_BYTES(int count)
{
    register unsigned int index;
    unsigned int saved;
    register int out_count;

    saved = DEBUG_STATE;
    _AX = OBJ_RECORD_BUFFER();
    _AX++;
    index = _AX;
    if (*((unsigned char near *)index) != 0xE6)
        DEBUG_STATE = 0xFFFF;
    PUT_CODE_STRING((char far *)MK_FP(_DS, (unsigned)STR_DEBUG_C));
    out_count = 0;
    for (;;) {
        EMIT_HEX_BYTE(*((signed char near *)index));
        out_count++;
        index++;
        count--;
        if (count <= 1)
            break;
        if (out_count >= 20) {
            PUT_CODE_STRING((char far *)MK_FP(_DS, (unsigned)(STR_DEBUG_C_2)));
            out_count = 0;
        }
    }
    PUT_CODE_STRING((char far *)MK_FP(_DS, (unsigned)STR_CR_NL));
    DEBUG_STATE = saved;
}


static void near pascal EMIT_ASM_FUNCTION_DEBUG(unsigned int records);
extern unsigned int SCOPE_POOL_SEG; extern unsigned int NAME_POOL_SEG;
extern unsigned char OPTION_SOURCE_DEBUG;
extern signed char OPTION_UNDERSCORES;
#ifdef TC101
extern char near *ASM_TYPE_NAME_TABLE[];
#else
extern char far *ASM_TYPE_NAME_TABLE[];
#endif
extern void (far pascal *NAME_HOOK)(unsigned int);
extern unsigned int (far pascal *SIZE_OF_TYPE_CHECKED_HOOK)(unsigned int);
extern unsigned char (far pascal *SYMBOL_ELEMENT_KIND_HOOK)(unsigned int);
extern void far pascal PUT_CODE_CHAR(unsigned int);
extern void far pascal PUT_CODE_STRING(char far *);
extern void far pascal EMIT_COMM_DECLARATION(unsigned int,unsigned int,unsigned int,long);
extern void far pascal EMIT_DECIMAL(unsigned int);
extern void far pascal EMIT_SIGNED_DECIMAL(unsigned int);
#define TEXT(n) ((char near *)(n))
/* C_WRITE_ASM_EXTERNALS: end-of-module declarations for every used or assigned symbol:
   external (SC_EXTERN): "\textrn\tname:type" with the type word from
   ASM_TYPE_NAME_TABLE ("near" for a function placed in a segment), or a COMM
   declaration for a communal variable, with the element size and count of an array;
   public (SC_GLOBAL): "\tpublic\tname" or "\tpublicdll\tname" for an exported function;
   it then falls into the case of statics on purpose. A static at segment 0:
   "name\tequ\ts@+n", a name inside the string-literal block s@. Last, a static symbol
   whose public assembly spelling differs from its plain name (a pascal name with
   lower-case letters, or any name under -u) gets "public-spelling\tequ\tname"; the
   class is changed to SC_GLOBAL and back to SC_STATIC so NAME_HOOK writes both
   spellings. */
void far pascal C_WRITE_ASM_EXTERNALS(void)
{
#if defined(TC101) && !defined(IDE)
    register unsigned int symbol,number;
#else
    register unsigned int symbol,type_node;
    unsigned int number;
#ifdef TC101
    unsigned long product;
#else
    long product;
#endif
#endif
    unsigned int head;
    char far *p;
    head=SCOPE_W(C_GLOBAL_SCOPE,SCOPE_TAGS);
    symbol=head;
    while (symbol) {
        if (!(CSYM_W(symbol,CSYM_FLAGS)&(CFLAG_ASSIGNED|CFLAG_USED))) goto next;
            /* Note: case 1 has no break and continues into case 3. */
        switch ((unsigned int)CSYM_B(symbol,CSYM_CLASS)) {
        case SC_EXTERN:
#if !defined(TC101) || defined(IDE)     /* TCC.EXE 1.01 has no communal variables here */
            if (CSYM_W(symbol,CSYM_FLAGS)&CFLAG_TENTATIVE) {
#ifdef TC101                /* 1.01's IDE writes the whole line here */
                PUT_CODE_STRING(TEXT(STR_COMM));
                NAME_HOOK(symbol);
                PUT_CODE_CHAR(',');
#endif
                type_node=CSYM_W(symbol,CSYM_TYPE);
#ifdef TC101
                if (CSYM_W(symbol,CSYM_SEGMENT)!=BSS_SEGMENT_ID) PUT_CODE_STRING(TEXT(STR_FAR_4));
                else PUT_CODE_STRING(TEXT(STR_NEAR_5));
#endif
                product=1;
                while (TYPE_B(type_node,TYPE_C_KIND)==TK_ARRAY) {
                    product*=*((long far *)MK_FP(TYPE_POOL,type_node+TYPE_C_TARGET));
                    type_node=TYPE_W(type_node,TYPE_TARGET);
                }
#ifdef TC101
                EMIT_DECIMAL(SIZE_OF_TYPE_CHECKED_HOOK(type_node));
                PUT_CODE_CHAR(',');
                if (product>=0x10000L) {
                    EMIT_HEX_BYTE(product>>24);
                    EMIT_HEX_BYTE(product>>16);
                    EMIT_HEX_BYTE(product>>8);
                    EMIT_HEX_BYTE(product);
                    PUT_CODE_CHAR('H');
                } else EMIT_DECIMAL(product);
#else
                EMIT_COMM_DECLARATION(symbol,(CSYM_W(symbol,CSYM_SEGMENT)!=BSS_SEGMENT_ID),SIZE_OF_TYPE_CHECKED_HOOK(type_node),product);
#endif
            } else
#endif
            {
                PUT_CODE_STRING(TEXT(STR_EXTRN));
                NAME_HOOK(symbol);
                PUT_CODE_CHAR(':');
                number=SYMBOL_ELEMENT_KIND_HOOK(symbol);
                if (number==TK_FUNCTION && CSYM_W(symbol,CSYM_SEGMENT)!=SEGMENT_NONE)
                    PUT_CODE_STRING(TEXT(STR_NEAR_3));
                else PUT_CODE_STRING(ASM_TYPE_NAME_TABLE[number]);
            }
            PUT_CODE_STRING(TEXT(STR_CR_NL));
            break;
        case SC_GLOBAL:
#ifndef TC101       /* 1.01 has no _export */
            if (TYPE_B(CSYM_W(symbol,CSYM_TYPE),TYPE_C_KIND)==TK_FUNCTION && (TYPE_B(CSYM_W(symbol,CSYM_TYPE),TYPE_C_FUNC_FLAGS)&FUNCF_EXPORT))
                PUT_CODE_STRING(TEXT(STR_PUBLICDLL));
            else
#endif
            PUT_CODE_STRING(TEXT(STR_PUBLIC_2));
            NAME_HOOK(symbol);
            PUT_CODE_STRING(TEXT(STR_CR_NL));
        case SC_STATIC:
            if (CSYM_W(symbol,CSYM_SEGMENT)!=0)
                break;
            if (TYPE_B(CSYM_W(symbol,CSYM_TYPE),TYPE_C_KIND)==TK_FUNCTION)
                break;
            NAME_HOOK(symbol);
            PUT_CODE_STRING(TEXT(STR_EQU_S));
            EMIT_SIGNED_DECIMAL(CSYM_W(symbol,CSYM_OFFSET));
            PUT_CODE_STRING(TEXT(STR_CR_NL));
            break;
        }
        if (CSYM_B(symbol,CSYM_CLASS)==SC_STATIC &&
           CSYM_W(symbol,CSYM_SEGMENT)!=0) {
            if (CSYM_W(symbol,CSYM_FLAGS)&CFLAG_PASCAL) {
                _AX=*((unsigned int near *)NAME_W(CSYM_W(symbol,CSYM_NAME),NAME_TEXT_BANK));
                _DX=NAME_W(CSYM_W(symbol,CSYM_NAME),NAME_TEXT_OFFSET);
                p=(char far *)MK_FP(_AX,_DX);
                while (*p) {
                    if (CTYPE_BY_CHAR[(int)*p]&8) break;
                    ++p;
                }
                if (*p==0) goto next;
            } else if (OPTION_UNDERSCORES==0) goto next;
            CSYM_B(symbol,CSYM_CLASS)=SC_GLOBAL;
            NAME_HOOK(symbol);
            PUT_CODE_STRING(TEXT(STR_EQU));
            CSYM_B(symbol,CSYM_CLASS)=SC_STATIC;
            NAME_HOOK(symbol);
            PUT_CODE_STRING(TEXT(STR_CR_NL));
        }
next:
        symbol=CSYM_W(symbol,CSYM_NEXT);
    }
    /* first: the head of the symbol list walked above. */
    if (OPTION_SOURCE_DEBUG) EMIT_ASM_FUNCTION_DEBUG(head);
}
#undef TEXT


extern signed char  OPTION_MEMORY_MODEL;
extern void (far pascal *DEBUG_HEADER_DONE_HOOK)(void);
extern char far *far pascal NAME_TEXT_COPY(unsigned int);
extern void far pascal EMIT_DECIMAL(unsigned int);
#define RECORD_TYPE(r) FAR_W(CSYM_POOL_SEG,(r),CSYM_TYPE)
/* EMIT_ASM_FUNCTION_DEBUG: with -v: writes "\t?debug\tC EA01mm" (a Turbo Debugger
   header comment: class EAh, version 01, memory model with the -u flag in bit 3), calls
   DEBUG_HEADER_DONE_HOOK, then one "\t?debug\tF name typeindex flags" line per static
   function in the list records. flags is TDF_FUNCTION, or TDF_INTERRUPT, for symbols
   with CFLAG_HAS_DEFINITION, else 0. */
static void near pascal EMIT_ASM_FUNCTION_DEBUG(unsigned int records)
{
    unsigned char flags;
    register unsigned int record;
    PUT_CODE_STRING(STR_DEBUG_C);
    EMIT_HEX_BYTE(0xEA);
    PUT_CODE_STRING(STR_01);
    EMIT_HEX_BYTE(OPTION_MEMORY_MODEL|(OPTION_UNDERSCORES<<3));
    PUT_CODE_STRING(STR_CR_NL);
    DEBUG_HEADER_DONE_HOOK();
    for(record=records;record!=0;record=CSYM_W(record,CSYM_NEXT)) {
        if(CSYM_B(record,CSYM_CLASS)!=SC_STATIC) continue;
        if(TYPE_B(RECORD_TYPE(record),TYPE_C_KIND)!=TK_FUNCTION) continue;
        flags=0;
        if(CSYM_W(record,CSYM_FLAGS)&CFLAG_HAS_DEFINITION)
            flags |= TYPE_B(RECORD_TYPE(record),TYPE_C_CALL_CONV)==CC_INTERRUPT ? TDF_INTERRUPT : TDF_FUNCTION;
        PUT_CODE_STRING(STR_DEBUG_F);
        PUT_CODE_STRING(NAME_TEXT_COPY(CSYM_W(record,CSYM_NAME)));
        PUT_CODE_CHAR(' ');
        EMIT_DECIMAL(TYPE_W(RECORD_TYPE(record),TYPE_C_DEBUG_INDEX));
        PUT_CODE_CHAR(' ');
        EMIT_DECIMAL(flags);
        PUT_CODE_STRING(STR_CR_NL);
    }
}
#undef RECORD_TYPE


extern unsigned int NAME_POOL_SEG;
#define TEXT(n) ((char near *)(n))
#define NAME_WORD(r,n) FAR_W(NAME_POOL_SEG,FAR_W(CSYM_POOL_SEG,(r),CSYM_NAME),(n))
/* C_PUT_SYMBOL_NAME: writes the assembly spelling of symbol record node. A static of a
   block: "d@+n" (in the data segment) or "b@+n" (BSS), with "w" before the "+" when
   SYMBOL_ELEMENT_KIND_HOOK gives a kind above 2. Other classes: the name is copied to
   BCC_DEBUG_NAME; that of a static as it is; a pascal name in upper case; else with a
   leading '@' (CFLAG_AT_NAME) or '_' (under -u). */
void far pascal C_PUT_SYMBOL_NAME(register unsigned int node)
{
    char far *p;
#ifdef TC101
    p=STRING_COPY(TEXT(BCC_DEBUG_NAME),(char far *)MK_FP(
        *((unsigned int near *)NAME_WORD(node,4)),NAME_WORD(node,2)));
    if (CSYM_B(node,CSYM_CLASS)==SC_STATIC)
        PUT_CODE_STRING(p);
    else
#endif
    if (CSYM_B(node,CSYM_CLASS)==SC_BLOCK_STATIC) {
        if (CSYM_W(node,CSYM_SEGMENT)==DATA_SEGMENT_ID) PUT_CODE_STRING(TEXT(STR_D));
        else PUT_CODE_STRING(TEXT(STR_B));
        if (SYMBOL_ELEMENT_KIND_HOOK(node)>TK_UCHAR) PUT_CODE_CHAR('w');
        PUT_CODE_CHAR('+');
        EMIT_DECIMAL(CSYM_W(node,CSYM_OFFSET));
    } else {
#ifndef TC101
        p=STRING_COPY(TEXT(BCC_DEBUG_NAME),(char far *)MK_FP(
            *((unsigned int near *)NAME_WORD(node,4)),NAME_WORD(node,2)));
        if (CSYM_B(node,CSYM_CLASS)==SC_STATIC)
            PUT_CODE_STRING(p);
        else
#endif
        if (CSYM_W(node,CSYM_FLAGS)&CFLAG_PASCAL) {
            while (*p) {
                PUT_CODE_CHAR(RTL_TOUPPER((int)*p));
                ++p;
            }
        } else {
            if (CSYM_W(node,CSYM_FLAGS)&CFLAG_AT_NAME) {
#ifdef TC101       /* 1.01 marks such a name with '$' at its end */
                PUT_CODE_STRING(p);
                PUT_CODE_CHAR('$');
#else
                PUT_CODE_CHAR('@');
                PUT_CODE_STRING(p);
#endif
            } else {
                if (OPTION_UNDERSCORES) PUT_CODE_CHAR('_');
                PUT_CODE_STRING(p);
            }
        }
    }
}
#undef TEXT
#undef NAME_WORD
