/* target: ovr130_C123UNIT */
/* opts: -mm -G -O -Z -p -Y -y -k- */
/* Role: constant folding. Entry points: FOLD_STATEMENT_EXPR, FOLD_EXPRESSION,
   FOLD_CONSTANT_NODE, LOG2_POWER_OF_TWO, NARROW_FAR_POINTER. Map of all sources:
   docs/SOURCE-MAP.md. */
#include <dos.h>
#include "BUILD.H"
#include "RTL.H"
#include "DATA.H"
#include "EXPROP.H"
#include "MSG.H"
#include "POOL.H"
#include "IDE.H"
#include "VERSION.H"

/* Expression-tree simplification and constant folding. */
/* Overview: tree simplification and constant folding for the C-mode front end (20-byte
   nodes, TYPE_C_* types, nodes made through NEW_EXPR_NODE_HOOK). FOLD_EXPRESSION walks
   a tree bottom up and rewrites it into cheaper equal forms before code generation:
   multiplication, unsigned division and unsigned remainder by a power of two become
   shifts and masks; *&x and &*p cancel; adding a constant to the address of a variable
   is folded into the variable leaf's offset (EXPR_RIGHT of EOP_SYMBOL and EOP_LOCAL);
   chains of + * & | ^ are reassociated so their constants meet and fold; x+0, x|0, x^0,
   x*1 disappear; a ?: with a constant condition picks its arm; !(a < b) becomes a >= b;
   relational compares of far pointers compare only the offsets. FOLD_CONSTANT_NODE then
   computes nodes whose operands are all constants (integers as long, floating values
   through the long double helpers), reporting overflow of signed constants and division
   by zero. FOLD_STATEMENT_EXPR is the entry for a whole expression statement: it first
   moves x += c and x++ on simple variables out of the expression (HOIST_SIDE_EFFECTS).
   NARROW_FAR_POINTER turns a far pointer expression into a near one when its segment is
   known (addresses of statics, locals, or casts from near pointers). Operators below
   EOP_ADD are leaves. The stack check in FOLD_EXPRESSION stops very deep trees with
   MSG_OUT_MEMORY. */


extern unsigned int  EXPR_POOL_SEG;
static void near pascal HOIST_SIDE_EFFECTS(unsigned int far *,unsigned int far *,unsigned int,unsigned int);
extern unsigned int far pascal FOLD_EXPRESSION_BODY(unsigned int);
/* FOLD_STATEMENT_EXPR: simplifies the expression of an expression statement (its value
   is not used): moves side effects out (HOIST_SIDE_EFFECTS) and folds the tree. */
unsigned int far pascal FOLD_STATEMENT_EXPR(unsigned int node)
{
    if(node==0 || *(unsigned int far *)MK_FP(EXPR_POOL_SEG,node+EXPR_KIND)==TK_UNDEFINED) return node;
    HOIST_SIDE_EFFECTS(&node,&node,node,3);
    return FOLD_EXPRESSION_BODY(node);
}


struct Node20 { unsigned char bytes[20]; };
extern unsigned int far pascal POOL_ALLOC(unsigned int far *,unsigned int);
extern unsigned int (far pascal *NEW_EXPR_NODE_HOOK)(unsigned int,unsigned int,unsigned int,unsigned int);
#define N(n) (*(struct Node20 far *)MK_FP(EXPR_POOL_SEG,(n)))
/* HOIST_SIDE_EFFECTS: in the statement tree *root, finds x += c / x -= c and x++ / x--
   applied to a simple variable (leaf operator <= 7) somewhere below the root, replaces
   them by a plain copy of x (*output), and puts the update itself next to the root: x
   += c before it ((x += c), root), and x++ after it (an EOP_POST_UPDATE node with the
   update as its right side, through POST_TO_ASSIGN_OP). Bit 1 of flags allows moving
   updates before, bit 2 after. The search does not enter ?:, && , || or calls, whose
   operands may not all be evaluated; for a comma only the right side keeps "after" and
   the left side is handled as a statement of its own. */
static void near pascal HOIST_SIDE_EFFECTS(unsigned int far *root,unsigned int far *output,register unsigned int node,register unsigned int flags)
{
    unsigned int child,temporary;

    for(;;) {
        child=EXPR_I(node,EXPR_LEFT);
        switch(EXPR_I(node,EXPR_OP)) {
        case EOP_SYMBOL:case EOP_CONST:case EOP_REAL_CONST:case EOP_REGISTER:case EOP_LOCAL:case 6:case EOP_ELLIPSIS:
        case EOP_QUESTION:case EOP_ANDAND:case EOP_OROR:case EOP_CALL:
            return;
        case EOP_ADD_ASSIGN:case EOP_SUB_ASSIGN:
            if(*root==node) break;
            if(!(flags&1)) break;
            if(EXPR_I(child,EXPR_OP)>EOP_ELLIPSIS) break;
            temporary=NEW_EXPR_NODE_HOOK(EXPR_I(node,EXPR_OP),EXPR_I(node,EXPR_TYPE),child,EXPR_I(node,EXPR_RIGHT));
            *output=POOL_ALLOC(&EXPR_POOL_SEG,sizeof(struct Node20));
            N(*output)=N(child);
            *root=NEW_EXPR_NODE_HOOK(EOP_COMMA,EXPR_I(*root,EXPR_TYPE),temporary,*root);
            return;
        case EOP_POSTINC:case EOP_POSTDEC:
            if(*root==node) break;
            if(!(flags&2)) break;
            if(EXPR_I(child,EXPR_OP)>EOP_ELLIPSIS) break;
            temporary=NEW_EXPR_NODE_HOOK(POST_TO_ASSIGN_OP[EXPR_I(node,EXPR_OP)],EXPR_I(node,EXPR_TYPE),child,EXPR_I(node,EXPR_RIGHT));
            *output=POOL_ALLOC(&EXPR_POOL_SEG,sizeof(struct Node20));
            N(*output)=N(child);
            *root=NEW_EXPR_NODE_HOOK(EOP_POST_UPDATE,EXPR_I(*root,EXPR_TYPE),*root,temporary);
            return;
        case EOP_DEREF:
            break;
        case EOP_BITFIELD:
            child=EXPR_I(node,EXPR_LEFT);
            HOIST_SIDE_EFFECTS(root,&child,EXPR_I(node,EXPR_LEFT),flags);
            EXPR_I(node,EXPR_LEFT)=child;
            return;
        case EOP_COMMA:
            if(flags&2) {
                child=EXPR_I(node,EXPR_RIGHT);
                HOIST_SIDE_EFFECTS(root,&child,EXPR_I(node,EXPR_RIGHT),2);
                EXPR_I(node,EXPR_RIGHT)=child;
            }
            child=EXPR_I(node,EXPR_LEFT);
            HOIST_SIDE_EFFECTS(&child,&child,EXPR_I(node,EXPR_LEFT),3);
            EXPR_I(node,EXPR_LEFT)=child;
            return;
        }
        if(EXPR_I(node,EXPR_RIGHT)) {
            child=EXPR_I(node,EXPR_RIGHT);
            HOIST_SIDE_EFFECTS(root,&child,EXPR_I(node,EXPR_RIGHT),flags);
            EXPR_I(node,EXPR_RIGHT)=child;
        }
        if(EXPR_I(node,EXPR_LEFT)) {
            child=EXPR_I(node,EXPR_LEFT);
            HOIST_SIDE_EFFECTS(root,&child,EXPR_I(node,EXPR_LEFT),flags);
            EXPR_I(node,EXPR_LEFT)=child;
        }
        return;
    }
}
#undef N


unsigned int far pascal FOLD_CONSTANT_NODE(register unsigned int node);
extern unsigned int (far pascal *MODE_HOOK)(unsigned int);
static unsigned int near pascal REASSOCIATE_OPERANDS(unsigned int,unsigned int,unsigned int);
static void near pascal FOLD_ADDRESS_OFFSET(unsigned int,unsigned int);
extern int far pascal LOG2_POWER_OF_TWO_BODY(unsigned long);
extern unsigned int far pascal NARROW_FAR_POINTER_BODY(unsigned int);
extern int far pascal IS_ADDRESSABLE_NODE(unsigned int);
extern unsigned int far pascal CONVERT_EXPRESSION_TYPE(unsigned int,unsigned int);
extern unsigned int far pascal NARROW_INTEGER_EXPR(unsigned int);
extern unsigned int far pascal INVERT_COMPARE_OP(unsigned int);
/* FOLD_EXPRESSION: simplifies the tree input (see the overview) and returns the new
   tree. Enum-typed nodes are first given their int or char type; casts (EOP_CAST) and
   leaves are returned unchanged; bitfield nodes only fold their object. */
unsigned int far pascal FOLD_EXPRESSION(unsigned int input)
{
#ifdef TC101
    int bit;
    unsigned int left,temp,type,newtype;
    register unsigned int node=input;
    register unsigned int right;
#else
    int bit;
    unsigned int right,temp,type,newtype;
    register unsigned int node=input;
    register unsigned int left;
#endif
    /* the recursion must leave some stack */
    if(_SP<STACK_FLOOR) REPORT_FATAL(MSG_OUT_MEMORY);
    if(node==0 || EXPR_W(node,EXPR_KIND)==TK_UNDEFINED || EXPR_W(node,EXPR_OP)==EOP_CAST) return node;
    if(EXPR_W(node,EXPR_KIND)==TK_ENUM) {
        type=EXPR_W(node,EXPR_TYPE);
        if(TYPE_W(type,TYPE_C_SIZE)==1) EXPR_W(node,EXPR_TYPE)=MODE_HOOK(TK_CHAR);
        else EXPR_W(node,EXPR_TYPE)=PLAIN_INT_TYPE;
        EXPR_W(node,EXPR_KIND)=TYPE_B(EXPR_W(node,EXPR_TYPE),TYPE_C_KIND);
    }
    if((int)EXPR_W(node,EXPR_OP)<=EOP_ELLIPSIS) return node;
    left=EXPR_W(node,EXPR_LEFT)=FOLD_EXPRESSION(EXPR_W(node,EXPR_LEFT));
    if(EXPR_W(node,EXPR_OP)==EOP_BITFIELD) return node;
    right=EXPR_W(node,EXPR_RIGHT)=FOLD_EXPRESSION(EXPR_W(node,EXPR_RIGHT));
    switch(EXPR_W(node,EXPR_OP)) {
    case EOP_MUL:
        if(EXPR_W(left,EXPR_OP)==EXPR_W(node,EXPR_OP)) node=REASSOCIATE_OPERANDS(node,left,right);
        else if(EXPR_W(right,EXPR_OP)==EXPR_W(node,EXPR_OP)) node=REASSOCIATE_OPERANDS(node,right,left);
        else if(EXPR_W(left,EXPR_OP)==EOP_CONST) {EXPR_W(node,EXPR_LEFT)=right;EXPR_W(node,EXPR_RIGHT)=left;}
        right=EXPR_W(node,EXPR_RIGHT);left=EXPR_W(node,EXPR_LEFT);
        /* x * 2^n becomes x << n; x * 1 becomes x; x * 0 becomes (x, 0) to keep x's side effects */
        if(EXPR_W(right,EXPR_OP)==EOP_CONST) {
        if(EXPR_L(right,EXPR_VALUE)>0L) {
            bit=LOG2_POWER_OF_TWO_BODY((unsigned long)EXPR_L(right,EXPR_VALUE));
            if(bit==0) return left;
            if(bit>0) {EXPR_L(right,EXPR_VALUE)=(long)bit;EXPR_W(right,EXPR_KIND)=TK_UCHAR;EXPR_W(node,EXPR_OP)=EOP_SHL;break;}
        } else {
            if(EXPR_L(right,EXPR_VALUE)==0L && EXPR_W(left,EXPR_OP)!=EOP_CONST) {
                EXPR_W(node,EXPR_OP)=EOP_COMMA;
                return node;
            }
        }
        }
        break;
    case EOP_DIV:
        if(EXPR_W(right,EXPR_OP)==EOP_CONST && EXPR_L(right,EXPR_VALUE)>0L) {
        bit=LOG2_POWER_OF_TWO_BODY((unsigned long)EXPR_L(right,EXPR_VALUE));
        if(bit==0) return left;
        if(bit>0 && (EXPR_FLAGS[EXPR_W(node,EXPR_KIND)]&UNSIGNED_KIND)) {
            EXPR_L(right,EXPR_VALUE)=(long)bit;EXPR_W(right,EXPR_KIND)=TK_UCHAR;EXPR_W(node,EXPR_OP)=EOP_SHR;
        }
        }
        break;
    case EOP_MOD:
        if(EXPR_W(right,EXPR_OP)==EOP_CONST && EXPR_L(right,EXPR_VALUE)>0L) {
        bit=LOG2_POWER_OF_TWO_BODY((unsigned long)EXPR_L(right,EXPR_VALUE));
        if(bit==0) {EXPR_L(right,EXPR_VALUE)=0L;return right;}
        if(bit>0 && (EXPR_FLAGS[EXPR_W(node,EXPR_KIND)]&UNSIGNED_KIND)) {
            --EXPR_L(right,EXPR_VALUE);EXPR_W(node,EXPR_OP)=EOP_AND;
        }
        }
        break;
    /* *&x is x; a far pointer that can be near is narrowed first */
    case EOP_DEREF:
        left=NARROW_FAR_POINTER_BODY(left);
        if(EXPR_W(left,EXPR_OP)==EOP_ADDR && IS_ADDRESSABLE_NODE(EXPR_W(left,EXPR_LEFT))) {
            left=EXPR_W(left,EXPR_LEFT);
            EXPR_W(left,EXPR_TYPE)=EXPR_W(node,EXPR_TYPE);EXPR_W(left,EXPR_KIND)=EXPR_W(node,EXPR_KIND);
            return left;
        }
        EXPR_W(node,EXPR_LEFT)=left;
        return node;
    case EOP_ADDR:
        if(EXPR_W(left,EXPR_OP)==EOP_DEREF) return CONVERT_EXPRESSION_TYPE(EXPR_W(left,EXPR_LEFT),EXPR_W(node,EXPR_TYPE));
        return node;
    /* address + constant: add the constant to the variable leaf's offset */
    case EOP_ADD:
        type=EXPR_W(node,EXPR_TYPE);
        if(EXPR_W(right,EXPR_OP)==EOP_CONST && EXPR_L(right,EXPR_VALUE)==0L) return CONVERT_EXPRESSION_TYPE(left,type);
        if(EXPR_W(left,EXPR_OP)==EOP_ADDR) {
            if(EXPR_W(right,EXPR_OP)==EOP_CONST) {
                if(EXPR_W(EXPR_W(left,EXPR_LEFT),EXPR_OP)==EOP_SYMBOL || EXPR_W(EXPR_W(left,EXPR_LEFT),EXPR_OP)==EOP_LOCAL) {
                    temp=EXPR_W(left,EXPR_LEFT);EXPR_W(temp,EXPR_RIGHT)+=EXPR_W(right,EXPR_LEFT);
                    return left;
                }
                break;
            }
            FOLD_ADDRESS_OFFSET(left,right);
        } else if(EXPR_W(right,EXPR_OP)==EOP_ADDR) FOLD_ADDRESS_OFFSET(right,left);
        if(EXPR_W(left,EXPR_OP)==EOP_CONST || EXPR_W(left,EXPR_OP)==EOP_ADDR) {temp=right;right=left;left=temp;}
        EXPR_W(node,EXPR_RIGHT)=right;EXPR_W(node,EXPR_LEFT)=left;
        if(EXPR_W(left,EXPR_OP)==EXPR_W(node,EXPR_OP))
            return REASSOCIATE_OPERANDS(node,left,right);
        else if(EXPR_W(right,EXPR_OP)==EXPR_W(node,EXPR_OP)) return REASSOCIATE_OPERANDS(node,right,left);
        if(EXPR_W(right,EXPR_OP)==EOP_CONST && EXPR_L(right,EXPR_VALUE)==0L) {
            if(EXPR_W(left,EXPR_KIND)!=EXPR_W(node,EXPR_KIND)) left=CONVERT_EXPRESSION_TYPE(left,EXPR_W(node,EXPR_TYPE));
            return left;
        }
        break;
    case EOP_AND:
        if(EXPR_W(left,EXPR_OP)==EXPR_W(node,EXPR_OP))
            return REASSOCIATE_OPERANDS(node,left,right);
        else if(EXPR_W(right,EXPR_OP)==EXPR_W(node,EXPR_OP)) return REASSOCIATE_OPERANDS(node,right,left);
        break;
    case EOP_OR:case EOP_XOR:
        if(EXPR_W(left,EXPR_OP)==EXPR_W(node,EXPR_OP))
            return REASSOCIATE_OPERANDS(node,left,right);
        else if(EXPR_W(right,EXPR_OP)==EXPR_W(node,EXPR_OP)) return REASSOCIATE_OPERANDS(node,right,left);
        if(EXPR_W(right,EXPR_OP)==EOP_CONST && EXPR_L(right,EXPR_VALUE)==0L)
            return left;
        break;
    case EOP_PTR_DIFF:
        if(EXPR_W(right,EXPR_OP)==EOP_CONST && EXPR_L(right,EXPR_VALUE)==0L) {
            EXPR_W(left,EXPR_KIND)=EXPR_W(node,EXPR_KIND);EXPR_W(left,EXPR_TYPE)=EXPR_W(node,EXPR_TYPE);
            return left;
        }
        break;
    case EOP_SUB:
        if(EXPR_W(right,EXPR_OP)!=EOP_CONST) break;
        if(EXPR_L(right,EXPR_VALUE)==0L) return left;
        if(EXPR_W(left,EXPR_OP)==EOP_ADDR && (EXPR_W(EXPR_W(left,EXPR_LEFT),EXPR_OP)==EOP_SYMBOL || EXPR_W(EXPR_W(left,EXPR_LEFT),EXPR_OP)==EOP_LOCAL)) {
            node=EXPR_W(left,EXPR_LEFT);EXPR_W(node,EXPR_RIGHT)-=EXPR_W(right,EXPR_LEFT);
            return left;
        }
        if(EXPR_FLAGS[EXPR_W(node,EXPR_KIND)]&UNSIGNED_KIND) break;
        EXPR_L(right,EXPR_VALUE)=-EXPR_L(right,EXPR_VALUE);EXPR_W(node,EXPR_OP)=EOP_ADD;
        if(EXPR_W(left,EXPR_OP)==EOP_ADD) return REASSOCIATE_OPERANDS(node,left,right);
        break;
    case EOP_QUESTION:
        if(EXPR_W(left,EXPR_OP)==EOP_CONST) {
            if(EXPR_L(left,EXPR_VALUE)!=0L) return EXPR_W(right,EXPR_LEFT);
            else return EXPR_W(right,EXPR_RIGHT);
        }
        return node;
    case EOP_NOT:
        switch(EXPR_W(EXPR_W(node,EXPR_LEFT),EXPR_OP)) {
        case EOP_EQ:case EOP_NE:case EOP_GT:case EOP_LT:case EOP_GE:case EOP_LE:
            node=EXPR_W(node,EXPR_LEFT);EXPR_W(node,EXPR_OP)=INVERT_COMPARE_OP(EXPR_W(node,EXPR_OP));
            return node;
        }
        break;
    /* far pointers: < > <= >= compare the offsets only, as unsigned int */
    case EOP_GT:case EOP_LT:case EOP_GE:case EOP_LE:
        if(EXPR_W(left,EXPR_KIND)==TK_FAR_PTR) {
            newtype=MODE_HOOK(TK_UINT);
            EXPR_W(node,EXPR_LEFT)=CONVERT_EXPRESSION_TYPE(left,newtype);
            EXPR_W(node,EXPR_RIGHT)=CONVERT_EXPRESSION_TYPE(right,newtype);
            EXPR_W(node,EXPR_TYPE)=newtype;EXPR_W(node,EXPR_KIND)=TK_UINT;
        }
        break;
    /* x == 0 / x != 0 can be tested in the narrowest kind x fits in */
    case EOP_EQ:case EOP_NE:
        if(EXPR_W(right,EXPR_OP)==EOP_CONST && EXPR_L(right,EXPR_VALUE)==0L) {
            EXPR_W(node,EXPR_LEFT)=(left=NARROW_INTEGER_EXPR(left));EXPR_W(right,EXPR_KIND)=EXPR_W(left,EXPR_KIND);
        } else if(EXPR_W(left,EXPR_OP)==EOP_CONST && EXPR_L(left,EXPR_VALUE)==0L) {
            EXPR_W(node,EXPR_RIGHT)=right=NARROW_INTEGER_EXPR(right);EXPR_W(left,EXPR_KIND)=EXPR_W(right,EXPR_KIND);
        }
        break;
    }
    return FOLD_CONSTANT_NODE(node);
}


/* FOLD_CONSTANT_NODE: folds a unary or binary operator whose operands are constants;
   returns the left operand turned into the result, or node unchanged when an operand is
   no
   constant or the operator cannot be folded. Floating operands (EOP_REAL_CONST) go
   through 10-byte temporaries and the run-time routines; integer operands are folded as
   longs.

   Overflow of a signed + - or * is seen in the processor's overflow flag, _FLAGS &
   0x800, which must be read straight after the operation.
   For * the unsigned flag is checked first: unsigned operands use a plain
   multiply, signed ones the helper LMUL_WITH_OVERFLOW, which sets OF on
   (approximately detected) overflow.  After a signed overflow the folded value becomes 1.

   Integer results are written back into the left node, which is returned;
   float compares return a new node from NEW_CONST_NODE_HOOK instead. */
extern unsigned int (far pascal *NEW_CONST_NODE_HOOK)(unsigned int,long);
extern long (far pascal *TOKEN_CONVERT)(long,int);
extern int far pascal RTL_LDOUBLE_COMPARE(void far *,void far *);
extern void far pascal RTL_LDOUBLE_ADD(void far *,void far *);
extern void far pascal RTL_LDOUBLE_SUB(void far *,void far *);
extern void far pascal RTL_LDOUBLE_MUL(void far *,void far *);
extern void far pascal RTL_LDOUBLE_DIV(void far *,void far *);
extern long far pascal LMUL_WITH_OVERFLOW(long,long);
static void near pascal REPORT_CONSTANT_TOO_LARGE(void);

#ifdef TC101
#define REGISTER_101 register           /* a variable that only 1.01 keeps in a register */
#else
#define REGISTER_101
#endif
unsigned int far pascal FOLD_CONSTANT_NODE(REGISTER_20 unsigned int node)
{
    unsigned int right;
    long left_value;
    int relation;
    long right_value;
    REGISTER_101 unsigned int left;

    left=EXPR_W(node,EXPR_LEFT);
    right=EXPR_W(node,EXPR_RIGHT);
    if(EXPR_W(left,EXPR_OP)==EOP_REAL_CONST && (right==0 || EXPR_W(right,EXPR_OP)==EOP_REAL_CONST)) {
        unsigned int left_real[5];
        unsigned int right_real[5];

        RTL_MEMMOVE(left_real,MK_FP(EXPR_POOL_SEG,left+EXPR_LEFT),10);
        if(right) RTL_MEMMOVE(right_real,MK_FP(EXPR_POOL_SEG,right+EXPR_LEFT),10);
        switch((int)EXPR_W(node,EXPR_OP)) {
        case EOP_EQ: case EOP_NE: case EOP_GT: case EOP_LT: case EOP_GE: case EOP_LE:
            relation=RTL_LDOUBLE_COMPARE(left_real,right_real);
            switch(EXPR_W(node,EXPR_OP)) { case EOP_EQ: relation=relation==0; break; case EOP_NE: relation=relation!=0; break; case EOP_GT: relation=relation>0; break; case EOP_LT: relation=relation<0; break; case EOP_GE: relation=relation>=0; break; case EOP_LE: relation=relation<=0; break; }
            left=NEW_CONST_NODE_HOOK(MODE_HOOK(TK_INT),(long)relation);
            return left;
        case EOP_ADD:
            RTL_LDOUBLE_ADD(left_real,right_real);
            break;
        case EOP_SUB:
            RTL_LDOUBLE_SUB(left_real,right_real);
            break;
        case EOP_MUL:
            RTL_LDOUBLE_MUL(left_real,right_real);
            break;
        case EOP_DIV:
            RTL_LDOUBLE_DIV(left_real,right_real);
            break;
        case EOP_NEG:
#ifdef TC101
            left_real[4]=left_real[4]^0x8000;
#else
            left_real[4]^=0x8000;
#endif
            break;
        default:
            return node;
        }
        RTL_MEMMOVE(MK_FP(EXPR_POOL_SEG,left+EXPR_LEFT),left_real,10);
        return left;
    }
    if(EXPR_W(left,EXPR_OP)!=EOP_CONST || right && EXPR_W(right,EXPR_OP)!=EOP_CONST) return node;
    left_value=EXPR_L(left,EXPR_VALUE);
    if(right) right_value=EXPR_L(right,EXPR_VALUE);
    switch(EXPR_W(node,EXPR_OP)) {
    case EOP_ADD:
        left_value+=right_value;
        if(_FLAGS&0x800) {
            if(!(EXPR_FLAGS[EXPR_W(node,EXPR_KIND)]&UNSIGNED_KIND)) {
                REPORT_CONSTANT_TOO_LARGE();
                left_value=1;
            }
        }
        break;
    case EOP_FAR_ADDR:    /* combine left_real segment and an offset into one 32-bit value */
        if(EXPR_W(left,EXPR_KIND)==TK_SEG_PTR) left_value=((long)(unsigned int)left_value<<16)+right_value;
        else left_value=((long)(unsigned int)right_value<<16)+left_value;
        break;
    case EOP_SUB:
        left_value-=right_value;
        if(_FLAGS&0x800) {
            if(!(EXPR_FLAGS[EXPR_W(node,EXPR_KIND)]&UNSIGNED_KIND)) {
                REPORT_CONSTANT_TOO_LARGE();
                left_value=1;
            }
        }
        break;
    case EOP_MUL:
        if(!(EXPR_FLAGS[EXPR_W(node,EXPR_KIND)]&UNSIGNED_KIND)) {
            left_value=LMUL_WITH_OVERFLOW(left_value,right_value);
            if(_FLAGS&0x800) {
                REPORT_CONSTANT_TOO_LARGE();
                left_value=1;
            }
        } else left_value*=right_value;
        break;
    case EOP_DIV:
        if(right_value==0) REPORT_WARNING(MSG_DIVISION_ZERO_381);
        else if(EXPR_FLAGS[EXPR_W(node,EXPR_KIND)]&UNSIGNED_KIND) left_value=(unsigned long)left_value/right_value;
        else left_value/=right_value;
        break;
    case EOP_MOD:
        if(right_value==0) REPORT_WARNING(MSG_DIVISION_ZERO_381);
        else if(EXPR_FLAGS[EXPR_W(node,EXPR_KIND)]&UNSIGNED_KIND) left_value=(unsigned long)left_value%right_value;
        else left_value%=right_value;
        break;
    case EOP_SHL:
        left_value<<=right_value;
        break;
    case EOP_SHR:
        if(EXPR_FLAGS[EXPR_W(node,EXPR_KIND)]&UNSIGNED_KIND) left_value=(unsigned long)left_value>>right_value;
        else left_value>>=right_value;
        break;
    case EOP_AND:
        left_value&=right_value;
        break;
    case EOP_OR:
        left_value|=right_value;
        break;
    case EOP_XOR:
        left_value^=right_value;
        break;
    case EOP_NOT:
        left_value=!(int)left_value;
        break;
    case EOP_NEG:
        left_value=-left_value;
        break;
    case EOP_COMPL:
        left_value=~left_value;
        break;
    case EOP_EQ:
        left_value=left_value==right_value;
        break;
    case EOP_NE:
        left_value=left_value!=right_value;
        break;
    case EOP_LT:
        if(EXPR_FLAGS[EXPR_W(left,EXPR_KIND)]&UNSIGNED_KIND) left_value=(unsigned long)left_value<right_value;
        else left_value=left_value<right_value;
        break;
    case EOP_GT:
        if(EXPR_FLAGS[EXPR_W(left,EXPR_KIND)]&UNSIGNED_KIND) left_value=(unsigned long)left_value>right_value;
        else left_value=left_value>right_value;
        break;
    case EOP_LE:
        if(EXPR_FLAGS[EXPR_W(left,EXPR_KIND)]&UNSIGNED_KIND) left_value=(unsigned long)left_value<=right_value;
        else left_value=left_value<=right_value;
        break;
    case EOP_GE:
        if(EXPR_FLAGS[EXPR_W(left,EXPR_KIND)]&UNSIGNED_KIND) left_value=(unsigned long)left_value>=right_value;
        else left_value=left_value>=right_value;
        break;
    case EOP_ANDAND:
        left_value=(int)left_value && (int)right_value;
        break;
    case EOP_OROR:
        left_value=(int)left_value || (int)right_value;
        break;
    case EOP_PTR_DIFF:    /* pointer difference: near = int difference, huge below,
                     otherwise far = offset-only difference */
        if(EXPR_W(node,EXPR_KIND)==TK_NEAR_PTR) left_value=(int)left_value-(int)right_value;
        else if(EXPR_W(node,EXPR_KIND)==TK_HUGE_PTR) {
            /* huge pointers: (seg<<12)+off, cut to 16 bits, then subtracted */
            left_value=(FP_SEG((void far *)left_value)<<12)+FP_OFF((void far *)left_value);
            right_value=(FP_SEG((void far *)right_value)<<12)+FP_OFF((void far *)right_value);
            left_value-=right_value;
        } else left_value=(left_value&0xFFFF)-(right_value&0xFFFF);
        break;
    default:
        return node;
    }
    EXPR_W(left,EXPR_KIND)=EXPR_W(node,EXPR_KIND);
    EXPR_W(left,EXPR_TYPE)=EXPR_W(node,EXPR_TYPE);
    EXPR_L(left,EXPR_VALUE)=TOKEN_CONVERT(left_value,EXPR_W(left,EXPR_KIND));
    return left;
}


/* REPORT_CONSTANT_TOO_LARGE: reports MSG_NUMERIC_CONSTANT_TOO (overflow while folding). */
static void near pascal REPORT_CONSTANT_TOO_LARGE(void)
{
    REPORT_ERROR(MSG_NUMERIC_CONSTANT_TOO);
}


#define FLAGS8(n) EXPR_FLAGS[EXPR_W(n,EXPR_KIND)]
/* REASSOCIATE_OPERANDS: node and its operand left (passed as left) have the same
   associative operator; regroups (a op b) op c so that constants (and addresses, whose
   constant offsets fold into the leaf) end up together and fold, e.g. (x + 1) + 2 into
   x + 3 or (&v + i) + 4 into &v' + i with the offset moved into v. The result type is
   carried along so pointer arithmetic keeps its pointer type. Returns the new top. */
static unsigned int near pascal REASSOCIATE_OPERANDS(register unsigned int node,register unsigned int left,unsigned int right)
{
    unsigned int a,b,c,kind;
    kind=EXPR_W(node,EXPR_OP);
    EXPR_W(node,EXPR_LEFT)=left;EXPR_W(node,EXPR_RIGHT)=right;
    a=EXPR_W(left,EXPR_RIGHT);
    if(EXPR_W(a,EXPR_OP)!=EOP_CONST && EXPR_W(a,EXPR_OP)!=EOP_ADDR) {
        if(EXPR_W(right,EXPR_OP)!=kind) ;
        else if(FLAGS8(node)&(INTEGER_KIND|POINTER_KIND)) {
            b=EXPR_W(right,EXPR_LEFT);c=EXPR_W(right,EXPR_RIGHT);
            if((FLAGS8(left)&POINTER_KIND) || (FLAGS8(c)&POINTER_KIND)) {
                EXPR_W(right,EXPR_KIND)=EXPR_W(left,EXPR_KIND);EXPR_W(right,EXPR_TYPE)=EXPR_W(left,EXPR_TYPE);
            }
            EXPR_W(node,EXPR_RIGHT)=c;EXPR_W(node,EXPR_LEFT)=right;
            EXPR_W(right,EXPR_RIGHT)=b;EXPR_W(right,EXPR_LEFT)=left;
        }
        return node;
    }
    if(EXPR_W(right,EXPR_OP)==EOP_CONST) {
        EXPR_W(left,EXPR_KIND)=EXPR_W(node,EXPR_KIND);EXPR_W(left,EXPR_TYPE)=EXPR_W(node,EXPR_TYPE);
        if(!(FLAGS8(right)&POINTER_KIND)) {
            EXPR_W(node,EXPR_KIND)=EXPR_W(a,EXPR_KIND);EXPR_W(node,EXPR_TYPE)=EXPR_W(a,EXPR_TYPE);
        }
        EXPR_W(node,EXPR_LEFT)=a;
        node=FOLD_EXPRESSION(node);
        EXPR_W(left,EXPR_RIGHT)=node;
        FOLD_ADDRESS_OFFSET(EXPR_W(left,EXPR_RIGHT),EXPR_W(left,EXPR_LEFT));
        return left;
    }
    if(EXPR_W(right,EXPR_OP)==EOP_ADDR) {
        if(EXPR_W(a,EXPR_OP)==EOP_CONST) {
            EXPR_W(node,EXPR_RIGHT)=a;EXPR_W(node,EXPR_LEFT)=right;
            EXPR_W(left,EXPR_RIGHT)=FOLD_EXPRESSION(node);
            EXPR_W(left,EXPR_KIND)=EXPR_W(node,EXPR_KIND);EXPR_W(left,EXPR_TYPE)=EXPR_W(node,EXPR_TYPE);
            FOLD_ADDRESS_OFFSET(EXPR_W(left,EXPR_RIGHT),EXPR_W(left,EXPR_LEFT));
            return left;
        }
        FOLD_ADDRESS_OFFSET(EXPR_W(node,EXPR_RIGHT),EXPR_W(node,EXPR_LEFT));
        return node;
    }
    if(EXPR_W(right,EXPR_OP)!=kind) {
        if((FLAGS8(a)&POINTER_KIND) || (FLAGS8(right)&POINTER_KIND)) {
            EXPR_W(left,EXPR_KIND)=EXPR_W(right,EXPR_KIND);EXPR_W(left,EXPR_TYPE)=EXPR_W(right,EXPR_TYPE);
        }
        EXPR_W(left,EXPR_RIGHT)=right;EXPR_W(node,EXPR_RIGHT)=a;
        FOLD_ADDRESS_OFFSET(EXPR_W(node,EXPR_RIGHT),EXPR_W(node,EXPR_LEFT));
        return node;
    }
    b=EXPR_W(right,EXPR_LEFT);c=EXPR_W(right,EXPR_RIGHT);
    if(EXPR_W(c,EXPR_OP)!=EOP_CONST && EXPR_W(c,EXPR_OP)!=EOP_ADDR) {
        if(FLAGS8(a)&POINTER_KIND) {
            EXPR_W(left,EXPR_KIND)=EXPR_W(b,EXPR_KIND);EXPR_W(left,EXPR_TYPE)=EXPR_W(b,EXPR_TYPE);
        } else if(FLAGS8(left)&POINTER_KIND) {
            EXPR_W(right,EXPR_KIND)=EXPR_W(left,EXPR_KIND);EXPR_W(right,EXPR_TYPE)=EXPR_W(left,EXPR_TYPE);
        }
        EXPR_W(right,EXPR_LEFT)=left;EXPR_W(left,EXPR_RIGHT)=b;EXPR_W(right,EXPR_RIGHT)=c;
        EXPR_W(node,EXPR_LEFT)=right;EXPR_W(node,EXPR_RIGHT)=a;
        FOLD_ADDRESS_OFFSET(EXPR_W(node,EXPR_RIGHT),EXPR_W(node,EXPR_LEFT));
        return node;
    }
    if(EXPR_W(c,EXPR_OP)==EOP_CONST) {
        if(!(FLAGS8(left)&POINTER_KIND) || (FLAGS8(a)&POINTER_KIND)) {
            EXPR_W(left,EXPR_KIND)=EXPR_W(b,EXPR_KIND);EXPR_W(left,EXPR_TYPE)=EXPR_W(b,EXPR_TYPE);
        }
        EXPR_W(right,EXPR_LEFT)=a;
        EXPR_W(node,EXPR_RIGHT)=FOLD_EXPRESSION(right);
        EXPR_W(left,EXPR_RIGHT)=b;
        FOLD_ADDRESS_OFFSET(EXPR_W(node,EXPR_RIGHT),EXPR_W(node,EXPR_LEFT));
        return node;
    }
    if(EXPR_W(a,EXPR_OP)==EOP_CONST) {
        EXPR_W(right,EXPR_LEFT)=c;EXPR_W(right,EXPR_RIGHT)=a;
        EXPR_W(node,EXPR_RIGHT)=FOLD_EXPRESSION(right);
        EXPR_W(left,EXPR_RIGHT)=b;
        FOLD_ADDRESS_OFFSET(EXPR_W(node,EXPR_RIGHT),EXPR_W(node,EXPR_LEFT));
        return node;
    }
    return node;
}
#undef FLAGS8


/* FOLD_ADDRESS_OFFSET: target is &variable (leaf EOP_SYMBOL or 5) and expr an index
   expression added to it. Constant parts of expr of the form (i + c) * k or (i + c) <<
   n are moved into the variable's offset (c * k), leaving i * k. Recurses through +. */
static void near pascal FOLD_ADDRESS_OFFSET(register unsigned int target,register unsigned int expr)
{
    long multiplier;
    unsigned int product;
    if(EXPR_W(target,EXPR_OP)!=EOP_ADDR) return;
    if(EXPR_W(EXPR_W(target,EXPR_LEFT),EXPR_OP)!=EOP_SYMBOL && EXPR_W(EXPR_W(target,EXPR_LEFT),EXPR_OP)!=EOP_LOCAL) return;
    switch(EXPR_W(expr,EXPR_OP)) {
    case EOP_ADD:
        FOLD_ADDRESS_OFFSET(target,EXPR_W(expr,EXPR_LEFT));
        FOLD_ADDRESS_OFFSET(target,EXPR_W(expr,EXPR_RIGHT));
        break;
    case EOP_MUL:
        if(EXPR_W(EXPR_W(expr,EXPR_RIGHT),EXPR_OP)!=EOP_CONST) break;
        multiplier=EXPR_L(EXPR_W(expr,EXPR_RIGHT),EXPR_VALUE);
        product=EXPR_W(expr,EXPR_LEFT);
        if(EXPR_W(product,EXPR_OP)!=EOP_ADD) break;
        if(EXPR_W(EXPR_W(product,EXPR_RIGHT),EXPR_OP)!=EOP_CONST) break;
        EXPR_W(EXPR_W(target,EXPR_LEFT),EXPR_RIGHT)=EXPR_W(EXPR_W(target,EXPR_LEFT),EXPR_RIGHT)+(unsigned int)(multiplier*EXPR_L(EXPR_W(product,EXPR_RIGHT),EXPR_VALUE));
        EXPR_W(expr,EXPR_LEFT)=EXPR_W(product,EXPR_LEFT);
        break;
    case EOP_SHL:
        if(EXPR_W(EXPR_W(expr,EXPR_RIGHT),EXPR_OP)!=EOP_CONST) break;
        multiplier=(long)(1<<EXPR_B(EXPR_W(expr,EXPR_RIGHT),EXPR_VALUE));
        product=EXPR_W(expr,EXPR_LEFT);
        if(EXPR_W(product,EXPR_OP)!=EOP_ADD) break;
        if(EXPR_W(EXPR_W(product,EXPR_RIGHT),EXPR_OP)!=EOP_CONST) break;
        EXPR_W(EXPR_W(target,EXPR_LEFT),EXPR_RIGHT)=EXPR_W(EXPR_W(target,EXPR_LEFT),EXPR_RIGHT)+(unsigned int)(multiplier*EXPR_L(EXPR_W(product,EXPR_RIGHT),EXPR_VALUE));
        EXPR_W(expr,EXPR_LEFT)=EXPR_W(product,EXPR_LEFT);
        break;
    }
}


/* LOG2_POWER_OF_TWO: n when value is 2 to the n, else -1 (also for 0). */
int far pascal LOG2_POWER_OF_TWO(unsigned long value)
{
    register int bit;
    if(value==0L) return -1;
    bit=0;
    while((value&1UL)==0L) {
        value>>=1;
        ++bit;
    }
    value>>=1;
    if(value!=0L) return -1;
    return bit;
}


static int near pascal FAR_POINTER_NARROW_MASK(unsigned int);
static void near pascal RETYPE_POINTER_TREE(unsigned int,unsigned int);
extern unsigned int far pascal NEW_POINTER_TYPE(unsigned int,unsigned char,int,unsigned int,int);
/* NARROW_FAR_POINTER: if all values the far pointer expression node can have lie in one
   known segment (FAR_POINTER_NARROW_MASK gives its near-pointer mode), retypes the tree
   to a near pointer of that mode and folds it again. Not done when DATA and BSS are in
   different groups (DATA_BSS_GROUPS_DIFFER). */
unsigned int far pascal NARROW_FAR_POINTER(register unsigned int node)
{
    int mask;
    if(!COMPILING) return node;
    if(DATA_BSS_GROUPS_DIFFER) return node;
    if((mask=FAR_POINTER_NARROW_MASK(node))!=0) {
        RETYPE_POINTER_TREE(node,NEW_POINTER_TYPE(TYPE_W(EXPR_W(node,EXPR_TYPE),TYPE_C_TARGET),TK_NEAR_PTR,0,0,mask));
        node=FOLD_EXPRESSION(node);
    }
    return node;
}


/* RETYPE_POINTER_TREE: gives every far-pointer node of the tree the near pointer type
   "type"; a cast from a near pointer is removed by copying its operand over it. */
static void near pascal RETYPE_POINTER_TREE(register unsigned int node,register unsigned int type)
{
    if(node==0 || EXPR_I(node,EXPR_KIND)!=TK_FAR_PTR)
        return;
    EXPR_I(node,EXPR_TYPE)=type;
    EXPR_I(node,EXPR_KIND)=*(unsigned char far *)MK_FP(TYPE_POOL,type);
    switch(EXPR_I(node,EXPR_OP)) {
    case EOP_SYMBOL:case EOP_CONST:case EOP_REAL_CONST:case EOP_REGISTER:case EOP_LOCAL:case 6:case EOP_ELLIPSIS:
    case EOP_DEREF:case EOP_ADDR:case EOP_BITFIELD:
        break;
    case EOP_CAST:
        if(EXPR_I(EXPR_I(node,EXPR_LEFT),EXPR_KIND)==TK_NEAR_PTR) {
            *(struct Node20 far *)MK_FP(EXPR_POOL_SEG,node)=
                *(struct Node20 far *)MK_FP(EXPR_POOL_SEG,EXPR_I(node,EXPR_LEFT));
            EXPR_I(node,EXPR_TYPE)=type;
        }
        break;
    default:
        RETYPE_POINTER_TREE(EXPR_I(node,EXPR_LEFT),type);
        RETYPE_POINTER_TREE(EXPR_I(node,EXPR_RIGHT),type);
        break;
    case EOP_COMMA:
        RETYPE_POINTER_TREE(EXPR_I(node,EXPR_RIGHT),type);
    }
}


extern int far pascal STBIN9(unsigned int);
/* FAR_POINTER_NARROW_MASK: the near-pointer mode (TYPE_C_FUNC_FLAGS byte, e.g. 2 code,
   3 stack, 4 data) that every value of the far pointer expression node shares, or 0
   when unknown: the address of a variable whose leaf has bit 4 of EXPR_QUAL_FLAGS
   (STBIN9 then gives 0; probably a variable in the default data group) is 2 for a
   function and 4 otherwise; the address of a local is 4 when SS equals DS, else 3; a
   cast from a near pointer has that pointer's mode; arithmetic takes the mode of its
   pointer operand; both arms of ?: must agree. */
static int near pascal FAR_POINTER_NARROW_MASK(register unsigned int node)
{
    register int left;
    if(node==0 || EXPR_I(node,EXPR_KIND)!=TK_FAR_PTR) return 0;
    switch(EXPR_I(node,EXPR_OP)) {
    case EOP_SYMBOL:
    case EOP_CONST:
    case EOP_REAL_CONST:
    case EOP_REGISTER:
    case EOP_LOCAL:
    case 6:
    case EOP_ELLIPSIS:
    case EOP_ASSIGN:
    case EOP_ADD_ASSIGN:
    case EOP_SUB_ASSIGN:
    case EOP_POST_UPDATE:
    case EOP_DEREF:
    case EOP_BITFIELD:
    case EOP_CALL:
        return 0;
    case EOP_CAST:
        if(EXPR_I(EXPR_I(node,EXPR_LEFT),EXPR_KIND)==TK_NEAR_PTR)
            return *(signed char far *)MK_FP(TYPE_POOL,EXPR_I(EXPR_I(node,EXPR_LEFT),EXPR_TYPE)+TYPE_C_FUNC_FLAGS);
        return 0;
    case EOP_ADDR:
        if(EXPR_I(EXPR_I(node,EXPR_LEFT),EXPR_OP)==EOP_SYMBOL) {
            if(!STBIN9(EXPR_I(node,EXPR_LEFT))) {
                if(EXPR_I(EXPR_I(node,EXPR_LEFT),EXPR_KIND)==TK_FUNCTION)
                    return 2;
                else
                    return 4;
            } else
                return 0;
        } else {
            if(EXPR_I(EXPR_I(node,EXPR_LEFT),EXPR_OP)==EOP_CALL || EXPR_I(EXPR_I(node,EXPR_LEFT),EXPR_OP)==EOP_DEREF)
                return 0;
#ifndef TC101
            else if(OPTION_SS_EQUALS_DS) return 4;
#endif
            else return 3;
        }
    case EOP_COMMA:return FAR_POINTER_NARROW_MASK(EXPR_I(node,EXPR_RIGHT));
    case EOP_COLON:
        left=FAR_POINTER_NARROW_MASK(EXPR_I(node,EXPR_LEFT));
        if(left==0) return 0;
        if(FAR_POINTER_NARROW_MASK(EXPR_I(node,EXPR_RIGHT))!=left) return 0;
        return left;
    case EOP_ADD:
    case EOP_SUB:
    case EOP_MUL:
    case EOP_DIV:
    case EOP_MOD:
    case EOP_SHL:
    case EOP_SHR:
    case EOP_AND:
    case EOP_OR:
    case EOP_XOR:
    case EOP_MUL_ASSIGN:
    case EOP_DIV_ASSIGN:
    case EOP_MOD_ASSIGN:
    case EOP_SHL_ASSIGN:
    case EOP_SHR_ASSIGN:
    case EOP_AND_ASSIGN:
    case EOP_OR_ASSIGN:
    case EOP_XOR_ASSIGN:
    case EOP_EQ:
    case EOP_NE:
    case EOP_GT:
    case EOP_LT:
    case EOP_GE:
    case EOP_LE:
    case EOP_POSTINC:
    case EOP_POSTDEC:
    case EOP_QUESTION:
    case EOP_ANDAND:
    case EOP_OROR:
    case EOP_LIST:
    case EOP_PTR_DIFF:
    case EOP_FAR_ADDR:
    case EOP_NEG:
    case EOP_COMPL:
    case EOP_NOT:
    case EOP_C_INIT:
    default:
        left=FAR_POINTER_NARROW_MASK(EXPR_I(node,EXPR_LEFT));
        if(left) return left;
    }
    return FAR_POINTER_NARROW_MASK(EXPR_I(node,EXPR_RIGHT));
}
