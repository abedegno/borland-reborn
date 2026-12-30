/* target: ovr167_C132UNIT */
/* opts: -mm -O -Z -p -Y -y */
/* opts101: -a -mm -O -Z -p -Y -y -k- */
/* Role: C++ compiler-generated special members (constructors, assignment). Entry points:
   INIT_VECTOR_ELEMENTS, BUILD_SPECIAL_MEMBER_BODY. Map of all sources: docs/SOURCE-MAP.md. */
/* Overview: the bodies of the special members the compiler declares for a class
   (IMPLMEMB.C declares them; CPPFINAL.C's COMPILE_SPECIAL_MEMBER compiles them when they are
   needed). BUILD_SPECIAL_MEMBER_BODY returns, by SYM_SPECIAL_KIND, the expression that
   forms the whole body:
   - 0 operator=: assign each base and data member from the argument, by its own
     operator= where it has one (arrays of such classes element by element);
   - 1 copy constructor: virtual bases, bases and members initialized from the
     argument's, then the virtual table pointers;
   - 2 default constructor: virtual bases, bases, members default constructed, then
     the virtual table pointers;
   - 3 destructor: BUILD_DESTRUCTOR_BODY.
   The parameters of the function are found by name in the current scope (the function
   body's scope is open): this first, then the virtual-base flag of a constructor of a
   class with virtual bases, then the argument. The functions are written with register
   pseudo-variables (_ES, _BX, _SI, _DI). Constructors and the assignment end in &this
   (TOK_XOR), which COMPILE_SPECIAL_MEMBER turns into the returned value.
   INIT_VECTOR_ELEMENTS, also used by CPPCTOR.C and CPPINIT.C, builds the run-time call
   that default constructs every element of an array. */
#include <dos.h>
#include "DATA.H"
#include "TOKEN.H"
#include "KIND.H"
#include "MSG.H"
#include "POOL.H"
#ifdef TC101
/* 1.01 reads the class flags of a class as a byte */
#define TAG_B(r,o) (*(unsigned char far *)MK_FP(TAG_BODY_POOL_SEG,(r)+(o)))
#define CLASS_FLAGS_OF(t) TAG_B(CLASS_BODY(t),TAG_CLASS_FLAGS)
#else
#define CLASS_FLAGS_OF(t) TAG_W(CLASS_BODY(t),TAG_CLASS_FLAGS)
#endif


extern long far pascal FORMAT_SPECIAL_MEMBER(unsigned int,unsigned int,unsigned int);
extern long far pascal FORMAT_SYMBOL(unsigned int);
extern void far pascal REPORT_DIAGNOSTIC(unsigned int,long,long);
extern unsigned char far pascal SYMBOL_ACCESSIBLE(unsigned int,unsigned int);
typedef unsigned int (far pascal *Query)(unsigned int,unsigned char);
/* CHECK_MEMBER_CLASS_CALLABLE: for a base or member of type node that needs a
   constructor (TYPEF_CTOR): query (FIND_COPY_CTOR or FIND_COPY_ASSIGN) must find an
   accessible member; mode (NAME_CONSTRUCTOR or TOK_ASSIGN) names it in
   MSG_CANNOT_FIND_COPY. Returns 1 when all is well. For an array the element type's
   member is looked up, but the function then returns 0 even when it is found (the array
   path falls into the failure exit), so an implicit copy of a class with such an array
   member fails. */
static unsigned char near pascal CHECK_MEMBER_CLASS_CALLABLE(register unsigned int node,
                                        unsigned int mode,Query query)
{
    register unsigned int result;
    if(!(TYPE_B(node,TYPE_ATTRS)&TYPEF_CTOR)) return 1;
    if (TYPE_W(node,TYPE_KIND)==TK_ARRAY) {
        while(TYPE_W(node,TYPE_KIND)==TK_ARRAY)
            node=TYPE_W(node,TYPE_TARGET);
        result=query(node,1);
        if(!result) REPORT_DIAGNOSTIC(MSG_CANNOT_FIND_COPY,FORMAT_SPECIAL_MEMBER(mode,1,node),0L);
        return 0;
    } else
        result=query(node,0);
    if(result==0) return 1;
    if(!SYMBOL_ACCESSIBLE(result,CURRENT_CLASS_TYPE)) {
        REPORT_DIAGNOSTIC(MSG_NOT_ACCESSIBLE,FORMAT_SYMBOL(result),0L);
        return 0;
    }
    return 1;
}


extern unsigned int far pascal FIND_COPY_CTOR(unsigned int,unsigned char);
/* CHECK_COPY_CTOR_MEMBERS / CHECK_ASSIGN_MEMBERS: CHECK_MEMBER_CLASS_CALLABLE over
   every base and data member of class node for the copy constructor or operator=;
   1 when the implicit member can be built. */
static unsigned char near pascal CHECK_COPY_CTOR_MEMBERS(unsigned int node)
{
    register unsigned int member,base;
    unsigned char result;
    result=1;
    base=TAG_W(CLASS_BODY(node),TAG_BASES);
    while(base!=0) {
        result = result & CHECK_MEMBER_CLASS_CALLABLE(BASE_W(base,BASE_TYPE),NAME_CONSTRUCTOR,FIND_COPY_CTOR);
        base=BASE_W(base,BASE_NEXT);
    }
    member=TAG_W(CLASS_BODY(node),TAG_MEMBERS);
    while(member!=0) {
        if ((MEMBER_B(member,MEMB_FLAGS)&MEMBF_KIND)==MEMBER_IS_FIELD)
            result = result & CHECK_MEMBER_CLASS_CALLABLE(MEMBER_W(member,MEMB_TYPE),NAME_CONSTRUCTOR,FIND_COPY_CTOR);
        member=MEMBER_W(member,MEMB_NEXT);
    }
    return result;
}


extern unsigned int far pascal FIND_COPY_ASSIGN(unsigned int,unsigned char);
/* CHECK_ASSIGN_MEMBERS: 1 if the operator= of every base class and member can be called. */
static unsigned char near pascal CHECK_ASSIGN_MEMBERS(unsigned int node)
{
    register unsigned int member,base;
    unsigned char result;
    result=1;
    base=TAG_W(CLASS_BODY(node),TAG_BASES);
    while(base!=0) {
        result = result & CHECK_MEMBER_CLASS_CALLABLE(BASE_W(base,BASE_TYPE),TOK_ASSIGN,FIND_COPY_ASSIGN);
        base=BASE_W(base,BASE_NEXT);
    }
    member=TAG_W(CLASS_BODY(node),TAG_MEMBERS);
    while(member!=0) {
        if ((MEMBER_B(member,MEMB_FLAGS)&MEMBF_KIND)==MEMBER_IS_FIELD)
            result = result & CHECK_MEMBER_CLASS_CALLABLE(MEMBER_W(member,MEMB_TYPE),TOK_ASSIGN,FIND_COPY_ASSIGN);
        member=MEMBER_W(member,MEMB_NEXT);
    }
    return result;
}


extern unsigned int far pascal MAKE_FIELD_REF_NODE(unsigned int);
extern unsigned int far pascal MAKE_SYMBOL_NODE(unsigned int);
extern unsigned int far pascal MAKE_BINARY_NODE(unsigned int, unsigned int, unsigned int);

/* MAKE_MEMBER_ACCESS: object.member, where object is a symbol (a parameter) and member
   a member record. */
static unsigned int near pascal MAKE_MEMBER_ACCESS(unsigned int member, unsigned int object)
{
    return MAKE_BINARY_NODE(TOK_DOT, MAKE_SYMBOL_NODE(object), MAKE_FIELD_REF_NODE(member));
}


extern unsigned int far pascal FIND_MEMBER_BY_NAME(unsigned int,unsigned int);
extern unsigned int far pascal REPORT_EXPR_ERROR(unsigned int,long,long,unsigned int);
extern unsigned int far pascal MAKE_UNARY_NODE(unsigned int,unsigned int);
extern unsigned int far pascal MAKE_CAST_NODE(unsigned int,unsigned int);
extern long far pascal TYPE_SIZE(unsigned int);
extern int far pascal DESTRUCTOR_CALL_FLAGS(unsigned int,unsigned int);
extern unsigned int far pascal MAKE_INT_CONSTANT(unsigned int,long);
extern unsigned int far pascal MAKE_CALL_NODE(unsigned int,unsigned int,unsigned int,unsigned int,unsigned int,unsigned int);
/* INIT_VECTOR_ELEMENTS: the call that default constructs all elements of array of type
   (nested arrays counted as one): VECTOR_NEW_SYMBOL (VECTOR_VNEW_SYMBOL for a class
   with virtual bases) with (address, element size, count, mode, &constructor), where
   the constructor takes no argument besides this and the hidden flag. A class without
   one gives MSG_CANNOT_FIND_INITIALIZE_225. */
unsigned int far pascal INIT_VECTOR_ELEMENTS(unsigned int array,register unsigned int type)
{
    long product;
    unsigned int member;
    unsigned char has_hidden;
    unsigned int field;
    register unsigned int entry;
    product=1;
    while (TYPE_W(type,TYPE_KIND)==TK_ARRAY) {
        product*=*((long far *)MK_FP(TYPE_POOL,type+TYPE_PARAMS));
        type=TYPE_W(type,TYPE_TARGET);
    }
    has_hidden=(CLASS_FLAGS_OF(type)&TAGF_VIRTUAL_BASES)!=0;
    member=FIND_MEMBER_BY_NAME(CTOR_NAME,type);
    entry=member==0 ? 0 : MEMBER_W(member,MEMB_VALUE);
    while (entry) {
        field=TYPE_W(SYM_W(entry,SYM_TYPE),TYPE_PARAMS);
        if (has_hidden) field=FORMAL_W(field,FORMAL_NEXT);
        if (FORMAL_W(field,FORMAL_NEXT)==0) break;
        entry=SYM_W(entry,SYM_NEXT_OVERLOAD);
    }
    if (entry==0) return REPORT_EXPR_ERROR(MSG_CANNOT_FIND_INITIALIZE_225,FORMAT_SPECIAL_MEMBER(NAME_CONSTRUCTOR,0,type),0L,0);
    return MAKE_CALL_NODE(MAKE_SYMBOL_NODE(has_hidden?VECTOR_VNEW_SYMBOL:VECTOR_NEW_SYMBOL),
        MAKE_CAST_NODE(FAR_VOID_PTR_TYPE,MAKE_UNARY_NODE(TOK_XOR,array)),
        MAKE_INT_CONSTANT(SIZE_T_TYPE,TYPE_SIZE(type)),
        MAKE_INT_CONSTANT(INT_TYPE,product),
        MAKE_INT_CONSTANT(INT_TYPE,(long)DESTRUCTOR_CALL_FLAGS(type,entry)),
        MAKE_UNARY_NODE(TOK_XOR,MAKE_SYMBOL_NODE(entry)));
}


extern unsigned int EXPR_POOL_SEG;
extern unsigned char far pascal TYPES_COMPATIBLE(unsigned int,unsigned int,unsigned int);
extern unsigned int far pascal MAKE_LIST_NODE(unsigned int,unsigned int);
/* COPY_VECTOR_ELEMENTS: copies array source into array target element by element, with
   the element class's copy constructor (mode NAME_CONSTRUCTOR) or operator= (mode
   TOK_ASSIGN), the overload that takes a reference to the class. The node built has
   EXPR_LEFT (void far *)&target and the argument list VECTOR_APPLY_SYMBOL
   (VECTOR_VAPPLY_SYMBOL for a copy constructor of a class with virtual bases), &source,
   element size, count, mode, &function: unlike INIT_VECTOR_ELEMENTS the helper symbol
   is put at the front of the argument list rather than as the callee; how later passes
   treat this node is not shown here. MSG_CANNOT_FIND_COPY when no such member exists. */
static unsigned int near pascal COPY_VECTOR_ELEMENTS(unsigned int mode,unsigned int target,
                                        unsigned int source,register unsigned int type)
{
    long product;
    unsigned char has_hidden;
    unsigned int entry,member,child,result,field;
    register unsigned int node;
    product=1;
    while (TYPE_W(type,TYPE_KIND)==TK_ARRAY) {
        product*=*((long far *)MK_FP(TYPE_POOL,type+TYPE_PARAMS));
        type=TYPE_W(type,TYPE_TARGET);
    }
    has_hidden=(CLASS_FLAGS_OF(type)&TAGF_VIRTUAL_BASES) && mode==NAME_CONSTRUCTOR;
    member=FIND_MEMBER_BY_NAME(TOKEN_NAMES[mode],type);
    node=MEMBER_W(member,MEMB_VALUE);
    while (node) {
        entry=SYM_W(node,SYM_TYPE);
        field=FORMAL_W(TYPE_W(entry,TYPE_PARAMS),FORMAL_NEXT);
        if (has_hidden) field=FORMAL_W(field,FORMAL_NEXT);
        child=FORMAL_W(field,FORMAL_TYPE);
        if (EXPR_FLAGS[TYPE_W(child,TYPE_KIND)]&POINTER_KIND) {
            if (TYPE_B(child,TYPE_ATTRS)&TYPEF_REFERENCE) {
                if (FORMAL_W(field,FORMAL_NEXT)==0) {
                    if (TYPES_COMPATIBLE(TYPE_W(child,TYPE_TARGET),type,2)) break;
                }
            }
        }
        node=SYM_W(node,SYM_NEXT_OVERLOAD);
    }
    if (node==0) return REPORT_EXPR_ERROR(MSG_CANNOT_FIND_COPY,FORMAT_SPECIAL_MEMBER(mode,1,type),0L,0);
    result=MAKE_CALL_NODE(
        MAKE_CAST_NODE(FAR_VOID_PTR_TYPE,MAKE_UNARY_NODE(TOK_XOR,target)),
        MAKE_CAST_NODE(FAR_VOID_PTR_TYPE,MAKE_UNARY_NODE(TOK_XOR,source)),
        MAKE_INT_CONSTANT(SIZE_T_TYPE,TYPE_SIZE(type)),
        MAKE_INT_CONSTANT(INT_TYPE,product),
        MAKE_INT_CONSTANT(INT_TYPE,(long)DESTRUCTOR_CALL_FLAGS(type,node)),
        MAKE_UNARY_NODE(TOK_XOR,MAKE_SYMBOL_NODE(node)));
    EXPR_W(result,EXPR_RIGHT)=MAKE_LIST_NODE(MAKE_SYMBOL_NODE(has_hidden?VECTOR_VAPPLY_SYMBOL:VECTOR_APPLY_SYMBOL),
                                         EXPR_W(result,EXPR_RIGHT));
    return result;
}


extern unsigned int SCOPE_POOL_SEG;
extern unsigned int far pascal FIND_NAME_IN_LIST(unsigned int,unsigned int);
extern unsigned int far pascal BUILD_VBASE_ADDRESS(unsigned int,int,unsigned int);
extern unsigned int far pascal BUILD_BASE_ADDRESS(unsigned int,int,unsigned int);
extern unsigned int far pascal BUILD_SPECIAL_MEMBER_CALL(unsigned int,unsigned int,unsigned int);
extern unsigned int far pascal JOIN_COMMA_EXPR(unsigned int,unsigned int);
static unsigned int near pascal MAKE_MEMBER_ACCESS(unsigned int first, unsigned int second);
static unsigned int near pascal COPY_VECTOR_ELEMENTS(unsigned int mode,unsigned int first, unsigned int second,register unsigned int type);
/* BUILD_ASSIGN_BODY: the body of the implicit operator= of class type, context being
   its function type: b is this, a the argument. Bases (virtual ones through their
   virtual base pointers) and data members are assigned; plain assignments are collected
   in plain and operator= calls in calls, which run after them. A member array without
   operator= is copied whole (TOK_LBRACE, initialization). Members flagged with exactly
   one of MEMB_FLAGS 0x20 and 0x80 are skipped (probably hidden members). */
static unsigned int far pascal BUILD_ASSIGN_BODY(unsigned int type,unsigned int context)
{
    register unsigned int base,member;
    unsigned int a,b,plain,calls,right,left,field;
    unsigned char mask;
    mask=0xA0;
    field=TYPE_W(context,TYPE_PARAMS);
    b=FIND_NAME_IN_LIST(FORMAL_W(field,FORMAL_NAME),(SCOPE_W(CURRENT_SCOPE,SCOPE_NAMES)));
    a=FIND_NAME_IN_LIST(FORMAL_W(FORMAL_W(field,FORMAL_NEXT),FORMAL_NAME),(SCOPE_W(CURRENT_SCOPE,SCOPE_NAMES)));
    plain=0;
    calls=0;
    base=TAG_W(CLASS_BODY(type),TAG_BASES);
    while (base) {
        if (BASE_B(base,BASE_VIRTUAL)) {
            left=BUILD_VBASE_ADDRESS(MAKE_SYMBOL_NODE(b),(BASE_W(base,BASE_OFFSET)),BASE_W(base,BASE_TYPE));
            left=MAKE_UNARY_NODE(TOK_STAR,left);
            right=BUILD_VBASE_ADDRESS(MAKE_SYMBOL_NODE(a),(BASE_W(base,BASE_OFFSET)),BASE_W(base,BASE_TYPE));
            right=MAKE_UNARY_NODE(TOK_STAR,right);
        } else {
            left=BUILD_BASE_ADDRESS(MAKE_SYMBOL_NODE(b),(BASE_W(base,BASE_OFFSET)),BASE_W(base,BASE_TYPE));
            right=BUILD_BASE_ADDRESS(MAKE_SYMBOL_NODE(a),(BASE_W(base,BASE_OFFSET)),BASE_W(base,BASE_TYPE));
        }
        if (TYPE_B(BASE_W(base,BASE_TYPE),TYPE_ATTRS)&TYPEF_ASSIGN) calls=JOIN_COMMA_EXPR(calls,BUILD_SPECIAL_MEMBER_CALL(TOK_ASSIGN,left,MAKE_LIST_NODE(right,0)));
        else plain=JOIN_COMMA_EXPR(plain,MAKE_BINARY_NODE(TOK_ASSIGN,left,right));
        base=BASE_W(base,BASE_NEXT);
    }
    member=TAG_W(CLASS_BODY(type),TAG_MEMBERS);
    while (member) {
        if ((MEMBER_B(member,MEMB_FLAGS)&MEMBF_KIND)==MEMBER_IS_FIELD) {
            _AL=MEMBER_B(member,MEMB_FLAGS)&mask;
            _AH=0;
            if (_AX && (MEMBER_B(member,MEMB_FLAGS)&mask)!=mask) goto next;
            left=MAKE_MEMBER_ACCESS(member,b);
            right=MAKE_MEMBER_ACCESS(member,a);
            if (TYPE_W(MEMBER_W(member,MEMB_TYPE),TYPE_KIND)==TK_ARRAY) {
                if (TYPE_B(MEMBER_W(member,MEMB_TYPE),TYPE_ATTRS)&TYPEF_ASSIGN)
                    calls=JOIN_COMMA_EXPR(calls,COPY_VECTOR_ELEMENTS(0x0B,left,right,(MEMBER_W(member,MEMB_TYPE))));
                else { plain=JOIN_COMMA_EXPR(plain,MAKE_BINARY_NODE(TOK_LBRACE,left,right)); base=base; }    /* match: does nothing */
            } else {
                if (TYPE_B(MEMBER_W(member,MEMB_TYPE),TYPE_ATTRS)&TYPEF_ASSIGN)
                    calls=JOIN_COMMA_EXPR(calls,BUILD_SPECIAL_MEMBER_CALL(TOK_ASSIGN,left,MAKE_LIST_NODE(right,0)));
                else plain=JOIN_COMMA_EXPR(plain,MAKE_BINARY_NODE(TOK_ASSIGN,left,right));
            }
        }
next:
        member=MEMBER_W(member,MEMB_NEXT);
    }
    return JOIN_COMMA_EXPR(JOIN_COMMA_EXPR(plain,calls),MAKE_UNARY_NODE(TOK_XOR,MAKE_SYMBOL_NODE(b)));
}


extern unsigned int far pascal BUILD_VBASE_INITS(unsigned int,unsigned int);
extern unsigned int far pascal BUILD_INIT_CALL(unsigned int,unsigned int,unsigned int,unsigned char,unsigned char);
extern unsigned int far pascal BUILD_VPTR_INITS(unsigned int,unsigned int);
/* BUILD_COPY_CTOR_BODY: the body of the implicit copy constructor of class input, types
   being its function type. self is this, hidden the virtual-base flag (classes with
   virtual bases only) and source the argument. Virtual bases are built by default
   (BUILD_VBASE_INITS), non-virtual bases and members are initialized from the
   argument's (BUILD_INIT_CALL; arrays of classes with constructors through
   COPY_VECTOR_ELEMENTS), members flagged 0x20 or 0x80 skipped; then the vptr stores. */
static unsigned int far pascal BUILD_COPY_CTOR_BODY(unsigned int input,unsigned int types)
{
#ifdef TC101
    register unsigned int base,member;
    unsigned int source,hidden,self,result,node,child,right,left,cursor;
#else
    register unsigned int base,result;
    unsigned int source,hidden,self,node,member,child,right,left,cursor;
#endif
    cursor=TYPE_W(types,TYPE_PARAMS);
    self=FIND_NAME_IN_LIST(FORMAL_W(cursor,FORMAL_NAME),(SCOPE_W(CURRENT_SCOPE,SCOPE_NAMES)));
    cursor=FORMAL_W(cursor,FORMAL_NEXT);
    source=FIND_NAME_IN_LIST(FORMAL_W(cursor,FORMAL_NAME),(SCOPE_W(CURRENT_SCOPE,SCOPE_NAMES)));
    if(CLASS_FLAGS_OF(input)&TAGF_VIRTUAL_BASES) {
        hidden=source;
        source=FIND_NAME_IN_LIST(FORMAL_W(FORMAL_W(cursor,FORMAL_NEXT),FORMAL_NAME),(SCOPE_W(CURRENT_SCOPE,SCOPE_NAMES)));
    } else hidden=0;
    result=BUILD_VBASE_INITS(hidden,0);
    base=TAG_W(CLASS_BODY(input),TAG_BASES);
    while(base!=0) {
        if(!BASE_B(base,BASE_VIRTUAL)) {
            if(TYPE_B(BASE_W(base,BASE_TYPE),TYPE_ATTRS)&TYPEF_CTOR) left=MAKE_SYMBOL_NODE(self);
            else left=BUILD_BASE_ADDRESS(MAKE_SYMBOL_NODE(self),(BASE_W(base,BASE_OFFSET)),BASE_W(base,BASE_TYPE));
            right=BUILD_BASE_ADDRESS(MAKE_SYMBOL_NODE(source),(BASE_W(base,BASE_OFFSET)),BASE_W(base,BASE_TYPE));
            node=BUILD_INIT_CALL(left,(BASE_W(base,BASE_TYPE)),MAKE_LIST_NODE(right,0),0,1);
            result=JOIN_COMMA_EXPR(result,node);
        }
        base=BASE_W(base,BASE_NEXT);
    }
    member=TAG_W(CLASS_BODY(input),TAG_MEMBERS);
    while(member!=0) {
        if((MEMBER_B(member,MEMB_FLAGS)&MEMBF_KIND)==MEMBER_IS_FIELD) {
            if(!((unsigned int)MEMBER_B(member,MEMB_FLAGS)&0xA0)) {
                left=MAKE_MEMBER_ACCESS(member,self);
                right=MAKE_MEMBER_ACCESS(member,source);
                child=MEMBER_W(member,MEMB_TYPE);
                if((TYPE_B(child,TYPE_ATTRS)&TYPEF_CTOR) && TYPE_W(child,TYPE_KIND)==TK_ARRAY)
                    result=JOIN_COMMA_EXPR(result,COPY_VECTOR_ELEMENTS(5,left,right,child));
                else result=JOIN_COMMA_EXPR(result,BUILD_INIT_CALL(left,child,MAKE_LIST_NODE(right,0),0,0));
            }
        }
        member=MEMBER_W(member,MEMB_NEXT);
    }
    result=JOIN_COMMA_EXPR(result,BUILD_VPTR_INITS(self,input));
    result=JOIN_COMMA_EXPR(result,MAKE_UNARY_NODE(TOK_XOR,MAKE_SYMBOL_NODE(self)));
    return result;
}


extern unsigned int far pascal MAKE_CONDITIONAL_NODE(unsigned int,unsigned int,unsigned int,unsigned int);
extern unsigned int far pascal BUILD_BASE_INITS(unsigned char,unsigned int);
extern unsigned int far pascal BUILD_MEMBER_INITS(unsigned int);
/* BUILD_DEFAULT_CTOR_BODY: the body of the implicit default constructor of class node:
   virtual bases (guarded by the flag parameter hidden; BUILD_VBASE_INITS already adds
   the same guard, so it is tested twice), bases and members by their default
   constructors, then the vptr stores. */
static unsigned int far pascal BUILD_DEFAULT_CTOR_BODY(unsigned int node,unsigned int other)
{
    unsigned int self,hidden;
    register unsigned int result,link;
    link=TYPE_W(other,TYPE_PARAMS);
    self=FIND_NAME_IN_LIST(FORMAL_W(link,FORMAL_NAME),SCOPE_W(CURRENT_SCOPE,SCOPE_NAMES));
    if(CLASS_FLAGS_OF(node)&TAGF_VIRTUAL_BASES)
        hidden=FIND_NAME_IN_LIST(FORMAL_W(FORMAL_W(link,FORMAL_NEXT),FORMAL_NAME),
                       SCOPE_W(CURRENT_SCOPE,SCOPE_NAMES));
    else hidden=0;
    result=BUILD_VBASE_INITS(hidden,0);
    if(result) result=MAKE_CONDITIONAL_NODE(TOK_INLINE,MAKE_SYMBOL_NODE(hidden),
                                  MAKE_INT_CONSTANT(INT_TYPE,0L),result);
    result=JOIN_COMMA_EXPR(result,BUILD_BASE_INITS(0,0));
    result=JOIN_COMMA_EXPR(result,BUILD_MEMBER_INITS(0));
    result=JOIN_COMMA_EXPR(result,BUILD_VPTR_INITS(self,node));
    result=JOIN_COMMA_EXPR(result,MAKE_UNARY_NODE(TOK_XOR,MAKE_SYMBOL_NODE(self)));
    return result;
}


extern unsigned int far pascal BUILD_DESTRUCTOR_BODY(unsigned int,unsigned int,unsigned char,unsigned int);
/* BUILD_IMPLICIT_DESTRUCTOR: the body of the implicit destructor of class type:
   BUILD_DESTRUCTOR_BODY with this and the flags parameter, guarded by this != 0. */
static unsigned int far pascal BUILD_IMPLICIT_DESTRUCTOR(unsigned int type,unsigned int function_type)
{
    unsigned int self,flags;
    register unsigned int node;
    _BX=function_type;
    node=TYPE_W(_BX,TYPE_PARAMS);
    self=FIND_NAME_IN_LIST(FORMAL_W(node,FORMAL_NAME),(SCOPE_W(CURRENT_SCOPE,SCOPE_NAMES)));
    flags=FIND_NAME_IN_LIST(FORMAL_W(FORMAL_W(node,FORMAL_NEXT),FORMAL_NAME),(SCOPE_W(CURRENT_SCOPE,SCOPE_NAMES)));
    return BUILD_DESTRUCTOR_BODY(type,self,1,flags);
}


/* Returns the result of BUILD_ASSIGN_BODY, BUILD_COPY_CTOR_BODY, BUILD_DEFAULT_CTOR_BODY,
   BUILD_IMPLICIT_DESTRUCTOR or REPORT_EXPR_ERROR_PLAIN (CPPFINAL.C uses it). (This note
   named the last three by old numbers 132/133/134 before.) */
extern unsigned int far pascal REPORT_EXPR_ERROR_PLAIN(unsigned int,unsigned int);

/* BUILD_SPECIAL_MEMBER_BODY: the body expression of implicit special member node (see
   the overview). When a needed base or member function is missing or inaccessible the
   error has been reported and an error node is returned. */
unsigned int far pascal BUILD_SPECIAL_MEMBER_BODY(register unsigned int node)
{
    register unsigned int type;

    type=SYM_W(SYM_W(node,SYM_OWNER_CLASS),SYM_TYPE);
    switch(SYM_W(node,SYM_SPECIAL_KIND)) {
    case 0:
        return CHECK_ASSIGN_MEMBERS(type) ? BUILD_ASSIGN_BODY(type,SYM_W(node,SYM_TYPE)) : REPORT_EXPR_ERROR_PLAIN(0,0);
    case 1:
        return CHECK_COPY_CTOR_MEMBERS(type) ? BUILD_COPY_CTOR_BODY(type,SYM_W(node,SYM_TYPE)) : REPORT_EXPR_ERROR_PLAIN(0,0);
    case 2:
        return BUILD_DEFAULT_CTOR_BODY(type,SYM_W(node,SYM_TYPE));
    case 3:
        return BUILD_IMPLICIT_DESTRUCTOR(type,SYM_W(node,SYM_TYPE));
    }
    return 0;
}
