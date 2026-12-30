/* target: ovr098_C40UNIT */
/* Role: expressions: lowers expression trees before code generation, probably turning
   member-pointer constants into initialized temporaries. Entry points: LOWER_EXPRESSION.
   Map of all sources: docs/SOURCE-MAP.md. */
/* Overview: the last step of the C++-mode front end before code generation. The back end is
   shared with the C compiler and understands the C-mode tree shapes, so
   LOWER_EXPRESSION rewrites a fully analysed C++ tree into that form. It is called by
   codegen/STMTBLK.C for each expression it puts into a flow block. Changes made, in
   place where possible:
   - enum types become their underlying integer type; member function pointers become
     the struct MEMBER_PTR_CLASS_TYPE;
   - EOP_REF_DEREF (probably dereferencing a reference) becomes EOP_DEREF;
   - "." with a bitfield member becomes an EOP_BITFIELD node;
   - symbol leaves become the back end's leaf kinds (EOP_LOCAL for automatic variables,
     EOP_REGISTER with the register's number for pseudo-registers) and point at the
     symbol's prepared storage record (PREPARE_SYMBOL);
   - ++ / -- become x++ / x-- (EOP_POSTINC/EOP_POSTDEC) or x += step / x -= step;
   - pointer minus pointer gets its own EOP_PTR_DIFF;
   - assignment of arrays is marked as a struct copy;
   - call argument lists are reversed (see the comment in LOWER_EXPR_TREE);
   - a member pointer constant (EOP_MEMBER_PTR) becomes a static temporary of type
     MEMBER_PTR_CLASS_TYPE whose initialiser is queued on PENDING_INIT_LIST (emitted
     later by cpp/CPPFINAL.C).
   Finally every node gets EXPR_KIND set from its type and its flag bytes cleared. */
/* Lower expression forms and their saved symbol argument streams. */
/* opts: -mm -y -G- -O -Z -p -Y -B -TjNOSMART -Tm2 */
#include <dos.h>
#include "BUILD.H"
#include "SYMCLASS.H"
#include "EXPROP.H"
#include "LOWEREXP.H"
#include "MSG.H"
#include "POOL.H"
#include "IDE.H"
#include "VERSION.H"
/* LOWER_OP48_TO_TEMP_SYMBOL: replaces the member pointer constant "expression" by a new
   static temporary (CREATE_TEMP_SYMBOL, storage class set to 4) and queues an
   initialiser record {next, symbol, packed value list} on PENDING_INIT_LIST. The value
   list (built back to front with MAKE_LIST_NODE) holds the member offset (EXPR_LEFT),
   the virtual function index and then either the vtable slot data (virtual) or the
   function's address (with a 0 for a function type with flag 0x40); a null member
   pointer (no symbol) is two long zeros. */
static void far pascal LOWER_OP48_TO_TEMP_SYMBOL(unsigned int expression)
{
#ifdef TC101
    register unsigned int arguments,record;
    unsigned int symbol,type;
#else
    unsigned int record,symbol,type;
    register unsigned int arguments;
#endif
    record=POOL_ALLOC_REUSE(&INIT_RECORD_POOL_SEG,6);
    AT_W(INIT_RECORD_POOL_SEG,record)=PENDING_INIT_LIST;
    PENDING_INIT_LIST=record;
    AT_W(INIT_RECORD_POOL_SEG,record+MINIT_TARGET)=CREATE_TEMP_SYMBOL(MEMBER_PTR_CLASS_TYPE,1);
    SYM_B(AT_W(INIT_RECORD_POOL_SEG,record+MINIT_TARGET),SYM_STORAGE_CLASS)=(SYM_B(AT_W(INIT_RECORD_POOL_SEG,record+MINIT_TARGET),SYM_STORAGE_CLASS)&7)|0x20;
    arguments=0;
    symbol=EXPR_W(expression,EXPR_SCOPE_CLASS);
    type=SYM_W(symbol,SYM_TYPE);
    if(!symbol) {
        arguments=MAKE_LIST_NODE(MAKE_INT_CONSTANT(LONG_TYPE,0L),arguments);
        EXPR_B(arguments,EXPR_NODE_FLAGS)|=NODEF_ANALYSED;
        arguments=MAKE_LIST_NODE(MAKE_INT_CONSTANT(LONG_TYPE,0L),arguments);
        EXPR_B(arguments,EXPR_NODE_FLAGS)|=NODEF_ANALYSED;
    } else {
        if(SYM_W(symbol,SYM_VIRTUAL_INDEX)) {
            arguments=MAKE_LIST_NODE(MAKE_INT_CONSTANT(INT_TYPE,0L),arguments);
            EXPR_B(arguments,EXPR_NODE_FLAGS)|=NODEF_ANALYSED;
            arguments=MAKE_LIST_NODE(MAKE_INT_CONSTANT(INT_TYPE,(long)(int)EXPR_W(expression,EXPR_RIGHT)),arguments);
            EXPR_B(arguments,EXPR_NODE_FLAGS)|=NODEF_ANALYSED;
        } else {
            if(TYPE_B(type,TYPE_FUNC_FLAGS)&FUNCF_NEAR) {
                arguments=MAKE_LIST_NODE(MAKE_INT_CONSTANT(INT_TYPE,0L),arguments);
                EXPR_B(arguments,EXPR_NODE_FLAGS)|=NODEF_ANALYSED;
            }
            arguments=MAKE_LIST_NODE(BUILD_SYMBOL_EXPR(symbol),arguments);
            EXPR_B(arguments,EXPR_NODE_FLAGS)|=NODEF_ANALYSED;
        }
        arguments=MAKE_LIST_NODE(MAKE_INT_CONSTANT(INT_TYPE,(long)SYM_W(symbol,SYM_VIRTUAL_INDEX)),arguments);
        EXPR_B(arguments,EXPR_NODE_FLAGS)|=NODEF_ANALYSED;
        arguments=MAKE_LIST_NODE(MAKE_INT_CONSTANT(INT_TYPE,(long)(int)EXPR_W(expression,EXPR_LEFT)),arguments);
        EXPR_B(arguments,EXPR_NODE_FLAGS)|=NODEF_ANALYSED;
    }
    EXPR_W(expression,EXPR_OP)=EOP_SYMBOL;
    EXPR_W(expression,EXPR_LEFT)=AT_W(INIT_RECORD_POOL_SEG,record+MINIT_TARGET);
    EXPR_W(expression,EXPR_SCOPE_CLASS)=0;
    EXPR_W(expression,EXPR_RIGHT)=0;
    EXPR_W(expression,EXPR_TYPE)=MEMBER_PTR_CLASS_TYPE;
    AT_W(INIT_RECORD_POOL_SEG,record+MINIT_EXPR)=PACK_EXPR_TREE(arguments);
    KEEP_POOL_RECORDS(1);
    return;
}
/* MAKE_STEP_CONSTANT: the amount ++ and -- add for a value of type: 1.0 for floating
   types, the size of the target for pointers (as long for huge pointers), 1 otherwise. */
static unsigned int far pascal MAKE_STEP_CONSTANT(register unsigned int type)
{
    if(EXPR_FLAGS[TYPE_W(type,TYPE_KIND)]&REAL_KIND) return MAKE_REAL_CONSTANT(type,&REAL_ONE);
    if(EXPR_FLAGS[TYPE_W(type,TYPE_KIND)]&POINTER_KIND)
        return MAKE_INT_CONSTANT(TYPE_W(type,TYPE_KIND)==TK_HUGE_PTR?LONG_TYPE:INT_TYPE,TYPE_SIZE(TYPE_W(type,TYPE_TARGET)));
    return MAKE_INT_CONSTANT(type,1L);
}
/* LOWER_EXPR_TREE: lowers one tree recursively (see the overview) and returns it. The
   stack check guards against very deep trees: below STACK_FLOOR it gives up with
   MSG_OUT_MEMORY. Operands are normally lowered right before left. */
static unsigned int far pascal LOWER_EXPR_TREE(unsigned int expression)
{
    register unsigned int result=expression;
    unsigned int node,previous,next;
#ifdef IDE
    unsigned int qualifiers=EXPR_W(result,EXPR_QUAL_FLAGS);
#endif
    /* The stack depth is checked by reading SP. */
    if(_SP<STACK_FLOOR) REPORT_FATAL(MSG_OUT_MEMORY);
    if(!result) return result;
    EXPR_W(result,EXPR_QUAL_FLAGS)=0;
    /* the debugger's enums have no tag body of the compiler's */
    if(TYPE_W(EXPR_W(result,EXPR_TYPE),TYPE_KIND)==TK_ENUM)
#ifdef IDE
        if(!COMPILING)
            ;
        else
#endif
        EXPR_W(result,EXPR_TYPE)=ENUM_BASE_TYPE(EXPR_W(result,EXPR_TYPE));
    else if(TYPE_W(EXPR_W(result,EXPR_TYPE),TYPE_KIND)==TK_NEAR_PTR && TYPE_B(EXPR_W(result,EXPR_TYPE),TYPE_PTR_MODE)==TO_MEMBER && TYPE_W(TYPE_W(EXPR_W(result,EXPR_TYPE),TYPE_TARGET),TYPE_KIND)==TK_FUNCTION)
        EXPR_W(result,EXPR_TYPE)=MEMBER_PTR_CLASS_TYPE;
    switch(EXPR_W(result,EXPR_OP)) {
    case 0:case EOP_CONST:case EOP_REAL_CONST:case EOP_ELLIPSIS:case EOP_BITFIELD:
        break;
    case EOP_MEMBER:
        break;
    case EOP_REF_DEREF:
        EXPR_W(result,EXPR_OP)=EOP_DEREF;
        EXPR_W(result,EXPR_LEFT)=LOWER_EXPR_TREE(EXPR_W(expression,EXPR_LEFT));
        break;
    case EOP_DOT: {
        unsigned char high,low;
        unsigned int child;
        child=EXPR_W(expression,EXPR_RIGHT);
        low=EXPR_B(child,EXPR_MEMB_BIT_SHIFT);high=EXPR_B(child,EXPR_MEMB_BIT_WIDTH);
        FREE_EXPR_NODE(child);
        EXPR_W(result,EXPR_OP)=EOP_BITFIELD;
        EXPR_W(result,EXPR_LEFT)=LOWER_EXPRESSION(EXPR_W(expression,EXPR_LEFT));
        EXPR_B(result,EXPR_BIT_WIDTH)=high;EXPR_B(result,EXPR_BIT_SHIFT)=low;
        break;
    }
    case EOP_MEMBER_PTR:
        LOWER_OP48_TO_TEMP_SYMBOL(expression);
        /* and on as a symbol */
    case EOP_SYMBOL:
#ifdef IDE
        /* The debugger's symbols that lie in no segment of their own: LEFT gets the word that
           the node had in EXPR_QUAL_FLAGS (its meaning there is not known). */
        if(!COMPILING && SYM_B(EXPR_W(expression,EXPR_LEFT),SYM_STORAGE_CLASS)>>3!=SC_PSEUDO_REG) {
            EXPR_W(result,EXPR_LEFT)=qualifiers;
            break;
        }
#endif
        switch(SYM_B(EXPR_W(expression,EXPR_LEFT),SYM_STORAGE_CLASS)>>3) {
        case SC_AUTO:case SC_PARAM:
            EXPR_W(result,EXPR_OP)=EOP_LOCAL;
            break;
        case SC_GLOBAL:case SC_EXTERN:case SC_STATIC:
            SYM_B(EXPR_W(expression,EXPR_LEFT),SYM_FLAGS)|=SFLAG_USED;
            break;
        case SC_PSEUDO_REG:
            EXPR_W(result,EXPR_OP)=EOP_REGISTER;
            EXPR_W(result,EXPR_RIGHT)=GET_SYMBOL_SEGMENT_HOOK(PREPARE_SYMBOL(EXPR_W(expression,EXPR_LEFT)));
            break;
        default:
            break;
        }
        EXPR_W(result,EXPR_LEFT)=PREPARE_SYMBOL(EXPR_W(expression,EXPR_LEFT));
        EXPR_W(result,EXPR_QUAL_FLAGS)=GET_PREPARED_FLAGS(EXPR_W(result,EXPR_LEFT));
        break;
    /* call: lower callee and argument list, then reverse the list of cells (linked
       through EXPR_LEFT, item in EXPR_RIGHT); the first cell is dropped and its item
       itself ends the reversed chain, probably the shape the back end expects */
    case EOP_CALL:
        EXPR_W(result,EXPR_LEFT)=LOWER_EXPR_TREE(EXPR_W(expression,EXPR_LEFT));
        EXPR_W(result,EXPR_RIGHT)=LOWER_EXPR_TREE(EXPR_W(expression,EXPR_RIGHT));
        if(!EXPR_W(result,EXPR_RIGHT)) break;
        node=EXPR_W(result,EXPR_RIGHT);previous=EXPR_W(node,EXPR_LEFT);
        if(!previous) EXPR_W(result,EXPR_RIGHT)=EXPR_W(node,EXPR_RIGHT);
        else {
            next=EXPR_W(previous,EXPR_LEFT);
            EXPR_W(previous,EXPR_LEFT)=EXPR_W(node,EXPR_RIGHT);node=previous;
            while(next) {
                previous=next;next=EXPR_W(previous,EXPR_LEFT);
                EXPR_W(previous,EXPR_LEFT)=node;node=previous;
            }
            EXPR_W(result,EXPR_RIGHT)=node;
        }
        break;
    /* an assignment of an array type is a block copy: mark it as a struct assignment */
    case EOP_ASSIGN:
        EXPR_W(result,EXPR_RIGHT)=LOWER_EXPR_TREE(EXPR_W(expression,EXPR_RIGHT));
        EXPR_W(result,EXPR_LEFT)=LOWER_EXPR_TREE(EXPR_W(expression,EXPR_LEFT));
        if(TYPE_W(EXPR_W(result,EXPR_TYPE),TYPE_KIND)==TK_ARRAY) {
            EXPR_W(result,EXPR_KIND)=TK_STRUCT;
            EXPR_W(EXPR_W(result,EXPR_RIGHT),EXPR_KIND)=TK_STRUCT;
            EXPR_W(EXPR_W(result,EXPR_LEFT),EXPR_KIND)=TK_STRUCT;
            EXPR_B(result,EXPR_NODE_FLAGS)=0;EXPR_B(result,EXPR_NODE_FLAGS2)=0;
            return result;
        }
        break;
    case EOP_INC:
        EXPR_W(result,EXPR_OP)=(EXPR_B(expression,EXPR_NODE_FLAGS)&NODEF_POSTFIX)?EOP_POSTINC:EOP_ADD_ASSIGN;
        EXPR_W(result,EXPR_LEFT)=LOWER_EXPR_TREE(EXPR_W(expression,EXPR_LEFT));
        EXPR_W(result,EXPR_RIGHT)=LOWER_EXPR_TREE(MAKE_STEP_CONSTANT(EXPR_W(EXPR_W(expression,EXPR_LEFT),EXPR_TYPE)));
        break;
    case EOP_DEC:
        EXPR_W(result,EXPR_OP)=(EXPR_B(expression,EXPR_NODE_FLAGS)&NODEF_POSTFIX)?EOP_POSTDEC:EOP_SUB_ASSIGN;
        EXPR_W(result,EXPR_LEFT)=LOWER_EXPR_TREE(EXPR_W(expression,EXPR_LEFT));
        EXPR_W(result,EXPR_RIGHT)=LOWER_EXPR_TREE(MAKE_STEP_CONSTANT(EXPR_W(EXPR_W(expression,EXPR_LEFT),EXPR_TYPE)));
        break;
    case EOP_CAST:
        EXPR_W(result,EXPR_LEFT)=LOWER_EXPR_TREE(EXPR_W(expression,EXPR_LEFT));
        break;
    /* pointer - pointer: EOP_PTR_DIFF (probably divided by the element size later) */
    case EOP_SUB:
        if((EXPR_FLAGS[TYPE_W(EXPR_W(EXPR_W(expression,EXPR_LEFT),EXPR_TYPE),TYPE_KIND)]&POINTER_KIND)&&
           (EXPR_FLAGS[TYPE_W(EXPR_W(EXPR_W(expression,EXPR_RIGHT),EXPR_TYPE),TYPE_KIND)]&POINTER_KIND)) EXPR_W(result,EXPR_OP)=EOP_PTR_DIFF;
    default:
        EXPR_W(result,EXPR_RIGHT)=LOWER_EXPR_TREE(EXPR_W(expression,EXPR_RIGHT));
        EXPR_W(result,EXPR_LEFT)=LOWER_EXPR_TREE(EXPR_W(expression,EXPR_LEFT));
        break;
    case EOP_LOCAL:
        break;
    }
    EXPR_B(result,EXPR_NODE_FLAGS)=0;EXPR_B(result,EXPR_NODE_FLAGS2)=0;
    if(EXPR_W(result,EXPR_OP)) EXPR_W(result,EXPR_KIND)=TYPE_W(EXPR_W(result,EXPR_TYPE),TYPE_KIND);
    return result;
}
/* LOWER_EXPRESSION: entry point; lowers expression for the back end. */
unsigned int far pascal LOWER_EXPRESSION(unsigned int expression)
{
    unsigned int result=LOWER_EXPR_TREE(expression);
    return result;
}
