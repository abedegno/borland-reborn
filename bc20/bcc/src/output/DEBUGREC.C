/* target: ovr122_C127UNIT */
/* opts: -mm -O -Z -p -Y -y */
/* Role: debug information records. Entry points: BCC_SYMBOL_SWEEP, EMIT_DEBUG_TYPE,
   EMIT_DEBUG_MEMBER_PTR_TYPE, EMIT_DEBUG_METHOD_TYPE, CPP_DEBUG_SCOPE_START,
   CPP_DEBUG_SCOPE_SYMBOLS, CPP_DEBUG_PARAMETERS, CPP_DEBUG_GLOBALS. Map of all sources:
   docs/SOURCE-MAP.md. */
/* Overview: Turbo Debugger information (-v) for C++ compiles; OBJSYMS.C does the same for
   C. The records are OMF COMENT records (88h) built with the OMFWRITE.C helpers; in
   assembly mode they come out as "?debug C" lines. Comment classes used (the word
   E300h etc. passed to OBJ_PUT_WORD is a 0 attribute byte followed by the class):
   E2h struct/class members, E3h a type, E4h enum members, E5h scope start, E6h a list
   of symbols, E7h scope end, EBh external with type, ECh public with type, EDh a class
   description (bases), F8h the class of the function being compiled.
   Types: EMIT_DEBUG_TYPE writes a type once, after the types it uses, giving it the next
   debug id (TYPE_DEBUG_ID_COUNTER, read and set through GET/SET_TYPE_DEBUG_ID). Its
   mode argument is a scope's symbol list: a class declared in another scope is only
   marked (bit 15 of TAG_DEBUG_CLASS_INDEX) and written when its own scope is reached;
   GLOBAL_SCOPE_TAGS (the global tag list) means file scope. Type codes beyond C's: 2Dh member
   function, 2Eh class, 30h based pointer, 33h member pointer, 34h/35h near/far
   reference.
   Symbols: E6h lists hold name, type id and a storage byte (0 static + group, segment,
   offset; 2 auto + frame offset; 4 register + register code; 5 constant + long value;
   6 typedef; 7 tag; with 8 added for a parameter).
   Whole-module walks (BCC_SYMBOL_SWEEP at the end of the object, CPP_DEBUG_GLOBALS)
   visit every name of the name hash table (1024 buckets, chains in HASH_CHAIN_LINK_SEG,
   symbols of a name linked by SYM_NEXT), and for C++ functions also each overload
   (SYM_NEXT_OVERLOAD). Some names: THIS_NAME is the name record of "this",
   CURRENT_FUNCTION_TYPE the type of the current function, EMIT_DEBUG_METHOD_TYPE writes
   a member-function type, EMIT_DEBUG_ENUM_MEMBERS an enum member list, EMIT_DEBUG_CLASS
   a class description, EMIT_DEBUG_PARAM_LIST the parameter list. */
#include <dos.h>
#include "RTL.H"
#include "DATA.H"
#include "OMF.H"
#include "SYMCLASS.H"
#include "KIND.H"
#include "POOL.H"
#include "VERSION.H"

#ifdef TC101
/* 1.01: the debug id is a field of the type record; the class flags and the function flags are
   one byte, and bit 2 of the function flags marks an inline function. */
#define GET_TYPE_DEBUG_ID(type) AT_W(TYPE_POOL,(type)+TYPE_DEBUG_ID)
#define SET_TYPE_DEBUG_ID(type,id) (AT_W(TYPE_POOL,(type)+TYPE_DEBUG_ID)=(id))
#define FUNC_FLAGS(symbol) AT_B(SYMBOL_POOL_SEG,(symbol)+SYM_FUNC_FLAGS)
#define IS_INLINE(symbol) (FUNC_FLAGS(symbol)&4)
#define NOT_INLINE(symbol) (!IS_INLINE(symbol))
#define LINK(t,n) AT_W(TYPE_POOL,(t)+(n))
#define CLASS_FLAGS(t) AT_B(TYPE_POOL,(t)+TAG_CLASS_FLAGS)
#define NOT_TYPEDEF(symbol) 1
#define MEMBER_ID GET_TYPE_DEBUG_ID(TYPE_OF(symbol))
#else
extern unsigned int far pascal GET_TYPE_DEBUG_ID(unsigned int);
extern void far pascal SET_TYPE_DEBUG_ID(unsigned int,unsigned int);
#define FUNC_FLAGS(symbol) AT_W(SYMBOL_POOL_SEG,(symbol)+SYM_FUNC_FLAGS)
#define IS_INLINE(symbol) ((AT_B(SYMBOL_POOL_SEG,(symbol)+SYM_INLINE_ACCESS)&3)==1)
#define NOT_INLINE(symbol) ((AT_B(SYMBOL_POOL_SEG,(symbol)+SYM_INLINE_ACCESS)&3)==0)
#define LINK(t,n) AT_W(TAG_BODY_POOL_SEG,AT_W(TYPE_POOL,(t)+5)+(n))
#define CLASS_FLAGS(t) LINK(t,TAG_CLASS_FLAGS)
#define NOT_TYPEDEF(symbol) (TAG(symbol)!=SC_TYPEDEF)
#define MEMBER_ID member        /* a variable holds it */
#endif
#ifdef TC101
#define REGISTER_101 register           /* a variable that only 1.01 keeps in a register */
#else
#define REGISTER_101
#endif
#define TAG(n) (AT_B(SYMBOL_POOL_SEG,(n)+7)>>3)
#define TYPE_OF(symbol) AT_W(SYMBOL_POOL_SEG,(symbol)+SYM_TYPE)
#define KIND_OF(type) AT_W(TYPE_POOL,(type)+TYPE_KIND)

extern int far OBJ_RECORD_LENGTH(void);
extern void far OBJ_WRITE_RECORD(unsigned char value);
extern void far OBJ_RESET_RECORD(void);
extern void far OBJ_PUT_WORD(unsigned int value);

/* TYPE_MEMCHECK: keeps a COMENT record under about 4000 bytes: when the body is longer,
   writes it and starts a new one with the same heading (attribute and class). */
static void far pascal TYPE_MEMCHECK(unsigned int heading)
{
    if (OBJ_RECORD_LENGTH() > 0x0FA0) {
        OBJ_WRITE_RECORD(OMF_COMENT);
        OBJ_RESET_RECORD();
        OBJ_PUT_WORD(heading);
    }
}


void far pascal EMIT_DEBUG_TYPE(register unsigned int node,register unsigned int mode);
extern unsigned int NAME_HASH_TABLE[]; extern unsigned int NAME_POOL_SEG; extern unsigned int HASH_CHAIN_LINK_SEG;
void far pascal EMIT_DEBUG_METHOD_TYPE(register unsigned int node,unsigned int mode);
static void near pascal BCC_TYPE_EMIT_SPECIAL(unsigned int);
extern void far pascal OBJ_PUT_BYTE(unsigned char);
extern void far pascal OBJ_PUT_INDEX(unsigned int);
extern void far pascal OBJ_PUT_NAME(char far *);
/* BCC_SYMBOL_SWEEP: end-of-module debug information for a C++ compile (called from
   CPP_WRITE_OBJ_SYMBOLS under -v): the class types, the types of defined symbols,
   member aliases and enum constants, then E6h lists of the module's statics, the types
   of inline member functions (bit 1 of SYM_FUNC_FLAGS, not when VTABLE_MODE is 3), the
   typedefs and integral enum constants, and the tags. "opened" tells whether an E6h
   record is pending. The loops are four passes of the same name-table walk. */
void far pascal BCC_SYMBOL_SWEEP(void)
{
    int opened,bucket;
    unsigned int chain,kind,member,nested;
    register unsigned int symbol;
    register unsigned int root;
    opened=0;
    if (CPP_MODE) {
        for(bucket=0;bucket<0x400;++bucket) {
            for(chain=NAME_HASH_TABLE[bucket];chain;chain=AT_W(HASH_CHAIN_LINK_SEG,chain)) {
                for(root=AT_W(NAME_POOL_SEG,chain);root;root=AT_W(SYMBOL_POOL_SEG,root)) {
                    symbol=root;
                    do {
                        if(TAG(symbol)==SC_TAG && GET_TYPE_DEBUG_ID(AT_W(SYMBOL_POOL_SEG,symbol+SYM_TYPE)))
                            EMIT_DEBUG_TYPE(AT_W(SYMBOL_POOL_SEG,symbol+SYM_TYPE),GLOBAL_SCOPE_TAGS);
                    } while(CPP_MODE && NOT_TYPEDEF(symbol) && KIND_OF(TYPE_OF(symbol))==TK_FUNCTION &&
                            (symbol=AT_W(SYMBOL_POOL_SEG,symbol+SYM_NEXT_OVERLOAD))!=0);
                }
            }
        }
    }
    for(bucket=0;bucket<0x400;++bucket) {
        for(chain=NAME_HASH_TABLE[bucket];chain;chain=AT_W(HASH_CHAIN_LINK_SEG,chain)) {
            for(root=AT_W(NAME_POOL_SEG,chain);root;root=AT_W(SYMBOL_POOL_SEG,root)) {
                symbol=root;
                do {
                    kind=TAG(symbol);
                    if(kind==SC_STATIC || kind==SC_MEMBER_ALIAS || kind==SC_ENUM_CONST)
                        EMIT_DEBUG_TYPE(AT_W(SYMBOL_POOL_SEG,symbol+SYM_TYPE),GLOBAL_SCOPE_TAGS);
                } while(CPP_MODE && NOT_TYPEDEF(symbol) && KIND_OF(TYPE_OF(symbol))==TK_FUNCTION &&
                        (symbol=AT_W(SYMBOL_POOL_SEG,symbol+SYM_NEXT_OVERLOAD))!=0);
            }
        }
    }
    OBJ_RESET_RECORD();OBJ_PUT_WORD(COM_SYMBOLS);
    for(bucket=0;bucket<0x400;++bucket) {
        for(chain=NAME_HASH_TABLE[bucket];chain;chain=AT_W(HASH_CHAIN_LINK_SEG,chain)) {
            for(root=AT_W(NAME_POOL_SEG,chain);root;root=AT_W(SYMBOL_POOL_SEG,root)) {
                symbol=root;
                do {
                    kind=AT_W(SYMBOL_POOL_SEG,symbol+SYM_TYPE);
                    if(!AT_W(SYMBOL_POOL_SEG,symbol+SYM_NAME)) continue;
                    if(CPP_MODE && TAG(symbol)==SC_TAG && (EXPR_FLAGS[KIND_OF(kind)]&TAG_KIND) && (CLASS_FLAGS(kind)&1)) {
                        for(member=LINK(kind,TAG_MEMBERS);member;member=AT_W(MEMBER_SEGMENT,member)) {
                            if((AT_B(MEMBER_SEGMENT,member+MEMB_FLAGS)&MEMBF_KIND)!=MEMBER_IS_FUNCTION) continue;
                            for(nested=AT_W(MEMBER_SEGMENT,member+MEMB_VALUE);nested;nested=AT_W(SYMBOL_POOL_SEG,nested+SYM_NEXT_OVERLOAD)) {
                                if(TAG(nested)==SC_STATIC && !(AT_B(SYMBOL_POOL_SEG,nested+SYM_FLAGS)&SFLAG_COMPILER_MADE) &&
                                   (FUNC_FLAGS(nested)&2) && VTABLE_MODE!=3) {
                                    if(opened) {OBJ_WRITE_RECORD(OMF_COMENT);opened=0;}
                                    EMIT_DEBUG_METHOD_TYPE(nested,GLOBAL_SCOPE_TAGS);
                                    OBJ_RESET_RECORD();OBJ_PUT_WORD(COM_SYMBOLS);
                                    BCC_TYPE_EMIT_SPECIAL(nested);
                                    opened=1;
                                }
                            }
                        }
                    } else {
                        if(TAG(symbol)==SC_MEMBER_ALIAS) {
                            if(!(AT_B(MEMBER_SEGMENT,AT_W(SYMBOL_POOL_SEG,symbol+SYM_ALIAS_MEMBER)+MEMB_FLAGS)&MEMBF_BIT_FIELD)) {
                                BCC_TYPE_EMIT_SPECIAL(symbol);
                                opened=1;
                            }
                        } else if(TAG(symbol)==SC_STATIC) {
                            if(KIND_OF(TYPE_OF(symbol))==TK_FUNCTION && IS_INLINE(symbol)) {
                                if((FUNC_FLAGS(symbol)&2) && VTABLE_MODE!=3) {
                                    if(opened) {OBJ_WRITE_RECORD(OMF_COMENT);opened=0;}
                                    EMIT_DEBUG_METHOD_TYPE(symbol,GLOBAL_SCOPE_TAGS);
                                    OBJ_RESET_RECORD();OBJ_PUT_WORD(COM_SYMBOLS);
                                    BCC_TYPE_EMIT_SPECIAL(symbol);
                                    opened=1;
                                }
                            } else if(symbol!=STRING_LITERAL_SYMBOL && (AT_B(SYMBOL_POOL_SEG,symbol+SYM_FLAGS)&SFLAG_DEFINED)) {
                                BCC_TYPE_EMIT_SPECIAL(symbol);
                                opened=1;
                            }
                        }
                    }
                } while(CPP_MODE && NOT_TYPEDEF(symbol) && KIND_OF(TYPE_OF(symbol))==TK_FUNCTION &&
                        (symbol=AT_W(SYMBOL_POOL_SEG,symbol+SYM_NEXT_OVERLOAD))!=0);
            }
        }
    }
    for(bucket=0;bucket<0x400;++bucket) {
        for(chain=NAME_HASH_TABLE[bucket];chain;chain=AT_W(HASH_CHAIN_LINK_SEG,chain)) {
            for(symbol=AT_W(NAME_POOL_SEG,chain);symbol;symbol=AT_W(SYMBOL_POOL_SEG,symbol)) {
                kind=TAG(symbol);
#ifndef TC101
                member=GET_TYPE_DEBUG_ID(AT_W(SYMBOL_POOL_SEG,symbol+SYM_TYPE));
#endif
                if((kind!=SC_TYPEDEF && kind!=SC_ENUM_CONST) || !AT_W(SYMBOL_POOL_SEG,symbol+SYM_NAME) || !MEMBER_ID) continue;
                if(kind==SC_ENUM_CONST && !(EXPR_FLAGS[KIND_OF(TYPE_OF(symbol))]&INTEGER_KIND)) continue;
                TYPE_MEMCHECK(COM_SYMBOLS);
                opened=1;
                OBJ_PUT_NAME(STRING_COPY(BCC_DEBUG_NAME,
                    (char far *)MK_FP(*(unsigned int near *)AT_W(NAME_POOL_SEG,AT_W(SYMBOL_POOL_SEG,symbol+SYM_NAME)+NAME_TEXT_BANK),
                                     AT_W(NAME_POOL_SEG,AT_W(SYMBOL_POOL_SEG,symbol+SYM_NAME)+NAME_TEXT_OFFSET))));
                OBJ_PUT_INDEX(MEMBER_ID);
                if(kind==SC_TYPEDEF) OBJ_PUT_BYTE(TDS_TYPEDEF);
                else {
                    OBJ_PUT_BYTE(TDS_CONSTANT);
                    OBJ_PUT_WORD(*(long far *)MK_FP(SYMBOL_POOL_SEG,symbol+SYM_STORAGE)&0xFFFFL);
                    OBJ_PUT_WORD((*(long far *)MK_FP(SYMBOL_POOL_SEG,symbol+SYM_STORAGE)>>16)&0xFFFFL);
                }
            }
        }
    }
    for(bucket=0;bucket<0x400;++bucket) {
        for(chain=NAME_HASH_TABLE[bucket];chain;chain=AT_W(HASH_CHAIN_LINK_SEG,chain)) {
            for(symbol=AT_W(NAME_POOL_SEG,chain);symbol;symbol=AT_W(SYMBOL_POOL_SEG,symbol)) {
                kind=AT_W(SYMBOL_POOL_SEG,symbol+SYM_TYPE);
#ifdef TC101
                if(TAG(symbol)!=SC_TAG || !AT_W(SYMBOL_POOL_SEG,symbol+SYM_NAME) || !kind || !GET_TYPE_DEBUG_ID(kind)) continue;
#else
                member=GET_TYPE_DEBUG_ID(kind);
                if(TAG(symbol)!=SC_TAG || !AT_W(SYMBOL_POOL_SEG,symbol+SYM_NAME) || !kind || !member) continue;
#endif
                TYPE_MEMCHECK(COM_SYMBOLS);
                opened=1;
                OBJ_PUT_NAME(STRING_COPY(BCC_DEBUG_NAME,
                    (char far *)MK_FP(*(unsigned int near *)AT_W(NAME_POOL_SEG,AT_W(SYMBOL_POOL_SEG,symbol+SYM_NAME)+NAME_TEXT_BANK),
                                     AT_W(NAME_POOL_SEG,AT_W(SYMBOL_POOL_SEG,symbol+SYM_NAME)+NAME_TEXT_OFFSET))));
#ifdef TC101
                OBJ_PUT_INDEX(GET_TYPE_DEBUG_ID(kind));
#else
                OBJ_PUT_INDEX(member);
#endif
                OBJ_PUT_BYTE(TDS_TAG);
            }
        }
    }
    if(opened) OBJ_WRITE_RECORD(OMF_COMENT);
}

static unsigned int near pascal EMIT_DEBUG_STRUCT_MEMBERS(unsigned int node,unsigned int mode);
extern long far pascal TYPE_SIZE(unsigned int);
void far pascal EMIT_DEBUG_MEMBER_PTR_TYPE(unsigned int node,unsigned int mode);
static void near pascal EMIT_DEBUG_ENUM_MEMBERS(unsigned int type);
static void near pascal EMIT_DEBUG_CLASS(unsigned int type,unsigned int unused,unsigned int count);

/* EMIT_DEBUG_TYPE: writes the E3h record of C++ type node if it has no debug id yet
   (see the overview): index, name ("" or the tag name), size, type code and its
   operands. A class with virtual functions or bases (TAG_CLASS_FLAGS 0x21) gets a class
   index, its base classes first, the member list (EMIT_DEBUG_STRUCT_MEMBERS) and the
   class code 2Eh with a description (EMIT_DEBUG_CLASS). A struct without body takes
   void's id. Pointers to members and based pointers take two ids. Scalars have fixed
   ids and are not written. */
void far pascal EMIT_DEBUG_TYPE(register unsigned int node,REGISTER_20 unsigned int mode)
{
    unsigned int flags;
    unsigned int count;
    unsigned int emitted;
#ifdef TC101
    register unsigned int name;
    unsigned int param;
    unsigned int original = node;
#else
    unsigned int name;
    unsigned int param;
#endif

    if (node == 0)
        return;
#ifdef TC101        /* 1.01: a class or enum type with const or volatile takes the id of the plain one */
    if (EXPR_FLAGS[KIND_OF(node)] & TAG_KIND)
        node = AT_W(TYPE_POOL,node+TYPE_TAG_BODY);
    else if (KIND_OF(node) == TK_ENUM)
        node = AT_W(TYPE_POOL,node+TYPE_TAG_BODY);
#endif
    if (GET_TYPE_DEBUG_ID(node)) {
#ifdef TC101
        SET_TYPE_DEBUG_ID(original,GET_TYPE_DEBUG_ID(node));
#endif
        if (CPP_MODE != 0 && (EXPR_FLAGS[KIND_OF(node)] & TAG_KIND) != 0 && (LINK(node,TAG_DEBUG_CLASS_INDEX) & 0x8000) != 0)
            /* Written already: only the parameter list is written again; count and name
               are set on that path. */
            goto parameters;
        return;
    }
    name = 0;
    SET_TYPE_DEBUG_ID(node,TYPE_DEBUG_ID_COUNTER++);
#ifdef TC101
    SET_TYPE_DEBUG_ID(original,GET_TYPE_DEBUG_ID(node));
#endif
    switch (KIND_OF(node)) {
    case TK_ENUM:
        ++TYPE_DEBUG_ID_COUNTER;
        if (LINK(node,TAG_SYMBOL))
            name = AT_W(SYMBOL_POOL_SEG,LINK(node,TAG_SYMBOL)+SYM_NAME);
        EMIT_DEBUG_ENUM_MEMBERS(node);
        break;
    case TK_STRUCT:
    case TK_UNION:
#ifdef TC101
        if (CPP_MODE)
            LINK(node,TAG_DEBUG_CLASS_INDEX) = 0;
        if (AT_L(TYPE_POOL,node+TAG_SIZE) == 0) {
            SET_TYPE_DEBUG_ID(node,1);          /* void's */
            return;
        }
#else
        if (LINK(node,TAG_SIZE) == 0) {
            SET_TYPE_DEBUG_ID(node,GET_TYPE_DEBUG_ID(VOID_TYPE));
            --TYPE_DEBUG_ID_COUNTER;
            return;
        }
#endif
        if (CPP_MODE && (CLASS_FLAGS(node) & 0x21)) {
            LINK(node,TAG_DEBUG_CLASS_INDEX) = DEBUG_CLASS_INDEX_NEXT++;
parameters:
            if (mode != GLOBAL_SCOPE_TAGS) {
                unsigned int scope;

                for (scope = mode; scope && LINK(node,TAG_SYMBOL) != scope; scope = AT_W(SYMBOL_POOL_SEG,scope))
                    ;
                if (scope == 0) {
                    LINK(node,TAG_DEBUG_CLASS_INDEX) |= 0x8000;
                    return;
                }
            }
            name = 0;
            LINK(node,TAG_DEBUG_CLASS_INDEX) &= 0x7FFF;
            count = 0;
            for (param = LINK(node,TAG_BASES); param != 0; param = AT_W(BASE_LIST_SEG,param)) {
                ++count;
                EMIT_DEBUG_TYPE(AT_W(BASE_LIST_SEG,param+BASE_TYPE),mode);
            }
        }
        if (LINK(node,TAG_SYMBOL))
            name = AT_W(SYMBOL_POOL_SEG,LINK(node,TAG_SYMBOL)+SYM_NAME);
        emitted = EMIT_DEBUG_STRUCT_MEMBERS(node,mode);
        break;
    case TK_ARRAY:
        EMIT_DEBUG_TYPE(AT_W(TYPE_POOL,node+TYPE_TARGET),mode);
        break;
    case TK_NEAR_PTR:
        if (CPP_MODE && AT_B(TYPE_POOL,node+TYPE_PTR_MODE) == TO_MEMBER) {
            ++TYPE_DEBUG_ID_COUNTER;
            EMIT_DEBUG_MEMBER_PTR_TYPE(AT_W(TYPE_POOL,node+TYPE_TARGET),mode);
        } else {
            if (AT_W(TYPE_POOL,node+TYPE_PARAMS))
                ++TYPE_DEBUG_ID_COUNTER;
            EMIT_DEBUG_TYPE(AT_W(TYPE_POOL,node+TYPE_TARGET),mode);
        }
        break;
    case TK_SEG_PTR:
    case TK_FAR_PTR:
    case TK_HUGE_PTR:
        EMIT_DEBUG_TYPE(AT_W(TYPE_POOL,node+TYPE_TARGET),mode);
        break;
    case TK_FUNCTION:
        EMIT_DEBUG_TYPE(AT_W(TYPE_POOL,node+TYPE_TARGET),mode);
        break;
    default:
        --TYPE_DEBUG_ID_COUNTER;
        return;
    }
    OBJ_RESET_RECORD();
    OBJ_PUT_WORD(COM_TYPE);
    OBJ_PUT_INDEX(GET_TYPE_DEBUG_ID(node));
    OBJ_PUT_NAME(name ? STRING_COPY((char far *)BCC_DEBUG_NAME,
                       (char far *)MK_FP(*(unsigned int near *)AT_W(NAME_POOL_SEG,name+NAME_TEXT_BANK),AT_W(NAME_POOL_SEG,name+NAME_TEXT_OFFSET)))
                 : (char far *)BCC_DEBUG_EMPTY);
    OBJ_PUT_WORD((unsigned int)TYPE_SIZE(node));
    switch (KIND_OF(node)) {
    case TK_ENUM:
        OBJ_PUT_BYTE(TD_ENUM);
        OBJ_PUT_BYTE(0);
        OBJ_PUT_WORD(0x8000);
        OBJ_PUT_WORD(0x7FFF);
        break;
    case TK_STRUCT:
    case TK_UNION:
        if (CPP_MODE && (CLASS_FLAGS(node) & 0x21))
            EMIT_DEBUG_CLASS(node,emitted,count);
        else
            OBJ_PUT_BYTE(KIND_OF(node) == TK_STRUCT ? TD_STRUCT : TD_UNION);
        break;
    case TK_ARRAY:
        OBJ_PUT_BYTE(TD_ARRAY);
        OBJ_PUT_INDEX(GET_TYPE_DEBUG_ID(AT_W(TYPE_POOL,node+TYPE_TARGET)));
        break;
    case TK_NEAR_PTR:
        flags = TD_NEAR_PTR;
        if (AT_W(TYPE_POOL,node+TYPE_PARAMS))
            flags = TD_BASED_PTR;
        else if (CPP_MODE) {
            if (AT_B(TYPE_POOL,node+TYPE_ATTRS) & TYPEF_REFERENCE)
                flags = TD_NEAR_REF;
            else if (AT_B(TYPE_POOL,node+TYPE_PTR_MODE) == TO_MEMBER)
                flags = TD_MEMBER_PTR;
        }
        OBJ_PUT_BYTE((unsigned char)flags);
        OBJ_PUT_INDEX(GET_TYPE_DEBUG_ID(AT_W(TYPE_POOL,node+TYPE_TARGET)));
        if (flags == TD_BASED_PTR)
            OBJ_PUT_NAME(STRING_COPY(BCC_DEBUG_NAME,
                AT_NAME(POOL_HASH,AT_W(TYPE_POOL,node+TYPE_PARAMS))));
        else if (flags == TD_MEMBER_PTR)
            OBJ_PUT_INDEX(AT_W(TAG_BODY_POOL_SEG,CLASS_BODY(AT_W(TYPE_POOL,AT_W(TYPE_POOL,node+TYPE_TARGET)+TYPE_MEMBER_CLASS))+TAG_DEBUG_CLASS_INDEX) & 0x7FFF);
        else
            OBJ_PUT_BYTE(AT_B(TYPE_POOL,node+TYPE_PTR_MODE));
        break;
    case TK_SEG_PTR:
        OBJ_PUT_BYTE(TD_SEG_PTR); OBJ_PUT_INDEX(GET_TYPE_DEBUG_ID(AT_W(TYPE_POOL,node+TYPE_TARGET))); OBJ_PUT_BYTE(0);
        break;
    case TK_FAR_PTR:
        flags = TD_FAR_PTR;
        if (CPP_MODE && (AT_B(TYPE_POOL,node+TYPE_ATTRS) & TYPEF_REFERENCE))
            flags = TD_FAR_REF;
        OBJ_PUT_BYTE((unsigned char)flags); OBJ_PUT_INDEX(GET_TYPE_DEBUG_ID(AT_W(TYPE_POOL,node+TYPE_TARGET))); OBJ_PUT_BYTE(0);
        break;
    case TK_HUGE_PTR:
        OBJ_PUT_BYTE(TD_FAR_PTR); OBJ_PUT_INDEX(GET_TYPE_DEBUG_ID(AT_W(TYPE_POOL,node+TYPE_TARGET))); OBJ_PUT_BYTE(1);
        break;
    case TK_FUNCTION:
        flags = (AT_B(TYPE_POOL,node+TYPE_CALL_CONV) - 1) & 3;
        if (AT_B(TYPE_POOL,node+TYPE_FUNC_FLAGS) & FUNCF_FAR)
            flags |= 4;
        OBJ_PUT_BYTE(TD_FUNCTION);
        OBJ_PUT_INDEX(GET_TYPE_DEBUG_ID(AT_W(TYPE_POOL,node+TYPE_TARGET)));
        OBJ_PUT_BYTE((unsigned char)flags);
        OBJ_PUT_BYTE((AT_B(TYPE_POOL,node+TYPE_FUNC_FLAGS) & FUNCF_ELLIPSIS) ? 1 : 0);
        break;
    }
    OBJ_WRITE_RECORD(OMF_COMENT);
}


/* EMIT_DEBUG_MEMBER_PTR_TYPE: for a pointer to member function: writes the class and
   the function type node as a 2Dh member-function record (result type, calling
   convention, far bit, flags 9, class id, no virtual index); node takes two ids. */
void far pascal EMIT_DEBUG_MEMBER_PTR_TYPE(register unsigned int node, REGISTER_20 unsigned int mode)
{
    unsigned int flags;

#ifdef TC101
    EMIT_DEBUG_TYPE(*(unsigned int far *)MK_FP(TYPE_POOL, node + TYPE_TARGET), mode);
#endif
    EMIT_DEBUG_TYPE(*(unsigned int far *)MK_FP(TYPE_POOL, node + TYPE_MEMBER_CLASS), mode);
    if (GET_TYPE_DEBUG_ID(node) != 0)
        return;
#ifndef TC101
    EMIT_DEBUG_TYPE(*(unsigned int far *)MK_FP(TYPE_POOL, node + TYPE_TARGET), mode);
#endif
    SET_TYPE_DEBUG_ID(node, TYPE_DEBUG_ID_COUNTER);
    TYPE_DEBUG_ID_COUNTER += 2;
    OBJ_RESET_RECORD();
    OBJ_PUT_WORD(COM_TYPE);
    OBJ_PUT_INDEX(GET_TYPE_DEBUG_ID(node));
    OBJ_PUT_NAME(BCC_DEBUG_EMPTY);
    OBJ_PUT_WORD(TYPE_SIZE(node));
    OBJ_PUT_BYTE(TD_MEMBER_FUNCTION);
    OBJ_PUT_INDEX(GET_TYPE_DEBUG_ID(*(unsigned int far *)MK_FP(TYPE_POOL, node + TYPE_TARGET)));
    flags = (*(unsigned char far *)MK_FP(TYPE_POOL, node + TYPE_CALL_CONV) - 1) & 3;
    if ((*(unsigned char far *)MK_FP(TYPE_POOL, node + TYPE_FUNC_FLAGS) & FUNCF_FAR) != 0)
        flags |= 4;
    OBJ_PUT_BYTE((unsigned char)flags);
    OBJ_PUT_BYTE(9);
    OBJ_PUT_INDEX(GET_TYPE_DEBUG_ID(*(unsigned int far *)MK_FP(TYPE_POOL, node + TYPE_MEMBER_CLASS)));
    OBJ_PUT_INDEX(0);
    OBJ_WRITE_RECORD(OMF_COMENT);
}

extern void far pascal OBJ_PUT_SYMBOL_NAME(unsigned int,int);
/* EMIT_DEBUG_METHOD_TYPE: writes the type of function symbol node as a 2Dh
   member-function record: result type, calling convention and far bit, then flags (1
   member, 8 inline, 4 an operator), and for a member its class id, its virtual slot
   ((SYM_VIRTUAL_INDEX - 1) / 2) and, when not inline, its linker name. The type takes
   two ids. */
void far pascal EMIT_DEBUG_METHOD_TYPE(REGISTER_20 unsigned int node,unsigned int mode)
{
    register unsigned int type = AT_W(SYMBOL_POOL_SEG,node+SYM_TYPE);
    unsigned int flags, virtual_index;
    if (GET_TYPE_DEBUG_ID(type) != 0)
        return;
    EMIT_DEBUG_TYPE(AT_W(TYPE_POOL,type+TYPE_TARGET),mode);
    SET_TYPE_DEBUG_ID(type,TYPE_DEBUG_ID_COUNTER);
    TYPE_DEBUG_ID_COUNTER += 2;
    OBJ_RESET_RECORD();
    OBJ_PUT_WORD(COM_TYPE);
    OBJ_PUT_INDEX(GET_TYPE_DEBUG_ID(type));
    OBJ_PUT_NAME(BCC_DEBUG_EMPTY);
    OBJ_PUT_WORD(TYPE_SIZE(type));
    OBJ_PUT_BYTE(TD_MEMBER_FUNCTION);
    OBJ_PUT_INDEX(GET_TYPE_DEBUG_ID(AT_W(TYPE_POOL,type+TYPE_TARGET)));
    flags = (AT_B(TYPE_POOL,type+TYPE_CALL_CONV)-1) & 3;
    if (AT_B(TYPE_POOL,type+TYPE_FUNC_FLAGS) & FUNCF_FAR) flags |= 4;
    OBJ_PUT_BYTE((unsigned char)flags);
    flags = 0;
    if (AT_B(SYMBOL_POOL_SEG,node+SYM_FLAGS) & SFLAG_MEMBER) flags |= 1;
    if (IS_INLINE(node) &&
        (VTABLE_MODE != 3 || !(FUNC_FLAGS(node) & 2))) flags |= 8;
    if (AT_W(SYMBOL_POOL_SEG,node+SYM_FUNC_KIND) == FK_OPERATOR) flags |= 4;
    OBJ_PUT_BYTE((unsigned char)flags);
    if (AT_B(SYMBOL_POOL_SEG,node+SYM_FLAGS) & SFLAG_MEMBER) {
        OBJ_PUT_INDEX(GET_TYPE_DEBUG_ID(AT_W(SYMBOL_POOL_SEG,AT_W(SYMBOL_POOL_SEG,node)+SYM_TYPE)));
        virtual_index = 0;
        if (AT_W(SYMBOL_POOL_SEG,node+SYM_VIRTUAL_INDEX)) virtual_index = (AT_W(SYMBOL_POOL_SEG,node+SYM_VIRTUAL_INDEX)-1) >> 1;
        OBJ_PUT_INDEX(virtual_index);
        if (!(flags & 8)) OBJ_PUT_SYMBOL_NAME(node,0);
    }
    OBJ_WRITE_RECORD(OMF_COMENT);
}


extern char far * far pascal MANGLE_MEMBER_NAME(unsigned int);
/* EMIT_DEBUG_ENUM_MEMBERS: writes the E4h member list of enum type: name and value per
   enumerator, 80h on the last. With bit 0x40 of TYPE_ATTRS the members are member
   records (mangled names, last one marked by MEMBF_LAST_ENUMERATOR); otherwise
   enumerator symbols chained through word 10, with the value in SYM_STORAGE. */
static void near pascal EMIT_DEBUG_ENUM_MEMBERS(register unsigned int type)
{
    register unsigned int m;

    OBJ_RESET_RECORD();OBJ_PUT_WORD(COM_ENUM_MEMBERS);
    if(TYPE_B(type,TYPE_ATTRS)&TYPEF_FAR_ARRAY) {
        for(m=TAG_W(CLASS_BODY(type),TAG_MEMBERS);m;
            m=(MEMBER_B(m,MEMB_FLAGS)&MEMBF_LAST_ENUMERATOR)?0:MEMBER_W(m,MEMB_NEXT)) {
            TYPE_MEMCHECK(COM_ENUM_MEMBERS);
            OBJ_PUT_BYTE((MEMBER_B(m,MEMB_FLAGS)&MEMBF_LAST_ENUMERATOR)?TDM_LAST:0);
            OBJ_PUT_NAME(MANGLE_MEMBER_NAME(m));
            OBJ_PUT_WORD(MEMBER_W(m,MEMB_VALUE));
        }
    } else {
        for(m=TAG_W(CLASS_BODY(type),TAG_MEMBERS);m;m=SYM_W(m,SYM_FUNC_FLAGS)) {
            TYPE_MEMCHECK(COM_ENUM_MEMBERS);
            OBJ_PUT_BYTE(SYM_W(m,SYM_FUNC_FLAGS)==0?TDM_LAST:0);
            OBJ_PUT_NAME(STRING_COPY(BCC_DEBUG_NAME,
                (char far *)MK_FP(*(unsigned int near *)NAME_W(SYM_W(m,SYM_NAME),NAME_TEXT_BANK),NAME_W(SYM_W(m,SYM_NAME),NAME_TEXT_OFFSET))));
            OBJ_PUT_WORD(SYM_W(m,SYM_STORAGE));
        }
    }
    OBJ_WRITE_RECORD(OMF_COMENT);
}

extern unsigned int far pascal BCC_MEMBER_LOOKUP(unsigned int);
/* BCC_TYPE_PARAM0: returns MEMB_VALUE of the member BCC_MEMBER_LOOKUP finds for a class
   type, or 0; probably the offset of the virtual table pointer. */
static unsigned int near pascal BCC_TYPE_PARAM0(unsigned int type)
{
    register unsigned int member=BCC_MEMBER_LOOKUP(type);
    return !member ? 0 : ((unsigned int far *)MK_FP(MEMBER_SEGMENT,member))[3];
}


extern unsigned char OPTION_MEMORY_MODEL;
/* EMIT_DEBUG_CLASS: ends the E3h record of a class with code 2Eh and its class index,
   then starts an EDh class description: class index, BCC_TYPE_PARAM0, flags (1 for a
   struct, 2 for far virtual tables: huge model, OPTION_FLAG or a huge class), the
   number of base classes and one word per base (its class index, bit 15 for a virtual
   base). The caller writes the record. unused is not read. */
static void near pascal EMIT_DEBUG_CLASS(REGISTER_20 unsigned int type,unsigned int unused,unsigned int count)
{
    unsigned int param;
    unsigned int flags;

    OBJ_PUT_BYTE(TD_CLASS);
    OBJ_PUT_INDEX(TAG_W(CLASS_BODY(type),TAG_DEBUG_CLASS_INDEX)&0x7FFF);
    OBJ_WRITE_RECORD(OMF_COMENT);OBJ_RESET_RECORD();OBJ_PUT_WORD(COM_CLASS);OBJ_PUT_BYTE(0);
    OBJ_PUT_INDEX(TAG_W(CLASS_BODY(type),TAG_DEBUG_CLASS_INDEX)&0x7FFF);
    OBJ_PUT_WORD(BCC_TYPE_PARAM0(type));
    flags=(CLASS_FLAGS(type)&0x20)?0:1;
#ifndef TC101       /* 1.01 does not mark far virtual tables */
    if(OPTION_MEMORY_MODEL==MM_HUGE || OPTION_FLAG!=0 || (TAG_W(CLASS_BODY(type),TAG_CLASS_FLAGS)&TAGF_HUGE_CLASS)!=0) flags|=2;
#endif
    OBJ_PUT_BYTE((unsigned char)flags);
    OBJ_PUT_INDEX(count);
    for(param=TAG_W(CLASS_BODY(type),TAG_BASES);param;param=BASE_W(param,BASE_NEXT)) {
        flags=TAG_W(CLASS_BODY(BASE_W(param,BASE_TYPE)),TAG_DEBUG_CLASS_INDEX)&0x7FFF;
        if(BASE_B(param,BASE_VIRTUAL)!=0) flags|=0x8000;
        OBJ_PUT_WORD(flags);
    }
}

extern char far * far pascal MANGLE_SYMBOL_NAME(unsigned int);

/* EMIT_DEBUG_STRUCT_MEMBERS: writes the types the members of class node use, then its
   E2h member list, and returns the DEBUG_MEMBER_COUNTER value before the list. Data
   members: a byte 0 (or the bit width for a bit field), name and type id; for a struct,
   gaps are written as TDM_OFFSET entries and bit gaps as padding entries. Member
   functions: a TDM_ byte, the name (mangled unless simple) and type id. Static data:
   TDM_STATIC_DATA, mangled name, type id. The list ends with TDM_END and the class
   size. Members with MEMBF_HIDDEN are skipped. */
static unsigned int near pascal EMIT_DEBUG_STRUCT_MEMBERS(unsigned int node,unsigned int mode)
{
    unsigned int cursor;
    unsigned int distance;
    int width;
    int bits;
    int gap;
    unsigned int size;
    unsigned int saved;
    unsigned int scratch;
    unsigned char simple;
    unsigned int queried;
    register unsigned int type;
    register unsigned int member;

    for (member = AT_W(TAG_BODY_POOL_SEG,CLASS_BODY(node)+TAG_MEMBERS); member; member = AT_W(MEMBER_SEGMENT,member)) {
        if (AT_B(MEMBER_SEGMENT,member+MEMB_FLAGS) & MEMBF_HIDDEN)
            continue;
        switch (AT_B(MEMBER_SEGMENT,member+MEMB_FLAGS) & MEMBF_KIND) {
        case MEMBER_IS_FUNCTION:
            for (scratch = AT_W(MEMBER_SEGMENT,member+MEMB_VALUE); scratch != 0; scratch = AT_W(SYMBOL_POOL_SEG,scratch+SYM_NEXT_OVERLOAD))
                if (!(AT_B(SYMBOL_POOL_SEG,scratch+SYM_FLAGS) & SFLAG_COMPILER_MADE))
                    EMIT_DEBUG_METHOD_TYPE(scratch,mode);
            break;
        case MEMBER_IS_STATIC:
            EMIT_DEBUG_TYPE(AT_W(SYMBOL_POOL_SEG,AT_W(MEMBER_SEGMENT,member+MEMB_VALUE)+SYM_TYPE),mode);
            break;
        case MEMBER_IS_FIELD:
            EMIT_DEBUG_TYPE(AT_W(MEMBER_SEGMENT,member+MEMB_TYPE),mode);
            break;
        case MEMBER_IS_ENUMERATOR:
            EMIT_DEBUG_TYPE(AT_W(MEMBER_SEGMENT,member+MEMB_TYPE),mode);
            break;
        }
    }
    saved = DEBUG_MEMBER_COUNTER;
    OBJ_RESET_RECORD();
    OBJ_PUT_WORD(COM_MEMBERS);
    AT_B(MEMBER_SEGMENT,MEMB_FLAGS) &= ~MEMBF_HIDDEN;
    bits = 0;
    cursor = distance = 0;
    for (member = AT_W(TAG_BODY_POOL_SEG,CLASS_BODY(node)+TAG_MEMBERS); member; member = AT_W(MEMBER_SEGMENT,member)) {
        if (AT_B(MEMBER_SEGMENT,member+MEMB_FLAGS) & MEMBF_HIDDEN)
            continue;
        ++DEBUG_MEMBER_COUNTER;
        switch (AT_B(MEMBER_SEGMENT,member+MEMB_FLAGS) & MEMBF_KIND) {
        case MEMBER_IS_FIELD:
            if (KIND_OF(node) == TK_STRUCT) {
                distance = AT_W(MEMBER_SEGMENT,member+MEMB_VALUE) - cursor;
                gap = 0;
                if ((AT_B(MEMBER_SEGMENT,member+MEMB_FLAGS) & MEMBF_BIT_FIELD) && (AT_B(MEMBER_SEGMENT,member+MEMB_BITFIELD) & 7) > bits) {
                    gap = (AT_B(MEMBER_SEGMENT,member+MEMB_BITFIELD) & 7) - bits;
                    if (bits + gap >= 8) {
                        bits += gap;
                        gap = 0;
                        do {
                            ++distance;
                            bits -= 8;
                        } while (bits >= 8);
                    }
                }
                if (distance) {
                    if (distance > 1 || bits == 0) {
                        scratch = AT_W(MEMBER_SEGMENT,member+MEMB_VALUE) - (bits > 0 ? 1 : 0);
                        OBJ_PUT_BYTE(TDM_OFFSET);
                        OBJ_PUT_BYTE(scratch & 0xFF);
                        OBJ_PUT_BYTE(scratch >> 8);
                        OBJ_PUT_BYTE(0);
                        OBJ_PUT_BYTE(0);
                        distance = 1;
                    }
                    if (bits > 0) {
                        OBJ_PUT_BYTE((distance << 3) - bits);
                        OBJ_PUT_BYTE(0);
                        OBJ_PUT_BYTE(0);
                        bits = 0;
                    }
                    cursor = AT_W(MEMBER_SEGMENT,member+MEMB_VALUE);
                }
            }
            TYPE_MEMCHECK(COM_MEMBERS);
            if (AT_B(MEMBER_SEGMENT,member+MEMB_FLAGS) & MEMBF_BIT_FIELD) {
                /* For a union, gap has no value yet when it is read here. */
                if (gap > 0) {
                    OBJ_PUT_BYTE(gap);
                    OBJ_PUT_BYTE(0);
                    OBJ_PUT_BYTE(0);
                    bits += gap;
                }
                width = AT_B(MEMBER_SEGMENT,member+MEMB_BITFIELD) >> 3;
                bits += width;
                OBJ_PUT_BYTE(width);
                while (bits >= 8) {
                    ++cursor;
                    bits -= 8;
                }
            } else {
                OBJ_PUT_BYTE(0);
                cursor += (unsigned int)TYPE_SIZE(AT_W(MEMBER_SEGMENT,member+MEMB_TYPE));
                bits = 0;
            }
            OBJ_PUT_NAME(STRING_COPY((char far *)BCC_DEBUG_NAME,(char far *)MK_FP(
                *(unsigned int near *)AT_W(NAME_POOL_SEG,AT_W(MEMBER_SEGMENT,member+MEMB_NAME)+NAME_TEXT_BANK),
                AT_W(NAME_POOL_SEG,AT_W(MEMBER_SEGMENT,member+MEMB_NAME)+NAME_TEXT_OFFSET))));
            OBJ_PUT_INDEX(GET_TYPE_DEBUG_ID(AT_W(MEMBER_SEGMENT,member+MEMB_TYPE)));
            break;
        case MEMBER_IS_ENUMERATOR:
            break;
        case MEMBER_IS_FUNCTION:
            for (type = AT_W(MEMBER_SEGMENT,member+MEMB_VALUE); type; type = AT_W(SYMBOL_POOL_SEG,type+SYM_NEXT_OVERLOAD)) {
                scratch = 0;
                simple = !(FUNC_FLAGS(type) & 6);
                queried = GET_TYPE_DEBUG_ID(AT_W(SYMBOL_POOL_SEG,type+SYM_TYPE));
                if (AT_B(SYMBOL_POOL_SEG,type+SYM_FLAGS) & SFLAG_COMPILER_MADE)
                    continue;
#ifndef TC101       /* 1.01 has no static member functions */
                if (FUNC_FLAGS(type) & SYMF_STATIC_MEMBER)
                    scratch |= TDM_STATIC_METHOD;
                else
#endif
                {
                    switch (AT_W(SYMBOL_POOL_SEG,type+SYM_FUNC_KIND)) {
                    case FK_CONVERSION:
                        scratch |= TDM_CONVERSION;
                        break;
                    case FK_CONSTRUCTOR:
                        scratch |= TDM_CONSTRUCTOR;
                        break;
                    case FK_DESTRUCTOR:
                        scratch |= TDM_DESTRUCTOR;
                        break;
                    default:
                        scratch |= TDM_METHOD;
                        break;
                    }
                    if (AT_W(SYMBOL_POOL_SEG,type+SYM_VIRTUAL_INDEX))
                        scratch |= TDM_VIRTUAL;
                }
                OBJ_PUT_BYTE(scratch);
                if (simple)
                    OBJ_PUT_SYMBOL_NAME(type,0);
                else
                    OBJ_PUT_NAME(MANGLE_SYMBOL_NAME(type));
                OBJ_PUT_INDEX(queried);
                TYPE_MEMCHECK(COM_MEMBERS);
            }
            break;
        case MEMBER_IS_STATIC:
            OBJ_PUT_BYTE(TDM_STATIC_DATA);
            OBJ_PUT_NAME(MANGLE_SYMBOL_NAME(AT_W(MEMBER_SEGMENT,member+MEMB_VALUE)));
            OBJ_PUT_INDEX(GET_TYPE_DEBUG_ID(AT_W(SYMBOL_POOL_SEG,AT_W(MEMBER_SEGMENT,member+MEMB_VALUE)+SYM_TYPE)));
            break;
        }
    }
    size = (unsigned int)TYPE_SIZE(node);
    OBJ_PUT_BYTE(TDM_END);
    OBJ_PUT_BYTE(size & 0xFF);
    OBJ_PUT_BYTE(size >> 8);
    OBJ_PUT_BYTE(0);
    OBJ_PUT_BYTE(0);
    OBJ_WRITE_RECORD(OMF_COMENT);
    return saved;
}


extern signed char   COMPILER_MODE;
extern unsigned int far pascal PREPARE_SYMBOL(unsigned int);
extern unsigned int (far pascal *GET_SYMBOL_SEGMENT_HOOK)(unsigned int);
extern unsigned int far pascal FIND_SEGMENT(unsigned int);
extern int (far pascal *SYMBOL_INDEX_HOOK)(unsigned int);
/* BCC_TYPE_EMIT_SPECIAL: appends one static symbol to the pending E6h list: name
   (without '_' prefix), type id, flag byte (TDF_ for functions with PREPF_DEBUG_FLAGS),
   group, segment, offset. Functions are skipped in assembly mode. */
static void near pascal BCC_TYPE_EMIT_SPECIAL(register unsigned int node)
{
    unsigned char flags;
    unsigned int handle;
    register unsigned int opened;
    handle=PREPARE_SYMBOL(node);
    TYPE_MEMCHECK(COM_SYMBOLS);
    flags=0;
    if (TYPE_W(SYM_W(node,SYM_TYPE),TYPE_KIND)==TK_FUNCTION) {
        if (COMPILER_MODE) goto done;
        if (CSYM_W(handle,CSYM_PREP_FLAGS)&PREPF_DEBUG_FLAGS)
            flags|=TYPE_B(SYM_W(node,SYM_TYPE),TYPE_CALL_CONV)==CC_INTERRUPT ? TDF_INTERRUPT : TDF_FUNCTION;
    }
    OBJ_PUT_SYMBOL_NAME(node,1);
    OBJ_PUT_INDEX(GET_TYPE_DEBUG_ID(SYM_W(node,SYM_TYPE)));
    OBJ_PUT_BYTE(flags);
    opened=FIND_SEGMENT(GET_SYMBOL_SEGMENT_HOOK(handle));
    OBJ_PUT_INDEX(SEGDEF_W(opened,SEGDEF_GROUP) ? SEGDEF_W(SEGDEF_W(opened,SEGDEF_GROUP),SEGDEF_GROUP) : 0);
    OBJ_PUT_INDEX(SEGDEF_W(opened,SEGDEF_INDEX));
    OBJ_PUT_WORD(SYMBOL_INDEX_HOOK(handle));
done:
    ;
}


extern unsigned int  CODE_SEGMENT_ID;

/* CPP_DEBUG_SCOPE_START: COMENT E5h: a scope begins at this offset of the code segment. */
void far pascal CPP_DEBUG_SCOPE_START(unsigned int offset)
{
    OBJ_RESET_RECORD();
    OBJ_PUT_WORD(COM_SCOPE_START);
    OBJ_PUT_INDEX(CODE_SEGMENT_ID);
    OBJ_PUT_WORD(offset);
    OBJ_WRITE_RECORD(OMF_COMENT);
}


static void near pascal EMIT_DEBUG_END_SCOPE(void);
extern unsigned int  SCOPE_POOL_SEG;
extern unsigned int far pascal MAKE_POINTER_TYPE(unsigned int,unsigned int,unsigned char);
extern unsigned int far pascal GET_PREPARED_FLAGS(unsigned int);
int far pascal DEBUG_REGISTER_CODE(signed char);

/* CPP_DEBUG_SCOPE_SYMBOLS: writes the symbols of C++ scope frame as an E6h list and
   closes the scope with E7h (not in assembly mode). frame 0xFFFE only closes. Skipped:
   externals, defined symbols, SC_INT_CONST, unused autos, bit-field aliases,
   non-integral constants. For "this" in a scope with byte 14h set, the symbol's type is
   replaced by a plain pointer to the class (MAKE_POINTER_TYPE). Parameters get
   TDS_PARAMETER except "this". */
void far pascal CPP_DEBUG_SCOPE_SYMBOLS(REGISTER_20 unsigned int frame)
{
    unsigned int record;
    int count;
    unsigned int flags;
    REGISTER_101 int kind;
    unsigned int type;
    register unsigned int symbol;

    if (frame == 0xFFFE) {
        if (!COMPILER_MODE)
            EMIT_DEBUG_END_SCOPE();
        return;
    }
    for (symbol = AT_W(SCOPE_POOL_SEG,frame+SCOPE_TAGS); symbol; symbol = AT_W(SYMBOL_POOL_SEG,symbol))
        EMIT_DEBUG_TYPE(AT_W(SYMBOL_POOL_SEG,symbol+SYM_TYPE),AT_W(SCOPE_POOL_SEG,frame+SCOPE_TAGS));
    for (symbol = AT_W(SCOPE_POOL_SEG,frame+SCOPE_NAMES); symbol; symbol = AT_W(SYMBOL_POOL_SEG,symbol)) {
        type = AT_W(SYMBOL_POOL_SEG,symbol+SYM_TYPE); kind = AT_B(SYMBOL_POOL_SEG,symbol+SYM_STORAGE_CLASS) >> 3;
        if (kind == SC_EXTERN || kind == SC_STATIC || kind == SC_INT_CONST)
            continue;
        if (kind == SC_AUTO && !(AT_B(SYMBOL_POOL_SEG,symbol+SYM_FLAGS) & (SFLAG_INITIALIZED|SFLAG_DEFINED|SFLAG_USED)))
            continue;
        if (type) {
            if (CPP_MODE && AT_B(SCOPE_POOL_SEG,frame+SCOPE_IS_FUNCTION) && AT_W(SYMBOL_POOL_SEG,symbol+SYM_NAME) == THIS_NAME)
                type = AT_W(SYMBOL_POOL_SEG,symbol+SYM_TYPE) = MAKE_POINTER_TYPE(AT_W(TYPE_POOL,type+TYPE_TARGET),KIND_OF(type),0);
            EMIT_DEBUG_TYPE(type,AT_W(SCOPE_POOL_SEG,frame+SCOPE_TAGS));
        }
    }
    OBJ_RESET_RECORD();
    OBJ_PUT_WORD(COM_SYMBOLS);
    count = 1;
    for (symbol = AT_W(SCOPE_POOL_SEG,frame+SCOPE_NAMES); symbol; symbol = AT_W(SYMBOL_POOL_SEG,symbol)) {
        if (AT_W(SYMBOL_POOL_SEG,symbol+SYM_TYPE) == 0 || (AT_B(SYMBOL_POOL_SEG,symbol+SYM_FLAGS) & SFLAG_COMPILER_MADE))
            continue;
        kind = AT_B(SYMBOL_POOL_SEG,symbol+SYM_STORAGE_CLASS) >> 3;
        if (kind == SC_EXTERN || kind == SC_STATIC || kind == SC_INT_CONST)
            continue;
        if (kind == SC_AUTO && !(AT_B(SYMBOL_POOL_SEG,symbol+SYM_FLAGS) & (SFLAG_INITIALIZED|SFLAG_DEFINED|SFLAG_USED)))
            continue;
        if (kind == SC_MEMBER_ALIAS && (AT_B(MEMBER_SEGMENT,AT_W(SYMBOL_POOL_SEG,symbol+SYM_ALIAS_MEMBER)+MEMB_FLAGS) & MEMBF_BIT_FIELD))
            continue;
        if (kind == SC_ENUM_CONST && !(EXPR_FLAGS[KIND_OF(TYPE_OF(symbol))] & INTEGER_KIND))
            continue;
        if (OBJ_RECORD_LENGTH() > 4000)
            count = 1;
        TYPE_MEMCHECK(COM_SYMBOLS);
        ++count;
        OBJ_PUT_NAME(AT_W(SYMBOL_POOL_SEG,symbol+SYM_NAME)
                    ? STRING_COPY((char far *)BCC_DEBUG_NAME,
                          (char far *)MK_FP(*(unsigned int near *)AT_W(NAME_POOL_SEG,AT_W(SYMBOL_POOL_SEG,symbol+SYM_NAME)+NAME_TEXT_BANK),
                                            AT_W(NAME_POOL_SEG,AT_W(SYMBOL_POOL_SEG,symbol+SYM_NAME)+NAME_TEXT_OFFSET)))
                    : (char far *)BCC_DEBUG_EMPTY);
        OBJ_PUT_INDEX(GET_TYPE_DEBUG_ID(AT_W(SYMBOL_POOL_SEG,symbol+SYM_TYPE)));
        switch (AT_B(SYMBOL_POOL_SEG,symbol+SYM_STORAGE_CLASS) >> 3) {
        case SC_BLOCK_STATIC:
            OBJ_PUT_BYTE(0);
            type = PREPARE_SYMBOL(symbol);
            record = FIND_SEGMENT(GET_SYMBOL_SEGMENT_HOOK(type));
            OBJ_PUT_INDEX(AT_W(SEGDEF_POOL_SEG,record+SEGDEF_GROUP) ? AT_W(SEGDEF_POOL_SEG,AT_W(SEGDEF_POOL_SEG,record+SEGDEF_GROUP)+SEGGRP_INDEX) : 0);
            OBJ_PUT_INDEX(AT_W(SEGDEF_POOL_SEG,record+SEGDEF_INDEX));
            OBJ_PUT_WORD(SYMBOL_INDEX_HOOK(type));
            break;
        case SC_ENUM_CONST:
            OBJ_PUT_BYTE(TDS_CONSTANT);
            OBJ_PUT_WORD(AT_L(SYMBOL_POOL_SEG,symbol+SYM_CONST_VALUE) & 0xFFFFL);
            OBJ_PUT_WORD((AT_L(SYMBOL_POOL_SEG,symbol+SYM_CONST_VALUE) >> 16) & 0xFFFFL);
            break;
        case SC_AUTO:
        case SC_MEMBER_ALIAS:
            type = PREPARE_SYMBOL(symbol);
            if (GET_PREPARED_FLAGS(type) & PREPF_REGISTER) {
                OBJ_PUT_BYTE(TDS_REGISTER); OBJ_PUT_BYTE(DEBUG_REGISTER_CODE(GET_SYMBOL_SEGMENT_HOOK(type)));
            } else {
                OBJ_PUT_BYTE(TDS_FRAME); OBJ_PUT_WORD(SYMBOL_INDEX_HOOK(type));
            }
            break;
        case SC_PARAM:
            type = PREPARE_SYMBOL(symbol);
            flags = 0;
            if (!CPP_MODE || AT_W(SYMBOL_POOL_SEG,symbol+SYM_NAME) != THIS_NAME)
                flags = TDS_PARAMETER;
            if (GET_PREPARED_FLAGS(type) & PREPF_REGISTER) {
                OBJ_PUT_BYTE((unsigned char)flags | TDS_REGISTER); OBJ_PUT_BYTE(DEBUG_REGISTER_CODE(GET_SYMBOL_SEGMENT_HOOK(type)));
            } else {
                OBJ_PUT_BYTE((unsigned char)flags | TDS_FRAME); OBJ_PUT_WORD(SYMBOL_INDEX_HOOK(type));
            }
            break;
        case SC_TYPEDEF:
            OBJ_PUT_BYTE(TDS_TYPEDEF);
            break;
        case SC_TAG:
            OBJ_PUT_BYTE(TDS_TAG);
        }
    }
    if (count > 1)
        OBJ_WRITE_RECORD(OMF_COMENT);
    if (!COMPILER_MODE)
        EMIT_DEBUG_END_SCOPE();
}


extern unsigned int far pascal FIND_NAME_IN_LIST(unsigned int,unsigned int);
/* EMIT_DEBUG_PARAM_LIST: appends the parameters from formal list node to the E6h list,
   in declaration order (the recursion goes to the end of the list first), and returns
   count plus their number. A float parameter without prototype gets the type id of
   double; "this" gets TDS_FRAME, others TDS_PARAMETER too; the frame offset comes from
   the parameter's symbol in the function's scope (BCC_TREE_LINK). */
static int near pascal EMIT_DEBUG_PARAM_LIST(register unsigned int node,register int count)
{
    unsigned int handle;
    if (!node) return count;
    count=EMIT_DEBUG_PARAM_LIST(FORMAL_W(node,FORMAL_NEXT),count);
    OBJ_PUT_NAME(FORMAL_W(node,FORMAL_NAME) ?
        STRING_COPY(BCC_DEBUG_NAME,
            (char far *)MK_FP(*(unsigned int near *)NAME_W(FORMAL_W(node,FORMAL_NAME),NAME_TEXT_BANK),
                             NAME_W(FORMAL_W(node,FORMAL_NAME),NAME_TEXT_OFFSET))) :
        (char far *)BCC_DEBUG_EMPTY);
    if (TYPE_W(FORMAL_W(node,FORMAL_TYPE),TYPE_KIND)==TK_FLOAT &&
        (TYPE_B(FORMAL_W(node,FORMAL_TYPE),TYPE_FUNC_FLAGS)&FUNCF_NO_PROTOTYPE))
        OBJ_PUT_BYTE(TYPE_ID_DOUBLE);
    else OBJ_PUT_INDEX(GET_TYPE_DEBUG_ID(FORMAL_W(node,FORMAL_TYPE)));
    if (CPP_MODE && FORMAL_W(node,FORMAL_NAME)==THIS_NAME)
        OBJ_PUT_BYTE(TDS_FRAME);
    else
        OBJ_PUT_BYTE(TDS_FRAME|TDS_PARAMETER);
    handle=FIND_NAME_IN_LIST(FORMAL_W(node,FORMAL_NAME),SCOPE_W(BCC_TREE_LINK,SCOPE_NAMES));
    OBJ_PUT_WORD(SYMBOL_INDEX_HOOK(PREPARE_SYMBOL(handle)));
    return count+1;
}


extern unsigned int  BCC_TREE_SPECIAL;
/* CPP_DEBUG_PARAMETERS: debug information for the parameters of the function being
   compiled: an F8h record with the function's name when it is a member of a class
   (CURRENT_CLASS_TYPE), the parameter types, then their E6h list. */
void far pascal CPP_DEBUG_PARAMETERS(void)
{
    register unsigned int sym;

    if (CURRENT_CLASS_TYPE != 0) {
        OBJ_RESET_RECORD();
        OBJ_PUT_WORD(COM_METHOD_CLASS);
        OBJ_PUT_SYMBOL_NAME(BCC_TREE_SPECIAL, 0);
        OBJ_WRITE_RECORD(OMF_COMENT);
    }
    for (sym = *(unsigned int far *)MK_FP(TYPE_POOL, CURRENT_FUNCTION_TYPE + TYPE_PARAMS); sym != 0;
         sym = *(unsigned int far *)MK_FP(FORMAL_POOL_SEG, sym))
        EMIT_DEBUG_TYPE(*(unsigned int far *)MK_FP(FORMAL_POOL_SEG, sym + FORMAL_TYPE), 0);
    OBJ_RESET_RECORD();
    OBJ_PUT_WORD(COM_SYMBOLS);
    sym = *(unsigned int far *)MK_FP(TYPE_POOL, CURRENT_FUNCTION_TYPE + TYPE_PARAMS);
    if (sym != 0 && EMIT_DEBUG_PARAM_LIST(sym, 1) > 1)
        OBJ_WRITE_RECORD(OMF_COMENT);
}


/* EMIT_DEBUG_END_SCOPE: COMENT E7h with the selected segment's current size: the scope ends here. */
static void near pascal EMIT_DEBUG_END_SCOPE(void)
{
    unsigned int offset;

    offset = *(unsigned int far *)MK_FP(SEGDEF_POOL_SEG,SELECTED_SEGDEF_ENTRY+SEGDEF_SIZE);
    OBJ_RESET_RECORD();
    OBJ_PUT_WORD(COM_SCOPE_END);
    OBJ_PUT_WORD(offset);
    OBJ_WRITE_RECORD(OMF_COMENT);
}



/* CPP_DEBUG_GLOBALS: module-level debug records without EXTDEF/PUBDEF, probably for
   assembly output (TASM writes those): class types, EBh for used externals, ECh for
   publics and for defined symbols with PREPF_AT_NAME, member-function types and E6h
   entries of statics, ECh records for defined static member functions, then typedefs
   and tags. */
void far pascal CPP_DEBUG_GLOBALS(void)
{
    int opened;
    int bucket;
    unsigned int chain;
    unsigned int member;
    unsigned int nested;
    unsigned int type;
    register unsigned int symbol;
    register unsigned int root;

    if (CPP_MODE) {
        for (bucket = 0; bucket < 0x400; ++bucket) {
            for (chain = NAME_HASH_TABLE[bucket]; chain; chain = AT_W(HASH_CHAIN_LINK_SEG,chain)) {
                for (root = AT_W(NAME_POOL_SEG,chain); root; root = AT_W(SYMBOL_POOL_SEG,root)) {
                    symbol = root;
                    do {
                        if (TAG(symbol) == SC_TAG && GET_TYPE_DEBUG_ID(AT_W(SYMBOL_POOL_SEG,symbol+SYM_TYPE)))
                            EMIT_DEBUG_TYPE(AT_W(SYMBOL_POOL_SEG,symbol+SYM_TYPE),GLOBAL_SCOPE_TAGS);
                    } while (CPP_MODE && NOT_TYPEDEF(symbol) && KIND_OF(TYPE_OF(symbol)) == TK_FUNCTION &&
                             (symbol = AT_W(SYMBOL_POOL_SEG,symbol+SYM_NEXT_OVERLOAD)) != 0);
                }
            }
        }
    }
    for (bucket = 0; bucket < 0x400; ++bucket) {
        for (chain = NAME_HASH_TABLE[bucket]; chain; chain = AT_W(HASH_CHAIN_LINK_SEG,chain)) {
            for (root = AT_W(NAME_POOL_SEG,chain); root; root = AT_W(SYMBOL_POOL_SEG,root)) {
                symbol = root;
                do {
                    switch (TAG(symbol)) {
                    case SC_EXTERN:
                        if (AT_B(SYMBOL_POOL_SEG,symbol+SYM_FLAGS) & SFLAG_USED) {
                            EMIT_DEBUG_TYPE(AT_W(SYMBOL_POOL_SEG,symbol+SYM_TYPE),GLOBAL_SCOPE_TAGS);
                            OBJ_RESET_RECORD();
                            OBJ_PUT_WORD(COM_EXTERN);
                            OBJ_PUT_SYMBOL_NAME(symbol,0);
                            OBJ_PUT_INDEX(GET_TYPE_DEBUG_ID(AT_W(SYMBOL_POOL_SEG,symbol+SYM_TYPE)));
                            OBJ_WRITE_RECORD(OMF_COMENT);
                        }
                        break;
                        /* A defined symbol without PREPF_AT_NAME gets only its type;
                           with the flag it falls into the case of a public and gets a
                           COM_PUBLIC record. */
                    case SC_STATIC:
                        if (AT_W(SYMBOL_POOL_SEG,symbol+SYM_STORAGE) == 0 || (GET_PREPARED_FLAGS(PREPARE_SYMBOL(symbol)) & PREPF_AT_NAME) == 0) {
                            EMIT_DEBUG_TYPE(AT_W(SYMBOL_POOL_SEG,symbol+SYM_TYPE),GLOBAL_SCOPE_TAGS);
                            break;
                        }
                    case SC_GLOBAL:
                        EMIT_DEBUG_TYPE(AT_W(SYMBOL_POOL_SEG,symbol+SYM_TYPE),GLOBAL_SCOPE_TAGS);
                        OBJ_RESET_RECORD();
                        OBJ_PUT_WORD(COM_PUBLIC);
                        OBJ_PUT_SYMBOL_NAME(symbol,0);
                        OBJ_PUT_INDEX(GET_TYPE_DEBUG_ID(AT_W(SYMBOL_POOL_SEG,symbol+SYM_TYPE)));
                        if (KIND_OF(TYPE_OF(symbol)) == TK_FUNCTION && (GET_PREPARED_FLAGS(PREPARE_SYMBOL(symbol)) & PREPF_DEBUG_FLAGS))
                            OBJ_PUT_BYTE(AT_B(TYPE_POOL,AT_W(SYMBOL_POOL_SEG,symbol+SYM_TYPE)+TYPE_CALL_CONV) == CC_INTERRUPT ? TDF_INTERRUPT : TDF_FUNCTION);
                        else
                            OBJ_PUT_BYTE(0);
                        OBJ_WRITE_RECORD(OMF_COMENT);
                        break;
                    }
                } while (CPP_MODE && NOT_TYPEDEF(symbol) && KIND_OF(TYPE_OF(symbol)) == TK_FUNCTION &&
                         (symbol = AT_W(SYMBOL_POOL_SEG,symbol+SYM_NEXT_OVERLOAD)) != 0);
            }
        }
    }
    OBJ_RESET_RECORD();
    OBJ_PUT_WORD(COM_SYMBOLS);
    opened = 0;
    for (bucket = 0; bucket < 0x400; ++bucket) {
        for (chain = NAME_HASH_TABLE[bucket]; chain; chain = AT_W(HASH_CHAIN_LINK_SEG,chain)) {
            for (root = AT_W(NAME_POOL_SEG,chain); root; root = AT_W(SYMBOL_POOL_SEG,root)) {
                symbol = root;
                do {
                    if (TAG(symbol) == SC_STATIC) {
                        if (KIND_OF(TYPE_OF(symbol)) == TK_FUNCTION && IS_INLINE(symbol)) {
                            if (FUNC_FLAGS(symbol) & 2) {
                                if (opened) {
                                    OBJ_WRITE_RECORD(OMF_COMENT);
                                    opened = 0;
                                }
                                EMIT_DEBUG_METHOD_TYPE(symbol,GLOBAL_SCOPE_TAGS);
                                OBJ_RESET_RECORD();
                                OBJ_PUT_WORD(COM_SYMBOLS);
                            }
                        } else if (symbol != STRING_LITERAL_SYMBOL && (AT_B(SYMBOL_POOL_SEG,symbol+SYM_FLAGS) & SFLAG_DEFINED)) {
                            BCC_TYPE_EMIT_SPECIAL(symbol);
                            opened = 1;
                        }
                    } else if (CPP_MODE && (EXPR_FLAGS[KIND_OF(TYPE_OF(symbol))] & TAG_KIND) &&
                               (CLASS_FLAGS(AT_W(SYMBOL_POOL_SEG,symbol+SYM_TYPE)) & 1)) {
                        for (member = LINK(AT_W(SYMBOL_POOL_SEG,symbol+SYM_TYPE),TAG_MEMBERS); member; member = AT_W(MEMBER_SEGMENT,member)) {
                            if ((AT_B(MEMBER_SEGMENT,member+MEMB_FLAGS) & MEMBF_KIND) != MEMBER_IS_FUNCTION)
                                continue;
                            for (nested = AT_W(MEMBER_SEGMENT,member+MEMB_VALUE); nested; nested = AT_W(SYMBOL_POOL_SEG,nested+SYM_NEXT_OVERLOAD)) {
                                if (!(AT_B(SYMBOL_POOL_SEG,nested+SYM_FLAGS) & SFLAG_COMPILER_MADE)) {
                                    if (IS_INLINE(nested) && (FUNC_FLAGS(nested) & 2)) {
                                        if (opened) {
                                            OBJ_WRITE_RECORD(OMF_COMENT);
                                            opened = 0;
                                        }
                                        EMIT_DEBUG_METHOD_TYPE(nested,GLOBAL_SCOPE_TAGS);
                                        OBJ_RESET_RECORD();
                                        OBJ_PUT_WORD(COM_SYMBOLS);
                                    } else if (NOT_INLINE(nested) && (AT_B(SYMBOL_POOL_SEG,nested+SYM_FLAGS) & SFLAG_DEFINED)) {
                                        type = AT_W(SYMBOL_POOL_SEG,nested+SYM_TYPE);
                                        if (opened) {
                                            OBJ_WRITE_RECORD(OMF_COMENT);
                                            opened = 0;
                                        }
                                        EMIT_DEBUG_TYPE(type,GLOBAL_SCOPE_TAGS);
                                        OBJ_RESET_RECORD();
                                        OBJ_PUT_WORD(COM_PUBLIC);
                                        OBJ_PUT_SYMBOL_NAME(nested,0);
                                        OBJ_PUT_INDEX(GET_TYPE_DEBUG_ID(type));
                                        if (GET_PREPARED_FLAGS(PREPARE_SYMBOL(nested)) & PREPF_DEBUG_FLAGS)
                                            OBJ_PUT_BYTE(AT_B(TYPE_POOL,type+TYPE_CALL_CONV) == CC_INTERRUPT ? TDF_INTERRUPT : TDF_FUNCTION);
                                        else
                                            OBJ_PUT_BYTE(0);
                                        OBJ_WRITE_RECORD(OMF_COMENT);
                                    }
                                }
                            }
                        }
                    }
                } while (CPP_MODE && NOT_TYPEDEF(symbol) && KIND_OF(TYPE_OF(symbol)) == TK_FUNCTION &&
                         (symbol = AT_W(SYMBOL_POOL_SEG,symbol+SYM_NEXT_OVERLOAD)) != 0);
            }
        }
    }
    for (bucket = 0; bucket < 0x400; ++bucket) {
        for (chain = NAME_HASH_TABLE[bucket]; chain; chain = AT_W(HASH_CHAIN_LINK_SEG,chain)) {
            for (symbol = AT_W(NAME_POOL_SEG,chain); symbol; symbol = AT_W(SYMBOL_POOL_SEG,symbol)) {
#ifndef TC101
                member = GET_TYPE_DEBUG_ID(AT_W(SYMBOL_POOL_SEG,symbol+SYM_TYPE));
#endif
                if (TAG(symbol) != SC_TYPEDEF || !AT_W(SYMBOL_POOL_SEG,symbol+SYM_NAME) || !MEMBER_ID)
                    continue;
                TYPE_MEMCHECK(COM_SYMBOLS);
                opened = 1;
                OBJ_PUT_NAME(STRING_COPY((char far *)BCC_DEBUG_NAME,
                    (char far *)MK_FP(*(unsigned int near *)AT_W(NAME_POOL_SEG,AT_W(SYMBOL_POOL_SEG,symbol+SYM_NAME)+NAME_TEXT_BANK),
                                      AT_W(NAME_POOL_SEG,AT_W(SYMBOL_POOL_SEG,symbol+SYM_NAME)+NAME_TEXT_OFFSET))));
                OBJ_PUT_INDEX(MEMBER_ID);
                OBJ_PUT_BYTE(TDS_TYPEDEF);
            }
        }
    }
    for (bucket = 0; bucket < 0x400; ++bucket) {
        for (chain = NAME_HASH_TABLE[bucket]; chain; chain = AT_W(HASH_CHAIN_LINK_SEG,chain)) {
            for (symbol = AT_W(NAME_POOL_SEG,chain); symbol; symbol = AT_W(SYMBOL_POOL_SEG,symbol)) {
#ifndef TC101
                member = GET_TYPE_DEBUG_ID(AT_W(SYMBOL_POOL_SEG,symbol+SYM_TYPE));
#endif
                if (TAG(symbol) != SC_TAG || !AT_W(SYMBOL_POOL_SEG,symbol+SYM_TYPE) || !MEMBER_ID || !AT_W(SYMBOL_POOL_SEG,symbol+SYM_NAME))
                    continue;
                TYPE_MEMCHECK(COM_SYMBOLS);
                opened = 1;
                OBJ_PUT_NAME(STRING_COPY((char far *)BCC_DEBUG_NAME,
                    (char far *)MK_FP(*(unsigned int near *)AT_W(NAME_POOL_SEG,AT_W(SYMBOL_POOL_SEG,symbol+SYM_NAME)+NAME_TEXT_BANK),
                                      AT_W(NAME_POOL_SEG,AT_W(SYMBOL_POOL_SEG,symbol+SYM_NAME)+NAME_TEXT_OFFSET))));
                OBJ_PUT_INDEX(MEMBER_ID);
                OBJ_PUT_BYTE(TDS_TAG);
            }
        }
    }
    if (opened)
        OBJ_WRITE_RECORD(OMF_COMENT);
}
