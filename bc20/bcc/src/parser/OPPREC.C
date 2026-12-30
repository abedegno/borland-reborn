/* target: ovr090_C232UNIT */
/* opts: -mm -O -Z -p -Y -y */
/* Role: operator-precedence expression parser (operator and operand stacks). Entry points:
   BUILD_IDENTIFIER_NODE, PARSE_TYPE_NAME, PARSE_ASSIGNMENT_EXPR, PARSE_COMMA_EXPRESSION,
   PARSE_ARGUMENT_LIST, RESET_EXPR_PARSER. Map of all sources: docs/SOURCE-MAP.md. */
/* Overview: the expression parser of the C++ front end (it also parses C expressions,
   and #if expressions through CPP_EVAL_PP_CONDITION). It is an operator-precedence
   parser, not recursive descent: one loop (PARSE_EXPRESSION_PREC) reads tokens left to
   right, pushing operands on an operand stack and operators on an operator stack, and
   before pushing an operator it reduces (REDUCE_OPERATOR) every stacked operator that
   binds at least as tightly, building expression nodes. Smaller precedence numbers bind
   tighter: see the PREC_ numbers below. The tables are BINARY_PRECEDENCE_BY_TOKEN and
   PREFIX_PRECEDENCE_BY_TOKEN (for the incoming token) and STACK_PRECEDENCE_BY_OP (for
   the stacked one). Operators on the stack are token codes, plus pseudo-codes for forms
   the token alone does not tell: the OPR_ numbers below. The operator stack is an array
   of 0x80 words in OPERATOR_STACK_POOL;
   the operand stack is a chain of list nodes in the expression pool
   (MAKE_LIST_NODE: EXPR_RIGHT the operand, EXPR_LEFT the next), headed by
   OPERAND_LIST_HEAD down to the sentinel OPERAND_LIST_BASE.  A nested
   expression (an argument list, a subscript inside a cast...) saves and
   restores both stacks, so the parser is re-entrant.
   Errors set IN_ERROR_RECOVERY; the loop then stops and the caller's stop token is
   searched for (see the end of PARSE_EXPRESSION_PREC). NODEF_IN_PARENS marks a
   parenthesised subexpression; the "ambiguous operators, need parentheses" warnings
   test it. */
#include <dos.h>
#include "DATA.H"
#include "SYMCLASS.H"
#include "MSG.H"
#include "TOKEN.H"
#include "POOL.H"
#include "IDE.H"

/* "( expected" */
#ifdef TC101
#define MSG_OPEN_PAREN_EXPECTED 217
#else
#define MSG_OPEN_PAREN_EXPECTED 218
#endif

/* operators on the stack that no token stands for; the numbers are those of keywords that never get there */
#define OPR_POST_INC        0x59    /* x++ */
#define OPR_POST_DEC        0x5A    /* x-- */
#define OPR_UNARY_PLUS      0x5B
#define OPR_ADDRESS_OF      0x5C    /* &x */
#define OPR_INDIRECTION     0x5D    /* *x */
#define OPR_NEGATE          0x5E    /* -x */
#define OPR_CALL            0x5F
#define OPR_DELETE_BRACKET  0x60    /* the '[' of delete[] */
#define OPR_CAST            0x61
#define OPR_GLOBAL_DELETE   0x63    /* ::delete */
/* precedences that do not come from the tables; a smaller number binds tighter */
#define PREC_OPERAND        2
#define PREC_POSTFIX        6
#define PREC_PREFIX         0x0A
#define PREC_NOT_PREFIX     0x7C    /* in PREFIX_PRECEDENCE_BY_TOKEN: no prefix operator */
#define PREC_END            0x7E    /* the token ends the expression */
/* what PARSE_EXPRESSION_PREC pushes for a token */
#define PUSH_VALUE          0       /* the operand node */
#define PUSH_MEMBER         1       /* the member behind '.' or '->' */
#define PUSH_CALL           2       /* the operator and the argument list */
#define PUSH_OPERATOR_ONLY  3       /* the operator, unless prec is PREC_END */


extern unsigned int far pascal POOL_ALLOC_REUSE(unsigned int far *,unsigned int);
extern unsigned int far pascal REPORT_EXPR_ERROR_PLAIN(unsigned int,unsigned int);
extern unsigned int far pascal MAKE_LIST_NODE(unsigned int,unsigned int);

/* INIT_EXPR_PARSER: starts a fresh pair of stacks: a new 0x100-byte operator stack and
   an operand stack holding only a sentinel (an error node in a list node). */
static void near pascal INIT_EXPR_PARSER(void)
{
    OPERATOR_STACK_DEPTH=0;
    OPERATOR_STACK_OFFSET=POOL_ALLOC_REUSE(&OPERATOR_STACK_POOL,0x100);
    OPERAND_LIST_BASE=REPORT_EXPR_ERROR_PLAIN(0,0);
    OPERAND_LIST_BASE=MAKE_LIST_NODE(OPERAND_LIST_BASE,0);
    OPERAND_LIST_HEAD=OPERAND_LIST_BASE;
}


extern void far pascal POOL_FREE_ITEM(unsigned int far *,unsigned int);

/* END_EXPR_PARSER: releases the operator stack. Returns 1 if both stacks were empty,
   that is the expression was complete with nothing left over. */
static unsigned char near pascal END_EXPR_PARSER(void)
{
    unsigned char empty;

    empty=OPERATOR_STACK_DEPTH==0 && OPERAND_LIST_HEAD==OPERAND_LIST_BASE;
    OPERATOR_STACK_DEPTH=0;
    POOL_FREE_ITEM(&OPERATOR_STACK_POOL,OPERATOR_STACK_OFFSET);
    return empty;
}


extern unsigned int EXPR_POOL_SEG;
extern void far pascal FREE_EXPR_NODE(unsigned int);

/* POP_OPERAND: pops an operand; on an empty stack reports "operand expected" and
   returns an error node. */
static unsigned int near pascal POP_OPERAND(void)
{
    register unsigned int node;
    register unsigned int result;

    node=OPERAND_LIST_HEAD;
    if(node==OPERAND_LIST_BASE) {
        result=REPORT_EXPR_ERROR_PLAIN(MSG_OPERAND_EXPECTED,0);
        IN_ERROR_RECOVERY=1;
    } else {
        result=EXPR_W(node,EXPR_RIGHT);
        OPERAND_LIST_HEAD=EXPR_W(node,EXPR_LEFT);
        FREE_EXPR_NODE(node);
    }
    return result;
}


extern void far pascal REPORT_CURRENT_TOKEN(unsigned int);
#define STK(i) (*(unsigned int far *)MK_FP(OPERATOR_STACK_POOL,OPERATOR_STACK_OFFSET+(i)*2))

/* PUSH_OPERATOR: pushes an operator code; more than 0x80 is "expression too complex". */
static void near pascal PUSH_OPERATOR(unsigned int op)
{
    if(OPERATOR_STACK_DEPTH>=0x80) {
        REPORT_CURRENT_TOKEN(MSG_EXPRESSION_TOO);
        IN_ERROR_RECOVERY=1;
    } else {
        STK(OPERATOR_STACK_DEPTH)=op;
        OPERATOR_STACK_DEPTH++;
    }
}
#undef STK


#define STK(i) (*(unsigned int far *)MK_FP(OPERATOR_STACK_POOL,OPERATOR_STACK_OFFSET+(i)*2))

/* POP_OPERATOR: pops an operator code; TOK_NONE (and a syntax error) if the stack is empty. */
static unsigned int near pascal POP_OPERATOR(void)
{
    if(OPERATOR_STACK_DEPTH<=0) {
        REPORT_CURRENT_TOKEN(MSG_EXPRESSION_SYNTAX);
        IN_ERROR_RECOVERY=1;
        return TOK_NONE;
    }
    OPERATOR_STACK_DEPTH--;
    return STK(OPERATOR_STACK_DEPTH);
}
#undef STK


extern void far pascal REPORT_DIAGNOSTIC(unsigned int,char far *,long);
extern unsigned int far pascal MAKE_BINARY_NODE(unsigned int,unsigned int,unsigned int);
extern unsigned int far pascal MAKE_INT_CONSTANT(unsigned int,long);
extern unsigned int far pascal MAKE_CONDITIONAL_NODE(unsigned int,unsigned int,unsigned int,unsigned int);
extern unsigned int far pascal MAKE_UNARY_NODE(unsigned int,unsigned int);
#define STK(i) (*(unsigned int far *)MK_FP(OPERATOR_STACK_POOL,OPERATOR_STACK_OFFSET+(i)*2))
#define TOP() (OPERATOR_STACK_DEPTH<=0 ? TOK_NONE : STK(OPERATOR_STACK_DEPTH-1))
#define FLOATOP(n) ((EXPR_W(n,EXPR_OP)==EOP_SHL || EXPR_W(n,EXPR_OP)==EOP_SHR) && !(EXPR_B(n,EXPR_NODE_FLAGS)&NODEF_IN_PARENS))
#define MIXED(n) (op!=TOK_INT_CONST && OPERATOR_TOKENS[EXPR_W(n,EXPR_OP)]!=op && \
    BINARY_PRECEDENCE_BY_TOKEN[OPERATOR_TOKENS[EXPR_W(n,EXPR_OP)]]>=BINARY_PRECEDENCE_BY_TOKEN[0x1E] && \
    BINARY_PRECEDENCE_BY_TOKEN[OPERATOR_TOKENS[EXPR_W(n,EXPR_OP)]]<=BINARY_PRECEDENCE_BY_TOKEN[0x1C])

/* REDUCE_OPERATOR: pops the top operator, pops its operands and pushes the node built
   from them. Special cases: ')' pops its '(' and marks the node parenthesised; ']'
   makes a subscript from '[' or completes a delete[]; delete pairs with a following
   expression; a cast gets its operand; ':' needs a '?' below it and makes the
   conditional node. For shifts, + and -, and the bitwise and comparison operators, an
   unparenthesised operand built from a confusable operator gives the "ambiguous
   operators" warning (FLOATOP: an unparenthesised shift; MIXED: a different operator
   with precedence between that of TOK_SHL and TOK_OR). A '(' , '[' or '?' left over is
   a missing-partner error. */
static void near pascal REDUCE_OPERATOR(void)
{
    unsigned int op;
    unsigned int next;
    unsigned int first_operand;
    unsigned int left;
    register unsigned int node;
    register unsigned int right;

    op=POP_OPERATOR();
    node=0;
    switch(op) {
    case TOK_RPAREN:
        if(TOP()==TOK_LPAREN) POP_OPERATOR();
        else {
            REPORT_CURRENT_TOKEN(MSG_UNEXPECTED_CHECK);
            IN_ERROR_RECOVERY=1;
        }
        node=POP_OPERAND();
        EXPR_B(node,EXPR_NODE_FLAGS)|=NODEF_IN_PARENS;
        break;
    case TOK_RBRACKET:
        next=POP_OPERATOR();
        if(next!=TOK_LBRACKET && next!=OPR_DELETE_BRACKET) {
            PUSH_OPERATOR(next);
            REPORT_CURRENT_TOKEN(MSG_EXPRESSION_SYNTAX);
            IN_ERROR_RECOVERY=1;
        } else {
            node=MAKE_BINARY_NODE(TOK_LBRACKET,0,0);
            if(next==OPR_DELETE_BRACKET) {
                EXPR_W(node,EXPR_OP)=EOP_DELETE;
                EXPR_W(node,EXPR_LEFT)=POP_OPERAND();
            } else {
                EXPR_W(node,EXPR_RIGHT)=POP_OPERAND();
                EXPR_W(node,EXPR_LEFT)=POP_OPERAND();
            }
        }
        break;
    case OPR_GLOBAL_DELETE:
    case TOK_DELETE:
        node=POP_OPERAND();
        if(EXPR_W(EXPR_W(OPERAND_LIST_HEAD,EXPR_RIGHT),EXPR_OP)==EOP_DELETE) {
            right=node;
            node=POP_OPERAND();
            EXPR_W(node,EXPR_RIGHT)=right;
        } else {
            node=MAKE_BINARY_NODE(TOK_DELETE,MAKE_INT_CONSTANT(INT_TYPE,1L),node);
        }
        if(op==OPR_GLOBAL_DELETE) EXPR_B(node,EXPR_NODE_FLAGS)&=~NODEF_OPERATOR;
        break;
    case OPR_CAST:
        first_operand=POP_OPERAND();
        node=POP_OPERAND();
        EXPR_W(node,EXPR_LEFT)=first_operand;
        break;
    case TOK_COLON:
        if(TOP()!=TOK_QUESTION) {
            REPORT_CURRENT_TOKEN(MSG_UNEXPECTED_FOUND);
            IN_ERROR_RECOVERY=1;
        } else {
            POP_OPERATOR();
            right=POP_OPERAND();
            left=POP_OPERAND();
            first_operand=POP_OPERAND();
            node=MAKE_CONDITIONAL_NODE(TOK_QUESTION,first_operand,left,right);
        }
        break;
    case TOK_NOT:
    case TOK_TILDE:
    case TOK_SIZEOF:
    case TOK_INC:
    case TOK_DEC:
    case TOK_NEW:
        node=MAKE_UNARY_NODE(op,POP_OPERAND());
        break;
    case OPR_POST_INC:
        node=MAKE_UNARY_NODE(TOK_INC,POP_OPERAND());
        EXPR_B(node,EXPR_NODE_FLAGS)|=NODEF_POSTFIX;
        break;
    case OPR_POST_DEC:
        node=MAKE_UNARY_NODE(TOK_DEC,POP_OPERAND());
        EXPR_B(node,EXPR_NODE_FLAGS)|=NODEF_POSTFIX;
        break;
    case OPR_UNARY_PLUS:
        node=MAKE_UNARY_NODE(TOK_PLUS,POP_OPERAND());
        break;
    case OPR_ADDRESS_OF:
        node=MAKE_UNARY_NODE(TOK_AMPERSAND,POP_OPERAND());
        break;
    case OPR_INDIRECTION:
        node=MAKE_UNARY_NODE(TOK_STAR,POP_OPERAND());
        break;
    case OPR_NEGATE:
        node=MAKE_UNARY_NODE(TOK_MINUS,POP_OPERAND());
        break;
    case OPR_CALL:
        op=TOK_LPAREN;
        /* fall through */
    case TOK_COMMA:
    case TOK_ASSIGN:
    case TOK_ADD_ASSIGN:
    case TOK_SUB_ASSIGN:
    case TOK_MUL_ASSIGN:
    case TOK_DIV_ASSIGN:
    case TOK_MOD_ASSIGN:
    case TOK_AND_ASSIGN:
    case TOK_OR_ASSIGN:
    case TOK_XOR_ASSIGN:
    case TOK_SHL_ASSIGN:
    case TOK_SHR_ASSIGN:
    case TOK_STAR:
    case TOK_DIVIDE:
    case TOK_MODULO:
    case TOK_OROR:
    case TOK_ANDAND:
    case TOK_DOT:
    case TOK_ARROW:
    case TOK_DOT_STAR:
    case TOK_ARROW_STAR:
        right=POP_OPERAND();
        left=POP_OPERAND();
        node=MAKE_BINARY_NODE(op,left,right);
        break;
    case TOK_PLUS:
    case TOK_MINUS:
        right=POP_OPERAND();
        left=POP_OPERAND();
        if(FLOATOP(right) || FLOATOP(left)) REPORT_CURRENT_TOKEN(MSG_AMBIGUOUS_OPERATORS);
        node=MAKE_BINARY_NODE(op,left,right);
        break;
    case TOK_SHL:
    case TOK_SHR:
        right=POP_OPERAND();
        left=POP_OPERAND();
        if(((EXPR_W(right,EXPR_OP)==EOP_ADD || EXPR_W(right,EXPR_OP)==EOP_SUB || MIXED(right)) && !(EXPR_B(right,EXPR_NODE_FLAGS)&NODEF_IN_PARENS)) ||
           ((EXPR_W(left,EXPR_OP)==EOP_ADD || EXPR_W(left,EXPR_OP)==EOP_SUB || MIXED(left)) && !(EXPR_B(left,EXPR_NODE_FLAGS)&NODEF_IN_PARENS)))
            REPORT_CURRENT_TOKEN(MSG_AMBIGUOUS_OPERATORS);
        node=MAKE_BINARY_NODE(op,left,right);
        break;
    case TOK_AMPERSAND:
    case TOK_OR:
    case TOK_XOR:
    case TOK_EQ:
    case TOK_NE:
    case TOK_LT:
    case TOK_GT:
    case TOK_LE:
    case TOK_GE:
        right=POP_OPERAND();
        left=POP_OPERAND();
        if((MIXED(right) && !(EXPR_B(right,EXPR_NODE_FLAGS)&NODEF_IN_PARENS) && EXPR_W(right,EXPR_OP)!=EOP_ADDR) ||
           (EXPR_W(left,EXPR_OP)!=EOP_ADDR && MIXED(left) && !(EXPR_B(left,EXPR_NODE_FLAGS)&NODEF_IN_PARENS)))
            REPORT_CURRENT_TOKEN(MSG_AMBIGUOUS_OPERATORS);
        node=MAKE_BINARY_NODE(op,left,right);
        break;
    case TOK_LPAREN:
        REPORT_CURRENT_TOKEN(MSG_NO_MATCHING);
        IN_ERROR_RECOVERY=1;
        break;
    case TOK_LBRACKET:
        REPORT_DIAGNOSTIC(MSG_MISSING,(char far *)STR_SUBSCRIPTING,0L);
        IN_ERROR_RECOVERY=1;
        break;
    case TOK_QUESTION:
        REPORT_CURRENT_TOKEN(MSG_NO_FOLLOWING);
        IN_ERROR_RECOVERY=1;
        break;
    case TOK_NONE:
        IN_ERROR_RECOVERY=1;
        break;
    default:
        REPORT_CURRENT_TOKEN(MSG_EXPRESSION_SYNTAX);
        IN_ERROR_RECOVERY=1;
        break;
    }
    if(node) OPERAND_LIST_HEAD=MAKE_LIST_NODE(node,OPERAND_LIST_HEAD);
}
#undef STK
#undef TOP
#undef FLOATOP
#undef MIXED


extern unsigned long  CURRENT_TOKEN_VALUE;
extern void far pascal ADVANCE_TOKEN(void);
extern unsigned int far pascal PARSE_MEMBER_SELECTOR(unsigned int);
extern unsigned int far pascal MAKE_MEMBER_NAME_NODE(unsigned int,unsigned int);

/* PARSE_MEMBER_OPERATOR: handles '.' or '->' (the current token) after the operand on
   top of the stack: in C++ the member is parsed by PARSE_MEMBER_SELECTOR (it can be
   qualified, a destructor, ...); in C it must be an identifier, kept as a member-name
   node. Returns the node. */
static unsigned int near pascal PARSE_MEMBER_OPERATOR(void)
{
    register unsigned int node;
    register unsigned int type;

    node=POP_OPERAND();
    node=MAKE_BINARY_NODE(CURRENT_TOKEN,node,0);
    ADVANCE_TOKEN();
    if(CPP_MODE) return PARSE_MEMBER_SELECTOR(node);
    if(CURRENT_TOKEN==TOK_IDENT) type=MAKE_MEMBER_NAME_NODE((unsigned int)CURRENT_TOKEN_VALUE,0);
    else type=REPORT_EXPR_ERROR_PLAIN(MSG_FIELD_IDENTIFIER,0);
    ADVANCE_TOKEN();
    EXPR_W(node,EXPR_RIGHT)=type;
    return node;
}

#ifdef IDE
/* PARSE_MODULE_NAME: in a debugger expression: '.module.name' (the current token is the
   first point), a name of another module. Returns the node. */
static unsigned int near pascal PARSE_MODULE_NAME(void)
{
    unsigned int module;
    unsigned int name;

    ADVANCE_TOKEN();
    module=(unsigned int)CURRENT_TOKEN_VALUE;
    ADVANCE_TOKEN();
    if(CURRENT_TOKEN!=TOK_DOT) _REPORT_ERROR(MSG_EXPRESSION_SYNTAX);
    ADVANCE_TOKEN();
    if(CURRENT_TOKEN!=TOK_IDENT) _REPORT_ERROR(MSG_EXPRESSION_SYNTAX);
    name=(unsigned int)CURRENT_TOKEN_VALUE;
    ADVANCE_TOKEN();
    return MAKE_MODULE_NAME_NODE(module,name);
}
#endif


#include "SRCLOC.H"
struct TokenRecord {
    unsigned int kind;
    unsigned char flags;
    unsigned int location[3];
    unsigned int name;
    unsigned char payload[8];
};
extern unsigned int SCOPE_POOL_SEG;
extern unsigned int NAME_POOL_SEG;
extern unsigned char LANGUAGE_MODE;
extern char far * far pascal NAME_TEXT_COPY(unsigned int);
extern void far pascal REPORT_TOKEN_DIAGNOSTIC(struct TokenRecord far *,unsigned int);
extern void far pascal DECLARE_FUNCTION(unsigned int,unsigned int,unsigned int,unsigned int, unsigned int far *,unsigned char far *);
extern unsigned int far pascal REPORT_EXPR_ERROR(unsigned int,char far *,long,unsigned int);
extern unsigned int far pascal MAKE_SYMBOL_NODE(unsigned int);
#define LW(l) (*(unsigned int far *)MK_FP(NAME_POOL_SEG,(l)))
#define LOCATION(n) (*(struct SourceLocation far *)MK_FP(EXPR_POOL_SEG,(n)+20))

/* BUILD_IDENTIFIER_NODE: makes the expression node for an identifier. type is the
   symbol found by name lookup (0 if none), token the identifier's token record and
   where its source position. An undeclared name followed by '(' is a call to an
   undeclared function: it is reported (an error in C++, a warning in C), declared as
   extern "int name()" (IMPLICIT_FUNC_TYPE) and moved into the file scope's name chain.
   Inside #if (MACRO_MODE) an unknown name is 0L (and in strict ANSI mode every name
   is). A typedef name is an error here. */
unsigned int far pascal BUILD_IDENTIFIER_NODE(unsigned int type,struct TokenRecord far *token,
    struct SourceLocation where)
{
    unsigned int saved;
    unsigned char created;
    register unsigned int node;

    if(MACRO_MODE && LANGUAGE_MODE) type=0;
    else if(!type && token->kind==TOK_IDENT && CURRENT_TOKEN==TOK_LPAREN) {
        REPORT_DIAGNOSTIC(CPP_MODE ? MSG_FUNCTION_SHOULD_HAVE : MSG_NO_DECLARATION,NAME_TEXT_COPY(token->name),0L);
        saved=CURRENT_LINKAGE;
        CURRENT_LINKAGE=2;
        DECLARE_FUNCTION(IMPLICIT_FUNC_TYPE,token->name,0,0x36,&type,&created);
        if(SCOPE_W(CURRENT_SCOPE,SCOPE_NAMES)!=GLOBAL_SCOPE_NAMES) {
            SCOPE_W(CURRENT_SCOPE,SCOPE_NAMES)=SYM_W(type,SYM_NEXT);
            SYM_W(type,SYM_NEXT)=LW(SYM_W(type,SYM_NAME));
            LW(SYM_W(type,SYM_NAME))=type;
        }
        CURRENT_LINKAGE=saved;
    }
    if(!type) {
        if(MACRO_MODE) return MAKE_INT_CONSTANT(LONG_TYPE,0L);
        REPORT_TOKEN_DIAGNOSTIC(token,MSG_UNDEFINED_SYMBOL);
        return REPORT_EXPR_ERROR_PLAIN(0,0);
    }
    if((SYM_B(type,SYM_STORAGE_CLASS)>>3)==SC_TYPEDEF || (SYM_B(type,SYM_STORAGE_CLASS)>>3)==SC_TAG) {
        if(!SYM_W(type,SYM_NAME)) return REPORT_EXPR_ERROR_PLAIN(MSG_IMPROPER_USE_TYPEDEF,0);
        return REPORT_EXPR_ERROR(MSG_IMPROPER_USE_TYPEDEF_262,NAME_TEXT_COPY(SYM_W(type,SYM_NAME)),0L,0);
    }
    node=MAKE_SYMBOL_NODE(type);
    LOCATION(node)=where;
    return node;
}
#undef LW
#undef LOCATION


#define TOKEN (*(struct TokenRecord near *)&CURRENT_TOKEN_RECORD)
extern unsigned int CURRENT_TOKEN_RECORD;
extern unsigned int far pascal LOOKUP_NAME(unsigned int);
unsigned int far pascal BUILD_IDENTIFIER_NODE(unsigned int,struct TokenRecord far *,struct SourceLocation);

/* PARSE_IDENTIFIER: C form of a primary identifier: looks up the current name
   (CURRENT_TOKEN_VALUE is the token's value word: the name record), saves the token and
   its position, advances, and builds the node. */
static unsigned int near pascal PARSE_IDENTIFIER(void)
{
    unsigned int type;
    struct SourceLocation where;
#ifdef IDE
    unsigned int node;
#endif
    struct TokenRecord token;

    if(CURRENT_TOKEN!=TOK_IDENT) return REPORT_EXPR_ERROR_PLAIN(MSG_IDENTIFIER_EXPECTED,0);
#ifdef IDE
    if(!COMPILING) {        /* a name of the program being debugged */
        node=MAKE_DEBUG_NAME_NODE((unsigned int)CURRENT_TOKEN_VALUE,0,0);
        ADVANCE_TOKEN();
        return node;
    } else
#endif
    type=LOOKUP_NAME((unsigned int)CURRENT_TOKEN_VALUE);
    token=TOKEN;
    where.file=CURRENT_TOKEN_FILE;
    where.line=CURRENT_TOKEN_LINE;
    where.column=CURRENT_TOKEN_LOC_WORD3;
    ADVANCE_TOKEN();
    return BUILD_IDENTIFIER_NODE(type,&token,where);
}
#undef TOKEN


extern unsigned int far pascal CREATE_TYPE(unsigned int);

/* MAKE_STRING_TYPE: returns a new type "array of length chars", the type of a string literal. */
static unsigned int near pascal MAKE_STRING_TYPE(int length)
{
    register unsigned int type;

    type=CREATE_TYPE(TK_ARRAY);
    TYPE_W(type,TYPE_TARGET)=CHAR_TYPE;
    TYPE_L(type,TYPE_ARRAY_COUNT)=length;
    return type;
}


typedef struct { unsigned char bytes[10]; } RealBytes;
extern unsigned int far *BCC_TYPE_PTR;
extern unsigned int far pascal MAKE_REAL_CONSTANT(unsigned int,RealBytes far *);
extern void far pascal COLLECT_STRING_LITERAL(unsigned int far *,unsigned int far *);

/* PARSE_LITERAL: builds the node for the current constant token: a character constant
   (char in C++, int in C), an integer or floating constant (its type comes from the
   token's flags byte through BCC_TYPE_PTR), or a string literal: adjacent literals are
   joined into the data pool by COLLECT_STRING_LITERAL and the node refers to
   STRING_LITERAL_SYMBOL with the offset in EXPR_RIGHT. */
static unsigned int near pascal PARSE_LITERAL(void)
{
    unsigned int offset;
    unsigned int width;
    register unsigned int node;

    switch(CURRENT_TOKEN) {
    case TOK_CHAR_CONST:
        node=MAKE_INT_CONSTANT(CPP_MODE ? CHAR_TYPE : INT_TYPE,CURRENT_TOKEN_VALUE);
        break;
    case TOK_INT_CONST:
        node=MAKE_INT_CONSTANT(BCC_TYPE_PTR[CURRENT_TOKEN_FLAGS],CURRENT_TOKEN_VALUE);
        break;
    case TOK_FLOAT_CONST:
        /* the value of the current token, ten bytes */
        node=MAKE_REAL_CONSTANT(BCC_TYPE_PTR[CURRENT_TOKEN_FLAGS],(RealBytes far *)&CURRENT_TOKEN_VALUE);
        break;
    case TOK_STRING:
        if(!COMPILING) {
            ADVANCE_TOKEN();
            return REPORT_EXPR_ERROR_PLAIN(MSG_EXPRESSION_SYNTAX,0);
        }
        COLLECT_STRING_LITERAL(&offset,&width);
        node=MAKE_SYMBOL_NODE(STRING_LITERAL_SYMBOL);
        EXPR_B(node,EXPR_NODE_FLAGS)|=NODEF_ANALYSED;
        EXPR_W(node,EXPR_TYPE)=MAKE_STRING_TYPE(width);
        EXPR_W(node,EXPR_RIGHT)=offset;
        return node;
    }
    ADVANCE_TOKEN();
    return node;
}


struct DeclAttributes { signed char convention,distance,flags; };
extern void far pascal PARSE_DECL_SPECIFIERS(unsigned int,unsigned int far *,unsigned char far *,unsigned char far *,unsigned int far *,struct DeclAttributes far *,unsigned char far *);
#ifdef TC101    /* 1.01: one set of attributes */
extern void far pascal PARSE_DECLARATOR(unsigned int,unsigned int,unsigned int far *,unsigned int far *,unsigned int far *,unsigned int far *,struct DeclAttributes far *);
#else
extern void far pascal PARSE_DECLARATOR(unsigned int,unsigned int,unsigned int far *,unsigned int far *,unsigned int far *,unsigned int far *,struct DeclAttributes far *,struct DeclAttributes far *);
#endif

/* PARSE_TYPE_NAME: parses a type name (specifiers and an abstract declarator, as in a
   cast or sizeof) and returns the type. Storage classes, friend and virtual are not
   allowed. mode is passed on to the declaration parsers (3 for a type name). */
unsigned int far pascal PARSE_TYPE_NAME(unsigned int mode)
{
    unsigned int base;
    unsigned int type;
    unsigned int storage;
    unsigned int second_value;
    unsigned int third_value;
    unsigned int fourth_value;
    struct DeclAttributes spec;
    unsigned char is_friend;
    unsigned char is_virtual;
    unsigned char spare;

    base=INT_TYPE;
    PARSE_DECL_SPECIFIERS(mode,&storage,&is_friend,&is_virtual,&base,&spec,&spare);
    if(storage!=TOK_NONE || is_friend || is_virtual)
        REPORT_DIAGNOSTIC(MSG_STORAGE_CLASS_NOT_258,is_friend ? (char far *)STR_FRIEND_3 :
            is_virtual ? (char far *)STR_VIRTUAL_3 : NAME_TEXT_COPY(TOKEN_NAMES[storage]),0L);
#ifdef TC101
    PARSE_DECLARATOR(base,mode,&type,&second_value,&third_value,&fourth_value,&spec);
#else
    PARSE_DECLARATOR(base,mode,&type,&second_value,&third_value,&fourth_value,&spec,&spec);
#endif
    return type;
}


extern unsigned int TOKEN_TYPE;
extern void far pascal PEEK_TOKEN(void);
extern unsigned int far pascal TYPE_LOOKUP_FAR(unsigned int);

/* IS_CONSTRUCTOR_CALL_AHEAD: C++: nonzero if the current identifier names a type and is
   followed by '(', an explicit constructor call or functional cast "T(x)". */
static unsigned char near pascal IS_CONSTRUCTOR_CALL_AHEAD(void)
{
    if(CPP_MODE && CURRENT_TOKEN==TOK_IDENT) {
        PEEK_TOKEN();
        if(TOKEN_TYPE==TOK_LPAREN) return TYPE_LOOKUP_FAR((unsigned int)CURRENT_TOKEN_VALUE)!=0;
    }
    return 0;
}


extern unsigned char far pascal TOKEN_IS_TYPE_START(void far *);
#ifdef TC101
#define IS_PAREN_TYPE_NAME(mode) IS_PAREN_TYPE_NAME()    /* 1.01: as if with mode 3 */
extern unsigned char far pascal IS_PAREN_TYPE_NAME(void);
#else
extern unsigned char far pascal IS_PAREN_TYPE_NAME(unsigned int);
#endif

/* IS_CAST_AHEAD: called at '(' where an operand is expected: nonzero if a cast follows.
   In C a type keyword or type name after '(' is enough; in C++ the whole
   parenthesised part must be a type name (IS_PAREN_TYPE_NAME, LOOKAHD.C).
   '~' is excluded (a destructor call). */
static unsigned char far pascal IS_CAST_AHEAD(void)
{
    PEEK_TOKEN();
    if(!TOKEN_IS_TYPE_START((void far *)&TOKEN_TYPE) || TOKEN_TYPE==TOK_TILDE) return 0;
    return CPP_MODE ? IS_PAREN_TYPE_NAME(3) : 1;
}


extern unsigned int far pascal MAKE_CAST_NODE(unsigned int,unsigned int);
extern void far pascal REQUIRE_TOKEN_ELSE_ERROR(unsigned int,unsigned int);
unsigned int far pascal PARSE_TYPE_NAME(unsigned int);

/* PARSE_CAST_TYPE: reads "(type)" and returns a cast node whose operand is filled in
   when the cast is reduced. */
static unsigned int far pascal PARSE_CAST_TYPE(void)
{
    unsigned int result;

    ADVANCE_TOKEN();
    result=MAKE_CAST_NODE(PARSE_TYPE_NAME(3),0);
    REQUIRE_TOKEN_ELSE_ERROR(TOK_RPAREN,MSG_NO_MATCHING);
    return result;
}


extern long (far pascal *TOKEN_CONVERT)(long,int);
extern long far pascal TYPE_SIZE(unsigned int);
unsigned int far pascal PARSE_TYPE_NAME(unsigned int);

/* PARSE_SIZEOF_TYPE: after sizeof: for "sizeof(type)" returns the size as a size_t
   constant (a reference counts as the referred type; size 0 is an error).
   Otherwise returns 0 and sizeof is treated as a prefix operator on the
   expression that follows. */
static unsigned int near pascal PARSE_SIZEOF_TYPE(void)
{
    register unsigned int type;
    register unsigned int node;

    ADVANCE_TOKEN();
    PEEK_TOKEN();
    if(CURRENT_TOKEN==TOK_LPAREN && TOKEN_IS_TYPE_START((void far *)&TOKEN_TYPE)) {
        ADVANCE_TOKEN();
        type=PARSE_TYPE_NAME(3);
        if((EXPR_FLAGS[TYPE_W(type,TYPE_KIND)]&POINTER_KIND) && (TYPE_B(type,TYPE_ATTRS)&TYPEF_REFERENCE)) type=TYPE_W(type,TYPE_TARGET);
        if(!TYPE_SIZE(type)) REPORT_CURRENT_TOKEN(MSG_SIZE_TYPE_UNKNOWN_ZERO);
#ifdef TC101    /* 1.01: the size is not cut to the width of a size_t */
        node=MAKE_INT_CONSTANT(SIZE_T_TYPE,TYPE_SIZE(type));
#else
        node=MAKE_INT_CONSTANT(SIZE_T_TYPE,TOKEN_CONVERT(TYPE_SIZE(type),TYPE_W(SIZE_T_TYPE,TYPE_KIND)));
#endif
        REQUIRE_TOKEN_ELSE_ERROR(TOK_RPAREN,MSG_EXPECTED_233);
    } else node=0;
    return node;
}


unsigned int far pascal PARSE_ARGUMENT_LIST(unsigned int flag);
extern unsigned int far pascal MAKE_ADDR_OF_CONTEXT_NODE(void);
extern unsigned int far pascal PARSE_NEW_EXPRESSION(void);
extern unsigned int far pascal PARSE_TYPE_CONSTRUCTOR_CALL(void);
extern unsigned int far pascal PARSE_QUALIFIED_NAME(void);
extern unsigned int far pascal BUILD_THIS_NODE(unsigned int);
extern void far pascal SKIP_TO_SYNC_TOKEN(unsigned int);
#define STK(i) (*(unsigned int far *)MK_FP(OPERATOR_STACK_POOL,OPERATOR_STACK_OFFSET+(i)*2))
#define TOP() (OPERATOR_STACK_DEPTH<=0 ? TOK_NONE : STK(OPERATOR_STACK_DEPTH-1))

/* PARSE_EXPRESSION_PREC: parses one expression and returns its tree. allow_comma
   nonzero allows the comma operator at the top level (a comma expression); otherwise a
   comma outside parentheses, brackets and ?: ends the expression (as in an argument
   list). stop is the token the caller expects after the expression; it lets an
   unmatched ')' or ']' end the expression quietly and is the recovery point after an
   error.
   In the loop, for each token: node is an operand built from it (if any), kind says
   what to do with it (one of the PUSH_ numbers), tok is the operator code to push, prec
   its precedence, expect is 1 while an operand is expected next (so '(' groups or
   casts, '-' is unary, and so on), and hold means the current token must not be
   skipped. */
static unsigned int near pascal PARSE_EXPRESSION_PREC(unsigned char allow_comma,unsigned int stop)
{
    int parens;
    int brackets;
    int questions;
    unsigned char prec;
    unsigned int result;
    int kind;
    unsigned char expect;
    unsigned char hold;
    unsigned int saved_list;
    unsigned int saved_offset;
    unsigned int saved_base;
    int saved_depth;
    unsigned char again;
    register int tok;
    register unsigned int node;

    if(!(TYPE_FLAGS[CURRENT_TOKEN]&EXPR_START_FLAG_MASK) && (COMPILING || CURRENT_TOKEN!=TOK_DOT)) {
        result=REPORT_EXPR_ERROR_PLAIN(MSG_EXPRESSION_EXPECTED,0);
        IN_ERROR_RECOVERY=1;
    } else {
        saved_offset=OPERATOR_STACK_OFFSET;
        saved_list=OPERAND_LIST_HEAD;
        saved_base=OPERAND_LIST_BASE;
        saved_depth=OPERATOR_STACK_DEPTH;
        INIT_EXPR_PARSER();
        parens=0;
        brackets=0;
        questions=0;
        expect=1;
        do {
            node=0;
            kind=PUSH_OPERATOR_ONLY;
            tok=CURRENT_TOKEN;
            hold=0;
            prec=PREC_END;
            switch(tok) {
            case TOK_CHAR:
            case TOK_SHORT:
            case TOK_INT:
            case TOK_UNSIGNED:
            case TOK_SIGNED:
            case TOK_LONG:
            case TOK_FLOAT:
            case TOK_DOUBLE:
            case TOK_VOID:
                if(CPP_MODE && (PEEK_TOKEN(),TOKEN_TYPE)==TOK_LPAREN) {
                    node=PARSE_TYPE_CONSTRUCTOR_CALL();
                    kind=PUSH_VALUE;
                    expect=0;
                    prec=PREC_OPERAND;
                } else {
                    REPORT_CURRENT_TOKEN(MSG_EXPRESSION_SYNTAX);
                    ADVANCE_TOKEN();
                    IN_ERROR_RECOVERY=1;
                }
                break;
            /* "..." as an operand: probably the address of the variable arguments,
               built by MAKE_ADDR_OF_CONTEXT_NODE. */
            case TOK_ELLIPSIS:
                node=MAKE_ADDR_OF_CONTEXT_NODE();
                ADVANCE_TOKEN();
                kind=PUSH_VALUE;
                expect=0;
                prec=PREC_OPERAND;
                break;
            /* '::' starts ::delete, ::new or a qualified name. */
            case TOK_SCOPE:
                PEEK_TOKEN();
                if(TOKEN_TYPE==TOK_DELETE) {
                    ADVANCE_TOKEN();
                    tok=OPR_GLOBAL_DELETE;
                    prec=PREC_PREFIX;
                    expect=1;
                    break;
                }
                PEEK_TOKEN();
                if(TOKEN_TYPE==TOK_NEW) {
                    node=PARSE_NEW_EXPRESSION();
                    kind=PUSH_VALUE;
                    prec=PREC_OPERAND;
                    expect=0;
                    break;
                }
                /* fall through */
            case TOK_IDENT:
            case TOK_OPERATOR:
                if(IS_CONSTRUCTOR_CALL_AHEAD()) node=PARSE_TYPE_CONSTRUCTOR_CALL();
                else node=CPP_MODE ? PARSE_QUALIFIED_NAME() : PARSE_IDENTIFIER();
                kind=PUSH_VALUE;
                expect=0;
                prec=PREC_OPERAND;
                break;
            case TOK_THIS:
                kind=PUSH_VALUE;
#ifdef IDE
                if(!COMPILING) node=MAKE_DEBUG_NAME_NODE(THIS_NAME,0,0);
                else
#endif
                if(CTOR_THIS_SYMBOL==0) node=REPORT_EXPR_ERROR_PLAIN(MSG_THIS_CAN_ONLY_USED,0);
                else node=BUILD_THIS_NODE(CTOR_THIS_SYMBOL);
                ADVANCE_TOKEN();
                expect=0;
                prec=PREC_OPERAND;
                break;
            case TOK_INT_CONST:
            case TOK_FLOAT_CONST:
            case TOK_STRING:
            case TOK_CHAR_CONST:
                node=PARSE_LITERAL();
                kind=PUSH_VALUE;
                expect=0;
                prec=PREC_OPERAND;
                break;
            case TOK_NEW:
                node=PARSE_NEW_EXPRESSION();
                kind=PUSH_VALUE;
                expect=0;
                prec=PREC_OPERAND;
                break;
            case TOK_DOT:
#ifdef IDE
                if(!COMPILING && expect && (PEEK_TOKEN(),TOKEN_TYPE)==TOK_IDENT) {
                    node=PARSE_MODULE_NAME();
                    kind=PUSH_VALUE;
                    expect=0;
                    prec=PREC_OPERAND;
                    break;
                }
#endif
            case TOK_ARROW:
                kind=PUSH_MEMBER;
                expect=0;
                prec=BINARY_PRECEDENCE_BY_TOKEN[tok];
                break;
            case TOK_DOT_STAR:
            case TOK_ARROW_STAR:
                prec=BINARY_PRECEDENCE_BY_TOKEN[tok];
                if(!CPP_MODE) {
                    REPORT_DIAGNOSTIC(MSG_ONLY_ALLOWED_C,NAME_TEXT_COPY(TOKEN_NAMES[tok]),0L);
                    IN_ERROR_RECOVERY=1;
                    ADVANCE_TOKEN();
                }
                if(expect) {
                    if(CPP_MODE) REPORT_CURRENT_TOKEN(MSG_EXPRESSION_SYNTAX);
                    IN_ERROR_RECOVERY=1;
                    ADVANCE_TOKEN();
                }
                expect=1;
                break;
            case TOK_DELETE:
#ifdef IDE
                if(!COMPILING) _REPORT_ERROR(MSG_NO_NEW_AND_DELETE);
                else ;     /* match: does nothing, but the IDE has the extra jump it gives. Probably a macro
                               of Borland's that ended in else (inferred) */
#endif
                expect=1;
                prec=PREC_PREFIX;
                break;
            case TOK_SIZEOF:
                node=PARSE_SIZEOF_TYPE();
                if(node==0) {
                    hold=1;
                    expect=1;
                    prec=PREC_PREFIX;
                } else {
                    kind=PUSH_VALUE;
                    expect=0;
                    prec=PREC_OPERAND;
                }
                break;
            /* ',': falls out with PREC_END unless a comma operator is allowed here. */
            case TOK_COMMA:
                if(allow_comma || parens || brackets || questions) {
                    expect=1;
                    prec=BINARY_PRECEDENCE_BY_TOKEN[tok];
                }
                break;
            case TOK_QUESTION:
                questions++;
                expect=1;
                prec=BINARY_PRECEDENCE_BY_TOKEN[tok];
                break;
            case TOK_LPAREN:
                if(expect && IS_CAST_AHEAD()) {
                    tok=OPR_CAST;
                    node=PARSE_CAST_TYPE();
                    hold=1;
                    prec=PREC_PREFIX;
                } else if(expect) {
                    tok=TOK_LPAREN;
                    parens++;
                    prec=BINARY_PRECEDENCE_BY_TOKEN[TOK_LPAREN];
                } else {
                    tok=OPR_CALL;
                    node=PARSE_ARGUMENT_LIST(1);
                    kind=PUSH_CALL;
                    prec=PREC_OPERAND;
                }
                break;
            case TOK_RPAREN:
                if(parens==0) {
                    if(stop==TOK_RPAREN || stop==TOK_RBRACKET) hold=1;
                    else {
                        REPORT_CURRENT_TOKEN(MSG_UNEXPECTED_CHECK);
                        IN_ERROR_RECOVERY=1;
                    }
                    tok=TOK_NONE;
                } else {
                    parens--;
                    expect=0;
                    prec=BINARY_PRECEDENCE_BY_TOKEN[tok];
                }
                break;
            case TOK_LBRACKET:
                brackets++;
                if(expect && (TOP()==TOK_DELETE || TOP()==OPR_GLOBAL_DELETE)) tok=OPR_DELETE_BRACKET;
                expect=1;
                prec=BINARY_PRECEDENCE_BY_TOKEN[TOK_LBRACKET];
                break;
            case TOK_RBRACKET:
                if(brackets==0) {
                    if(stop==TOK_RPAREN || stop==TOK_RBRACKET) hold=1;
                    else {
                        REPORT_CURRENT_TOKEN(MSG_EXPRESSION_SYNTAX);
                        IN_ERROR_RECOVERY=1;
                    }
                    tok=TOK_NONE;
                } else {
                    brackets--;
                    expect=TOP()==OPR_DELETE_BRACKET;
                    prec=BINARY_PRECEDENCE_BY_TOKEN[tok];
                }
                break;
            case TOK_COLON:
                if(questions==0) {
                    if(stop==TOK_COLON) hold=1;
                    else {
                        REPORT_CURRENT_TOKEN(MSG_UNEXPECTED_FOUND);
                        IN_ERROR_RECOVERY=1;
                    }
                } else {
                    questions--;
                    expect=1;
                    prec=BINARY_PRECEDENCE_BY_TOKEN[TOK_COLON];
                }
                break;
            case TOK_INC:
                if(!expect) {
                    tok=OPR_POST_INC;
                    prec=PREC_POSTFIX;
                } else prec=PREC_PREFIX;
                break;
            case TOK_DEC:
                if(!expect) {
                    tok=OPR_POST_DEC;
                    prec=PREC_POSTFIX;
                } else prec=PREC_PREFIX;
                break;
            case TOK_PLUS:
                if(expect) {
                    tok=OPR_UNARY_PLUS;
                    prec=PREC_PREFIX;
                } else prec=BINARY_PRECEDENCE_BY_TOKEN[tok];
                expect=1;
                break;
            case TOK_AMPERSAND:
                if(expect) {
                    tok=OPR_ADDRESS_OF;
                    prec=PREC_PREFIX;
                } else prec=BINARY_PRECEDENCE_BY_TOKEN[tok];
                expect=1;
                break;
            case TOK_STAR:
                if(expect) {
                    tok=OPR_INDIRECTION;
                    prec=PREC_PREFIX;
                } else prec=BINARY_PRECEDENCE_BY_TOKEN[tok];
                expect=1;
                break;
            case TOK_MINUS:
                if(expect) {
                    tok=OPR_NEGATE;
                    prec=PREC_PREFIX;
                } else prec=BINARY_PRECEDENCE_BY_TOKEN[tok];
                expect=1;
                break;
            default:
                prec=BINARY_PRECEDENCE_BY_TOKEN[tok];
                if(expect) {
                    prec=PREFIX_PRECEDENCE_BY_TOKEN[tok];
                    if(prec==PREC_NOT_PREFIX) {
                        REPORT_CURRENT_TOKEN(MSG_EXPRESSION_SYNTAX);
                        IN_ERROR_RECOVERY=1;
                        ADVANCE_TOKEN();
                    }
                }
                expect=1;
                break;
            }
            /* Reduce what binds tighter, then push this token's part. */
            while(!IN_ERROR_RECOVERY && STACK_PRECEDENCE_BY_OP[TOP()]<=prec) REDUCE_OPERATOR();
            if(IN_ERROR_RECOVERY) prec=PREC_END;
            else switch(kind) {
            case PUSH_VALUE:
                OPERAND_LIST_HEAD=MAKE_LIST_NODE(node,OPERAND_LIST_HEAD);
                break;
            case PUSH_MEMBER:
                OPERAND_LIST_HEAD=MAKE_LIST_NODE(PARSE_MEMBER_OPERATOR(),OPERAND_LIST_HEAD);
                break;
            case PUSH_CALL:
                PUSH_OPERATOR(tok);
                OPERAND_LIST_HEAD=MAKE_LIST_NODE(node,OPERAND_LIST_HEAD);
                break;
            default:
                if(prec!=PREC_END) {
                    if(tok!=TOK_NONE) PUSH_OPERATOR(tok);
                    if(node) OPERAND_LIST_HEAD=MAKE_LIST_NODE(node,OPERAND_LIST_HEAD);
                    if(!hold) ADVANCE_TOKEN();
                }
                break;
            }
        } while(prec!=PREC_END);
        result=POP_OPERAND();
        if(!END_EXPR_PARSER()) {
            if(EXPR_W(result,EXPR_OP)!=0) result=REPORT_EXPR_ERROR_PLAIN(MSG_EXPRESSION_SYNTAX,result);
            IN_ERROR_RECOVERY=1;
        }
        OPERAND_LIST_BASE=saved_base;
        OPERATOR_STACK_DEPTH=saved_depth;
        OPERATOR_STACK_OFFSET=saved_offset;
        OPERAND_LIST_HEAD=saved_list;
    }
    /* Recovery: skip to the stop token, stepping over the closing parts of
       groups that were open in the failed expression. */
    if(IN_ERROR_RECOVERY) {
        /* parens and brackets are unset here when the TYPE_FLAGS test failed */
        do {
            SKIP_TO_SYNC_TOKEN(stop);
            if(CURRENT_TOKEN==TOK_RPAREN) parens=parens-1;
            if(CURRENT_TOKEN==TOK_RBRACKET) brackets=brackets-1;
            again=CURRENT_TOKEN==stop &&
                (CURRENT_TOKEN==TOK_RPAREN && parens>0 || CURRENT_TOKEN==TOK_RBRACKET && brackets>0);
            if(again) ADVANCE_TOKEN();
        } while(again);
    }
    return result;
}
#undef STK
#undef TOP


/* PARSE_ASSIGNMENT_EXPR: parses an expression without a top-level comma operator. */
unsigned int far pascal PARSE_ASSIGNMENT_EXPR(unsigned int stop)
{
    return PARSE_EXPRESSION_PREC(0,stop);
}


/* PARSE_COMMA_EXPRESSION: parses a full expression, comma operator included. */
unsigned int far pascal PARSE_COMMA_EXPRESSION(unsigned int stop)
{
    return PARSE_EXPRESSION_PREC(1,stop);
}


/* PARSE_ARGUMENT_LIST: parses "(arg, arg, ...)" and returns a chain of list nodes, one
   per argument (EXPR_RIGHT the argument, EXPR_LEFT the next), or 0 for "()". is_call
   picks the message for a missing ')'. */
unsigned int far pascal PARSE_ARGUMENT_LIST(unsigned int is_call)
{
    register unsigned int tail;
    register unsigned int head;

    head=0;
    REQUIRE_TOKEN_ELSE_ERROR(TOK_LPAREN,MSG_OPEN_PAREN_EXPECTED);
    if(CURRENT_TOKEN!=TOK_RPAREN) {
        head=MAKE_LIST_NODE(PARSE_EXPRESSION_PREC(0,TOK_RPAREN),0);
        tail=head;
        while(CURRENT_TOKEN==TOK_COMMA) {
            ADVANCE_TOKEN();
            EXPR_W(tail,EXPR_LEFT)=MAKE_LIST_NODE(PARSE_EXPRESSION_PREC(0,TOK_RPAREN),0);
            tail=EXPR_W(tail,EXPR_LEFT);
        }
        EXPR_W(tail,EXPR_LEFT)=0;
    }
    REQUIRE_TOKEN_ELSE_ERROR(TOK_RPAREN,is_call ? MSG_FUNCTION_CALL_MISSING : MSG_EXPECTED_233);
    return head;
}


struct Pool { unsigned int segment,step,unit,used; };
#define POOL(name) (*(struct Pool near *)&(name))
extern unsigned int far pascal POOL_INIT(unsigned int far *,unsigned int);

#ifndef IDE       /* the IDE has it in another segment */
/* RESET_EXPR_PARSER: resets the operator stack pool and both stacks for a new compile
   (called from INIT_PARSER). */
void far pascal RESET_EXPR_PARSER(void)
{
    POOL(OPERATOR_STACK_POOL).unit=POOL(OPERATOR_STACK_POOL).step=0;
    POOL(OPERATOR_STACK_POOL).used=0;
    POOL_INIT(&OPERATOR_STACK_POOL,0);
    OPERATOR_STACK_OFFSET=0;
    OPERAND_LIST_HEAD=0;
    OPERAND_LIST_BASE=0;
}
#endif
#undef POOL
