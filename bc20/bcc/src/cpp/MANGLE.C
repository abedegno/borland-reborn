/* target: ovr070_C14UNIT */
/* opts: -mm -G- -O -Z -p -Y -B -TjNOSMART -Tm2 */
/* Role: C++ names: name mangling for symbols, member functions, operators, conversions and
   argument types; decimal output used by type spelling. Entry points: APPEND_DECIMAL,
   MANGLE_PLAIN_NAME, MANGLE_FUNCTION_PREFIX, MANGLE_SYMBOL_NAME, MANGLE_MEMBER_NAME. Map of
   all sources: docs/SOURCE-MAP.md. */
/* Overview: Borland C++ name mangling, the link names that encode a C++ symbol's
   class and parameter types. MANGLE_SYMBOL_NAME is the main entry, used when a symbol
   is written to the object file and to name per-function and virtual table segments
   (CPPCTOR.C, CPPFINAL.C); MANGLE_MEMBER_NAME does the same for a member record;
   MANGLE_PLAIN_NAME and MANGLE_FUNCTION_PREFIX are also used by the type spelling for
   messages, and APPEND_DECIMAL by type spelling (diag/).
   The form built here is
     @Class@name$q<arguments>            member function
     @name$q<arguments>                  ordinary function
     @Class@$b<op>$q... / @Class@$o<type>$q...   operators / conversion functions
     @Class@name                         static data member, ordinary data
   with 'x' and 'w' before the 'q' for const and volatile member functions, and '0'
   after "@Class@" when the class is huge (TAGF_HUGE_CLASS) or OPTION_FLAG is set (the
   same test that makes its virtual table far, see CREATE_VTABLE_SYMBOL). Argument
   types: one or two letters per type from MANGLE_TYPE_CODES (qualifiers 'x' const, 'w'
   volatile first), 'p'/'r' near pointer/reference, 'n'/'m' far pointer/reference,
   'a<count>$' arrays, 'q...$' functions, length-prefixed names for classes and enums,
   'v' for no arguments, 'e' for an ellipsis, and 't<code>' to repeat an earlier
   argument's type (codes from MANGLE_BACKREF_CODES; only for types longer than two
   letters).
   All output goes into a NameBuffer (length plus text, at most 0x1FF characters);
   MANGLE_SYMBOL_NAME and MANGLE_MEMBER_NAME use the shared MANGLED_NAME_BUFFER and
   shorten the result to 63 characters, replacing the last two with a checksum of the
   cut-off part. The operator names come from TOKEN_FROM_NAME of the function name
   (token codes, see TOKEN.H). */
#include <dos.h>
#include "VERSION.H"
#include "MANGLE.H"
#include "TOKEN.H"
#include "SYMCLASS.H"
#include "POOL.H"
#define NAME_REF(n) (*(char far * far *)MK_FP(NAME_POOL_SEG,(n)+2))

/* MANGLE_CHAR / MANGLE_STRING: append a character or a zero-ended string to out, dropping what
   does not fit. */
static void near pascal MANGLE_CHAR(char letter,struct NameBuffer far *out)
{
    if(out->length<0x1FF)
        out->text[out->length++]=letter;
}
/* MANGLE_STRING: appends the zero-ended string text to out. */
static void near pascal MANGLE_STRING(char far *text,struct NameBuffer far *out)
{
    char letter;
    while((letter=*text++)!=0)
        MANGLE_CHAR(letter,out);
}

/* MANGLE_NAME_OF: appends the name of symbol (nothing for 0 or an unnamed symbol); the
   name record holds a far pointer to the text through a bank segment word. */
static void near pascal MANGLE_NAME_OF(register unsigned int symbol,
    struct NameBuffer far *out)
{
    union NameTextRef reference;
    char far *text;

    if(symbol && SYM_W(symbol,SYM_NAME)) {
        reference.raw=NAME_REF(SYM_W(symbol,SYM_NAME));
        text=MK_FP(*reference.parts.segment,reference.parts.offset);
        MANGLE_STRING(text,out);
    }
}

/* APPEND_DECIMAL: appends value in decimal. */
void far pascal APPEND_DECIMAL(unsigned long value,struct NameBuffer far *out)
{
    unsigned int digits[12];
    register int index=12;

    do {
        ((unsigned int far *)digits)[--index]=(unsigned int)(value%10UL)+'0';
        value/=10UL;
    } while(value!=0);
    while(index<=11)
        MANGLE_CHAR((char)((unsigned int far *)digits)[index++],out);
}

/* MANGLE_COUNTED_NAME: appends a symbol's name preceded by its length in decimal (the form used
   for class and enum types among the arguments). */
static void near pascal MANGLE_COUNTED_NAME(unsigned int symbol,
    struct NameBuffer far *out)
{
    struct NameBuffer temporary;
    register int index;

    temporary.length=0;
    MANGLE_NAME_OF(symbol,&temporary);
    APPEND_DECIMAL((unsigned long)temporary.length,out);
    index=0;
    while(index<(int)temporary.length) {
        MANGLE_CHAR(temporary.text[index],out);
        ++index;
    }
}

/* MANGLE_CLASS_PREFIX: appends '@' and, for a member, the class name, '@' and the marker '0'
   for a huge class (or with OPTION_FLAG). owner is the class's tag symbol or 0. */
#ifdef TC101       /* 1.01 has no huge classes, so no 0 after the class name */
static void near pascal MANGLE_CLASS_PREFIX(unsigned int owner,
    struct NameBuffer far *out)
{
    MANGLE_CHAR('@',out);
    if(owner) {
        MANGLE_NAME_OF(owner,out);
        MANGLE_CHAR('@',out);
    }
}
#else
static void near pascal MANGLE_CLASS_PREFIX(register unsigned int owner,
    struct NameBuffer far *out)
{
    MANGLE_CHAR('@',out);
    if(owner) {
        MANGLE_NAME_OF(owner,out);
        MANGLE_CHAR('@',out);
        if(OPTION_FLAG || (TAG_W(CLASS_BODY(SYM_W(owner,SYM_TYPE)),TAG_CLASS_FLAGS)&TAGF_HUGE_CLASS))
            MANGLE_CHAR('0',out);
    }
}
#endif

/* MANGLE_PLAIN_NAME: out = @[Class@]name, the mangled name of a data symbol, or the
   start of a function's name. */
void far pascal MANGLE_PLAIN_NAME(unsigned int owner,unsigned int symbol,
    struct NameBuffer far *out)
{
    out->length=0;
    MANGLE_CLASS_PREFIX(owner,out);
    MANGLE_NAME_OF(symbol,out);
}

/* MANGLE_TYPE: appends the encoding of type (see the overview); '?' for a missing type.
   Pointers, arrays and functions continue with the encoding of their target type. */
static void near pascal MANGLE_TYPE(register unsigned int type,
    struct NameBuffer far *out)
{
    if(!type) {
        MANGLE_CHAR('?',out);
        return;
    }
    if(TYPE_B(type,TYPE_ATTRS)&TYPEF_CONST)
        MANGLE_CHAR('x',out);
    if(TYPE_B(type,TYPE_ATTRS)&TYPEF_VOLATILE)
        MANGLE_CHAR('w',out);
    switch(TYPE_W(type,TYPE_KIND)) {
    case TK_ENUM:
        MANGLE_COUNTED_NAME(TAG_W(CLASS_BODY(type),TAG_SYMBOL),out);
        return;
    case TK_NEAR_PTR:
        MANGLE_CHAR((TYPE_B(type,TYPE_ATTRS)&TYPEF_REFERENCE)?'r':'p',out);
        MANGLE_TYPE(TYPE_W(type,TYPE_TARGET),out);
        return;
    case TK_FAR_PTR:
        MANGLE_CHAR((TYPE_B(type,TYPE_ATTRS)&TYPEF_REFERENCE)?'m':'n',out);
        MANGLE_TYPE(TYPE_W(type,TYPE_TARGET),out);
        return;
    case TK_SEG_PTR:
    case TK_HUGE_PTR:
        MANGLE_STRING(MANGLE_TYPE_CODES[TYPE_W(type,TYPE_KIND)],out);
        MANGLE_TYPE(TYPE_W(type,TYPE_TARGET),out);
        return;
    case TK_ARRAY:
        MANGLE_CHAR('a',out);
        if(!((unsigned int)TYPE_B(type,TYPE_ATTRS)&TYPEF_REFERENCE))
            APPEND_DECIMAL(TYPE_UL(type,TYPE_ARRAY_COUNT),out);
        MANGLE_CHAR('$',out);
        MANGLE_TYPE(TYPE_W(type,TYPE_TARGET),out);
        return;
    case TK_STRUCT:
    case TK_UNION:
        MANGLE_COUNTED_NAME(TAG_W(CLASS_BODY(type),TAG_SYMBOL),out);
        return;
    case TK_FUNCTION:
        MANGLE_CHAR('q',out);
        MANGLE_ARGUMENTS(type,0,0,out);
        MANGLE_CHAR('$',out);
        MANGLE_TYPE(TYPE_W(type,TYPE_TARGET),out);
        return;
    default:
        MANGLE_STRING(MANGLE_TYPE_CODES[TYPE_W(type,TYPE_KIND)],out);
        return;
    }
}

/* HAS_SHORT_CODE: 1 when type is a basic type whose encoding, with a qualifier letter, is at
   most two characters: repeating it is shorter than a 't' back-reference. */
static unsigned char near pascal HAS_SHORT_CODE(register unsigned int type)
{
    unsigned int qualifier;

    qualifier=(TYPE_B(type,TYPE_ATTRS)&(TYPEF_CONST|TYPEF_VOLATILE))!=0;
    return (int)TYPE_W(type,TYPE_KIND)<=TK_VOID &&
        STRING_LENGTH(MANGLE_TYPE_CODES[TYPE_W(type,TYPE_KIND)])+qualifier<=2;
}

/* MANGLE_ARGUMENTS: appends the parameter types of function type, skipping the first
   parameter when skip_this is set and the next when skip_hidden is set (the hidden
   virtual-base flag of a constructor or the flags of a destructor). A type equal to an
   earlier parameter's (up to 35 remembered) is written as 't' plus the earlier
   position's code. */
#ifdef TC101       /* 1.01 keeps the back-reference search in a register and the count in memory */
static void near pascal MANGLE_ARGUMENTS(unsigned int type,unsigned char skip_this,
    unsigned char skip_hidden,struct NameBuffer far *out)
{
    unsigned char variadic;
    unsigned int earlier[36];
    register unsigned int parameter;
    register int search;
    int count;

    parameter=TYPE_W(type,TYPE_PARAMS);
    variadic=(TYPE_B(type,TYPE_FUNC_FLAGS)&FUNCF_ELLIPSIS)!=0;
    if(skip_this)
        parameter=FORMAL_W(parameter,FORMAL_NEXT);
    if(skip_hidden)
        parameter=FORMAL_W(parameter,FORMAL_NEXT);
    count=0;
    if(!parameter)
        MANGLE_CHAR('v',out);
    else {
        do {
            if(count<=35)
                ((unsigned int far *)earlier)[++count]=FORMAL_W(parameter,FORMAL_TYPE);
            if(HAS_SHORT_CODE(FORMAL_W(parameter,FORMAL_TYPE)))
                MANGLE_TYPE(FORMAL_W(parameter,FORMAL_TYPE),out);
            else {
                for(search=1;
                    search<count &&
                        !TYPES_COMPATIBLE(((unsigned int far *)earlier)[search],
                            FORMAL_W(parameter,FORMAL_TYPE),0);
                    ++search)
                    ;
                if(search>=count)
                    MANGLE_TYPE(FORMAL_W(parameter,FORMAL_TYPE),out);
                else {
                    MANGLE_CHAR('t',out);
                    MANGLE_CHAR(MANGLE_BACKREF_CODES[search],out);
                }
            }
            parameter=FORMAL_W(parameter,FORMAL_NEXT);
        } while(parameter);
    }
    if(variadic)
        MANGLE_CHAR('e',out);
}
#else
static void near pascal MANGLE_ARGUMENTS(unsigned int type,unsigned char skip_this,
    unsigned char skip_hidden,struct NameBuffer far *out)
{
    unsigned char variadic;
    union ArgumentHistory workspace;
    register unsigned int parameter;
    register int count;

    parameter=TYPE_W(type,TYPE_PARAMS);
    variadic=(TYPE_B(type,TYPE_FUNC_FLAGS)&FUNCF_ELLIPSIS)!=0;
    if(skip_this)
        parameter=FORMAL_W(parameter,FORMAL_NEXT);
    if(skip_hidden)
        parameter=FORMAL_W(parameter,FORMAL_NEXT);
    count=0;
    if(!parameter)
        MANGLE_CHAR('v',out);
    else {
        do {
            if(count<=35)
                ((unsigned int far *)workspace.slots)[++count]=FORMAL_W(parameter,FORMAL_TYPE);
            if(HAS_SHORT_CODE(FORMAL_W(parameter,FORMAL_TYPE)))
                MANGLE_TYPE(FORMAL_W(parameter,FORMAL_TYPE),out);
            else {
                for(workspace.fields.search=1;
                    workspace.fields.search<count &&
                        !TYPES_COMPATIBLE(((unsigned int far *)workspace.slots)[workspace.fields.search],
                            FORMAL_W(parameter,FORMAL_TYPE),0);
                    ++workspace.fields.search)
                    ;
                if(workspace.fields.search>=count)
                    MANGLE_TYPE(FORMAL_W(parameter,FORMAL_TYPE),out);
                else {
                    MANGLE_CHAR('t',out);
                    MANGLE_CHAR(MANGLE_BACKREF_CODES[workspace.fields.search],out);
                }
            }
            parameter=FORMAL_W(parameter,FORMAL_NEXT);
        } while(parameter);
    }
    if(variadic)
        MANGLE_CHAR('e',out);
}
#endif

/* MANGLE_BINARY_OPERATOR: @[Class@]$b<name> for a binary operator function; operation is the
   operator's token code and selects the short name (add, sub, asg, ...; '?' if unknown;
   r-prefixed names for compound assignments). */
static void near pascal MANGLE_BINARY_OPERATOR(unsigned int owner,unsigned int operation,
    struct NameBuffer far *out)
{
    char far *text;

    MANGLE_CLASS_PREFIX(owner,out);
    MANGLE_CHAR('$',out);
    MANGLE_CHAR('b',out);
    switch(operation) {
    case TOK_PLUS:
        text=(char far *)STR_ADD;
        break;
    case TOK_MINUS:
        text=(char far *)STR_SUB;
        break;
    case TOK_STAR:
        text=(char far *)STR_MUL;
        break;
    case TOK_DIVIDE:
        text=(char far *)STR_DIV;
        break;
    case TOK_MODULO:
        text=(char far *)STR_MOD;
        break;
    case TOK_XOR:
        text=(char far *)STR_X;
        break;
    case TOK_AMPERSAND:
        text=(char far *)STR_AND;
        break;
    case TOK_OR:
        text=(char far *)STR_OR;
        break;
    case TOK_TILDE:
        text=(char far *)STR_CMP;
        break;
    case TOK_ASSIGN:
        text=(char far *)STR_ASG;
        break;
    case TOK_LT:
        text=(char far *)STR_LSS;
        break;
    case TOK_GT:
        text=(char far *)STR_GTR;
        break;
    case TOK_ADD_ASSIGN:
        text=(char far *)STR_RPLU;
        break;
    case TOK_SUB_ASSIGN:
        text=(char far *)STR_RMIN;
        break;
    case TOK_MUL_ASSIGN:
        text=(char far *)STR_RMUL;
        break;
    case TOK_DIV_ASSIGN:
        text=(char far *)STR_RDIV;
        break;
    case TOK_MOD_ASSIGN:
        text=(char far *)STR_RMOD;
        break;
    case TOK_XOR_ASSIGN:
        text=(char far *)STR_RXOR;
        break;
    case TOK_AND_ASSIGN:
        text=(char far *)STR_RAND;
        break;
    case TOK_OR_ASSIGN:
        text=(char far *)STR_ROR;
        break;
    case TOK_SHL:
        text=(char far *)STR_LSH;
        break;
    case TOK_SHR:
        text=(char far *)STR_RSH;
        break;
    case TOK_SHL_ASSIGN:
        text=(char far *)STR_RLSH;
        break;
    case TOK_SHR_ASSIGN:
        text=(char far *)STR_RRSH;
        break;
    case TOK_EQ:
        text=(char far *)STR_EQL;
        break;
    case TOK_NE:
        text=(char far *)STR_NEQ;
        break;
    case TOK_LE:
        text=(char far *)STR_LEQ;
        break;
    case TOK_GE:
        text=(char far *)STR_GEQ;
        break;
    case TOK_ANDAND:
        text=(char far *)STR_LAND;
        break;
    case TOK_OROR:
        text=(char far *)STR_LOR;
        break;
    case TOK_LPAREN:
        text=(char far *)STR_CALL;
        break;
    case TOK_LBRACKET:
        text=(char far *)STR_SUBS;
        break;
    case TOK_NEW:
        text=(char far *)STR_NEW_2;
        break;
    case TOK_DELETE:
        text=(char far *)STR_DELE;
        break;
    case TOK_ARROW:
        text=(char far *)STR_AROW;
        break;
    case TOK_COMMA:
        text=(char far *)STR_COMA;
        break;
    case TOK_ARROW_STAR:
        text=(char far *)STR_ARWM;
        break;
    default:
        text=(char far *)STR_QUEST;
        break;
    }
    while(*text)
        MANGLE_CHAR(*text++,out);
}

/* MANGLE_UNARY_OPERATOR: the same for the one-operand forms: unary operators (unary +
   and -, ind for *, adr for &, not, inc, dec, cmp for ~), constructors (ctr),
   destructors (dtr), new and delete. */
static void near pascal MANGLE_UNARY_OPERATOR(unsigned int owner,unsigned int operation,
    struct NameBuffer far *out)
{
    char far *text;

    MANGLE_CLASS_PREFIX(owner,out);
    MANGLE_CHAR('$',out);
    MANGLE_CHAR('b',out);
    switch(operation) {
    case TOK_PLUS:
        text=(char far *)STR_ADD;
        break;
    case TOK_MINUS:
        text=(char far *)STR_SUB;
        break;
    case TOK_STAR:
        text=(char far *)STR_IND;
        break;
    case TOK_AMPERSAND:
        text=(char far *)STR_ADR;
        break;
    case TOK_TILDE:
        text=(char far *)STR_CMP;
        break;
    case TOK_NOT:
        text=(char far *)STR_NOT;
        break;
    case TOK_INC:
        text=(char far *)STR_INC;
        break;
    case TOK_DEC:
        text=(char far *)STR_DEC;
        break;
    case NAME_CONSTRUCTOR:
        text=(char far *)STR_CTR;
        break;
    case NAME_DESTRUCTOR:
        text=(char far *)STR_DTR;
        break;
    case TOK_NEW:
        text=(char far *)STR_NEW_2;
        break;
    case TOK_DELETE:
        text=(char far *)STR_DELE;
        break;
    default:
        text=(char far *)STR_QUEST;
        break;
    }
    while(*text)
        MANGLE_CHAR(*text++,out);
}

/* MANGLE_CONVERSION: @[Class@]$o<type> for a conversion function to type. */
static void near pascal MANGLE_CONVERSION(unsigned int owner,unsigned int type,
    struct NameBuffer far *out)
{
    MANGLE_CLASS_PREFIX(owner,out);
    MANGLE_CHAR('$',out);
    MANGLE_CHAR('o',out);
    MANGLE_TYPE(type,out);
}

/* MANGLE_FUNCTION_PREFIX: out = the part of a function's mangled name before its
   argument types, ending in $q (with x/w for const/volatile functions). The form
   depends on SYM_FUNC_KIND: 0 plain name, 1 operator function (unary when it has a
   single parameter, counting this), 2 conversion function, 3 constructor, 4 destructor.
   owner is the class's tag symbol or 0. */
void far pascal MANGLE_FUNCTION_PREFIX(register unsigned int owner,
    register unsigned int symbol,struct NameBuffer far *out)
{
    unsigned int parameter;

    out->length=0;
    switch(SYM_W(symbol,SYM_FUNC_KIND)) {
    case 0:
        MANGLE_PLAIN_NAME(owner,symbol,out);
        break;
    case FK_OPERATOR:
        parameter=TYPE_W(SYM_W(symbol,SYM_TYPE),TYPE_PARAMS);
        if(FORMAL_W(parameter,FORMAL_NEXT)==0)
            MANGLE_UNARY_OPERATOR(owner,TOKEN_FROM_NAME(SYM_W(symbol,SYM_NAME)),out);
        else
            MANGLE_BINARY_OPERATOR(owner,TOKEN_FROM_NAME(SYM_W(symbol,SYM_NAME)),out);
        break;
    case FK_CONVERSION:
        MANGLE_CONVERSION(owner,TYPE_W(SYM_W(symbol,SYM_TYPE),TYPE_TARGET),out);
        break;
    case FK_CONSTRUCTOR:
        MANGLE_UNARY_OPERATOR(owner,5,out);
        break;
    case FK_DESTRUCTOR:
        MANGLE_UNARY_OPERATOR(owner,6,out);
        break;
    }
    MANGLE_CHAR('$',out);
    if(TYPE_B(SYM_W(symbol,SYM_TYPE),TYPE_ATTRS)&TYPEF_CONST)
        MANGLE_CHAR('x',out);
    if(TYPE_B(SYM_W(symbol,SYM_TYPE),TYPE_ATTRS)&TYPEF_VOLATILE)
        MANGLE_CHAR('w',out);
    MANGLE_CHAR('q',out);
}

/* MANGLE_WHOLE_NAME: the full mangled name of symbol: for a function the prefix and the
   argument types, skipping this (non-static members) and the hidden parameter of a
   destructor or of a constructor of a class with virtual bases; for data the plain
   name. */
static void near pascal MANGLE_WHOLE_NAME(register unsigned int symbol,
    struct NameBuffer far *out)
{
    unsigned int owner_symbol;
    unsigned char skip_this;
    unsigned char skip_hidden;
    register unsigned int owner;

    owner=(SYM_B(symbol,SYM_FLAGS)&SFLAG_MEMBER)?SYM_W(SYM_W(symbol,SYM_OWNER_CLASS),SYM_TYPE):0;
    owner_symbol=owner==0?0:TAG_W(CLASS_BODY(owner),TAG_SYMBOL);
    if(TYPE_W(SYM_W(symbol,SYM_TYPE),TYPE_KIND)==TK_FUNCTION) {
#ifdef TC101       /* 1.01 reads the function flags as a byte */
        skip_this=owner && !(SYM_B(symbol,SYM_FUNC_FLAGS)&SYMF_STATIC_MEMBER);
#else
        skip_this=owner && !(SYM_W(symbol,SYM_FUNC_FLAGS)&SYMF_STATIC_MEMBER);
#endif
        skip_hidden=0;
        MANGLE_FUNCTION_PREFIX(owner_symbol,symbol,out);
        if(owner) {
            if(SYM_W(symbol,SYM_FUNC_KIND)==FK_DESTRUCTOR)
                skip_hidden=1;
            else if(SYM_W(symbol,SYM_FUNC_KIND)==FK_CONSTRUCTOR)
#ifdef TC101       /* 1.01 reads the class flags as a byte */
                skip_hidden=(*(unsigned char far *)MK_FP(TAG_BODY_POOL_SEG,CLASS_BODY(owner)+TAG_CLASS_FLAGS)&TAGF_VIRTUAL_BASES)!=0;
#else
                skip_hidden=(TAG_W(CLASS_BODY(owner),TAG_CLASS_FLAGS)&TAGF_VIRTUAL_BASES)!=0;
#endif
        }
        MANGLE_ARGUMENTS(SYM_W(symbol,SYM_TYPE),skip_this,skip_hidden,out);
    } else
        MANGLE_PLAIN_NAME(owner_symbol,symbol,out);
}

/* SHORTEN_NAME: cuts out to limit characters when longer than limit - 2, putting a
   two-character checksum of the removed tail (letters from a 63-character alphabet)
   in the last two places, so long names stay distinct (probably for the 63-character
   limit of OMF names, or of the linker). */
static void near pascal SHORTEN_NAME(REGISTER_20 int limit,
    struct NameBuffer far *out)
{
    char far *alphabet=(char far *)STR_ZYXWVUTSRQPONMLKJIHGFEDC;
    REGISTER_20 int checksum;

    if((int)out->length>limit-2) {
        REGISTER_101 int index;
        checksum=0;
        for(index=limit-2;index<(int)out->length;++index)
            checksum=checksum+out->text[index];
        out->text[limit-2]=alphabet[(checksum/63)%63];
        out->text[limit-1]=alphabet[checksum%63];
        out->length=limit;
    }
}

/* MANGLE_SYMBOL_NAME: the mangled name of symbol as a zero-ended string in
   MANGLED_NAME_BUFFER (overwritten by the next call). */
char far * far pascal MANGLE_SYMBOL_NAME(unsigned int symbol)
{
    MANGLE_WHOLE_NAME(symbol,&MANGLED_NAME_BUFFER);
    SHORTEN_NAME(63,&MANGLED_NAME_BUFFER);
    MANGLED_NAME_BUFFER.text[MANGLED_NAME_BUFFER.length]=0;
    return (char far *)MANGLED_NAME_BUFFER.text;
}

/* MANGLE_MEMBER_NAME: @Class@name for member record member, in MANGLED_NAME_BUFFER. */
char far * far pascal MANGLE_MEMBER_NAME(register unsigned int member)
{
    union NameTextRef reference;
    char far *text;

    MANGLED_NAME_BUFFER.length=0;
    MANGLE_CLASS_PREFIX(TAG_W(CLASS_BODY(MEMBER_W(member,MEMB_CLASS)),TAG_SYMBOL),&MANGLED_NAME_BUFFER);
    reference.raw=NAME_REF(MEMBER_W(member,MEMB_NAME));
    text=MK_FP(*reference.parts.segment,reference.parts.offset);
    MANGLE_STRING(text,&MANGLED_NAME_BUFFER);
    SHORTEN_NAME(63,&MANGLED_NAME_BUFFER);
    MANGLED_NAME_BUFFER.text[MANGLED_NAME_BUFFER.length]=0;
    return (char far *)MANGLED_NAME_BUFFER.text;
}
