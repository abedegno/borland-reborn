/* target: ovr059_C78UNIT */
/* opts: -mm -y -G- -O -Z -p -Y -B -TjNOSMART -Tm2 */
/* Role: expression builder dispatch. Entry points: RESOLVE_SYMBOL_REFERENCE,
   ANALYZE_EXPRESSION, ANALYZE_AND_DECAY. Map of all sources: docs/SOURCE-MAP.md. */
/* Overview: the centre of semantic analysis in the C++-mode front end (the one built on
   the nodes of expr/EXPRPOOL.C; it also keeps C branches, taken when CPP_MODE, the C++
   flag, is 0). The parser builds a raw tree; ANALYZE_EXPRESSION is then called on it
   (from about 20 files) and dispatches on the node's operator to the checker for that
   operator, which analyses the operands (calling back into ANALYZE_EXPRESSION), applies
   the conversions, sets the node's type and reports errors. The checkers live in
   expr/UNARYOP.C (unary operators), expr/EXPRCHK.C (binary operators, assignment,
   members), expr/CALLCHK.C (calls), expr/COMMAEXP.C (commas), expr/CONVERT.C and the
   cpp/ files (new, delete, casts, temporaries). This file itself handles symbol
   references, the conditional operator, casts, sizeof and constants.
   Every analysed node gets NODEF_ANALYSED, and an already analysed node (other than a
   constant) is returned at once, so a tree may safely be analysed twice. Parameters
   used throughout: "type" is the type the value is wanted in, if known (0 = no
   preference, VOID_TYPE = value discarded), used to keep arithmetic narrow and to pick
   overloads; "context" is passed on unchanged (for calls it is a destination for a
   returned structure, for others probably similar).
   The stack check at the top of ANALYZE_EXPRESSION stops very deep recursion with
   MSG_OUT_MEMORY instead of running out of stack. */
#ifdef TC101      /* 1.01: no context parameter (as in OVL.H) */
#define BUILD_DEREF(node,context,reference) BUILD_DEREF(node,reference)
#define BUILD_ADDRESS_OF(node,context,type) BUILD_ADDRESS_OF(node,type)
#define BUILD_INCDEC(node,context) BUILD_INCDEC(node)
#define CHECK_SUBSCRIPT(node,context) CHECK_SUBSCRIPT(node)
#define CHECK_POINTER_INDIRECTION(node,context,kind) CHECK_POINTER_INDIRECTION(node,kind)
#define CHECK_COMPOUND_ASSIGNMENT(node,context,hint) CHECK_COMPOUND_ASSIGNMENT(node,hint)
#define ANALYZE_COMMA_EXPR(node,context,type) ANALYZE_COMMA_EXPR(node,type)
#define STACK_FLOOR 0x892C
#endif
#include <dos.h>
#include "BUILD.H"
#include "SYMCLASS.H"
#include "EXPROP.H"
#include "EXPRDISP.H"
#include "MSG.H"
#include "POOL.H"
#include "IDE.H"


/* RESOLVE_SYMBOL_REFERENCE: analyses a symbol leaf (EOP_SYMBOL): its type becomes the
   symbol's type. In C++ RESOLVE_SYMBOL_NODE does the work (overloads, members, wanted
   type "type"); in C a symbol of storage class 15 (a constant, its value in
   SYM_CONST_VALUE) is replaced by an int constant of its value. A leaf without symbol
   is returned as is. */
unsigned int far pascal RESOLVE_SYMBOL_REFERENCE(unsigned int expression,unsigned int type)
{
    unsigned int symbol;
    if((EXPR_B(expression,EXPR_NODE_FLAGS)&NODEF_ANALYSED) || EXPR_W(expression,EXPR_LEFT)==0) return expression;
    symbol=EXPR_W(expression,EXPR_LEFT);
    EXPR_W(expression,EXPR_TYPE)=SYM_W(symbol,SYM_TYPE);
    if(CPP_MODE) return RESOLVE_SYMBOL_NODE(expression,type);
    if((SYM_B(symbol,SYM_STORAGE_CLASS)>>3)==SC_INT_CONST) {
        FREE_EXPR_NODE(expression);
        expression=MAKE_INT_CONSTANT(SYM_W(symbol,SYM_TYPE),(long)(int)SYM_W(symbol,SYM_CONST_VALUE));
    }
    EXPR_B(expression,EXPR_NODE_FLAGS)|=NODEF_ANALYSED;
    return expression;
}

/* IS_FLAGGED_PARAMETER: 1 for a parameter (SC_PARAM) that the compiler made
   (SFLAG_COMPILER_MADE); such arms of ?: are always read as rvalues. */
static int near pascal IS_FLAGGED_PARAMETER(unsigned int expression)
{
    return EXPR_W(expression,EXPR_OP)==EOP_SYMBOL && (SYM_B(EXPR_W(expression,EXPR_LEFT),SYM_STORAGE_CLASS)>>3)==SC_PARAM &&
       (SYM_B(EXPR_W(expression,EXPR_LEFT),SYM_FLAGS)&SFLAG_COMPILER_MADE) ? 1 : 0;
}

/* RECONCILE_OPERANDS: analyses a conditional parent = cond ? (then_part : else_part)
   (parent op EOP_QUESTION or EOP_IF, right operand an EOP_COLON node "tree"). The
   condition must be scalar; the arms are analysed with the wanted type
   (CONDITIONAL_ARM_DEPTH counts the nesting). Both arms stay lvalues only when both are
   references; void arms give a void result; with operator EOP_IF and a void wanted type
   both arms are converted to void. Otherwise the arms are balanced to a common type
   (BALANCE_BINARY_OPERANDS), pointer arms must have compatible targets
   (MSG_TWO_OPERANDS_MUST), and a pointer result gets the union of both targets'
   const/volatile bits. The node always ends as EOP_QUESTION. */
static unsigned int near pascal RECONCILE_OPERANDS(unsigned int parent,unsigned int type)
{
    unsigned int else_part;
    unsigned char first_missing,second_missing;
    unsigned int first_type,second_type,selected_type;
    unsigned int then_part;
    register unsigned int tree;

    then_part=CONVERT_TO_RVALUE(ANALYZE_EXPRESSION(EXPR_W(parent,EXPR_LEFT),0,0));
    if(CPP_MODE) then_part=CONVERT_CLASS_TO_SCALAR(then_part);
    if(TYPE_W(EXPR_W(then_part,EXPR_TYPE),TYPE_KIND)==TK_VOID) {
        then_part=REPORT_EXPR_ERROR_PLAIN(MSG_VALUE_TYPE_VOID_NOT,then_part);
    } else if(!(EXPR_FLAGS[TYPE_W(EXPR_W(then_part,EXPR_TYPE),TYPE_KIND)]&SCALAR_KIND)) {
        then_part=REPORT_EXPR_ERROR_PLAIN(MSG_EXPRESSION_SCALAR_TYPE,then_part);
    }
    EXPR_W(parent,EXPR_LEFT)=then_part;
    tree=EXPR_W(parent,EXPR_RIGHT);
    ++CONDITIONAL_ARM_DEPTH;
    then_part=ANALYZE_EXPRESSION(EXPR_W(tree,EXPR_LEFT),type,0);
    else_part=ANALYZE_EXPRESSION(EXPR_W(tree,EXPR_RIGHT),type,0);
    --CONDITIONAL_ARM_DEPTH;

    if(!((EXPR_FLAGS[TYPE_W(EXPR_W(then_part,EXPR_TYPE),TYPE_KIND)]&POINTER_KIND) &&
         (TYPE_B(EXPR_W(then_part,EXPR_TYPE),TYPE_ATTRS)&TYPEF_REFERENCE) &&
         (EXPR_FLAGS[TYPE_W(EXPR_W(else_part,EXPR_TYPE),TYPE_KIND)]&POINTER_KIND) &&
         (TYPE_B(EXPR_W(else_part,EXPR_TYPE),TYPE_ATTRS)&TYPEF_REFERENCE)) ||
       (unsigned char)IS_FLAGGED_PARAMETER(then_part) ||
       (unsigned char)IS_FLAGGED_PARAMETER(else_part)) {
        then_part=CONVERT_TO_RVALUE(then_part);
        else_part=CONVERT_TO_RVALUE(else_part);
    }
    EXPR_W(tree,EXPR_LEFT)=then_part;
    EXPR_W(tree,EXPR_RIGHT)=else_part;
    first_missing=!then_part || TYPE_W(EXPR_W(then_part,EXPR_TYPE),TYPE_KIND)==TK_VOID;
    second_missing=!else_part || TYPE_W(EXPR_W(else_part,EXPR_TYPE),TYPE_KIND)==TK_VOID;
    /* This read precedes the Boolean cases even when first is zero. */
    selected_type=EXPR_W(then_part,EXPR_TYPE);
    if(first_missing && second_missing) selected_type=VOID_TYPE;
    else if(EXPR_W(parent,EXPR_OP)!=EOP_QUESTION && TYPE_W(type,TYPE_KIND)==TK_VOID) {
        selected_type=VOID_TYPE;
        EXPR_W(tree,EXPR_LEFT)=CONVERT_EXPR_TO_TYPE(VOID_TYPE,then_part,0);
        EXPR_W(tree,EXPR_RIGHT)=CONVERT_EXPR_TO_TYPE(VOID_TYPE,else_part,0);
    } else if(!first_missing && !second_missing) {
        if(TYPE_W(EXPR_W(then_part,EXPR_TYPE),TYPE_KIND)==TK_ENUM && TYPES_COMPATIBLE(EXPR_W(then_part,EXPR_TYPE),EXPR_W(else_part,EXPR_TYPE),1))
            selected_type=EXPR_W(then_part,EXPR_TYPE);
        else {
            tree=BALANCE_BINARY_OPERANDS(type,tree);
            selected_type=EXPR_W(tree,EXPR_TYPE);
            then_part=EXPR_W(tree,EXPR_LEFT);
            else_part=EXPR_W(tree,EXPR_RIGHT);
        }
    }

    if(selected_type!=VOID_TYPE && EXPR_W(parent,EXPR_OP)==EOP_QUESTION) {
        if((EXPR_FLAGS[TYPE_W(EXPR_W(then_part,EXPR_TYPE),TYPE_KIND)]&POINTER_KIND) &&
           (EXPR_FLAGS[TYPE_W(EXPR_W(else_part,EXPR_TYPE),TYPE_KIND)]&POINTER_KIND)) {
            first_type=TYPE_W(EXPR_W(then_part,EXPR_TYPE),TYPE_TARGET);
            second_type=TYPE_W(EXPR_W(else_part,EXPR_TYPE),TYPE_TARGET);
        } else {
            first_type=EXPR_W(then_part,EXPR_TYPE);
            second_type=EXPR_W(else_part,EXPR_TYPE);
        }
        if(!TYPES_COMPATIBLE(first_type,second_type,1))
            return REPORT_EXPR_ERROR_PLAIN(MSG_TWO_OPERANDS_MUST,parent);
    }

    EXPR_W(parent,EXPR_OP)=EOP_QUESTION;
    if(EXPR_FLAGS[TYPE_W(selected_type,TYPE_KIND)]&POINTER_KIND) {
        first_type=EXPR_W(then_part,EXPR_TYPE);
        if((EXPR_FLAGS[TYPE_W(first_type,TYPE_KIND)]&POINTER_KIND) &&
           TYPE_W(TYPE_W(first_type,TYPE_TARGET),TYPE_KIND)==TK_FUNCTION) {
            if(TYPE_B(TYPE_W(first_type,TYPE_TARGET),TYPE_FUNC_FLAGS)&FUNCF_NO_PROTOTYPE) selected_type=EXPR_W(else_part,EXPR_TYPE);
            else selected_type=first_type;
        } else {
            first_type=TYPE_W(first_type,TYPE_TARGET);
            second_type=TYPE_W(EXPR_W(else_part,EXPR_TYPE),TYPE_TARGET);
            first_type=ADD_CV_QUALIFIERS(TYPE_W(selected_type,TYPE_TARGET),
                (TYPE_B(first_type,TYPE_ATTRS)|TYPE_B(second_type,TYPE_ATTRS))&TYPEF_VOLATILE,
                (TYPE_B(first_type,TYPE_ATTRS)|TYPE_B(second_type,TYPE_ATTRS))&TYPEF_CONST);
            selected_type=MAKE_POINTER_TYPE(first_type,TYPE_W(selected_type,TYPE_KIND),
                (TYPE_B(selected_type,TYPE_ATTRS)&TYPEF_REFERENCE)!=0);
        }
        EXPR_W(tree,EXPR_TYPE)=selected_type;
    }
    EXPR_W(parent,EXPR_TYPE)=selected_type;
    EXPR_B(tree,EXPR_NODE_FLAGS)|=NODEF_ANALYSED;
    EXPR_B(parent,EXPR_NODE_FLAGS)|=NODEF_ANALYSED;
    return parent;
}

/* LOWER_CHILD_VALUE: analyses a cast node (EOP_CAST) to the type stored in it: in C++
   CAST_EXPRESSION may handle it (class conversions); otherwise the operand is analysed
   with the target type as wanted type, read as an rvalue unless casting to a reference,
   and CHECK_CAST validates the conversion. */
static unsigned int near pascal LOWER_CHILD_VALUE(unsigned int expression,unsigned int type)
{
    unsigned int result=0;
#ifdef IDE   /* in the debugger's expressions 'class::name' is first looked up among the program's statics */
    if(!COMPILING) {
        result=0;
        if(EXPR_W(EXPR_W(expression,EXPR_LEFT),EXPR_OP)==EOP_MEMBER_NAME)
            result=FIND_DEBUG_STATIC(EXPR_W(EXPR_W(expression,EXPR_LEFT),EXPR_LEFT),EXPR_W(expression,EXPR_TYPE));
        else if(EXPR_W(EXPR_W(expression,EXPR_LEFT),EXPR_OP)==EOP_SYMBOL)
            result=FIND_DEBUG_STATIC(SYM_W(EXPR_W(EXPR_W(expression,EXPR_LEFT),EXPR_LEFT),SYM_NAME),EXPR_W(expression,EXPR_TYPE));
        if(result) return result;
    }
#endif
    result=CPP_MODE?CAST_EXPRESSION(expression,type):0;
    if(!result) {
        result=ANALYZE_EXPRESSION(EXPR_W(expression,EXPR_LEFT),EXPR_W(expression,EXPR_TYPE),0);
        if((EXPR_FLAGS[TYPE_W(EXPR_W(expression,EXPR_TYPE),TYPE_KIND)]&POINTER_KIND)==0 ||
           (TYPE_B(EXPR_W(expression,EXPR_TYPE),TYPE_ATTRS)&TYPEF_REFERENCE)==0) result=CONVERT_TO_RVALUE(result);
        EXPR_W(expression,EXPR_LEFT)=result;
        result=CHECK_CAST(expression);
    }
    return result;
}

/* RETYPE_IF_VALUE_KEPT: an int constant wanted as a smaller integer type (char, short)
   takes that type when its value survives the truncation (TOKEN_CONVERT), so that for
   example c == 'a' can be done on bytes. */
static unsigned int near pascal RETYPE_IF_VALUE_KEPT(unsigned int expression,unsigned int type)
{
    long converted;
    if(!type || !(EXPR_FLAGS[TYPE_W(type,TYPE_KIND)]&INTEGER_KIND) || (int)TYPE_W(type,TYPE_KIND)>=TK_INT ||
       TYPE_W(EXPR_W(expression,EXPR_TYPE),TYPE_KIND)!=TK_INT) return expression;
    converted=TOKEN_CONVERT(EXPR_L(expression,EXPR_VALUE),(int)TYPE_W(type,TYPE_KIND));
    if(EXPR_L(expression,EXPR_VALUE)==converted) EXPR_W(expression,EXPR_TYPE)=type;
    EXPR_B(expression,EXPR_NODE_FLAGS)|=NODEF_ANALYSED;
    return expression;
}

/* ANALYZE_EXPRESSION: analyses expression with wanted type "type" and returns the
   analysed tree (possibly a different node, an error node, or 0 for 0). The case list
   maps each operator to its checker; operators listed with the default are already in
   their final form when they reach here. */
#ifdef TC101
unsigned int far pascal ANALYZE_EXPRESSION(register unsigned int expression,register unsigned int type,unsigned int context)
#else
unsigned int far pascal ANALYZE_EXPRESSION(unsigned int expression,unsigned int type,unsigned int context)
#endif
{
    unsigned int result,child,child_type;

    /* The stack depth is checked by reading SP, not by the -N option. */
    if(_SP<STACK_FLOOR) REPORT_FATAL(MSG_OUT_MEMORY);
    if(!expression || ((EXPR_B(expression,EXPR_NODE_FLAGS)&NODEF_ANALYSED) && EXPR_W(expression,EXPR_OP)!=EOP_CONST)) return expression;
    switch(EXPR_W(expression,EXPR_OP)) {
    case EOP_DEREF:
        expression=BUILD_DEREF(expression,context,
            (EXPR_FLAGS[TYPE_W(type,TYPE_KIND)]&POINTER_KIND) && (TYPE_B(type,TYPE_ATTRS)&TYPEF_REFERENCE));
        break;
    case EOP_ADDR:case EOP_REF_DEREF:
        expression=BUILD_ADDRESS_OF(expression,context,type);
        break;
    case EOP_INC:case EOP_DEC:
        expression=BUILD_INCDEC(expression,context);
        break;
    case EOP_NEG:case EOP_POS:
        expression=BUILD_UNARY_ARITH(expression,context,type);
        break;
    case EOP_COMPL:
        expression=BUILD_COMPLEMENT(expression,context,type);
        break;
    case EOP_NOT:
        expression=BUILD_LOGICAL_NOT(expression,context);
        break;
    case EOP_INDEX:
        expression=CHECK_SUBSCRIPT(expression,context);
        break;
    case EOP_DOT:
        expression=CHECK_DOT_MEMBER(expression,0);
        break;
    case EOP_DOT_STAR:
        expression=ANALYZE_DOT_STAR(expression);
        break;
    case EOP_ARROW:
        expression=CHECK_POINTER_INDIRECTION(expression,context,0x3B);
        break;
    case EOP_ARROW_STAR:
        expression=CHECK_POINTER_INDIRECTION(expression,context,0x3C);
        break;
    case EOP_MUL:case EOP_DIV:
        expression=CHECK_MULTIPLICATIVE_OP(expression,context,type,3);
        break;
    case EOP_MOD:case EOP_AND:case EOP_OR:case EOP_XOR:
        expression=CHECK_MULTIPLICATIVE_OP(expression,context,type,1);
        break;
    case EOP_SHL:case EOP_SHR:
        expression=CHECK_INTEGRAL_OP(expression,context);
        break;
    case EOP_ADD:
        expression=CHECK_ADDITION(expression,context,type);
        break;
    case EOP_SUB:
        expression=CHECK_SUBTRACTION(expression,context,type);
        break;
    case EOP_ANDAND:case EOP_OROR:
        expression=CHECK_LOGICAL_OP(expression,context);
        break;
    case EOP_EQ:case EOP_NE:case EOP_GT:case EOP_LT:case EOP_GE:case EOP_LE:
        expression=CHECK_COMPARISON(expression,context);
        break;
    case EOP_ASSIGN:
        expression=CHECK_ASSIGNMENT(expression);
        break;
    case EOP_INIT:
        expression=CHECK_INITIALIZATION(expression);
        break;
    case EOP_ADD_ASSIGN:case EOP_SUB_ASSIGN:case EOP_MUL_ASSIGN:case EOP_DIV_ASSIGN:
        expression=CHECK_COMPOUND_ASSIGNMENT(expression,context,7);
        break;
    case EOP_MOD_ASSIGN:case EOP_SHL_ASSIGN:case EOP_SHR_ASSIGN:case EOP_AND_ASSIGN:case EOP_OR_ASSIGN:case EOP_XOR_ASSIGN:
        expression=CHECK_COMPOUND_ASSIGNMENT(expression,context,1);
        break;
    case EOP_COMMA:
        expression=ANALYZE_COMMA_EXPR(expression,context,type);
        break;
    case EOP_NEW:
        expression=ANALYZE_NEW_EXPRESSION(expression);
        break;
    case EOP_DELETE:
        expression=ANALYZE_DELETE_EXPRESSION(expression);
        break;
    case EOP_RETURN_VALUE:
        expression=CHECK_RETURN_VALUE(expression);
        break;
    case EOP_CALL:
        NOT_IN_DEBUGGER(MSG_NO_FUNCTION_CALLS)
        expression=ANALYZE_CALL(expression,context);
        break;
    case EOP_CAST:
        expression=LOWER_CHILD_VALUE(expression,context);
        break;
    case EOP_TEMP_OBJECT:
        NOT_IN_DEBUGGER(MSG_NO_FUNCTION_CALLS)
        expression=ANALYZE_TEMP_OBJECT_NODE(expression,context);
        break;
    case EOP_QUESTION:case EOP_IF:
        expression=RECONCILE_OPERANDS(expression,type);
        break;
    /* sizeof expr: analyse the operand, refuse bitfields and functions, look through a
       reference, and replace the whole node by a size_t constant (0 size is an error) */
    case EOP_SIZEOF:
        EXPR_W(expression,EXPR_LEFT)=child=ANALYZE_EXPRESSION(EXPR_W(expression,EXPR_LEFT),0,0);
        if(EXPR_W(child,EXPR_OP)==EOP_DOT && EXPR_W(EXPR_W(child,EXPR_RIGHT),EXPR_OP)==EOP_MEMBER &&
           (EXPR_B(EXPR_W(child,EXPR_RIGHT),EXPR_NODE_FLAGS)&NODEF_BIT_FIELD)) {
            expression=REPORT_EXPR_ERROR_PLAIN(MSG_SIZEOF_MAY_NOT_APPLIED,expression);
            break;
        }
        if(EXPR_W(child,EXPR_OP)==0) {
            FREE_EXPR_NODE(expression);
            expression=child;
            break;
        }
        child_type=EXPR_W(child,EXPR_TYPE);
        if((EXPR_FLAGS[TYPE_W(child_type,TYPE_KIND)]&POINTER_KIND) && (TYPE_B(child_type,TYPE_ATTRS)&TYPEF_REFERENCE))
            child_type=TYPE_W(child_type,TYPE_TARGET);
        if(EXPR_W(child,EXPR_OP)==EOP_DOT && (EXPR_B(EXPR_W(child,EXPR_RIGHT),EXPR_NODE_FLAGS)&NODEF_BIT_FIELD))
            expression=REPORT_EXPR_ERROR_PLAIN(MSG_SIZEOF_MAY_NOT_APPLIED,expression);
        if(TYPE_W(child_type,TYPE_KIND)==TK_FUNCTION) {
            expression=REPORT_EXPR_ERROR_PLAIN(MSG_SIZEOF_MAY_NOT_APPLIED_257,expression);
        } else {
#ifdef TC101
            result=MAKE_INT_CONSTANT(SIZE_T_TYPE,TYPE_SIZE(child_type));
#else
            result=MAKE_INT_CONSTANT(SIZE_T_TYPE,
                TOKEN_CONVERT(TYPE_SIZE(child_type),(int)TYPE_W(SIZE_T_TYPE,TYPE_KIND)));
#endif
            FREE_EXPR_TREE(expression);
            expression=result;
#ifdef TC101
            if(!EXPR_L(expression,EXPR_VALUE))
#else
            if(!TYPE_SIZE(child_type))
#endif
                expression=REPORT_EXPR_ERROR_PLAIN(MSG_SIZE_THIS_EXPRESSION,expression);
        }
        break;
    case EOP_FIELD_REF:
        EXPR_W(expression,EXPR_TYPE)=MEMBER_W(EXPR_W(expression,EXPR_LEFT),MEMB_TYPE);
        break;
    case EOP_SYMBOL:
        expression=RESOLVE_SYMBOL_REFERENCE(expression,type);
        break;
    case EOP_CONST:
        expression=RETYPE_IF_VALUE_KEPT(expression,type);
        break;
#ifdef IDE   /* the IDE refuses a name that was not found; BCC leaves it */
    case EOP_MEMBER_NAME:
        expression=REPORT_EXPR_ERROR_PLAIN(MSG_NO_TYPE_INFORMATION,expression);
        break;
#else
    case EOP_MEMBER_NAME:
#endif
    case EOP_REAL_CONST:case EOP_REGISTER:case EOP_LOCAL:case 6:case EOP_ELLIPSIS:case EOP_POSTINC:case EOP_POSTDEC:case EOP_COLON:
    case EOP_POST_UPDATE:case EOP_LIST:case EOP_PTR_DIFF:case EOP_FAR_ADDR:case EOP_BITFIELD:case EOP_C_INIT:
    case EOP_MEMBER:case EOP_MEMBER_PTR:
    default:
        break;
    }
    EXPR_B(expression,EXPR_NODE_FLAGS)|=NODEF_ANALYSED;
    return expression;
}

/* ANALYZE_AND_DECAY: ANALYZE_EXPRESSION followed by CONVERT_TO_RVALUE unless the value
   is discarded (type VOID_TYPE): the usual entry point when a value is needed. */
unsigned int far pascal ANALYZE_AND_DECAY(unsigned int expression,unsigned int type)
{
    unsigned int result;
    result=ANALYZE_EXPRESSION(expression,type,0);
    if(type!=VOID_TYPE) result=CONVERT_TO_RVALUE(result);
    return result;
}
