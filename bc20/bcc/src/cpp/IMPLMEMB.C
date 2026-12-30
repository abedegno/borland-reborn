/* target: ovr068_C12CHECK */
/* opts: -mm -G- -O -Z -p -Y -B -TjNOSMART -Tm2 */
/* Role: C++ classes: declares the implicit special members (default and copy constructor,
   assignment, destructor) at class end; checks const/reference members and pure functions.
   Entry points: DECLARE_IMPLICIT_MEMBERS. Map of all sources: docs/SOURCE-MAP.md. */
/* Overview: runs once when the closing brace of a class body has been read
   (DECLARE_IMPLICIT_MEMBERS, called from parser/DECLSPEC.C). STRUCT_BODY_TYPE is the
   class. It
   - works out the class's summary bits from its bases and members: TYPEF_CTOR (needs a
     constructor), TYPEF_DTOR, TYPEF_ASSIGN, and the class flags (TAG_CLASS_FLAGS: the
     TAGF_ bits, of which far, huge and near are passed on from bases and members;
     besides these 1 and 0x40, probably not a plain C struct, and 0x400, a virtual
     destructor or operator=);
   - sets the class size (TAG_SIZE with the virtual bases, TAG_OWN_SIZE without; an
     empty class without a vtable gets size 2);
   - declares the special members the programmer did not write: operator=, the default
     constructor, the copy constructor and the destructor (DECLARE_SPECIAL_MEMBER). They
     are inline kind 2: their bodies are made later by COMPILE_SPECIAL_MEMBER in
     CPPFINAL.C when they are needed;
   - creates the virtual table symbol of a class that needs one (CREATE_VTABLE_SYMBOL);
   - checks that pure virtual functions of abstract bases are overridden;
   - finally compiles (checks) the recorded inline member function bodies, now that
     the class is complete (COMPILE_RECORDED_BODIES).
   CLASS_VTABLE_SIZE and TYPE_SIZE_LOW are the vtable size and the data size collected
   while the class body was parsed (CLASSDEF.C, CLSMEMB.C). */
#include <dos.h>
#include "IMPLMEMB.H"
#include "SYMCLASS.H"
#include "MSG.H"
#include "TOKEN.H"
#include "POOL.H"
#include "OMF.H"
#include "VERSION.H"

/* 1.01 keeps the class flags and the function flags in a byte. */
#ifdef TC101
#define CLASS_FLAGS_OF(t) FAR_B(TAG_BODY_POOL_SEG,CLASS_BODY(t),TAG_CLASS_FLAGS)
#define FUNC_FLAGS_OF(s) SYM_B(s,SYM_FUNC_FLAGS)
#define SET_BITS(variable,bits) variable=variable|(bits)
#define REGISTER_101 register           /* a variable that only 1.01 keeps in a register */
#else
#define CLASS_FLAGS_OF(t) TAG_W(CLASS_BODY(t),TAG_CLASS_FLAGS)
#define FUNC_FLAGS_OF(s) SYM_W(s,SYM_FUNC_FLAGS)
#define SET_BITS(variable,bits) variable|=bits
#define REGISTER_101
#endif

/* IMPLMEMB: for an implicit default constructor: a base (member 0) or data member of
   class type with constructors must have an accessible default constructor
   (MSG_CANNOT_FIND_INITIALIZE / _224, or MSG_NOT_ACCESSIBLE). Returns 0 when not.
   Arrays are checked by their element type. The function carries the file's name. */
static unsigned char near pascal IMPLMEMB(register unsigned int type,
    unsigned int member)
{
    register unsigned int symbol;

    if(!(TYPE_B(type,TYPE_ATTRS)&TYPEF_CTOR))
        return 1;
    while(TYPE_W(type,TYPE_KIND)==TK_ARRAY)
        type=TYPE_W(type,TYPE_TARGET);
    symbol=FIND_DEFAULT_CTOR(type,0);
    if(!symbol) {
        REPORT_DIAGNOSTIC(member==0?MSG_CANNOT_FIND_INITIALIZE:MSG_CANNOT_FIND_INITIALIZE_224,
                FORMAT_SPECIAL_MEMBER(NAME_CONSTRUCTOR,0,type),MEMBER_NAME_TEXT(member));
        return 0;
    }
    if(!SYMBOL_ACCESSIBLE(symbol,STRUCT_BODY_TYPE)) {
        REPORT_DIAGNOSTIC(MSG_NOT_ACCESSIBLE,(long)FORMAT_SYMBOL(symbol),0L);
        return 0;
    }
    return 1;
}


/* CAN_DEFAULT_CONSTRUCT: checks all bases and data members for an implicit default constructor
   (IMPLMEMB); reference and const data members cannot be default initialized
   (MSG_REFERENCE_MEMBER_NOT, MSG_CONSTANT_MEMBER_NOT). Returns 1 when all is well; the
   caller declares the constructor anyway. */
static unsigned char near pascal CAN_DEFAULT_CONSTRUCT(void)
{
    unsigned char valid=1;
    register unsigned int parameter;
    register unsigned int member;

    parameter=TAG_W(CLASS_BODY(STRUCT_BODY_TYPE),TAG_BASES);
    while(parameter) {
        valid=valid&IMPLMEMB(BASE_W(parameter,BASE_TYPE),0);
        parameter=BASE_W(parameter,BASE_NEXT);
    }
    member=TAG_W(CLASS_BODY(STRUCT_BODY_TYPE),TAG_MEMBERS);
    while(member) {
        if((MEMBER_B(member,MEMB_FLAGS)&MEMBF_KIND)==MEMBER_IS_FIELD) {
            valid=valid&IMPLMEMB(MEMBER_W(member,MEMB_TYPE),member);
            if((EXPR_FLAGS[TYPE_W(MEMBER_W(member,MEMB_TYPE),TYPE_KIND)]&POINTER_KIND) &&
                    (TYPE_B(MEMBER_W(member,MEMB_TYPE),TYPE_ATTRS)&TYPEF_REFERENCE)) {
                REPORT_NAME_DIAGNOSTIC(MSG_REFERENCE_MEMBER_NOT,MEMBER_W(member,MEMB_NAME));
                valid=0;
            }
            if(TYPE_B(MEMBER_W(member,MEMB_TYPE),TYPE_ATTRS)&TYPEF_CONST) {
                REPORT_NAME_DIAGNOSTIC(MSG_CONSTANT_MEMBER_NOT,MEMBER_W(member,MEMB_NAME));
                valid=0;
            }
        }
        member=MEMBER_W(member,MEMB_NEXT);
    }
    return valid;
}

/* DESTRUCTOR_ACCESSIBLE: for an implicit destructor: the destructor of a base or member
   of class type with a destructor (TYPEF_DTOR) must be accessible. Returns 0 when not. */
static unsigned char near pascal DESTRUCTOR_ACCESSIBLE(register unsigned int type)
{
    register unsigned int member;

    if(!(TYPE_B(type,TYPE_ATTRS)&TYPEF_DTOR))
        return 1;
    while(TYPE_W(type,TYPE_KIND)==TK_ARRAY)
        type=TYPE_W(type,TYPE_TARGET);
    member=FIND_MEMBER_BY_NAME(DTOR_NAME,type);
    if(!member)
        return 1;
    if(!MEMBER_ACCESSIBLE(member,STRUCT_BODY_TYPE)) {
        REPORT_DIAGNOSTIC(MSG_NOT_ACCESSIBLE,(long)FORMAT_SYMBOL(MEMBER_W(member,MEMB_VALUE)),0L);
        return 0;
    }
    return 1;
}

/* CAN_DESTROY: DESTRUCTOR_ACCESSIBLE over all bases and data members; 1 when the implicit
   destructor can be declared. */
static unsigned char near pascal CAN_DESTROY(void)
{
    unsigned char valid=1;
    register unsigned int parameter;
    register unsigned int member;

    parameter=TAG_W(CLASS_BODY(STRUCT_BODY_TYPE),TAG_BASES);
    while(parameter) {
        valid=valid&DESTRUCTOR_ACCESSIBLE(BASE_W(parameter,BASE_TYPE));
        parameter=BASE_W(parameter,BASE_NEXT);
    }
    member=TAG_W(CLASS_BODY(STRUCT_BODY_TYPE),TAG_MEMBERS);
    while(member) {
        if((MEMBER_B(member,MEMB_FLAGS)&MEMBF_KIND)==MEMBER_IS_FIELD)
            valid=valid&DESTRUCTOR_ACCESSIBLE(MEMBER_W(member,MEMB_TYPE));
        member=MEMBER_W(member,MEMB_NEXT);
    }
    return valid;
}


/* DECLARE_SPECIAL_MEMBER: declares an implicit special member: a function named
   TOKEN_NAMES[kind] (NAME_CONSTRUCTOR, NAME_DESTRUCTOR, TOK_ASSIGN) returning result
   with parameter list argument, public, inline kind 2, with SYM_SPECIAL_KIND mode (0
   assignment, 1 copy constructor, 2 default constructor, 3 destructor) and owned by
   ACTIVE_LIST (the class tag symbol). It is put in front of the member's overload chain
   (the member record is created if needed). Returns the symbol. */
static unsigned int near pascal DECLARE_SPECIAL_MEMBER(unsigned int kind,
    unsigned int mode,unsigned int result,unsigned int argument)
{
    unsigned int type;
    register unsigned int symbol;
    register unsigned int member;

    type=CREATE_TYPE(TK_FUNCTION);
    TYPE_W(type,TYPE_TARGET)=result;
    TYPE_W(type,TYPE_PARAMS)=argument;
    TYPE_B(type,TYPE_FUNC_FLAGS)=MODEL_FAR_CODE?1:0x40;
    TYPE_B(type,TYPE_CALL_CONV)=CC_CDECL;
    symbol=ALLOC_SYMBOL_ENTRY(TOKEN_NAMES[kind],SC_PARAM);
    SET_FUNCTION_SYMBOL_TYPE(symbol,0,type,0x35);
    if(kind==6)
        SYM_W(symbol,SYM_FUNC_KIND)=FK_DESTRUCTOR;
    else if(kind==5)
        SYM_W(symbol,SYM_FUNC_KIND)=FK_CONSTRUCTOR;
    else
        SYM_W(symbol,SYM_FUNC_KIND)=FK_OPERATOR;
    SYM_W(symbol,SYM_NEXT_OVERLOAD)=0;
    SYM_B(symbol,SYM_INLINE_ACCESS)=SYM_B(symbol,SYM_INLINE_ACCESS)&0xE3;
    SYM_B(symbol,SYM_INLINE_ACCESS)=(SYM_B(symbol,SYM_INLINE_ACCESS)&0xFC)|2;
    SYM_B(symbol,SYM_FLAGS)|=(SFLAG_INITIALIZED|SFLAG_DEFINED|SFLAG_MEMBER|SFLAG_COMPILER_MADE);
    FUNC_FLAGS_OF(symbol)=5;
    SYM_W(symbol,SYM_OWNER_CLASS)=ACTIVE_LIST;
    SYM_W(symbol,SYM_SPECIAL_KIND)=mode;
    SYM_W(symbol,SYM_VIRTUAL_INDEX)=0;
    member=FIND_MEMBER_BY_NAME(TOKEN_NAMES[kind],STRUCT_BODY_TYPE);
    if(!member)
        member=DECLARE_MEMBER(TOKEN_NAMES[kind],3);
    else
        FUNC_FLAGS_OF(MEMBER_W(member,MEMB_VALUE))|=1;
    SYM_W(symbol,SYM_NEXT_OVERLOAD)=MEMBER_W(member,MEMB_VALUE);
    MEMBER_W(member,MEMB_VALUE)=symbol;
    return symbol;
}

/* DECLARE_ASSIGNMENT: declares X& operator=(X&) (the parameter const and/or volatile by valid,
   from COPY_PARAM_QUALIFIERS of the bases and members); TYPE_OFFSET_FAR gives it a
   virtual slot when a base's operator= is virtual (probably). */
static void near pascal DECLARE_ASSIGNMENT(unsigned int valid)
{
    unsigned int argument;
    register unsigned int symbol;

    argument=CREATE_PARAM_RECORD(STRUCT_BODY_TYPE,valid,TOK_CLASS);
    symbol=DECLARE_SPECIAL_MEMBER(TOK_ASSIGN,0,MAKE_POINTER_TYPE(STRUCT_BODY_TYPE,0,1),argument);
    ADD_THIS_PARAMETER(STRUCT_BODY_TYPE,SYM_W(symbol,SYM_TYPE));
    SYM_W(symbol,SYM_VIRTUAL_INDEX)=TYPE_OFFSET_FAR(0,symbol);
}

/* DECLARE_COPY_CONSTRUCTOR: declares the copy constructor X(X&) (qualified by valid), with the
   hidden virtual-base flag when the class has virtual bases (inherited). Constructors
   return X *. */
static void near pascal DECLARE_COPY_CONSTRUCTOR(unsigned char inherited,unsigned int valid)
{
    unsigned int argument;
    register unsigned int symbol;

    argument=CREATE_PARAM_RECORD(STRUCT_BODY_TYPE,valid,TOK_CLASS);
    symbol=DECLARE_SPECIAL_MEMBER(NAME_CONSTRUCTOR,1,MAKE_POINTER_TYPE(STRUCT_BODY_TYPE,0,0),argument);
    if(inherited)
        ADD_HIDDEN_PARAMETER(SYM_W(symbol,SYM_TYPE),TOK_VIRTUAL);
    ADD_THIS_PARAMETER(STRUCT_BODY_TYPE,SYM_W(symbol,SYM_TYPE));
}

/* DECLARE_DEFAULT_CONSTRUCTOR: declares the default constructor X(), with the hidden virtual-base flag
   when the class has virtual bases. */
static void near pascal DECLARE_DEFAULT_CONSTRUCTOR(unsigned char inherited)
{
    register unsigned int symbol;

    symbol=DECLARE_SPECIAL_MEMBER(NAME_CONSTRUCTOR,2,MAKE_POINTER_TYPE(STRUCT_BODY_TYPE,0,0),0);
    if(inherited)
        ADD_HIDDEN_PARAMETER(SYM_W(symbol,SYM_TYPE),TOK_VIRTUAL);
    ADD_THIS_PARAMETER(STRUCT_BODY_TYPE,SYM_W(symbol,SYM_TYPE));
}

/* DECLARE_DESTRUCTOR: declares the destructor ~X() with its hidden flags parameter; it may get
   a virtual slot (TYPE_OFFSET_FAR), and the class's TAG_VTABLE_SIZE is updated from
   CLASS_VTABLE_SIZE in case that added one. */
static void near pascal DECLARE_DESTRUCTOR(void)
{
    register unsigned int symbol;

    symbol=DECLARE_SPECIAL_MEMBER(NAME_DESTRUCTOR,3,VOID_TYPE,0);
    ADD_HIDDEN_PARAMETER(SYM_W(symbol,SYM_TYPE),TOK_DELETE);
    ADD_THIS_PARAMETER(STRUCT_BODY_TYPE,SYM_W(symbol,SYM_TYPE));
    SYM_W(symbol,SYM_VIRTUAL_INDEX)=TYPE_OFFSET_FAR(0,symbol);
    TAG_W(CLASS_BODY(STRUCT_BODY_TYPE),TAG_VTABLE_SIZE)=CLASS_VTABLE_SIZE;
}

/* CREATE_VTABLE_SYMBOL: creates the class's virtual table symbol: an unnamed static
   member of type char[] (its size is filled in when the table is emitted), far when
   OPTION_FLAG is set or the class is huge (TAGF_HUGE_CLASS), with storage class
   SC_GLOBAL or SC_EXTERN by the virtual table mode (VTABLES_PUBLIC, VTABLES_EXTERNAL; see
   CPPFINAL.C). Stored as TAG_VTABLE_SYMBOL, given a segment, and the class is queued on
   VTABLE_CLASS_LIST for CPPFINAL.C. */
static void near pascal CREATE_VTABLE_SYMBOL(void)
{
    unsigned int type;
    unsigned int expression;
    register unsigned int symbol;
    register unsigned int member;

    type=CREATE_TYPE(TK_ARRAY);
    TYPE_W(type,TYPE_TARGET)=CHAR_TYPE;
    TYPE_L(type,TYPE_ARRAY_COUNT)=1;
    symbol=CREATE_TEMP_SYMBOL(type,0);
    SYM_W(symbol,SYM_NAME)=BCC_SYMBOL_CREATE((char far *)STR_EMPTY_2,0);
    SYM_W(symbol,SYM_OWNER_CLASS)=ACTIVE_LIST;
    SYM_B(symbol,SYM_FLAGS)|=SFLAG_MEMBER;
#ifndef TC101                   /* 1.01: the table is always near */
    if(OPTION_FLAG || (CLASS_FLAGS_OF(STRUCT_BODY_TYPE)&TAGF_HUGE_CLASS))
        SYM_B(symbol,SYM_FLAGS)|=SFLAG_FAR;
#endif
    if(VTABLES_PUBLIC)
        SYM_B(symbol,SYM_STORAGE_CLASS)=(SYM_B(symbol,SYM_STORAGE_CLASS)&7)|8;
    else if(VTABLES_EXTERNAL)
        SYM_B(symbol,SYM_STORAGE_CLASS)=(SYM_B(symbol,SYM_STORAGE_CLASS)&7)|0x10;
    member=DECLARE_MEMBER(0,2);
    MEMBER_W(member,MEMB_VALUE)=symbol;
    MEMBER_B(member,MEMB_FLAGS)|=MEMBF_HIDDEN;
    TAG_W(CLASS_BODY(STRUCT_BODY_TYPE),TAG_VTABLE_SYMBOL)=symbol;
    expression=PREPARE_SYMBOL(symbol);
    if(VTABLE_MODE==3) {
        SET_PREPARED_FLAGS(expression,PREPF_AT_NAME);
#ifdef TC101
        SET_SYMBOL_SEGMENT_HOOK(expression,0);
    } else
        SET_SYMBOL_SEGMENT_HOOK(expression,DATA_SEGMENT_ID);
#else
        SET_SYMBOL_SEGMENT_HOOK(expression,0xFFFF);
    } else
        SET_SYMBOL_SEGMENT_HOOK(expression,(SYM_B(symbol,SYM_FLAGS)&SFLAG_FAR)?CODE_SEGMENT_ID:DATA_SEGMENT_ID);
#endif
    VTABLE_CLASS_LIST=LIST_CONS(VTABLE_CLASS_LIST,ACTIVE_LIST);
}

/* COMPILE_RECORDED_BODIES: compiles, without generating code, every member function of the class
   whose body was recorded (inline kind 1), then the bodies waiting on
   INLINE_BODY_QUEUE. */
static void near pascal COMPILE_RECORDED_BODIES(void)
{
    unsigned int old;
    register unsigned int member;
    register unsigned int symbol;

    member=TAG_W(CLASS_BODY(STRUCT_BODY_TYPE),TAG_MEMBERS);
    while(member) {
        if((MEMBER_B(member,MEMB_FLAGS)&MEMBF_KIND)==MEMBER_IS_FUNCTION) {
            symbol=MEMBER_W(member,MEMB_VALUE);
            while(symbol) {
                if((SYM_B(symbol,SYM_INLINE_ACCESS)&3)==1)
                    COMPILE_INLINE_BODY(symbol,0);
                symbol=SYM_W(symbol,SYM_NEXT_OVERLOAD);
            }
        }
        member=MEMBER_W(member,MEMB_NEXT);
    }
    while(INLINE_BODY_QUEUE) {
        COMPILE_INLINE_BODY(CONS_W(INLINE_BODY_QUEUE,CONS_VALUE),0);
        old=INLINE_BODY_QUEUE;
        INLINE_BODY_QUEUE=CONS_W(INLINE_BODY_QUEUE,CONS_NEXT);
        LIST_CELL_FREE(old);
    }
}

/* CHECK_PURE_VIRTUALS: base type is abstract (TAGF_ABSTRACT): each of its pure virtual
   functions (SYMF_PURE_VIRTUAL) must have a function of the same name and signature in
   STRUCT_BODY_TYPE, else MSG_PURE_FUNCTION_NOT. */
static void near pascal CHECK_PURE_VIRTUALS(unsigned int type)
{
    unsigned int peer;
    unsigned int signature;
    unsigned int found;
    register unsigned int member;
    register unsigned int symbol;

    for(member=TAG_W(CLASS_BODY(type),TAG_MEMBERS);member;member=MEMBER_W(member,MEMB_NEXT)) {
        peer=0;
        if((MEMBER_B(member,MEMB_FLAGS)&MEMBF_KIND)!=MEMBER_IS_FUNCTION) continue;
        for(symbol=MEMBER_W(member,MEMB_VALUE);symbol;symbol=SYM_W(symbol,SYM_NEXT_OVERLOAD)) {
            signature=SYM_W(symbol,SYM_TYPE);
            if(!(FUNC_FLAGS_OF(symbol)&SYMF_PURE_VIRTUAL)) continue;
            if(!peer)
                peer=FIND_MEMBER_BY_NAME(MEMBER_W(member,MEMB_NAME),STRUCT_BODY_TYPE);
            SYM_W(0,SYM_TYPE)=signature;
            for(found=MEMBER_W(peer,MEMB_VALUE);
                !SAME_SIGNATURE(signature,SYM_W(found,SYM_TYPE));
                found=SYM_W(found,SYM_NEXT_OVERLOAD))
                ;
            if(!found)
                REPORT_DIAGNOSTIC(MSG_PURE_FUNCTION_NOT,(long)FORMAT_SYMBOL(symbol),
                    FORMAT_TYPE(STRUCT_BODY_TYPE));
        }
    }
}

/* DECLARE_IMPLICIT_MEMBERS: the end-of-class processing described in the overview. The
   local "hidden" means the class needs a virtual table; ctor_qualifiers and
   assign_qualifiers collect the cv qualifiers the implicit copy constructor and
   operator= may take their argument by. Calls KEEP_POOL_RECORDS, probably so the
   records made for the class survive the closing of any enclosing block scope. */
void far pascal DECLARE_IMPLICIT_MEMBERS(void)
{
#ifdef TC101
    unsigned int owner;
    unsigned int saved;
    register unsigned int member;
    unsigned int parameter;
#else
    unsigned int saved;
    unsigned int member;
    unsigned int parameter;
#endif
    unsigned int oldparameter;
    unsigned int bases;
    unsigned int type;
    unsigned int size;
    unsigned int ownsize;
    unsigned char hidden;
    unsigned char simple;
    unsigned int attributes;
#ifdef TC101
    unsigned char flags;
#endif
    unsigned int ctor_qualifiers;
    unsigned int assign_qualifiers;
#ifndef TC101
    unsigned int fieldtype;
    register unsigned int flags;
    register unsigned int owner;
#endif

    owner=STRUCT_BODY_TYPE;
#ifdef TC101
    hidden=CLASS_VTABLE_SIZE>0;
    attributes=TYPE_B(owner,TYPE_ATTRS);
    flags=CLASS_FLAGS_OF(owner);
#else
    flags=CLASS_FLAGS_OF(owner);
    attributes=TYPE_B(owner,TYPE_ATTRS);
    hidden=CLASS_VTABLE_SIZE>0 || (flags&0xC00);
#endif
    ctor_qualifiers=1;
    assign_qualifiers=1;
    if(hidden) {
        SET_BITS(attributes,0x14);
        SET_BITS(flags,0x41);
    }
    ownsize=TYPE_SIZE_LOW;
    size=ownsize;
    /* Virtual bases are laid out after the class's own part. */
    bases=COLLECT_VBASES(owner);
    if(bases) {
        SET_BITS(attributes,0x14);
        SET_BITS(flags,0x45);
    }
    while(bases) {
        size=size+TAG_W(CLASS_BODY(BASE_W(bases,BASE_TYPE)),TAG_OWN_SIZE);
        if(TAG_W(CLASS_BODY(BASE_W(bases,BASE_TYPE)),TAG_VTABLE_SIZE)>0)
            hidden=1;
        oldparameter=bases;
        bases=BASE_W(bases,BASE_NEXT);
        FREE_PARAM_ITEM(oldparameter);
    }
    if(!(int)hidden && size==0) {
        size=2;
        ownsize=size;
    }
    /* Direct bases: inherit attributes and model flags; copy qualifiers needed. */
    parameter=TAG_W(CLASS_BODY(STRUCT_BODY_TYPE),TAG_BASES);
    simple=BASE_W(parameter,BASE_NEXT)==0 && !(flags&4);
    while(parameter) {
        type=BASE_W(parameter,BASE_TYPE);
        if(CLASS_FLAGS_OF(type)&TAGF_ABSTRACT)
            CHECK_PURE_VIRTUALS(type);
        SET_BITS(attributes,TYPE_B(type,TYPE_ATTRS)&(TYPEF_CTOR|TYPEF_DTOR|TYPEF_ASSIGN));
#ifdef TC101
        flags=0x41|(CLASS_FLAGS_OF(type)&(TAGF_FAR_CLASS|TAGF_NEAR_CLASS))|flags;
#else
        SET_BITS(flags,0x41|(CLASS_FLAGS_OF(type)&(TAGF_FAR_CLASS|TAGF_NEAR_CLASS|TAGF_HUGE_CLASS)));
#endif
        simple=simple && (CLASS_FLAGS_OF(type)&TAGF_SIMPLE_BASES);
        if(TYPE_B(type,TYPE_ATTRS)&TYPEF_CTOR)
            ctor_qualifiers&=COPY_PARAM_QUALIFIERS(5,type);
        if(TYPE_B(type,TYPE_ATTRS)&TYPEF_ASSIGN)
            assign_qualifiers&=COPY_PARAM_QUALIFIERS(11,type);
        parameter=BASE_W(parameter,BASE_NEXT);
    }
    /* Members: access other than public, statics and functions make it a C++ class;
     user constructors, destructors and operator= set the attribute bits. */
    for(member=TAG_W(CLASS_BODY(owner),TAG_MEMBERS);member;member=MEMBER_W(member,MEMB_NEXT)) {
        if(((int)MEMBER_B(member,MEMB_FLAGS)>>2)&7)
            SET_BITS(flags,0x41);
        if((MEMBER_B(member,MEMB_FLAGS)&MEMBF_KIND)==MEMBER_IS_STATIC)
            SET_BITS(flags,1);
        if((MEMBER_B(member,MEMB_FLAGS)&MEMBF_KIND)==MEMBER_IS_FUNCTION) {
            REGISTER_101 unsigned int symbol;
            symbol=MEMBER_W(member,MEMB_VALUE);
            SET_BITS(flags,1);
            switch(SYM_W(symbol,SYM_FUNC_KIND)) {
            case FK_CONSTRUCTOR:
                SET_BITS(attributes,4);
                break;
            case FK_DESTRUCTOR:
                SET_BITS(attributes,8);
#ifndef TC101
                if(SYM_W(symbol,SYM_VIRTUAL_INDEX)>0)
                    SET_BITS(flags,0x400);
#endif
                break;
            case FK_OPERATOR:
                if(MEMBER_W(member,MEMB_NAME)==TOKEN_NAMES[TOK_ASSIGN]) {
                    SET_BITS(attributes,0x10);
#ifndef TC101
                    if(SYM_W(symbol,SYM_VIRTUAL_INDEX)>0)
                        SET_BITS(flags,0x400);
#endif
                }
#ifdef TC101
                continue;
#else
                break;
#endif
            }
        } else if((MEMBER_B(member,MEMB_FLAGS)&MEMBF_KIND)==MEMBER_IS_FIELD && MEMBER_W(member,MEMB_TYPE)!=0) {
#ifdef TC101
            register unsigned int fieldtype;
#endif
            fieldtype=MEMBER_W(member,MEMB_TYPE);
            SET_BITS(attributes,TYPE_B(fieldtype,TYPE_ATTRS)&(TYPEF_CTOR|TYPEF_DTOR|TYPEF_ASSIGN));
            if(((EXPR_FLAGS[TYPE_W(fieldtype,TYPE_KIND)]&POINTER_KIND) &&
                (TYPE_B(fieldtype,TYPE_ATTRS)&TYPEF_REFERENCE)) ||
                ((flags&1) && (TYPE_B(fieldtype,TYPE_ATTRS)&TYPEF_CONST))) {
                SET_BITS(attributes,4);
                SET_BITS(flags,0x41);
            }
            if(EXPR_FLAGS[TYPE_W(fieldtype,TYPE_KIND)]&TAG_KIND)
                SET_BITS(flags,CLASS_FLAGS_OF(fieldtype)&0x159);
            if(TYPE_B(fieldtype,TYPE_ATTRS)&TYPEF_CTOR)
                ctor_qualifiers&=COPY_PARAM_QUALIFIERS(5,fieldtype);
            if(TYPE_B(fieldtype,TYPE_ATTRS)&TYPEF_ASSIGN)
                assign_qualifiers&=COPY_PARAM_QUALIFIERS(11,fieldtype);
        }
    }
    /* Declare whatever special members the class needs but does not have. */
    SCOPE_STATE=0;
    saved=CURRENT_CLASS_TYPE;
    CURRENT_CLASS_TYPE=owner;
    if(hidden)
        CREATE_VTABLE_SYMBOL();
    if((attributes&0x10) && !FIND_MEMBER_BY_NAME(TOKEN_NAMES[TOK_ASSIGN],owner))
        DECLARE_ASSIGNMENT(assign_qualifiers);
    if(attributes&4) {
        if(!FIND_MEMBER_BY_NAME(CTOR_NAME,owner)) {
            CAN_DEFAULT_CONSTRUCT();
            DECLARE_DEFAULT_CONSTRUCTOR((flags&4)!=0);
        }
        if(!FIND_COPY_CTOR(owner,0))
            DECLARE_COPY_CONSTRUCTOR((flags&4)!=0,ctor_qualifiers);
    }
    if((attributes&8) && !FIND_MEMBER_BY_NAME(DTOR_NAME,owner)) {
        if(CAN_DESTROY())
            DECLARE_DESTRUCTOR();
    }
    if(simple)
        SET_BITS(flags,2);
    TYPE_B(owner,TYPE_ATTRS)=attributes;
    CLASS_FLAGS_OF(owner)=flags;
    TAG_W(CLASS_BODY(owner),TAG_OWN_SIZE)=ownsize;
    TAG_W(CLASS_BODY(owner),TAG_SIZE)=size;
    KEEP_POOL_RECORDS(1);
    CURRENT_CLASS_TYPE=saved;
    COMPILE_RECORDED_BODIES();
}
