/* EXPRPARS.H: the expression parser and the checks of operands (EXPRPARS.C, ASSIGN.C) */
#ifndef EXPRPARS_H
#define EXPRPARS_H

/* EXPRPARS.C. What ends an expression, besides what cannot be a part of it: */
enum ExprMode {
    EXPR_ANY,
    EXPR_ARGUMENTS,                     /* nothing more; but each comma makes a list of arguments */
    EXPR_NO_COMMA,
    EXPR_TO_COLON,
    EXPR_DIRECTIVE,                     /* the end of the line */
    EXPR_TEMPLATE                       /* , or > */
};
EXPR far pascal PARSE_EXPRESSION(enum ExprMode mode);     /* 0 after a mistake; in C++ an error node */
EXPR far pascal PARSE_UNARY(int context);
#ifdef BCC
EXPR far pascal PARSE_EXPRESSION_FOR(byte mode, TYPE wanted);   /* the type chooses an overloaded function */
SYMBOL far pascal DECLARE_UNKNOWN_FUNCTION(NAME name);          /* when a ( follows; otherwise 0 */
#endif

#define CONST_ARRAY_SIZE 1
#define CONST_BITFIELD  2
#define CONST_CASE      3
#define CONST_ENUM      4
#define CONST_DIRECTIVE 5
int far pascal PARSE_CONSTANT_EXPR(byte mode, long _ss *result);

TYPE far pascal PARSE_TYPE_NAME(void);          /* and the ) after it */
EXPR far pascal MAKE_CHECKED_NODE(int op, EXPR left, EXPR right);
EXPR far pascal ADDRESS_OF(EXPR node);
EXPR far pascal ADDRESS_OF_VALUE(EXPR node);    /* of something that need not have one */
EXPR far pascal MAKE_ADDRESS_NODE(TYPE target, EXPR node, int huge_pointer);
EXPR far pascal DECAY_TO_POINTER(EXPR node);    /* arrays and functions */
EXPR far pascal PROMOTE(EXPR node);
EXPR far pascal MAKE_CONDITION(EXPR node);

TYPE far pascal DIFFERENCE_TYPE(EXPR pointer);   /* SEGNAMES.C: of a difference of pointers and of an index */
int far pascal SWAP_COMPARISON(int op);

int far pascal IS_LVALUE(EXPR node);
EXPR far pascal APPLY_BASED_POINTER(EXPR node);

/* ASSIGN.C; explicit: the program has a cast */
EXPR far pascal CONVERT_FOR_ASSIGNMENT(EXPR value, TYPE type, int explicit);
int far pascal POINTER_KINDS_COMPATIBLE(TYPE from, TYPE to);
int far pascal POINTERS_COMPATIBLE(EXPR value, TYPE type, byte strict);
EXPR far pascal REJECT_CONVERSION(EXPR value, TYPE type, int explicit);
#endif
