/* target: ovr062_C6BUILD */
/* opts: -mm -G- -O -Z -p -Y */
/* Role: unary-operator expression builders. Entry points: BUILD_DEREF, BUILD_ADDRESS_OF,
   BUILD_INCDEC, BUILD_UNARY_ARITH, BUILD_COMPLEMENT, BUILD_LOGICAL_NOT. Map of all sources:
   docs/SOURCE-MAP.md. */
/* Overview: semantic analysis of the unary operators in the C++-mode front end: *p, &x,
   ++/--, unary + and -, ~ and !. The expression analyser (expr/EXPRDISP.C) calls the
   BUILD_* function for a node whose operand has not been analysed yet; each one
   analyses the operand, checks it, sets the node's result type and marks it analysed
   (NODEF_ANALYSED), or replaces the node by an error node through
   REPORT_EXPR_ERROR_PLAIN (message 0 when the operand already carried an error).
   PREPARE_OPERAND is the common first step. Its "operation" argument is an EXPR_FLAGS
   mask of the operand types the operator accepts (POINTER_KIND, NUMBER_KIND,
   INTEGER_KIND, SCALAR_KIND, 0 for ++/--), handed on to the C++ user-defined conversion
   search; "hint" is the type the result is wanted in, if known.
   In C++ mode (CPP_MODE) an operand of class type may select an overloaded
   operator (TRY_UNARY_OPERATOR_CALL) or a conversion function, and references are
   looked through. BUILD_ADDRESS_OF is the long one: besides &object it handles
   &function, &Class::member (a member pointer constant, stored as offset + 1 so that 0
   can be the null member pointer) and the near-pointer mode of addresses of stack
   variables when DS may differ from SS. INT_TYPE is the int type. */
#ifdef TC101      /* 1.01: no context parameter (as in OVL.H) */
#define PREPARE_OPERAND(output,context,hint,mask) PREPARE_OPERAND(output,hint,mask)
#define BUILD_DEREF(node,context,keep) BUILD_DEREF(node,keep)
#define BUILD_ADDRESS_OF(node,context,policy) BUILD_ADDRESS_OF(node,policy)
#define BUILD_INCDEC(node,context) BUILD_INCDEC(node)
#define BUILD_UNARY_ARITH(node,context,type) BUILD_UNARY_ARITH(node,type)
#define BUILD_COMPLEMENT(node,context,type) BUILD_COMPLEMENT(node,type)
#define BUILD_LOGICAL_NOT(node,context) BUILD_LOGICAL_NOT(node)
#define TRY_UNARY_OPERATOR_CALL(output,operation,context) TRY_UNARY_OPERATOR_CALL(output,operation)
#endif
#include <dos.h>
#include "UNARYOP.H"
#include "SYMCLASS.H"
#include "EXPROP.H"
#include "MSG.H"
#include "POOL.H"
#include "IDE.H"

/* PREPARE_OPERAND: analyses and converts to an rvalue the operand of the unary node *output
   (hint: wanted type, VOID_TYPE treated as none), rejects error and void operands, tries
   a user-defined operator or conversion in C++, and turns an enum operand into int.
   Returns 1 when *output has been replaced (error node or operator call) and the caller
   must return it as it is; 0 to continue. */
static unsigned char near pascal PREPARE_OPERAND(unsigned int far *output,
    unsigned int context,register unsigned int hint,unsigned int operation)
{
    register unsigned int node=*output;

    if(hint==VOID_TYPE)
        hint=0;
    EXPR_W(node,EXPR_LEFT)=CONVERT_TO_RVALUE(ANALYZE_EXPRESSION(EXPR_W(node,EXPR_LEFT),hint,0));
    if(EXPR_W(EXPR_W(node,EXPR_LEFT),EXPR_OP)==0) {
        *output=REPORT_EXPR_ERROR_PLAIN(0,*output);
        return 1;
    }
    if(TYPE_W(EXPR_W(EXPR_W(node,EXPR_LEFT),EXPR_TYPE),TYPE_KIND)==TK_VOID) {
        *output=REPORT_EXPR_ERROR_PLAIN(MSG_VALUE_TYPE_VOID_NOT,*output);
        return 1;
    }
    if(CPP_MODE && COMPILING) {
        if(TRY_UNARY_OPERATOR_CALL(output,operation,context))
            return 1;
        if(EXPR_FLAGS[TYPE_W(EXPR_W(EXPR_W(node,EXPR_LEFT),EXPR_TYPE),TYPE_KIND)]&TAG_KIND)
            EXPR_W(node,EXPR_LEFT)=APPLY_CONVERSION_FUNCTION(EXPR_W(node,EXPR_LEFT),operation,hint);
    }
    EXPR_W(node,EXPR_LEFT)=NODE_ENUM_TO_INT(EXPR_W(*output,EXPR_LEFT));
    return 0;
}

/* BUILD_DEREF: analyses *p. A based near pointer is first made a normal pointer
   (APPLY_BASED_POINTER). *f for a function pointer f gives f itself unless keep is set
   (keep is used when the & of &*f will follow). Errors: not a pointer, pointer to
   void, pointer to an object of unknown size. The result type is the target type. */
unsigned int far pascal BUILD_DEREF(unsigned int expression,unsigned int context,
    unsigned char keep)
{
    register unsigned int node;
    register unsigned int kind;

    node=ANALYZE_EXPRESSION(EXPR_W(expression,EXPR_LEFT),0,0);
    if(TYPE_W(EXPR_W(node,EXPR_TYPE),TYPE_KIND)==TK_NEAR_PTR && TYPE_W(EXPR_W(node,EXPR_TYPE),TYPE_PTR_BASE)!=0)
        node=APPLY_BASED_POINTER(node);
    EXPR_W(expression,EXPR_LEFT)=node;
    if(PREPARE_OPERAND(&expression,context,0,POINTER_KIND))
        return expression;
    node=EXPR_W(expression,EXPR_LEFT);
    kind=TYPE_W(EXPR_W(node,EXPR_TYPE),TYPE_KIND);
    if((EXPR_FLAGS[TYPE_W(EXPR_W(node,EXPR_TYPE),TYPE_KIND)]&POINTER_KIND) &&
            TYPE_W(TYPE_W(EXPR_W(node,EXPR_TYPE),TYPE_TARGET),TYPE_KIND)==TK_FUNCTION) {
        if(!keep) {
            FREE_EXPR_NODE(expression);
            return node;
        }
    } else if(!(EXPR_FLAGS[kind]&POINTER_KIND))
        return REPORT_EXPR_ERROR_PLAIN(!kind?0:MSG_INVALID_INDIRECTION,expression);
    if((EXPR_FLAGS[TYPE_W(EXPR_W(node,EXPR_TYPE),TYPE_KIND)]&POINTER_KIND) &&
            TYPE_W(TYPE_W(EXPR_W(node,EXPR_TYPE),TYPE_TARGET),TYPE_KIND)==TK_VOID)
        return REPORT_EXPR_ERROR_PLAIN(MSG_VALUE_TYPE_VOID_NOT,expression);
    if(TYPE_SIZE(TYPE_W(EXPR_W(node,EXPR_TYPE),TYPE_TARGET))==0L &&
            !((EXPR_FLAGS[TYPE_W(EXPR_W(node,EXPR_TYPE),TYPE_KIND)]&POINTER_KIND) &&
              TYPE_W(TYPE_W(EXPR_W(node,EXPR_TYPE),TYPE_TARGET),TYPE_KIND)==TK_FUNCTION) &&
            TYPE_W(TYPE_W(EXPR_W(node,EXPR_TYPE),TYPE_TARGET),TYPE_KIND)!=TK_ARRAY)
        return REPORT_EXPR_ERROR_PLAIN(MSG_SIZE_THIS_EXPRESSION,expression);
    EXPR_W(expression,EXPR_TYPE)=TYPE_W(EXPR_W(node,EXPR_TYPE),TYPE_TARGET);
    EXPR_B(expression,EXPR_NODE_FLAGS)|=NODEF_ANALYSED;
    return expression;
}

/* IS_REGISTER_VARIABLE: 1 when node (looking through ".") is a register variable, whose
   address cannot be taken: in C++ storage class SC_PSEUDO_REG; in C an automatic or
   parameter with SFLAG_REGISTER. 1.01 asks only in C, and looks only at the flag. */
static unsigned char near pascal IS_REGISTER_VARIABLE(register unsigned int node)
{
    while(node && EXPR_W(node,EXPR_OP)==EOP_DOT)
        node=EXPR_W(node,EXPR_LEFT);
    if(node && EXPR_W(node,EXPR_OP)==EOP_SYMBOL) {
#ifdef TC101
        return (SYM_B(EXPR_W(node,EXPR_LEFT),SYM_FLAGS)&SFLAG_REGISTER)!=0;
#else
        if(CPP_MODE)
            return (SYM_B(EXPR_W(node,EXPR_LEFT),SYM_STORAGE_CLASS)>>3)==SC_PSEUDO_REG;
        return ((SYM_B(EXPR_W(node,EXPR_LEFT),SYM_STORAGE_CLASS)>>3)==SC_AUTO ||
                (SYM_B(EXPR_W(node,EXPR_LEFT),SYM_STORAGE_CLASS)>>3)==SC_PARAM) &&
            (SYM_B(EXPR_W(node,EXPR_LEFT),SYM_FLAGS)&SFLAG_REGISTER);
#endif
    }
    return 0;
}

/* ADDRESS_POINTER_KIND: pointer kind for the address of node: TK_FAR_PTR for a far
   variable (SFLAG_FAR) or *p with p a _seg pointer, the kind of p for other *p, else 0
   to let MAKE_POINTER_TYPE choose the default. */
static unsigned int far pascal ADDRESS_POINTER_KIND(register unsigned int node)
{
    while(EXPR_W(node,EXPR_OP)==EOP_DOT)
        node=EXPR_W(node,EXPR_LEFT);
    if(EXPR_W(node,EXPR_OP)==EOP_SYMBOL) {
        if(SYM_B(EXPR_W(node,EXPR_LEFT),SYM_FLAGS)&SFLAG_FAR)
            return 0x0F;
    } else if(EXPR_W(node,EXPR_OP)==EOP_DEREF) {
#ifndef TC101         /* 1.01 keeps the _seg kind */
        if(TYPE_W(EXPR_W(EXPR_W(node,EXPR_LEFT),EXPR_TYPE),TYPE_KIND)==TK_SEG_PTR)
            return 0x0F;
        else
#endif
            return TYPE_W(EXPR_W(EXPR_W(node,EXPR_LEFT),EXPR_TYPE),TYPE_KIND);
    }
    return 0;
}

#ifdef TC101
#define MARK_ADDRESS_TAKEN(s) SYM_B(s,SYM_FUNC_FLAGS)=SYM_B(s,SYM_FUNC_FLAGS)|SYMF_ADDRESS_TAKEN
#else
#define MARK_ADDRESS_TAKEN(s) SYM_W(s,SYM_FUNC_FLAGS)|=SYMF_ADDRESS_TAKEN
#endif

/* BUILD_ADDRESS_OF: analyses &x. fresh is 0 when the node was already an EOP_ADDR node
   (an explicit & as opposed to an implied one, probably), which matters for the
   "superfluous & with function" warning and for operator& overloading; policy is passed
   on when resolving an overloaded function name. Returns the analysed node, a member
   pointer constant, or an error node. */
unsigned int far pascal BUILD_ADDRESS_OF(unsigned int expression,unsigned int context,
    unsigned int policy)
{
    unsigned char needs_check;
    unsigned char fresh;
    unsigned char special;
    unsigned int record;
    unsigned int new_type;
    register unsigned int type;
#ifdef TC101
    unsigned int symbol;
#else
    register unsigned int symbol;
#endif

    fresh=EXPR_W(expression,EXPR_OP)!=EOP_ADDR;
    EXPR_W(expression,EXPR_OP)=EOP_ADDR;
    special=0;
    /* C++: a named constant needs an initialised temporary to have an address */
    if(CPP_MODE && EXPR_W(expression,EXPR_LEFT)!=0 &&
            EXPR_W(EXPR_W(expression,EXPR_LEFT),EXPR_OP)==EOP_SYMBOL)
        special=(SYM_B(EXPR_W(EXPR_W(expression,EXPR_LEFT),EXPR_LEFT),SYM_STORAGE_CLASS)>>3)==SC_ENUM_CONST;
    if(!(EXPR_B(EXPR_W(expression,EXPR_LEFT),EXPR_NODE_FLAGS)&NODEF_ANALYSED)) {
        if(EXPR_W(EXPR_W(expression,EXPR_LEFT),EXPR_OP)==EOP_DEREF)
            EXPR_W(expression,EXPR_LEFT)=BUILD_DEREF(EXPR_W(expression,EXPR_LEFT),0,1);
        else if(EXPR_W(EXPR_W(expression,EXPR_LEFT),EXPR_OP)==EOP_DOT)
            EXPR_W(expression,EXPR_LEFT)=CHECK_DOT_MEMBER(EXPR_W(expression,EXPR_LEFT),1);
        else
            EXPR_W(expression,EXPR_LEFT)=ANALYZE_EXPRESSION(EXPR_W(expression,EXPR_LEFT),0,0);
    }
    if(CPP_MODE &&
            (EXPR_FLAGS[TYPE_W(EXPR_W(EXPR_W(expression,EXPR_LEFT),EXPR_TYPE),TYPE_KIND)]&POINTER_KIND) &&
            (TYPE_B(EXPR_W(EXPR_W(expression,EXPR_LEFT),EXPR_TYPE),TYPE_ATTRS)&TYPEF_REFERENCE))
        EXPR_W(expression,EXPR_LEFT)=DEREF_REFERENCE_EXPR(EXPR_W(expression,EXPR_LEFT));
    if(TYPE_W(EXPR_W(EXPR_W(expression,EXPR_LEFT),EXPR_TYPE),TYPE_KIND)==TK_FUNCTION) {
        if(CPP_MODE && EXPR_W(EXPR_W(expression,EXPR_LEFT),EXPR_OP)==EOP_SYMBOL) {
            EXPR_B(EXPR_W(expression,EXPR_LEFT),EXPR_NODE_FLAGS)&=~NODEF_ANALYSED;
            EXPR_W(expression,EXPR_LEFT)=RESOLVE_SYMBOL_REFERENCE(EXPR_W(expression,EXPR_LEFT),policy);
        }
        if(!CPP_MODE && !fresh)
            REPORT_CURRENT_TOKEN(MSG_SUPERFLUOUS_FUNCTION);
    } else if(TYPE_W(EXPR_W(EXPR_W(expression,EXPR_LEFT),EXPR_TYPE),TYPE_KIND)!=TK_ARRAY &&
            EXPR_W(EXPR_W(expression,EXPR_LEFT),EXPR_OP)!=EOP_FIELD_REF)
        EXPR_W(expression,EXPR_LEFT)=DECAY_TO_POINTER(EXPR_W(expression,EXPR_LEFT));
    if(CPP_MODE)
        EXPR_W(expression,EXPR_LEFT)=REWRITE_FOR_REFERENCE_BIND(EXPR_W(expression,EXPR_LEFT));
    needs_check=IS_LVALUE(EXPR_W(expression,EXPR_LEFT));
    type=EXPR_W(EXPR_W(expression,EXPR_LEFT),EXPR_TYPE);
    if(TYPE_W(type,TYPE_KIND)==TK_VOID)
        return REPORT_EXPR_ERROR_PLAIN(MSG_VALUE_TYPE_VOID_NOT,expression);
    if(CPP_MODE && !fresh && COMPILING) {
        if(TRY_UNARY_OPERATOR_CALL(&expression,0,context))
            return expression;
    }
    /* the result is a pointer to the operand's type */
#ifdef IDE  /* in the debugger &*p keeps the type of p, unless p is a reference */
    if(!COMPILING && EXPR_W(EXPR_W(expression,EXPR_LEFT),EXPR_OP)==EOP_DEREF &&
            !((EXPR_FLAGS[TYPE_W(EXPR_W(EXPR_W(EXPR_W(expression,EXPR_LEFT),EXPR_LEFT),EXPR_TYPE),TYPE_KIND)]&POINTER_KIND) &&
              (TYPE_B(EXPR_W(EXPR_W(EXPR_W(expression,EXPR_LEFT),EXPR_LEFT),EXPR_TYPE),TYPE_ATTRS)&TYPEF_REFERENCE)))
        EXPR_W(expression,EXPR_TYPE)=EXPR_W(EXPR_W(EXPR_W(expression,EXPR_LEFT),EXPR_LEFT),EXPR_TYPE);
    else
#endif
    EXPR_W(expression,EXPR_TYPE)=MAKE_POINTER_TYPE(type,ADDRESS_POINTER_KIND(EXPR_W(expression,EXPR_LEFT)),0);
    if(special) {
        NOT_IN_DEBUGGER(MSG_NO_TEMPORARIES)
        EXPR_W(expression,EXPR_LEFT)=MAKE_INITIALIZED_TEMP(EXPR_W(expression,EXPR_LEFT));
        needs_check=1;
    }
    if(!needs_check)
        return REPORT_EXPR_ERROR_PLAIN(MSG_VARIABLE_NAME_EXPECTED,expression);
#ifdef TC101
    if(!CPP_MODE && IS_REGISTER_VARIABLE(EXPR_W(expression,EXPR_LEFT)))
#else
    if(IS_REGISTER_VARIABLE(EXPR_W(expression,EXPR_LEFT)))
#endif
        return REPORT_EXPR_ERROR_PLAIN(MSG_MUST_TAKE_ADDRESS,expression);
    /* address of a named variable: automatics and parameters get pointer mode 3 (probably
       SS-relative) when DS may differ from SS; a function is marked "address taken" */
    if(EXPR_W(EXPR_W(expression,EXPR_LEFT),EXPR_OP)==EOP_SYMBOL) {
        symbol=EXPR_W(EXPR_W(expression,EXPR_LEFT),EXPR_LEFT);
        if(((SYM_B(symbol,SYM_STORAGE_CLASS)>>3)==SC_AUTO || (SYM_B(symbol,SYM_STORAGE_CLASS)>>3)==SC_PARAM) &&
                (OPTION_DS_NOT_SS ||
#ifdef TC101
                 MODEL_FAR_DATA))
#else
                 ((signed char)MODEL_FAR_DATA & !(signed char)OPTION_SS_EQUALS_DS)))
#endif
            TYPE_B(EXPR_W(expression,EXPR_TYPE),TYPE_PTR_MODE)=3;
        if(TYPE_W(SYM_W(symbol,SYM_TYPE),TYPE_KIND)==TK_FUNCTION) {
            MARK_ADDRESS_TAKEN(symbol);
            return CPP_MODE?MAKE_MEMBER_POINTER(expression,fresh):expression;
        }
        if((SYM_B(symbol,SYM_STORAGE_CLASS)>>3)<=SC_PARAM)
            return expression;
        return REPORT_EXPR_ERROR_PLAIN(MSG_VARIABLE_NAME_EXPECTED,expression);
    } else if(EXPR_W(EXPR_W(expression,EXPR_LEFT),EXPR_OP)==EOP_FIELD_REF) {
        record=EXPR_W(EXPR_W(expression,EXPR_LEFT),EXPR_LEFT);
        new_type=MAKE_POINTER_TYPE(EXPR_W(EXPR_W(expression,EXPR_LEFT),EXPR_TYPE),TK_NEAR_PTR,0);
        if(!MEMBER_ACCESSIBLE(record,CURRENT_CLASS_TYPE))
            return REPORT_EXPR_ERROR(MSG_NOT_ACCESSIBLE,FORMAT_MEMBER(record),0L,expression);
        if(MEMBER_B(record,MEMB_FLAGS)&MEMBF_BIT_FIELD)
            return REPORT_EXPR_ERROR_PLAIN(MSG_ILLEGAL_TAKE_ADDRESS,expression);
        if(TYPE_W(type,TYPE_MEMBER_CLASS)==0) {
            type=COPY_TYPE_RECORD(type);
            TYPE_W(type,TYPE_MEMBER_CLASS)=EXPR_W(EXPR_W(expression,EXPR_LEFT),EXPR_RIGHT);
            TYPE_W(new_type,TYPE_TARGET)=type;
        }
        TYPE_B(new_type,TYPE_PTR_MODE)=TO_MEMBER;
        FREE_EXPR_TREE(expression);
        return MAKE_INT_CONSTANT(new_type,(long)MEMBER_W(record,MEMB_VALUE)+1L);
    }
    /* &object.member: bitfields have no address; for member functions only the
       qualified form (NODEF_QUALIFIED) gives a member pointer */
    if(EXPR_W(EXPR_W(expression,EXPR_LEFT),EXPR_OP)==EOP_DOT) {
        if(TYPE_W(EXPR_W(EXPR_W(expression,EXPR_LEFT),EXPR_TYPE),TYPE_KIND)==TK_FUNCTION) {
            record=EXPR_W(EXPR_W(expression,EXPR_LEFT),EXPR_LEFT);
            if(EXPR_B(EXPR_W(expression,EXPR_LEFT),EXPR_NODE_FLAGS)&NODEF_QUALIFIED) {
                FREE_EXPR_NODE(record);
                record=EXPR_W(expression,EXPR_LEFT);
                EXPR_W(expression,EXPR_LEFT)=EXPR_W(record,EXPR_RIGHT);
                FREE_EXPR_NODE(record);
                MARK_ADDRESS_TAKEN(EXPR_W(EXPR_W(expression,EXPR_LEFT),EXPR_LEFT));
                return MAKE_MEMBER_POINTER(expression,fresh);
            }
            return REPORT_EXPR_ERROR_PLAIN(MSG_USE_TAKE_ADDRESS,expression);
        }
        if(EXPR_B(EXPR_W(EXPR_W(expression,EXPR_LEFT),EXPR_RIGHT),EXPR_NODE_FLAGS)&NODEF_BIT_FIELD)
            return REPORT_EXPR_ERROR_PLAIN(MSG_ILLEGAL_TAKE_ADDRESS,expression);
    }
    return expression;
}


/* BUILD_INCDEC: analyses ++x / --x / x++ / x--: the operand must be a modifiable lvalue
   of scalar type, and a pointer must point to a type of known size. */
unsigned int far pascal BUILD_INCDEC(unsigned int expression,unsigned int context)
{
    if(PREPARE_OPERAND(&expression,context,0,0))
        return expression;
    if(CPP_MODE)
        EXPR_W(expression,EXPR_LEFT)=REWRITE_FOR_REFERENCE_BIND(EXPR_W(expression,EXPR_LEFT));
    if(!IS_LVALUE(EXPR_W(expression,EXPR_LEFT)))
        return REPORT_EXPR_ERROR_PLAIN(MSG_LVALUE_REQUIRED,expression);
    if(!IS_MODIFIABLE_NODE(EXPR_W(expression,EXPR_LEFT)))
        return REPORT_EXPR_ERROR_PLAIN(MSG_CANNOT_MODIFY_CONST,expression);
    if(!(EXPR_FLAGS[TYPE_W(EXPR_W(EXPR_W(expression,EXPR_LEFT),EXPR_TYPE),TYPE_KIND)]&SCALAR_KIND))
        return REPORT_EXPR_ERROR_PLAIN((EXPR_FLAGS[TYPE_W(EXPR_W(EXPR_W(expression,EXPR_LEFT),EXPR_TYPE),TYPE_KIND)]&TAG_KIND)?MSG_ILLEGAL_STRUCTURE:MSG_EXPRESSION_SCALAR_TYPE,expression);
    EXPR_W(expression,EXPR_TYPE)=EXPR_W(EXPR_W(expression,EXPR_LEFT),EXPR_TYPE);
    if((EXPR_FLAGS[TYPE_W(EXPR_W(EXPR_W(expression,EXPR_LEFT),EXPR_TYPE),TYPE_KIND)]&POINTER_KIND) &&
            TYPE_SIZE(TYPE_W(EXPR_W(expression,EXPR_TYPE),TYPE_TARGET))==0L)
        return REPORT_EXPR_ERROR_PLAIN(MSG_SIZE_THIS_EXPRESSION,expression);
    return expression;
}

/* BUILD_UNARY_ARITH: analyses unary + and -: the operand must be arithmetic. A small
   integer operand is promoted to int unless the wanted type (hint) is itself smaller
   than int and the operand is signed, probably so char arithmetic can stay narrow. */
unsigned int far pascal BUILD_UNARY_ARITH(unsigned int expression,unsigned int context,
    register unsigned int hint)
{
    register unsigned int node;

    if(PREPARE_OPERAND(&expression,context,hint,NUMBER_KIND))
        return expression;
    node=EXPR_W(expression,EXPR_LEFT);
    if(!(EXPR_FLAGS[TYPE_W(EXPR_W(node,EXPR_TYPE),TYPE_KIND)]&NUMBER_KIND))
        return REPORT_EXPR_ERROR_PLAIN((EXPR_FLAGS[TYPE_W(EXPR_W(node,EXPR_TYPE),TYPE_KIND)]&TAG_KIND)?MSG_ILLEGAL_STRUCTURE:MSG_EXPRESSION_ARITHMETIC,expression);
    if(TYPE_SIZE(EXPR_W(node,EXPR_TYPE))<(long)INT_TYPE_SIZE &&
            ((EXPR_FLAGS[TYPE_W(EXPR_W(node,EXPR_TYPE),TYPE_KIND)]&UNSIGNED_KIND) ||
             !hint || TYPE_SIZE(hint)>=(long)INT_TYPE_SIZE)) {
        EXPR_W(expression,EXPR_LEFT)=node=CONVERT_EXPR_TO_TYPE(INT_TYPE,node,0);
    }
    EXPR_W(expression,EXPR_TYPE)=EXPR_W(node,EXPR_TYPE);
    return expression;
}

/* BUILD_COMPLEMENT: analyses ~x: the operand must be integral; it is widened to the
   wanted integer type (hint, default int) when that is larger. */
unsigned int far pascal BUILD_COMPLEMENT(unsigned int expression,unsigned int context,
    register unsigned int hint)
{
    if(!hint || !(EXPR_FLAGS[TYPE_W(hint,TYPE_KIND)]&INTEGER_KIND))
        hint=INT_TYPE;
    if(PREPARE_OPERAND(&expression,context,hint,INTEGER_KIND))
        return expression;
    if(!(EXPR_FLAGS[TYPE_W(EXPR_W(EXPR_W(expression,EXPR_LEFT),EXPR_TYPE),TYPE_KIND)]&INTEGER_KIND))
        return REPORT_EXPR_ERROR_PLAIN(MSG_EXPRESSION_INTEGRAL,expression);
    if(TYPE_SIZE(hint)>TYPE_SIZE(EXPR_W(EXPR_W(expression,EXPR_LEFT),EXPR_TYPE)))
        EXPR_W(expression,EXPR_LEFT)=CONVERT_EXPR_TO_TYPE(hint,EXPR_W(expression,EXPR_LEFT),0);
    EXPR_W(expression,EXPR_TYPE)=EXPR_W(EXPR_W(expression,EXPR_LEFT),EXPR_TYPE);
    return expression;
}

/* BUILD_LOGICAL_NOT: analyses !x: the operand must be scalar (in C++ a class may
   convert to one); operands smaller than int get a cast to int, and the result is int. */
unsigned int far pascal BUILD_LOGICAL_NOT(unsigned int expression,unsigned int context)
{
    if(PREPARE_OPERAND(&expression,context,CHAR_TYPE,SCALAR_KIND))
        return expression;
    if(!(EXPR_FLAGS[TYPE_W(EXPR_W(EXPR_W(expression,EXPR_LEFT),EXPR_TYPE),TYPE_KIND)]&SCALAR_KIND))
        return REPORT_EXPR_ERROR_PLAIN((EXPR_FLAGS[TYPE_W(EXPR_W(EXPR_W(expression,EXPR_LEFT),EXPR_TYPE),TYPE_KIND)]&TAG_KIND)?MSG_ILLEGAL_STRUCTURE:MSG_EXPRESSION_SCALAR_TYPE,expression);
    if(CPP_MODE)
        EXPR_W(expression,EXPR_LEFT)=CONVERT_CLASS_TO_SCALAR(EXPR_W(expression,EXPR_LEFT));
    if((int)TYPE_W(EXPR_W(EXPR_W(expression,EXPR_LEFT),EXPR_TYPE),TYPE_KIND)<TK_INT &&
            TYPE_W(EXPR_W(EXPR_W(expression,EXPR_LEFT),EXPR_TYPE),TYPE_KIND)!=TK_UNDEFINED) {
        EXPR_W(expression,EXPR_LEFT)=MAKE_CAST_NODE(INT_TYPE,EXPR_W(expression,EXPR_LEFT));
        EXPR_B(EXPR_W(expression,EXPR_LEFT),EXPR_NODE_FLAGS)|=NODEF_ANALYSED;
    }
    EXPR_W(expression,EXPR_TYPE)=INT_TYPE;
    return expression;
}
