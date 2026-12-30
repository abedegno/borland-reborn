/* target: ovr091_C234UNIT */
/* opts: -mm -O -Z -p -Y -y */
/* Role: expressions: expression node pool: allocate/free nodes and trees, constants,
   temporaries, null pointer constants, copying and comparing trees. Entry points:
   ALLOC_EXPR_NODE, RESET_EXPR_POOL_ALT, FREE_EXPR_TREE, FREE_EXPR_NODE, MAKE_LIST_NODE,
   MAKE_INT_CONSTANT, MAKE_REAL_CONSTANT, MAKE_SYMBOL_NODE (+29 more). Map of all sources:
   docs/SOURCE-MAP.md. */
/* Overview: the basic toolkit for expression trees in the C++-mode front end (the
   STMTCPP.C side; the C-mode side has its own in expr/EXPRMAKE.C). Expression nodes are
   records in EXPR_POOL_SEG (fields EXPR_*: operator, type, flags, left and right
   operand, source position). This file allocates and frees them (ALLOC_EXPR_NODE,
   FREE_EXPR_TREE), builds the common node shapes (constants, symbol leaves, unary,
   binary, cast, call and list nodes), creates compiler temporaries, and answers
   questions about trees: is it an lvalue, free of side effects, a constant, a link-time
   constant, are two trees equal; it also copies trees.
   Things to know:
   - MAKE_UNARY_NODE, MAKE_BINARY_NODE and MAKE_CONDITIONAL_NODE take a token code
     (TOKEN.H, e.g. TOK_STAR), not an operator; TOKEN_TO_OPERATOR turns it into an EOP_*
     operator through TOKEN_OPERATOR_CODE. Nodes they make get NODEF_OPERATOR, "not
     analysed yet, may be an overloaded operator". The other constructors store operator
     numbers directly.
   - Operator 0 is an error node.
   - EXPR_OP_FLAGS[op] bits used here: 4 = leaf (its left/right words are data, not
     children), 1 = has a side effect, 2 = commutative.
   - SYM_STORAGE_CLASS >> 3 as used here: < 5 has a static address, 5 automatic, 6
     probably register, 9 a constant (probably an enumerator).
   - CPP_MODE is the C++ mode flag; INT_TYPE is the int type. */
#include <dos.h>
#include "RTL.H"
#include "DATA.H"
#include "SYMCLASS.H"
#include "TOKEN.H"
#include "EXPROP.H"
#include "POOL.H"
#include "MSG.H"
#include "IDE.H"

unsigned int far pascal ALLOC_EXPR_NODE(void);
unsigned int far pascal MAKE_LIST_NODE(unsigned int item,unsigned int next);
unsigned int far pascal MAKE_SYMBOL_NODE(unsigned int symbol);
unsigned char far pascal IS_LVALUE(register unsigned int expression);


/* TOKEN_TO_OPERATOR: maps token op to its binary operator, or with unary set to the
   unary operator of the same token: + to EOP_POS, - to EOP_NEG, * to EOP_DEREF, & to
   EOP_ADDR, and ^, which is no unary operator of the language, to EOP_REF_DEREF. */
#ifdef TC101       /* 1.01 keeps the token in no register */
static unsigned int far pascal TOKEN_TO_OPERATOR(unsigned int op,unsigned char unary)
#else
static unsigned int far pascal TOKEN_TO_OPERATOR(register unsigned int op,unsigned char unary)
#endif
{
    register unsigned int code;

    code=TOKEN_OPERATOR_CODE[op];
    if(!unary)
        return code;
    switch(code) {
    case EOP_ADD:
        return EOP_POS;
    case EOP_SUB:
        return EOP_NEG;
    case EOP_MUL:
        return EOP_DEREF;
    case EOP_AND:
        return EOP_ADDR;
    case EOP_XOR:
        return EOP_REF_DEREF;
    }
    return code;
}


extern unsigned int  EXPR_POOL_SEG;
extern unsigned int far pascal POOL_ALLOC_REUSE(unsigned int far *,unsigned int);

#ifndef IDE     /* the IDE keeps these with other much used functions in one segment */
/* ALLOC_EXPR_NODE: returns a new zeroed node stamped with the current token's source
   position (file, line, third word) for later diagnostics. */
unsigned int far pascal ALLOC_EXPR_NODE(void)
{
    unsigned int node;

    node=POOL_ALLOC_REUSE(&EXPR_POOL_SEG,0x1A);
    RTL_MEMSET(MK_FP(EXPR_POOL_SEG,node),0,0x1A);
    EXPR_W(node,EXPR_SRC_FILE)=CURRENT_TOKEN_FILE;
    EXPR_W(node,EXPR_SRC_LINE)=CURRENT_TOKEN_LINE;
    EXPR_W(node,EXPR_SRC_WORD3)=CURRENT_TOKEN_LOC_WORD3;
    return node;
}
#endif


/* RESET_EXPR_POOL_ALT: empties the whole expression pool at once (same body as
   C_RESET_NODES in expr/EXPRMAKE.C). */
void far pascal RESET_EXPR_POOL_ALT(void)
{
    EXPR_POOL_USED=0;
    EXPR_POOL_UNIT=2;
}


extern void far pascal POOL_FREE_ITEM(unsigned int far *,unsigned int);

#ifndef IDE     /* also in the IDE's segment of much used functions */
/* FREE_EXPR_TREE: frees every node of a tree without recursion. A node with a right
   operand is pushed on a stack threaded through its own EXPR_RIGHT word (variable
   stack) while the right subtree is freed; when it is popped its right word is cleared
   and the loop frees it and follows its left operand. Leaf nodes (OPF_LEAF) are freed
   without looking at their operand words. */
void far pascal FREE_EXPR_TREE(register unsigned int node)
{
    register unsigned int stack;
    unsigned int next;

    stack=0;
    for(;;) {
        if(node==0) {
            if(stack==0)
                return;
            node=stack;
            stack=EXPR_W(node,EXPR_RIGHT);
            EXPR_W(node,EXPR_RIGHT)=0;
        }
        if(EXPR_OP_FLAGS[EXPR_W(node,EXPR_OP)]&OPF_LEAF) {
            POOL_FREE_ITEM(&EXPR_POOL_SEG,node);
            node=0;
        } else if(EXPR_W(node,EXPR_RIGHT)!=0) {
#ifdef TC101    /* 1.01: a variable of its own, in DX */
            unsigned int right;

            right=EXPR_W(node,EXPR_RIGHT);
            EXPR_W(node,EXPR_RIGHT)=stack;
            stack=node;
            node=right;
#else
            next=EXPR_W(node,EXPR_RIGHT);
            EXPR_W(node,EXPR_RIGHT)=stack;
            stack=node;
            node=next;
#endif
        } else {
            next=node;
            node=EXPR_W(node,EXPR_LEFT);
            POOL_FREE_ITEM(&EXPR_POOL_SEG,next);
        }
    }
}


/* FREE_EXPR_NODE: returns one expression node to EXPR_POOL_SEG. */
void far pascal FREE_EXPR_NODE(unsigned int node)
{
    POOL_FREE_ITEM(&EXPR_POOL_SEG,node);
}


/* MAKE_LIST_NODE: one cell (EOP_LIST, type void) of an argument list: EXPR_RIGHT is the
   item, EXPR_LEFT the next cell. */
unsigned int far pascal MAKE_LIST_NODE(unsigned int item,unsigned int next)
{
    unsigned int node;

    node=ALLOC_EXPR_NODE();
    EXPR_W(node,EXPR_OP)=EOP_LIST;
    EXPR_W(node,EXPR_TYPE)=VOID_TYPE;
    EXPR_W(node,EXPR_RIGHT)=item;
    EXPR_W(node,EXPR_LEFT)=next;
    return node;
}
#endif


/* MAKE_INT_CONSTANT: integer constant node of the given type and value, already marked
   analysed. */
unsigned int far pascal MAKE_INT_CONSTANT(unsigned int type,long value)
{
    unsigned int node;

    node=ALLOC_EXPR_NODE();
    EXPR_W(node,EXPR_OP)=EOP_CONST;
    EXPR_W(node,EXPR_TYPE)=type;
    EXPR_B(node,EXPR_NODE_FLAGS)=NODEF_ANALYSED;
    EXPR_L(node,EXPR_VALUE)=value;
    return node;
}

#ifdef IDE_GATHERED     /* only in the IDE */
extern unsigned char (far pascal *GET_TYPE_KIND_HOOK)(unsigned int);
/* MAKE_DEBUG_VALUE_NODE: a node with EOP_CONST, the type and a value, probably the
   address of a variable of the debugged program (inferred). The fields are set one by
   one here. */
unsigned int far pascal MAKE_DEBUG_VALUE_NODE(unsigned int type,long value)
{
    unsigned int node;

    node=POOL_ALLOC((unsigned int far *)&EXPR_POOL_SEG,0x14);
    EXPR_W(node,EXPR_TYPE)=type;
    EXPR_W(node,EXPR_OP)=EOP_CONST;
    EXPR_W(node,EXPR_QUAL_FLAGS)=0;
    EXPR_B(node,EXPR_NODE_FLAGS)=0;
    EXPR_B(node,EXPR_NODE_FLAGS2)=0;
    if(type) EXPR_W(node,EXPR_KIND)=GET_TYPE_KIND_HOOK(type);
    else EXPR_W(node,EXPR_KIND)=TK_UNDEFINED;
    EXPR_L(node,EXPR_VALUE)=value;
    return node;
}
#endif


typedef struct { unsigned char bytes[10]; } RealBytes;

/* MAKE_REAL_CONSTANT: floating constant node (EOP_REAL_CONST) holding the 10-byte long
   double *value. */
unsigned int far pascal MAKE_REAL_CONSTANT(unsigned int type,RealBytes far *value)
{
    unsigned int node;

    node=ALLOC_EXPR_NODE();
    EXPR_W(node,EXPR_OP)=EOP_REAL_CONST;
    EXPR_W(node,EXPR_TYPE)=type;
    EXPR_B(node,EXPR_NODE_FLAGS)=NODEF_ANALYSED;
    RTL_MEMMOVE(MK_FP(EXPR_POOL_SEG,node+EXPR_LEFT),value,10);
    return node;
}


#ifndef IDE     /* also in the IDE's segment of much used functions */
/* MAKE_SYMBOL_NODE: leaf (EOP_SYMBOL) naming symbol, not yet analysed. */
unsigned int far pascal MAKE_SYMBOL_NODE(unsigned int symbol)
{
    unsigned int node;

    node=ALLOC_EXPR_NODE();
    EXPR_W(node,EXPR_OP)=EOP_SYMBOL;
    EXPR_W(node,EXPR_LEFT)=symbol;
    EXPR_W(node,EXPR_RIGHT)=0;
    EXPR_W(node,EXPR_SCOPE_CLASS)=0;
    return node;
}
#endif


/* MAKE_MEMBER_NAME_NODE: EOP_MEMBER_NAME leaf for a member name; kind goes to
   EXPR_NAME_KIND (2 for a conversion operator). */
unsigned int far pascal MAKE_MEMBER_NAME_NODE(unsigned int symbol,unsigned int kind)
{
    unsigned int node;

    node=ALLOC_EXPR_NODE();
    EXPR_W(node,EXPR_OP)=EOP_MEMBER_NAME;
    EXPR_W(node,EXPR_LEFT)=symbol;
    EXPR_W(node,EXPR_RIGHT)=0;
    EXPR_W(node,EXPR_SCOPE_CLASS)=0;
    EXPR_W(node,EXPR_NAME_KIND)=kind;
    return node;
}


/* MAKE_FIELD_REF_NODE: EOP_FIELD_REF leaf holding member in EXPR_LEFT. */
unsigned int far pascal MAKE_FIELD_REF_NODE(unsigned int member)
{
    unsigned int node;

    node=ALLOC_EXPR_NODE();
    EXPR_W(node,EXPR_OP)=EOP_FIELD_REF;
    EXPR_W(node,EXPR_LEFT)=member;
    EXPR_W(node,EXPR_RIGHT)=0;
    return node;
}


struct SourceLocation { unsigned int file,line,column; };

/* MAKE_MEMBER_NODE: EOP_MEMBER node for a class member: type, offset (MEMB_VALUE), name
   and, for a bitfield (MEMBF_BIT_FIELD), the shift and width with NODEF_BIT_FIELD.
   location is the source position to give the node. */
unsigned int far pascal MAKE_MEMBER_NODE(register unsigned int member,struct SourceLocation location)
{
    register unsigned int node;

    node=ALLOC_EXPR_NODE();
    EXPR_B(node,EXPR_NODE_FLAGS)=NODEF_ANALYSED;
    EXPR_W(node,EXPR_OP)=EOP_MEMBER;
    *(struct SourceLocation far *)MK_FP(EXPR_POOL_SEG,node+EXPR_SRC_FILE)=location;
    EXPR_W(node,EXPR_TYPE)=MEMBER_W(member,MEMB_TYPE);
    EXPR_W(node,EXPR_LEFT)=MEMBER_W(member,MEMB_VALUE);
    EXPR_B(node,EXPR_MEMB_BIT_SHIFT)=0;
    EXPR_B(node,EXPR_MEMB_BIT_WIDTH)=0;
    EXPR_W(node,EXPR_MEMBER_NAME)=MEMBER_W(member,MEMB_NAME);
    if(MEMBER_B(member,MEMB_FLAGS)&MEMBF_BIT_FIELD) {
        EXPR_B(node,EXPR_NODE_FLAGS)|=NODEF_BIT_FIELD;
        EXPR_B(node,EXPR_MEMB_BIT_SHIFT)=MEMBER_B(member,MEMB_BITFIELD)&7;
        EXPR_B(node,EXPR_MEMB_BIT_WIDTH)=MEMBER_B(member,MEMB_BITFIELD)>>3;
    }
    EXPR_W(node,EXPR_TYPE)=MEMBER_W(member,MEMB_TYPE);    /* bug (read, not run): stored a second time, without effect */
    return node;
}


unsigned int far pascal MAKE_UNARY_NODE(unsigned int,unsigned int);
extern unsigned int far pascal MAKE_POINTER_TYPE(unsigned int,unsigned int,unsigned char);

/* MAKE_ADDR_OF_CONTEXT_NODE: builds "& <EOP_ELLIPSIS leaf of type int>" with type
   pointer-to-int, both marked analysed. EOP_ELLIPSIS is the leaf that the C-mode parser
   (STUNARY in expr/EXPRPARS.C) builds for the token "..." inside a variadic function,
   as Turbo C's va_start uses it: its address is the start of the unnamed arguments. */
unsigned int far pascal MAKE_ADDR_OF_CONTEXT_NODE(void)
{
    unsigned int node;

    node=ALLOC_EXPR_NODE();
    EXPR_W(node,EXPR_OP)=EOP_ELLIPSIS;
    EXPR_W(node,EXPR_LEFT)=0;
    EXPR_W(node,EXPR_RIGHT)=0;
    EXPR_W(node,EXPR_SCOPE_CLASS)=0;
    EXPR_W(node,EXPR_TYPE)=INT_TYPE;
    EXPR_B(node,EXPR_NODE_FLAGS)=NODEF_ANALYSED;
    node=MAKE_UNARY_NODE(TOK_AMPERSAND,node);
    EXPR_W(node,EXPR_TYPE)=MAKE_POINTER_TYPE(INT_TYPE,0,0);
    EXPR_B(node,EXPR_NODE_FLAGS)=NODEF_ANALYSED;
    return node;
}


/* MAKE_UNARY_NODE: unanalysed unary node for token op applied to operand. */
unsigned int far pascal MAKE_UNARY_NODE(unsigned int op,unsigned int operand)
{
    unsigned int node;

    node=ALLOC_EXPR_NODE();
    EXPR_B(node,EXPR_NODE_FLAGS)=NODEF_OPERATOR;
    EXPR_W(node,EXPR_OP)=TOKEN_TO_OPERATOR(op,1);
    EXPR_W(node,EXPR_LEFT)=operand;
    EXPR_W(node,EXPR_RIGHT)=0;
    return node;
}


/* MAKE_BINARY_NODE: unanalysed binary node for token op. */
unsigned int far pascal MAKE_BINARY_NODE(unsigned int op,unsigned int left,unsigned int right)
{
    unsigned int node;

    node=ALLOC_EXPR_NODE();
    EXPR_B(node,EXPR_NODE_FLAGS)=NODEF_OPERATOR;
    EXPR_W(node,EXPR_OP)=TOKEN_TO_OPERATOR(op,0);
    EXPR_W(node,EXPR_LEFT)=left;
    EXPR_W(node,EXPR_RIGHT)=right;
    return node;
}


/* MAKE_CONDITIONAL_NODE: builds left op (first : second); with op = '?' this is the
   conditional expression. */
unsigned int far pascal MAKE_CONDITIONAL_NODE(unsigned int op,unsigned int left,
    unsigned int first,unsigned int second)
{
    unsigned int node;

    node=MAKE_BINARY_NODE(TOK_COLON,first,second);
    node=MAKE_BINARY_NODE(op,left,node);
    return node;
}


/* MAKE_CAST_NODE: cast (EOP_CAST) of operand to type, taking the operand's source
   position. */
unsigned int far pascal MAKE_CAST_NODE(unsigned int type,register unsigned int operand)
{
    register unsigned int node;

    node=ALLOC_EXPR_NODE();
    EXPR_W(node,EXPR_OP)=EOP_CAST;
    EXPR_W(node,EXPR_LEFT)=operand;
    EXPR_W(node,EXPR_RIGHT)=0;
    EXPR_W(node,EXPR_TYPE)=type;
    if(operand)
        *(struct SourceLocation far *)MK_FP(EXPR_POOL_SEG,node+EXPR_SRC_FILE)=
            *(struct SourceLocation far *)MK_FP(EXPR_POOL_SEG,operand+EXPR_SRC_FILE);
    return node;
}


/* MAKE_CALL_NODE: call (EOP_CALL) of function with up to five arguments (0 = absent),
   chained into a MAKE_LIST_NODE list in EXPR_RIGHT. Used for calls the compiler
   generates itself. */
unsigned int far pascal MAKE_CALL_NODE(unsigned int function,unsigned int first_arg,unsigned int second_arg,
    unsigned int third_arg,unsigned int fourth_arg,unsigned int fifth_arg)
{
    unsigned int list;
    unsigned int node;

    node=ALLOC_EXPR_NODE();
    EXPR_W(node,EXPR_OP)=EOP_CALL;
    EXPR_W(node,EXPR_LEFT)=function;
    list=0;
    if(fifth_arg!=0)
        list=MAKE_LIST_NODE(fifth_arg,list);
    if(fourth_arg!=0)
        list=MAKE_LIST_NODE(fourth_arg,list);
    if(third_arg!=0)
        list=MAKE_LIST_NODE(third_arg,list);
    if(second_arg!=0)
        list=MAKE_LIST_NODE(second_arg,list);
    if(first_arg!=0)
        list=MAKE_LIST_NODE(first_arg,list);
    EXPR_W(node,EXPR_RIGHT)=list;
    return node;
}


extern unsigned int far pascal ANALYZE_AND_DECAY(unsigned int,unsigned int);
extern unsigned int far pascal SIMPLIFY_EXPRESSION(unsigned int,unsigned char);
extern void far pascal QUEUE_DEFERRED_SYMBOL(unsigned int);

/* BUILD_SYMBOL_EXPR: builds, analyses and simplifies the expression for one symbol
   (with TOK_XOR as its unary operator), with CURRENT_CLASS_TYPE set to the symbol's
   class for a member. Marks the symbol used (SYM_FLAGS 4); in C++ a function is also
   queued with QUEUE_DEFERRED_SYMBOL, probably so its body is generated later. */
unsigned int far pascal BUILD_SYMBOL_EXPR(register unsigned int symbol)
{
    unsigned int saved;
    unsigned int result;

    saved=CURRENT_CLASS_TYPE;
    CURRENT_CLASS_TYPE=(SYM_B(symbol,SYM_FLAGS)&SFLAG_MEMBER) ? SYM_W(SYM_W(symbol,SYM_OWNER_CLASS),SYM_TYPE) : 0;
    result=SIMPLIFY_EXPRESSION(ANALYZE_AND_DECAY(MAKE_UNARY_NODE(TOK_XOR,MAKE_SYMBOL_NODE(symbol)),0),0);
    SYM_B(symbol,SYM_FLAGS)|=SFLAG_USED;
    if(CPP_MODE && TYPE_W(SYM_W(symbol,SYM_TYPE),TYPE_KIND)==TK_FUNCTION)
        QUEUE_DEFERRED_SYMBOL(symbol);
    CURRENT_CLASS_TYPE=saved;
    return result;
}


extern unsigned int far pascal BCC_SYMBOL_CREATE(char far *,unsigned int);

/* GENERATE_TEMP_NAME: invents the next temporary name, "_$" followed by the counter
   TEMP_NAME_COUNTER written in base 26 with letters (A, B, ... least significant
   first), and returns its name record. */
static unsigned int far pascal GENERATE_TEMP_NAME(void)
{
    char name[20];
    char far *p=(char far *)name;
    unsigned int count=TEMP_NAME_COUNTER++;

    *p++='_';
    *p++='$';
    do {
        *p++=count%26+'A';
        count/=26;
    } while(count!=0);
    *p=0;
    return BCC_SYMBOL_CREATE((char far *)name,0);
}


extern void (far pascal *SET_SYMBOL_SEGMENT_HOOK)(unsigned int,unsigned int);
extern unsigned int far pascal ALLOC_SYMBOL_ENTRY(unsigned int,unsigned int);
extern unsigned int far pascal PREPARE_SYMBOL(unsigned int);
extern void far pascal KEEP_POOL_RECORDS(unsigned char);

/* CREATE_TEMP_SYMBOL: a static temporary of the given type: SC_STATIC at file level,
   SC_BLOCK_STATIC inside a function; global puts it in the data segment (initialised),
   otherwise in BSS. */
unsigned int far pascal CREATE_TEMP_SYMBOL(unsigned int type,unsigned char global)
{
    unsigned int symbol;

    symbol=ALLOC_SYMBOL_ENTRY(GENERATE_TEMP_NAME(),SC_AUTO);
    SYM_W(symbol,SYM_TYPE)=type;
    SYM_B(symbol,SYM_FLAGS)=(SFLAG_DEFINED|SFLAG_COMPILER_MADE);
    SYM_W(symbol,SYM_STORAGE)=0;
    if(global)
        SYM_B(symbol,SYM_FLAGS)|=(SFLAG_INITIALIZED|SFLAG_USED);
    SYM_B(symbol,SYM_STORAGE_CLASS)=SYM_B(symbol,SYM_STORAGE_CLASS)&7|((CURRENT_SCOPE==GLOBAL_SCOPE ? 3 : 4)&0x1F)<<3;
    SET_SYMBOL_SEGMENT_HOOK(PREPARE_SYMBOL(symbol),global ? DATA_SEGMENT_ID : BSS_SEGMENT_ID);
    KEEP_POOL_RECORDS(1);
    return symbol;
}


extern unsigned int SCOPE_POOL_SEG;
extern void far pascal PUSH_SCOPE(unsigned char);
extern void far pascal APPEND_SCOPE_ENTER_BLOCK(void);
extern void far pascal REGISTER_SYMBOL_VARIABLE(unsigned int);

/* CREATE_LOCAL_TEMP: an automatic temporary of the given type, registered as a variable
   of the function. When the parser is inside a nested block that has no scope of its
   own yet, a scope is opened first so the temporary lives in that block. */
unsigned int far pascal CREATE_LOCAL_TEMP(unsigned int type)
{
    register unsigned int symbol;

    NOT_IN_DEBUGGER(MSG_EXPRESSION_SYNTAX)
    if (NO_ERRORS_YET && SCOPE_W(CURRENT_SCOPE,SCOPE_NEST_LEVEL)!=BLOCK_NEST_LEVEL) {
        PUSH_SCOPE(0);
        if (INLINE_EXPANSION_DEPTH)
            SCOPE_W(CURRENT_SCOPE,SCOPE_ENTER_BLOCK)=SCOPE_W(SCOPE_W(CURRENT_SCOPE,SCOPE_PARENT),SCOPE_ENTER_BLOCK);
        else
            APPEND_SCOPE_ENTER_BLOCK();
    }
    symbol=ALLOC_SYMBOL_ENTRY(GENERATE_TEMP_NAME(),SC_AUTO);
    SYM_W(symbol,SYM_TYPE)=type;
    SYM_B(symbol,SYM_FLAGS)|=(SFLAG_DEFINED|SFLAG_USED|SFLAG_COMPILER_MADE);
    SYM_B(symbol,SYM_STORAGE_CLASS)=(SYM_B(symbol,SYM_STORAGE_CLASS)&7)|0x28;
    SYM_W(symbol,SYM_STORAGE)=0;
    REGISTER_SYMBOL_VARIABLE(symbol);
    return symbol;
}


/* EXPR_HAS_ERROR: 1 when the tree contains an error node (no operator). */
static unsigned char far pascal EXPR_HAS_ERROR(register unsigned int node)
{
    if (node==0)
        return 0;
    if (EXPR_W(node,EXPR_OP)==0)
        return 1;
    if (EXPR_OP_FLAGS[EXPR_W(node,EXPR_OP)]&OPF_LEAF)
        return 0;
    return EXPR_HAS_ERROR(EXPR_W(node,EXPR_LEFT)) || EXPR_HAS_ERROR(EXPR_W(node,EXPR_RIGHT));
}


extern void far pascal REPORT_DIAGNOSTIC(unsigned int,char far *,long);
extern void far pascal REPORT_DIAGNOSTIC_AT(unsigned int,char far *,long,unsigned int,unsigned int);

#ifndef IDE     /* also in the IDE's segment of much used functions */
/* REPORT_EXPR_ERROR: reports message code (with arguments first and second) at the
   node's source line, unless code is 0 or the tree already contains an error, which was
   then reported before. Frees the tree and returns a fresh error node (no operator,
   analysed), so callers can write "return REPORT_EXPR_ERROR(...)". */
unsigned int far pascal REPORT_EXPR_ERROR(register unsigned int code,char far *first,long second,
    register unsigned int node)
{
    if (code && !EXPR_HAS_ERROR(node)) {
        if (node==0 || EXPR_W(node,EXPR_SRC_LINE)==0)
            REPORT_DIAGNOSTIC(code,first,second);
        else
            REPORT_DIAGNOSTIC_AT(code,first,second,EXPR_W(node,EXPR_SRC_LINE),0);
    }
    FREE_EXPR_TREE(node);
    node=ALLOC_EXPR_NODE();
    EXPR_B(node,EXPR_NODE_FLAGS)=NODEF_ANALYSED;
    return node;
}


/* REPORT_EXPR_ERROR_PLAIN: REPORT_EXPR_ERROR without message arguments; returns the fresh error node. */
unsigned int far pascal REPORT_EXPR_ERROR_PLAIN(unsigned int code,unsigned int node)
{
    return REPORT_EXPR_ERROR(code,(char far *)0,0L,node);
}
#endif


/* SWAP_OPERANDS: exchanges a node's left and right operand and returns it. */
unsigned int far pascal SWAP_OPERANDS(register unsigned int node)
{
    unsigned int left;

    left=EXPR_W(node,EXPR_LEFT);
    EXPR_W(node,EXPR_LEFT)=EXPR_W(node,EXPR_RIGHT);
    EXPR_W(node,EXPR_RIGHT)=left;
    return node;
}


/* JOIN_COMMA_EXPR: "left, right", or just the one that is not 0. The comma is marked as
   not needing operator lookup (NODEF_OPERATOR cleared). */
#ifdef TC101       /* 1.01 keeps the right operand in a register */
unsigned int far pascal JOIN_COMMA_EXPR(unsigned int left,register unsigned int right)
#else
unsigned int far pascal JOIN_COMMA_EXPR(register unsigned int left,unsigned int right)
#endif
{
    register unsigned int result;

    if (left==0)
        result=right;
    else if (right==0)
        result=left;
    else {
        result=MAKE_BINARY_NODE(TOK_COMMA,left,right);
        EXPR_B(result,EXPR_NODE_FLAGS)&=~NODEF_OPERATOR;
    }
    return result;
}


/* NEAR_PTR_BASES_MATCH: 1 when two pointer types may be converted into each other as far
   as their segment is concerned: anything not a near pointer and void pointers pass;
   near pointers need the same TYPE_PTR_MODE (modes 3 and 4 are accepted together
   depending on the DS/SS options, probably when SS equals DS) and the same base name
   for based pointers. */
static unsigned char far pascal NEAR_PTR_BASES_MATCH(register unsigned int left,register unsigned int right)
{
    int left_mode,right_mode;

    if (TYPE_W(left,TYPE_KIND)!=TK_NEAR_PTR ||
            ((EXPR_FLAGS[TYPE_W(left,TYPE_KIND)]&POINTER_KIND) && TYPE_W(TYPE_W(left,TYPE_TARGET),TYPE_KIND)==TK_VOID) ||
            ((EXPR_FLAGS[TYPE_W(right,TYPE_KIND)]&POINTER_KIND) && TYPE_W(TYPE_W(right,TYPE_TARGET),TYPE_KIND)==TK_VOID))
        return 1;
    left_mode=TYPE_SC(left,TYPE_PTR_MODE);
    right_mode=TYPE_SC(right,TYPE_PTR_MODE);
    if (left_mode!=right_mode) {
        if ((left_mode==3 && right_mode==4) || (left_mode==4 && right_mode==3))
#ifdef TC101       /* 1.01 has no separate SS-equals-DS case here */
            return !(OPTION_DS_NOT_SS || MODEL_FAR_DATA);
#else
            return !(OPTION_DS_NOT_SS || ((signed char)MODEL_FAR_DATA & !(signed char)OPTION_SS_EQUALS_DS));
#endif
        else
            return 0;
    }
    if (TYPE_W(left,TYPE_PTR_BASE)!=0 || TYPE_W(right,TYPE_PTR_BASE)!=0) {
        if (TYPE_W(left,TYPE_PTR_BASE)==0 || TYPE_W(right,TYPE_PTR_BASE)==0 ||
                STRING_COMPARE(AT_NAME(POOL_HASH,TYPE_W(left,TYPE_PTR_BASE)),AT_NAME(POOL_HASH,TYPE_W(right,TYPE_PTR_BASE))))
            return 0;
    }
    return 1;
}


extern unsigned char far pascal TYPES_COMPATIBLE(unsigned int,unsigned int,unsigned int);
extern unsigned char far pascal IS_BASE_CLASS(unsigned int,unsigned int,unsigned char);
extern unsigned char far pascal SAME_SIGNATURE(unsigned int,unsigned int);

/* IS_ASSIGNABLE_TYPE: 1 when a value of type right may be assigned to (or initialise) type
   left without a cast. Arithmetic types always mix; with strict also integers and
   pointers (C only, or C++ when no reference is involved). Member pointers need a
   base-class relation and the same target; ordinary pointers: void * on the left takes
   anything (and in C, void * on the right converts to anything), otherwise qualifiers
   may be added but not dropped and the targets must be compatible or, in C++, the right
   target a class derived from the left. In C++ a class object converts to a base class. */
unsigned char far pascal IS_ASSIGNABLE_TYPE(register unsigned int left,register unsigned int right,
    unsigned char strict)
{
    unsigned int right_target,left_target;
    unsigned char same;
    unsigned int left_class,right_class;

    if (TYPES_COMPATIBLE(left,right,1) ||
            ((EXPR_FLAGS[TYPE_W(left,TYPE_KIND)]&NUMBER_KIND) && (EXPR_FLAGS[TYPE_W(right,TYPE_KIND)]&NUMBER_KIND)))
        return 1;
    if (TYPE_W(left,TYPE_KIND)==TK_SEG_PTR && (EXPR_FLAGS[TYPE_W(right,TYPE_KIND)]&POINTER_KIND) && TYPE_W(right,TYPE_KIND)!=TK_SEG_PTR)
        return 0;
    if (strict && (EXPR_FLAGS[TYPE_W(left,TYPE_KIND)]&(INTEGER_KIND|POINTER_KIND)) && (EXPR_FLAGS[TYPE_W(right,TYPE_KIND)]&(INTEGER_KIND|POINTER_KIND))) {
        if (CPP_MODE==0 ||
                !(((EXPR_FLAGS[TYPE_W(left,TYPE_KIND)]&POINTER_KIND) && (TYPE_B(left,TYPE_ATTRS)&TYPEF_REFERENCE)) ||
                  ((EXPR_FLAGS[TYPE_W(right,TYPE_KIND)]&POINTER_KIND) && (TYPE_B(right,TYPE_ATTRS)&TYPEF_REFERENCE))))
            return 1;
    }
    if (TYPE_W(left,TYPE_KIND)==TK_NEAR_PTR && TYPE_B(left,TYPE_PTR_MODE)==TO_MEMBER && TYPE_W(right,TYPE_KIND)==TK_NEAR_PTR && TYPE_B(right,TYPE_PTR_MODE)==TO_MEMBER) {
        left_target=TYPE_W(left,TYPE_TARGET);
        right_target=TYPE_W(right,TYPE_TARGET);
        if (IS_BASE_CLASS(TYPE_W(right_target,TYPE_MEMBER_CLASS),TYPE_W(left_target,TYPE_MEMBER_CLASS),1)) {
            if (TYPE_W(left_target,TYPE_KIND)==TYPE_W(right_target,TYPE_KIND) && TYPE_W(left_target,TYPE_KIND)==TK_FUNCTION)
                return SAME_SIGNATURE(left_target,right_target);
            else {
                left_class=TYPE_W(left_target,TYPE_MEMBER_CLASS);
                right_class=TYPE_W(right_target,TYPE_MEMBER_CLASS);
                TYPE_W(left_target,TYPE_MEMBER_CLASS)=0;
                TYPE_W(right_target,TYPE_MEMBER_CLASS)=0;
                same=TYPES_COMPATIBLE(left_target,right_target,1);
                TYPE_W(left_target,TYPE_MEMBER_CLASS)=left_class;
                TYPE_W(right_target,TYPE_MEMBER_CLASS)=right_class;
                return same;
            }
        }
    } else if ((EXPR_FLAGS[TYPE_W(left,TYPE_KIND)]&POINTER_KIND) && (EXPR_FLAGS[TYPE_W(right,TYPE_KIND)]&POINTER_KIND) &&
            NEAR_PTR_BASES_MATCH(left,right)) {
        if (((EXPR_FLAGS[TYPE_W(left,TYPE_KIND)]&POINTER_KIND) && TYPE_W(TYPE_W(left,TYPE_TARGET),TYPE_KIND)==TK_VOID) ||
                (!CPP_MODE && (EXPR_FLAGS[TYPE_W(right,TYPE_KIND)]&POINTER_KIND) && TYPE_W(TYPE_W(right,TYPE_TARGET),TYPE_KIND)==TK_VOID))
            return 1;
        else if ((TYPE_B(left,TYPE_ATTRS)&TYPEF_REFERENCE)==(TYPE_B(right,TYPE_ATTRS)&TYPEF_REFERENCE)) {
            left_target=TYPE_W(left,TYPE_TARGET);
            right_target=TYPE_W(right,TYPE_TARGET);
            if ((TYPE_B(left_target,TYPE_ATTRS)&TYPEF_CONST)<(TYPE_B(right_target,TYPE_ATTRS)&TYPEF_CONST) || (TYPE_B(left_target,TYPE_ATTRS)&TYPEF_VOLATILE)<(TYPE_B(right_target,TYPE_ATTRS)&TYPEF_VOLATILE))
                return 0;
#ifndef TC101      /* 1.01 has no reference to an array of other size here */
            if ((TYPE_B(left,TYPE_ATTRS)&TYPEF_REFERENCE) && TYPE_W(left_target,TYPE_KIND)==TK_ARRAY && TYPE_W(right_target,TYPE_KIND)==TK_ARRAY) {
                if (TYPE_L(left_target,TYPE_ARRAY_COUNT)==0 || TYPE_L(right_target,TYPE_ARRAY_COUNT)==TYPE_L(left_target,TYPE_ARRAY_COUNT))
                    return TYPES_COMPATIBLE(TYPE_W(left_target,TYPE_TARGET),TYPE_W(right_target,TYPE_TARGET),1);
                else
                    return 0;
            }
#endif
            if (TYPES_COMPATIBLE(left_target,right_target,1))
                return 1;
            else if (CPP_MODE && (EXPR_FLAGS[TYPE_W(left_target,TYPE_KIND)]&TAG_KIND) && (EXPR_FLAGS[TYPE_W(right_target,TYPE_KIND)]&TAG_KIND))
                return IS_BASE_CLASS(left_target,right_target,1);
        }
    } else if (CPP_MODE && (EXPR_FLAGS[TYPE_W(left,TYPE_KIND)]&TAG_KIND) && (EXPR_FLAGS[TYPE_W(right,TYPE_KIND)]&TAG_KIND))
        return IS_BASE_CLASS(left,right,1);
    return 0;
}


/* PICK_WIDER_TYPE: of two arithmetic types, the one with the larger kind number (kinds
   are ordered by rank); 0 if either is missing. */
unsigned int far pascal PICK_WIDER_TYPE(register unsigned int first,register unsigned int second)
{
    if (first==0 || second==0)
        return 0;
    return TYPE_I(first,TYPE_KIND)>TYPE_I(second,TYPE_KIND) ? first : second;
}


unsigned char far pascal IS_LINK_TIME_CONSTANT(unsigned int expression);

/* CHECK_NULL_CONSTANT: simplifies expression if it is a constant expression and sets
   *zero when it is the integer 0, i.e. a null pointer constant. Returns the (possibly
   simplified) expression. */
unsigned int far pascal CHECK_NULL_CONSTANT(register unsigned int expression,unsigned char far *zero)
{
    *zero=0;
    if (IS_LINK_TIME_CONSTANT(expression)) {
        if (EXPR_W(expression,EXPR_OP)!=EOP_CONST && EXPR_W(expression,EXPR_OP)!=EOP_REAL_CONST)
            expression=SIMPLIFY_EXPRESSION(expression,0);
        if (EXPR_W(expression,EXPR_OP)==EOP_CONST)
            *zero=EXPR_L(expression,EXPR_VALUE)==0;
    }
    return expression;
}


extern unsigned int far pascal CONVERT_EXPR_TO_TYPE(unsigned int,unsigned int,unsigned int);

#define IS_POINTER_TYPE(t) ((t)!=0 && (EXPR_FLAGS[TYPE_W((t),TYPE_KIND)]&POINTER_KIND))

/* NULL_CONSTANT_TO_POINTER: when type is a pointer (not a reference) and expression is a
   null pointer constant, gives the constant that pointer type (a member function
   pointer needs a real conversion). Otherwise returns expression unchanged. */
unsigned int far pascal NULL_CONSTANT_TO_POINTER(register unsigned int type,register unsigned int expression)
{
    unsigned char zero;

    if (type!=0 && IS_POINTER_TYPE(type) && !(TYPE_B(type,TYPE_ATTRS)&TYPEF_REFERENCE)) {
        expression=CHECK_NULL_CONSTANT(expression,&zero);
        if (zero) {
            if (TYPE_W(type,TYPE_KIND)==TK_NEAR_PTR && TYPE_B(type,TYPE_PTR_MODE)==TO_MEMBER &&
                    (EXPR_FLAGS[TYPE_W(type,TYPE_KIND)]&POINTER_KIND) && TYPE_W(TYPE_W(type,TYPE_TARGET),TYPE_KIND)==TK_FUNCTION)
                expression=CONVERT_EXPR_TO_TYPE(type,expression,0);
            else
                EXPR_W(expression,EXPR_TYPE)=type;
        }
    }
    return expression;
}
#undef IS_POINTER_TYPE


#ifndef IDE     /* also in the IDE's segment of much used functions */
/* IS_LVALUE: 1 for expressions that designate an object: symbols, *p, members, a[i],
   p->m, p->*m, and . / .* when both sides are lvalues. */
unsigned char far pascal IS_LVALUE(register unsigned int expression)
{
    if (expression==0 || EXPR_W(expression,EXPR_OP)==0)
        return 0;
    switch (EXPR_W(expression,EXPR_OP)) {
    case EOP_SYMBOL: case EOP_DEREF: case EOP_MEMBER_NAME: case EOP_MEMBER: case EOP_INDEX: case EOP_ARROW: case EOP_ARROW_STAR: case EOP_FIELD_REF:
        return 1;
    case EOP_DOT: case EOP_DOT_STAR:
        return IS_LVALUE(EXPR_W(expression,EXPR_LEFT)) && IS_LVALUE(EXPR_W(expression,EXPR_RIGHT));
    }
    return 0;
}
#endif


/* IS_SIDE_EFFECT_FREE: 1 when evaluating the tree changes nothing (no assignment, call,
   increment...), so it may be evaluated twice or dropped. A null tree counts as free;
   an error node does not. */
unsigned char far pascal IS_SIDE_EFFECT_FREE(register unsigned int expression)
{
    if (expression==0 || EXPR_W(expression,EXPR_OP)==0)
        return expression==0;
    switch (EXPR_W(expression,EXPR_OP)) {
    case EOP_SYMBOL: case EOP_CONST: case EOP_REAL_CONST: case EOP_ELLIPSIS: case EOP_MEMBER:
        return 1;
    }
    return !(EXPR_OP_FLAGS[EXPR_W(expression,EXPR_OP)]&OPF_SIDE_EFFECT) &&
        IS_SIDE_EFFECT_FREE(EXPR_W(expression,EXPR_LEFT)) && IS_SIDE_EFFECT_FREE(EXPR_W(expression,EXPR_RIGHT));
}


/* IS_CONSTANT_EXPR: 1 when the tree is a compile-time arithmetic constant (sizeof
   counts; anything touching an object or address does not). A cast is constant when it
   converts an arithmetic link-time constant to an integer type. */
char far pascal IS_CONSTANT_EXPR(register unsigned int expression)
{
    if (expression==0 || EXPR_W(expression,EXPR_OP)==0)
        return 1;
    switch (EXPR_W(expression,EXPR_OP)) {
    case EOP_CAST:
        return (EXPR_FLAGS[TYPE_W(EXPR_W(expression,EXPR_TYPE),TYPE_KIND)]&INTEGER_KIND) &&
            (EXPR_FLAGS[TYPE_W(EXPR_W(EXPR_W(expression,EXPR_LEFT),EXPR_TYPE),TYPE_KIND)]&NUMBER_KIND) &&
            IS_LINK_TIME_CONSTANT(EXPR_W(expression,EXPR_LEFT));
    case EOP_SYMBOL: case EOP_REAL_CONST: case EOP_ELLIPSIS: case EOP_COMMA: case EOP_DEREF: case EOP_ADDR: case EOP_MEMBER_NAME:
    case EOP_MEMBER: case EOP_INDEX: case EOP_DOT: case EOP_DOT_STAR: case EOP_ARROW: case EOP_ARROW_STAR: case EOP_MEMBER_PTR:
        return 0;
    case EOP_CONST: case EOP_SIZEOF:
        return 1;
    }
    return !(EXPR_OP_FLAGS[EXPR_W(expression,EXPR_OP)]&OPF_SIDE_EFFECT) &&
        IS_CONSTANT_EXPR(EXPR_W(expression,EXPR_LEFT)) && IS_CONSTANT_EXPR(EXPR_W(expression,EXPR_RIGHT));
}


/* IS_LINK_TIME_CONSTANT: 1 when the value is known by link time: constants, addresses of
   static objects and functions (storage class < 5), arrays with static storage, and
   arithmetic on those. Used for static initialisers and by CHECK_NULL_CONSTANT. */
unsigned char far pascal IS_LINK_TIME_CONSTANT(unsigned int expression)
{
    register unsigned int symbol;

    if (expression==0 || EXPR_W(expression,EXPR_OP)==0)
        return 1;
    switch (EXPR_W(expression,EXPR_OP)) {
    case EOP_ADDR:
        if (EXPR_W(EXPR_W(expression,EXPR_LEFT),EXPR_OP)==EOP_DEREF)
            return IS_LINK_TIME_CONSTANT(EXPR_W(EXPR_W(expression,EXPR_LEFT),EXPR_LEFT));
        if (EXPR_W(EXPR_W(expression,EXPR_LEFT),EXPR_OP)==EOP_SYMBOL)
            return (SYM_B(EXPR_W(EXPR_W(expression,EXPR_LEFT),EXPR_LEFT),SYM_STORAGE_CLASS)>>3)<SC_AUTO;
        return IS_LINK_TIME_CONSTANT(EXPR_W(expression,EXPR_LEFT));
    case EOP_ELLIPSIS: case EOP_COMMA: case EOP_DEREF: case EOP_MEMBER_NAME: case EOP_MEMBER: case EOP_INDEX: case EOP_DOT_STAR:
    case EOP_ARROW: case EOP_ARROW_STAR:
        return 0;
    case EOP_DOT:
        if (EXPR_W(EXPR_W(expression,EXPR_LEFT),EXPR_OP)==EOP_SYMBOL)
            return (SYM_B(EXPR_W(EXPR_W(expression,EXPR_LEFT),EXPR_LEFT),SYM_STORAGE_CLASS)>>3)<SC_AUTO;
        return IS_LINK_TIME_CONSTANT(EXPR_W(expression,EXPR_LEFT));
    case EOP_SYMBOL:
        symbol=EXPR_W(expression,EXPR_LEFT);
        return (SYM_B(symbol,SYM_STORAGE_CLASS)>>3)==SC_ENUM_CONST || TYPE_W(SYM_W(symbol,SYM_TYPE),TYPE_KIND)==TK_FUNCTION ||
            ((SYM_B(symbol,SYM_STORAGE_CLASS)>>3)<SC_AUTO && TYPE_W(SYM_W(symbol,SYM_TYPE),TYPE_KIND)==TK_ARRAY);
    case EOP_CONST: case EOP_REAL_CONST: case EOP_SIZEOF: case EOP_MEMBER_PTR:
        return 1;
    }
    return !(EXPR_OP_FLAGS[EXPR_W(expression,EXPR_OP)]&OPF_SIDE_EFFECT) &&
        IS_LINK_TIME_CONSTANT(EXPR_W(expression,EXPR_LEFT)) && IS_LINK_TIME_CONSTANT(EXPR_W(expression,EXPR_RIGHT));
}


/* IS_NAMED_OBJECT_EXPR: 1 when the tree, after removing & and * pairs that cancel and
   the left parts of commas, is just a symbol (made by the compiler, no parameter) of
   the same type as the whole expression, so it can be reused instead of copied to a
   temporary. */
unsigned char far pascal IS_NAMED_OBJECT_EXPR(register unsigned int expression)
{
    unsigned int type;
    register int depth=0;
    register unsigned int operation=EOP_ADDR;

    if (expression==0 || EXPR_W(expression,EXPR_OP)==0)
        return 0;
    type=EXPR_W(expression,EXPR_TYPE);
    for (;;) {
        if (EXPR_W(expression,EXPR_OP)==EOP_DEREF || EXPR_W(expression,EXPR_OP)==EOP_REF_DEREF || EXPR_W(expression,EXPR_OP)==EOP_ADDR) {
            operation=EXPR_W(expression,EXPR_OP);
            depth+=EXPR_W(expression,EXPR_OP)==EOP_DEREF?1:-1;
            expression=EXPR_W(expression,EXPR_LEFT);
        } else if (EXPR_W(expression,EXPR_OP)==EOP_COMMA)
            expression=EXPR_W(expression,EXPR_RIGHT);
        else
            break;
    }
    return EXPR_W(expression,EXPR_OP)==EOP_SYMBOL && (SYM_B(EXPR_W(expression,EXPR_LEFT),SYM_FLAGS)&SFLAG_COMPILER_MADE) &&
        (SYM_B(EXPR_W(expression,EXPR_LEFT),SYM_STORAGE_CLASS)>>3)!=SC_PARAM && depth==0 && operation==EOP_ADDR &&
        SYM_W(EXPR_W(expression,EXPR_LEFT),SYM_TYPE)==type;
}


extern int far pascal RTL_LDOUBLE_COMPARE(void far *,void far *);

/* EXPRESSIONS_EQUAL: 1 when two trees compute the same value: same operators, types and
   leaves (commutative operators may have swapped operands). Without strict, calls and
   other side-effecting operators never compare equal; with strict they are compared
   structurally too. */
unsigned char far pascal EXPRESSIONS_EQUAL(register unsigned int first,register unsigned int second,
    unsigned char strict)
{
    unsigned int left,right;

    if (first==0 || second==0)
        return first==second;
    if (EXPR_W(first,EXPR_TYPE)!=EXPR_W(second,EXPR_TYPE) || EXPR_W(first,EXPR_OP)!=EXPR_W(second,EXPR_OP))
        return 0;
    switch (EXPR_W(first,EXPR_OP)) {
    case EOP_CALL:
        if (!strict)
            return 0;
        if (!EXPRESSIONS_EQUAL(EXPR_W(first,EXPR_LEFT),EXPR_W(second,EXPR_LEFT),1))
            return 0;
        for (left=EXPR_W(first,EXPR_RIGHT),right=EXPR_W(second,EXPR_RIGHT); left && right;
                left=EXPR_W(left,EXPR_LEFT),right=EXPR_W(right,EXPR_LEFT))
            if (!EXPRESSIONS_EQUAL(EXPR_W(left,EXPR_RIGHT),EXPR_W(right,EXPR_RIGHT),1))
                return 0;
        return left==0 && right==0;
    case EOP_INC: case EOP_DEC:
        return strict && (EXPR_B(first,EXPR_NODE_FLAGS)&NODEF_POSTFIX)==(EXPR_B(second,EXPR_NODE_FLAGS)&NODEF_POSTFIX) &&
            EXPRESSIONS_EQUAL(EXPR_W(first,EXPR_LEFT),EXPR_W(second,EXPR_LEFT),1);
    case EOP_CONST:
        return EXPR_L(first,EXPR_VALUE)==EXPR_L(second,EXPR_VALUE);
    case EOP_REAL_CONST: {
        unsigned char one[10],two[10];
        RTL_MEMMOVE(one,MK_FP(EXPR_POOL_SEG,first+EXPR_LEFT),10);
        RTL_MEMMOVE(two,MK_FP(EXPR_POOL_SEG,second+EXPR_LEFT),10);
        return RTL_LDOUBLE_COMPARE(one,two)==0;
    }
    case EOP_MEMBER_PTR:
        return EXPR_W(first,EXPR_LEFT)==EXPR_W(second,EXPR_LEFT) && EXPR_W(first,EXPR_RIGHT)==EXPR_W(second,EXPR_RIGHT) &&
            EXPR_W(first,EXPR_SCOPE_CLASS)==EXPR_W(second,EXPR_SCOPE_CLASS);
    case EOP_SYMBOL:
        return EXPR_W(first,EXPR_LEFT)==EXPR_W(second,EXPR_LEFT) && EXPR_W(first,EXPR_RIGHT)==EXPR_W(second,EXPR_RIGHT);
    case EOP_MEMBER:
        return EXPR_W(first,EXPR_LEFT)==EXPR_W(second,EXPR_LEFT) && EXPR_B(first,EXPR_MEMB_BIT_SHIFT)==EXPR_B(second,EXPR_MEMB_BIT_SHIFT) &&
            EXPR_B(first,EXPR_MEMB_BIT_WIDTH)==EXPR_B(second,EXPR_MEMB_BIT_WIDTH) && (EXPR_B(first,EXPR_NODE_FLAGS)&(NODEF_QUALIFIED|NODEF_BIT_FIELD))==(EXPR_B(second,EXPR_NODE_FLAGS)&(NODEF_QUALIFIED|NODEF_BIT_FIELD));
    case 0x00:
        return 0;
    }
    if ((EXPR_OP_FLAGS[EXPR_W(first,EXPR_OP)]&OPF_SIDE_EFFECT) && !strict)
        return 0;
    return (EXPRESSIONS_EQUAL(EXPR_W(first,EXPR_LEFT),EXPR_W(second,EXPR_LEFT),strict) &&
            EXPRESSIONS_EQUAL(EXPR_W(first,EXPR_RIGHT),EXPR_W(second,EXPR_RIGHT),strict)) ||
        ((EXPR_OP_FLAGS[EXPR_W(first,EXPR_OP)]&OPF_COMMUTES) &&
            EXPRESSIONS_EQUAL(EXPR_W(first,EXPR_LEFT),EXPR_W(second,EXPR_RIGHT),strict) &&
            EXPRESSIONS_EQUAL(EXPR_W(first,EXPR_RIGHT),EXPR_W(second,EXPR_LEFT),strict));
}


struct ExprNode { unsigned int words[13]; };

/* COPY_EXPR_TREE: deep copy of a tree (leaf nodes are copied whole, including their
   data words). */
unsigned int far pascal COPY_EXPR_TREE(register unsigned int expression)
{
    register unsigned int copy;

    if (expression==0)
        return 0;
    copy=ALLOC_EXPR_NODE();
    *(struct ExprNode far *)MK_FP(EXPR_POOL_SEG,copy)=
        *(struct ExprNode far *)MK_FP(EXPR_POOL_SEG,expression);
    if (!(EXPR_OP_FLAGS[EXPR_W(copy,EXPR_OP)]&OPF_LEAF)) {
        EXPR_W(copy,EXPR_LEFT)=COPY_EXPR_TREE(EXPR_W(expression,EXPR_LEFT));
        EXPR_W(copy,EXPR_RIGHT)=COPY_EXPR_TREE(EXPR_W(expression,EXPR_RIGHT));
    }
    return copy;
}


/* FIND_BASE_SYMBOL: the symbol at the bottom of a chain of &, * and 0x42
   (EOP_REF_DEREF) nodes (taking the right side of commas), or 0. */
static unsigned int far pascal FIND_BASE_SYMBOL(register unsigned int expression)
{
    while (expression) {
        if (EXPR_W(expression,EXPR_OP)==EOP_ADDR || EXPR_W(expression,EXPR_OP)==EOP_REF_DEREF || EXPR_W(expression,EXPR_OP)==EOP_DEREF)
            expression=EXPR_W(expression,EXPR_LEFT);
        else if (EXPR_W(expression,EXPR_OP)==EOP_COMMA)
            expression=EXPR_W(expression,EXPR_RIGHT);
        else if (EXPR_W(expression,EXPR_OP)==EOP_SYMBOL)
            return EXPR_W(expression,EXPR_LEFT);
        else
            return 0;
    }
    return 0;
}


extern long far pascal TYPE_SIZE(unsigned int);
extern unsigned int far pascal MAKE_ADDRESS_OF(unsigned int);

/* SAVE_EXPR_IN_TEMP: prepares *expression to be used twice. On return *expression is a
   cheap expression for its value (a symbol, or *temp for an lvalue) and *result an
   assignment that must run first (temp = value, or temp = &lvalue), or 0 when no
   temporary is needed (side-effect free, void, or already a named object). */
void far pascal SAVE_EXPR_IN_TEMP(unsigned int far *expression,unsigned int far *result)
{
    unsigned char wrap;
    unsigned int address_of;
    register unsigned int node;
    register unsigned int symbol;

    node=*expression;
    if (IS_SIDE_EFFECT_FREE(node) || TYPE_SIZE(EXPR_W(node,EXPR_TYPE))==0)
        address_of=0;
    else if (IS_LVALUE(node)) {
        wrap=EXPR_W(node,EXPR_OP)==EOP_DEREF && IS_NAMED_OBJECT_EXPR(EXPR_W(node,EXPR_LEFT));
        if (wrap || IS_NAMED_OBJECT_EXPR(node)) {
            symbol=FIND_BASE_SYMBOL(node);
            address_of=node;
        } else {
            node=MAKE_ADDRESS_OF(node);
            symbol=CREATE_LOCAL_TEMP(EXPR_W(node,EXPR_TYPE));
            wrap=1;
            address_of=MAKE_BINARY_NODE(TOK_ASSIGN,MAKE_SYMBOL_NODE(symbol),node);
        }
        node=MAKE_SYMBOL_NODE(symbol);
        if (wrap)
            node=MAKE_UNARY_NODE(TOK_STAR,node);
    } else {
        if (IS_NAMED_OBJECT_EXPR(node))
            symbol=FIND_BASE_SYMBOL(node);
        else
            symbol=CREATE_LOCAL_TEMP(EXPR_W(node,EXPR_TYPE));
        address_of=MAKE_BINARY_NODE(TOK_ASSIGN,MAKE_SYMBOL_NODE(symbol),node);
        node=MAKE_SYMBOL_NODE(symbol);
    }
    *expression=node;
    *result=address_of;
}


extern unsigned int far pascal BUILD_TEMP_DESTRUCTORS(unsigned int,unsigned int);
extern void far pascal FREE_TEMP_ENTRY(unsigned int);
extern unsigned int far pascal ANALYZE_EXPRESSION(unsigned int,unsigned int,unsigned int);

/* APPEND_TEMP_DESTRUCTORS: at the end of a full expression, appends the destructor
   calls for the temporaries created since the scope's SCOPE_TEMPS list stood at
   "scope", frees those list entries, and returns expression, list combined so the value
   of the whole is still the original expression's value (saved in a temporary when it
   is not void). */
unsigned int far pascal APPEND_TEMP_DESTRUCTORS(unsigned int expression,unsigned int scope)
{
    unsigned int save;
    register unsigned int list;
    register unsigned int entry;

    list=BUILD_TEMP_DESTRUCTORS(SCOPE_W(CURRENT_SCOPE,SCOPE_TEMPS),scope);
    while (SCOPE_W(CURRENT_SCOPE,SCOPE_TEMPS)!=scope) {
        entry=SCOPE_W(CURRENT_SCOPE,SCOPE_TEMPS);
        SCOPE_W(CURRENT_SCOPE,SCOPE_TEMPS)=TDTOR_W(entry,TDTOR_NEXT);
        FREE_TEMP_ENTRY(entry);
    }
    if (list==0)
        return expression;
    if (TYPE_SIZE(EXPR_W(expression,EXPR_TYPE))==0)
        return ANALYZE_EXPRESSION(JOIN_COMMA_EXPR(expression,list),0,0);
    save=0;
    SAVE_EXPR_IN_TEMP(&expression,&save);
    return ANALYZE_EXPRESSION(JOIN_COMMA_EXPR(JOIN_COMMA_EXPR(save,list),expression),0,0);
}
