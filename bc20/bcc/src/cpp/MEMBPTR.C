/* target: ovr079_C23UNIT */
/* opts: -mm -G- -O -Z -p -Y -B -TjNOSMART -Tm2 */
/* Role: C++ expressions: builds pointer-to-member values (&X::m) and initialized temporary
   objects. Entry points: MAKE_MEMBER_POINTER, MAKE_INITIALIZED_TEMP. Map of all sources:
   docs/SOURCE-MAP.md. */
#include <dos.h>
#include "MEMBPTR.H"
#include "MSG.H"
#include "POOL.H"
#include "IDE.H"
#define E(n,o) AT_W(EXPR_POOL_SEG,(unsigned int)(n)+(o))
#define EB(n,o) AT_B(EXPR_POOL_SEG,(unsigned int)(n)+(o))
#define T(n,o) AT_W(TYPE_POOL,(unsigned int)(n)+(o))
#define TB(n,o) AT_B(TYPE_POOL,(unsigned int)(n)+(o))
#define S(n,o) AT_W(SYMBOL_POOL_SEG,(unsigned int)(n)+(o))
#define M(n,o) AT_W(MEMBER_SEGMENT,(unsigned int)(n)+(o))

/* Overview: two small helpers of the unary & operator (expr/UNARYOP.C).
   MAKE_MEMBER_POINTER turns &X::f, the address of a member function, into a
   pointer-to-member constant: an expression node with EOP_MEMBER_PTR whose type is a
   pointer with mode TO_MEMBER, whose EXPR_LEFT is the offset of the base class X inside
   the function's own class, whose EXPR_RIGHT is, for a virtual function, the offset of
   the class's virtual table pointer member (found by BCC_MEMBER_LOOKUP) and 0
   otherwise, and whose EXPR_SCOPE_CLASS is the function symbol. MAKE_INITIALIZED_TEMP
   handles & applied to a value that must first be put in a temporary object: it creates
   the temporary symbol and, when code is still being generated or the temporary is at
   file scope, queues its initializer on PENDING_INIT_LIST (6-byte records in
   INIT_RECORD_POOL_SEG: next, symbol, packed initializer tree), whose values
   FLUSH_PENDING_INITIALIZERS in CPPFINAL.C writes out as the temporaries' initial data.
   The local macros E, T, S and M read a field of an expression node, a type, a symbol
   and a member. */

/* MAKE_MEMBER_POINTER: expression is an & node over a symbol node of a function. When
   the function belongs to a class (its type has a member class) and fresh is 0, checks
   access from CURRENT_CLASS_TYPE (MSG_NOT_ACCESSIBLE) and that the name was qualified
   (EXPR_SCOPE_CLASS; else MSG_USE_TAKE_ADDRESS), then frees both nodes and returns a
   new member-pointer constant. In C mode, for a non-member function, or with fresh set,
   it returns the & node unchanged. In C++ the function symbol is always passed to
   QUEUE_DEFERRED_SYMBOL, which queues an inline function for an out-of-line copy at the
   end of the file, since its address is now taken. EXPR_LEFT of the result comes from
   GET_BASE_OFFSET(qualifying class, function's class). */
unsigned int far pascal MAKE_MEMBER_POINTER(unsigned int expression,unsigned char fresh)
{
    unsigned int member;
    unsigned int symbol;
    unsigned int type;
    register unsigned int result;
    register unsigned int child;
    if(!CPP_MODE)
        return expression;
    child=E(expression,EXPR_LEFT);
    symbol=E(child,EXPR_LEFT);
    if(COMPILING && CPP_MODE)
        QUEUE_DEFERRED_SYMBOL(symbol);
    if(fresh || !T(E(child,EXPR_TYPE),TYPE_MEMBER_CLASS))
        return expression;
    NOT_IN_DEBUGGER(MSG_NO_TEMPORARIES)
    if(!SYMBOL_ACCESSIBLE(symbol,CURRENT_CLASS_TYPE))
        return REPORT_EXPR_ERROR(MSG_NOT_ACCESSIBLE,FORMAT_SYMBOL(symbol),0L,expression);
    if(!E(child,EXPR_SCOPE_CLASS))
        return REPORT_EXPR_ERROR_PLAIN(MSG_USE_TAKE_ADDRESS,expression);
    result=ALLOC_EXPR_NODE();
    E(result,EXPR_OP)=EOP_MEMBER_PTR;
    E(result,EXPR_TYPE)=MAKE_POINTER_TYPE(E(child,EXPR_TYPE),TK_NEAR_PTR,0);
    TB(E(result,EXPR_TYPE),TYPE_PTR_MODE)=TO_MEMBER;
    E(result,EXPR_SCOPE_CLASS)=symbol;
    type=S(S(symbol,SYM_OWNER_CLASS),SYM_TYPE);
    E(result,EXPR_LEFT)=GET_BASE_OFFSET(E(child,EXPR_SCOPE_CLASS),type);
    if(S(symbol,SYM_VIRTUAL_INDEX)) {
        member=BCC_MEMBER_LOOKUP(type);
        E(result,EXPR_RIGHT)=M(member,MEMB_VALUE);
    } else
        E(result,EXPR_RIGHT)=0;
    EB(result,EXPR_NODE_FLAGS)|=NODEF_ANALYSED;
    FREE_EXPR_NODE(expression);
    FREE_EXPR_NODE(child);
    return result;
}

/* MAKE_INITIALIZED_TEMP: creates a temporary symbol of the expression's type and
   returns an analyzed symbol node for it, consuming the expression. When code
   generation is still on (NO_ERRORS_YET, cleared after errors) or we are at global
   scope, the expression is first wrapped in a list node, packed and queued with the
   symbol on PENDING_INIT_LIST as the temporary's initializer. */
unsigned int far pascal MAKE_INITIALIZED_TEMP(register unsigned int expression)
{
    unsigned int symbol;
#ifdef TC101
    register unsigned int record;
#else
    unsigned int record;
#endif
    symbol=CREATE_TEMP_SYMBOL(E(expression,EXPR_TYPE),1);
    if(NO_ERRORS_YET || CURRENT_SCOPE==GLOBAL_SCOPE) {
        record=POOL_ALLOC_REUSE(&INIT_RECORD_POOL_SEG,6);
        AT_W(INIT_RECORD_POOL_SEG,record)=PENDING_INIT_LIST;
        PENDING_INIT_LIST=record;
        AT_W(INIT_RECORD_POOL_SEG,record+MINIT_TARGET)=symbol;
        expression=MAKE_LIST_NODE(expression,0);
        AT_W(INIT_RECORD_POOL_SEG,record+MINIT_EXPR)=PACK_EXPR_TREE(expression);
    }
    FREE_EXPR_TREE(expression);
    return ANALYZE_EXPRESSION(MAKE_SYMBOL_NODE(symbol),0,0);
}
