/* target: ovr178_C208UNIT */
/* Role: calls and argument passing. Map of all sources: docs/SOURCE-MAP.md. */
/* opts: -mm -G -O -Z -p -Y */
/* opts101: -a -mm -G -O -Z -p -Y -y */
/* Overview: code ops for a function call node (GENERATE_EXPRESSION, CGEXPR.C, sends call
   nodes here through a stub). GENERATE_CALL first offers the call to
   GENERATE_INTRINSIC_CALL (INTRINS.C); otherwise it pushes the arguments, emits the call
   and the stack clean-up, and returns the result op pair (the value in AX, the high word
   or segment in DX for longs and far pointers (OP_FROM_DX), floating results on the 8087
   stack (OP_FPU_TOP)). Arguments come as a left-leaning chain of EOP_LIST nodes. Each
   argument is pushed as whole words (PUSH_ARGUMENT: two pushes for longs and far
   pointers, high word first; 8087 values through SAVEREGS.C, structs through CGEXPR.C),
   and the bytes pushed are counted. CALL_KIND_HOOK and CALL_ARG_SPLIT_HOOK describe the
   callee's type: CC_CDECL is a plain call whose arguments the caller removes,
   CC_INTERRUPT an interrupt function (PUSHF before the call); for other kinds the part of
   the argument list chosen by CALL_ARG_SPLIT_COUNT is pushed in the opposite order, first
   argument first, and removed by the callee (the pascal convention). After the call
   OP_DROP_ARGS is the 'ADD SP,n' of the caller and OP_ARGS_DROPPED a record, without code,
   of the bytes the callee pops. OP_SPILL_REGS and OP_NEED_REGS with REGS_CALL make no
   code: they name the registers a call may change. */
#include <dos.h>
#ifdef TC101
#include <stdlib.h>
#endif
#include "DATA.H"
#include "OMF.H"
#include "OPCODE.H"
#include "SYMCLASS.H"
#include "EXPROP.H"
#include "POOL.H"


static unsigned int near pascal SPLIT_ARG_LIST_BY_COUNT(register unsigned int node);
static int near pascal PUSH_ARGUMENT_LIST(register unsigned int value);
static int near pascal PUSH_ARGUMENT_CHAIN(register unsigned int value);
#ifdef TC101
static unsigned int near pascal EMIT_CALL_INSTRUCTION(unsigned int function,unsigned int registers);
#else
static unsigned int near pascal EMIT_CALL_INSTRUCTION(unsigned int function);
#endif
extern unsigned int EXPR_POOL_SEG;
extern int (far pascal *CALL_KIND_HOOK)(unsigned int);
extern int (far pascal *CALL_ARG_SPLIT_HOOK)(unsigned int);
extern long far pascal GENERATE_INTRINSIC_CALL_STUB(unsigned int,unsigned int);
extern unsigned int far pascal NEW_CONSTANT_NODE(unsigned int,long);
extern unsigned int far pascal NEW_CODE_NODE(unsigned int,unsigned char,unsigned int,unsigned int);
#define LOW(v) (*((unsigned int near *)&(v)))
#define HIGH(v) (*(((unsigned int near *)&(v))+1))
/* GENERATE_CALL: generates call node 'input' (EXPR_LEFT the function, EXPR_RIGHT the
   argument chain) and returns its result op pair packed in a long; 'mode' (is the value
   wanted) is passed on to the intrinsic generator. */
#ifdef TC101
/* 1.01 can also pass arguments in registers (CC_REGISTER, first AX, DX, BX, CX): the call
   ops name only the registers in use, the arguments that need most work are generated
   first, and all are moved to their registers just before the call. */
#define CC_REGISTER 3
static int near pascal ASSIGN_ARGUMENT_REGISTERS(register unsigned int node);
static unsigned int near pascal NEXT_REGISTER_ARGUMENT(register unsigned int node);
static void near pascal GENERATE_REGISTER_ARGUMENT(register unsigned int node);
static void near pascal LOAD_REGISTER_ARGUMENT(register unsigned int node);
extern unsigned int (far *SIZE_OF_TYPE_CHECKED_HOOK)(unsigned int);
extern unsigned int (far pascal *FLAG_HOOK)(unsigned int);
extern unsigned int REGISTER_ARGUMENT_MASKS[];
extern unsigned char REGISTER_ARGUMENT_OPS[];

long far pascal GENERATE_CALL(unsigned int input,unsigned int mode)
{
    int count,flags,kind,callee_bytes,caller_bytes;
    long result;
    unsigned int size,pascal_arguments,c_arguments,cell;
    register unsigned int node;
    register unsigned int registers;
    result=GENERATE_INTRINSIC_CALL_STUB(input,mode);
    if(LOW(result)!=0) return result;
    kind=CALL_KIND_HOOK(EXPR_W(EXPR_W(input,EXPR_LEFT),EXPR_TYPE));
    flags=FLAG_HOOK(EXPR_W(EXPR_W(input,EXPR_LEFT),EXPR_TYPE));
    CALL_ARG_SPLIT_COUNT=CALL_ARG_SPLIT_HOOK(EXPR_W(EXPR_W(input,EXPR_LEFT),EXPR_TYPE));
    callee_bytes=caller_bytes=0;
    c_arguments=EXPR_W(input,EXPR_RIGHT);
    pascal_arguments=0;
    if(EXPR_W(input,EXPR_RIGHT)!=0) {
        if(kind!=CC_CDECL) {
            pascal_arguments=SPLIT_ARG_LIST_BY_COUNT(c_arguments);
            if(CALL_ARG_SPLIT_COUNT<0) {
                if(EXPR_W(pascal_arguments,EXPR_OP)==EOP_LIST) {
                    cell=pascal_arguments;
                    pascal_arguments=EXPR_W(cell,EXPR_LEFT);
                    EXPR_W(cell,EXPR_LEFT)=0;
                } else pascal_arguments=0;
            } else c_arguments=0;
        }
        if(kind==CC_REGISTER) {
            count=ASSIGN_ARGUMENT_REGISTERS(pascal_arguments);
            registers=0;
            while(count>0) registers|=REGISTER_ARGUMENT_MASKS[--count];
            switch(EXPR_W(input,EXPR_KIND)) {
            case TK_STRUCT: case TK_UNION:
                size=SIZE_OF_TYPE_CHECKED_HOOK(EXPR_W(input,EXPR_TYPE));
                if(size==4)
                    goto two_words;
                if(size<=2) registers|=1;
                break;
            default:
                registers|=1;
                break;
            case TK_LONG: case TK_ULONG: case TK_FAR_PTR: case TK_HUGE_PTR:
            two_words:
                registers|=5;
                break;
            }
            NEW_CONSTANT_NODE(OP_SPILL_REGS,(long)registers);
            caller_bytes+=PUSH_ARGUMENT_LIST(c_arguments);
            callee_bytes+=PUSH_ARGUMENT_CHAIN(pascal_arguments);
            while((node=NEXT_REGISTER_ARGUMENT(pascal_arguments))!=0) GENERATE_REGISTER_ARGUMENT(node);
            for(node=pascal_arguments; node && EXPR_W(node,EXPR_OP)==EOP_LIST; node=EXPR_W(node,EXPR_LEFT))
                EXPR_SC(EXPR_W(node,EXPR_RIGHT),EXPR_NODE_FLAGS2)=-EXPR_SC(EXPR_W(node,EXPR_RIGHT),EXPR_NODE_FLAGS2);
            if(node) EXPR_SC(node,EXPR_NODE_FLAGS2)=-EXPR_SC(node,EXPR_NODE_FLAGS2);
            while((node=NEXT_REGISTER_ARGUMENT(pascal_arguments))!=0) LOAD_REGISTER_ARGUMENT(node);
        } else {
            registers=REGS_CALL;
            NEW_CONSTANT_NODE(OP_SPILL_REGS,(long)registers);
            caller_bytes+=PUSH_ARGUMENT_LIST(c_arguments);
            callee_bytes+=PUSH_ARGUMENT_CHAIN(pascal_arguments);
        }
    } else {
        if(kind!=CC_REGISTER) registers=REGS_CALL;
        else registers=0;
        NEW_CONSTANT_NODE(OP_SPILL_REGS,(long)registers);
    }
    LOW(result)=EMIT_CALL_INSTRUCTION(EXPR_W(input,EXPR_LEFT),registers);
    HIGH(result)=0;
    switch(EXPR_W(input,EXPR_KIND)) {
    default:
        break;
    case TK_LONG: case TK_ULONG: case TK_FAR_PTR: case TK_HUGE_PTR:
        HIGH(result)=NEW_CONSTANT_NODE(OP_FROM_DX,0L);
        break;
    case TK_FLOAT: case TK_DOUBLE: case TK_LDOUBLE:
        LOW(result)=NEW_CODE_NODE(OP_FPU_TOP,0,0,0);
        break;
    }
    if(callee_bytes) NEW_CONSTANT_NODE(OP_ARGS_DROPPED,(long)callee_bytes);
    if(caller_bytes) NEW_CONSTANT_NODE(OP_DROP_ARGS,(long)caller_bytes);
    return result;
}
#else
long far pascal GENERATE_CALL(register unsigned int input,unsigned int mode)
{
    int kind,callee_bytes,caller_bytes;
    unsigned int c_arguments,cell;
    long result;
    register unsigned int pascal_arguments;
    result=GENERATE_INTRINSIC_CALL_STUB(input,mode);
    if(LOW(result)!=0) return result;
    kind=CALL_KIND_HOOK(EXPR_W(EXPR_W(input,EXPR_LEFT),EXPR_TYPE));
    CALL_ARG_SPLIT_COUNT=CALL_ARG_SPLIT_HOOK(EXPR_W(EXPR_W(input,EXPR_LEFT),EXPR_TYPE));
    callee_bytes=caller_bytes=0;
    c_arguments=EXPR_W(input,EXPR_RIGHT);
    pascal_arguments=0;
    NEW_CONSTANT_NODE(OP_SPILL_REGS,REGS_CALL);
    if(EXPR_W(input,EXPR_RIGHT)!=0) {
        if(kind!=CC_CDECL) {
            pascal_arguments=SPLIT_ARG_LIST_BY_COUNT(c_arguments);
            if(CALL_ARG_SPLIT_COUNT<0) {
                if(EXPR_W(pascal_arguments,EXPR_OP)==EOP_LIST) {
                    cell=pascal_arguments;
                    pascal_arguments=EXPR_W(cell,EXPR_LEFT);
                    EXPR_W(cell,EXPR_LEFT)=0;
                } else pascal_arguments=0;
            } else c_arguments=0;
        }
        caller_bytes+=PUSH_ARGUMENT_LIST(c_arguments);
        callee_bytes+=PUSH_ARGUMENT_CHAIN(pascal_arguments);
    }
    LOW(result)=EMIT_CALL_INSTRUCTION(EXPR_W(input,EXPR_LEFT));
    HIGH(result)=0;
    switch(EXPR_W(input,EXPR_KIND)) {
    default:
        break;
    case TK_LONG: case TK_ULONG: case TK_FAR_PTR: case TK_HUGE_PTR:
        HIGH(result)=NEW_CONSTANT_NODE(OP_FROM_DX,0L);
        break;
    case TK_FLOAT: case TK_DOUBLE: case TK_LDOUBLE:
        LOW(result)=NEW_CODE_NODE(OP_FPU_TOP,0,0,0);
        break;
    }
    if(callee_bytes) NEW_CONSTANT_NODE(OP_ARGS_DROPPED,(long)callee_bytes);
    if(caller_bytes) NEW_CONSTANT_NODE(OP_DROP_ARGS,(long)caller_bytes);
    return result;
}
#endif
#undef LOW
#undef HIGH


/* SPLIT_ARG_LIST_BY_COUNT: walks down the left spine of argument chain 'node', counting
   CALL_ARG_SPLIT_COUNT down once per argument from the innermost one outwards, and
   returns the chain node where the count runs out (or the innermost result once it is
   negative); GENERATE_CALL splits the list there (word 5 of a node is EXPR_LEFT). */
static unsigned int near pascal SPLIT_ARG_LIST_BY_COUNT(register unsigned int node)
{
    unsigned int result;

    if (*(unsigned int far *)MK_FP(EXPR_POOL_SEG, node) == EOP_LIST) {
        result = SPLIT_ARG_LIST_BY_COUNT(((unsigned int far *)MK_FP(EXPR_POOL_SEG, node))[5]);
        if (CALL_ARG_SPLIT_COUNT >= 0) {
            CALL_ARG_SPLIT_COUNT--;
            return node;
        } else
            return result;
    } else {
        CALL_ARG_SPLIT_COUNT--;
        return node;
    }
}


static unsigned int near pascal ARGUMENT_STACK_SIZE(unsigned int node);
static void near pascal PUSH_ARGUMENT(register unsigned int value);

#ifdef TC101
/* ASSIGN_ARGUMENT_REGISTERS: numbers the arguments of chain 'node' that go in registers
   (EXPR_NODE_FLAGS2, from 1; for a long the register of the low word) and returns how
   many registers are taken; floating-point and structure arguments stay on the stack. */
static int near pascal ASSIGN_ARGUMENT_REGISTERS(register unsigned int node)
{
    int count;
    if(EXPR_W(node,EXPR_OP)==EOP_LIST) {
        count=ASSIGN_ARGUMENT_REGISTERS(EXPR_W(node,EXPR_LEFT));
        node=EXPR_W(node,EXPR_RIGHT);
    } else count=0;
    if(count>3)
        return count;
    switch(EXPR_W(node,EXPR_KIND)) {
    default:
        EXPR_B(node,EXPR_NODE_FLAGS2)=count+1;
        return count+1;
    case TK_LONG: case TK_ULONG: case TK_FAR_PTR: case TK_HUGE_PTR:
        if(count>2)
            return count;
        EXPR_B(node,EXPR_NODE_FLAGS2)=count+1;
        return count+2;
    case TK_FLOAT: case TK_DOUBLE: case TK_LDOUBLE: case TK_STRUCT: case TK_UNION:
        return count;
    }
}
#endif

/* PUSH_ARGUMENT_LIST: pushes the arguments of chain 'value' right operand first (the last
   argument first, as C wants) and returns the number of bytes pushed, each argument
   rounded up to whole words. */
static int near pascal PUSH_ARGUMENT_LIST(register unsigned int value)
{
    register unsigned int total;
    if(!value)
        return 0;
    if(*(unsigned int far *)MK_FP(EXPR_POOL_SEG,value)==EOP_LIST) {
        total=PUSH_ARGUMENT_LIST(*(unsigned int far *)MK_FP(EXPR_POOL_SEG,value+EXPR_RIGHT));
        total+=PUSH_ARGUMENT_LIST(*(unsigned int far *)MK_FP(EXPR_POOL_SEG,value+EXPR_LEFT));
    } else {
        total=ARGUMENT_STACK_SIZE(value);
        PUSH_ARGUMENT(value);
        if(total&1)
            ++total;
    }
    return total;
}


#ifdef TC101
/* NEXT_REGISTER_ARGUMENT: finds in chain 'node' the register argument (EXPR_NODE_FLAGS2
   above 0) with the largest register need; 0 when none is left. */
static unsigned int near pascal NEXT_REGISTER_ARGUMENT(register unsigned int node)
{
    register unsigned int best;
    if(!node) return 0;
    if(EXPR_W(node,EXPR_OP)==EOP_LIST) {
        best=NEXT_REGISTER_ARGUMENT(EXPR_W(node,EXPR_LEFT));
        node=EXPR_W(node,EXPR_RIGHT);
    } else best=0;
    if(EXPR_SC(node,EXPR_NODE_FLAGS2)<=0)
        return best;
    if(!best) return node;
    if(abs(EXPR_SC(node,EXPR_NODE_FLAGS))>abs(EXPR_SC(best,EXPR_NODE_FLAGS))) return node;
    return best;
}
#endif

/* PUSH_ARGUMENT_CHAIN: the same in the opposite order (left operand first: the first
   argument first, as pascal wants); an argument whose EXPR_NODE_FLAGS2 byte is set is
   not pushed and counts 0 bytes. */
static int near pascal PUSH_ARGUMENT_CHAIN(register unsigned int value)
{
    unsigned int result;

    if (!value)
        return 0;
    if (*((unsigned int far *)MK_FP(EXPR_POOL_SEG, value)) == EOP_LIST) {
        result = PUSH_ARGUMENT_CHAIN(*((unsigned int far *)MK_FP(EXPR_POOL_SEG, value + EXPR_LEFT)));
        result += PUSH_ARGUMENT_CHAIN(*((unsigned int far *)MK_FP(EXPR_POOL_SEG, value + EXPR_RIGHT)));
    } else {
        if (*((unsigned char far *)MK_FP(EXPR_POOL_SEG, value + EXPR_NODE_FLAGS2)) != 0)
            return 0;
        result = ARGUMENT_STACK_SIZE(value);
        PUSH_ARGUMENT(value);
        if (result & 1)
            result++;
    }
    return result;
}


extern unsigned int EXPR_POOL_SEG; extern unsigned int VARIABLE_TABLE_SEG;
extern unsigned int (far pascal *FLAG_HOOK)(unsigned int);
extern unsigned long far pascal GENERATE_EXPRESSION(unsigned int,unsigned int);
extern unsigned int far pascal NEW_VARIABLE_NODE(unsigned int,unsigned int,unsigned int,unsigned char);
#define LOW(v) (((volatile unsigned int near *)&(v))[0])
#define HIGH(v) (((volatile unsigned int near *)&(v))[1])
/* EMIT_CALL_INSTRUCTION: emits the call itself for function expression 'value' and
   returns the call op. A call through a pointer (EOP_DEREF): a near pointer to a far
   function gets PUSH CS and a near indirect call; a pointer to a near function a near
   indirect call through its offset; a far pointer to a far function OP_CALL_FAR_PTR, and
   a pointer held in a variable is then kept in memory (VARF_IN_MEMORY). A direct call
   names the function symbol in a near or far call op (FLAG_HOOK bit 0: far function)
   with REGS_CALL. An interrupt function (CC_INTERRUPT) gets PUSHF before the call. */
#ifdef TC101
#define CALL_REGS registers
static unsigned int near pascal EMIT_CALL_INSTRUCTION(register unsigned int function,unsigned int registers)
{
    unsigned int kind,is_far;
    unsigned long operand;
    register unsigned int result;
#else
#define CALL_REGS REGS_CALL
static unsigned int near pascal EMIT_CALL_INSTRUCTION(register unsigned int function)
{
    register unsigned int op;
    unsigned int result;
    unsigned long operand;
    unsigned int kind,is_far,variable;
#endif
        kind=CALL_KIND_HOOK(EXPR_W(function,EXPR_TYPE));
    is_far=FLAG_HOOK(EXPR_W(function,EXPR_TYPE))&1;
    if (EXPR_W(function,EXPR_OP)==EOP_DEREF) {
        function=EXPR_W(function,EXPR_LEFT);
        NEW_CONSTANT_NODE(OP_NEED_REGS,CALL_REGS);
        operand=GENERATE_EXPRESSION(function,1);
        if (kind==CC_INTERRUPT) NEW_CODE_NODE(OP_PUSHF,0,0,0);
        if (EXPR_W(function,EXPR_KIND)==TK_NEAR_PTR) {
            if (is_far) NEW_CODE_NODE(OP_PUSH_W,0,NEW_CODE_NODE(OP_REG_W,0,REG_CS,0),0);
            result=NEW_CODE_NODE(OP_CALL_NEAR_PTR,0,LOW(operand),0);
        } else if (!is_far) {
            result=NEW_CODE_NODE(OP_CALL_NEAR_PTR,0,LOW(operand),0);
        } else {
#ifndef TC101
            op=LOW(operand)<<2;
            if (COP_B(op,COP_OPCODE)==OP_VAR_W || COP_B(op,COP_OPCODE)==OP_VAR_W_HIGH) {
                variable=OPND_W(op,OPND_LEFT);
                VAR_B(variable,VAR_FLAGS)|=VARF_IN_MEMORY;
            }
#endif
            result=NEW_CODE_NODE(OP_CALL_FAR_PTR,0,LOW(operand),HIGH(operand));
            /* match: keeps the result in its stack slot up to the common return */
            function=function;
        }
    } else {
        if (kind==CC_INTERRUPT) NEW_CODE_NODE(OP_PUSHF,0,0,0);
        result=NEW_VARIABLE_NODE(is_far?OP_CALL_FAR:OP_CALL_NEAR,(EXPR_W(function,EXPR_LEFT)),CALL_REGS,EXPR_B(function,EXPR_QUAL_FLAGS));
    }
    return result;
}
#undef LOW
#undef HIGH


extern unsigned int (far *SIZE_OF_TYPE_CHECKED_HOOK)(unsigned int);

/* ARGUMENT_STACK_SIZE: size of argument 'node''s type (word 4 is EXPR_TYPE), rounded up
   to an even number of bytes. */
#ifdef TC101
static unsigned int near pascal ARGUMENT_STACK_SIZE(unsigned int node)
#else
static unsigned int near pascal ARGUMENT_STACK_SIZE(register unsigned int node)
#endif
{
    return (SIZE_OF_TYPE_CHECKED_HOOK(EXPR_W(node,EXPR_TYPE)) + 1) & 0xFFFE;
}


static void near pascal PUSH_ADDRESS_ARGUMENT(register unsigned int input);
extern unsigned int (far pascal *GET_TYPE_FLAGS_ALT_HOOK)(unsigned int);
extern signed char far pascal SEGMENT_REGISTER_CODE(unsigned int);
extern void far pascal PUSH_FLOAT_ARGUMENT(unsigned int);
extern int far pascal PUSH_STRUCT_VALUE(unsigned int);
#define LOW(v) (((volatile unsigned int near *)&(v))[0])
#define HIGH(v) (((volatile unsigned int near *)&(v))[1])
/* PUSH_ARGUMENT: generates argument 'value' and pushes it. Special cases for 32-bit
   values: '&x' as a far pointer pushes segment and offset of x without computing it
   (PUSH_ADDRESS_ARGUMENT); a segment:offset pair (EOP_FAR_ADDR) pushes both parts; a near
   pointer cast to far pushes the segment register its type implies, then the offset; a
   _seg value cast to far pushes it and offset 0. A struct argument that PUSH_STRUCT_VALUE
   has turned into a scalar is pushed again as that scalar. Taking the address of a
   floating object sets CODEF_FLOAT_USED. */
static void near pascal PUSH_ARGUMENT(register unsigned int value)
{
    signed char reg;
    unsigned long operand;
    if (EXPR_W(value,EXPR_OP)==EOP_ADDR) {
        if (EXPR_FLAGS[EXPR_W(EXPR_W(value,EXPR_LEFT),EXPR_KIND)]&REAL_KIND) CODE_OUTPUT_FLAGS|=CODEF_FLOAT_USED;
    }
again:
    switch(EXPR_W(value,EXPR_KIND)) {
    case TK_FAR_PTR: case TK_HUGE_PTR:
        if (EXPR_W(value,EXPR_OP)==EOP_ADDR) {
            PUSH_ADDRESS_ARGUMENT(EXPR_W(value,EXPR_LEFT));
            break;
        } else if (EXPR_W(value,EXPR_OP)==EOP_FAR_ADDR) {
            PUSH_ARGUMENT(EXPR_W(value,EXPR_LEFT));
            PUSH_ARGUMENT(EXPR_W(value,EXPR_RIGHT));
            break;
        }
    case TK_LONG: case TK_ULONG:
        if (EXPR_W(value,EXPR_OP)==EOP_CAST && EXPR_W(EXPR_W(value,EXPR_LEFT),EXPR_KIND)==TK_NEAR_PTR) {
            value=EXPR_W(value,EXPR_LEFT);
            reg=SEGMENT_REGISTER_CODE(GET_TYPE_FLAGS_ALT_HOOK(EXPR_W(value,EXPR_TYPE)));
            NEW_CODE_NODE(OP_PUSH_W,0,NEW_CODE_NODE(OP_REG_W,0,(int)reg,0),0);
            operand=GENERATE_EXPRESSION(value,1);
            NEW_CODE_NODE(OP_PUSH_W,0,LOW(operand),0);
            break;
        } else if (EXPR_W(value,EXPR_OP)==EOP_CAST && EXPR_W(EXPR_W(value,EXPR_LEFT),EXPR_KIND)==TK_SEG_PTR) {
            operand=GENERATE_EXPRESSION(EXPR_W(value,EXPR_LEFT),1);
            NEW_CODE_NODE(OP_PUSH_W,0,LOW(operand),0);
            LOW(operand)=NEW_CONSTANT_NODE(OP_CONST_W,0L);
            NEW_CODE_NODE(OP_PUSH_W,0,LOW(operand),0);
            break;
        }
        operand=GENERATE_EXPRESSION(value,1);
        NEW_CODE_NODE(OP_PUSH_W,0,HIGH(operand),0);
        NEW_CODE_NODE(OP_PUSH_W,0,LOW(operand),0);
        break;
    case TK_SHORT: case TK_USHORT: case TK_INT: case TK_UINT: case TK_NEAR_PTR: case TK_SEG_PTR:
        operand=GENERATE_EXPRESSION(value,1);
        NEW_CODE_NODE(OP_PUSH_W,0,LOW(operand),0);
        break;
    case TK_CHAR: case TK_UCHAR:
        operand=GENERATE_EXPRESSION(value,1);
        NEW_CODE_NODE(OP_PUSH_B,0,LOW(operand),0);
        break;
    case TK_FLOAT: case TK_DOUBLE: case TK_LDOUBLE:
        PUSH_FLOAT_ARGUMENT(value);
        break;
    case TK_STRUCT: case TK_UNION:
        if (PUSH_STRUCT_VALUE(value)) goto again;
        break;
    }
}
#ifdef TC101
/* GENERATE_REGISTER_ARGUMENT: generates argument 'node', marks it done (EXPR_NODE_FLAGS2
   negative) and leaves its result ops in EXPR_LEFT and EXPR_RIGHT for
   LOAD_REGISTER_ARGUMENT, which moves them to the argument's registers. */
static void near pascal GENERATE_REGISTER_ARGUMENT(register unsigned int node)
{
    long operand;
    EXPR_SC(node,EXPR_NODE_FLAGS2)=-EXPR_SC(node,EXPR_NODE_FLAGS2);
    operand=GENERATE_EXPRESSION(node,1);
    EXPR_W(node,EXPR_LEFT)=LOW(operand);
    EXPR_W(node,EXPR_RIGHT)=HIGH(operand);
}

static void near pascal LOAD_REGISTER_ARGUMENT(register unsigned int node)
{
    register int number;
    number=EXPR_SC(node,EXPR_NODE_FLAGS2);
    EXPR_SC(node,EXPR_NODE_FLAGS2)=-EXPR_SC(node,EXPR_NODE_FLAGS2);
    if(EXPR_W(node,EXPR_RIGHT)) NEW_CODE_NODE(REGISTER_ARGUMENT_OPS[number+1],0,EXPR_W(node,EXPR_RIGHT),0);
    NEW_CODE_NODE(REGISTER_ARGUMENT_OPS[number],0,EXPR_W(node,EXPR_LEFT),0);
}
#endif

#undef LOW
#undef HIGH


/* PUSH_ADDRESS_ARGUMENT: pushes the far address of object 'input': for a symbol node
   its segment (OP_VAR_SEGMENT) and offset (OP_VAR_ADDRESS); for others SS and the offset:
   of the object, or for EOP_ELLIPSIS the address behind the last named parameter
   (OP_VARARGS). */
static void near pascal PUSH_ADDRESS_ARGUMENT(register unsigned int input)
{
    register unsigned int result;
    if (EXPR_W(input,EXPR_OP)==EOP_SYMBOL) {
        result=NEW_VARIABLE_NODE(OP_VAR_SEGMENT,EXPR_W(input,EXPR_LEFT),0,EXPR_B(input,EXPR_QUAL_FLAGS));
        NEW_CODE_NODE(OP_PUSH_W,0,result,0);
        result=NEW_VARIABLE_NODE(OP_VAR_ADDRESS,EXPR_W(input,EXPR_LEFT),EXPR_W(input,EXPR_RIGHT),EXPR_B(input,EXPR_QUAL_FLAGS));
        NEW_CODE_NODE(OP_PUSH_W,0,result,0);
    } else {
        if (EXPR_W(input,EXPR_OP)==EOP_ELLIPSIS) {
            NEW_CODE_NODE(OP_PUSH_W,0,NEW_CODE_NODE(OP_REG_W,0,REG_SS,0),0);
            result=NEW_CONSTANT_NODE(OP_VARARGS,0L);
            NEW_CODE_NODE(OP_PUSH_W,0,result,0);
        } else {
            NEW_CODE_NODE(OP_PUSH_W,0,NEW_CODE_NODE(OP_REG_W,0,REG_SS,0),0);
            result=NEW_VARIABLE_NODE(OP_VAR_ADDRESS,EXPR_W(input,EXPR_LEFT),EXPR_W(input,EXPR_RIGHT),EXPR_B(input,EXPR_QUAL_FLAGS));
            NEW_CODE_NODE(OP_PUSH_W,0,result,0);
        }
    }
}
