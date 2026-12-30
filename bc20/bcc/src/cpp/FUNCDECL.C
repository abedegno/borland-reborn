/* target: ovr119_C103UNIT */
/* Role: C++ declarations: checks function and member declarations: storage classes,
   overloading and extern "C", main, operator new/delete signatures, constructor/destructor
   rules, global anonymous unions. Entry points: BCC_TYPE_RELATION,
   DEFINE_STATIC_DATA_MEMBER, BCC_TYPE_LINK, BCC_TYPE_COMPARE, BCC_TYPE_MATCH,
   BCC_TYPE_VALIDATE, TYPE_BUILD, BCC_TYPE_NORMALIZE. Map of all sources:
   docs/SOURCE-MAP.md. */
/* Overview: C++ checks on declarations, called by the external-declaration parser
   (parser/EXTDECL.C), the function-definition code (parser/FUNCDEF.C) and CLASSDEF.C.
   The names of the functions say little; what they do:
   - BCC_TYPE_RELATION: a declaration with no declarator (a bare struct/union): an
     anonymous union's members become names in the current scope;
   - DEFINE_STATIC_DATA_MEMBER: the definition of a static data member X::m outside its class;
   - BCC_TYPE_MATCH / BCC_TYPE_COMPARE / BCC_TYPE_LINK: a function redeclared with a
     name already declared: same function (merge default arguments) or a new overload;
   - BCC_TYPE_VALIDATE: the rules for operator functions, operator new and delete, and
     constructors;
   - TYPE_BUILD: finds the member function X::f that an out-of-class definition defines;
   - BCC_TYPE_NORMALIZE: fixes up the type of a constructor or destructor being defined.
   Several functions keep values in register pseudo-variables (_ES, _BX, _SI, _DI). */
/* opts: -mm -y -O -Z -p -Y */
#include <dos.h>
#include "DATA.H"
#include "SYMCLASS.H"
#include "TOKEN.H"
#include "MSG.H"
#include "POOL.H"
#include "VERSION.H"

/* the three messages for a wrong number of operands of an operator function */
#ifdef TC101
#define MSG_OPERANDS_MEMBER_UNARY 143
#else
#define MSG_OPERANDS_MEMBER_UNARY 144
#endif
#define MSG_OPERANDS_ONE (MSG_OPERANDS_MEMBER_UNARY+1)
#define MSG_OPERANDS_TWO (MSG_OPERANDS_MEMBER_UNARY+2)

#ifdef TC101
/* 1.01 keeps the function flags in a byte. */
#define FUNC_FLAGS_OF(s) SYM_B(s,SYM_FUNC_FLAGS)
#else
#define FUNC_FLAGS_OF(s) SYM_W(s,SYM_FUNC_FLAGS)
#endif


extern void far pascal REPORT_CURRENT_TOKEN(unsigned int);
extern void far pascal REPORT_NAME_DIAGNOSTIC(unsigned int,unsigned int);
extern unsigned int far pascal CREATE_TEMP_SYMBOL(unsigned int,unsigned char);
extern void far pascal DECLARE_MEMBER_ALIAS(unsigned int,unsigned int);
/* BCC_TYPE_RELATION: type is the type of a declaration that declares no name, op its
   storage class token. An unnamed union becomes an anonymous union: a temporary object
   is created and each data member is declared as an alias of its member
   (DECLARE_MEMBER_ALIAS); other members are not allowed (MSG_CANNOT_DECLARED); at file
   scope it must be static (MSG_GLOBAL_ANONYMOUS_UNION). A named struct may take only
   extern, static or no storage class; an unnamed struct or anything else is
   MSG_DECLARATION_DOES_NOT. */
void far pascal BCC_TYPE_RELATION(REGISTER_20 unsigned int type,unsigned int op)
{
    unsigned int converted;
    REGISTER_101 unsigned int member;
    if(!type)
        return;
    if(AT_W(TYPE_POOL,type+TYPE_KIND)==0x14) {
        if(AT_W(SYMBOL_POOL_SEG,AT_W(TAG_BODY_POOL_SEG,CLASS_BODY(type)+TAG_SYMBOL)+SYM_NAME)==0) {
            if(op!=0x35) REPORT_CURRENT_TOKEN(MSG_GLOBAL_ANONYMOUS_UNION);
            member=AT_W(TAG_BODY_POOL_SEG,CLASS_BODY(type)+TAG_MEMBERS);
            converted=CREATE_TEMP_SYMBOL(type,0);
            while(member) {
                if((AT_B(MEMBER_SEGMENT,member+MEMB_FLAGS)&MEMBF_KIND)==MEMBER_IS_FIELD) DECLARE_MEMBER_ALIAS(member,converted);
                else REPORT_NAME_DIAGNOSTIC(MSG_CANNOT_DECLARED,AT_W(MEMBER_SEGMENT,member+MEMB_NAME));
                member=AT_W(MEMBER_SEGMENT,member);
            }
        }
    } else if(AT_W(TYPE_POOL,type+TYPE_KIND)==0x13) {
        if(AT_W(SYMBOL_POOL_SEG,AT_W(TAG_BODY_POOL_SEG,CLASS_BODY(type)+TAG_SYMBOL)+SYM_NAME)==0) {
            REPORT_CURRENT_TOKEN(MSG_DECLARATION_DOES_NOT);
        } else if(op!=0x36 && op!=0x35 && op!=TOK_NONE) REPORT_NAME_DIAGNOSTIC(MSG_STORAGE_CLASS_NOT_258,TOKEN_NAMES[op]);
    } else
        REPORT_CURRENT_TOKEN(MSG_DECLARATION_DOES_NOT);
}


extern unsigned int far pascal FIND_MEMBER_BY_NAME(unsigned int,unsigned int);
extern char far * far pascal NAME_TEXT_COPY(unsigned int);
extern long far pascal FORMAT_TYPE(unsigned int);
extern char far * far pascal FORMAT_MEMBER_NAME(unsigned int,unsigned int,unsigned int,unsigned int);
extern void far pascal REPORT_DIAGNOSTIC();
extern unsigned char far pascal TYPES_COMPATIBLE(unsigned int,unsigned int,unsigned int);
extern unsigned int far pascal PREPARE_SYMBOL(unsigned int);
extern void far pascal CLEAR_PREPARED_FLAGS(unsigned int,unsigned int);
extern unsigned int far pascal DEFINE_FAR_SEGMENT(void);
extern unsigned int far pascal DEFINE_HUGE_DATA_SEGMENTS(unsigned int);
extern void far pascal EMIT_HUGE_DATA(unsigned int);
extern unsigned int far pascal SELECT_SYMBOL_STREAM(unsigned int);
extern long far pascal TYPE_SIZE(unsigned int);
extern void far pascal EMIT_ZERO_BYTES(unsigned int);
extern void far pascal SET_STREAM(unsigned int);
extern void (far pascal *SET_SYMBOL_SEGMENT_HOOK)(unsigned int,unsigned int);
/* DEFINE_STATIC_DATA_MEMBER: defines the static data member name of class context,
   declared type base (token is the storage class; any is an error). The class must have
   a static member of that name and type, else MSG_NOT_MEMBER or
   MSG_MULTIPLE_DECLARATION (and 0 is returned). The member symbol becomes a defined
   static (storage class SC_GLOBAL) and gets storage: with initialized (an initializer
   follows) in the data segment or a far segment; a far array in huge data segments
   (EMIT_HUGE_DATA); otherwise zero bytes in the data segment. Returns the member
   symbol. */
unsigned int far pascal DEFINE_STATIC_DATA_MEMBER(unsigned int base,unsigned int context,unsigned int name,unsigned int token,unsigned char initialized)
{
    register unsigned int method;
    unsigned int prepared;
    unsigned char special;
    unsigned int saved;
    unsigned int member;
    if (token != TOK_NONE) REPORT_NAME_DIAGNOSTIC(MSG_STORAGE_CLASS_NOT_258,TOKEN_NAMES[token]);
    member = FIND_MEMBER_BY_NAME(name,context);
    if (!member)
        REPORT_DIAGNOSTIC(MSG_NOT_MEMBER,NAME_TEXT_COPY(name),FORMAT_TYPE(context));
    else if ((AT_B(MEMBER_SEGMENT,member+MEMB_FLAGS) & MEMBF_KIND) != MEMBER_IS_STATIC ||
             !TYPES_COMPATIBLE(base,AT_W(SYMBOL_POOL_SEG,AT_W(MEMBER_SEGMENT,member+MEMB_VALUE)+SYM_TYPE),1)) {
        REPORT_DIAGNOSTIC(MSG_MULTIPLE_DECLARATION,FORMAT_MEMBER_NAME(name,0,base,context),0L);
        member = 0;
    }
    if (member) {
    method = AT_W(MEMBER_SEGMENT,member+MEMB_VALUE);
    special = AT_W(TYPE_POOL,AT_W(SYMBOL_POOL_SEG,method+SYM_TYPE)+TYPE_KIND) == 0x11 &&
              (AT_B(TYPE_POOL,AT_W(SYMBOL_POOL_SEG,method+SYM_TYPE)+TYPE_ATTRS) & TYPEF_FAR_ARRAY);
    AT_B(SYMBOL_POOL_SEG,method+SYM_STORAGE_CLASS) = (AT_B(SYMBOL_POOL_SEG,method+SYM_STORAGE_CLASS) & 7) | 8;
    AT_B(SYMBOL_POOL_SEG,method+SYM_FLAGS) |= SFLAG_INITIALIZED;
    prepared = PREPARE_SYMBOL(method);
    CLEAR_PREPARED_FLAGS(prepared,0x80);
    if (initialized) {
#ifdef TC101
        SET_SYMBOL_SEGMENT_HOOK(prepared,special ? 0xFFFF : DATA_SEGMENT_ID);     /* no segment for a far array */
#else
        SET_SYMBOL_SEGMENT_HOOK(prepared,(special || (AT_B(SYMBOL_POOL_SEG,method+SYM_FLAGS) & SFLAG_FAR)) ? DEFINE_FAR_SEGMENT() : DATA_SEGMENT_ID);
#endif
    } else if (special) {
        SET_SYMBOL_SEGMENT_HOOK(prepared,DEFINE_HUGE_DATA_SEGMENTS(AT_W(SYMBOL_POOL_SEG,method+SYM_TYPE)));
        EMIT_HUGE_DATA(method);
    } else {
#ifdef TC101
        SET_SYMBOL_SEGMENT_HOOK(prepared,BSS_SEGMENT_ID);
#else
        SET_SYMBOL_SEGMENT_HOOK(prepared,DATA_SEGMENT_ID);
#endif
        saved = SELECT_SYMBOL_STREAM(method);
        EMIT_ZERO_BYTES(TYPE_SIZE(base));
        SET_STREAM(saved);
    }
    return method;
    }
    return 0;
}


/* BCC_TYPE_LINK: merges the default arguments of a redeclaration: left is the new
   function type, right the old one. A parameter defaulted in both is an error
   (MSG_DEFAULT_ARGUMENT_CHANGED), a parameter without default after one with a default
   is MSG_DEFAULT_VALUE_MISSING; the default found is stored in the new type. Flag 0x80
   of TYPE_FUNC_FLAGS is carried over from the old type. */
void far pascal BCC_TYPE_LINK(unsigned int left,unsigned int right)
{
#ifdef TC101                    /* 1.01 does not look for a missing default value */
    register unsigned int old_formal,new_formal;
    old_formal=TYPE_W(right,TYPE_PARAMS);
    new_formal=TYPE_W(left,TYPE_PARAMS);
    while(old_formal) {
        if(FORMAL_W(old_formal,FORMAL_DEFAULT_ARG)!=0) {
            if(FORMAL_W(new_formal,FORMAL_DEFAULT_ARG)!=0)
                REPORT_CURRENT_TOKEN(MSG_DEFAULT_ARGUMENT_CHANGED);
            else
                FORMAL_W(new_formal,FORMAL_DEFAULT_ARG)=FORMAL_W(old_formal,FORMAL_DEFAULT_ARG);
        }
        old_formal=FORMAL_W(old_formal,FORMAL_NEXT);new_formal=FORMAL_W(new_formal,FORMAL_NEXT);
    }
#else
    register unsigned int formal,old_formal;
    unsigned int seen;
    seen=0;
    old_formal=TYPE_W(right,TYPE_PARAMS);
    formal=TYPE_W(left,TYPE_PARAMS);
    while(old_formal) {
        if(FORMAL_W(old_formal,FORMAL_DEFAULT_ARG)!=0 && FORMAL_W(formal,FORMAL_DEFAULT_ARG)!=0)
            REPORT_CURRENT_TOKEN(MSG_DEFAULT_ARGUMENT_CHANGED);   /* default argument given twice */
        else if(seen!=0 && FORMAL_W(old_formal,FORMAL_DEFAULT_ARG)==0 && FORMAL_W(formal,FORMAL_DEFAULT_ARG)==0)
            REPORT_CURRENT_TOKEN(MSG_DEFAULT_VALUE_MISSING);
        else if(FORMAL_W(old_formal,FORMAL_DEFAULT_ARG)!=0 || FORMAL_W(formal,FORMAL_DEFAULT_ARG)!=0) {
            if(FORMAL_W(formal,FORMAL_DEFAULT_ARG)!=0) ++seen;
            FORMAL_W(formal,FORMAL_DEFAULT_ARG)=FORMAL_W(old_formal,FORMAL_DEFAULT_ARG)==0 ? FORMAL_W(formal,FORMAL_DEFAULT_ARG) : FORMAL_W(old_formal,FORMAL_DEFAULT_ARG);
        }
        old_formal=FORMAL_W(old_formal,FORMAL_NEXT);formal=FORMAL_W(formal,FORMAL_NEXT);
    }
    _AL=0x80 & TYPE_B(right,TYPE_FUNC_FLAGS);
    TYPE_B(left,TYPE_FUNC_FLAGS)|=_AL;
#endif
}


extern unsigned char far pascal BCC_TYPE_PRED(unsigned int, unsigned int);
/* BCC_TYPE_COMPARE: 1 if two function types differ in their parameters, so the
   functions can be overloaded. When only one is a member function its this parameter
   is skipped. Parameters match when compatible (BCC_TYPE_PRED) or when one is an
   arithmetic type and the other a reference to it. The ellipsis flag must agree too. */
unsigned char far pascal BCC_TYPE_COMPARE(unsigned int left, unsigned int right)
{
    REGISTER_101 unsigned int left_type, right_type;
    REGISTER_20 unsigned int left_formal;
    REGISTER_20 unsigned int right_formal;
    left_formal = AT_W(TYPE_POOL,left+TYPE_PARAMS);
    right_formal = AT_W(TYPE_POOL,right+TYPE_PARAMS);
    if (AT_W(TYPE_POOL,left+TYPE_MEMBER_CLASS) != AT_W(TYPE_POOL,right+TYPE_MEMBER_CLASS)) {
        if (!AT_W(TYPE_POOL,left+TYPE_MEMBER_CLASS)) right_formal = AT_W(FORMAL_POOL_SEG,right_formal);
        if (!AT_W(TYPE_POOL,right+TYPE_MEMBER_CLASS)) left_formal = AT_W(FORMAL_POOL_SEG,left_formal);
    }
    while (left_formal && right_formal) {
        left_type = AT_W(FORMAL_POOL_SEG,left_formal+FORMAL_TYPE);
        right_type = AT_W(FORMAL_POOL_SEG,right_formal+FORMAL_TYPE);
        if(!BCC_TYPE_PRED(left_type,right_type)) {
            if ((EXPR_FLAGS[AT_W(TYPE_POOL,left_type+TYPE_KIND)] & NUMBER_KIND) &&
                (EXPR_FLAGS[AT_W(TYPE_POOL,right_type+TYPE_KIND)] & POINTER_KIND) &&
                (AT_B(TYPE_POOL,right_type+TYPE_ATTRS) & TYPEF_REFERENCE)) {
                if (!BCC_TYPE_PRED(left_type,AT_W(TYPE_POOL,right_type+TYPE_TARGET)))
                    return 1;
            } else if((EXPR_FLAGS[AT_W(TYPE_POOL,right_type+TYPE_KIND)] & NUMBER_KIND) &&
                       (EXPR_FLAGS[AT_W(TYPE_POOL,left_type+TYPE_KIND)] & POINTER_KIND) &&
                       (AT_B(TYPE_POOL,left_type+TYPE_ATTRS) & TYPEF_REFERENCE)) {
                if (!BCC_TYPE_PRED(right_type,AT_W(TYPE_POOL,left_type+TYPE_TARGET)))
                    return 1;
            } else
                return 1;
        }
        left_formal = AT_W(FORMAL_POOL_SEG,left_formal);
        right_formal = AT_W(FORMAL_POOL_SEG,right_formal);
    }
    return left_formal != right_formal || (AT_B(TYPE_POOL,left+TYPE_FUNC_FLAGS) & FUNCF_ELLIPSIS) != (AT_B(TYPE_POOL,right+TYPE_FUNC_FLAGS) & FUNCF_ELLIPSIS);
}


extern long far pascal SPELL_SYMBOL_WITH_TYPE(unsigned int,unsigned int);
extern long far pascal FORMAT_SYMBOL(unsigned int);
extern long far pascal LINKAGE_NAME(unsigned int);
/* BCC_TYPE_MATCH: a function named like the existing overload chain node is declared
   with type value and linkage mode. Walks the chain: a compatible type means a
   redeclaration (*selected gets it, default arguments are merged, the linkage must
   agree: MSG_WAS_PREVIOUSLY); a type that cannot be told apart from an existing one is
   MSG_CANNOT_DISTINGUISHED; two overloads with "C" linkage (mode 2) are
   MSG_ONLY_ONE_SET. Conversion functions are never reported as indistinguishable, and
   redeclaring one is MSG_MULTIPLE_DECLARATION. main cannot be overloaded. *result is 1
   when a new overload must be added, 0 when an existing function was matched (or on
   error). */
void far pascal BCC_TYPE_MATCH(unsigned int node,REGISTER_20 unsigned int value,unsigned int mode,unsigned int far *selected,unsigned char far *result)
{
    register unsigned int cursor;
    REGISTER_101 unsigned int type;
    unsigned char found, special, active;
    active = value != 0;
    found = 0;
    cursor = node;
    special = AT_W(SYMBOL_POOL_SEG,cursor+SYM_FUNC_KIND) == FK_CONVERSION;
#ifdef TC101
    if (AT_W(SYMBOL_POOL_SEG,node+SYM_NAME) == MAIN_SYMBOL) {     /* also for a member called main */
#else
    if (AT_W(SYMBOL_POOL_SEG,node+SYM_NAME) == MAIN_SYMBOL && !(AT_B(SYMBOL_POOL_SEG,node+SYM_FLAGS) & SFLAG_MEMBER)) {
#endif
        *result = 0;
        REPORT_CURRENT_TOKEN(MSG_CANNOT_OVERLOAD_MAIN);
        return;
    }
    while (active && cursor) {
        type = AT_W(SYMBOL_POOL_SEG,cursor+SYM_TYPE);
        if (TYPES_COMPATIBLE(type,value,0)) {
            found = 1;
            *selected = cursor;
            active = 1;
        } else {
            if (mode == 2 && AT_W(SYMBOL_POOL_SEG,cursor+SYM_LINKAGE) == 2)
                REPORT_CURRENT_TOKEN(MSG_ONLY_ONE_SET);
            if (!special)
                active = BCC_TYPE_COMPARE(type,value);
            if (!active)
                REPORT_DIAGNOSTIC(MSG_CANNOT_DISTINGUISHED,SPELL_SYMBOL_WITH_TYPE(cursor,value),FORMAT_SYMBOL(cursor));
        }
        cursor = AT_W(SYMBOL_POOL_SEG,cursor+SYM_NEXT_OVERLOAD);
    }
    if (active && found) {
        type = AT_W(SYMBOL_POOL_SEG,*selected+SYM_TYPE);
        if (mode && AT_W(SYMBOL_POOL_SEG,*selected+SYM_LINKAGE) != mode)
            REPORT_DIAGNOSTIC(MSG_WAS_PREVIOUSLY,FORMAT_SYMBOL(*selected),LINKAGE_NAME(AT_W(SYMBOL_POOL_SEG,*selected+SYM_LINKAGE)));
        if (special)
            REPORT_DIAGNOSTIC(MSG_MULTIPLE_DECLARATION,FORMAT_SYMBOL(*selected),0L);
        if (!(AT_B(SYMBOL_POOL_SEG,*selected+SYM_FLAGS) & SFLAG_DEFINED) && CURRENT_SCOPE == GLOBAL_SCOPE)
            AT_W(SYMBOL_POOL_SEG,*selected+SYM_TYPE) = value;
        if (value != type)
            BCC_TYPE_LINK(value,type);
        active = 0;
    }
    *result = active;
}


extern unsigned int far pascal TOKEN_FROM_NAME(unsigned int);
extern unsigned int far pascal MAKE_POINTER_TYPE(unsigned int,unsigned int,unsigned char);
/* BCC_TYPE_VALIDATE: checks function record of type type when it is declared. Marks
   it (SYM_FUNC_FLAGS 1) unless it is a conversion function. By the token its name
   stands for (TOKEN_FROM_NAME):
   - operator new: must return void * and take a size_t first;
   - operator delete: must return void and take void * and optionally size_t;
   - operator() and operator[], operator=, operator-> (must return a class or pointer),
     destructors and conversion functions must be members; a constructor that takes its
     own class by value is not allowed (MSG_CONSTRUCTOR_NOT) and the parameter is made a
     reference;
   - other operators must have one (mode 1: unary) or two (mode 2: binary) operands
     counting this; + - * & and TOK_NOT may have either.
   Wrong operand counts have three messages, 144 to 146. has_result means "is a member
   function" (TYPE_MEMBER_CLASS set); a non-member operator needs a class (or reference
   to class) operand (MSG_MUST_MEMBER_FUNCTION). count includes this and, for a
   destructor, not its hidden flags parameter. */
void far pascal BCC_TYPE_VALIDATE(unsigned int record,register unsigned int type)
{
    register unsigned int formal;
    int count,mode;
    unsigned int argument;
    unsigned char has_result,requires_result;
    mode=0;requires_result=0;
    if(SYM_W(record,SYM_FUNC_KIND)!=FK_CONVERSION) FUNC_FLAGS_OF(record)|=1;
    count=0;
    formal=TYPE_W(type,TYPE_PARAMS);
    while(formal) {++count;formal=FORMAL_W(formal,FORMAL_NEXT);}
    if(SYM_W(record,SYM_FUNC_KIND)==FK_DESTRUCTOR) --count;
    has_result=TYPE_W(type,TYPE_MEMBER_CLASS)!=0;
    switch(TOKEN_FROM_NAME((SYM_W(record,SYM_NAME)))) {
    case TOK_NEW:
        if((EXPR_FLAGS[TYPE_W(TYPE_W(type,TYPE_TARGET),TYPE_KIND)]&POINTER_KIND)==0 ||
           TYPE_W(TYPE_W(TYPE_W(type,TYPE_TARGET),TYPE_TARGET),TYPE_KIND)!=TK_VOID)
            REPORT_CURRENT_TOKEN(MSG_OPERATOR_NEW_MUST);
        if(count==0) {REPORT_DIAGNOSTIC(MSG_MUST_DECLARED_ONE,(char far *)STR_OPERATOR_NEW,0L);return;}
        formal=TYPE_W(type,TYPE_PARAMS);
        if(!TYPES_COMPATIBLE(FORMAL_W(formal,FORMAL_TYPE),SIZE_T_TYPE,1)) REPORT_CURRENT_TOKEN(MSG_OPERATOR_NEW_MUST_HAVE);
        return;
    case TOK_DELETE:
        if(TYPE_W(type,TYPE_TARGET)!=VOID_TYPE) REPORT_CURRENT_TOKEN(MSG_OPERATOR_DELETE_MUST);
        if(count==0 || count>2) {REPORT_DIAGNOSTIC(MSG_MUST_DECLARED_ONE,(char far *)STR_OPERATOR_DELETE,0L);return;}
        formal=TYPE_W(type,TYPE_PARAMS);
        if((EXPR_FLAGS[TYPE_W(FORMAL_W(formal,FORMAL_TYPE),TYPE_KIND)]&POINTER_KIND)==0 ||
           TYPE_W(TYPE_W(FORMAL_W(formal,FORMAL_TYPE),TYPE_TARGET),TYPE_KIND)!=TK_VOID ||
           (count==2 && !TYPES_COMPATIBLE(FORMAL_W(FORMAL_W(formal,FORMAL_NEXT),FORMAL_TYPE),SIZE_T_TYPE,1)))
            REPORT_CURRENT_TOKEN(MSG_DECLARE_OPERATOR);
        return;
    case TOK_LPAREN:case TOK_LBRACKET:
        requires_result=1;break;
    case NAME_CONSTRUCTOR:
        requires_result=1;
        formal=FORMAL_W(TYPE_W(type,TYPE_PARAMS),FORMAL_NEXT);
        if(CLASS_FLAGS_OF(TYPE_W(type,TYPE_MEMBER_CLASS))&TAGF_VIRTUAL_BASES) {formal=FORMAL_W(formal,FORMAL_NEXT);}
        if(formal && (FORMAL_W(formal,FORMAL_NEXT)==0 || FORMAL_W(FORMAL_W(formal,FORMAL_NEXT),FORMAL_DEFAULT_ARG)!=0) &&
           TYPES_COMPATIBLE(FORMAL_W(formal,FORMAL_TYPE),(TYPE_W(type,TYPE_MEMBER_CLASS)),1)) {
            REPORT_DIAGNOSTIC(MSG_CONSTRUCTOR_NOT,FORMAT_SYMBOL(record),0L);
            FORMAL_W(formal,FORMAL_TYPE)=MAKE_POINTER_TYPE(FORMAL_W(formal,FORMAL_TYPE),0,1);
        }
        break;
    case TOK_ARROW:
        if(!((unsigned int)EXPR_FLAGS[TYPE_W(TYPE_W(type,TYPE_TARGET),TYPE_KIND)]&TAG_KIND)) {
            if(!((unsigned int)EXPR_FLAGS[TYPE_W(TYPE_W(type,TYPE_TARGET),TYPE_KIND)]&POINTER_KIND)) REPORT_CURRENT_TOKEN(MSG_OPERATOR_MUST_RETURN);
        }
        requires_result=1;mode=1;break;
    case NAME_DESTRUCTOR:case TOK_TYPEDEF:
        requires_result=1;mode=1;break;
    case TOK_ASSIGN:
        requires_result=1;mode=2;break;
    case TOK_TILDE:case TOK_INC:case TOK_DEC:
        mode=1;break;
    case TOK_COMMA:case TOK_ADD_ASSIGN:case TOK_SUB_ASSIGN:case TOK_MUL_ASSIGN:case TOK_DIV_ASSIGN:case TOK_MOD_ASSIGN:case TOK_AND_ASSIGN:case TOK_OR_ASSIGN:case TOK_XOR_ASSIGN:case TOK_SHL_ASSIGN:case TOK_SHR_ASSIGN:case TOK_DIVIDE:case TOK_MODULO:case TOK_OR:case TOK_XOR:case TOK_SHL:case TOK_SHR:case TOK_OROR:case TOK_ANDAND:case TOK_EQ:case TOK_NE:case TOK_LT:case TOK_GT:case TOK_LE:case TOK_GE:case TOK_ARROW_STAR:
        mode=2;break;
    case TOK_PLUS:case TOK_MINUS:case TOK_STAR:case TOK_AMPERSAND:case TOK_NOT:
        if((has_result!=0 && count==0) || count==1 || (!has_result && count==2)) mode=count;
        else mode=2;
        break;
    }
    if(requires_result!=0 && !has_result) REPORT_DIAGNOSTIC(MSG_MUST_MEMBER_FUNCTION_192,FORMAT_SYMBOL(record),0L);
    if(mode!=0 && (mode!=count || mode>2)) {
        if(mode==1 && has_result!=0) {
            _AX=MSG_OPERANDS_MEMBER_UNARY;
            REPORT_DIAGNOSTIC(_AX,FORMAT_SYMBOL(record),0L);
        } else {
            if(mode==1 || (has_result!=0 && mode==2)) {
                _AX=MSG_OPERANDS_ONE;
                REPORT_DIAGNOSTIC(_AX,FORMAT_SYMBOL(record),0L);
            } else {
                _AX=MSG_OPERANDS_TWO;
                REPORT_DIAGNOSTIC(_AX,FORMAT_SYMBOL(record),0L);
            }
        }
    }
    if(count>0) {
        formal=TYPE_W(type,TYPE_PARAMS);argument=FORMAL_W(formal,FORMAL_TYPE);
        if(EXPR_FLAGS[TYPE_W(argument,TYPE_KIND)]&POINTER_KIND) {argument=TYPE_W(argument,TYPE_TARGET);}
        if(!((unsigned int)EXPR_FLAGS[TYPE_W(argument,TYPE_KIND)]&TAG_KIND) && count>1) {
            formal=FORMAL_W(formal,FORMAL_NEXT);argument=FORMAL_W(formal,FORMAL_TYPE);
            if(EXPR_FLAGS[TYPE_W(argument,TYPE_KIND)]&POINTER_KIND) {argument=TYPE_W(argument,TYPE_TARGET);}
        }
        if(!((unsigned int)EXPR_FLAGS[TYPE_W(argument,TYPE_KIND)]&TAG_KIND)) REPORT_DIAGNOSTIC(MSG_MUST_MEMBER_FUNCTION,FORMAT_SYMBOL(record),0L);
    }
}


extern unsigned int far pascal LOOKUP_NAME(unsigned int);
extern void far pascal REPORT_DIAGNOSTIC(unsigned int,char far *,long);
extern void far pascal ADD_THIS_PARAMETER(unsigned int,unsigned int);
extern void far pascal DECLARE_FUNCTION(unsigned int,unsigned int,unsigned int,unsigned int,unsigned int far *,unsigned char far *);
/* TYPE_BUILD: finds the member function of class scope that the out-of-class definition
   X::name with function type type defines; kind is the special kind (FK_CONSTRUCTOR
   when name is the class name, which is then replaced by the constructor name
   CTOR_NAME). Looks for an overload with a compatible type, then again after adding the
   this parameter, then (for a DDVT class, function flag 0x40 changed to 1) for a
   dynamically dispatched one. The member's type is replaced by the new one (merging
   defaults). When none matches, MSG_NOT_MEMBER is reported and a new member function
   symbol is declared anyway (DECLARE_FUNCTION), so parsing can go on. Uses symbol
   record 0's type word as the search sentinel. */
unsigned int far pascal TYPE_BUILD(REGISTER_20 unsigned int scope,register unsigned int type,unsigned int name,unsigned int kind)
{
    unsigned int previous, result;
    REGISTER_101 unsigned int member;
    unsigned char flag;
            result = LOOKUP_NAME(name);
    if (result && (AT_B(SYMBOL_POOL_SEG,result+SYM_STORAGE_CLASS) >> 3) == SC_TAG && AT_W(SYMBOL_POOL_SEG,result+SYM_TYPE) == scope) {
        kind = 3;
        name = CTOR_NAME;
    }
    member = FIND_MEMBER_BY_NAME(name,scope);
    result = 0;
    if (!member) {
        REPORT_DIAGNOSTIC(MSG_NOT_MEMBER,FORMAT_MEMBER_NAME(name,kind,type,scope),FORMAT_TYPE(scope));
        goto finish;
    }
    if ((AT_B(MEMBER_SEGMENT,member+MEMB_FLAGS) & MEMBF_KIND) == MEMBER_IS_FUNCTION) {
        result = AT_W(MEMBER_SEGMENT,member+MEMB_VALUE);
        AT_W(SYMBOL_POOL_SEG,SYM_TYPE) = type;
        while (!TYPES_COMPATIBLE(type,AT_W(SYMBOL_POOL_SEG,result+SYM_TYPE),1))
            result = AT_W(SYMBOL_POOL_SEG,result+SYM_NEXT_OVERLOAD);
        if (!result) {
            ADD_THIS_PARAMETER(scope,type);
            result = AT_W(MEMBER_SEGMENT,member+MEMB_VALUE);
            AT_W(SYMBOL_POOL_SEG,SYM_TYPE) = type;
            while (!TYPES_COMPATIBLE(type,AT_W(SYMBOL_POOL_SEG,result+SYM_TYPE),1))
                result = AT_W(SYMBOL_POOL_SEG,result+SYM_NEXT_OVERLOAD);
        }
#ifndef TC101
        if (!result && (AT_W(TAG_BODY_POOL_SEG,CLASS_BODY(scope)+TAG_CLASS_FLAGS) & TAGF_DDVT_CLASS) &&
                       (AT_B(TYPE_POOL,type+TYPE_FUNC_FLAGS) & FUNCF_NEAR)) {
            AT_B(TYPE_POOL,type+TYPE_FUNC_FLAGS) &= 0xBF;
            AT_B(TYPE_POOL,type+TYPE_FUNC_FLAGS) |= FUNCF_FAR;
            result = AT_W(MEMBER_SEGMENT,member+MEMB_VALUE);
            AT_W(SYMBOL_POOL_SEG,SYM_TYPE) = type;
            while (!TYPES_COMPATIBLE(type,AT_W(SYMBOL_POOL_SEG,result+SYM_TYPE),1))
                result = AT_W(SYMBOL_POOL_SEG,result+SYM_NEXT_OVERLOAD);
            if (result && (AT_W(SYMBOL_POOL_SEG,result+SYM_FUNC_FLAGS) & SYMF_DDVT)==0) { result = 0; }
        }
#endif
    } else result = 0;
    if (!result)  {
    REPORT_DIAGNOSTIC(MSG_NOT_MEMBER,FORMAT_MEMBER_NAME(name,kind,type,scope),FORMAT_TYPE(scope));
    goto finish;
    }
    if (AT_W(SYMBOL_POOL_SEG,result+SYM_TYPE) != type) {
        previous = AT_W(SYMBOL_POOL_SEG,result+SYM_TYPE);
        AT_W(SYMBOL_POOL_SEG,result+SYM_TYPE) = type;
        BCC_TYPE_LINK(type,previous);
    }
finish:
    if (!result) {
        DECLARE_FUNCTION(type,name,kind,0x36,&result,&flag);
        AT_W(SYMBOL_POOL_SEG,result) = AT_W(TAG_BODY_POOL_SEG,CLASS_BODY(scope)+TAG_SYMBOL);
        AT_B(SYMBOL_POOL_SEG,result+SYM_FLAGS) |= SFLAG_MEMBER;
        FUNC_FLAGS_OF(result) |= 1;
    }
    return result;
}


extern void far pascal ADD_HIDDEN_PARAMETER(unsigned int, unsigned int);

/* BCC_TYPE_NORMALIZE: prepares the type node of member function owner of class current
   before its definition: sets CURRENT_CLASS_TYPE, recognizes a constructor (a name
   equal to the class name; *kind becomes FK_CONSTRUCTOR), gives constructors a result
   type of pointer to the class (they return this) and the hidden virtual-base flag when
   the class has virtual bases, and destructors a void result and the hidden flags
   parameter. flag 0 (probably: a return type was written) is an error for both. */
void far pascal BCC_TYPE_NORMALIZE(unsigned int current, REGISTER_101 unsigned int node, unsigned int owner, unsigned int far *kind, unsigned char flag)
{
    register unsigned int outer;
    CURRENT_CLASS_TYPE = current;
    if (*kind == 0) {
      outer = LOOKUP_NAME(owner);
      if (outer != 0 &&
        (*(unsigned char far *)MK_FP(SYMBOL_POOL_SEG, outer + SYM_STORAGE_CLASS) >> 3) == SC_TAG &&
        *(unsigned int far *)MK_FP(SYMBOL_POOL_SEG, outer + SYM_TYPE) == CURRENT_CLASS_TYPE)
        *kind = 3;
    }
    if (*kind == 3) {
        if (CLASS_FLAGS_OF(current) & TAGF_VIRTUAL_BASES)
            ADD_HIDDEN_PARAMETER(node,TOK_VIRTUAL);
        if (!flag)
            REPORT_NAME_DIAGNOSTIC(MSG_CONSTRUCTOR_CANNOT, owner);
        *(unsigned int far *)MK_FP(TYPE_POOL, node + TYPE_TARGET) = MAKE_POINTER_TYPE(CURRENT_CLASS_TYPE,0, 0);
    } else if (*kind == 4) {
        if (!flag)
            REPORT_NAME_DIAGNOSTIC(MSG_DESTRUCTOR_CANNOT_HAVE, owner);
        *(unsigned int far *)MK_FP(TYPE_POOL, node + TYPE_TARGET) = VOID_TYPE;
        ADD_HIDDEN_PARAMETER(node,TOK_DELETE);
    }
}
