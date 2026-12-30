/* target: ovr116_C58UNIT */
/* opts: -mm -y -G- -O -Z -p -Y */
/* Role: expressions: second set of expression-node constructors and rewriting of compound
   assignment and post-increment trees with temporaries; probably reached through back-end
   hooks. Entry points: CPP_RESET_NODES, CPP_NEW_NODE, CPP_NEW_NODE_WITH_FLAGS, CPP_NEW_CONSTANT_NODE,
   CPP_NEW_BITFIELD_NODE, CPP_EXPAND_COMPOUND_ASSIGN, CPP_EXPAND_POST_INC_DEC,
   CPP_HAS_SIDE_EFFECTS. Map of all sources: docs/SOURCE-MAP.md. */
/* Overview: a second copy, in another overlay (ovr116), of the C-mode node constructors
   and tree rewrites of expr/EXPRMAKE.C. The bodies match one for one; only the names
   differ, and several names here say little about what the code does:
     CPP_RESET_NODES     = C_RESET_NODES       CPP_NEW_NODE  = C_NEW_NODE
     CPP_NEW_NODE_WITH_FLAGS      = C_NEW_NODE_WITH_FLAGS    CPP_NEW_CONSTANT_NODE = C_NEW_CONSTANT_NODE
     CPP_NEW_BITFIELD_NODE = C_NEW_BITFIELD_NODE     CPP_EXPAND_COMPOUND_ASSIGN = C_EXPAND_COMPOUND_ASSIGN
     CPP_EXPAND_POST_INC_DEC   = C_EXPAND_POST_INC_DEC   BCC_NODE_TEST2   = EXPR_CONTAINS_CALL
     BCC_NODE_REBUILD   = COPY_TREE_SKIP_POSTINC
     BCC_NODE_CLONE     = COPY_TREE_SKIP_ASSIGNS
     BCC_NODE_COPY_NEAR = DUPLICATE_EXPR_NODE
     BCC_NODE_NORMALIZE = HOIST_LVALUE_ADDR_TO_TEMP
     CPP_HAS_SIDE_EFFECTS      = C_HAS_SIDE_EFFECTS
   See the comments in expr/EXPRMAKE.C for what each one does. The local macros W, B and
   L read a word, a byte and a long of a node, K its operator. */
#include "VERSION.H"
#include "EXPRNOD2.H"
#include "FIELDS.H"
#define W(node,field) (*(NodeWord far *)MK_FP(EXPR_POOL_SEG.segment,(node)+(field)))
#define K(node) (*(int far *)MK_FP(EXPR_POOL_SEG.segment,(node)))
#define B(node,field) (*(NodeByte far *)MK_FP(EXPR_POOL_SEG.segment,(node)+(field)))
#define L(node,field) (*(long far *)MK_FP(EXPR_POOL_SEG.segment,(node)+(field)))
#define RECORD(node) (*(struct ExprNode far *)MK_FP(EXPR_POOL_SEG.segment,(node)))
#ifdef TC101
/* 1.01 keeps this type parameter in the frame, not in a register */
#define TYPE_ARG_REGISTER
#else
#define TYPE_ARG_REGISTER register
#endif

/* CPP_RESET_NODES: empties the expression pool (C_RESET_NODES). */
void far pascal CPP_RESET_NODES(void)
{
    EXPR_POOL_SEG.free_list=0;
    EXPR_POOL_SEG.used=2;
}

/* CPP_NEW_NODE: node with operator kind, type and operands (C_NEW_NODE). */
unsigned int far pascal CPP_NEW_NODE(signed char kind,register unsigned int type,unsigned int left,unsigned int right)
{
    register unsigned int node;
    node=POOL_ALLOC((unsigned int far *)&EXPR_POOL_SEG,sizeof(struct ExprNode));
    W(node,EXPR_TYPE)=type;
    K(node)=kind;
    W(node,EXPR_QUAL_FLAGS)=0;
    B(node,EXPR_NODE_FLAGS)=0;
    B(node,EXPR_NODE_FLAGS2)=0;
    if(type) W(node,EXPR_KIND)=GET_TYPE_KIND_HOOK(type);
    else W(node,EXPR_KIND)=TK_UNDEFINED;
    W(node,EXPR_LEFT)=left;
    W(node,EXPR_RIGHT)=right;
    return node;
}

/* CPP_NEW_NODE_WITH_FLAGS: as CPP_NEW_NODE, also setting the qualifier flags word to mode. */
unsigned int far pascal CPP_NEW_NODE_WITH_FLAGS(signed char kind,register unsigned int type,unsigned int left,unsigned int right,signed char mode)
{
    register unsigned int node;
    node=POOL_ALLOC((unsigned int far *)&EXPR_POOL_SEG,sizeof(struct ExprNode));
    W(node,EXPR_TYPE)=type;
    K(node)=kind;
    W(node,EXPR_QUAL_FLAGS)=mode;
    B(node,EXPR_NODE_FLAGS)=0;
    B(node,EXPR_NODE_FLAGS2)=0;
    if(type) W(node,EXPR_KIND)=GET_TYPE_KIND_HOOK(type);
    else W(node,EXPR_KIND)=TK_UNDEFINED;
    W(node,EXPR_LEFT)=left;
    W(node,EXPR_RIGHT)=right;
    return node;
}

#ifdef IDE
/* The debugger's expressions: the IDE has here, in place of CPP_NEW_CONSTANT_NODE, the node of a
   floating constant and C's conversion of an expression. */
#include "DATA.H"
#include "IDE.H"
#include "MSG.H"
#include "POOL.H"
extern unsigned int INT_TYPE;
extern void far * far pascal RTL_MEMMOVE(void far *,void far *,unsigned int);
extern unsigned char KIND_INFO_TABLE[];
extern unsigned int DEBUG_PROGRAM_STATE;        /* 2 when the debugged program is loaded (inferred) */
/* the registers of that program: `savedRegisters' of bc20/bc/src/include/DEBUGTAB.H, by the name that gives its place */
extern unsigned int ownSavedRegistersSet[];       /* AX, BX, CX, DX, BP, SI, DI, DS ... */
#define DEBUG_DATA_SEGMENT ownSavedRegistersSet[7]
extern unsigned int (far pascal *GET_TYPE_FLAGS_ALT_HOOK)(unsigned int);
extern long (far pascal *TOKEN_CONVERT)(long,int);
extern void far pascal RTL_ULONG_TO_LDOUBLE(unsigned long,void far *);
extern void far pascal RTL_LONG_TO_LDOUBLE(long,void far *);
extern void far pascal RTL_LDOUBLE_ROUND_TO_FLOAT(void far *);
extern void far pascal RTL_LDOUBLE_ROUND_TO_DOUBLE(void far *);
extern unsigned long far pascal RTL_LDOUBLE_TO_ULONG(void far *);
extern long far pascal RTL_LDOUBLE_TO_LONG(void far *);

/* BCC_NODE_REAL: floating constant (EOP_REAL_CONST) from the 10 bytes at value
   (NEW_REAL_CONSTANT_NODE). */
unsigned int far pascal BCC_NODE_REAL(void far *value,REGISTER_NOT_TC unsigned int type)
{
    register unsigned int node;
    node=POOL_ALLOC((unsigned int far *)&EXPR_POOL_SEG,sizeof(struct ExprNode));
    W(node,EXPR_TYPE)=type;
    K(node)=EOP_REAL_CONST;
    W(node,EXPR_KIND)=GET_TYPE_KIND_HOOK(type);
    W(node,EXPR_QUAL_FLAGS)=0;
    B(node,EXPR_NODE_FLAGS)=0;
    B(node,EXPR_NODE_FLAGS2)=0;
    RTL_MEMMOVE(MK_FP(EXPR_POOL_SEG.segment,node+10),value,10);
    return node;
}

/* BCC_NODE_TO_TYPE: converts node to type (CONVERT_EXPRESSION_TYPE, for C only). For the
   debugger a near constant becomes a far pointer: from a _seg constant with offset 0, from
   an offset with the debugged program's data segment. */
unsigned int far pascal BCC_NODE_TO_TYPE(unsigned int node,unsigned int type)
{
    unsigned int oldkind,kind;
    char real[10];

    if(K(node)==0) return node;
    if(TYPE_W(type,TYPE_KIND)==TK_ENUM)
        type=INT_TYPE;
    if(W(node,EXPR_TYPE)==type) return node;
    oldkind=W(node,EXPR_KIND);
    kind=GET_TYPE_KIND_HOOK(type);
    switch(kind) {
    case TK_VOID:
        return ((NewNodeWithWords)NEW_EXPR_NODE_HOOK)(0x35,type,node,0);
    }
    switch(oldkind) {
    case TK_NEAR_PTR:case TK_SEG_PTR:case TK_FAR_PTR:case TK_HUGE_PTR:
        if(K(node)==EOP_CONST && kind==TK_FAR_PTR && oldkind!=TK_FAR_PTR) {
            if(!COMPILING) {
                if(oldkind==TK_SEG_PTR) {
                    L(node,EXPR_VALUE)=(unsigned long)W(node,EXPR_LEFT)<<16;
                    return node;
                }
                if(DEBUG_PROGRAM_STATE==2) {
                    L(node,EXPR_VALUE)=((unsigned long)DEBUG_DATA_SEGMENT<<16)|W(node,EXPR_LEFT);
                    return node;
                } else
                    _REPORT_ERROR(MSG_NEAR_POINTER_CONVERSION);
            }
            return ((NewNodeWithWords)NEW_EXPR_NODE_HOOK)(0x35,type,node,0);
        }
        if(kind==oldkind && GET_TYPE_FLAGS_ALT_HOOK(W(node,EXPR_TYPE))==GET_TYPE_FLAGS_ALT_HOOK(type)) {
            if(!COMPILING && K(node)==EOP_ADDR)
                W(W(node,EXPR_LEFT),EXPR_KIND)=TK_INT;
            W(node,EXPR_TYPE)=type;
            return node;
        }
        break;
    }
    if(K(node)==EOP_ADDR && (EXPR_FLAGS[kind]&POINTER_KIND)) {
        if(!COMPILING)
            W(W(node,EXPR_LEFT),EXPR_KIND)=TK_INT;
        W(node,EXPR_KIND)=kind;
        W(node,EXPR_TYPE)=type;
        return node;
    } else if(KIND_INFO_TABLE[oldkind*4]==KIND_INFO_TABLE[kind*4]) {
        W(node,EXPR_KIND)=kind;
        W(node,EXPR_TYPE)=type;
        return node;
    } else if(K(node)==EOP_CONST) {
        switch(kind) {
        case TK_FLOAT:case TK_DOUBLE:case TK_LDOUBLE:
            if(EXPR_FLAGS[oldkind]&UNSIGNED_KIND)
                RTL_ULONG_TO_LDOUBLE(L(node,EXPR_VALUE),real);
            else
                RTL_LONG_TO_LDOUBLE(L(node,EXPR_VALUE),real);
            if(kind==TK_FLOAT)
                RTL_LDOUBLE_ROUND_TO_FLOAT(real);
            else if(kind==TK_DOUBLE)
                RTL_LDOUBLE_ROUND_TO_DOUBLE(real);
            return BCC_NODE_REAL(real,type);
#if defined(TC101) && defined(IDE)
        default:
            L(node,EXPR_VALUE)=TOKEN_CONVERT(L(node,EXPR_VALUE),kind);
            break;
        }
#else
        }
        L(node,EXPR_VALUE)=TOKEN_CONVERT(L(node,EXPR_VALUE),kind);
#endif
        W(node,EXPR_KIND)=kind;
        W(node,EXPR_TYPE)=type;
        return node;
    } else if(K(node)==EOP_REAL_CONST) {
        RTL_MEMMOVE(real,MK_FP(EXPR_POOL_SEG.segment,node+10),10);
        if(kind==TK_FLOAT) {
            RTL_LDOUBLE_ROUND_TO_FLOAT(real);
            RTL_MEMMOVE(MK_FP(EXPR_POOL_SEG.segment,node+10),real,10);
        } else if(kind==TK_DOUBLE) {
            RTL_LDOUBLE_ROUND_TO_DOUBLE(real);
            RTL_MEMMOVE(MK_FP(EXPR_POOL_SEG.segment,node+10),real,10);
        } else if(kind!=TK_LDOUBLE) {
            if(EXPR_FLAGS[kind]&UNSIGNED_KIND)
                L(node,EXPR_VALUE)=RTL_LDOUBLE_TO_ULONG(real);
            else
                L(node,EXPR_VALUE)=RTL_LDOUBLE_TO_LONG(real);
            K(node)=EOP_CONST;
        }
        W(node,EXPR_KIND)=kind;
        W(node,EXPR_TYPE)=type;
        return node;
    } else if(kind==TK_FLOAT && oldkind==TK_DOUBLE && K(node)==EOP_CAST && W(W(node,EXPR_LEFT),EXPR_KIND)==TK_FLOAT)
        return W(node,EXPR_LEFT);
    return ((NewNodeWithWords)NEW_EXPR_NODE_HOOK)(0x35,type,node,0);
}
#else
/* CPP_NEW_CONSTANT_NODE: integer constant node (EOP_CONST) of type with value. */
unsigned int far pascal CPP_NEW_CONSTANT_NODE(register unsigned int type,long value)
{
    register unsigned int node;
    node=POOL_ALLOC((unsigned int far *)&EXPR_POOL_SEG,sizeof(struct ExprNode));
    W(node,EXPR_TYPE)=type;
    K(node)=EOP_CONST;
    W(node,EXPR_QUAL_FLAGS)=0;
    B(node,EXPR_NODE_FLAGS)=0;
    B(node,EXPR_NODE_FLAGS2)=0;
    if(type) W(node,EXPR_KIND)=GET_TYPE_KIND_HOOK(type);
    else W(node,EXPR_KIND)=TK_UNDEFINED;
    L(node,EXPR_VALUE)=value;
    return node;
}
#endif

/* CPP_NEW_BITFIELD_NODE: a bitfield access node (EOP_BITFIELD) of object
   (C_NEW_BITFIELD_NODE). */
unsigned int far pascal CPP_NEW_BITFIELD_NODE(unsigned int object,TYPE_ARG_REGISTER unsigned int type,unsigned char width,unsigned char shift)
{
    register unsigned int node;
    node=POOL_ALLOC((unsigned int far *)&EXPR_POOL_SEG,sizeof(struct ExprNode));
    W(node,EXPR_TYPE)=type;
    K(node)=EOP_BITFIELD;
    W(node,EXPR_KIND)=GET_TYPE_KIND_HOOK(type);
    W(node,EXPR_QUAL_FLAGS)=0;
    B(node,EXPR_NODE_FLAGS)=0;
    B(node,EXPR_NODE_FLAGS2)=0;
    W(node,EXPR_LEFT)=object;
    B(node,EXPR_BIT_WIDTH)=width;
    B(node,EXPR_BIT_SHIFT)=shift;
    return node;
}

/* CPP_EXPAND_COMPOUND_ASSIGN: x op= y into x = x op y (C_EXPAND_COMPOUND_ASSIGN). */
unsigned int far pascal CPP_EXPAND_COMPOUND_ASSIGN(register unsigned int node)
{
    register unsigned int left;
    left=W(node,EXPR_LEFT);
    W(node,EXPR_OP)+=EOP_ADD-EOP_ADD_ASSIGN;
    if(BCC_NODE_TEST2(left)) W(node,EXPR_LEFT)=BCC_NODE_NORMALIZE(left);
    else {
        W(node,EXPR_LEFT)=BCC_NODE_REBUILD(left);
        left=BCC_NODE_CLONE(left);
    }
    return ((NewNodeWithWords)NEW_EXPR_NODE_HOOK)(EOP_ASSIGN,W(node,EXPR_TYPE),BCC_NODE_CLONE(left),node);
}

/* CPP_EXPAND_POST_INC_DEC: x++ / x-- into sequence(old x, x += 1) (C_EXPAND_POST_INC_DEC). */
unsigned int far pascal CPP_EXPAND_POST_INC_DEC(register unsigned int node)
{
    unsigned int result;
    register unsigned int left;
    left=W(node,EXPR_LEFT);
    W(node,EXPR_OP)+=EOP_ADD_ASSIGN-EOP_POSTINC;
    if(BCC_NODE_TEST2(left)) result=BCC_NODE_NORMALIZE(left);
    else {
        result=BCC_NODE_REBUILD(left);
        W(node,EXPR_LEFT)=BCC_NODE_CLONE(left);
    }
    return ((NewNodeWithWords)NEW_EXPR_NODE_HOOK)(EOP_POST_UPDATE,W(node,EXPR_TYPE),result,node);
}

/* BCC_NODE_TEST2: 1 when the tree contains a call (EXPR_CONTAINS_CALL). */
static int near pascal BCC_NODE_TEST2(register unsigned int node)
{
    if(!node) return 0;
    else if(K(node)<=EOP_ELLIPSIS) return 0;
    else if(K(node)==EOP_BITFIELD) return BCC_NODE_TEST2(W(node,EXPR_LEFT));
    else if(K(node)==EOP_CALL) return 1;
    else return BCC_NODE_TEST2(W(node,EXPR_LEFT)) || BCC_NODE_TEST2(W(node,EXPR_RIGHT));
}

/* BCC_NODE_REBUILD: copy of a tree with x++ / x-- replaced by x. */
static unsigned int near pascal BCC_NODE_REBUILD(register unsigned int node)
{
    if(!node) return 0;
    node=BCC_NODE_COPY_NEAR(node);
    if(K(node)<=EOP_ELLIPSIS) return node;
    if(K(node)==EOP_BITFIELD) {
        W(node,EXPR_LEFT)=BCC_NODE_REBUILD(W(node,EXPR_LEFT));
        return node;
    }
    if(K(node)==EOP_POSTINC || K(node)==EOP_POSTDEC)
        return BCC_NODE_REBUILD(W(node,EXPR_LEFT));
    W(node,EXPR_RIGHT)=BCC_NODE_REBUILD(W(node,EXPR_RIGHT));
    W(node,EXPR_LEFT)=BCC_NODE_REBUILD(W(node,EXPR_LEFT));
    return node;
}

/* BCC_NODE_CLONE: copy of a tree with each assignment replaced by its left side. */
static unsigned int near pascal BCC_NODE_CLONE(register unsigned int node)
{
    if(!node) return 0;
    node=BCC_NODE_COPY_NEAR(node);
    if(K(node)<=EOP_ELLIPSIS) return node;
    if(K(node)==EOP_BITFIELD) {
        W(node,EXPR_LEFT)=BCC_NODE_CLONE(W(node,EXPR_LEFT));
        return node;
    }
    if(K(node)>=EOP_ASSIGN && K(node)<=EOP_XOR_ASSIGN)
        return BCC_NODE_CLONE(W(node,EXPR_LEFT));
    W(node,EXPR_RIGHT)=BCC_NODE_CLONE(W(node,EXPR_RIGHT));
    W(node,EXPR_LEFT)=BCC_NODE_CLONE(W(node,EXPR_LEFT));
    return node;
}

/* BCC_NODE_COPY_NEAR: shallow copy of one node. */
static unsigned int near pascal BCC_NODE_COPY_NEAR(unsigned int node)
{
    register unsigned int copy;
    copy=POOL_ALLOC((unsigned int far *)&EXPR_POOL_SEG,sizeof(struct ExprNode));
    RECORD(copy)=RECORD(node);
    return copy;
}

/* BCC_NODE_NORMALIZE: *p (or a bitfield of *p) into *(t = p), leaving node reading *t
   (HOIST_LVALUE_ADDR_TO_TEMP). */
static unsigned int near pascal BCC_NODE_NORMALIZE(REGISTER_20 unsigned int node)
{
    unsigned int root,target,save,result,temporary;
    register unsigned int child;
    if(K(node)==EOP_BITFIELD) root=W(node,EXPR_LEFT);
    else root=node;
    child=W(root,EXPR_LEFT);
    temporary=NEW_TEMPORARY_HOOK(W(child,EXPR_TYPE));
    target=((NewSymbolNodeWithWords)NEW_SYMBOL_NODE_HOOK)(EOP_LOCAL,W(child,EXPR_TYPE),temporary,0,0);
    W(root,EXPR_LEFT)=((NewSymbolNodeWithWords)NEW_SYMBOL_NODE_HOOK)(EOP_LOCAL,W(child,EXPR_TYPE),temporary,0,0);
    save=((NewNodeWithWords)NEW_EXPR_NODE_HOOK)(EOP_ASSIGN,W(child,EXPR_TYPE),target,child);
    result=((NewNodeWithWords)NEW_EXPR_NODE_HOOK)(EOP_DEREF,W(root,EXPR_TYPE),save,0);
    if(K(node)==EOP_BITFIELD)
        result=NEW_BITFIELD_NODE_HOOK(result,W(node,EXPR_TYPE),B(node,EXPR_BIT_WIDTH),B(node,EXPR_BIT_SHIFT));
    return result;
}

/* CPP_HAS_SIDE_EFFECTS: 1 when the tree has a side effect (C_HAS_SIDE_EFFECTS). */
int far pascal CPP_HAS_SIDE_EFFECTS(register unsigned int node)
{
    while(node) {
        switch(K(node)) {
        case EOP_SYMBOL:case EOP_CONST:case EOP_REAL_CONST:case EOP_REGISTER:case EOP_LOCAL:case 6:case EOP_ELLIPSIS:
            return 0;
        case EOP_ASSIGN:case EOP_ADD_ASSIGN:case EOP_SUB_ASSIGN:case EOP_MUL_ASSIGN:case EOP_DIV_ASSIGN:case EOP_MOD_ASSIGN:case EOP_SHL_ASSIGN:
        case EOP_SHR_ASSIGN:case EOP_AND_ASSIGN:case EOP_OR_ASSIGN:case EOP_XOR_ASSIGN:case EOP_POSTINC:case EOP_POSTDEC:case EOP_CALL:
            return 1;
        case EOP_BITFIELD:
            node=W(node,EXPR_LEFT);
            continue;
        default:
            if(W(node,EXPR_RIGHT) && TREE_HAS_SIDE_EFFECTS_HOOK(W(node,EXPR_RIGHT))) return 1;
        }
        node=W(node,EXPR_LEFT);
    }
    return 0;
}
