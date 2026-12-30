/* target: ovr115_C231UNIT */
/* opts: -mm -O -Z -p -Y -y */
/* Role: object output: EXTDEF and PUBDEF records with mangled names, and function debug
   records. Entry points: CPP_WRITE_OBJ_SYMBOLS, OBJ_PUT_SYMBOL_NAME. Map of all
   sources: docs/SOURCE-MAP.md. */
/* Overview: the external and public symbol records of an OMF object file, written at the
   end of a C++ compile (CPP_WRITE_OBJ_SYMBOLS, reached through the back end's hook
   table; OBJSYMS.C has the C version). Records are built with the OMFWRITE.C helpers:
   OBJ_RESET_RECORD starts a record body, OBJ_PUT_BYTE/WORD/INDEX/NAME add to it and
   OBJ_WRITE_RECORD(type) writes it. Record types used: 8Ch EXTDEF (external names),
   B0h COMDEF (communal variables), 90h PUBDEF (public names), B6h LPUBDEF (local
   public), 88h COMENT. The COMENT records carry Turbo Debugger information when -v is on:
   class E0h (type of an external), E1h (type of a public), ECh (a function), and
   A0h subtype 2 (an export definition, for _export functions).
   Several names are packed into one EXTDEF or COMDEF record. PENDING_EXTERN_RECORD_TYPE
   holds the type of the record being filled (0 none); it is written out when the type
   changes, when debug records must come in between, after 128 entries, and at the end.
   External names are numbered from 1 in output order; OBJ_EXTERN_INDEX is this external
   index counter (it starts at 1 in OPEN_SESSION_SOURCE), and each external's index is
   stored as its symbol offset (SET_SYMBOL_OFFSET_HOOK). Virtual segments (CPPCTOR.C,
   CPPFINAL.C) draw from the same counter, since they are written as B0h records and so
   take external indexes too; their segment id is SEGMENT_VIRTUAL + that index.
   Symbols are visited through the prepared storage records (node, 10 bytes apart, up to
   NODE_COUNT); GET_PREPARED_SYMBOL gives the C++ symbol behind each. Storage classes
   (SYM_STORAGE_CLASS >> 3) as used here: SC_GLOBAL public, SC_EXTERN external,
   SC_STATIC defined here. The flags of a prepared symbol are the PREPF_ bits;
   PREPF_AT_NAME marks a function that needs only a debug record. */
#include <dos.h>
#include "RTL.H"
#include "DATA.H"
#include "OMF.H"
#include "SYMCLASS.H"
#include "KIND.H"
#include "POOL.H"
#include "VERSION.H"


static void near pascal EMIT_FUNCTION_DEBUG_RECORD(unsigned int node);
static int near pascal ADD_EXTDEF_ENTRY(unsigned int node);
static void near pascal EMIT_PUBDEF_RECORD(unsigned int node,int flag);
#ifdef TC101
#define REGISTER_101 register           /* a variable that only 1.01 keeps in a register */
#else
#define REGISTER_101
#endif
extern unsigned char  OPTION_SOURCE_DEBUG;
extern signed char  OPTION_OVERLAY_CODE,OPTION_WINDOWS_MODE;
extern unsigned int (far pascal *GET_SYMBOL_SEGMENT_HOOK)(unsigned int);
extern void (far pascal *SET_SYMBOL_SEGMENT_HOOK)(unsigned int,unsigned int);
extern void (far pascal *SET_SYMBOL_OFFSET_HOOK)(unsigned int,unsigned int);
extern unsigned int (far pascal *SYMBOL_INDEX_HOOK)(unsigned int);
extern unsigned int far pascal GET_PREPARED_SYMBOL(unsigned int);
extern void far pascal OBJ_PUT_NAME(char far *);
extern void far pascal OBJ_RESET_RECORD(void);
extern void far pascal OBJ_PUT_BYTE(unsigned char);
extern void far pascal OBJ_WRITE_RECORD(unsigned char);
extern void far pascal BCC_SYMBOL_SWEEP(void);
/* CPP_WRITE_OBJ_SYMBOLS: writes all external, communal and public records of the
   module. base is added to the offset of static symbols that have no segment yet
   (placed in the data segment). First pass: EXTDEF/COMDEF entries for used externals,
   debug records for functions with PREPF_AT_NAME. If floating point was used
   (CODEF_FLOAT_USED) an extra EXTDEF for "__turboFloat" is written, which probably
   makes the linker pull in the floating-point start-up code. Second pass: PUBDEF for
   publics; for overlay or Windows code also LPUBDEF for far static functions whose
   address is taken (SYMF_ADDRESS_TAKEN), probably so the linker can make entry thunks
   for them. Then the -v symbol records (BCC_SYMBOL_SWEEP in DEBUGREC.C). */
void far pascal CPP_WRITE_OBJ_SYMBOLS(unsigned int base)
{
    int mode;
    register unsigned int node,type;
#ifdef TC101       /* 1.01 counts the records */
    unsigned int number;
#define EACH_NODE node=0,node+=10,number=1; number<=STORAGE_RECORD_COUNT; ++number,node+=10
#else
#define EACH_NODE node=0,node+=10; node<NODE_COUNT; node+=10
#endif
    OBJ_RESET_RECORD();
    PENDING_EXTERN_RECORD_TYPE=0;
    /* record 0 is skipped: the walk starts at node 10 */
    for(EACH_NODE) {
        type=GET_PREPARED_SYMBOL(node);
        if((SYM_B(type,SYM_STORAGE_CLASS)>>3)==SC_EXTERN) {
            if(CSYM_W(node,CSYM_PREP_FLAGS)&PREPF_AT_NAME) EMIT_FUNCTION_DEBUG_RECORD(node);
            else if((SYM_B(type,SYM_FLAGS)&(SFLAG_DEFINED|SFLAG_USED)) || (CSYM_W(node,CSYM_PREP_FLAGS)&PREPF_COMMUNAL)) mode=ADD_EXTDEF_ENTRY(node);
        } else if((SYM_B(type,SYM_STORAGE_CLASS)>>3)==SC_STATIC && (CSYM_W(node,CSYM_PREP_FLAGS)&PREPF_AT_NAME)) EMIT_FUNCTION_DEBUG_RECORD(node);
    }
    if(CODE_OUTPUT_FLAGS&CODEF_FLOAT_USED) {
        if(PENDING_EXTERN_RECORD_TYPE==OMF_COMDEF) {
            OBJ_WRITE_RECORD(mode);
            OBJ_RESET_RECORD();
        }
        OBJ_PUT_NAME(STR_TURBOFLOAT);
        OBJ_PUT_BYTE(0);
        OBJ_WRITE_RECORD(OMF_EXTDEF);
    } else if(PENDING_EXTERN_RECORD_TYPE) OBJ_WRITE_RECORD(PENDING_EXTERN_RECORD_TYPE);
    for(EACH_NODE) {
        type=GET_PREPARED_SYMBOL(node);
        switch(SYM_B(type,SYM_STORAGE_CLASS)>>3) {
        case SC_GLOBAL:
            EMIT_PUBDEF_RECORD(node,0);
            break;
        case SC_STATIC:
            if((SYM_B(type,SYM_FLAGS)&SFLAG_COMPILER_MADE) && !(SYM_B(type,SYM_FLAGS)&SFLAG_USED)) break;
            if(!GET_SYMBOL_SEGMENT_HOOK(node)) {
                SET_SYMBOL_SEGMENT_HOOK(node,DATA_SEGMENT_ID);
                SET_SYMBOL_OFFSET_HOOK(node,SYMBOL_INDEX_HOOK(node)+base);
            }
#ifdef TC101
            if(OPTION_OVERLAY_CODE) {
                if(TYPE_W(SYM_W(type,SYM_TYPE),TYPE_KIND)==TK_FUNCTION && (TYPE_B(SYM_W(type,SYM_TYPE),TYPE_FUNC_FLAGS)&FUNCF_FAR) && (SYM_B(type,SYM_FUNC_FLAGS)&SYMF_ADDRESS_TAKEN))
                    EMIT_PUBDEF_RECORD(node,1);
            }
#else
            if(OPTION_OVERLAY_CODE|OPTION_WINDOWS_MODE) {
                if(TYPE_W(SYM_W(type,SYM_TYPE),TYPE_KIND)==TK_FUNCTION && (TYPE_B(SYM_W(type,SYM_TYPE),TYPE_FUNC_FLAGS)&FUNCF_FAR) && (SYM_W(type,SYM_FUNC_FLAGS)&SYMF_ADDRESS_TAKEN))
                    EMIT_PUBDEF_RECORD(node,1);
            }
#endif
            break;
        }
    }
    if(OPTION_SOURCE_DEBUG) BCC_SYMBOL_SWEEP();
}


extern void far pascal OBJ_PUT_SYMBOL_NAME(unsigned int type,int flag);
#ifdef TC101
#define GET_TYPE_DEBUG_ID(type) TYPE_W(type,TYPE_DEBUG_ID)
#else
extern unsigned int far pascal GET_TYPE_DEBUG_ID(unsigned int);
#endif
extern unsigned int far pascal GET_PREPARED_FLAGS(unsigned int);
extern void far pascal OBJ_PUT_INDEX(unsigned int);
extern void far pascal OBJ_PUT_WORD(unsigned int);
extern void far pascal EMIT_DEBUG_METHOD_TYPE(unsigned int,unsigned int);
extern void far pascal EMIT_DEBUG_TYPE(unsigned int,unsigned int);
/* EMIT_FUNCTION_DEBUG_RECORD: writes a COMENT class ECh record for function node: name,
   debug type index and a flag byte (TDF_, when PREPF_DEBUG_FLAGS is set). With -v the
   function's type records come first. Skipped for an unused symbol (SFLAG_COMPILER_MADE
   without SFLAG_USED). Any pending EXTDEF/COMDEF is written out first. */
static void near pascal EMIT_FUNCTION_DEBUG_RECORD(unsigned int node)
{
    register unsigned int type,tp;
    type=GET_PREPARED_SYMBOL(node);
    tp=SYM_W(type,SYM_TYPE);
    if((SYM_B(type,SYM_STORAGE_CLASS)>>3)==SC_STATIC && (SYM_B(type,SYM_FLAGS)&SFLAG_COMPILER_MADE) && !(SYM_B(type,SYM_FLAGS)&SFLAG_USED)) return;
    if(PENDING_EXTERN_RECORD_TYPE) {
        OBJ_WRITE_RECORD(PENDING_EXTERN_RECORD_TYPE);
        OBJ_RESET_RECORD();
    }
    if(OPTION_SOURCE_DEBUG) {
        if(CPP_MODE && TYPE_W(tp,TYPE_KIND)==TK_FUNCTION && (SYM_B(type,SYM_FLAGS)&SFLAG_MEMBER))
            EMIT_DEBUG_METHOD_TYPE(type,GLOBAL_SCOPE_TAGS);
        else EMIT_DEBUG_TYPE(tp,GLOBAL_SCOPE_TAGS);
        OBJ_RESET_RECORD();
    }
    OBJ_PUT_WORD(COM_PUBLIC);
    OBJ_PUT_SYMBOL_NAME(type,0);
    OBJ_PUT_INDEX(GET_TYPE_DEBUG_ID(tp));
    if(GET_PREPARED_FLAGS(node)&PREPF_DEBUG_FLAGS) OBJ_PUT_BYTE(TYPE_B(tp,TYPE_CALL_CONV)==CC_INTERRUPT ? TDF_INTERRUPT : TDF_FUNCTION);
    else OBJ_PUT_BYTE(0);
    OBJ_WRITE_RECORD(OMF_COMENT);
    OBJ_RESET_RECORD();
    PENDING_EXTERN_RECORD_TYPE=0;
}


extern long far pascal TYPE_SIZE(unsigned int);
/* ADD_EXTDEF_ENTRY: adds external node to the pending EXTDEF record, or to a COMDEF
   record for a communal variable, and gives it the next external index. COMDEF entry:
   name, type index 0, then 61h (far: element count and element size) or 62h (near, in
   BSS: total size); a length is one byte up to 80h, else 81h + word or 88h + dword.
   With -v the record is written at once and followed by the type records and a COMENT
   class E0h. Returns the record type used (8Ch or B0h). */
static int near pascal ADD_EXTDEF_ENTRY(REGISTER_20 unsigned int node)
{
    int mode;
    register unsigned int type;
    type=GET_PREPARED_SYMBOL(node);
    mode=(CSYM_W(node,CSYM_PREP_FLAGS)&PREPF_COMMUNAL) ? OMF_COMDEF : OMF_EXTDEF;
    SET_SYMBOL_OFFSET_HOOK(node,OBJ_EXTERN_INDEX++);
    if(PENDING_EXTERN_RECORD_TYPE && PENDING_EXTERN_RECORD_TYPE!=mode) {
        OBJ_WRITE_RECORD(PENDING_EXTERN_RECORD_TYPE);
        OBJ_RESET_RECORD();
    }
    PENDING_EXTERN_RECORD_TYPE=mode;
    OBJ_PUT_SYMBOL_NAME(type,0);
    OBJ_PUT_BYTE(0);
    if(CSYM_W(node,CSYM_PREP_FLAGS)&PREPF_COMMUNAL) {
        REGISTER_101 unsigned int tp;
        unsigned long size;
        tp=SYM_W(type,SYM_TYPE);
        if(GET_SYMBOL_SEGMENT_HOOK(node)!=BSS_SEGMENT_ID) {
            OBJ_PUT_BYTE(COMDEF_FAR);
            size=1;
            while(TYPE_W(tp,TYPE_KIND)==TK_ARRAY) {
                size*=TYPE_UL(tp,TYPE_ARRAY_COUNT);
                tp=TYPE_W(tp,TYPE_TARGET);
            }
            if(size<=0x80) OBJ_PUT_BYTE(size);
            else if(size<=0x7fff) {
                OBJ_PUT_BYTE(COMDEF_WORD);
                OBJ_PUT_WORD(size);
            } else {
                OBJ_PUT_BYTE(COMDEF_DWORD);
                OBJ_PUT_WORD(size);
                OBJ_PUT_WORD(size>>16);
            }
        } else OBJ_PUT_BYTE(COMDEF_NEAR);
        size=TYPE_SIZE(tp);
        if(size<=0x80) OBJ_PUT_BYTE(size);
        else {
            OBJ_PUT_BYTE(COMDEF_WORD);
            OBJ_PUT_WORD(size);
        }
    }
    if(OPTION_SOURCE_DEBUG) {
        REGISTER_101 unsigned int tp;
        tp=SYM_W(type,SYM_TYPE);
        OBJ_WRITE_RECORD(mode);
        if(CPP_MODE && TYPE_W(tp,TYPE_KIND)==TK_FUNCTION && (SYM_B(type,SYM_FLAGS)&SFLAG_MEMBER))
            EMIT_DEBUG_METHOD_TYPE(type,GLOBAL_SCOPE_TAGS);
        else EMIT_DEBUG_TYPE(tp,GLOBAL_SCOPE_TAGS);
        if(CPP_MODE && (SYM_B(type,SYM_FLAGS)&SFLAG_MEMBER))
            EMIT_DEBUG_TYPE(SYM_W(SYM_W(type,SYM_OWNER_CLASS),SYM_TYPE),GLOBAL_SCOPE_TAGS);
        OBJ_RESET_RECORD();
        OBJ_PUT_WORD(COM_EXTERN_TYPE);
        OBJ_PUT_INDEX(GET_TYPE_DEBUG_ID(tp));
        OBJ_WRITE_RECORD(OMF_COMENT);
        OBJ_RESET_RECORD();
    } else if(!(OBJ_EXTERN_INDEX&0x7f)) {
        OBJ_WRITE_RECORD(mode);
        OBJ_RESET_RECORD();
    }
    return mode;
}


extern unsigned int far pascal FIND_SEGMENT(unsigned int);
/* EMIT_PUBDEF_RECORD: writes one PUBDEF record, or with is_local an LPUBDEF record, for
   node: group index (the segment's group, or 0), segment index, name, offset, type 0. A
   symbol without a segment is placed in the data segment, after the segment's current
   size. A symbol in a virtual segment (SEGMENT_VIRTUAL and up) gets no PUBDEF here.
   With -v and is_local 0 a COM_PUBLIC_TYPE with the type follows; an exported symbol
   also gets a COM_EXPORT. */
static void near pascal EMIT_PUBDEF_RECORD(REGISTER_20 unsigned int node,int is_local)
{
    int count;
    int segment;
    unsigned int handle;
    REGISTER_101 unsigned int tp;
    register unsigned int type;
    type=GET_PREPARED_SYMBOL(node);
    segment=GET_SYMBOL_SEGMENT_HOOK(node);
    if(!segment) segment=DATA_SEGMENT_ID;
    handle=FIND_SEGMENT(segment);
    count=SEGDEF_W(handle,SEGDEF_GROUP) ? SEGDEF_W(SEGDEF_W(handle,SEGDEF_GROUP),SEGDEF_GROUP) : 0;
#ifndef TC101       /* 1.01 has no virtual segments */
    if(segment<SEGMENT_VIRTUAL)
#endif
    {
        OBJ_RESET_RECORD();
        OBJ_PUT_BYTE(count);
        OBJ_PUT_BYTE(segment);
        if(!GET_SYMBOL_SEGMENT_HOOK(node)) {
            SET_SYMBOL_SEGMENT_HOOK(node,DATA_SEGMENT_ID);
            SET_SYMBOL_OFFSET_HOOK(node,SYMBOL_INDEX_HOOK(node)+SEGDEF_W(handle,SEGDEF_SIZE));
        }
        OBJ_PUT_SYMBOL_NAME(type,0);
        OBJ_PUT_WORD(SYMBOL_INDEX_HOOK(node));
        OBJ_PUT_BYTE(0);
        OBJ_WRITE_RECORD(is_local ? OMF_LPUBDEF : OMF_PUBDEF);
    }
    if(!is_local && OPTION_SOURCE_DEBUG) {
        tp=SYM_W(type,SYM_TYPE);
        if(CPP_MODE && TYPE_W(tp,TYPE_KIND)==TK_FUNCTION && (SYM_B(type,SYM_FLAGS)&SFLAG_MEMBER))
            EMIT_DEBUG_METHOD_TYPE(type,GLOBAL_SCOPE_TAGS);
        else EMIT_DEBUG_TYPE(tp,GLOBAL_SCOPE_TAGS);
        if(CPP_MODE && (SYM_B(type,SYM_FLAGS)&SFLAG_MEMBER))
            EMIT_DEBUG_TYPE(SYM_W(SYM_W(type,SYM_OWNER_CLASS),SYM_TYPE),GLOBAL_SCOPE_TAGS);
        OBJ_RESET_RECORD();
        OBJ_PUT_WORD(COM_PUBLIC_TYPE);
        OBJ_PUT_INDEX(GET_TYPE_DEBUG_ID(tp));
        if(TYPE_W(tp,TYPE_KIND)==TK_FUNCTION && (CSYM_W(node,CSYM_PREP_FLAGS)&PREPF_DEBUG_FLAGS)) count=TYPE_B(tp,TYPE_CALL_CONV)==CC_INTERRUPT ? TDF_INTERRUPT : TDF_FUNCTION;
        else count=0;
        OBJ_PUT_BYTE(count);
        OBJ_WRITE_RECORD(OMF_COMENT);
    }
#ifndef TC101       /* 1.01 has no _export */
    if(CSYM_W(node,CSYM_PREP_FLAGS)&PREPF_EXPORT) {
        OBJ_RESET_RECORD();
        OBJ_PUT_WORD(COM_EXPORT);
        OBJ_PUT_WORD(2);
        OBJ_PUT_SYMBOL_NAME(type,0);
        OBJ_PUT_BYTE(0);
        OBJ_WRITE_RECORD(OMF_COMENT);
    }
#endif
}


extern unsigned int NAME_POOL_SEG;
extern unsigned char OPTION_UNDERSCORES;
extern char far * far pascal MANGLE_SYMBOL_NAME(unsigned int);
/* OBJ_PUT_SYMBOL_NAME: adds the object-file spelling of a C++ symbol to the record as a
   length-prefixed name: the mangled name for members and C++-linkage functions
   (MANGLE_SYMBOL_NAME), the upper-case name for pascal names, else the name with a
   leading '_' under -u unless plain is set. The plain name is copied to BCC_DEBUG_NAME
   first. */
void far pascal OBJ_PUT_SYMBOL_NAME(register unsigned int symbol,int plain)
{
    char far *p;
    register int special;
    special=CPP_MODE && ((SYM_B(symbol,SYM_FLAGS)&SFLAG_MEMBER) || (TYPE_W(SYM_W(symbol,SYM_TYPE),TYPE_KIND)==TK_FUNCTION && SYM_W(symbol,SYM_LINKAGE)==1));
    p=special ? MANGLE_SYMBOL_NAME(symbol) : STRING_COPY(BCC_DEBUG_NAME,(char far *)MK_FP(
        *(unsigned int near *)NAME_W(SYM_W(symbol,SYM_NAME),NAME_TEXT_BANK),
        NAME_W(SYM_W(symbol,SYM_NAME),NAME_TEXT_OFFSET)));
    if(SYM_B(symbol,SYM_FLAGS)&SFLAG_PASCAL) {
        OBJ_PUT_BYTE(STRING_LENGTH(p));
        while(*p) OBJ_PUT_BYTE(RTL_TOUPPER((int)*p++));
    } else {
        if(!special && !plain && OPTION_UNDERSCORES) {
            OBJ_PUT_BYTE(STRING_LENGTH(p)+1);
            OBJ_PUT_BYTE('_');
        } else OBJ_PUT_BYTE(STRING_LENGTH(p));
        while(*p) OBJ_PUT_BYTE(*p++);
    }
}
