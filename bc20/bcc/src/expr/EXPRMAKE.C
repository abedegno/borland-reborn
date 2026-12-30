/* target: ovr133_C85UNIT */
/* Role: expressions: expression-node constructors (binary, leaf, constant, real, bitfield),
   retyping and narrowing, compound assignment and post-increment expansion, side-effect
   test. Entry points: EXPR_POOL_IS_RESET, C_RESET_NODES, C_NEW_NODE, NEW_EXPR_LEAF,
   C_NEW_NODE_WITH_FLAGS, C_NEW_CONSTANT_NODE, NEW_REAL_CONSTANT_NODE, C_NEW_BITFIELD_NODE (+7
   more). Map of all sources: docs/SOURCE-MAP.md. */
/* opts: -mm -G -O -Z -p -Y */
/* Overview: expression-node building for the C-mode front end (the STMTC.C side; the
   C++-mode front end uses expr/EXPRPOOL.C). Here nodes are 20-byte records taken from
   EXPR_POOL_SEG with POOL_ALLOC and never freed one by one: the whole pool is emptied
   with C_RESET_NODES, probably after each statement or function. Most of these
   functions are installed in the front-end hook table (NEW_EXPR_NODE_HOOK,
   NEW_CONST_NODE_HOOK, NEW_BITFIELD_NODE_HOOK, ...), so callers usually reach them
   through those pointers. Besides the constructors the file has:
   - CONVERT_EXPRESSION_TYPE, the C conversion of a node to another type: it folds
     constants, retypes a node in place where the bits do not change, and otherwise
     wraps it in a cast node (EOP_CAST);
   - NARROW_INTEGER_EXPR and its helpers, which find the narrowest integer kind an
     integer expression can be computed in without changing the result (probably so
     the code generator can use byte operations);
   - C_EXPAND_COMPOUND_ASSIGN and C_EXPAND_POST_INC_DEC, which rewrite x op= y and x++ into
     plain assignments without evaluating side effects in x twice;
   - C_HAS_SIDE_EFFECTS.
   Operators below EOP_ADD are leaves. Per-operator tables EXPR_RETYPE_SHAPE and
   EXPR_NARROW_SHAPE say how a node may be retyped or narrowed (0 not at all, 1 a leaf,
   2 a cast, 3 a constant, otherwise flag bits for "recurse into left/right").
   KIND_INFO_TABLE has a 4-byte row per kind: byte 0 is used as the size and byte 1
   probably as an integer rank. LANGUAGE_MODE is the language mode; 1 is strict ANSI
   (see lexer/LEXER.C), which turns off the in-place shortcuts. */
#include "VERSION.H"
#include <dos.h>
#include "RTL.H"
#include "DATA.H"
#include "SYMCLASS.H"
#include "EXPROP.H"
#include "MSG.H"
#include "POOL.H"
#ifdef TC101
/* 1.01 keeps these type parameters in the frame, not in a register */
#define TYPE_ARG_REGISTER
#else
#define TYPE_ARG_REGISTER register
#endif


/* EXPR_POOL_IS_RESET: 1 when nothing has been allocated in the expression pool since
   the last reset. */
int far pascal EXPR_POOL_IS_RESET(void)
{
    if(EXPR_POOL_UNIT>2)
        return 0;
    else
        return 1;
}


/* C_RESET_NODES: frees every expression node at once. */
void far pascal C_RESET_NODES(void)
{
    EXPR_POOL_USED=0;
    EXPR_POOL_UNIT=2;
}


extern unsigned int EXPR_POOL_SEG;
extern unsigned int far pascal POOL_ALLOC(unsigned int far *,unsigned int);
extern unsigned char (far pascal *GET_TYPE_KIND_HOOK)(unsigned int);
/* C_NEW_NODE: node with operator kind, type (the value kind EXPR_KIND is taken from
   the type) and two operands. */
unsigned int far pascal C_NEW_NODE(signed char kind,register unsigned int type,unsigned int left,unsigned int right)
{
    register unsigned int node;
    node=POOL_ALLOC(&EXPR_POOL_SEG,20);
    EXPR_I(node,EXPR_TYPE)=type;
    EXPR_I(node,EXPR_OP)=kind;
    EXPR_I(node,EXPR_QUAL_FLAGS)=0;
    EXPR_B(node,EXPR_NODE_FLAGS)=0;
    EXPR_B(node,EXPR_NODE_FLAGS2)=0;
    if(type) EXPR_I(node,EXPR_KIND)=GET_TYPE_KIND_HOOK(type);
    else EXPR_I(node,EXPR_KIND)=TK_UNDEFINED;
    EXPR_I(node,EXPR_LEFT)=left;
    EXPR_I(node,EXPR_RIGHT)=right;
    return node;
}


/* NEW_EXPR_LEAF: leaf with operator kind and type; value goes to EXPR_RIGHT and
   EXPR_LEFT is 0. */
unsigned int far pascal NEW_EXPR_LEAF(signed char kind,unsigned int type,unsigned int value)
{
    register unsigned int node;
    register unsigned int saved_type=type;
    node=POOL_ALLOC(&EXPR_POOL_SEG,20);
    EXPR_I(node,EXPR_TYPE)=saved_type;
    EXPR_I(node,EXPR_OP)=kind;
    EXPR_I(node,EXPR_QUAL_FLAGS)=0;
    EXPR_B(node,EXPR_NODE_FLAGS)=0;
    EXPR_B(node,EXPR_NODE_FLAGS2)=0;
    if(saved_type) EXPR_I(node,EXPR_KIND)=GET_TYPE_KIND_HOOK(saved_type);
    else EXPR_I(node,EXPR_KIND)=TK_UNDEFINED;
    EXPR_I(node,EXPR_RIGHT)=value;
    EXPR_I(node,EXPR_LEFT)=0;
    return node;
}


/* C_NEW_NODE_WITH_FLAGS: like C_NEW_NODE, also setting EXPR_QUAL_FLAGS to mode. */
unsigned int far pascal C_NEW_NODE_WITH_FLAGS(signed char kind,register unsigned int type,unsigned int left,unsigned int right,signed char mode)
{
    register unsigned int node;
    node=POOL_ALLOC(&EXPR_POOL_SEG,20);
    EXPR_I(node,EXPR_TYPE)=type;
    EXPR_I(node,EXPR_OP)=kind;
    EXPR_I(node,EXPR_QUAL_FLAGS)=mode;
    EXPR_B(node,EXPR_NODE_FLAGS)=0;
    EXPR_B(node,EXPR_NODE_FLAGS2)=0;
    if(type) EXPR_I(node,EXPR_KIND)=GET_TYPE_KIND_HOOK(type);
    else EXPR_I(node,EXPR_KIND)=TK_UNDEFINED;
    EXPR_I(node,EXPR_LEFT)=left;
    EXPR_I(node,EXPR_RIGHT)=right;
    return node;
}


/* C_NEW_CONSTANT_NODE: integer constant node of type with the long value. */
unsigned int far pascal C_NEW_CONSTANT_NODE(register unsigned int type,long value)
{
    register unsigned int node;
    node=POOL_ALLOC(&EXPR_POOL_SEG,20);
    EXPR_I(node,EXPR_TYPE)=type;
    EXPR_I(node,EXPR_OP)=EOP_CONST;
    EXPR_I(node,EXPR_QUAL_FLAGS)=0;
    EXPR_B(node,EXPR_NODE_FLAGS)=0;
    EXPR_B(node,EXPR_NODE_FLAGS2)=0;
    if(type) EXPR_I(node,EXPR_KIND)=GET_TYPE_KIND_HOOK(type);
    else EXPR_I(node,EXPR_KIND)=TK_UNDEFINED;
    *(long far *)MK_FP(EXPR_POOL_SEG,node+EXPR_LEFT)=value;
    return node;
}


/* NEW_REAL_CONSTANT_NODE: floating constant (EOP_REAL_CONST) from 10 bytes at value. */
unsigned int far pascal NEW_REAL_CONSTANT_NODE(void far *value,TYPE_ARG_REGISTER unsigned int type)
{
    register unsigned int node;
    node=POOL_ALLOC(&EXPR_POOL_SEG,20);
    EXPR_I(node,EXPR_TYPE)=type;
    EXPR_I(node,EXPR_OP)=EOP_REAL_CONST;
    EXPR_I(node,EXPR_KIND)=GET_TYPE_KIND_HOOK(type);
    EXPR_I(node,EXPR_QUAL_FLAGS)=0;
    EXPR_B(node,EXPR_NODE_FLAGS)=0;
    EXPR_B(node,EXPR_NODE_FLAGS2)=0;
    RTL_MEMMOVE(MK_FP(EXPR_POOL_SEG,node+EXPR_LEFT),value,10);
    return node;
}


/* C_NEW_BITFIELD_NODE: bitfield access (EOP_BITFIELD) of object. */
unsigned int far pascal C_NEW_BITFIELD_NODE(unsigned int object,TYPE_ARG_REGISTER unsigned int type,unsigned char width,unsigned char shift)
{
    register unsigned int node=POOL_ALLOC(&EXPR_POOL_SEG,20);
    EXPR_W(node,EXPR_TYPE)=type;
    EXPR_W(node,EXPR_OP)=EOP_BITFIELD;
    EXPR_W(node,EXPR_KIND)=GET_TYPE_KIND_HOOK(type);
    EXPR_W(node,EXPR_QUAL_FLAGS)=0;
    EXPR_B(node,EXPR_NODE_FLAGS)=0;
    EXPR_B(node,EXPR_NODE_FLAGS2)=0;
    EXPR_W(node,EXPR_LEFT)=object;
    EXPR_B(node,EXPR_BIT_WIDTH)=width;
    EXPR_B(node,EXPR_BIT_SHIFT)=shift;
    return node;
}


int far pascal IS_ADDRESSABLE_NODE(unsigned int node);
static unsigned int near pascal RETYPE_EXPR_TREE(register unsigned int node,unsigned char kind);
void far pascal SEG_PTR_FROM_FAR_ADJUST(register unsigned int node,unsigned int oldkind,unsigned int kind);
extern unsigned char LANGUAGE_MODE;
extern signed char KIND_INFO_TABLE[];
extern unsigned int (far pascal *MODE_HOOK)(unsigned int);
extern unsigned int (far pascal *SIZE_OF_TYPE_CHECKED_HOOK)(unsigned int);
extern int (far pascal *IS_BASED_POINTER_HOOK)(unsigned int);
extern unsigned int (far pascal *GET_TYPE_FLAGS_ALT_HOOK)(unsigned int);
extern long (far pascal *TOKEN_CONVERT)(long,int);
extern unsigned int (far pascal *NEW_EXPR_NODE_HOOK)(unsigned int,unsigned int,unsigned int,unsigned int);
extern unsigned int far pascal FOLD_EXPRESSION(unsigned int);
extern int far pascal TYPE_RECORDS_COMPATIBLE(unsigned int,unsigned int,signed char);
extern unsigned int far pascal APPLY_BASED_POINTER_C(unsigned int);
extern void far pascal RTL_ULONG_TO_LDOUBLE(unsigned long,void far *);
extern void far pascal RTL_LONG_TO_LDOUBLE(long,void far *);
extern void far pascal RTL_LDOUBLE_ROUND_TO_FLOAT(void far *);
extern void far pascal RTL_LDOUBLE_ROUND_TO_DOUBLE(void far *);
extern unsigned long far pascal RTL_LDOUBLE_TO_ULONG(void far *);
extern long far pascal RTL_LDOUBLE_TO_LONG(void far *);
extern int far pascal LEX_COMPARE(char far *);
/* CONVERT_EXPRESSION_TYPE: converts node to type and returns the new tree, or 0 when the
   conversion is impossible (to an array, function, struct or union; between a pointer
   and a floating type; from void, struct or union); the caller reports the error. An
   error node (operator 0) is returned unchanged; enums convert as their int or char
   type. Constant operands are converted at compile time, using the run-time long double
   helpers for floating values. */
unsigned int far pascal CONVERT_EXPRESSION_TYPE(unsigned int node,unsigned int type)
{
    unsigned int oldkind,size,oldsize;
    char real[10];
    register unsigned int current=node;
    register unsigned int kind;
    if(EXPR_W(current,EXPR_OP)==0) return current;
    current=FOLD_EXPRESSION(current);
    if(TYPE_B(type,TYPE_C_KIND)==TK_ENUM) if(TYPE_W(type,TYPE_C_SIZE)==1)
        type=MODE_HOOK(TK_CHAR);
    else
        type=PLAIN_INT_TYPE;
    if(EXPR_W(current,EXPR_TYPE)==type) return current;
    oldkind=EXPR_W(current,EXPR_KIND);
    kind=GET_TYPE_KIND_HOOK(type);
    /* first, targets that need no work or are impossible */
    switch(kind) {
    case TK_VOID: return NEW_EXPR_NODE_HOOK(EOP_CAST,type,current,0);
    case TK_ARRAY: case TK_FUNCTION: case TK_STRUCT: case TK_UNION: return 0;
    case TK_NEAR_PTR: case TK_SEG_PTR: case TK_FAR_PTR: case TK_HUGE_PTR:
        if(EXPR_W(current,EXPR_OP)==EOP_ADDR && oldkind==kind && TYPE_RECORDS_COMPATIBLE(EXPR_W(current,EXPR_TYPE),type,1)) {
            EXPR_W(current,EXPR_TYPE)=type;return current;
        }
    }
    /* then sources: pointers (based pointers become far first), floats, void */
    switch(oldkind) {
    case TK_NEAR_PTR: case TK_SEG_PTR: case TK_FAR_PTR: case TK_HUGE_PTR:
        if(EXPR_FLAGS[kind]&REAL_KIND) return 0;
        if(IS_BASED_POINTER_HOOK(EXPR_W(current,EXPR_TYPE)) && kind==TK_FAR_PTR) current=APPLY_BASED_POINTER_C(current);
        if(EXPR_W(current,EXPR_OP)==EOP_CONST && kind==TK_FAR_PTR && oldkind!=TK_FAR_PTR) return NEW_EXPR_NODE_HOOK(EOP_CAST,type,current,0);
        if(LANGUAGE_MODE!=LANG_ANSI && kind==oldkind && GET_TYPE_FLAGS_ALT_HOOK(EXPR_W(current,EXPR_TYPE))==GET_TYPE_FLAGS_ALT_HOOK(type)) {
            EXPR_W(current,EXPR_TYPE)=type;return current;
        }
        break;
    case TK_FLOAT: case TK_DOUBLE:
        if(EXPR_FLAGS[kind]&POINTER_KIND) return 0;
        break;
    case TK_VOID: case TK_STRUCT: case TK_UNION: return 0;
    }
    /* an addressable object (symbol or *p) narrowed to a smaller integer or pointer can
       just be read with the smaller type (a far to _seg conversion reads the segment word) */
    if(LANGUAGE_MODE!=LANG_ANSI && IS_ADDRESSABLE_NODE(current) && !(EXPR_FLAGS[oldkind]&REAL_KIND) && !(EXPR_FLAGS[kind]&REAL_KIND)) {
        size=SIZE_OF_TYPE_CHECKED_HOOK(type);
        oldsize=SIZE_OF_TYPE_CHECKED_HOOK(EXPR_W(current,EXPR_TYPE));
        if(size<=oldsize) {
            SEG_PTR_FROM_FAR_ADJUST(current,oldkind,kind);
            EXPR_W(current,EXPR_KIND)=kind;EXPR_W(current,EXPR_TYPE)=type;return current;
        }
    } else {
        if(EXPR_W(current,EXPR_OP)==EOP_ADDR && (EXPR_FLAGS[kind]&POINTER_KIND)) {
            EXPR_W(current,EXPR_KIND)=kind;EXPR_W(current,EXPR_TYPE)=type;return current;
        } else if(LANGUAGE_MODE!=LANG_ANSI && KIND_INFO_TABLE[oldkind*4]==KIND_INFO_TABLE[kind*4]) {
            EXPR_W(current,EXPR_KIND)=kind;EXPR_W(current,EXPR_TYPE)=type;return current;
        }
        /* integer constant: convert the value now */
        else if(EXPR_W(current,EXPR_OP)==EOP_CONST) {
            switch(kind) {
            case TK_FLOAT: case TK_DOUBLE: case TK_LDOUBLE:
                if(EXPR_FLAGS[oldkind]&UNSIGNED_KIND) RTL_ULONG_TO_LDOUBLE((unsigned long)EXPR_L(current,EXPR_VALUE),real);
                else RTL_LONG_TO_LDOUBLE(EXPR_L(current,EXPR_VALUE),real);
                if(kind==TK_FLOAT) RTL_LDOUBLE_ROUND_TO_FLOAT(real);
                else if(kind==TK_DOUBLE) RTL_LDOUBLE_ROUND_TO_DOUBLE(real);
                if(LANGUAGE_MODE==LANG_ANSI && LEX_COMPARE(real)) REPORT_ERROR(MSG_NUMERIC_CONSTANT_TOO);
                return NEW_REAL_CONSTANT_NODE(real,type);
            case TK_SEG_PTR:
                if(oldkind==TK_FAR_PTR || oldkind==TK_HUGE_PTR || oldkind==TK_ULONG || oldkind==TK_LONG)
                    EXPR_L(current,EXPR_VALUE)=(unsigned long)EXPR_W(current,EXPR_RIGHT);
            }
            EXPR_L(current,EXPR_VALUE)=TOKEN_CONVERT(EXPR_L(current,EXPR_VALUE),kind);
            EXPR_W(current,EXPR_KIND)=kind;EXPR_W(current,EXPR_TYPE)=type;return current;
        } else if(EXPR_W(current,EXPR_OP)==EOP_REAL_CONST) {
            RTL_MEMMOVE(real,MK_FP(EXPR_POOL_SEG,current+EXPR_LEFT),10);
            if(kind==TK_FLOAT) {
                RTL_LDOUBLE_ROUND_TO_FLOAT(real);
                RTL_MEMMOVE(MK_FP(EXPR_POOL_SEG,current+EXPR_LEFT),real,10);
            } else if(kind==TK_DOUBLE) {
                RTL_LDOUBLE_ROUND_TO_DOUBLE(real);
                RTL_MEMMOVE(MK_FP(EXPR_POOL_SEG,current+EXPR_LEFT),real,10);
            } else if(kind!=TK_LDOUBLE) {
                if(EXPR_FLAGS[kind]&UNSIGNED_KIND) EXPR_L(current,EXPR_VALUE)=RTL_LDOUBLE_TO_ULONG(real);
                else EXPR_L(current,EXPR_VALUE)=RTL_LDOUBLE_TO_LONG(real);
                EXPR_W(current,EXPR_OP)=EOP_CONST;
            }
            EXPR_W(current,EXPR_KIND)=kind;EXPR_W(current,EXPR_TYPE)=type;return current;
        }
        /* narrowing an integer expression: push the narrower type down into the tree where
           the operators allow it */
        else if(LANGUAGE_MODE!=LANG_ANSI && (EXPR_FLAGS[kind]&INTEGER_KIND) && (EXPR_FLAGS[oldkind]&INTEGER_KIND) && KIND_INFO_TABLE[kind*4+1]<KIND_INFO_TABLE[oldkind*4+1]) {
            if(EXPR_RETYPE_SHAPE[EXPR_W(current,EXPR_OP)]==0)
                return NEW_EXPR_NODE_HOOK(EOP_CAST,type,current,0);
            return RETYPE_EXPR_TREE(current,GET_TYPE_KIND_HOOK(type));
        } else if(LANGUAGE_MODE!=LANG_ANSI && kind==TK_FLOAT && oldkind==TK_DOUBLE && EXPR_W(current,EXPR_OP)==EOP_CAST && EXPR_W(EXPR_W(current,EXPR_LEFT),EXPR_KIND)==TK_FLOAT)
            return EXPR_W(current,EXPR_LEFT);
    }
    return NEW_EXPR_NODE_HOOK(EOP_CAST,type,current,0);
}


/* RETYPE_EXPR_TREE: gives the tree node the integer kind "kind" (narrower than its own),
   pushing the new type down into operands as the shape table allows; operands that
   cannot be retyped get a real conversion. */
static unsigned int near pascal RETYPE_EXPR_TREE(register unsigned int node,unsigned char kind)
{
    int oldkind;
    signed char shape;
    register unsigned int type;
    if(!node || !EXPR_W(node,EXPR_OP)) return 0;
    type=MODE_HOOK(kind);
    shape=EXPR_RETYPE_SHAPE[EXPR_W(node,EXPR_OP)];
    switch(shape) {
    case 0: return CONVERT_EXPRESSION_TYPE(node,type);
    case 1: SEG_PTR_FROM_FAR_ADJUST(node,EXPR_W(node,EXPR_KIND),kind);EXPR_W(node,EXPR_KIND)=kind;EXPR_W(node,EXPR_TYPE)=type;return node;
    case 3: EXPR_L(node,EXPR_VALUE)=TOKEN_CONVERT(EXPR_L(node,EXPR_VALUE),kind);EXPR_W(node,EXPR_KIND)=kind;EXPR_W(node,EXPR_TYPE)=type;return node;
    case 2:
        oldkind=EXPR_W(EXPR_W(node,EXPR_LEFT),EXPR_KIND);
        if(oldkind>TK_ULONG) { EXPR_W(node,EXPR_KIND)=kind;EXPR_W(node,EXPR_TYPE)=type;return node; }
        if(KIND_INFO_TABLE[kind*4+1]>KIND_INFO_TABLE[oldkind*4+1]) { EXPR_W(node,EXPR_KIND)=kind;EXPR_W(node,EXPR_TYPE)=type;return node; }
        return RETYPE_EXPR_TREE(EXPR_W(node,EXPR_LEFT),kind);
    default:
        if((unsigned char)(shape&0x10)) EXPR_W(node,EXPR_LEFT)=RETYPE_EXPR_TREE(EXPR_W(node,EXPR_LEFT),kind);
        if((unsigned char)(shape&0x20)) EXPR_W(node,EXPR_RIGHT)=RETYPE_EXPR_TREE(EXPR_W(node,EXPR_RIGHT),kind);
    }
    EXPR_W(node,EXPR_KIND)=kind;
    EXPR_W(node,EXPR_TYPE)=type;
    return node;
}


struct Range { long minimum,maximum; };
extern struct Range TYPE_RANGE_TABLE[];
/* NARROWEST_EXPR_KIND: smallest integer kind (by kind number) that can represent the
   value of the tree item: a constant uses TYPE_RANGE_TABLE (min/max per kind) to find
   the smallest kind holding it; a widening cast looks through to its operand; other
   operators take the larger of their operands' kinds. */
static unsigned char near pascal NARROWEST_EXPR_KIND(unsigned int item)
{
    int own_kind,candidate;
    unsigned char left,right;
    long value;
    register unsigned int node=item;
    register int flags;
    if(node==0) return 0;
    flags=EXPR_NARROW_SHAPE[EXPR_I(node,EXPR_OP)];
    switch(flags) {
    case 0:
        return (unsigned char)EXPR_I(node,EXPR_KIND);
    case 3:
        value=EXPR_L(node,EXPR_VALUE);
        if(value>=TYPE_RANGE_TABLE[1].minimum && value<=TYPE_RANGE_TABLE[1].maximum) candidate=TK_CHAR;
        else if(value>=0L && value<=TYPE_RANGE_TABLE[2].maximum) candidate=TK_UCHAR;
        else if(value>=TYPE_RANGE_TABLE[3].minimum && value<=TYPE_RANGE_TABLE[3].maximum) candidate=TK_SHORT;
        else if(value>=0L && value<=TYPE_RANGE_TABLE[4].maximum) candidate=TK_USHORT;
        else if(value>=TYPE_RANGE_TABLE[5].minimum && value<=TYPE_RANGE_TABLE[5].maximum) candidate=TK_INT;
        else if(value>=0L && value<=TYPE_RANGE_TABLE[6].maximum) candidate=TK_UINT;
        else return (unsigned char)EXPR_I(node,EXPR_KIND);
        if(EXPR_I(node,EXPR_KIND)>candidate)
            return candidate;
        else
            return (unsigned char)EXPR_I(node,EXPR_KIND);
    case 2:
        own_kind=EXPR_I(node,EXPR_KIND);
        candidate=EXPR_I(EXPR_I(node,EXPR_LEFT),EXPR_KIND);
        if(candidate>TK_ULONG || KIND_INFO_TABLE[own_kind*4+1]<=KIND_INFO_TABLE[candidate*4+1])
            return (unsigned char)EXPR_I(node,EXPR_KIND);
        return NARROWEST_EXPR_KIND(EXPR_I(node,EXPR_LEFT));
    default:
        if(flags&0x40) left=NARROWEST_EXPR_KIND(EXPR_I(node,EXPR_LEFT));
        else left=0;
        if(flags&0x80) right=NARROWEST_EXPR_KIND(EXPR_I(node,EXPR_RIGHT));
        else right=0;
        if(left==0) return right;
        if(right==0 || left>right)
            return left;
        else
            return right;
    }
}


/* NARROW_INTEGER_EXPR: if node is an int or long expression that could be computed in a
   narrower kind, retypes it to that kind. */
unsigned int far pascal NARROW_INTEGER_EXPR(register unsigned int node)
{
    unsigned char kind;
    if(node==0) return node;
    if(EXPR_I(node,EXPR_KIND)<=TK_UCHAR || EXPR_I(node,EXPR_KIND)>TK_ULONG || EXPR_NARROW_SHAPE[EXPR_I(node,EXPR_OP)]==0)
        return node;
    kind=NARROWEST_EXPR_KIND(node);
    if(EXPR_I(node,EXPR_KIND)==kind) return node;
    return RETYPE_EXPR_TREE(node,kind);
}


#define KIND(n) (*(unsigned int far *)MK_FP(EXPR_POOL_SEG,(n)))
/* IS_ADDRESSABLE_NODE: 1 for the symbol leaves and EOP_DEREF, i.e. nodes that name
   memory. */
int far pascal IS_ADDRESSABLE_NODE(register unsigned int node)
{
    if(KIND(node)==EOP_REGISTER || KIND(node)==6 || KIND(node)==EOP_LOCAL ||
           KIND(node)==EOP_SYMBOL || KIND(node)==EOP_DEREF)
        return 1;
    else
        return 0;
}
#undef KIND


static int near pascal EXPR_CONTAINS_CALL(register unsigned int node);
static unsigned int near pascal COPY_TREE_SKIP_POSTINC(register unsigned int node);
static unsigned int near pascal COPY_TREE_SKIP_ASSIGNS(register unsigned int node);
static unsigned int near pascal HOIST_LVALUE_ADDR_TO_TEMP(register unsigned int node);
/* C_EXPAND_COMPOUND_ASSIGN: turns "x op= y" (node) into "x = x op y". The operator is
   changed in place (op= minus 11 gives op, e.g. EOP_ADD_ASSIGN to EOP_ADD). If x
   contains a call, its address is computed once into a temporary (see
   HOIST_LVALUE_ADDR_TO_TEMP); otherwise x is copied, the copy read as operand losing
   its post-increments and the copy assigned to losing its assignments, so each side
   effect happens once. */
unsigned int far pascal C_EXPAND_COMPOUND_ASSIGN(register unsigned int node)
{
    register unsigned int child=EXPR_W(node,EXPR_LEFT);
    EXPR_W(node,EXPR_OP)+=EOP_ADD-EOP_ADD_ASSIGN;
    if(EXPR_CONTAINS_CALL(child)) EXPR_W(node,EXPR_LEFT)=HOIST_LVALUE_ADDR_TO_TEMP(child);
    else {
        EXPR_W(node,EXPR_LEFT)=COPY_TREE_SKIP_POSTINC(child);
        child=COPY_TREE_SKIP_ASSIGNS(child);
    }
    return NEW_EXPR_NODE_HOOK(EOP_ASSIGN,EXPR_W(node,EXPR_TYPE),COPY_TREE_SKIP_ASSIGNS(child),node);
}


/* C_EXPAND_POST_INC_DEC: turns x++ / x-- (node) into x += 1 / x -= 1 (operator minus 16)
   and hangs it in an EOP_POST_UPDATE node beside a copy of x, so the old value is the
   result. */
unsigned int far pascal C_EXPAND_POST_INC_DEC(register unsigned int node)
{
    unsigned int result,converted;
    register unsigned int operand=EXPR_W(node,EXPR_LEFT);
    EXPR_W(node,EXPR_OP)+=EOP_ADD_ASSIGN-EOP_POSTINC;
    if(EXPR_CONTAINS_CALL(operand)) converted=HOIST_LVALUE_ADDR_TO_TEMP(operand);
    else {
        converted=COPY_TREE_SKIP_POSTINC(operand);
        EXPR_W(node,EXPR_LEFT)=COPY_TREE_SKIP_ASSIGNS(operand);
    }
    result=NEW_EXPR_NODE_HOOK(EOP_POST_UPDATE,EXPR_W(node,EXPR_TYPE),converted,node);
    return result;
}


/* EXPR_CONTAINS_CALL: 1 when the tree contains a call (EOP_CALL). Leaves are the
   operators up to 7. */
static int near pascal EXPR_CONTAINS_CALL(register unsigned int node)
{
    if(!node)
        return 0;
    else if(EXPR_I(node,EXPR_OP)<=EOP_ELLIPSIS) return 0;
    else if(EXPR_I(node,EXPR_OP)==EOP_BITFIELD)
        return EXPR_CONTAINS_CALL(EXPR_I(node,EXPR_LEFT));
    else if(EXPR_I(node,EXPR_OP)==EOP_CALL)
        return 1;
    else
        return EXPR_CONTAINS_CALL(EXPR_I(node,EXPR_LEFT)) || EXPR_CONTAINS_CALL(EXPR_I(node,EXPR_RIGHT));
}


static unsigned int near pascal DUPLICATE_EXPR_NODE(unsigned int node);
/* COPY_TREE_SKIP_POSTINC: copies a tree, replacing each x++ / x-- by x. */
static unsigned int near pascal COPY_TREE_SKIP_POSTINC(register unsigned int node)
{
    if(!node) return 0;
    node=DUPLICATE_EXPR_NODE(node);
    if(EXPR_I(node,EXPR_OP)<=EOP_ELLIPSIS) return node;
    if(EXPR_I(node,EXPR_OP)==EOP_BITFIELD) {
        EXPR_I(node,EXPR_LEFT)=COPY_TREE_SKIP_POSTINC(EXPR_I(node,EXPR_LEFT));
        return node;
    }
    if(EXPR_I(node,EXPR_OP)==EOP_POSTINC || EXPR_I(node,EXPR_OP)==EOP_POSTDEC)
        return COPY_TREE_SKIP_POSTINC(EXPR_I(node,EXPR_LEFT));
    EXPR_I(node,EXPR_RIGHT)=COPY_TREE_SKIP_POSTINC(EXPR_I(node,EXPR_RIGHT));
    EXPR_I(node,EXPR_LEFT)=COPY_TREE_SKIP_POSTINC(EXPR_I(node,EXPR_LEFT));
    return node;
}


/* COPY_TREE_SKIP_ASSIGNS: copies a tree, replacing each assignment by its left side. */
static unsigned int near pascal COPY_TREE_SKIP_ASSIGNS(register unsigned int node)
{
    if(!node) return 0;
    node=DUPLICATE_EXPR_NODE(node);
    if(EXPR_I(node,EXPR_OP)<=EOP_ELLIPSIS) return node;
    if(EXPR_I(node,EXPR_OP)==EOP_BITFIELD) {
        EXPR_I(node,EXPR_LEFT)=COPY_TREE_SKIP_ASSIGNS(EXPR_I(node,EXPR_LEFT));
        return node;
    }
    if(EXPR_I(node,EXPR_OP)>=EOP_ASSIGN && EXPR_I(node,EXPR_OP)<=EOP_XOR_ASSIGN)
        return COPY_TREE_SKIP_ASSIGNS(EXPR_I(node,EXPR_LEFT));
    EXPR_I(node,EXPR_RIGHT)=COPY_TREE_SKIP_ASSIGNS(EXPR_I(node,EXPR_RIGHT));
    EXPR_I(node,EXPR_LEFT)=COPY_TREE_SKIP_ASSIGNS(EXPR_I(node,EXPR_LEFT));
    return node;
}


struct Node20 { unsigned char bytes[20]; };
/* DUPLICATE_EXPR_NODE: shallow copy of one node. */
static unsigned int near pascal DUPLICATE_EXPR_NODE(unsigned int node)
{
    register unsigned int copy=POOL_ALLOC(&EXPR_POOL_SEG,sizeof(struct Node20));
    *(struct Node20 far *)MK_FP(EXPR_POOL_SEG,copy)=*(struct Node20 far *)MK_FP(EXPR_POOL_SEG,node);
    return copy;
}


extern unsigned int (far pascal *NEW_TEMPORARY_HOOK)(unsigned int);
extern unsigned int (far pascal *NEW_SYMBOL_NODE_HOOK)(unsigned int,unsigned int,unsigned int,unsigned int,unsigned int);
extern unsigned int (far pascal *NEW_BITFIELD_NODE_HOOK)(unsigned int,unsigned int,unsigned char,unsigned char);
/* HOIST_LVALUE_ADDR_TO_TEMP: node is *p (EOP_DEREF), possibly inside a bitfield node
   (EOP_BITFIELD). Creates a temporary t for p, changes node in place to read *t, and
   returns a new tree *(t = p) (with the same bitfield wrapper). Using the new tree once
   and node afterwards evaluates p only once. */
static unsigned int near pascal HOIST_LVALUE_ADDR_TO_TEMP(REGISTER_20 unsigned int node)
{
    unsigned int root,target,save,result,temporary;
    register unsigned int child;
    if(EXPR_W(node,EXPR_OP)==EOP_BITFIELD) root=EXPR_W(node,EXPR_LEFT);
    else root=node;
    child=EXPR_W(root,EXPR_LEFT);
    temporary=NEW_TEMPORARY_HOOK(EXPR_W(child,EXPR_TYPE));
    target=NEW_SYMBOL_NODE_HOOK(EOP_LOCAL,EXPR_W(child,EXPR_TYPE),temporary,0,0);
    EXPR_W(root,EXPR_LEFT)=NEW_SYMBOL_NODE_HOOK(EOP_LOCAL,EXPR_W(child,EXPR_TYPE),temporary,0,0);
    save=NEW_EXPR_NODE_HOOK(EOP_ASSIGN,EXPR_W(child,EXPR_TYPE),target,child);
    result=NEW_EXPR_NODE_HOOK(EOP_DEREF,EXPR_W(root,EXPR_TYPE),save,0);
    if(EXPR_W(node,EXPR_OP)==EOP_BITFIELD) result=NEW_BITFIELD_NODE_HOOK(result,EXPR_W(node,EXPR_TYPE),EXPR_B(node,EXPR_BIT_WIDTH),EXPR_B(node,EXPR_BIT_SHIFT));
    return result;
}


extern int (far pascal *TREE_HAS_SIDE_EFFECTS_HOOK)(unsigned int);
/* C_HAS_SIDE_EFFECTS: 1 when the tree contains an assignment, x++/x-- or a call
   (EOP_CALL). Leaves have none. Walks the left spine in a loop and recurses into right
   operands through TREE_HAS_SIDE_EFFECTS_HOOK. */
int far pascal C_HAS_SIDE_EFFECTS(register unsigned int node)
{
    while(node) {
        switch(EXPR_W(node,EXPR_OP)) {
        case EOP_SYMBOL: case EOP_CONST: case EOP_REAL_CONST: case EOP_REGISTER: case EOP_LOCAL: case 6: case EOP_ELLIPSIS:
            return 0;
        case EOP_ASSIGN: case EOP_ADD_ASSIGN: case EOP_SUB_ASSIGN: case EOP_MUL_ASSIGN: case EOP_DIV_ASSIGN: case EOP_MOD_ASSIGN:
        case EOP_SHL_ASSIGN: case EOP_SHR_ASSIGN: case EOP_AND_ASSIGN: case EOP_OR_ASSIGN: case EOP_XOR_ASSIGN:
        case EOP_POSTINC: case EOP_POSTDEC: case EOP_CALL:
            return 1;
        case EOP_BITFIELD: node=EXPR_W(node,EXPR_LEFT);break;
        default:
            if(EXPR_W(node,EXPR_RIGHT) && TREE_HAS_SIDE_EFFECTS_HOOK(EXPR_W(node,EXPR_RIGHT)))
                return 1;
            node=EXPR_W(node,EXPR_LEFT);
        }
    }
    return 0;
}


extern unsigned int (far pascal *NEW_CONST_NODE_HOOK)(unsigned int,long);
/* SEG_PTR_FROM_FAR_ADJUST: when a far or huge pointer object is read as a _seg pointer
   (kind TK_SEG_PTR), the segment is the high word: for a symbol leaf the offset in
   EXPR_RIGHT is moved up by 2, for *p the pointer becomes p + 2. */
void far pascal SEG_PTR_FROM_FAR_ADJUST(register unsigned int node,unsigned int oldkind,unsigned int kind)
{
    register unsigned int temporary;
    if(kind!=TK_SEG_PTR)
        return;
    if(oldkind!=TK_FAR_PTR && oldkind!=TK_HUGE_PTR)
        return;
    switch(EXPR_I(node,EXPR_OP)) {
    case EOP_SYMBOL: case EOP_LOCAL: case 6: EXPR_I(node,EXPR_RIGHT)+=2;break;
    case EOP_DEREF:
        temporary=NEW_CONST_NODE_HOOK(MODE_HOOK(TK_INT),2L);
        temporary=NEW_EXPR_NODE_HOOK(EOP_ADD,EXPR_I(EXPR_I(node,EXPR_LEFT),EXPR_TYPE),EXPR_I(node,EXPR_LEFT),temporary);
        EXPR_I(node,EXPR_LEFT)=FOLD_EXPRESSION(temporary);
    }
}
