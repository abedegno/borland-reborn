/* target: ovr181_C214UNIT */
/* Role: intrinsic calls, __emit__. Entry points: CHECK_EMIT_ARGUMENTS. Map of all sources:
   docs/SOURCE-MAP.md. */
/* opts: -mm -y -G -O -Z -p -Y */
/* Overview: inline code for calls of intrinsic functions (symbols of class SC_INTRINSIC,
   numbered by SYMBOL_INDEX_HOOK). GENERATE_INTRINSIC_CALL checks the call against the
   intrinsic's INTRINSIC_TABLE entry (result kind, argument count and argument kinds;
   arguments arrive as a left-leaning chain of EOP_LIST nodes), generates the arguments in
   register-need order and builds the code ops for the intrinsic. The intrinsics, by what
   is generated for each number (the names are those that DOS.H and STDLIB.H declare):
   __int__ (INT n for a constant n, which must be below 256; for other expressions PUSHF,
   CLI and a far call through the vector at 0:n*4), __abs__ (the sign word by CWD, XOR, SUB), __outportb__,
   __inportb__, __outportw__ and __inportw__ (one OUT or IN each, the value read in AX),
   and __emit__, whose arguments become raw bytes in the code (OP_DB a byte, OP_DW a
   word). CHECK_EMIT_ARGUMENTS is the front end's check of __emit__ arguments, called
   before any code is made. Any mismatch is MSG_BAD_CALL_INTRINSIC, a fatal error. */
#include <dos.h>
#include <stdlib.h>
#include "RTL.H"
#include "DATA.H"
#include "OPCODE.H"
#include "SYMCLASS.H"
#include "EXPROP.H"
#include "MSG.H"
#include "POOL.H"

/* the numbers of the intrinsic functions (SYMBOL_INDEX_HOOK of the symbol) */
#define INTRINSIC_INT       0
#define INTRINSIC_ABS       1
#define INTRINSIC_OUTPORTB  2
#define INTRINSIC_INPORTB   3
#define INTRINSIC_OUTPORTW  4
#define INTRINSIC_INPORTW   5
#define INTRINSIC_EMIT      6


extern unsigned int EXPR_POOL_SEG;
extern unsigned long far pascal GENERATE_EXPRESSION(unsigned int,unsigned int);
#define SCORE(n) (*((signed char far *)MK_FP(EXPR_POOL_SEG,(n)+6)))
#define LOW(v) (((volatile unsigned int far *)&(v))[0])
#define HIGH(v) (((volatile unsigned int far *)&(v))[1])
/* GENERATE_ARGUMENTS_BY_WEIGHT: generates the 'count' argument expressions in 'nodes',
   the one with the largest register need first (SCORE is the EXPR_NODE_FLAGS byte that
   LABEL_REGISTER_NEED filled; its sign is dropped here), storing each result op pair in
   'results' at the argument's own index. */
static void near pascal GENERATE_ARGUMENTS_BY_WEIGHT(int count,unsigned int far *nodes,unsigned long far *results)
{
    unsigned int best;
    register int i,score;
    for(i=0;(int)i<count;++i) {
        LOW(results[i])=HIGH(results[i])=0;
        SCORE(nodes[i])=abs((int)SCORE(nodes[i]));
    }
    for(;;) {
        score=-1;
        for(i=0;(int)i<count;++i) {
            if(LOW(results[i])==0 && (int)SCORE(nodes[i])>(int)score) {
                score=(int)SCORE(nodes[i]);
                best=i;
            }
        }
        if((int)score<0) break;
        results[best]=GENERATE_EXPRESSION(nodes[best],1);
    }
}
#undef SCORE
#undef LOW
#undef HIGH


static void near pascal EMIT_INLINE_ARGUMENTS(unsigned int value);
struct Node {unsigned int op,kind,padding[3],left,right;};
struct Builtin {unsigned char prefix[2];signed char result;unsigned char byte3;signed char count; signed char types[5];};
extern unsigned char KIND_INFO_TABLE[];
extern struct Builtin INTRINSIC_TABLE[];
extern int (far pascal *GET_SYMBOL_KIND_HOOK)(unsigned int);
extern int (far pascal *SYMBOL_INDEX_HOOK)(unsigned int);
extern unsigned int far pascal NEW_CODE_NODE(unsigned int,unsigned char,unsigned int,unsigned int);
extern unsigned int far pascal NEW_CONSTANT_NODE(unsigned int,long);
#define NODE(r) ((struct Node far *)MK_FP(EXPR_POOL_SEG,(r)))
#define LOW(v) (*((unsigned int near *)&(v)))
#define HIGH(v) (*(((unsigned int near *)&(v))+1))
/* GENERATE_INTRINSIC_CALL: generates call node 'input' when it calls an intrinsic; returns
   the result op pair (0 when the callee is not an intrinsic, so the caller makes a normal
   call; low word 1 for __emit__, which has no value). The kind of the result and the
   number and kinds of the arguments must be those of the table (types[1] is the kind of
   the first argument); the argument nodes are collected into args[] from the last to the
   first. With a count below 0 in the table, which __emit__ must have, the arguments are
   neither checked nor generated here. */
static long far pascal GENERATE_INTRINSIC_CALL(unsigned int input,unsigned int unused)
{
    unsigned int head,args[4];
    int count,index,flag;
    unsigned int symbol;
    struct Builtin far *description;
    long result,temp;
    unsigned int offset,vector_segment,zero;
    unsigned long values[4];
    unsigned int cursor;
    LOW(result)=HIGH(result)=0;
    if(EXPR_W(EXPR_W(input,EXPR_LEFT),EXPR_OP)!=EOP_SYMBOL) return result;
    head=EXPR_W(input,EXPR_LEFT);
    symbol=EXPR_W(head,EXPR_LEFT);
    if(GET_SYMBOL_KIND_HOOK(symbol)!=SC_INTRINSIC) return result;
    description=&INTRINSIC_TABLE[SYMBOL_INDEX_HOOK(symbol)];
    cursor=EXPR_W(input,EXPR_RIGHT);
    count=description->count;
    if(KIND_INFO_TABLE[EXPR_W(input,EXPR_KIND)*4]!=KIND_INFO_TABLE[description->result*4]) {
        REPORT_FATAL(MSG_BAD_CALL_INTRINSIC);
        return result;
    }
    if(cursor!=0 && count>=0) {
        index=count;
        while(NODE(cursor)->op==EOP_LIST) {
            if(index<=0 || NODE(NODE(cursor)->right)->kind!=description->types[index]) {
                REPORT_FATAL(MSG_BAD_CALL_INTRINSIC);
                return result;
            }
            ((unsigned int _ss *)args)[index-1]=NODE(cursor)->right;
            index--;
            cursor=NODE(cursor)->left;
        }
        if(index!=1 || NODE(cursor)->kind!=description->types[1]) {
            REPORT_FATAL(MSG_BAD_CALL_INTRINSIC);
            return result;
        }
        args[0]=cursor;
    } else if(count>0) {
        REPORT_FATAL(MSG_BAD_CALL_INTRINSIC);
        return result;
    }
    flag=0;
    GENERATE_ARGUMENTS_BY_WEIGHT(count,args,values);
    switch(SYMBOL_INDEX_HOOK(symbol)) {
    case INTRINSIC_ABS:
        temp=values[0];
        LOW(temp)=NEW_CODE_NODE(OP_CWD,0,LOW(temp),0);
        HIGH(temp)=NEW_CODE_NODE(OP_REG_W,0,REG_DX,0);
        LOW(temp)=NEW_CODE_NODE(OP_XOR_W,0,LOW(temp),HIGH(temp));
        LOW(result)=NEW_CODE_NODE(OP_SUB_W,0,LOW(temp),HIGH(temp));
        break;
    case INTRINSIC_OUTPORTB:
        LOW(result)=NEW_CODE_NODE(OP_OUT_B,0,LOW(values[0]),LOW(values[1]));
        break;
    case INTRINSIC_INPORTB:
        NEW_CODE_NODE(OP_IN_B,0,NEW_CODE_NODE(OP_REG_W,0,REG_AX,0),LOW(values[0]));
        LOW(result)=NEW_CONSTANT_NODE(OP_FROM_AX,0L);
        break;
    case INTRINSIC_OUTPORTW:
        LOW(result)=NEW_CODE_NODE(OP_OUT_W,0,LOW(values[0]),LOW(values[1]));
        break;
    case INTRINSIC_INPORTW:
        NEW_CODE_NODE(OP_IN_W,0,NEW_CODE_NODE(OP_REG_W,0,REG_AX,0),LOW(values[0]));
        LOW(result)=NEW_CONSTANT_NODE(OP_FROM_AX,0L);
        break;
    case INTRINSIC_INT:
        if(EXPR_W(args[0],EXPR_OP)==EOP_CONST) {
            if(EXPR_W(args[0],EXPR_LEFT)>255) {
                REPORT_FATAL(MSG_BAD_CALL_INTRINSIC);
                return result;
            }
            LOW(result)=NEW_CONSTANT_NODE(OP_INT,EXPR_L(args[0],EXPR_VALUE)&255L);
        } else {
            temp=values[0];
            offset=NEW_CODE_NODE(OP_SHL_W,0,LOW(temp),NEW_CONSTANT_NODE(OP_CONST_B,1L));
            offset=NEW_CODE_NODE(OP_SHL_W,0,offset,NEW_CONSTANT_NODE(OP_CONST_B,1L));
            NEW_CODE_NODE(OP_PUSHF,0,0,0);
            NEW_CODE_NODE(OP_CLI,0,0,0);
            zero=NEW_CONSTANT_NODE(OP_CONST_W,0L);
            vector_segment=NEW_CODE_NODE(OP_MEM_W_HIGH,0,offset,zero);
            offset=NEW_CODE_NODE(OP_MEM_W,0,offset,zero);
            LOW(result)=NEW_CODE_NODE(OP_CALL_FAR_PTR,0,offset,vector_segment);
        }
        break;
    case INTRINSIC_EMIT:
        EMIT_INLINE_ARGUMENTS(cursor);
        LOW(result)=1;
        break;
    default:
        REPORT_FATAL(MSG_BAD_CALL_INTRINSIC);
        break;
    }
    /* 'flag' is never set above, so this POP DS is never generated. A far pointer result
       takes its high word from ES. */
    if(flag) NEW_CODE_NODE(OP_POP,0,NEW_CODE_NODE(OP_REG_W,0,REG_DS,0),0);
    if(description->result==TK_FAR_PTR) HIGH(result)=NEW_CONSTANT_NODE(OP_FROM_ES,0L);
    return result;
}
#undef NODE
#undef LOW
#undef HIGH


extern unsigned int EXPR_POOL_SEG; extern unsigned int VARIABLE_TABLE_SEG;
extern unsigned int far pascal FIND_OR_ADD_VARIABLE(unsigned int,unsigned char,unsigned char);
extern unsigned int far pascal ASSIGN_LOCAL_OFFSETS(unsigned int,int,unsigned int);
extern void far pascal ASSIGN_PARAM_OFFSETS(void);
extern unsigned int far pascal NEW_VARIABLE_NODE(unsigned int,unsigned int,unsigned int,unsigned char);
/* EMIT_INLINE_ARGUMENTS: turns the __emit__ argument list 'value' (EOP_LIST chain,
   handled left to right by recursion) into raw-byte code ops. An int or short constant
   from 0 to 255 counts as a byte. Accepted: '&auto' or '&parameter' (EOP_ADDR over
   EOP_LOCAL or op 6), which forces frame offsets to be assigned now, keeps the variable
   in memory and emits its frame offset as one byte; the address of a global as its
   offset (OP_DW_OFFSET), segment (OP_DW_SEGMENT) or both, by pointer kind; constants as a
   byte or a word. Everything else is MSG_BAD_CALL_INTRINSIC. */
static void near pascal EMIT_INLINE_ARGUMENTS(register unsigned int value)
{
#ifdef TC101
    unsigned int object;
    unsigned char kind;
    unsigned int insn;
    if(EXPR_W(value,EXPR_OP)==EOP_LIST) {
#else
    register unsigned int object;
    unsigned char kind;
    unsigned int variable;
    if(EXPR_W(value,EXPR_OP)==EOP_LIST) {
#endif
        EMIT_INLINE_ARGUMENTS(EXPR_W(value,EXPR_LEFT));
        value=EXPR_W(value,EXPR_RIGHT);
    }
    if((EXPR_W(value,EXPR_KIND)==TK_SHORT || EXPR_W(value,EXPR_KIND)==TK_INT) &&
       *((unsigned int far *)MK_FP(EXPR_POOL_SEG,value))==EOP_CONST &&
       EXPR_L(value,EXPR_LEFT)>=0L && *((long far *)MK_FP(EXPR_POOL_SEG,value+EXPR_LEFT))<=255L) kind=TK_CHAR;
    else kind=EXPR_B(value,EXPR_KIND);
    switch(EXPR_W(value,EXPR_OP)) {
    case EOP_ADDR:
        object=EXPR_W(value,EXPR_LEFT);
        if(EXPR_W(object,EXPR_OP)==EOP_LOCAL || EXPR_W(object,EXPR_OP)==6) {
#ifdef TC101
            if(EXPR_I(object,EXPR_RIGHT)<-128 || EXPR_I(object,EXPR_RIGHT)>127) insn=OP_DW;
            else insn=OP_DB;
            NEW_CODE_NODE(insn,0,0,EXPR_W(value,EXPR_RIGHT));
#else
            variable=FIND_OR_ADD_VARIABLE(EXPR_W(object,EXPR_LEFT),EXPR_B(object,EXPR_KIND),EXPR_B(object,EXPR_QUAL_FLAGS));
            ++VAR_W(variable,VAR_USE_COUNT);
            if(VAR_B(variable,VAR_SYMBOL_KIND)!=SC_PARAM) ASSIGN_LOCAL_OFFSETS(FUNCTION_OUTER_SCOPE_BLOCK,-FRAME_LOCALS_SIZE,0);
            else if(FUNCTION_OUTER_SCOPE_BLOCK) {FRAME_HEADER_SIZE=2;ASSIGN_PARAM_OFFSETS();}
            VAR_B(variable,VAR_FLAGS)=VARF_IN_MEMORY;
            NEW_CONSTANT_NODE(OP_DB,(long)VAR_W(variable,VAR_FRAME_OFFSET));
#endif
            return;
        }
        switch(kind) {
        case TK_NEAR_PTR:
            NEW_VARIABLE_NODE(OP_DW_OFFSET,(EXPR_W(object,EXPR_LEFT)),EXPR_W(object,EXPR_RIGHT),EXPR_B(object,EXPR_QUAL_FLAGS));
            return;
        case TK_SEG_PTR:
            NEW_VARIABLE_NODE(OP_DW_SEGMENT,(EXPR_W(object,EXPR_LEFT)),0,EXPR_B(object,EXPR_QUAL_FLAGS));
            return;
        case TK_FAR_PTR: case TK_HUGE_PTR:
            NEW_VARIABLE_NODE(OP_DW_OFFSET,(EXPR_W(object,EXPR_LEFT)),EXPR_W(object,EXPR_RIGHT),EXPR_B(object,EXPR_QUAL_FLAGS));
            NEW_VARIABLE_NODE(OP_DW_SEGMENT,(EXPR_W(object,EXPR_LEFT)),0,EXPR_B(object,EXPR_QUAL_FLAGS));
            return;
        default:
            REPORT_FATAL(MSG_BAD_CALL_INTRINSIC);
        }
        break;
    case EOP_CONST:
        switch(kind) {
        case TK_CHAR: case TK_UCHAR:
            NEW_CONSTANT_NODE(OP_DB,EXPR_L(value,EXPR_VALUE)&0xFFL);
            return;
        default:
            NEW_CONSTANT_NODE(OP_DW,EXPR_L(value,EXPR_VALUE)&0xFFFFL);
            return;
        /* bug (seen by running): no return here, so a long or far pointer constant, as in
           __emit__(0x12345678L), makes its two words and then falls into the outer
           default, which stops the compile with MSG_BAD_CALL_INTRINSIC. */
        case TK_LONG: case TK_ULONG: case TK_FAR_PTR: case TK_HUGE_PTR:
            NEW_CONSTANT_NODE(OP_DW,EXPR_L(value,EXPR_VALUE)&0xFFFFL);
            NEW_CONSTANT_NODE(OP_DW,(long)(int)EXPR_W(value,EXPR_RIGHT));
        }
    default:
        REPORT_FATAL(MSG_BAD_CALL_INTRINSIC);
    }
}


static void near pascal CHECK_EMIT_ARGUMENT_LIST(register unsigned int value);

/* CHECK_EMIT_ARGUMENTS: for intrinsic number 'intrinsic' INTRINSIC_EMIT (__emit__) checks
   the argument list 'value': at least one argument, and each a constant or an address,
   possibly cast. */
void far pascal CHECK_EMIT_ARGUMENTS(unsigned int intrinsic, unsigned int value)
{
    if (intrinsic != INTRINSIC_EMIT)
        return;
    if (value == 0)
        REPORT_ERROR(MSG_TOO_FEW_PARAMETERS_46, (char far *)STR_EMIT);
    CHECK_EMIT_ARGUMENT_LIST(value);
}


/* CHECK_EMIT_ARGUMENT_LIST: checks each argument of the EOP_LIST chain 'value': constants
   (EOP_CONST, EOP_REAL_CONST) and addresses (EOP_ADDR) pass, casts are looked through.
   bug (seen by running): after MSG_ILLEGAL_PARAMETER_EMIT the loop runs again on the same
   node, so an argument that is none of these, as the variable in __emit__(i), repeats
   the error until the limit of errors stops the compile. */
static void near pascal CHECK_EMIT_ARGUMENT_LIST(register unsigned int value)
{
    if (*((unsigned int far *)MK_FP(EXPR_POOL_SEG, value)) == EOP_LIST) {
        CHECK_EMIT_ARGUMENT_LIST(*((unsigned int far *)MK_FP(EXPR_POOL_SEG, value + EXPR_LEFT)));
        value = *((unsigned int far *)MK_FP(EXPR_POOL_SEG, value + EXPR_RIGHT));
    }
    for (;;) {
        switch (EXPR_I(value, EXPR_OP)) {
        case EOP_ADDR:
        case EOP_CONST:
        case EOP_REAL_CONST:
            return;
        case EOP_CAST:
            value = EXPR_W(value, EXPR_LEFT);
            break;
        default:
            REPORT_ERROR(MSG_ILLEGAL_PARAMETER_EMIT);
        }
    }
}
