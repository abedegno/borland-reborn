/* target: ovr089_C33UNIT */
/* opts: -mm -G- -O -Z -p -Y -B -TjNOSMART -Tm2 */
/* opts101: -a -mm -G- -O -Z -p -Y -y */
/* Role: diagnostics: spells types, symbols, members, operators and call signatures as text
   for messages. Entry points: FORMAT_CALL_SIGNATURE, FORMAT_SYMBOL, FORMAT_MEMBER,
   SPELL_SYMBOL_WITH_TYPE, CLASS_NAME_OF_TYPE, FORMAT_SPECIAL_MEMBER, FORMAT_TYPE,
   REQUIRED_TYPE_TEXT (+2 more). Map of all sources: docs/SOURCE-MAP.md. */
#include <dos.h>
#include "VERSION.H"
#include "TYPESPEL.H"
#include "FIELDS.H"
#include "POOL.H"
#include "SYMCLASS.H"
/* Overview: turns types and symbols into readable text for message arguments, such as
   "int far *", "X::f(int,char *) const" or "operator =". Used by the parser and the C++
   code when a message names a type or a function.
   Every public FORMAT_* function appends its text to DIAG_NAME_BUFFER (shared with
   DIAG.C; its text is the memory of BCC_DEBUG_NAME), adds a 0 and returns a far pointer
   to where its text starts. Several texts can thus be built for one message; the buffer
   is emptied after the message is printed (REPORT_DIAGNOSTIC_AT). Some return the
   pointer as a long, the form REPORT_DIAGNOSTIC takes its arguments in. Text beyond
   511 bytes is dropped.
   The work is done by APPEND_TYPE_SPELLING, which spells a type recursively, and
   APPEND_PARAM_LIST and APPEND_FUNCTION_NAME. Records are read through the macros below
   with the offsets and bits of FIELDS.H: T, TB, TS and TL a type record, S and SYB a
   symbol, LINK a tag body, M and MB a class member, PARAM a formal parameter, E an
   expression node. Storage classes (SC_*), function kinds (FK_*) and calling
   conventions (CC_*) are those of SYMCLASS.H.
   Type kinds are the TK_* of KIND.H; TYPE_KIND_NAMES holds the word for each kind. CPP_MODE is
   the C++ mode flag: in C, "struct", "union", "enum" and "void" are spelled as C needs. */
#define W(s,o) (*(unsigned int far *)MK_FP((s),(unsigned int)(o)))
#define B(s,o) (*(unsigned char far *)MK_FP((s),(unsigned int)(o)))
#define SB(s,o) (*(signed char far *)MK_FP((s),(unsigned int)(o)))
#define L(s,o) (*(long far *)MK_FP((s),(unsigned int)(o)))
#define T(n,o) W(TYPE_POOL,(unsigned int)(n)+(o))
#define TB(n,o) B(TYPE_POOL,(unsigned int)(n)+(o))
#define TS(n,o) SB(TYPE_POOL,(unsigned int)(n)+(o))
#define TL(n,o) L(TYPE_POOL,(unsigned int)(n)+(o))
#define S(n,o) W(SYMBOL_POOL_SEG,(unsigned int)(n)+(o))
#define SYB(n,o) B(SYMBOL_POOL_SEG,(unsigned int)(n)+(o))
#define E(n,o) W(EXPR_POOL_SEG,(unsigned int)(n)+(o))
#define M(n,o) W(MEMBER_SEGMENT,(unsigned int)(n)+(o))
#define MB(n,o) B(MEMBER_SEGMENT,(unsigned int)(n)+(o))
#define LINK(n,o) W(TAG_BODY_POOL_SEG,(unsigned int)(n)+(o))
#ifdef TC101       /* 1.01: the class flags are a byte in the class type record */
#define CLASS_FLAGS(t) (*(unsigned char far *)MK_FP(TYPE_POOL,(t)+TAG_CLASS_FLAGS))
#else
#define CLASS_FLAGS(t) LINK(CLASS_BODY(t),TAG_CLASS_FLAGS)
#endif
#define PARAM(n,o) W(FORMAL_POOL_SEG,(unsigned int)(n)+(o))
#define NAME(n) (*(struct NameRecord far *)MK_FP(NAME_POOL_SEG,(n)))

/* APPEND_CHAR: appends one byte to out; bytes past 511 are dropped. */
static void near pascal APPEND_CHAR(unsigned char value,struct NameBuffer far *out)
{
    if(out->count<511)
        out->text[out->count++]=value;
}
/* APPEND_TEXT: appends a 0-terminated text (without the 0). */
static void near pascal APPEND_TEXT(char far *text,struct NameBuffer far *out)
{
    unsigned char value;
    while((value=*text++)!=0)
        APPEND_CHAR(value,out);
}
/* APPEND_SYMBOL_NAME: appends the name of symbol, if it has one. */
static void near pascal APPEND_SYMBOL_NAME(register unsigned int symbol,struct NameBuffer far *out)
{
    union NameTextRef reference;
    char far *text;
    unsigned char value;
    if(symbol && S(symbol,SYM_NAME)) {
        reference.raw=*(char far * far *)MK_FP(NAME_POOL_SEG,S(symbol,SYM_NAME)+NAME_TEXT_OFFSET);
        text=MK_FP(*reference.parts.segment,reference.parts.offset);
        while((value=*text++)!=0)
            APPEND_CHAR(value,out);
    }
}
/* APPEND_PARAM_LIST: appends "(t1,t2,...)" for function type type. For a C++ member
   function (it has a class, TYPE_MEMBER_CLASS) the first parameter is the hidden this
   and is left out; skip set leaves out one more (the extra hidden parameter of a
   constructor of a class with virtual bases). A function without prototype
   (FUNCF_NO_PROTOTYPE) shows "()"; an empty prototyped list shows "(void)" in C and "()"
   in C++; FUNCF_ELLIPSIS adds "...". */
static void near pascal APPEND_PARAM_LIST(unsigned int type,unsigned char skip,
    struct NameBuffer far *out)
{
    register unsigned int parameter;
    APPEND_CHAR('(',out);
    parameter=T(type,TYPE_PARAMS);
    if(CPP_MODE && T(type,TYPE_MEMBER_CLASS)) {
        parameter=PARAM(parameter,FORMAL_NEXT);
        if(skip)
            parameter=PARAM(parameter,FORMAL_NEXT);
    }
    if(!(TB(type,TYPE_FUNC_FLAGS)&FUNCF_NO_PROTOTYPE)) {
        if(!parameter && !(TB(type,TYPE_FUNC_FLAGS)&FUNCF_ELLIPSIS)) {
            if(!CPP_MODE)
                APPEND_TEXT(STR_VOID,out);
        } else
            while(parameter) {
                APPEND_TYPE_SPELLING(PARAM(parameter,FORMAL_TYPE),out);
                parameter=PARAM(parameter,FORMAL_NEXT);
                if(parameter || (TB(type,TYPE_FUNC_FLAGS)&FUNCF_ELLIPSIS))
                    APPEND_CHAR(',',out);
            }
    }
    if(TB(type,TYPE_FUNC_FLAGS)&FUNCF_ELLIPSIS)
        APPEND_TEXT(STR_DOT_DOT_DOT,out);
    APPEND_CHAR(')',out);
}
/* APPEND_TYPE_SPELLING: appends the spelling of type: qualifiers, then by kind:
   enum/struct/union tag names, pointers ("int near *", function pointers as "int (far
   *)(int)", member pointers as "int (near X::*)()" with "pascal" when needed),
   references with '&', arrays with their count, functions with their parameters, and
   plain kinds by name. 0 is spelled "?". */
static void near pascal APPEND_TYPE_SPELLING(register unsigned int type,struct NameBuffer far *out)
{
    register unsigned int function;
    unsigned char member_pointer;
    if(!type) {
        APPEND_CHAR('?',out);
        return;
    }
    /* Leading const/volatile, except for kinds with POINTER_KIND (probably the pointer
       kinds, whose qualifiers are written after the '*' below). */
    if(!(EXPR_FLAGS[T(type,TYPE_KIND)]&POINTER_KIND)) {
        if(TB(type,TYPE_ATTRS)&TYPEF_CONST)
            APPEND_TEXT(STR_CONST,out);
        if(TB(type,TYPE_ATTRS)&TYPEF_VOLATILE)
            APPEND_TEXT(STR_VOLATILE,out);
    }
    switch(T(type,TYPE_KIND)) {
    case TK_ENUM:
        if(!CPP_MODE)
            APPEND_TEXT(STR_ENUM,out);
        if((SYB(LINK(CLASS_BODY(type),TAG_SYMBOL),SYM_STORAGE_CLASS)>>3)==SC_TAG)
            APPEND_SYMBOL_NAME(LINK(CLASS_BODY(type),TAG_SYMBOL),out);
        else if(CPP_MODE)
            APPEND_TEXT(STR_ENUM_2,out);
        break;
    case TK_NEAR_PTR:
    case TK_SEG_PTR:
    case TK_FAR_PTR:
    case TK_HUGE_PTR:
            /* Pointer to function: result type, "(", then "far X::" for a member
               pointer or the pointer word, then "*)" and the parameter list. */
        if(T(T(type,TYPE_TARGET),TYPE_KIND)==TK_FUNCTION) {
            function=T(type,TYPE_TARGET);
            member_pointer=CPP_MODE && TS(type,TYPE_PTR_MODE)==TO_MEMBER;
            APPEND_TYPE_SPELLING(T(function,TYPE_TARGET),out);
            APPEND_CHAR('(',out);
            if(member_pointer) {
                APPEND_TEXT((TB(function,TYPE_FUNC_FLAGS)&FUNCF_FAR)?STR_FAR:STR_NEAR,out);
                APPEND_TYPE_SPELLING(T(function,TYPE_MEMBER_CLASS),out);
                APPEND_TEXT(STR_COLON_COLON,out);
            } else
                APPEND_TEXT(TYPE_KIND_NAMES[T(type,TYPE_KIND)],out);
#ifndef TC101       /* 1.01 does not name the calling convention */
            if(TB(function,TYPE_CALL_CONV)==CC_PASCAL)
                APPEND_TEXT(STR_PASCAL,out);
#endif
            APPEND_TEXT(STR_STAR_RPAREN,out);
            APPEND_PARAM_LIST(function,0,out);
        } else {
            APPEND_TYPE_SPELLING(T(type,TYPE_TARGET),out);
            APPEND_CHAR(' ',out);
            if(CPP_MODE && T(T(type,TYPE_TARGET),TYPE_MEMBER_CLASS)) {
                APPEND_TYPE_SPELLING(T(T(type,TYPE_TARGET),TYPE_MEMBER_CLASS),out);
                APPEND_TEXT(STR_COLON_COLON,out);
            } else
                APPEND_TEXT(TYPE_KIND_NAMES[T(type,TYPE_KIND)],out);
                /* A near pointer with mode 1..3 gets its qualifier word from
                   POINTER_QUALIFIER_TEXTS. */
            if(T(type,TYPE_KIND)==TK_NEAR_PTR && TS(type,TYPE_PTR_MODE)!=0 && TS(type,TYPE_PTR_MODE)<4)
                APPEND_TEXT(POINTER_QUALIFIER_TEXTS[TS(type,TYPE_PTR_MODE)],out);
            APPEND_CHAR((TB(type,TYPE_ATTRS)&TYPEF_REFERENCE)?'&':'*',out);
        }
        if(TB(type,TYPE_ATTRS)&TYPEF_CONST)
            APPEND_TEXT(STR_CONST_2,out);
        if(TB(type,TYPE_ATTRS)&TYPEF_VOLATILE)
            APPEND_TEXT(STR_VOLATILE_2,out);
        break;
    case TK_ARRAY:
        APPEND_TYPE_SPELLING(T(type,TYPE_TARGET),out);
        APPEND_CHAR('[',out);
            /* An array with attribute 0x20 is printed as "[]", probably one of unknown size. */
        if(!(TB(type,TYPE_ATTRS)&0x20))
            APPEND_DECIMAL((unsigned long)TL(type,TYPE_ARRAY_COUNT),out);
        APPEND_CHAR(']',out);
        break;
    case TK_STRUCT:
    case TK_UNION:
#ifdef TC101       /* 1.01 goes on with the unqualified type, which is the class record */
        type=T(type,TYPE_TAG_BODY);
#endif
        if(!CPP_MODE)
            APPEND_TEXT(TYPE_KIND_NAMES[T(type,TYPE_KIND)],out);
        if((SYB(LINK(CLASS_BODY(type),TAG_SYMBOL),SYM_STORAGE_CLASS)>>3)==SC_TAG)
            APPEND_SYMBOL_NAME(LINK(CLASS_BODY(type),TAG_SYMBOL),out);
        else if(CPP_MODE)
            APPEND_TEXT(T(type,TYPE_KIND)==TK_STRUCT?STR_STRUCT:STR_UNION,out);
        break;
    case TK_FUNCTION:
        APPEND_TYPE_SPELLING(T(type,TYPE_TARGET),out);
        APPEND_PARAM_LIST(type,0,out);
        break;
    default:
        APPEND_TEXT(TYPE_KIND_NAMES[T(type,TYPE_KIND)],out);
        break;
    }
}
/* APPEND_FUNCTION_NAME: appends the name of a function symbol. In C++ the class owner
   (or the symbol's own class when it is a member) comes first as "X::". Then by
   SYM_FUNC_KIND: 0 the plain name, FK_OPERATOR "operator " and the name, FK_CONVERSION
   "operator " and the result type, FK_CONSTRUCTOR the class name (*skip is set when
   the class has virtual bases, so callers drop the extra hidden argument),
   FK_DESTRUCTOR "~" and the class name. Enumeration constants (SC_ENUM_CONST) and
   non-functions just give their name. */
static void near pascal APPEND_FUNCTION_NAME(register unsigned int symbol,register unsigned int owner,
    unsigned char far *skip,struct NameBuffer far *out)
{
    *skip=0;
    if(CPP_MODE) {
        if(!owner && (SYB(symbol,SYM_FLAGS)&SFLAG_MEMBER))
            owner=S(S(symbol,SYM_OWNER_CLASS),SYM_TYPE);
        if(owner) {
            APPEND_SYMBOL_NAME(LINK(CLASS_BODY(owner),TAG_SYMBOL),out);
            APPEND_TEXT(STR_COLON_COLON,out);
        }
        if((SYB(symbol,SYM_STORAGE_CLASS)>>3)==SC_ENUM_CONST || T(S(symbol,SYM_TYPE),TYPE_KIND)!=TK_FUNCTION) {
            APPEND_SYMBOL_NAME(symbol,out);
        } else {
            switch(S(symbol,SYM_FUNC_KIND)) {
            case 0:
                APPEND_SYMBOL_NAME(symbol,out);
                break;
            case FK_OPERATOR:
                APPEND_TEXT(STR_OPERATOR_3,out);
                APPEND_SYMBOL_NAME(symbol,out);
                break;
            case FK_CONVERSION:
                APPEND_TEXT(STR_OPERATOR_3,out);
                APPEND_TYPE_SPELLING(T(S(symbol,SYM_TYPE),TYPE_TARGET),out);
                break;
            case FK_CONSTRUCTOR:
                *skip=(CLASS_FLAGS(owner)&TAGF_VIRTUAL_BASES)!=0;
                APPEND_SYMBOL_NAME(LINK(CLASS_BODY(owner),TAG_SYMBOL),out);
                break;
            case FK_DESTRUCTOR:
                APPEND_CHAR('~',out);
                APPEND_SYMBOL_NAME(LINK(CLASS_BODY(owner),TAG_SYMBOL),out);
                break;
            }
        }
    } else
        APPEND_SYMBOL_NAME(symbol,out);
}
/* FORMAT_CALL_SIGNATURE: spells a call as written: the called function's name and the
   types of the actual arguments, "f(int,char *)", for messages such as "could not find
   a match". expression is the call node: its left operand is the function node (whose
   left is the symbol and whose EXPR_SCOPE_CLASS, if set, replaces owner), its right
   operand the argument list (each list node: next in EXPR_LEFT, the argument in
   EXPR_RIGHT). For a member call the hidden this argument (and the virtual-base
   argument of a constructor) is skipped; for a destructor no arguments are shown. */
char far * far pascal FORMAT_CALL_SIGNATURE(unsigned int expression,unsigned int owner)
{
    register unsigned int argument;
    unsigned char skip;
    char far *start;
    start=BCC_DEBUG_NAME+DIAG_NAME_BUFFER.count;
#ifndef TC101       /* 1.01 takes the owner as given, without the scope class of the call */
    if(E(E(expression,EXPR_LEFT),EXPR_SCOPE_CLASS))
        owner=E(E(expression,EXPR_LEFT),EXPR_SCOPE_CLASS);
#endif
    APPEND_FUNCTION_NAME(E(E(expression,EXPR_LEFT),EXPR_LEFT),owner,&skip,&DIAG_NAME_BUFFER);
    APPEND_CHAR('(',&DIAG_NAME_BUFFER);
    if(!CPP_MODE || S(E(E(expression,EXPR_LEFT),EXPR_LEFT),SYM_FUNC_KIND)!=FK_DESTRUCTOR) {
        argument=E(expression,EXPR_RIGHT);
        if(CPP_MODE && owner) {
            if(argument)
                argument=E(argument,EXPR_LEFT);
            if(skip && argument)
                argument=E(argument,EXPR_LEFT);
        }
        while(argument) {
            APPEND_TYPE_SPELLING(E(E(argument,EXPR_RIGHT),EXPR_TYPE),&DIAG_NAME_BUFFER);
            argument=E(argument,EXPR_LEFT);
            if(argument)
                APPEND_CHAR(',',&DIAG_NAME_BUFFER);
        }
    }
    APPEND_CHAR(')',&DIAG_NAME_BUFFER);
    APPEND_CHAR(0,&DIAG_NAME_BUFFER);
    return start;
}
/* FORMAT_SYMBOL: spells symbol: "name", or in C++ for a function "X::name(params) const". */
char far * far pascal FORMAT_SYMBOL(register unsigned int symbol)
{
    char far *start;
    unsigned char skip;
    unsigned int owner;
    start=BCC_DEBUG_NAME+DIAG_NAME_BUFFER.count;
    owner=(SYB(symbol,SYM_FLAGS)&SFLAG_MEMBER)?S(S(symbol,SYM_OWNER_CLASS),SYM_TYPE):0;
    APPEND_FUNCTION_NAME(symbol,owner,&skip,&DIAG_NAME_BUFFER);
    if(CPP_MODE && T(S(symbol,SYM_TYPE),TYPE_KIND)==TK_FUNCTION) {
        if(S(symbol,SYM_FUNC_KIND)==FK_DESTRUCTOR)
            APPEND_TEXT(STR_LPAREN_RPAREN,&DIAG_NAME_BUFFER);
        else
            APPEND_PARAM_LIST(S(symbol,SYM_TYPE),skip,&DIAG_NAME_BUFFER);
        if(TB(S(symbol,SYM_TYPE),TYPE_ATTRS)&TYPEF_CONST)
            APPEND_TEXT(STR_CONST_3,&DIAG_NAME_BUFFER);
        if(TB(S(symbol,SYM_TYPE),TYPE_ATTRS)&TYPEF_VOLATILE)
            APPEND_TEXT(STR_VOLATILE_3,&DIAG_NAME_BUFFER);
    }
    APPEND_CHAR(0,&DIAG_NAME_BUFFER);
    return start;
}
/* FORMAT_MEMBER: spells a class member as "X::name". Static members and member
   functions (kinds 2 and 3 in MEMB_FLAGS) are spelled through their symbol
   (FORMAT_SYMBOL). */
long far pascal FORMAT_MEMBER(register unsigned int member)
{
    char far *start;
    union NameTextRef reference;
    char far *text;
    unsigned char value;
    register unsigned int type;
    start=BCC_DEBUG_NAME+DIAG_NAME_BUFFER.count;
    switch(MB(member,MEMB_FLAGS)&MEMBF_KIND) {
    case MEMBER_IS_STATIC:
    case MEMBER_IS_FUNCTION:
        return (long)FORMAT_SYMBOL(M(member,MEMB_VALUE));
    case MEMBER_IS_FIELD:
        type=M(member,MEMB_CLASS);
        break;
    case MEMBER_IS_ENUMERATOR:
        type=M(member,MEMB_CLASS);
        break;
    }
    APPEND_SYMBOL_NAME(LINK(CLASS_BODY(type),TAG_SYMBOL),&DIAG_NAME_BUFFER);
    APPEND_TEXT(STR_COLON_COLON,&DIAG_NAME_BUFFER);
    reference.raw=*(char far * far *)MK_FP(NAME_POOL_SEG,M(member,MEMB_NAME)+NAME_TEXT_OFFSET);
    text=MK_FP(*reference.parts.segment,reference.parts.offset);
    while((value=*text++)!=0)
        APPEND_CHAR(value,&DIAG_NAME_BUFFER);
    APPEND_CHAR(0,&DIAG_NAME_BUFFER);
    return (long)start;
}
/* SPELL_SYMBOL_WITH_TYPE: spells symbol as if its type were type (for example to show
   the other one of two clashing overloads), then puts the real type back. No expression
   is built. */
long far pascal SPELL_SYMBOL_WITH_TYPE(register unsigned int symbol,unsigned int type)
{
    unsigned int saved_type;
    char far *text;
    saved_type=S(symbol,SYM_TYPE);
    S(symbol,SYM_TYPE)=type;
    text=FORMAT_SYMBOL(symbol);
    S(symbol,SYM_TYPE)=saved_type;
    return (long)text;
}
/* CLASS_NAME_OF_TYPE: the name of the class, struct, union or enum type type, as text. */
#ifdef TC101       /* 1.01 keeps the type in no register here */
long far pascal CLASS_NAME_OF_TYPE(unsigned int type)
#else
long far pascal CLASS_NAME_OF_TYPE(register unsigned int type)
#endif
{
    return (long)SYMBOL_NAME_TEXT(LINK(CLASS_BODY(type),TAG_SYMBOL));
}
/* FORMAT_SPECIAL_MEMBER: spells a compiler-generated special member of class type: kind
   TOK_ASSIGN "X::operator=(...)", kind 6 the destructor "X::~X(...)", else the
   constructor "X::X(...)". reference set puts "X&" between the parentheses (copy
   constructor or assignment). */
long far pascal FORMAT_SPECIAL_MEMBER(unsigned int kind,unsigned int reference,unsigned int type)
{
    char far *start;
    register unsigned int symbol;
    start=BCC_DEBUG_NAME+DIAG_NAME_BUFFER.count;
    symbol=LINK(CLASS_BODY(type),TAG_SYMBOL);
    APPEND_SYMBOL_NAME(symbol,&DIAG_NAME_BUFFER);
    APPEND_TEXT(STR_COLON_COLON,&DIAG_NAME_BUFFER);
    if(kind==11)
        APPEND_TEXT(STR_OPERATOR_4,&DIAG_NAME_BUFFER);
    else {
        if(kind==6)
            APPEND_CHAR('~',&DIAG_NAME_BUFFER);
        APPEND_SYMBOL_NAME(symbol,&DIAG_NAME_BUFFER);
    }
    APPEND_CHAR('(',&DIAG_NAME_BUFFER);
    if(reference) {
        APPEND_SYMBOL_NAME(symbol,&DIAG_NAME_BUFFER);
        APPEND_CHAR('&',&DIAG_NAME_BUFFER);
    }
    APPEND_CHAR(')',&DIAG_NAME_BUFFER);
    APPEND_CHAR(0,&DIAG_NAME_BUFFER);
    return (long)start;
}
/* FORMAT_TYPE: spells type alone, for example "unsigned int far *". */
long far pascal FORMAT_TYPE(unsigned int type)
{
    char far *start;
    start=BCC_DEBUG_NAME+DIAG_NAME_BUFFER.count;
    APPEND_TYPE_SPELLING(type,&DIAG_NAME_BUFFER);
    APPEND_CHAR(0,&DIAG_NAME_BUFFER);
    return (long)start;
}
/* REQUIRED_TYPE_TEXT: text for messages saying what kind of type an operator needs: "an
   integral type", "a pointer type", ... by category, a class of kinds as in EXPR_FLAGS
   (KIND.H; inferred from the four values and their texts, no caller is in these
   sources); anything else "a simple type". */
char far * far pascal REQUIRED_TYPE_TEXT(unsigned int category)
{
    switch(category) {
    case INTEGER_KIND: return STR_AN_INTEGRAL_TYPE;
    case POINTER_KIND: return STR_A_POINTER_TYPE;
    case SCALAR_KIND: return STR_A_SCALAR_TYPE;
    case NUMBER_KIND: return STR_AN_ARITHMETIC_TYPE;
    default: return STR_A_SIMPLE_TYPE;
    }
}
/* LINKAGE_NAME: the name of a linkage (SYM_LINKAGE): 1 "C++", 2 "C", 3 "Pascal"; others "C++". */
long far pascal LINKAGE_NAME(unsigned int language)
{
    switch(language) {
    case 1: return (long)(char far *)STR_C_3;
    case 2: return (long)(char far *)STR_C_4;
    case 3: return (long)(char far *)STR_PASCAL_2;
    }
    return (long)(char far *)STR_C_3;
}
/* FORMAT_MEMBER_NAME: spells a member name that may not have a symbol yet (for "not a
   member" and similar messages). kind as SYM_FUNC_KIND: 0 the name, FK_OPERATOR
   "operator " and the name, FK_CONVERSION "operator " and the target of type (or just
   "type conversion" when type is 0), FK_CONSTRUCTOR the class name of member_type,
   FK_DESTRUCTOR "~" and that name. When type
   is a function type its parameter list follows. Returns 0 for an unknown kind. */
char far * far pascal FORMAT_MEMBER_NAME(REGISTER_20 unsigned int name,unsigned int kind,
    REGISTER_101 unsigned int type,unsigned int member_type)
{
    char far *start;
    start=BCC_DEBUG_NAME+DIAG_NAME_BUFFER.count;
    switch(kind) {
    case 0:
append_name:
        APPEND_TEXT(MK_FP(*NAME(name).segment,NAME(name).offset),&DIAG_NAME_BUFFER);
        break;
    case FK_OPERATOR:
        APPEND_TEXT(STR_OPERATOR_3,&DIAG_NAME_BUFFER);
        APPEND_TEXT(MK_FP(*NAME(name).segment,NAME(name).offset),&DIAG_NAME_BUFFER);
        break;
    case FK_CONVERSION:
        if(!type)
            return STR_TYPE_CONVERSION;
        APPEND_TEXT(STR_OPERATOR_3,&DIAG_NAME_BUFFER);
        APPEND_TYPE_SPELLING(T(type,TYPE_TARGET),&DIAG_NAME_BUFFER);
        break;
    case FK_CONSTRUCTOR:
    case FK_DESTRUCTOR:
        if(kind==FK_DESTRUCTOR)
            APPEND_CHAR('~',&DIAG_NAME_BUFFER);
        APPEND_SYMBOL_NAME(LINK(CLASS_BODY(member_type),TAG_SYMBOL),&DIAG_NAME_BUFFER);
        break;
    default:
        return 0;
    }
    if(type && T(type,TYPE_KIND)==TK_FUNCTION)
        APPEND_PARAM_LIST(type,kind==FK_CONSTRUCTOR && (CLASS_FLAGS(member_type)&TAGF_VIRTUAL_BASES),&DIAG_NAME_BUFFER);
    APPEND_CHAR(0,&DIAG_NAME_BUFFER);
    return start;
}
