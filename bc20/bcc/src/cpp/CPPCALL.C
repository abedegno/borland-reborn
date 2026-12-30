/* target: ovr074_C18UNIT */
/* opts: -mm -G- -O -Z -p -Y -B -TjNOSMART -Tm2 */
/* Role: C++ expressions: function calls: overloaded call resolution, virtual calls through
   the vtable, operator function calls, member-pointer calls, argument conversion and
   defaults. Entry points: RESOLVE_OVERLOADED_CALL, VIRTUAL_TABLE_ENTRY, LOWER_VIRTUAL_CALL,
   TRY_UNARY_OPERATOR_CALL, TRY_BINARY_OPERATOR_CALL, PREPARE_CALL, CONVERT_ARGUMENT,
   DEFAULT_ARGUMENT. Map of all sources: docs/SOURCE-MAP.md. */
/* Overview: the C++ side of function calls, used by expression analysis (expr/CALLCHK.C
   and the operator checks). A call node has the callee in EXPR_LEFT and a chain of list
   nodes in EXPR_RIGHT (each list node: EXPR_LEFT next, EXPR_RIGHT the argument). For a
   member function the object becomes the first argument, and NODEF_OBJECT on the first
   list node marks that.
   - PREPARE_CALL runs first on every call: it applies operator() to class objects,
     rewrites obj.f(...) and obj.*pf(...) into calls with the object as first argument
     (REWRITE_MEMBER_CALL, LOWER_MEMBER_POINTER_CALL), resolves overloaded names
     (RESOLVE_OVERLOADED_CALL) and converts the object to the function's own class
     (ADJUST_THIS_ARGUMENT).
   - LOWER_VIRTUAL_CALL turns a call of a virtual function through an object that is
     not exactly known into an indirect call through the virtual table
     (VIRTUAL_TABLE_ENTRY).
   - TRY_UNARY_OPERATOR_CALL and TRY_BINARY_OPERATOR_CALL replace an operator applied
     to class operands by a call of the chosen operator function.
   - CONVERT_ARGUMENT converts each argument to its parameter type (classes with
     constructors by address, references bound to objects or to temporaries) and
     DEFAULT_ARGUMENT supplies default arguments.
   The local macros read a field of a record: E an expression node, S a symbol, T a
   type, M a member, A a formal parameter, N a scope; a B in
   the name reads a byte. EXPR_SCOPE_CLASS is the X of X::f. Nodes are built from token
   codes, see CPPCTOR.C. */
#include <dos.h>
#ifdef TC101
/* 1.01's operator calls do not pass the context on. */
#define TRY_UNARY_OPERATOR_CALL(output,operation,context) TRY_UNARY_OPERATOR_CALL(output,operation)
#define TRY_BINARY_OPERATOR_CALL(output,operation,context) TRY_BINARY_OPERATOR_CALL(output,operation)
#endif
#include "CPPCALL.H"
#include "MSG.H"
#include "TOKEN.H"
#include "POOL.H"
#include "SYMCLASS.H"
#include "VERSION.H"
#ifdef TC101
/* 1.01 keeps the class flags and the function flags in a byte. */
#define CLASS_FLAGS_OF(t) FAR_B(TAG_BODY_POOL_SEG,CLASS_BODY(t),TAG_CLASS_FLAGS)
#define FUNC_FLAGS_OF(s) SYM_B(s,SYM_FUNC_FLAGS)
#define MSG_TEMPORARY_FOR_PARAMETER 316     /* Temporary used for a parameter of a call */
#define REGISTER_101 register           /* a variable that only 1.01 keeps in a register */
/* 1.01 takes const and volatile off a class type by going to its record without them. */
#define STRIP_CV_QUALIFIERS(type) T(type,TYPE_TAG_BODY)
#else
#define CLASS_FLAGS_OF(t) TAG_W(CLASS_BODY(t),TAG_CLASS_FLAGS)
#define FUNC_FLAGS_OF(s) SYM_W(s,SYM_FUNC_FLAGS)
#define REGISTER_101
#endif
#define T(n,o) AT_W(TYPE_POOL,(unsigned int)(n)+(o))
#define TB(n,o) AT_B(TYPE_POOL,(unsigned int)(n)+(o))
#define S(n,o) AT_W(SYMBOL_POOL_SEG,(unsigned int)(n)+(o))
#define SB(n,o) AT_B(SYMBOL_POOL_SEG,(unsigned int)(n)+(o))
#define M(n,o) AT_W(MEMBER_SEGMENT,(unsigned int)(n)+(o))
#define A(n,o) AT_W(FORMAL_POOL_SEG,(unsigned int)(n)+(o))
#define E(n,o) AT_W(EXPR_POOL_SEG,(unsigned int)(n)+(o))
#define EB(n,o) AT_B(EXPR_POOL_SEG,(unsigned int)(n)+(o))
#define N(n,o) AT_W(SCOPE_POOL_SEG,(unsigned int)(n)+(o))
#define LOCATION(n) (*(struct SourceLocation far *)MK_FP(EXPR_POOL_SEG,(unsigned int)(n)+20))

/* ADJUST_THIS_ARGUMENT: for a call of a member function with the object as first
   argument, checks that the function is accessible through the object's class
   (MSG_NOT_ACCESSIBLE), converts the object to the class that declares the function
   when it is a derived class (via its address and CONVERT_DERIVED_TO_BASE), and drops
   the object argument for a static member function. type is the object's class (0 or a
   non-class means no object). Calls without an object (direct) are only access-checked
   against CURRENT_CLASS_TYPE. */
static unsigned int near pascal ADJUST_THIS_ARGUMENT(register unsigned int expression,unsigned int type)
{
    unsigned int target;
    unsigned int temporary;
    unsigned char direct;
    unsigned int context;
    register unsigned int callee;
    callee=E(expression,EXPR_LEFT);
    direct=!(EXPR_FLAGS[T(type,TYPE_KIND)]&TAG_KIND) || E(callee,EXPR_OP)!=EOP_SYMBOL ||
        T(E(callee,EXPR_TYPE),TYPE_KIND)!=TK_FUNCTION ||
        ((FUNC_FLAGS_OF(E(callee,EXPR_LEFT))&SYMF_STATIC_MEMBER) && !(EB(E(expression,EXPR_RIGHT),EXPR_NODE_FLAGS)&NODEF_OBJECT)) ||
        !(SB(E(callee,EXPR_LEFT),SYM_FLAGS)&SFLAG_MEMBER);
    context=direct?CURRENT_CLASS_TYPE:E(E(E(expression,EXPR_RIGHT),EXPR_RIGHT),EXPR_TYPE);
    if(E(callee,EXPR_OP)==EOP_SYMBOL && T(E(callee,EXPR_TYPE),TYPE_KIND)==TK_FUNCTION &&
       (SB(E(callee,EXPR_LEFT),SYM_FLAGS)&SFLAG_MEMBER) && !SYMBOL_ACCESSIBLE(E(callee,EXPR_LEFT),context))
        return REPORT_EXPR_ERROR(MSG_NOT_ACCESSIBLE,FORMAT_SYMBOL(E(callee,EXPR_LEFT)),0L,expression);
    if(direct) return expression;
    target=S(S(E(callee,EXPR_LEFT),SYM_OWNER_CLASS),SYM_TYPE);
    if(!TYPES_COMPATIBLE(context,target,1)) {
        temporary=MAKE_ADDRESS_OF(E(E(expression,EXPR_RIGHT),EXPR_RIGHT));
        temporary=CONVERT_DERIVED_TO_BASE(temporary,type,E(callee,EXPR_SCOPE_CLASS),target,0,0);
        E(E(expression,EXPR_RIGHT),EXPR_RIGHT)=MAKE_DEREFERENCE(temporary);
    }
    if((FUNC_FLAGS_OF(E(callee,EXPR_LEFT))&SYMF_STATIC_MEMBER) && (EB(E(expression,EXPR_RIGHT),EXPR_NODE_FLAGS)&NODEF_OBJECT)) {
        temporary=E(expression,EXPR_RIGHT);
        E(expression,EXPR_RIGHT)=E(temporary,EXPR_LEFT);
        E(temporary,EXPR_LEFT)=0;
        FREE_EXPR_TREE(temporary);
    }
    return expression;
}
/* RESOLVE_OVERLOADED_CALL: when the callee names an overloaded function (it has a
   SYM_NEXT_OVERLOAD and is not a conversion function), analyzes every argument and
   picks the overload with SELECT_OVERLOAD; none fitting is MSG_COULD_NOT_FIND_MATCH.
   The argument positions are saved around the analysis so messages still point at
   the source. type is the object's class for member calls. */
unsigned int far pascal RESOLVE_OVERLOADED_CALL(REGISTER_20 unsigned int expression,unsigned int type)
{
    REGISTER_101 unsigned int argument;
    unsigned int selected;
    struct SourceLocation saved;
    unsigned char is_zero;
    register unsigned int callee;
    callee=E(expression,EXPR_LEFT);
    if(E(callee,EXPR_OP)!=EOP_SYMBOL || T(E(callee,EXPR_TYPE),TYPE_KIND)!=TK_FUNCTION ||
       S(E(callee,EXPR_LEFT),SYM_NEXT_OVERLOAD)==0 || S(E(callee,EXPR_LEFT),SYM_FUNC_KIND)==FK_CONVERSION)
        return expression;
    for(argument=E(expression,EXPR_RIGHT);argument;argument=E(argument,EXPR_LEFT)) {
        saved=LOCATION(E(argument,EXPR_RIGHT));
        E(argument,EXPR_RIGHT)=CHECK_NULL_CONSTANT(CONVERT_TO_RVALUE(ANALYZE_EXPRESSION(E(argument,EXPR_RIGHT),0,0)),&is_zero);
        LOCATION(E(argument,EXPR_RIGHT))=saved;
    }
    selected=SELECT_OVERLOAD(expression,E(callee,EXPR_LEFT),0,0);
    if(!selected)
        return REPORT_EXPR_ERROR(MSG_COULD_NOT_FIND_MATCH,FORMAT_CALL_SIGNATURE(expression,type),0L,expression);
    E(callee,EXPR_LEFT)=selected;
    EB(callee,EXPR_NODE_FLAGS)&=~NODEF_ANALYSED;
    E(expression,EXPR_LEFT)=RESOLVE_SYMBOL_REFERENCE(callee,0);
    return expression;
}
/* VIRTUAL_TABLE_ENTRY: *(entry *)(expression->vptr + index), the virtual table entry
   number index of class type, where expression points to the object and vptr is the
   hidden member found by BCC_MEMBER_LOOKUP; the entry type is far for a huge class
   (TAGF_HUGE_CLASS), else near. */
unsigned int far pascal VIRTUAL_TABLE_ENTRY(unsigned int index,REGISTER_20 unsigned int type,unsigned int expression)
{
    REGISTER_101 unsigned int member;
    register unsigned int result;
    member=BCC_MEMBER_LOOKUP(type);
    result=MAKE_BINARY_NODE(TOK_ARROW,expression,MAKE_FIELD_REF_NODE(member));
#ifdef TC101                    /* 1.01 has no huge classes */
    result=MAKE_CAST_NODE(VTABLE_ENTRY_PTR_TYPE,
#else
    result=MAKE_CAST_NODE((CLASS_FLAGS_OF(type)&TAGF_HUGE_CLASS)?FAR_VTABLE_ENTRY_PTR_TYPE:VTABLE_ENTRY_PTR_TYPE,
#endif
        MAKE_BINARY_NODE(TOK_PLUS,result,index));
    result=MAKE_UNARY_NODE(TOK_STAR,result);
    result=ANALYZE_EXPRESSION(result,0,0);
    return result;
}
/* LOWER_VIRTUAL_CALL: if the callee of call node expression is a virtual function
   (SYM_VIRTUAL_INDEX > 0) and the call is not qualified (no X:: and not on an object of
   exactly known class, see REWRITE_MEMBER_CALL), rewrites it as an indirect call: the
   object's address is saved in a temporary (returned through *type), the callee becomes
   the func part of the table entry at index - 1 (SYM_VIRTUAL_INDEX is the entry's byte
   offset plus 1, see TYPE_OFFSET in CLASSDEF.C; near or far member by the function's
   model) and the first argument becomes *temporary. A dynamically dispatched (DDVT)
   function cannot be called this way (MSG_CANNOT_CALL); its SYM_VIRTUAL_INDEX is a
   dispatch id, not a table slot. */
void far pascal LOWER_VIRTUAL_CALL(unsigned int expression,unsigned int far *type)
{
    unsigned int index;
    unsigned int result;
    REGISTER_101 unsigned int pointer_type;
    unsigned int context;
    unsigned int temporary;
    unsigned int member_expression;
    unsigned char far_model;
    register unsigned int callee;
    callee=E(expression,EXPR_LEFT);
    index=0;
    if(!E(callee,EXPR_SCOPE_CLASS) && T(S(E(callee,EXPR_LEFT),SYM_TYPE),TYPE_KIND)==TK_FUNCTION) {
#ifndef TC101
        if(FUNC_FLAGS_OF(E(callee,EXPR_LEFT))&SYMF_DDVT)
            REPORT_DIAGNOSTIC(MSG_CANNOT_CALL,FORMAT_SYMBOL(E(callee,EXPR_LEFT)),0L);
        else
#endif
            index=S(E(callee,EXPR_LEFT),SYM_VIRTUAL_INDEX);
    }
    if(index>0) {
        pointer_type=E(callee,EXPR_TYPE);
        if(!(EXPR_FLAGS[T(pointer_type,TYPE_KIND)]&POINTER_KIND)) {
            far_model=(TB(pointer_type,TYPE_FUNC_FLAGS)&FUNCF_FAR)!=0;
            pointer_type=MAKE_POINTER_TYPE(pointer_type,0,0);
        } else
            far_model=T(pointer_type,TYPE_KIND)==TK_FAR_PTR;
        E(E(expression,EXPR_RIGHT),EXPR_RIGHT)=CONVERT_TO_RVALUE(ANALYZE_EXPRESSION(E(E(expression,EXPR_RIGHT),EXPR_RIGHT),0,0));
        context=E(E(E(expression,EXPR_RIGHT),EXPR_RIGHT),EXPR_TYPE);
        FREE_EXPR_NODE(callee);
        temporary=MAKE_ADDRESS_OF(E(E(expression,EXPR_RIGHT),EXPR_RIGHT));
        SAVE_EXPR_IN_TEMP(&temporary,type);
        temporary=ANALYZE_EXPRESSION(temporary,0,0);
        result=VIRTUAL_TABLE_ENTRY(MAKE_INT_CONSTANT(INT_TYPE,(long)(index-1)),context,
            COPY_EXPR_TREE(temporary));
        member_expression=MAKE_BINARY_NODE(TOK_DOT,result,
            MAKE_FIELD_REF_NODE(far_model?VTABLE_FAR_FUNC_MEMBER:VTABLE_NEAR_FUNC_MEMBER));
        member_expression=MAKE_UNARY_NODE(TOK_STAR,MAKE_CAST_NODE(pointer_type,member_expression));
        E(E(expression,EXPR_RIGHT),EXPR_RIGHT)=MAKE_DEREFERENCE(ANALYZE_EXPRESSION(temporary,0,0));
        E(expression,EXPR_LEFT)=DECAY_TO_POINTER(ANALYZE_EXPRESSION(member_expression,pointer_type,0));
    }
}
/* CHECK_CONST_THIS: calling member function symbol on a const object expression:
   unless the function is const (or a constructor or destructor) warns
   MSG_NON_CONST_FUNCTION; the object's type then loses its cv qualifiers so the call
   can go on. */
static void near pascal CHECK_CONST_THIS(register unsigned int symbol,register unsigned int expression)
{
    if((TB(E(expression,EXPR_TYPE),TYPE_ATTRS)&TYPEF_CONST) && !(TB(S(symbol,SYM_TYPE),TYPE_ATTRS)&TYPEF_CONST)) {
        if(S(symbol,SYM_FUNC_KIND)!=FK_CONSTRUCTOR && S(symbol,SYM_FUNC_KIND)!=FK_DESTRUCTOR)
            REPORT_DIAGNOSTIC_AT(MSG_NON_CONST_FUNCTION,FORMAT_SYMBOL(symbol),0L,E(expression,EXPR_SRC_LINE),E(expression,EXPR_SRC_WORD3));
        E(expression,EXPR_TYPE)=STRIP_CV_QUALIFIERS(E(expression,EXPR_TYPE));
    }
}
/* TRY_UNARY_OPERATOR_CALL: *output is a unary operator node (NODEF_OPERATOR set by
   MAKE_UNARY_NODE) whose operand is a class object. Looks for operatorX both as a
   member of the class and as a global function (the operator's name comes from
   OPERATOR_TOKENS and TOKEN_NAMES) and lets SELECT_OVERLOAD choose. On success replaces
   *output with the checked call and returns 1; returns 0 to let the caller apply the
   built-in operator. operation and context are passed on to SELECT_OVERLOAD and
   CHECK_CALL_ARGUMENTS. */
unsigned char far pascal TRY_UNARY_OPERATOR_CALL(unsigned int far *output,unsigned int operation,unsigned int context)
{
    unsigned int wrapper;
    unsigned int symbol;
    unsigned int name;
    unsigned char is_zero;
    unsigned int type;
    unsigned int member;
    unsigned int candidate;
    register unsigned int node;
    register unsigned int result;
    node=*output;
    type=E(E(node,EXPR_LEFT),EXPR_TYPE);
    if(!(EB(node,EXPR_NODE_FLAGS)&NODEF_OPERATOR) || !(EXPR_FLAGS[T(type,TYPE_KIND)]&TAG_KIND))
        return 0;
    E(node,EXPR_LEFT)=CHECK_NULL_CONSTANT(E(node,EXPR_LEFT),&is_zero);
    wrapper=MAKE_LIST_NODE(E(node,EXPR_LEFT),0);
    EB(wrapper,EXPR_NODE_FLAGS)|=NODEF_OBJECT;
    LOCATION(wrapper)=LOCATION(node);
    name=TOKEN_NAMES[OPERATOR_TOKENS[E(node,EXPR_OP)]];
    member=type==0?0:FIND_MEMBER_REPORT(name,type);
    candidate=member==0?0:M(member,MEMB_VALUE);
    result=MAKE_BINARY_NODE(TOK_LPAREN,0,wrapper);
    LOCATION(result)=LOCATION(node);
    symbol=SELECT_OVERLOAD(result,LOOKUP_NAME(name),candidate,operation);
    if(!symbol) {
        FREE_EXPR_NODE(wrapper);
        FREE_EXPR_NODE(result);
        return 0;
    }
    E(result,EXPR_LEFT)=RESOLVE_SYMBOL_REFERENCE(MAKE_SYMBOL_NODE(symbol),0);
    LOCATION(E(result,EXPR_LEFT))=LOCATION(node);
    if(SB(symbol,SYM_FLAGS)&SFLAG_MEMBER)
        CHECK_CONST_THIS(symbol,E(wrapper,EXPR_RIGHT));
    result=ADJUST_THIS_ARGUMENT(result,type);
    FREE_EXPR_NODE(node);
#ifdef TC101
    *output=CHECK_CALL_ARGUMENTS(result,0);
#else
    *output=CHECK_CALL_ARGUMENTS(result,context);
#endif
    return 1;
}
/* TRY_BINARY_OPERATOR_CALL: the same for a binary operator where either operand is a
   class object. EOP_INIT is initialization (T x = y; CHECK_INITIALIZATION in
   EXPRDISP.C) and is used by CHECK_CPP_INITIALIZATION to get a constructor call; for a
   class with virtual bases the hidden 0 argument is then inserted after the object, as
   BUILD_CONSTRUCTOR_CALL does. On failure all the list nodes built are freed. */
unsigned char far pascal TRY_BINARY_OPERATOR_CALL(unsigned int far *output,unsigned int operation,unsigned int context)
{
    unsigned int type;
    unsigned int symbol;
    unsigned char is_zero;
    unsigned char assignment;
    unsigned int result;
    unsigned int name;
    unsigned int member;
    unsigned int candidate;
    unsigned int previous;
    register unsigned int node;
    register unsigned int arguments;
    node=*output;
    type=E(E(node,EXPR_LEFT),EXPR_TYPE);
    if(!(EB(node,EXPR_NODE_FLAGS)&NODEF_OPERATOR) ||
       (!(EXPR_FLAGS[T(type,TYPE_KIND)]&TAG_KIND) &&
        !(EXPR_FLAGS[T(E(E(node,EXPR_RIGHT),EXPR_TYPE),TYPE_KIND)]&TAG_KIND)))
        return 0;
    E(node,EXPR_LEFT)=CHECK_NULL_CONSTANT(E(node,EXPR_LEFT),&is_zero);
    E(node,EXPR_RIGHT)=CHECK_NULL_CONSTANT(E(node,EXPR_RIGHT),&is_zero);
    arguments=MAKE_LIST_NODE(E(node,EXPR_RIGHT),0);
    assignment=0;
    if(E(node,EXPR_OP)==EOP_INIT && (EXPR_FLAGS[T(type,TYPE_KIND)]&TAG_KIND))
        assignment=(CLASS_FLAGS_OF(type)&TAGF_VIRTUAL_BASES)!=0;
    if(!(EXPR_FLAGS[T(type,TYPE_KIND)]&TAG_KIND))
        type=0;
    if(assignment)
        arguments=MAKE_LIST_NODE(MAKE_INT_CONSTANT(INT_TYPE,0L),arguments);
    arguments=MAKE_LIST_NODE(E(node,EXPR_LEFT),arguments);
    EB(arguments,EXPR_NODE_FLAGS)|=NODEF_OBJECT;
    name=TOKEN_NAMES[OPERATOR_TOKENS[E(node,EXPR_OP)]];
    member=type==0?0:FIND_MEMBER_REPORT(name,type);
    candidate=member==0?0:M(member,MEMB_VALUE);
    result=MAKE_BINARY_NODE(TOK_LPAREN,0,arguments);
    LOCATION(result)=LOCATION(node);
    symbol=SELECT_OVERLOAD(result,LOOKUP_NAME(name),candidate,operation);
    if(!symbol) {
        if(assignment)
            FREE_EXPR_NODE(E(E(arguments,EXPR_LEFT),EXPR_RIGHT));
        while(arguments) {
            previous=arguments;
            arguments=E(arguments,EXPR_LEFT);
            FREE_EXPR_NODE(previous);
        }
        FREE_EXPR_NODE(result);
        return 0;
    }
    E(result,EXPR_LEFT)=RESOLVE_SYMBOL_REFERENCE(MAKE_SYMBOL_NODE(symbol),0);
    LOCATION(E(result,EXPR_LEFT))=LOCATION(node);
    if(SB(symbol,SYM_FLAGS)&SFLAG_MEMBER)
        CHECK_CONST_THIS(symbol,E(arguments,EXPR_RIGHT));
    result=ADJUST_THIS_ARGUMENT(result,type);
    FREE_EXPR_NODE(node);
#ifdef TC101
    *output=CHECK_CALL_ARGUMENTS(result,0);
#else
    *output=CHECK_CALL_ARGUMENTS(result,context);
#endif
    return 1;
}
/* LOWER_MEMBER_POINTER_CALL: (object.*pmf)(args). *left is the member pointer value,
   *right the object, *sequence collects side effects to run first. The member pointer
   is kept in a temporary; with p = (char *)&object + pmf.delta the function is
   pmf.vindex ? (*(vtable **)(p + pmf.offset))[pmf.vindex - 1] : pmf.func (near or far
   parts by the function's model and by TAGF_HUGE_CLASS), and the object becomes *(class
   *)p. */
static void near pascal LOWER_MEMBER_POINTER_CALL(unsigned int far *left,unsigned int far *right,unsigned int far *sequence)
{
    unsigned int original_type;
    unsigned int saved;
    unsigned int left_pointer;
    unsigned int right_pointer;
    unsigned int offset;
    unsigned int dispatch;
    unsigned char far_model;
#ifndef TC101                   /* 1.01 has no huge classes */
    unsigned char wide;
#define ENTRY_POINTER_KIND (wide?0x0F:0x0D)
#else
#define ENTRY_POINTER_KIND 0
#endif
    register unsigned int work;
    register unsigned int address;
    original_type=E(*left,EXPR_TYPE);
    far_model=(TB(T(original_type,TYPE_TARGET),TYPE_FUNC_FLAGS)&FUNCF_FAR)!=0;
#ifndef TC101
    wide=(CLASS_FLAGS_OF(E(*right,EXPR_TYPE))&TAGF_HUGE_CLASS)!=0;
#else
#define wide 0
#endif
    E(*left,EXPR_TYPE)=MEMBER_PTR_CLASS_TYPE;
    EB(*left,EXPR_NODE_FLAGS)|=NODEF_ANALYSED;
    SAVE_EXPR_IN_TEMP(left,&saved);
    *sequence=ANALYZE_EXPRESSION(JOIN_COMMA_EXPR(*sequence,saved),0,0);
    left_pointer=MAKE_CAST_NODE(CHAR_POINTER_TYPE,MAKE_UNARY_NODE(TOK_XOR,*right));
    work=MAKE_BINARY_NODE(TOK_DOT,COPY_EXPR_TREE(*left),MAKE_FIELD_REF_NODE(MEMBER_PTR_DELTA_MEMBER));
    left_pointer=MAKE_BINARY_NODE(TOK_PLUS,left_pointer,work);
    offset=MAKE_BINARY_NODE(TOK_DOT,COPY_EXPR_TREE(*left),MAKE_FIELD_REF_NODE(MEMBER_PTR_VINDEX_MEMBER));
    work=MAKE_BINARY_NODE(TOK_DOT,COPY_EXPR_TREE(*left),MAKE_FIELD_REF_NODE(MEMBER_PTR_OFFSET_MEMBER));
    right_pointer=MAKE_BINARY_NODE(TOK_PLUS,COPY_EXPR_TREE(left_pointer),work);
    right_pointer=MAKE_CAST_NODE(MAKE_POINTER_TYPE(wide?FAR_CHAR_POINTER_TYPE:TYPE_LOCAL,0,0),right_pointer);
    address=MAKE_UNARY_NODE(TOK_STAR,right_pointer);
    work=MAKE_BINARY_NODE(TOK_MINUS,COPY_EXPR_TREE(offset),MAKE_INT_CONSTANT(INT_TYPE,1L));
    address=MAKE_BINARY_NODE(TOK_PLUS,address,work);
    address=MAKE_CAST_NODE(MAKE_POINTER_TYPE(far_model?INT_FAR_FUNC_PTR_TYPE:INT_NEAR_FUNC_PTR_TYPE,ENTRY_POINTER_KIND,0),address);
    address=MAKE_UNARY_NODE(TOK_STAR,address);
    dispatch=MAKE_BINARY_NODE(TOK_DOT,*left,MAKE_FIELD_REF_NODE(far_model?MEMBER_PTR_FAR_FUNC_MEMBER:MEMBER_PTR_NEAR_FUNC_MEMBER));
    *left=MAKE_CAST_NODE(MAKE_POINTER_TYPE(T(original_type,TYPE_TARGET),0,0),
        MAKE_CONDITIONAL_NODE(TOK_QUESTION,offset,address,dispatch));
    *left=ANALYZE_EXPRESSION(*left,0,0);
    work=MAKE_CAST_NODE(MAKE_POINTER_TYPE(E(*right,EXPR_TYPE),0,0),left_pointer);
    work=MAKE_UNARY_NODE(TOK_STAR,work);
    *right=ANALYZE_EXPRESSION(work,0,0);
}
#undef ENTRY_POINTER_KIND
#ifdef TC101
#undef wide
#endif
/* REWRITE_MEMBER_CALL: the callee of call node expression is object.f or object.*pmf.
   Makes f the callee and puts the object in front of the argument list (NODEF_OBJECT).
   When the object is a variable of exactly the function's class, the callee is marked
   qualified (EXPR_SCOPE_CLASS), so the call is not made virtual. An explicit destructor
   call with no arguments gets the flags argument 2. *type gets the object's type,
   *sequence any side effects to evaluate first. */
static void near pascal REWRITE_MEMBER_CALL(register unsigned int expression,unsigned int far *sequence,unsigned int far *type)
{
    unsigned int callee;
    unsigned int target;
    unsigned char special;
    *sequence=0;
    callee=ANALYZE_EXPRESSION(E(E(expression,EXPR_LEFT),EXPR_LEFT),0,0);
    special=E(E(expression,EXPR_LEFT),EXPR_OP)==EOP_DOT_STAR;
    target=E(E(expression,EXPR_LEFT),EXPR_RIGHT);
    if(!special && E(target,EXPR_OP)==EOP_SYMBOL) {
        if(E(callee,EXPR_OP)==EOP_SYMBOL && !E(target,EXPR_SCOPE_CLASS) &&
           S(E(callee,EXPR_LEFT),SYM_TYPE)==S(S(E(target,EXPR_LEFT),SYM_OWNER_CLASS),SYM_TYPE))
            E(target,EXPR_SCOPE_CLASS)=S(E(callee,EXPR_LEFT),SYM_TYPE);
        if(S(E(target,EXPR_LEFT),SYM_FUNC_KIND)==FK_CONSTRUCTOR || S(E(target,EXPR_LEFT),SYM_FUNC_KIND)==FK_DESTRUCTOR)
            E(callee,EXPR_TYPE)=STRIP_CV_QUALIFIERS(E(callee,EXPR_TYPE));
    }
    *type=E(callee,EXPR_TYPE);
    FREE_EXPR_NODE(E(expression,EXPR_LEFT));
    if(special)
        LOWER_MEMBER_POINTER_CALL(&target,&callee,sequence);
    else if(S(E(target,EXPR_LEFT),SYM_FUNC_KIND)==FK_DESTRUCTOR && !E(expression,EXPR_RIGHT))
        E(expression,EXPR_RIGHT)=MAKE_LIST_NODE(MAKE_INT_CONSTANT(INT_TYPE,2L),0);
    E(expression,EXPR_LEFT)=ANALYZE_EXPRESSION(target,0,0);
    E(expression,EXPR_RIGHT)=MAKE_LIST_NODE(callee,E(expression,EXPR_RIGHT));
    EB(E(expression,EXPR_RIGHT),EXPR_NODE_FLAGS)|=NODEF_OBJECT;
}
/* FIND_CALL_OPERATOR: object(args) on a class object: if the class has operator()
   (named TOKEN_NAMES[TOK_LPAREN]), the callee becomes object.operator(). */
static unsigned int near pascal FIND_CALL_OPERATOR(register unsigned int expression)
{
    register unsigned int member;
    member=FIND_MEMBER_REPORT(TOKEN_NAMES[TOK_LPAREN],E(expression,EXPR_TYPE));
    if(member) {
        expression=ANALYZE_EXPRESSION(MAKE_BINARY_NODE(TOK_DOT,expression,MAKE_FIELD_REF_NODE(member)),0,0);
        LOCATION(expression)=LOCATION(E(expression,EXPR_LEFT));
    }
    return expression;
}
/* PREPARE_CALL: first step of analyzing call node expression (see the overview).
   Reports calls of main (MSG_CANNOT_CALL_MAIN_FROM) and of a member function without
   an object (MSG_USE_CALL). *sequence gets side effects that must run before the call
   (from member pointer calls), or 0. Returns the call node. */
unsigned int far pascal PREPARE_CALL(REGISTER_20 unsigned int expression,unsigned int far *sequence)
{
    unsigned int type;
    REGISTER_101 unsigned int callee;
    *sequence=0;
    type=0;
    E(expression,EXPR_LEFT)=DEREF_REFERENCE_EXPR(E(expression,EXPR_LEFT));
    if(EXPR_FLAGS[T(E(E(expression,EXPR_LEFT),EXPR_TYPE),TYPE_KIND)]&TAG_KIND)
        E(expression,EXPR_LEFT)=FIND_CALL_OPERATOR(E(expression,EXPR_LEFT));
    callee=E(expression,EXPR_LEFT);
    if(E(callee,EXPR_OP)==EOP_SYMBOL && S(E(callee,EXPR_LEFT),SYM_NAME)==MAIN_SYMBOL)
        REPORT_CURRENT_TOKEN(MSG_CANNOT_CALL_MAIN_FROM);
    if((E(callee,EXPR_OP)==EOP_DOT || E(callee,EXPR_OP)==EOP_DOT_STAR) &&
       (T(E(E(callee,EXPR_RIGHT),EXPR_TYPE),TYPE_KIND)==TK_FUNCTION ||
        ((EXPR_FLAGS[T(E(E(callee,EXPR_RIGHT),EXPR_TYPE),TYPE_KIND)]&POINTER_KIND) &&
         T(T(E(E(callee,EXPR_RIGHT),EXPR_TYPE),TYPE_TARGET),TYPE_KIND)==TK_FUNCTION)) && E(E(callee,EXPR_RIGHT),EXPR_OP)!=EOP_MEMBER)
        REWRITE_MEMBER_CALL(expression,sequence,&type);
    else if(T(E(callee,EXPR_TYPE),TYPE_KIND)==TK_FUNCTION && T(E(callee,EXPR_TYPE),TYPE_MEMBER_CLASS))
        return REPORT_EXPR_ERROR(MSG_USE_CALL,(E(callee,EXPR_OP)==EOP_SYMBOL?
            FORMAT_CALL_SIGNATURE(expression,T(E(callee,EXPR_TYPE),TYPE_MEMBER_CLASS)):(char far *)STR_A_MEMBER_FUNCTION),0L,expression);
    expression=RESOLVE_OVERLOADED_CALL(expression,type);
    expression=ADJUST_THIS_ARGUMENT(expression,type);
    return expression;
}
/* CONVERT_ARGUMENT: converts argument expression for parameter formal of function
   symbol (position counts from 1, for messages). Cases:
   - pointer-to-function parameter and a function name or address: used as is;
   - class with constructors by value: the object is passed by address; a named
     object (or an lvalue for a const parameter) is passed itself, anything else is
     copied into a local temporary whose destructor is registered on the scope;
   - reference parameter: bound to the object when the types fit, else a temporary of
     the referred type is initialized and bound (MSG_TEMPORARY_USED when the reference
     is not to const); a type that cannot be converted is an argument mismatch;
   - anything else: an ordinary conversion, with a warning when an enum parameter
     gets another type (MSG_ASSIGNING). */
unsigned int far pascal CONVERT_ARGUMENT(unsigned int expression,unsigned int formal,unsigned int symbol,int position)
{
    unsigned int pointer_type;
    unsigned int temporary;
    unsigned char constant;
    struct SourceLocation saved;
    register unsigned int type;
    type=A(formal,FORMAL_TYPE);
    saved=LOCATION(expression);
    if((EXPR_FLAGS[T(type,TYPE_KIND)]&POINTER_KIND) && T(T(type,TYPE_TARGET),TYPE_KIND)==TK_FUNCTION &&
       (E(expression,EXPR_OP)==EOP_SYMBOL || E(expression,EXPR_OP)==EOP_ADDR)) {
        EB(expression,EXPR_NODE_FLAGS)&=~NODEF_ANALYSED;
        goto converted;
    }
    if((EXPR_FLAGS[T(type,TYPE_KIND)]&TAG_KIND) && (TB(type,TYPE_ATTRS)&TYPEF_CTOR)) {
        expression=CONVERT_TO_RVALUE(ANALYZE_EXPRESSION(expression,type,0));
        LOCATION(expression)=saved;
        if(TB(type,TYPE_ATTRS)&TYPEF_CONST)
            expression=REWRITE_FOR_REFERENCE_BIND(expression);
#ifndef TC101
        if(TYPES_COMPATIBLE(E(expression,EXPR_TYPE),type,2) &&
           (IS_NAMED_OBJECT_EXPR(expression) || (IS_LVALUE(expression) && (TB(type,TYPE_ATTRS)&TYPEF_CONST))))
#else
        if(IS_NAMED_OBJECT_EXPR(expression) || (IS_LVALUE(expression) && (TB(type,TYPE_ATTRS)&TYPEF_CONST)))
#endif
            expression=MAKE_ADDRESS_OF(expression);
        else {
            temporary=CREATE_LOCAL_TEMP(type);
            N(CURRENT_SCOPE,SCOPE_TEMPS)=REGISTER_TEMP_DESTRUCTOR(MAKE_SYMBOL_NODE(temporary),type,N(CURRENT_SCOPE,SCOPE_TEMPS));
            expression=MAKE_BINARY_NODE(TOK_LBRACE,MAKE_SYMBOL_NODE(temporary),expression);
            LOCATION(expression)=LOCATION(E(expression,EXPR_RIGHT));
            expression=ANALYZE_EXPRESSION(JOIN_COMMA_EXPR(expression,
                MAKE_UNARY_NODE(TOK_XOR,MAKE_SYMBOL_NODE(temporary))),type,0);
        }
        type=MAKE_POINTER_TYPE(type,0,0);
        goto converted;
    }
    if((EXPR_FLAGS[T(type,TYPE_KIND)]&POINTER_KIND) && (TB(type,TYPE_ATTRS)&TYPEF_REFERENCE)) {
#ifdef TC101
        expression=CONVERT_TO_RVALUE(ANALYZE_EXPRESSION(expression,type,0));
#else
        expression=DEREF_REFERENCE_EXPR(ANALYZE_EXPRESSION(expression,type,0));
#endif
        if(FIND_USER_CONVERSION(type,E(expression,EXPR_TYPE),1,0,0))
            expression=CONVERT_EXPR_TO_TYPE(type,expression,0);
        LOCATION(expression)=saved;
        expression=REWRITE_FOR_REFERENCE_BIND(expression);
        if(!IS_ASSIGNABLE_TYPE(type,E(expression,EXPR_TYPE),0)) {
#ifdef TC101
            expression=CONVERT_TO_RVALUE(expression);
#else
            expression=DEREF_REFERENCE_EXPR(expression);
#endif
            constant=IS_LVALUE(expression);
            pointer_type=MAKE_POINTER_TYPE(E(expression,EXPR_TYPE),0,1);
            if((constant || IS_NAMED_OBJECT_EXPR(expression)) && !IS_BIT_FIELD_NODE(expression) &&
               IS_ASSIGNABLE_TYPE(type,pointer_type,0)) {
                expression=MAKE_ADDRESS_OF(expression);
                E(expression,EXPR_TYPE)=pointer_type;
                goto converted;
            }
#ifdef TC101
            if(constant && !IS_LINK_TIME_CONSTANT(expression) && !(TB(T(type,TYPE_TARGET),TYPE_ATTRS)&TYPEF_CONST))
                REPORT_ARGUMENT_MISMATCH(expression,formal,symbol,position,MSG_TEMPORARY_FOR_PARAMETER);
            if(CANNOT_CONVERT_TYPES(T(type,TYPE_TARGET),E(expression,EXPR_TYPE))) {
#else
            if(constant && !IS_LINK_TIME_CONSTANT(expression) && !(TB(T(type,TYPE_TARGET),TYPE_ATTRS)&TYPEF_CONST)) {
                REPORT_DIAGNOSTIC(MSG_TEMPORARY_USED,(char far *)FORMAT_TYPE(type),0L);
                E(expression,EXPR_TYPE)=STRIP_CV_QUALIFIERS(E(expression,EXPR_TYPE));
            }
            if(CANNOT_CONVERT_TYPES(T(type,TYPE_TARGET),E(expression,EXPR_TYPE)) ||
               (T(E(expression,EXPR_TYPE),TYPE_KIND)==TK_ARRAY && T(T(type,TYPE_TARGET),TYPE_KIND)==TK_ARRAY &&
                !IS_ASSIGNABLE_TYPE(type,pointer_type,0))) {
#endif
                REPORT_ARGUMENT_MISMATCH(expression,formal,symbol,position,MSG_TYPE_MISMATCH_77);
                return REPORT_EXPR_ERROR_PLAIN(0,expression);
            }
#ifdef TC101
            if(IS_BASE_CLASS(T(type,TYPE_TARGET),E(expression,EXPR_TYPE),1))
                temporary=CREATE_LOCAL_TEMP(E(expression,EXPR_TYPE));
            else
                temporary=CREATE_LOCAL_TEMP(T(type,TYPE_TARGET));
#else
            if(IS_BASE_CLASS(T(type,TYPE_TARGET),E(expression,EXPR_TYPE),1)) {
                temporary=CREATE_LOCAL_TEMP(E(expression,EXPR_TYPE));
                E(expression,EXPR_TYPE)=STRIP_CV_QUALIFIERS(E(expression,EXPR_TYPE));
            } else
                temporary=CREATE_LOCAL_TEMP(T(type,TYPE_TARGET));
#endif
            N(CURRENT_SCOPE,SCOPE_TEMPS)=REGISTER_TEMP_DESTRUCTOR(MAKE_SYMBOL_NODE(temporary),S(temporary,SYM_TYPE),N(CURRENT_SCOPE,SCOPE_TEMPS));
            expression=MAKE_BINARY_NODE(TOK_LBRACE,MAKE_SYMBOL_NODE(temporary),expression);
            LOCATION(expression)=LOCATION(E(expression,EXPR_RIGHT));
            expression=ANALYZE_EXPRESSION(JOIN_COMMA_EXPR(expression,
                MAKE_UNARY_NODE(TOK_XOR,MAKE_SYMBOL_NODE(temporary))),type,0);
            E(expression,EXPR_TYPE)=type;
        }
    }
converted:
    if(!((EXPR_FLAGS[T(type,TYPE_KIND)]&POINTER_KIND) && (TB(type,TYPE_ATTRS)&TYPEF_REFERENCE))) {
        expression=CONVERT_TO_RVALUE(ANALYZE_EXPRESSION(expression,type,0));
        LOCATION(expression)=saved;
    }
    if(T(E(expression,EXPR_TYPE),TYPE_KIND)==TK_VOID)
        return REPORT_EXPR_ERROR_PLAIN(MSG_VALUE_TYPE_VOID_NOT,expression);
    expression=NULL_CONSTANT_TO_POINTER(type,expression);
    if((EXPR_FLAGS[T(type,TYPE_KIND)]&TAG_KIND) ||
       (EXPR_FLAGS[T(E(expression,EXPR_TYPE),TYPE_KIND)]&TAG_KIND) ||
       IS_ASSIGNABLE_TYPE(type,E(expression,EXPR_TYPE),0)) {
        if(T(type,TYPE_KIND)==TK_ENUM && !TYPES_COMPATIBLE(type,E(expression,EXPR_TYPE),1))
#ifdef TC101
            REPORT_DIAGNOSTIC_AT(MSG_ASSIGNING,(char far *)FORMAT_TYPE(type),FORMAT_TYPE(E(expression,EXPR_TYPE)),E(expression,EXPR_SRC_LINE),0);
#else
            REPORT_DIAGNOSTIC_AT(MSG_ASSIGNING,(char far *)FORMAT_TYPE(E(expression,EXPR_TYPE)),FORMAT_TYPE(type),E(expression,EXPR_SRC_LINE),0);
#endif
        return CONVERT_EXPR_TO_TYPE(type,NODE_ENUM_TO_INT(expression),0);
    }
    REPORT_ARGUMENT_MISMATCH(expression,formal,symbol,position,MSG_TYPE_MISMATCH_77);
    return REPORT_EXPR_ERROR_PLAIN(0,expression);
}
/* DEFAULT_ARGUMENT: a list node holding a fresh copy of formal's default argument,
   or 0 when it has none. */
unsigned int far pascal DEFAULT_ARGUMENT(register unsigned int formal)
{
    if(formal && A(formal,FORMAL_DEFAULT_ARG))
        return MAKE_LIST_NODE(UNPACK_EXPR_TREE(A(formal,FORMAL_DEFAULT_ARG)),0);
    return 0;
}
