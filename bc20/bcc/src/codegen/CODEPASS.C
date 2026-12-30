/* target: ovr155_C205UNIT */
/* Role: code-node passes and register masks. Entry points: SIMPLIFY_ZERO_CONST_INSNS,
   RESERVE_ALL_BUT_SI_DI, RESTORE_RESERVED_REGISTERS, FREE_REGISTER_MASK,
   BLOCK_FREE_REGISTERS, ALLOCATABLE_REGISTERS_MASK, BYTE_REGISTERS_MASK, REGISTER_HINT_CODE (+5
   more). Map of all sources: docs/SOURCE-MAP.md. */
/* opts: -mm -y -G -O -Z -p -Y */
/* Overview: passes over the code ops that run before register allocation
   (GENERATE_FUNCTION_CODE, CGDRIVER.C), and the register masks the allocators use.
   Register masks have bit n for register n (the REG_ numbers of OPCODE.H; the odd
   numbers below 8 are the high bytes AH, DH, BH, CH, and a word register's low byte
   shares its number). REGS_ANY (AX, DX, BX, CX, SI, DI, ES) are the registers the
   allocator may hand out, REGS_GENERAL those with byte halves. CODEGEN_USED_REG_MASK
   collects the registers the function uses (SI and DI decide the prologue's pushes).
   SIMPLIFY_ZERO_CONST_INSNS removes AND/OR/XOR with a zero constant (with
   OPTIMIZE_ENABLED). MAP_SEGMENTS_MARK_OPERANDS replaces 'segment of symbol' ops by the
   segment register that already holds it, then decides for every op which operands the
   x86 instruction can take directly (a register variable, an immediate, one memory
   operand, a segment register) instead of a separate load: such operand ops are marked
   folded (COPF_FOLDED) and emitted inside their parent's instruction (OPERAND_FROM_NODE,
   EMITINSN.C). Address arithmetic under an indirect access is folded into the x86
   addressing mode [BX|BP + SI|DI + displacement] by MARK_ADDRESS_REGISTERS.
   The masks passed to MARK_OPERAND_FOR_MODE say which forms an operand may have
   (FORM_REGISTER, FORM_IMMEDIATE, FORM_MEMORY, FORM_SEGREG); it returns the forms still
   allowed for the other operand (an x86 instruction has at most one memory operand, and
   a segment register goes only with a register or memory). */
#include <dos.h>
#include "DATA.H"
#include "OMF.H"
#include "OPCODE.H"
#include "SYMCLASS.H"
#include "POOL.H"

/* forms that an operand of an instruction may take without a load of its own */
#define FORM_REGISTER  1
#define FORM_IMMEDIATE 2
#define FORM_MEMORY    4
#define FORM_SEGREG    8     /* a segment register */
#define FORM_ANY       (FORM_REGISTER|FORM_IMMEDIATE|FORM_MEMORY)


static void near pascal SIMPLIFY_BLOCK_ZERO_CONSTS(unsigned int node);
extern unsigned int FLOW_BLOCK_POOL_SEG;

/* SIMPLIFY_ZERO_CONST_INSNS: runs SIMPLIFY_BLOCK_ZERO_CONSTS on every code and switch
   block of the current function. */
void far pascal SIMPLIFY_ZERO_CONST_INSNS(void)
{
    register unsigned int node;
    node = CODE_BLOCK_LIST_HEAD;
    while (node) {
        switch (CNODE_W(node, CNODE_KIND)) {
        case BLOCK_CODE:
        case BLOCK_SWITCH:
            SIMPLIFY_BLOCK_ZERO_CONSTS(node);
        }
        node = CNODE_W(node, CNODE_NEXT);
    }
}


#undef OPND_L
#define OPND_L(op) (*((unsigned long far *)MK_FP(CODE_OPERAND_POOL_SEG, (op) + OPND_CONST_VALUE)))
/* SIMPLIFY_BLOCK_ZERO_CONSTS: walks the ops of block 'node' from the last to the first,
   skipping ops that work in place (COPF_ASSIGN). 'x AND 0' (OP_AND_B, OP_AND_W) becomes
   the constant 0 itself, and 'x OR 0' / 'x XOR 0' (only the word ops OP_OR_W and
   OP_XOR_W) a plain copy of x (OP_COPY_W_SAME when the size byte at description+7 is 2,
   else OP_COPY_B); the zero constant is marked dead and x no longer counts as used where
   it disappears. The block's first op (count 1) is left alone. OP_VARARGS (the address
   behind the last named parameter) sets ASMF_USES_VARARGS, which makes EMIT_PROLOGUE
   build a BP frame. */
static void near pascal SIMPLIFY_BLOCK_ZERO_CONSTS(unsigned int node)
{
#ifdef TC101
    register unsigned int op,right;
    unsigned int left;
    unsigned char near *description;
    unsigned int count;
    unsigned int index;

#else
    register unsigned int op,left;
    unsigned int count;
    unsigned int index;

#endif
    count = CNODE_W(node, CNODE_OP_COUNT);
    index = CNODE_W(node, CNODE_FIRST_OP) + count - 1;
    op = index * 4;
    while (count) {
#ifdef TC101
        description = CODE_OP_INFO_TABLE - OP_INFO_FLAGS + COP_B(op, COP_OPCODE) * OP_INFO_SIZE;
        if (COP_B(op, COP_FLAGS) & COPF_ASSIGN)
            goto next;
#else
        unsigned int right;
        unsigned char near *description;

        if (COP_B(op, COP_FLAGS) & COPF_ASSIGN)
            goto next;
        description = CODE_OP_INFO_TABLE - OP_INFO_FLAGS + COP_B(op, COP_OPCODE) * OP_INFO_SIZE;
#endif
        switch ((int)COP_B(op, COP_OPCODE)) {
        case OP_VARARGS:
            ASM_OUTPUT_FLAGS |= ASMF_USES_VARARGS;
            break;
        case OP_AND_B: case OP_AND_W:
            if (count <= 1)
                break;
            right = OPND_W(op, OPND_RIGHT) * 4;
            left = OPND_W(op, OPND_LEFT) * 4;
            if ((COP_B(right, COP_OPCODE) == OP_CONST_W || COP_B(right, COP_OPCODE) == OP_CONST_B) &&
                OPND_L(right) == 0L) {
                COP_B(right, COP_FLAGS) |= COPF_DEAD;
                COP_B(left, COP_FLAGS) &= ~COPF_USED;
#ifdef TC101
                COP_B(op, COP_OPCODE) = COP_B(right, COP_OPCODE);
                OPND_L(op) = OPND_L(right);
#else
                COP_B(op, COP_OPCODE) = COP_B(right, COP_OPCODE);
                OPND_L(op) = 0L;
#endif
            } else if ((COP_B(left, COP_OPCODE) == OP_CONST_W || COP_B(left, COP_OPCODE) == OP_CONST_B) &&
                OPND_L(left) == 0L) {
                COP_B(left, COP_FLAGS) |= COPF_DEAD;
                COP_B(right, COP_FLAGS) &= ~COPF_USED;
#ifdef TC101
                COP_B(op, COP_OPCODE) = COP_B(left, COP_OPCODE);
                OPND_L(op) = OPND_L(left);
#else
                COP_B(op, COP_OPCODE) = COP_B(left, COP_OPCODE);
                OPND_L(op) = 0L;
#endif
            }
            break;
        case OP_OR_W: case OP_XOR_W:
            if (count <= 1)
                break;
            right = OPND_W(op, OPND_RIGHT) * 4;
            left = OPND_W(op, OPND_LEFT) * 4;
            if ((COP_B(right, COP_OPCODE) == OP_CONST_W || COP_B(right, COP_OPCODE) == OP_CONST_B) &&
                OPND_L(right) == 0L) {
                COP_B(right, COP_FLAGS) |= COPF_DEAD;
                OPND_W(op, OPND_RIGHT) = 0;
                if (*((unsigned char near *)(((unsigned int)description) + OP_INFO_FLAGS + 4)) == 2) {
                    COP_B(op, COP_OPCODE) = OP_COPY_W_SAME;
                } else {
                    COP_B(op, COP_OPCODE) = OP_COPY_B;
                }
            } else if ((COP_B(left, COP_OPCODE) == OP_CONST_W || COP_B(left, COP_OPCODE) == OP_CONST_B) &&
                OPND_L(left) == 0L) {
                COP_B(left, COP_FLAGS) |= COPF_DEAD;
                OPND_W(op, OPND_LEFT) = OPND_W(op, OPND_RIGHT);
                OPND_W(op, OPND_RIGHT) = 0;
                if (*((unsigned char near *)(((unsigned int)description) + OP_INFO_FLAGS + 4)) == 2) {
                    COP_B(op, COP_OPCODE) = OP_COPY_W_SAME;
                } else {
                    COP_B(op, COP_OPCODE) = OP_COPY_B;
                }
            }
            break;
        }
next:
        count--;
        op -= 4;
    }
}


/* RESERVE_ALL_BUT_SI_DI: marks every register but SI and DI as used and returns the old
   mask. GENERATE_FUNCTION_CODE calls it around the first ASSIGN_REGISTER_VARIABLES, so
   that round can only hand out SI and DI. */
unsigned int far pascal RESERVE_ALL_BUT_SI_DI(void)
{
    unsigned int saved;

    saved = CODEGEN_USED_REG_MASK;
    CODEGEN_USED_REG_MASK |= ~REGS_SI_DI;
    return saved;
}


/* RESTORE_RESERVED_REGISTERS: puts back the mask saved by RESERVE_ALL_BUT_SI_DI, keeping
   the SI/DI bits the register-variable round set. */
void far pascal RESTORE_RESERVED_REGISTERS(unsigned int saved)
{
    CODEGEN_USED_REG_MASK &= REGS_SI_DI;
    CODEGEN_USED_REG_MASK |= saved;
}


/* FREE_REGISTER_MASK: allocatable registers (REGS_ANY) not used yet. A used high byte
   marks its whole register used, and the registers never handed out (high bytes, BP, SP,
   DS, CS, SS) are added to CODEGEN_USED_REG_MASK. */
unsigned int far pascal FREE_REGISTER_MASK(void)
{
    CODEGEN_USED_REG_MASK |= (CODEGEN_USED_REG_MASK & 0xAA) >> 1;
    CODEGEN_USED_REG_MASK |= ~REGS_ANY;
    return REGS_ANY & ~CODEGEN_USED_REG_MASK;
}


/* BLOCK_FREE_REGISTERS: allocatable registers not taken by the register variables of scope
   entry block 'node' (CNODE_SCOPE_OWN_REGS). */
unsigned int far pascal BLOCK_FREE_REGISTERS(unsigned int node)
{
    return REGS_ANY & ~CNODE_W(node, CNODE_SCOPE_OWN_REGS);
}


/* ALLOCATABLE_REGISTERS_MASK: the allocatable registers: AX, DX, BX, CX, SI, DI, ES. */
int far pascal ALLOCATABLE_REGISTERS_MASK(void)
{
    return REGS_ANY;
}


/* BYTE_REGISTERS_MASK: the registers with byte halves: AX, DX, BX, CX. */
int far pascal BYTE_REGISTERS_MASK(void)
{
    return REGS_GENERAL;
}


/* REGISTER_HINT_CODE: the register class meaning 'exactly register 'reg'': reg+1 for a
   1-byte operand ('size' 1), reg+9 otherwise (used by REGALLOC.C for hints). */
int far pascal REGISTER_HINT_CODE(char reg, unsigned int size)
{
    if (size == 1)
        return reg + 1;
    else
        return reg + 9;
}


/* REGISTER_CLASS_FOR_SIZE: register class for an op of size 'size' whose class was
   'regclass' (a number, used as an index into REG_CLASS_IS_WORD): 11 for operands bigger
   than a byte, else 9 when 'regclass' is a word class, else 1. */
#ifdef TC101
int far pascal REGISTER_CLASS_FOR_SIZE(int size, unsigned char near *index)
{
#else
int far pascal REGISTER_CLASS_FOR_SIZE(int size, unsigned char near *regclass)
{
    register unsigned char near *index = regclass;

#endif
    if (size > 1)
        return 11;
    else if (index[(unsigned)REG_CLASS_IS_WORD] != 0)
        return 9;
    else
        return 1;
}


/* IS_MARKED_MEM_OPERAND: true when op 'op' is a folded indirect memory operand
   (OP_MEM_B to OP_MEM_W_HIGH, COPF_FOLDED) and the register mask 'regs' has BX, SI or
   DI, the registers that its address may need. */
unsigned int far pascal IS_MARKED_MEM_OPERAND(unsigned int regs, unsigned int op)
{
    register unsigned int index;
    index = op << 2;
    if (((unsigned char far *)MK_FP(CODE_OP_POOL_SEG, index))[COP_OPCODE] >= OP_MEM_B &&
        ((unsigned char far *)MK_FP(CODE_OP_POOL_SEG, index))[COP_OPCODE] <= OP_MEM_W_HIGH &&
        (((unsigned char far *)MK_FP(CODE_OP_POOL_SEG, index))[COP_FLAGS] & COPF_FOLDED) &&
        (regs & (REGS_SI_DI | 1 << REG_BX)))
        return 1;
    return 0;
}


#define B(offset) (*((unsigned char far *)MK_FP(CODE_OP_POOL_SEG, node + (offset))))

/* IS_COPY_OR_LONG_MEM_PAIR: for op record 'node': true for the register copies OP_COPY_B
   and OP_COPY_W, and for a live pair 'high word OP_MEM_W_HIGH, then low word OP_MEM_W' of
   an indirect long read when one of them is folded or the first one's register class is
   not 0x15. */
unsigned int far pascal IS_COPY_OR_LONG_MEM_PAIR(register unsigned int node)
{
    if (B(COP_OPCODE) == OP_COPY_W || B(COP_OPCODE) == OP_COPY_B)
        return 1;
    if (B(COP_OPCODE) != OP_MEM_W_HIGH)
        return 0;
    if (B(4 + COP_OPCODE) != OP_MEM_W)
        return 0;
    if (B(COP_FLAGS) & COPF_DEAD)
        return 0;
    if (B(4 + COP_FLAGS) & COPF_DEAD)
        return 0;
#ifdef TC101
    if (B(4 + COP_FLAGS) & COPF_FOLDED)
        return 1;
    if (B(COP_FLAGS) & COPF_FOLDED)
        return 1;
#else
    if (B(COP_FLAGS) & COPF_FOLDED)
        return 1;
    if (B(4 + COP_FLAGS) & COPF_FOLDED)
        return 1;
#endif
    return B(COP_REG_CLASS) != 0x15;
}
#undef B


/* IS_LONG_MEM_PAIR: true for the pair OP_MEM_W_HIGH, OP_MEM_W at op record 'node' when
   the second op is not dead and is folded, or the first one's register class is not
   0x15. Unlike IS_COPY_OR_LONG_MEM_PAIR it does not look at the flags of the first op. */
unsigned int far pascal IS_LONG_MEM_PAIR(register unsigned int node)
{
    if (*((unsigned char far *)MK_FP(CODE_OP_POOL_SEG, node)) != OP_MEM_W_HIGH) {
        return 0;
    }
    if (*((unsigned char far *)MK_FP(CODE_OP_POOL_SEG, node + 4)) != OP_MEM_W) {
        return 0;
    }
    if (*((unsigned char far *)MK_FP(CODE_OP_POOL_SEG, node + 4 + COP_FLAGS)) & COPF_DEAD) {
        return 0;
    }
    if (*((unsigned char far *)MK_FP(CODE_OP_POOL_SEG, node + 4 + COP_FLAGS)) & COPF_FOLDED)
        return 1;
    return *((unsigned char far *)MK_FP(CODE_OP_POOL_SEG, node + COP_REG_CLASS)) != 0x15;
}


static void near pascal MARK_BLOCK_OPERANDS(unsigned int node);
extern unsigned int VARIABLE_TABLE_SEG;
extern unsigned int CODE_SEGMENT_ID;
extern unsigned char OPTION_OVERLAY_CODE;

/* MAP_SEGMENTS_MARK_OPERANDS: first, every 'segment of symbol' op (OP_VAR_SEGMENT) whose
   symbol lives in the code segment becomes the register op of CS (not with overlays,
   where code can move), and one in the data segment, or in BSS when that is in the same
   group, becomes DS, unless the variable has flag 1.
   Then MARK_BLOCK_OPERANDS runs on every code and switch block. */
void far pascal MAP_SEGMENTS_MARK_OPERANDS(void)
{
    register unsigned int op,variable;
#ifdef TC101
    unsigned int node,count;
    for (count = CODE_OP_NEXT_INDEX - 1, op = 4; count; count--, op += 4) {
#else
    op = 4;
    {
    unsigned int count;
    for (count = CODE_OP_NEXT_INDEX - 1; count; count--, op += 4) {
#endif
        if (COP_B(op, COP_OPCODE) != OP_VAR_SEGMENT)
            continue;
        if (VAR_W(OPND_W(op, OPND_VARIABLE), VAR_SYMBOL) == 0)
            continue;
#ifdef TC101
        variable = OPND_W(op, OPND_VARIABLE);
        if (VAR_B(variable, VAR_FLAGS) & 1)
            continue;
#else
        variable = OPND_W(op, OPND_VARIABLE);
#endif
        if (VAR_W(variable, VAR_SEGMENT) == CODE_SEGMENT_ID) {
            if (OPTION_OVERLAY_CODE)
                continue;
            OPND_W(op, OPND_REGISTER) = REG_CS;
            COP_B(op, COP_OPCODE) = OP_REG_W;
#ifdef TC101
        } else if (VAR_W(variable, VAR_SEGMENT) == DATA_SEGMENT_ID) {
            OPND_W(op, OPND_REGISTER) = REG_DS;
            COP_B(op, COP_OPCODE) = OP_REG_W;
        } else if (VAR_W(variable, VAR_SEGMENT) == BSS_SEGMENT_ID && DATA_BSS_GROUPS_DIFFER == 0) {
#else
        } else if (!(VAR_B(variable, VAR_FLAGS) & 1) &&
            (VAR_W(variable, VAR_SEGMENT) == DATA_SEGMENT_ID ||
             (VAR_W(variable, VAR_SEGMENT) == BSS_SEGMENT_ID && DATA_BSS_GROUPS_DIFFER == 0))) {
#endif
            OPND_W(op, OPND_REGISTER) = REG_DS;
            COP_B(op, COP_OPCODE) = OP_REG_W;
        }
    }
#ifdef TC101
    node = CODE_BLOCK_LIST_HEAD;
    while (node) {
        switch (CNODE_W(node, CNODE_KIND)) {
        case BLOCK_CODE: case BLOCK_SWITCH:
            MARK_BLOCK_OPERANDS(node);
        }
        node = CNODE_W(node, CNODE_NEXT);
    }
#else
    }
    op = CODE_BLOCK_LIST_HEAD;
    while (op) {
        switch (CNODE_W(op, CNODE_KIND)) {
        case BLOCK_CODE: case BLOCK_SWITCH:
            MARK_BLOCK_OPERANDS(op);
        }
        op = CNODE_W(op, CNODE_NEXT);
    }
#endif
}


static unsigned int near pascal MARK_OPERAND_FOR_MODE(unsigned int node,unsigned int forms, unsigned int parent,int wanted);
static unsigned int near pascal NODE_REGISTER_NUMBER(register unsigned int entry);
static void near pascal MARK_SEGMENT_REGISTER_OPERAND(unsigned int op);
static void near pascal MARK_ADDRESS_REGISTERS(unsigned int node);
extern unsigned char OPTION_TARGET_CPU;
#define INFO description[OP_INFO(8)]
/* Explicit AX uses retain the original call-tail boundaries. */
#define CALL(v,m) MARK_OPERAND_FOR_MODE((v),(m),flags,(unsigned int)INFO)

/* MARK_BLOCK_OPERANDS: for each op of block 'node' (last to first): clears its register
   and register class for the allocator, then (unless it is folded or dead, or its table
   flags say that it is a variable, has no operand ops or does not use its operands)
   marks the operands its instruction can take directly. 'flags' is the low word of the
   op's table flags (OPF_). INFO
   is the op's operand size byte (description[8]); operands of another small size are not
   folded. The cases: 8087 ops take one memory operand; indirect accesses fold their
   address and segment parts; shifts fold a constant count (any count on a 186, up to 3
   on the 8086 where each is one shift) or a count in CL; POP, PUSH (an immediate only on
   a 186), calls, LEA and MOV allow the forms the x86 has; the two halves of a far pointer
   called through (OP_CALL_FAR_PTR) stay folded only when both are the two words of the same
   variable; compares take the operand with the higher op number first; other ops fold
   the left operand first when they work in place, else the right one. */
static void near pascal MARK_BLOCK_OPERANDS(unsigned int node)
{
#ifdef TC101
    unsigned int left,right,count,mode,index,flags;
    register unsigned int cursor;
    register unsigned char near *description;
#else
    unsigned int count,index,left,right,mode,flags;
    register unsigned int cursor;
    register unsigned char near *description;
#endif
    count=CNODE_W(node,CNODE_OP_COUNT);
    index=CNODE_W(node,CNODE_FIRST_OP)+count-1;
    cursor=index*4;
    while(count) {
        COP_B(cursor,COP_REGISTER)=REG_NONE;
        COP_B(cursor,COP_REG_CLASS)=0;
        if(COP_B(cursor,COP_FLAGS)&(COPF_FOLDED|COPF_DEAD)) goto next;
        description=CODE_OP_INFO_TABLE-OP_INFO_FLAGS+COP_B(cursor,COP_OPCODE)*OP_INFO_SIZE;
        flags=*((unsigned int near *)(description+OP_INFO_FLAGS));
        if(flags&(unsigned int)(OPF_VARIABLE|OPF_NO_OPERANDS|OPF_NO_USE)) goto next;
        mode=FORM_ANY;
        switch((int)COP_B(cursor,COP_OPCODE)) {
        case OP_SELECT: case OP_SEQUENCE: case OP_OUT_B: case OP_OUT_W: case OP_IN_B: case OP_IN_W:
        case OP_TO_AX_DX: case OP_TO_BX_CX: case OP_TO_CL: case OP_TO_BX_ES: case OP_TO_SI_ES: case OP_TO_DI_ES:
            break;
        case OP_FADD_LDBL: case OP_FSUB_LDBL: case OP_FSUBR_LDBL: case OP_FMUL_LDBL: case OP_FDIV_LDBL: case OP_FDIVR_LDBL: case OP_FCOMP_LDBL:
            if(COP_B(cursor,COP_FLAGS)&COPF_ASSIGN) {
                CALL(OPND_W(cursor,OPND_LEFT),FORM_REGISTER|FORM_MEMORY);
            } else {
                CALL(OPND_W(cursor,OPND_RIGHT),FORM_REGISTER);
            }
            break;
        case OP_FADD_FLT: case OP_FADD_DBL: case OP_FSUB_FLT: case OP_FSUB_DBL: case OP_FSUBR_FLT: case OP_FSUBR_DBL:
        case OP_FMUL_FLT: case OP_FMUL_DBL: case OP_FDIV_FLT: case OP_FDIV_DBL: case OP_FDIVR_FLT: case OP_FDIVR_DBL: case OP_FCOMP_FLT: case OP_FCOMP_DBL:
            if(COP_B(cursor,COP_FLAGS)&COPF_ASSIGN) {
                CALL(OPND_W(cursor,OPND_LEFT),FORM_REGISTER|FORM_MEMORY);
            } else {
                CALL(OPND_W(cursor,OPND_RIGHT),FORM_REGISTER|FORM_MEMORY);
            }
            break;
        case OP_FISTP_W: case OP_FISTP_D: case OP_FISTP_Q: case OP_FIST_W: case OP_FIST_D: case OP_FIST_Q:
        case OP_FST_FLT: case OP_FST_DBL: case OP_FSTP_FLT: case OP_FSTP_DBL: case OP_FSTP_LDBL:
            CALL(OPND_W(cursor,OPND_LEFT),FORM_REGISTER|FORM_MEMORY);
            break;
        case OP_MEM_B: case OP_MEM_W: case OP_MEM_W_2: case OP_MEM_FLT: case OP_MEM_DBL: case OP_MEM_LDBL: case OP_MEM_W_HIGH:
            MARK_ADDRESS_REGISTERS(OPND_W(cursor,OPND_LEFT));
            MARK_SEGMENT_REGISTER_OPERAND(OPND_W(cursor,OPND_RIGHT));
            break;
        case OP_SHL_B: case OP_SHL_W: case OP_SHR_B: case OP_SHR_W: case OP_SAR_B: case OP_SAR_W:
        case OP_RCR_W: case OP_RCL_W: case OP_ROL_W: case OP_ROR_W:
            right=OPND_W(cursor,OPND_RIGHT)*4;
            if(COP_B(right,COP_OPCODE)==OP_CONST_B || COP_B(right,COP_OPCODE)==OP_CONST_W) {
                if(OPTION_TARGET_CPU || (*((unsigned long far *)MK_FP(CODE_OPERAND_POOL_SEG,right)))<=3L) {
                    COP_B(right,COP_FLAGS)|=COPF_FOLDED;
                        }
            } else if(NODE_REGISTER_NUMBER(right)==REG_CX) {
                COP_B(right,COP_FLAGS)|=COPF_FOLDED;
            }
            if((COP_B(cursor,COP_FLAGS)&COPF_ASSIGN)==0) mode=0;
            CALL(OPND_W(cursor,OPND_LEFT),mode);
            break;
        case OP_POP:
            mode=FORM_REGISTER|FORM_MEMORY|FORM_SEGREG;
            CALL(OPND_W(cursor,OPND_LEFT),mode);
            break;
        case OP_CALL_FAR_PTR:
            right=OPND_W(cursor,OPND_RIGHT)*4;
            left=OPND_W(cursor,OPND_LEFT)*4;
            CALL(OPND_W(cursor,OPND_RIGHT),FORM_MEMORY);
            CALL(OPND_W(cursor,OPND_LEFT),FORM_MEMORY);
            if(COP_B(left,COP_OPCODE)==OP_MEM_W) {
                if(COP_B(right,COP_OPCODE)==OP_MEM_W_HIGH) {
                    if(OPND_W(right,OPND_LEFT)==OPND_W(left,OPND_LEFT)) {
                        if(((unsigned int far *)MK_FP(CODE_OPERAND_POOL_SEG,right))[1]==((unsigned int far *)MK_FP(CODE_OPERAND_POOL_SEG,left))[1]) {
                            if(COP_B(right,COP_FLAGS)&COPF_FOLDED) {
                                if(COP_B(left,COP_FLAGS)&COPF_FOLDED) goto next;
                            }
                        }
                    }
                }
            }
            if(COP_B(left,COP_OPCODE)==OP_VAR_W) {
                if(COP_B(right,COP_OPCODE)==OP_VAR_W_HIGH) {
                    if(*((unsigned int far *)MK_FP(CODE_OPERAND_POOL_SEG,left))==*((unsigned int far *)MK_FP(CODE_OPERAND_POOL_SEG,right))) {
                        if(((unsigned int far *)MK_FP(CODE_OPERAND_POOL_SEG,left))[1]==((unsigned int far *)MK_FP(CODE_OPERAND_POOL_SEG,right))[1]-2) {
                            if(COP_B(right,COP_FLAGS)&COPF_FOLDED) {
                                if(COP_B(left,COP_FLAGS)&COPF_FOLDED) goto next;
                            }
                        }
                    }
                }
            }
            COP_B(right,COP_FLAGS)&=~COPF_FOLDED;
            COP_B(left,COP_FLAGS)&=~COPF_FOLDED;
            break;
        case OP_PUSH_B:
            if(OPTION_TARGET_CPU==0) mode=FORM_REGISTER|FORM_SEGREG; else mode=FORM_REGISTER|FORM_IMMEDIATE|FORM_SEGREG;
            CALL(OPND_W(cursor,OPND_LEFT),mode);
            break;
        case OP_PUSH_W:
            if(OPTION_TARGET_CPU==0) mode=FORM_REGISTER|FORM_MEMORY|FORM_SEGREG; else mode=FORM_ANY|FORM_SEGREG;
        case OP_CALL_NEAR_PTR: case OP_CALL_NEAR: case OP_CALL_FAR: case OP_LEA:
            CALL(OPND_W(cursor,OPND_LEFT),mode);
            break;
        case OP_COPY_W:
            mode=FORM_ANY|FORM_SEGREG;
            CALL(OPND_W(cursor,OPND_LEFT),mode);
            break;
        case OP_CMP_B: case OP_CMP_W:
            if(OPND_W(cursor,OPND_LEFT)<OPND_W(cursor,OPND_RIGHT)) {
                mode=CALL(OPND_W(cursor,OPND_RIGHT),mode);
                if((flags&(unsigned int)OPF_STORES_LEFT)==0 || (COP_B(cursor,COP_FLAGS)&COPF_USED)==0)
                    CALL(OPND_W(cursor,OPND_LEFT),mode&~FORM_IMMEDIATE);
            } else {
                mode=CALL(OPND_W(cursor,OPND_LEFT),mode&~FORM_IMMEDIATE);
                if((flags&(unsigned int)OPF_STORES_LEFT)==0 || (COP_B(cursor,COP_FLAGS)&COPF_USED)==0)
                    CALL(OPND_W(cursor,OPND_RIGHT),mode);
            }
            break;
        case OP_MOV_W:
            mode=FORM_REGISTER|FORM_MEMORY|FORM_SEGREG;
        default:
            if((flags&(unsigned int)OPF_NO_RESULT) || (COP_B(cursor,COP_FLAGS)&COPF_ASSIGN)) {
                mode=CALL(OPND_W(cursor,OPND_LEFT),mode&~FORM_IMMEDIATE);
                if((flags&(unsigned int)OPF_STORES_LEFT)==0 || (COP_B(cursor,COP_FLAGS)&COPF_USED)==0)
                    CALL(OPND_W(cursor,OPND_RIGHT),mode);
            } else {
                CALL(OPND_W(cursor,OPND_RIGHT),mode);
                CALL(OPND_W(cursor,OPND_LEFT),0);
            }
        }
next:
        --count;
        cursor-=4;
    }
}
#undef INFO
#undef CALL


/* MARK_OPERAND_FOR_MODE: folds operand op 'node' into its parent if its form is allowed
   by 'forms' (FORM_ bits) and returns the forms left for the other operand. 'parent' is
   the low word of the parent's table flags (OPF_IMMEDIATE: it accepts an immediate), 'wanted'
   the parent's operand size; an operand of another size up to 3 is not folded. Stack
   slots (OP_STACK_SLOT), indirect accesses, memory variables and register variables are
   handled by op; the address of an auto or parameter (OP_VAR_ADDRESS) is never folded as
   an immediate. */
static unsigned int near pascal MARK_OPERAND_FOR_MODE(unsigned int node,unsigned int forms,
                                     unsigned int parent,int wanted)
{
    int size;
    register unsigned int entry;
    register unsigned int variable;
    if (!node) return FORM_ANY;
    entry = node*4;
    if (COP_B(entry,COP_OPCODE)==OP_STACK_SLOT) {
        if (forms&FORM_MEMORY) {
            COP_B(entry,COP_FLAGS)|=COPF_FOLDED;
            return FORM_REGISTER|FORM_IMMEDIATE;
        }
        return FORM_ANY;
    }
    size=CODE_OP_INFO_TABLE[COP_B(entry,COP_OPCODE)*OP_INFO_SIZE+4];
    if (wanted && size!=wanted && size<=3 && wanted<=3) return FORM_ANY;
    switch(COP_B(entry,COP_OPCODE)) {
    case OP_VAR_ADDRESS:
        variable = OPND_W(entry,OPND_VARIABLE);
        if (VAR_B(variable,VAR_SYMBOL_KIND)==SC_AUTO || VAR_B(variable,VAR_SYMBOL_KIND)==SC_PARAM) return FORM_ANY;
    case OP_CONST_B: case OP_CONST_W: case OP_VAR_SEGMENT:
        if ((forms&FORM_IMMEDIATE) && (parent&(unsigned int)OPF_IMMEDIATE)) {
            COP_B(entry,COP_FLAGS)|=COPF_FOLDED;
        }
        return FORM_ANY;
    case OP_REG_W:
        if (OPND_W(entry,OPND_REGISTER)>=REG_ES && OPND_W(entry,OPND_REGISTER)<=REG_SS) {
            if (forms&FORM_SEGREG) {
                COP_B(entry,COP_FLAGS)|=COPF_FOLDED;
            }
            return FORM_REGISTER|FORM_MEMORY;
        }
    case OP_REG_B:
        if (forms&FORM_REGISTER) {
            COP_B(entry,COP_FLAGS)|=COPF_FOLDED;
        }
        return FORM_ANY;
    case OP_MEM_B: case OP_MEM_W: case OP_MEM_W_2: case OP_MEM_FLT: case OP_MEM_DBL: case OP_MEM_LDBL: case OP_MEM_W_HIGH:
        if (forms&FORM_MEMORY) {
            COP_B(entry,COP_FLAGS)|=COPF_FOLDED;
            MARK_ADDRESS_REGISTERS(OPND_W(entry,OPND_LEFT));
            MARK_SEGMENT_REGISTER_OPERAND(OPND_W(entry,OPND_RIGHT));
            return (forms&(FORM_REGISTER|FORM_SEGREG))|FORM_IMMEDIATE;
        }
        break;
    case OP_VAR_B:
        variable = OPND_W(entry,OPND_VARIABLE);
        if (VAR_B(variable,VAR_FLAGS)&VARF_IN_REGISTER) {
            if (VAR_SC(variable,VAR_REGISTER)>7) return FORM_ANY;
            if (forms&FORM_REGISTER) {
                COP_B(entry,COP_FLAGS)|=COPF_FOLDED;
            }
            return FORM_ANY;
        }
        if (forms&FORM_MEMORY) {
            COP_B(entry,COP_FLAGS)|=COPF_FOLDED;
            return FORM_REGISTER|FORM_IMMEDIATE;
        }
        break;
    case OP_VAR_W: case OP_VAR_W_HIGH: case OP_VAR_FLT: case OP_VAR_DBL: case OP_VAR_LDBL:
        variable = OPND_W(entry,OPND_VARIABLE);
        if (VAR_B(variable,VAR_FLAGS)&VARF_IN_REGISTER) {
            if (VAR_SC(variable,VAR_REGISTER)>=REG_ES && VAR_SC(variable,VAR_REGISTER)<=REG_SS) {
                if (forms&FORM_SEGREG) {
                    COP_B(entry,COP_FLAGS)|=COPF_FOLDED;
                }
                return FORM_REGISTER|FORM_MEMORY;
            }
            if (forms&FORM_REGISTER) {
                COP_B(entry,COP_FLAGS)|=COPF_FOLDED;
            }
            return (forms&(FORM_REGISTER|FORM_SEGREG))|FORM_ANY;
        }
    case OP_STACK_SLOT:
        if (forms&FORM_MEMORY) {
            COP_B(entry,COP_FLAGS)|=COPF_FOLDED;
            return (forms&(FORM_REGISTER|FORM_SEGREG))|FORM_IMMEDIATE;
        }
    }
    return (forms&(FORM_REGISTER|FORM_SEGREG))|FORM_ANY;
}


/* NODE_REGISTER_NUMBER: the register of op record 'entry' when it is a register op
   (OP_REG_B, OP_REG_W) or the value of a register variable (OP_VAR_B, OP_VAR_W,
   OP_VAR_W_HIGH with VARF_IN_REGISTER); else 0, which is also AX's number, so a caller
   cannot tell AX from 'not in a register'. */
static unsigned int near pascal NODE_REGISTER_NUMBER(register unsigned int entry)
{
    if (*((unsigned char far *)MK_FP(CODE_OP_POOL_SEG, entry)) == OP_REG_W ||
        *((unsigned char far *)MK_FP(CODE_OP_POOL_SEG, entry)) == OP_REG_B)
        return *((unsigned int far *)MK_FP(CODE_OPERAND_POOL_SEG, entry));
    else if ((*((unsigned char far *)MK_FP(CODE_OP_POOL_SEG, entry)) == OP_VAR_W ||
        *((unsigned char far *)MK_FP(CODE_OP_POOL_SEG, entry)) == OP_VAR_W_HIGH ||
        *((unsigned char far *)MK_FP(CODE_OP_POOL_SEG, entry)) == OP_VAR_B) &&
        (*((unsigned char far *)MK_FP(VARIABLE_TABLE_SEG,
                *((unsigned int far *)MK_FP(CODE_OPERAND_POOL_SEG, entry)) + VAR_FLAGS)) & VARF_IN_REGISTER) != 0)
        return *((signed char far *)MK_FP(VARIABLE_TABLE_SEG,
            *((unsigned int far *)MK_FP(CODE_OPERAND_POOL_SEG, entry)) + VAR_REGISTER));
    else
        return 0;
}


/* HAS_CONSTANT_ADDRESS_PART: true when op record 'entry' can be the displacement of an
   address: a word constant (OP_CONST_W), a symbol segment (OP_VAR_SEGMENT) or the address
   of a variable that is not an auto or a parameter (OP_VAR_ADDRESS). */
static int near pascal HAS_CONSTANT_ADDRESS_PART(register unsigned int entry)
{
    if (*((unsigned char far *)MK_FP(CODE_OP_POOL_SEG, entry)) == OP_CONST_W ||
        *((unsigned char far *)MK_FP(CODE_OP_POOL_SEG, entry)) == OP_VAR_SEGMENT)
        return 1;
    else if (*((unsigned char far *)MK_FP(CODE_OP_POOL_SEG, entry)) == OP_VAR_ADDRESS) {
        if (*((unsigned char far *)MK_FP(VARIABLE_TABLE_SEG,
                *((unsigned int far *)MK_FP(CODE_OPERAND_POOL_SEG, entry)) + VAR_SYMBOL_KIND)) == SC_AUTO ||
            *((unsigned char far *)MK_FP(VARIABLE_TABLE_SEG,
                *((unsigned int far *)MK_FP(CODE_OPERAND_POOL_SEG, entry)) + VAR_SYMBOL_KIND)) == SC_PARAM)
            return 0;
        else
            return 1;
    } else
        return 0;
}


/* IS_FRAME_VARIABLE_NODE: true when op record 'entry' is the address (OP_VAR_ADDRESS) of
   an auto or parameter, i.e. BP plus a constant. */
static int near pascal IS_FRAME_VARIABLE_NODE(register unsigned int entry)
{
    if (*((unsigned char far *)MK_FP(CODE_OP_POOL_SEG, entry)) == OP_VAR_ADDRESS) {
        if (*((unsigned char far *)MK_FP(VARIABLE_TABLE_SEG,
                *((unsigned int far *)MK_FP(CODE_OPERAND_POOL_SEG, entry)) + VAR_SYMBOL_KIND)) == SC_AUTO ||
            *((unsigned char far *)MK_FP(VARIABLE_TABLE_SEG,
                *((unsigned int far *)MK_FP(CODE_OPERAND_POOL_SEG, entry)) + VAR_SYMBOL_KIND)) == SC_PARAM)
            return 1;
        else
            return 0;
    } else
        return 0;
}


/* MARK_SEGMENT_REGISTER_OPERAND: folds segment op 'op' (an op number, 0 none) when it is
   already in a segment register (ES, DS, CS, SS), so it becomes a segment override. */
static void near pascal MARK_SEGMENT_REGISTER_OPERAND(unsigned int op)
{
    register unsigned int index;
    if (!op)
        return;
    index = op << 2;
    if (NODE_REGISTER_NUMBER(index) >= REG_ES && NODE_REGISTER_NUMBER(index) <= REG_SS)
        *(unsigned char far *)MK_FP(CODE_OP_POOL_SEG, index + COP_FLAGS) |= COPF_FOLDED;
}


/* MARK_ADDRESS_REGISTERS: folds the parts of address op 'node' that the x86 addressing
   mode can hold: a register op or register variable in BX, SI, DI or BP, a constant or
   variable address, and for an addition (OP_ADD_W whose carry is not needed, so not
   COPF_PAIR_FIRST) one base register, one index register and a constant part. A frame
   variable address may join SI or DI (BP+SI/DI+offset); nothing is combined with a left
   operand in BX. Each folded op gets COPF_FOLDED. */
static void near pascal MARK_ADDRESS_REGISTERS(unsigned int node)
{
#ifdef TC101
    register unsigned int cursor,left;
    unsigned int right,variable,index;
#else
    register unsigned int cursor,right;
#endif
    cursor=node*4;
    if(COP_B(cursor,COP_FLAGS)&COPF_ASSIGN) return;
    switch((int)COP_B(cursor,COP_OPCODE)) {
    case OP_REG_W:
#if defined(TC101) && !defined(IDE)     /* 1.01 chooses the value with a conditional that is switched off, probably a disabled
                      feature; what it tested is not known, only that the first half was a constant 0 */
        switch(0 && variable ? 0 : OPND_W(cursor,OPND_REGISTER)) {
#else
        switch(OPND_W(cursor,OPND_REGISTER)) {
#endif
        case REG_BX: case REG_SI: case REG_DI: case REG_BP:
            COP_B(cursor,COP_FLAGS)|=COPF_FOLDED;
            COP_B(cursor,COP_REGISTER)=OPND_B(cursor,OPND_REGISTER);
        }
        break;
    case OP_VAR_W:
#ifdef TC101
        variable=OPND_W(cursor,OPND_VARIABLE);
        if((VAR_B(variable,VAR_FLAGS)&VARF_IN_REGISTER)==0) break;
        switch((int)*(signed char far *)MK_FP(VARIABLE_TABLE_SEG,variable+VAR_REGISTER)) {
#else
        right=OPND_W(cursor,OPND_VARIABLE);
        if((VAR_B(right,VAR_FLAGS)&VARF_IN_REGISTER)==0) break;
        switch((int)*(signed char far *)MK_FP(VARIABLE_TABLE_SEG,right+VAR_REGISTER)) {
#endif
        case REG_BX: case REG_SI: case REG_DI: case REG_BP:
            COP_B(cursor,COP_FLAGS)|=COPF_FOLDED;
        }
        break;
    case OP_CONST_W: case OP_VAR_ADDRESS:
        COP_B(cursor,COP_FLAGS)|=COPF_FOLDED;
        break;
    case OP_ADD_W: {
#ifndef TC101
        unsigned int left,index;
#endif
        if(COP_B(cursor,COP_FLAGS)&COPF_PAIR_FIRST) break;
        left=OPND_W(cursor,OPND_LEFT)*4;
        right=OPND_W(cursor,OPND_RIGHT)*4;
        if(HAS_CONSTANT_ADDRESS_PART(right)) {
            MARK_ADDRESS_REGISTERS(OPND_W(cursor,OPND_LEFT));
            COP_B(right,COP_FLAGS)|=COPF_FOLDED;
            COP_B(cursor,COP_FLAGS)|=COPF_FOLDED;
            break;
        }
        if(HAS_CONSTANT_ADDRESS_PART(left)) {
            MARK_ADDRESS_REGISTERS(OPND_W(cursor,OPND_RIGHT));
            COP_B(left,COP_FLAGS)|=COPF_FOLDED;
            COP_B(cursor,COP_FLAGS)|=COPF_FOLDED;
            return;
        }
        switch(NODE_REGISTER_NUMBER(left)) {
        case REG_SI: case REG_DI:
            if(IS_FRAME_VARIABLE_NODE(right)) {
                COP_B(right,COP_FLAGS)|=COPF_FOLDED;
            }
            COP_B(left,COP_FLAGS)|=COPF_FOLDED;
            COP_B(cursor,COP_FLAGS)|=COPF_FOLDED;
            return;
#ifdef TC101       /* 1.01 treats BX like BP here */
        case REG_BX: case REG_BP:
#else
        case REG_BX:
            return;
        case REG_BP:
#endif
            index=NODE_REGISTER_NUMBER(right);
            if(index==REG_SI || index==REG_DI) {
#ifdef TC101
                COP_B(right,COP_FLAGS)|=COPF_FOLDED;
                COP_B(left,COP_FLAGS)|=COPF_FOLDED;
                COP_B(cursor,COP_FLAGS)|=COPF_FOLDED;
                return;
            }
            COP_B(left,COP_FLAGS)|=COPF_FOLDED;
            COP_B(cursor,COP_FLAGS)|=COPF_FOLDED;
            return;
        }
#else
                COP_B(right,COP_FLAGS)|=COPF_FOLDED;
            }
            COP_B(left,COP_FLAGS)|=COPF_FOLDED;
            COP_B(cursor,COP_FLAGS)|=COPF_FOLDED;
            return;
        }
#endif
        switch(NODE_REGISTER_NUMBER(right)) {
        case REG_SI: case REG_DI:
            if(IS_FRAME_VARIABLE_NODE(left)) {
                COP_B(left,COP_FLAGS)|=COPF_FOLDED;
            }
        case REG_BX: case REG_BP:
            COP_B(right,COP_FLAGS)|=COPF_FOLDED;
            COP_B(cursor,COP_FLAGS)|=COPF_FOLDED;
            break;
        }
    }
    }
}
