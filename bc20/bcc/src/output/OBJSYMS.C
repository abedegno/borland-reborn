/* target: ovr137_C100UNIT */
/* Role: object output: OMF symbol records and Turbo Debugger comment records. Entry points:
   C_WRITE_OBJ_SYMBOLS, WRITE_LINKER_NAME, C_DEBUG_SCOPE_START, C_DEBUG_SCOPE_SYMBOLS,
   C_DEBUG_PARAMETERS, C_DEBUG_GLOBALS. Map of all sources: docs/SOURCE-MAP.md. */
/* opts: -mm -y -G -O -Z -p -Y */
/* opts101: -a -mm -y -G -O -Z -p -Y -k- */
/* Overview: symbol and Turbo Debugger records of the object file for C compiles; the
   C front end's twin of OBJPUBS.C and DEBUGREC.C. It reads the C symbol records
   (CSYM_POOL_SEG, the C global scope's list SCOPE_C_SYMBOLS) and C-layout types; note
   that the code reads the C layout's offset 3 (pointee, or array count as a long)
   through the C++ field name TYPE_C_TARGET.
   - C_WRITE_OBJ_SYMBOLS (end of module): EXTDEF/COMDEF records for used externals, the
     extra "__turboFloat" external when floating point was used, PUBDEF for publics,
     LPUBDEF for far static functions (overlay or Windows code), export COMENTs, and with
     -v the debug records of all module-level symbols.
   - C_DEBUG_SCOPE_SYMBOLS, C_DEBUG_PARAMETERS, C_DEBUG_SCOPE_START and
     C_DEBUG_GLOBALS write -v records as code is generated, through the hook
     table.
   Turbo Debugger information travels in COMENT (88h) records whose class byte follows a
   0 attribute byte: E0h type of an external, E1h type of a public, E2h struct members,
   E3h a type definition, E4h enum members, E5h a scope start, E6h a list of symbols,
   E7h end of a scope, EBh an external with type, ECh a public with type. Every type
   written gets a debug index (TYPE_C_DEBUG_INDEX) from DEBUG_TYPE_COUNTER. In an E6h
   list each symbol is: name, type index, a storage byte (0 static: group, segment,
   offset follow; else TDS_ numbers), and lists are cut every 63 entries. CSYM_CLASS
   holds an SC_ number, CSYM_FLAGS CFLAG_ bits; CFLAG_TENTATIVE makes an external
   communal. */
#include <dos.h>
#include "RTL.H"
#include "DATA.H"
#include "OMF.H"
#include "SYMCLASS.H"
#include "KIND.H"
#include "POOL.H"
#ifdef TC101       /* 1.01's C type record keeps the debug index at offset 2 */
#undef TYPE_C_DEBUG_INDEX
#define TYPE_C_DEBUG_INDEX 0x02
#endif


static void near pascal EMIT_TYPE_DEBUG_INFO(register unsigned int node);
static void near pascal EMIT_DEBUG_SYMBOL_ENTRY(register unsigned int node);
void far pascal WRITE_LINKER_NAME(unsigned int node);
static void near pascal WRITE_DEBUG_NAME(register unsigned int node);
extern unsigned int SCOPE_POOL_SEG;
extern unsigned char OPTION_SOURCE_DEBUG;
extern signed char OPTION_OVERLAY_CODE,OPTION_WINDOWS_MODE;
extern unsigned int (far pascal *SIZE_OF_TYPE_CHECKED_HOOK)(unsigned int);
extern unsigned int far pascal FIND_SEGMENT(unsigned int);
extern void far pascal OBJ_PUT_NAME(char far *);
extern void far pascal OBJ_RESET_RECORD(void);
extern void far pascal OBJ_PUT_BYTE(unsigned char);
extern void far pascal OBJ_WRITE_RECORD(unsigned char);
extern void far pascal OBJ_PUT_INDEX(unsigned int);
extern void far pascal OBJ_PUT_WORD(unsigned int);
#define KIND(n) FAR_B(CSYM_POOL_SEG,n,CSYM_CLASS)
#define TYPE(n) CSYM_W(n,CSYM_TYPE)
/* C_WRITE_OBJ_SYMBOLS: end-of-module symbol records for a C compile (see the overview).
   offset is added to the offset of symbols without a segment, which are placed in the
   data segment (probably after its initialized data). External indexes count from 1 in
   list order and are stored in CSYM_OFFSET. COMDEF entries: name, type 0, 61h far
   (element count, element size) or 62h near (size), lengths as one byte, 81h + word or
   88h + dword. */
void far pascal C_WRITE_OBJ_SYMBOLS(unsigned int offset)
{
    register unsigned int handle;
    unsigned long extent;
    unsigned int head,count,number,previous,format;
    register unsigned int record,item;
    unsigned int type;
    head=SCOPE_W(C_GLOBAL_SCOPE,SCOPE_C_SYMBOLS);
    OBJ_RESET_RECORD();
    previous=0;
    count=1;
    for(record=head;record;record=CSYM_W(record,CSYM_NEXT)) {
        if(KIND(record)==SC_EXTERN && (CSYM_W(record,CSYM_FLAGS)&CFLAG_USED)) {
            CSYM_W(record,CSYM_OFFSET)=count++;
            if(CSYM_W(record,CSYM_FLAGS)&CFLAG_TENTATIVE) format=OMF_COMDEF; else format=OMF_EXTDEF;
            if(previous && previous!=format) {
                OBJ_WRITE_RECORD((unsigned char)previous);
                OBJ_RESET_RECORD();
            }
            previous=format;
            WRITE_LINKER_NAME(record);
            OBJ_PUT_BYTE(0);
            if(CSYM_W(record,CSYM_FLAGS)&CFLAG_TENTATIVE) {
                item=TYPE(record);
                if(CSYM_W(record,CSYM_SEGMENT)!=BSS_SEGMENT_ID) {
                    OBJ_PUT_BYTE(COMDEF_FAR);
                    extent=1UL;
                    while(TYPE_B(item,TYPE_C_KIND)==TK_ARRAY) {
                        extent*=*(unsigned long far *)MK_FP(TYPE_POOL,item+TYPE_C_SIZE);
                        item=TYPE_W(item,TYPE_TARGET);
                    }
                    if(extent<=127UL) OBJ_PUT_BYTE((unsigned char)extent);
                    else if(extent<=32767UL) {
                        OBJ_PUT_BYTE(COMDEF_WORD);
                        OBJ_PUT_WORD((unsigned int)extent);
                    } else {
                        OBJ_PUT_BYTE(COMDEF_DWORD);
                        OBJ_PUT_WORD((unsigned int)extent);
                        OBJ_PUT_WORD((unsigned int)(extent>>16));
                    }
                } else OBJ_PUT_BYTE(COMDEF_NEAR);
                number=SIZE_OF_TYPE_CHECKED_HOOK(item);
                if(number<=127) OBJ_PUT_BYTE((unsigned char)number);
                else {OBJ_PUT_BYTE(COMDEF_WORD);OBJ_PUT_WORD(number);}
            }
            if(OPTION_SOURCE_DEBUG) {
                OBJ_WRITE_RECORD((unsigned char)format);
                EMIT_TYPE_DEBUG_INFO(TYPE(record));
                OBJ_RESET_RECORD();
                OBJ_PUT_WORD(COM_EXTERN_TYPE);
                OBJ_PUT_INDEX(TYPE_W(TYPE(record),TYPE_C_DEBUG_INDEX));
                OBJ_WRITE_RECORD(OMF_COMENT);
                OBJ_RESET_RECORD();
            } else if(!(count&127)) {
                OBJ_WRITE_RECORD((unsigned char)format);
                OBJ_RESET_RECORD();
            }
        }
    }
    /* Floating point used: add an EXTDEF for "__turboFloat", probably to pull in the
       floating-point support from the library. */
    if(CODE_OUTPUT_FLAGS&CODEF_FLOAT_USED) {
        if(previous==OMF_COMDEF) {OBJ_WRITE_RECORD((unsigned char)format);OBJ_RESET_RECORD();}
        OBJ_PUT_NAME((char near *)(STR_TURBOFLOAT_2));
        OBJ_PUT_BYTE(0);
        OBJ_WRITE_RECORD(OMF_EXTDEF);
    } else if(previous) OBJ_WRITE_RECORD((unsigned char)previous);
    for(record=head;record;record=CSYM_W(record,CSYM_NEXT)) {
        if(KIND(record)==SC_GLOBAL) {
            OBJ_RESET_RECORD();
            number=CSYM_W(record,CSYM_SEGMENT);
            if(!number) {
                CSYM_W(record,CSYM_SEGMENT)=number=DATA_SEGMENT_ID;
                CSYM_W(record,CSYM_OFFSET)+=offset;
            }
            handle=FIND_SEGMENT(number);
            if(SEGDEF_W(handle,SEGDEF_GROUP)) count=SEGDEF_W(SEGDEF_W(handle,SEGDEF_GROUP),SEGDEF_GROUP); else count=0;
            OBJ_PUT_BYTE((unsigned char)count);
            OBJ_PUT_BYTE((unsigned char)number);
            WRITE_LINKER_NAME(record);
            OBJ_PUT_WORD(CSYM_W(record,CSYM_OFFSET));
            OBJ_PUT_BYTE(0);
            OBJ_WRITE_RECORD(OMF_PUBDEF);
            if(OPTION_SOURCE_DEBUG) {
                type=TYPE(record);
                EMIT_TYPE_DEBUG_INFO(type);
                OBJ_RESET_RECORD();
                OBJ_PUT_WORD(COM_PUBLIC_TYPE);
                OBJ_PUT_INDEX(TYPE_W(type,TYPE_C_DEBUG_INDEX));
                if(TYPE_B(type,TYPE_C_KIND)==TK_FUNCTION && (CSYM_W(record,CSYM_FLAGS)&CFLAG_HAS_DEFINITION))
                    OBJ_PUT_BYTE(TYPE_B(type,TYPE_C_CALL_CONV)==CC_INTERRUPT? TDF_INTERRUPT : TDF_FUNCTION);
                else
                    OBJ_PUT_BYTE(0);
                OBJ_WRITE_RECORD(OMF_COMENT);
            }
#ifndef TC101       /* 1.01 has no _export */
            if(TYPE_B(TYPE(record),TYPE_C_KIND)==TK_FUNCTION && (TYPE_B(TYPE(record),TYPE_C_FUNC_FLAGS)&FUNCF_EXPORT)) {
                OBJ_RESET_RECORD();
                OBJ_PUT_WORD(COM_EXPORT);
                OBJ_PUT_WORD(2);
                WRITE_LINKER_NAME(record);
                OBJ_PUT_BYTE(0);
                OBJ_WRITE_RECORD(OMF_COMENT);
                record=record;
            }
#endif
        } else if(KIND(record)==SC_STATIC) {
            if(!CSYM_W(record,CSYM_SEGMENT)) {CSYM_W(record,CSYM_SEGMENT)=DATA_SEGMENT_ID;CSYM_W(record,CSYM_OFFSET)+=offset;}
#ifdef TC101
            if(OPTION_OVERLAY_CODE) {
#else
            if(OPTION_OVERLAY_CODE|OPTION_WINDOWS_MODE) {
#endif
                if(TYPE_B(TYPE(record),TYPE_C_KIND)!=TK_FUNCTION)
                    continue;
                if((TYPE_B(TYPE(record),TYPE_C_FUNC_FLAGS)&FUNCF_FAR)==0)
                    continue;
                if((CSYM_W(record,CSYM_FLAGS)&CFLAG_ADDRESS_TAKEN)==0)
                    continue;
                OBJ_RESET_RECORD();
                number=CSYM_W(record,CSYM_SEGMENT);
                handle=FIND_SEGMENT(number);
                if(SEGDEF_W(handle,SEGDEF_GROUP)) count=SEGDEF_W(SEGDEF_W(handle,SEGDEF_GROUP),SEGDEF_GROUP); else count=0;
                OBJ_PUT_BYTE((unsigned char)count);
                OBJ_PUT_BYTE((unsigned char)number);
                WRITE_LINKER_NAME(record);
                OBJ_PUT_WORD(CSYM_W(record,CSYM_OFFSET));
                OBJ_PUT_BYTE(0);
                OBJ_WRITE_RECORD(OMF_LPUBDEF);
            }
        }
    }
    /* -v: types of all statics, then E6h lists of statics, typedefs and tags. */
    if(OPTION_SOURCE_DEBUG) {
        for(record=head;record;record=CSYM_W(record,CSYM_NEXT))
            if(KIND(record)==SC_STATIC) EMIT_TYPE_DEBUG_INFO(TYPE(record));
        OBJ_RESET_RECORD(); OBJ_PUT_WORD(COM_SYMBOLS);
        count=1;
        for(record=head;record;record=CSYM_W(record,CSYM_NEXT)) {
            if(KIND(record)!=SC_STATIC)
                continue;
            if(!(count&63)) {OBJ_WRITE_RECORD(OMF_COMENT);OBJ_RESET_RECORD();OBJ_PUT_WORD(COM_SYMBOLS);count=1;}
            EMIT_DEBUG_SYMBOL_ENTRY(record);
            ++count;
        }
        for(record=head;record;record=CSYM_W(record,CSYM_NEXT)) {
            if(KIND(record)!=SC_TYPEDEF || !TYPE_W(TYPE(record),TYPE_C_DEBUG_INDEX))
                continue;
            if(!(count&63)) {OBJ_WRITE_RECORD(OMF_COMENT);OBJ_RESET_RECORD();OBJ_PUT_WORD(COM_SYMBOLS);count=1;}
            ++count;
            WRITE_DEBUG_NAME(CSYM_W(record,CSYM_NAME));
            OBJ_PUT_INDEX(TYPE_W(TYPE(record),TYPE_C_DEBUG_INDEX));
            OBJ_PUT_BYTE(TDS_TYPEDEF);
        }
        for(record=head;record;record=CSYM_W(record,CSYM_NEXT)) {
            if(KIND(record)!=SC_TAG || !TYPE(record) || !TYPE_W(TYPE(record),TYPE_C_DEBUG_INDEX) || !CSYM_W(record,CSYM_NAME))
                continue;
            if(!(count&63)) {OBJ_WRITE_RECORD(OMF_COMENT);OBJ_RESET_RECORD();OBJ_PUT_WORD(COM_SYMBOLS);count=1;}
            WRITE_DEBUG_NAME(CSYM_W(record,CSYM_NAME));
            OBJ_PUT_INDEX(TYPE_W(TYPE(record),TYPE_C_DEBUG_INDEX));
            OBJ_PUT_BYTE(TDS_TAG);
            ++count;
        }
        if(count>1) OBJ_WRITE_RECORD(OMF_COMENT);
    }
}
#undef KIND
#undef TYPE


static void near pascal EMIT_ENUM_DEBUG_INFO(unsigned int node);
static void near pascal EMIT_STRUCT_DEBUG_INFO(unsigned int node,unsigned int kind);
extern unsigned int NAME_POOL_SEG;
#define K(n) TYPE_B(n,TYPE_C_KIND)
#define NODE_NAME(n) ((char far *)MK_FP(*(unsigned int near *)FAR_W(NAME_POOL_SEG,FAR_W(CSYM_POOL_SEG,FAR_W(TYPE_POOL,n,TYPE_C_TAG_SYMBOL),CSYM_NAME),NAME_TEXT_BANK),FAR_W(NAME_POOL_SEG,FAR_W(CSYM_POOL_SEG,FAR_W(TYPE_POOL,n,TYPE_C_TAG_SYMBOL),CSYM_NAME),NAME_TEXT_OFFSET)))
/* EMIT_TYPE_DEBUG_INFO: writes the debug record (COMENT E3h) of C type node once,
   giving it the next debug index; types it refers to are written first (recursively).
   Record: index, name (the tag name or ""), size, then a type code: 22h enum (range
   8000h..7FFFh, with its member list in E4h), struct or union (members in COM_MEMBERS),
   array, near pointer (TD_BASED_PTR for a based pointer, with the base name), segment
   pointer, far (flag 0) or huge (flag 1) pointer, function (calling convention, far
   bit, varargs). A struct or union without a body gets index 1. Other kinds (scalars,
   which normally carry a fixed index already, see SET_TYPE_DEBUG_ID in INITTYPE.C) give
   the counter back and write nothing. */
static void near pascal EMIT_TYPE_DEBUG_INFO(register unsigned int node)
{
    int kind,bits;
    char far *name;
    if(TYPE_W(node,TYPE_C_DEBUG_INDEX)) return;
    name=(char near *)(STR_TURBOFLOAT_2+12);
    TYPE_W(node,TYPE_C_DEBUG_INDEX)=DEBUG_TYPE_COUNTER++;
    switch(K(node)) {
    case TK_ENUM:
        EMIT_ENUM_DEBUG_INFO(node);
        if(TYPE_W(node,TYPE_C_TAG_SYMBOL)) name=NODE_NAME(node);
        break;
    case TK_STRUCT:case TK_UNION:
        if(!TYPE_W(node,TYPE_C_MEMBERS)) {
            TYPE_W(node,TYPE_C_DEBUG_INDEX)=1;
            --DEBUG_TYPE_COUNTER;
            return;
        }
        kind=TYPE_B(node,TYPE_C_BYTE9)==1 ? TD_STRUCT : TD_UNION;
        EMIT_STRUCT_DEBUG_INFO(node,kind);
        if(TYPE_W(node,TYPE_C_TAG_SYMBOL)) name=NODE_NAME(node);
        break;
    case TK_ARRAY:
        EMIT_TYPE_DEBUG_INFO(TYPE_W(node,TYPE_TARGET));
        break;
    case TK_NEAR_PTR:
        if(TYPE_W(node,TYPE_C_MEMBERS)) ++DEBUG_TYPE_COUNTER;
    case TK_SEG_PTR:case TK_FAR_PTR:case TK_HUGE_PTR:case TK_FUNCTION:
        EMIT_TYPE_DEBUG_INFO(TYPE_W(node,TYPE_C_TARGET));
        break;
    default:
        --DEBUG_TYPE_COUNTER;
        return;
    }
    OBJ_RESET_RECORD();
    OBJ_PUT_WORD(COM_TYPE);
    OBJ_PUT_INDEX(TYPE_W(node,TYPE_C_DEBUG_INDEX));
    OBJ_PUT_NAME(name);
    OBJ_PUT_WORD(SIZE_OF_TYPE_CHECKED_HOOK(node));
    switch(K(node)) {
    case TK_ENUM:
        OBJ_PUT_BYTE(TD_ENUM);OBJ_PUT_BYTE(0);OBJ_PUT_WORD(0x8000);OBJ_PUT_WORD(0x7fff);
        ++DEBUG_TYPE_COUNTER;
        break;
    case TK_STRUCT:case TK_UNION:
        OBJ_PUT_BYTE(kind);
        break;
    case TK_ARRAY:
        OBJ_PUT_BYTE(TD_ARRAY);
        OBJ_PUT_INDEX(TYPE_W(TYPE_W(node,TYPE_TARGET),TYPE_C_DEBUG_INDEX));
        break;
    case TK_NEAR_PTR:
        if(TYPE_W(node,TYPE_C_MEMBERS))
            OBJ_PUT_BYTE(TD_BASED_PTR);
        else
            OBJ_PUT_BYTE(TD_NEAR_PTR);
        OBJ_PUT_INDEX(TYPE_W(TYPE_W(node,TYPE_C_TARGET),TYPE_C_DEBUG_INDEX));
        if(TYPE_W(node,TYPE_C_MEMBERS)) {
            STRING_COPY(BCC_DEBUG_NAME,AT_NAME(POOL_HASH,TYPE_W(node,TYPE_C_MEMBERS)));
            OBJ_PUT_NAME(BCC_DEBUG_NAME);
        } else {
            OBJ_PUT_BYTE(TYPE_B(node,TYPE_C_FUNC_FLAGS));
            node=node;
        }
        break;
    case TK_SEG_PTR:
        OBJ_PUT_BYTE(TD_SEG_PTR);
        OBJ_PUT_INDEX(TYPE_W(TYPE_W(node,TYPE_C_TARGET),TYPE_C_DEBUG_INDEX));
        OBJ_PUT_BYTE(0);
        break;
    case TK_FAR_PTR:
        OBJ_PUT_BYTE(TD_FAR_PTR);
        OBJ_PUT_INDEX(TYPE_W(TYPE_W(node,TYPE_C_TARGET),TYPE_C_DEBUG_INDEX));
        OBJ_PUT_BYTE(0);
        break;
    case TK_HUGE_PTR:
        OBJ_PUT_BYTE(TD_FAR_PTR);
        OBJ_PUT_INDEX(TYPE_W(TYPE_W(node,TYPE_C_TARGET),TYPE_C_DEBUG_INDEX));
        OBJ_PUT_BYTE(1);
        break;
    case TK_FUNCTION:
        bits=((signed char)TYPE_B(node,TYPE_C_CALL_CONV)-1)&3;
        if(TYPE_B(node,TYPE_C_FUNC_FLAGS)&FUNCF_FAR) bits|=4;
        OBJ_PUT_BYTE(TD_FUNCTION);
        OBJ_PUT_INDEX(TYPE_W(TYPE_W(node,TYPE_C_TARGET),TYPE_C_DEBUG_INDEX));
        OBJ_PUT_BYTE(bits);
        OBJ_PUT_BYTE(TYPE_B(node,TYPE_C_FUNC_FLAGS)&FUNCF_ELLIPSIS ? 1 : 0);
        break;
    }
    OBJ_WRITE_RECORD(OMF_COMENT);
}
#undef K
#undef NODE_NAME


extern int far pascal OBJ_RECORD_LENGTH(void);
/* EMIT_ENUM_DEBUG_INFO: COMENT E4h list of enum members: a flag byte (80h on the last),
   name, value (the member's MEMB_FLAGS word holds the value in the C layout). Records
   are cut at about 210 bytes. */
static void near pascal EMIT_ENUM_DEBUG_INFO(unsigned int node)
{
    register unsigned int member;
    OBJ_RESET_RECORD();
    OBJ_PUT_WORD(COM_ENUM_MEMBERS);
    _BX=node;
    member=TYPE_W(_BX,TYPE_C_MEMBERS);
    while(member) {
        if(OBJ_RECORD_LENGTH()>210) {
            OBJ_WRITE_RECORD(OMF_COMENT);
            OBJ_RESET_RECORD();
            OBJ_PUT_WORD(COM_ENUM_MEMBERS);
        }
        OBJ_PUT_BYTE(MEMBER_W(member,MEMB_NEXT) ? 0 : TDM_LAST);
        WRITE_DEBUG_NAME(MEMBER_W(member,MEMB_NAME));
        OBJ_PUT_WORD(MEMBER_W(member,MEMB_FLAGS));
        member=MEMBER_W(member,MEMB_NEXT);
    }
    OBJ_WRITE_RECORD(OMF_COMENT);
}


extern signed char BCC_PACK_FLAG;
/* EMIT_STRUCT_DEBUG_INFO: COMENT E2h list of struct or union members: types first, then
   per member a byte (bit width for a bit field, 80h added on the last member), name and
   type index. For a struct, gaps before a member's offset are written as a padding
   entry (gap in bits and two zero bytes). Bit fields advance the position by bytes, or
   by words when BCC_PACK_FLAG is set. Records are cut at about 214 bytes. */
static void near pascal EMIT_STRUCT_DEBUG_INFO(unsigned int node,unsigned int kind)
{
    int delta,bits;
    register unsigned int member;
    register unsigned int position=0;
    bits=0;
    member=TYPE_W(node,TYPE_C_MEMBERS);
    while(member) {
        EMIT_TYPE_DEBUG_INFO(MEMBER_W(member,MEMB_C_TYPE));
        member=MEMBER_W(member,MEMB_NEXT);
    }
    OBJ_RESET_RECORD();
    OBJ_PUT_WORD(COM_MEMBERS);
    member=TYPE_W(node,TYPE_C_MEMBERS);
    while(member) {
        if(kind==TD_STRUCT && MEMBER_W(member,MEMB_FLAGS)!=position) {
            delta=MEMBER_W(member,MEMB_FLAGS)-position;
            OBJ_PUT_BYTE((unsigned char)delta*8-(unsigned char)bits);
            OBJ_PUT_BYTE(0);
            OBJ_PUT_BYTE(0);
            position=MEMBER_W(member,MEMB_FLAGS);
            bits=0;
        }
        if(OBJ_RECORD_LENGTH()>214) {
            OBJ_WRITE_RECORD(OMF_COMENT);
            OBJ_RESET_RECORD();
            OBJ_PUT_WORD(COM_MEMBERS);
        }
        if(MEMBER_B(member,MEMB_C_BIT_WIDTH)==0) {
            OBJ_PUT_BYTE(MEMBER_W(member,MEMB_NEXT) ? 0 : TDM_LAST);
            position+=SIZE_OF_TYPE_CHECKED_HOOK(MEMBER_W(member,MEMB_C_TYPE));
            bits=0;
            WRITE_DEBUG_NAME(MEMBER_W(member,MEMB_NAME));
            OBJ_PUT_INDEX(TYPE_W(MEMBER_W(member,MEMB_C_TYPE),TYPE_C_DEBUG_INDEX));
        } else {
            delta=(signed char)MEMBER_B(member,MEMB_C_BIT_WIDTH);
            OBJ_PUT_BYTE((unsigned char)delta+(MEMBER_W(member,MEMB_NEXT) ? 0 : TDM_LAST));
            bits+=delta;
            if(BCC_PACK_FLAG) {
                if(bits>=16) {position+=2;bits=0;}
            } else {
                while(bits>=8) {position++;bits-=8;}
            }
            WRITE_DEBUG_NAME(MEMBER_W(member,MEMB_NAME));
            OBJ_PUT_INDEX(TYPE_W(MEMBER_W(member,MEMB_C_TYPE),TYPE_C_DEBUG_INDEX));
        }
        member=MEMBER_W(member,MEMB_NEXT);
    }
    OBJ_WRITE_RECORD(OMF_COMENT);
}


extern unsigned char COMPILER_MODE;
#define TYPE(n) FAR_W(CSYM_POOL_SEG,n,CSYM_TYPE)
/* EMIT_DEBUG_SYMBOL_ENTRY: appends one static symbol to an E6h list: name, type index,
   flag byte (TDF_ for functions with CFLAG_HAS_DEFINITION), group, segment and offset.
   Functions are skipped in assembly mode. */
static void near pascal EMIT_DEBUG_SYMBOL_ENTRY(register unsigned int node)
{
    unsigned char flags=0;
    register unsigned int segment;
    if(TYPE_B(TYPE(node),TYPE_C_KIND)==TK_FUNCTION) {
        if(COMPILER_MODE) return;
        if(CSYM_W(node,CSYM_FLAGS)&CFLAG_HAS_DEFINITION)
            flags|=TYPE_B(TYPE(node),TYPE_C_CALL_CONV)==CC_INTERRUPT ? TDF_INTERRUPT : TDF_FUNCTION;
    }
    WRITE_DEBUG_NAME(CSYM_W(node,CSYM_NAME));
    OBJ_PUT_INDEX(TYPE_W(TYPE(node),TYPE_C_DEBUG_INDEX));
    OBJ_PUT_BYTE(flags);
    segment=FIND_SEGMENT(CSYM_W(node,CSYM_SEGMENT));
    OBJ_PUT_INDEX(SEGDEF_W(segment,SEGDEF_GROUP) ? SEGDEF_W(SEGDEF_W(segment,SEGDEF_GROUP),SEGDEF_GROUP) : 0);
    OBJ_PUT_INDEX(SEGDEF_W(segment,SEGDEF_INDEX));
    OBJ_PUT_WORD(CSYM_W(node,CSYM_OFFSET));
}
#undef TYPE


extern unsigned char OPTION_UNDERSCORES;
/* WRITE_LINKER_NAME: appends the linker spelling of C symbol node as a length-prefixed
   name: upper case for pascal, '@' prefix for CFLAG_AT_NAME, else '_' prefix under -u. */
void far pascal WRITE_LINKER_NAME(unsigned int node)
{
    char far *p;
    register unsigned int symbol=node;
    p=STRING_COPY(BCC_DEBUG_NAME,(char far *)MK_FP(
        *(unsigned int near *)NAME_W(CSYM_W(symbol,CSYM_NAME),NAME_TEXT_BANK),
        NAME_W(CSYM_W(symbol,CSYM_NAME),NAME_TEXT_OFFSET)));
    if(CSYM_W(symbol,CSYM_FLAGS)&CFLAG_PASCAL) {
        OBJ_PUT_BYTE(STRING_LENGTH(p));
        while(*p) OBJ_PUT_BYTE(RTL_TOUPPER((int)*p++));
    } else if(CSYM_W(symbol,CSYM_FLAGS)&CFLAG_AT_NAME) {
        OBJ_PUT_BYTE(STRING_LENGTH(p)+1);
#ifdef TC101       /* 1.01 writes its sigil after the name, not before it */
        while(*p) OBJ_PUT_BYTE(*p++);
        OBJ_PUT_BYTE('$');
#else
        OBJ_PUT_BYTE('@');
        while(*p) OBJ_PUT_BYTE(*p++);
#endif
    } else {
        if(OPTION_UNDERSCORES) {
            OBJ_PUT_BYTE(STRING_LENGTH(p)+1);
            OBJ_PUT_BYTE('_');
        } else OBJ_PUT_BYTE(STRING_LENGTH(p));
        while(*p) OBJ_PUT_BYTE(*p++);
    }
}


extern unsigned char CODE_SEGMENT_ID;
/* C_DEBUG_SCOPE_START: writes COMENT E5h with the code segment and this offset: the
   start of a scope. */
void far pascal C_DEBUG_SCOPE_START(unsigned int offset)
{
    OBJ_RESET_RECORD();
    OBJ_PUT_WORD(COM_SCOPE_START);
    OBJ_PUT_BYTE(CODE_SEGMENT_ID);
    OBJ_PUT_WORD(offset);
    OBJ_WRITE_RECORD(OMF_COMENT);
}


static void near pascal EMIT_DEBUG_SYMBOLS_END(void);
extern int far pascal DEBUG_REGISTER_CODE(signed char);
/* C_DEBUG_SCOPE_SYMBOLS: writes the debug symbols of a C scope as E6h records (types
   first) and closes the scope with an E7h record holding the current code offset (not
   in assembly mode). scope -2 only writes the E7h end. Skipped: externals, statics,
   enum constants, and autos that are neither in a register nor used. */
void far pascal C_DEBUG_SCOPE_SYMBOLS(int scope)
{
    register unsigned int record,segment;
    int count;
    if(scope==-2) {
        _AX=(int)(signed char)COMPILER_MODE;
        if(!_AX) {
            EMIT_DEBUG_SYMBOLS_END();
            _AX=_AX;
        }
        return;
    }
    for(record=SCOPE_W(scope,SCOPE_C_SYMBOLS);record;record=CSYM_W(record,CSYM_NEXT)) {
        if(CSYM_B(record,CSYM_CLASS)==SC_AUTO && !(CSYM_W(record,CSYM_FLAGS)&CFLAG_IN_REGISTER) && !(CSYM_W(record,CSYM_FLAGS)&(CFLAG_ASSIGNED|CFLAG_USED))) continue;
        if(CSYM_B(record,CSYM_CLASS)==SC_EXTERN || CSYM_B(record,CSYM_CLASS)==SC_STATIC || CSYM_B(record,CSYM_CLASS)==SC_ENUM_CONST || !CSYM_W(record,CSYM_NAME))
            continue;
        if(CSYM_W(record,CSYM_TYPE)) EMIT_TYPE_DEBUG_INFO(CSYM_W(record,CSYM_TYPE));
    }
    OBJ_RESET_RECORD();
    OBJ_PUT_WORD(COM_SYMBOLS);
    record=SCOPE_W(scope,SCOPE_C_SYMBOLS);
    count=1;
    for(;record;record=CSYM_W(record,CSYM_NEXT)) {
        if(CSYM_B(record,CSYM_CLASS)==SC_AUTO && !(CSYM_W(record,CSYM_FLAGS)&CFLAG_IN_REGISTER) && !(CSYM_W(record,CSYM_FLAGS)&(CFLAG_ASSIGNED|CFLAG_USED))) continue;
        if(!CSYM_W(record,CSYM_TYPE) || !CSYM_W(record,CSYM_NAME)) continue;
        if(CSYM_B(record,CSYM_CLASS)==SC_EXTERN || CSYM_B(record,CSYM_CLASS)==SC_STATIC || CSYM_B(record,CSYM_CLASS)==SC_ENUM_CONST) continue;
        if(!(count&0x3f)) {
            OBJ_WRITE_RECORD(OMF_COMENT);
            OBJ_RESET_RECORD();
            OBJ_PUT_WORD(COM_SYMBOLS);
            count=1;
        }
        ++count;
        WRITE_DEBUG_NAME(CSYM_W(record,CSYM_NAME));
        OBJ_PUT_INDEX(TYPE_W(CSYM_W(record,CSYM_TYPE),TYPE_C_DEBUG_INDEX));
        switch(CSYM_B(record,CSYM_CLASS)) {
        case SC_BLOCK_STATIC:
            OBJ_PUT_BYTE(0);
            segment=FIND_SEGMENT(CSYM_W(record,CSYM_SEGMENT));
            OBJ_PUT_INDEX(SEGDEF_W(segment,SEGDEF_GROUP) ? SEGDEF_W(SEGDEF_W(segment,SEGDEF_GROUP),SEGDEF_GROUP) : 0);
            OBJ_PUT_INDEX(SEGDEF_W(segment,SEGDEF_INDEX));
            OBJ_PUT_WORD(CSYM_W(record,CSYM_OFFSET));
            break;
        case SC_AUTO:
            if(CSYM_W(record,CSYM_FLAGS)&CFLAG_IN_REGISTER) {
                OBJ_PUT_BYTE(TDS_REGISTER);
                OBJ_PUT_BYTE(DEBUG_REGISTER_CODE(CSYM_B(record,CSYM_SEGMENT)));
            } else {
                OBJ_PUT_BYTE(TDS_FRAME);
                OBJ_PUT_WORD(CSYM_W(record,CSYM_OFFSET));
            }
            break;
        case SC_PARAM:
            if(CSYM_W(record,CSYM_FLAGS)&CFLAG_IN_REGISTER) {
                OBJ_PUT_BYTE(TDS_REGISTER|TDS_PARAMETER);
                OBJ_PUT_BYTE(DEBUG_REGISTER_CODE(CSYM_B(record,CSYM_SEGMENT)));
            } else {
                OBJ_PUT_BYTE(TDS_FRAME|TDS_PARAMETER);
                OBJ_PUT_WORD(CSYM_W(record,CSYM_OFFSET));
            }
            break;
        case SC_TYPEDEF: OBJ_PUT_BYTE(TDS_TYPEDEF); break;
        case SC_TAG: OBJ_PUT_BYTE(TDS_TAG); 
        }
    }
    if(count>1) OBJ_WRITE_RECORD(OMF_COMENT);
    if(!((int)(signed char)COMPILER_MODE)) EMIT_DEBUG_SYMBOLS_END();
}


extern unsigned int VARIABLE_TABLE_SEG;
/* C_DEBUG_PARAMETERS: writes the parameters of the current function (variable table
   entries of kind SC_PARAM in the outer scope block, walked from the end) as an E6h
   list, stored as TDS_PARAMETER|TDS_FRAME, with their frame offsets. A float parameter
   of a function without prototype list (CODEGEN_PARAM_LIST 0) is given the type index
   of double, since it is passed as a double. Variable table entries are 29 bytes
   (FIELDS.H VAR_*). */
void far pascal C_DEBUG_PARAMETERS(void)
{
    register unsigned int variable;
    register int count;
    for(variable=2;variable<VARIABLE_TABLE_END;variable+=VAR_SIZE) {
        if(VAR_B(variable,VAR_SYMBOL_KIND)!=SC_PARAM)
            continue;
        _ES=VARIABLE_TABLE_SEG;
        if(!CSYM_W(ES_W(variable,VAR_SYMBOL),CSYM_NAME))
            continue;
        EMIT_TYPE_DEBUG_INFO(VAR_W(variable,VAR_TYPE));
    }
    OBJ_RESET_RECORD();
    OBJ_PUT_WORD(COM_SYMBOLS);
    count=1;
    variable=VARIABLE_TABLE_END;
    while(variable>2) {
        variable-=VAR_SIZE;
        if(VAR_B(variable,VAR_SYMBOL_KIND)!=SC_PARAM) continue;
        if(!CSYM_W(VAR_W(variable,VAR_SYMBOL),CSYM_NAME)) continue;
        if(VAR_W(variable,VAR_SCOPE_BLOCK)!=FUNCTION_OUTER_SCOPE_BLOCK) continue;
        if(!(count&0x3F)) {
            OBJ_WRITE_RECORD(OMF_COMENT);
            OBJ_RESET_RECORD();
            OBJ_PUT_WORD(COM_SYMBOLS);
            count=1;
        }
        count++;
        WRITE_DEBUG_NAME(CSYM_W(VAR_W(variable,VAR_SYMBOL),CSYM_NAME));
        if(TYPE_B(VAR_W(variable,VAR_TYPE),TYPE_C_KIND)==TK_FLOAT && !CODEGEN_PARAM_LIST) OBJ_PUT_BYTE(TYPE_ID_DOUBLE);
        else OBJ_PUT_INDEX(TYPE_W(VAR_W(variable,VAR_TYPE),TYPE_C_DEBUG_INDEX));
        OBJ_PUT_BYTE(TDS_FRAME|TDS_PARAMETER);
        OBJ_PUT_WORD(VAR_W(variable,VAR_FRAME_OFFSET));
    }
    if(count>1) OBJ_WRITE_RECORD(OMF_COMENT);
}


/* EMIT_DEBUG_SYMBOLS_END: COMENT E7h with the current size of the selected segment: the end of a scope. */
static void near pascal EMIT_DEBUG_SYMBOLS_END(void)
{
    unsigned int saved;
    saved=*(unsigned int far *)MK_FP(SEGDEF_POOL_SEG,SELECTED_SEGDEF_ENTRY+SEGDEF_SIZE);
    OBJ_RESET_RECORD();
    OBJ_PUT_WORD(COM_SCOPE_END);
    OBJ_PUT_WORD(saved);
    OBJ_WRITE_RECORD(OMF_COMENT);
}


#define KIND(n) FAR_B(CSYM_POOL_SEG,n,CSYM_CLASS)
#define TYPE(n) CSYM_W(n,CSYM_TYPE)
/* C_DEBUG_GLOBALS: debug records for all module-level symbols without writing
   EXTDEF/PUBDEF (probably for assembly output, where TASM writes those): EBh for used
   externals and ECh for publics, each with type; then the E6h lists of statics,
   typedefs and tags as in C_WRITE_OBJ_SYMBOLS. */
void far pascal C_DEBUG_GLOBALS(void)
{
    unsigned int head;
    register unsigned int record;
    register int count;
    head=SCOPE_W(C_GLOBAL_SCOPE,SCOPE_C_SYMBOLS);
    for(record=head;record;record=CSYM_W(record,CSYM_NEXT)) {
        if(KIND(record)==SC_EXTERN && (CSYM_W(record,CSYM_FLAGS)&CFLAG_USED)) {
            EMIT_TYPE_DEBUG_INFO(TYPE(record));
            OBJ_RESET_RECORD(); OBJ_PUT_WORD(COM_EXTERN);
            WRITE_LINKER_NAME(record);
            OBJ_PUT_INDEX(TYPE_W(TYPE(record),TYPE_C_DEBUG_INDEX));
            OBJ_WRITE_RECORD(OMF_COMENT);
        } else if(KIND(record)==SC_GLOBAL) {
            EMIT_TYPE_DEBUG_INFO(TYPE(record));
            OBJ_RESET_RECORD(); OBJ_PUT_WORD(COM_PUBLIC);
            WRITE_LINKER_NAME(record);
            OBJ_PUT_INDEX(TYPE_W(TYPE(record),TYPE_C_DEBUG_INDEX));
            if(TYPE_B(TYPE(record),TYPE_C_KIND)==TK_FUNCTION && (CSYM_W(record,CSYM_FLAGS)&CFLAG_HAS_DEFINITION))
                OBJ_PUT_BYTE(TYPE_B(TYPE(record),TYPE_C_CALL_CONV)==CC_INTERRUPT ? TDF_INTERRUPT : TDF_FUNCTION);
            else
                OBJ_PUT_BYTE(0);
            OBJ_WRITE_RECORD(OMF_COMENT);
        } else if(KIND(record)==SC_STATIC) EMIT_TYPE_DEBUG_INFO(TYPE(record));
    }
    OBJ_RESET_RECORD(); OBJ_PUT_WORD(COM_SYMBOLS);
    count=1;
    for(record=head;record;record=CSYM_W(record,CSYM_NEXT)) {
        if(KIND(record)!=SC_STATIC)
            continue;
        if(!(count&0x3f)) {
            OBJ_WRITE_RECORD(OMF_COMENT); OBJ_RESET_RECORD(); OBJ_PUT_WORD(COM_SYMBOLS);
            count=1;
        }
        EMIT_DEBUG_SYMBOL_ENTRY(record);
        ++count;
    }
    for(record=head;record;record=CSYM_W(record,CSYM_NEXT)) {
        if(KIND(record)!=SC_TYPEDEF || !TYPE_W(TYPE(record),TYPE_C_DEBUG_INDEX))
            continue;
        if(!(count&0x3f)) {
            OBJ_WRITE_RECORD(OMF_COMENT); OBJ_RESET_RECORD(); OBJ_PUT_WORD(COM_SYMBOLS);
            count=1;
        }
        ++count;
        WRITE_DEBUG_NAME(CSYM_W(record,CSYM_NAME));
        OBJ_PUT_INDEX(TYPE_W(TYPE(record),TYPE_C_DEBUG_INDEX));
        OBJ_PUT_BYTE(TDS_TYPEDEF);
    }
    for(record=head;record;record=CSYM_W(record,CSYM_NEXT)) {
        if(KIND(record)!=SC_TAG || !TYPE(record) || !TYPE_W(TYPE(record),TYPE_C_DEBUG_INDEX) || !CSYM_W(record,CSYM_NAME))
            continue;
        if(!(count&0x3f)) {
            OBJ_WRITE_RECORD(OMF_COMENT); OBJ_RESET_RECORD(); OBJ_PUT_WORD(COM_SYMBOLS);
            count=1;
        }
        WRITE_DEBUG_NAME(CSYM_W(record,CSYM_NAME));
        OBJ_PUT_INDEX(TYPE_W(TYPE(record),TYPE_C_DEBUG_INDEX));
        OBJ_PUT_BYTE(TDS_TAG);
        ++count;
    }
    if(count>1) OBJ_WRITE_RECORD(OMF_COMENT);
}
#undef KIND
#undef TYPE


/* WRITE_DEBUG_NAME: appends the text of NAME_POOL record node as a length-prefixed name
   (copied through BCC_DEBUG_NAME). */
static void near pascal WRITE_DEBUG_NAME(register unsigned int node)
{
    STRING_COPY(BCC_DEBUG_NAME,(char far *)MK_FP(*(unsigned int near *)NAME_W(node,NAME_TEXT_BANK),NAME_W(node,NAME_TEXT_OFFSET)));
    OBJ_PUT_NAME(BCC_DEBUG_NAME);
}
