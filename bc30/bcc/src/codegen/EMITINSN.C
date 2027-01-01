/* in BCC: 60 at 0000 */
/* in the IDE: 141 at 0000 */
/* opts in the IDE: -K -b- */
/* EMITINSN.C: every instruction that the back end makes goes through here. A function for each form of operands fills
   FIRST_OPERAND and SECOND_OPERAND; EMIT_IMPROVED then makes the last small improvements and hands the instruction to
   EMIT_INSTRUCTION, which writes it as code or as text. */
#include "CODE.H"
#include "OPERAND.H"
#include "OPTIONS.H"

struct Operand THIRD_ASM_OPERAND, SECOND_OPERAND, FIRST_OPERAND, DEFERRED_OPERAND;

/* the opposite jump, by JUMP_... */
int INVERTED_JUMPS[] = {
    JUMP_JMP, JUMP_NONE, JUMP_JGE, JUMP_JLE, JUMP_JAE, JUMP_JBE, JUMP_JG, JUMP_JL, JUMP_JA, JUMP_JB, JUMP_JNE, JUMP_JE,
    JUMP_JNC, JUMP_JC, JUMP_JNO, JUMP_JO, JUMP_JNS, JUMP_JS, JUMP_JNP, JUMP_JP
};

static void near pascal EMIT_IMPROVED(int insn);
static void near pascal EMIT_PENDING_FWAIT(int insn);
static void near pascal MAKE_OPERAND(struct Operand near *operand, unsigned op);
static void near pascal KNOW_REGISTER(unsigned op);
static void near pascal ADD_TO_ADDRESS(struct Operand near *operand, unsigned op);
static void near pascal SET_SEGMENT(struct Operand near *operand, byte reg);

/* an operand in the frame: [BP+value] */
#define FRAME_OPERAND(operand, offset) \
    RTL_MEMSET(&operand, 0, sizeof operand); \
    operand.kind = OPK_MEMORY; \
    operand.base = REG_BP; \
    operand.index = REG_NONE; \
    operand.segment = REG_NONE; \
    operand.value = offset
#define REGISTER_OPERAND(operand, reg) \
    operand.kind = OPK_REGISTER; \
    operand.base = reg
#define CONSTANT_OPERAND(operand, number) \
    operand.kind = OPK_IMMEDIATE; \
    operand.value = number

void far pascal EMIT_INSN_NO_OPERANDS(int insn)
{
    FIRST_OPERAND.kind = OPK_NONE;
    SECOND_OPERAND.kind = OPK_NONE;
    EMIT_IMPROVED(insn);
}

/* [BP+offset], reg */
void far pascal EMIT_INSN_STACK_REG(int insn, int offset, byte reg)
{
    RTL_MEMSET(&SECOND_OPERAND, 0, sizeof SECOND_OPERAND);
    FIRST_OPERAND.index = REG_NONE;
    FIRST_OPERAND.segment = REG_NONE;
    FIRST_OPERAND.kind = OPK_MEMORY;
    FIRST_OPERAND.base = REG_BP;
    FIRST_OPERAND.value = offset;
    REGISTER_OPERAND(SECOND_OPERAND, reg);
    EMIT_IMPROVED(insn);
}

/* reg, [BP+offset] */
void far pascal EMIT_INSN_REG_STACK(int insn, byte reg, int offset)
{
    RTL_MEMSET(&SECOND_OPERAND, 0, sizeof SECOND_OPERAND);
    SECOND_OPERAND.index = REG_NONE;
    SECOND_OPERAND.segment = REG_NONE;
    SECOND_OPERAND.kind = OPK_MEMORY;
    SECOND_OPERAND.base = REG_BP;
    SECOND_OPERAND.value = offset;
    REGISTER_OPERAND(FIRST_OPERAND, reg);
    EMIT_IMPROVED(insn);
}

/* a variable, in its register or in the frame, and reg (NO_REGISTER for no second operand) */
void far pascal EMIT_INSN_VARIABLE_REG(int insn, register unsigned variable, signed char reg)
{
    if (VARIABLE(variable, flags) & VARF_IN_REGISTER) {
        REGISTER_OPERAND(FIRST_OPERAND, VARIABLE(variable, register_));
    } else {
        FRAME_OPERAND(FIRST_OPERAND, VARIABLE(variable, offset));
    }
    if (reg != NO_REGISTER) {
        REGISTER_OPERAND(SECOND_OPERAND, reg);
    } else
        SECOND_OPERAND.kind = OPK_NONE;
    EMIT_IMPROVED(insn);
}

void far pascal EMIT_INSN_REG(int insn, byte reg)
{
    REGISTER_OPERAND(FIRST_OPERAND, reg);
    SECOND_OPERAND.kind = OPK_NONE;
    EMIT_IMPROVED(insn);
}

/* the operand is the value of an operation */
void far pascal EMIT_INSN_NODE(int insn, unsigned op)
{
    MAKE_OPERAND(&FIRST_OPERAND, op);
    SECOND_OPERAND.kind = OPK_NONE;
    EMIT_IMPROVED(insn);
}

/* between two registers. A segment register cannot be moved to another one: that is a PUSH and a POP. */
void far pascal EMIT_INSN_REG_REG(int insn, signed char to, signed char from)
{
    if (to >= REG_ES && from >= REG_ES) {
        if (to != from) {
            EMIT_INSN_REG(OP_PUSH_W, from);
            EMIT_INSN_REG(OP_POP, to);
        }
        return;
    }
    REGISTER_OPERAND(FIRST_OPERAND, to);
    REGISTER_OPERAND(SECOND_OPERAND, from);
    EMIT_IMPROVED(insn);
}

void far pascal EMIT_INSN_REG_NODE(enum Opcode insn, byte reg, unsigned op)
{
    REGISTER_OPERAND(FIRST_OPERAND, reg);
    MAKE_OPERAND(&SECOND_OPERAND, op);
    if (SECOND_OPERAND.kind == OPK_REGISTER)
        EMIT_INSN_REG_REG(insn, FIRST_OPERAND.base, SECOND_OPERAND.base);
    else
        EMIT_IMPROVED(insn);
}

void far pascal EMIT_INSN_REG_IMM(int insn, byte reg, int number)
{
    REGISTER_OPERAND(FIRST_OPERAND, reg);
    CONSTANT_OPERAND(SECOND_OPERAND, number);
    EMIT_IMPROVED(insn);
}

void far pascal EMIT_INSN_NODE_REG(int insn, unsigned op, byte reg)
{
    MAKE_OPERAND(&FIRST_OPERAND, op);
    REGISTER_OPERAND(SECOND_OPERAND, reg);
    EMIT_IMPROVED(insn);
}

void far pascal EMIT_INSN_NODE_NODE(int insn, unsigned left, unsigned right)
{
    MAKE_OPERAND(&FIRST_OPERAND, left);
    MAKE_OPERAND(&SECOND_OPERAND, right);
    EMIT_IMPROVED(insn);
}

void far pascal EMIT_INSN_NODE_IMM(int insn, unsigned op, int number)
{
    MAKE_OPERAND(&FIRST_OPERAND, op);
    CONSTANT_OPERAND(SECOND_OPERAND, number);
    EMIT_IMPROVED(insn);
}

/* IMUL reg,op,number */
void far pascal EMIT_INSN_REG_NODE_IMM(int insn, byte reg, unsigned op, int number)
{
    MAKE_OPERAND(&FIRST_OPERAND, op);
    CONSTANT_OPERAND(SECOND_OPERAND, number);
    REGISTER_OPERAND(THIRD_ASM_OPERAND, reg);
    EMIT_IMPROVED(insn);
}

/* a variable in the frame */
void far pascal EMIT_INSN_LOCAL(int insn, register unsigned variable)
{
    FRAME_OPERAND(FIRST_OPERAND, VARIABLE(variable, offset));
    SECOND_OPERAND.kind = OPK_NONE;
    EMIT_IMPROVED(insn);
}

/* Two instructions wait for the next one:
   - MOV ES,memory. With MOV reg,[the word before it] it becomes LES reg.
   - FWAIT, which is often not needed.
   The others become shorter where they can: CMP reg,0 is OR reg,reg; MOV reg,0 is XOR reg,reg; ADD and SUB of 1 are INC and DEC. */
static void near pascal EMIT_IMPROVED(int insn)
{
    struct Operand saved[3];

    if (ES_LOAD_DEFERRED) {
        if (insn == OP_MOV_W && FIRST_OPERAND.base != REG_DS && FIRST_OPERAND.base != REG_ES &&
            FIRST_OPERAND.base != REG_CS && FIRST_OPERAND.base != REG_SS &&
            DEFERRED_OPERAND.base == SECOND_OPERAND.base && DEFERRED_OPERAND.index == SECOND_OPERAND.index &&
            DEFERRED_OPERAND.segment == SECOND_OPERAND.segment && DEFERRED_OPERAND.symbol == SECOND_OPERAND.symbol &&
            SECOND_OPERAND.value + 2 == DEFERRED_OPERAND.value)
            insn = OP_LES;
        else {
            RTL_MEMMOVE(saved, &FIRST_OPERAND, sizeof saved);
            FIRST_OPERAND.kind = OPK_REGISTER;
            FIRST_OPERAND.base = REG_ES;
            SECOND_OPERAND = DEFERRED_OPERAND;
            EMIT_INSTRUCTION(OP_MOV_W);
            RTL_MEMMOVE(&FIRST_OPERAND, saved, sizeof saved);
        }
        ES_LOAD_DEFERRED = 0;
    }
    switch (insn) {
    case OP_SHL_B:
    case OP_SHL_W:
    case OP_SHR_B:
    case OP_SHR_W:
    case OP_SAR_B:
    case OP_SAR_W:
    case OP_RCR_W:
    case OP_RCL_W:
        break;
    case OP_FWAIT:
        FWAIT_PENDING = 1;
        return;
    case OP_CMP_B:
    case OP_CMP_W:
        if (FIRST_OPERAND.kind == OPK_REGISTER && SECOND_OPERAND.kind == OPK_IMMEDIATE && SECOND_OPERAND.value == 0) {
            insn += OP_OR_B - OP_CMP_B;
            SECOND_OPERAND.kind = OPK_REGISTER;
            SECOND_OPERAND.base = FIRST_OPERAND.base;
        }
        break;
    case OP_PUSH_B:
        insn = OP_PUSH_W;
        break;
    case OP_COPY_W:
    case OP_COPY_W_SAME:
    case OP_MOV_W:
        if (FIRST_OPERAND.kind == OPK_REGISTER && FIRST_OPERAND.base == REG_ES && SECOND_OPERAND.kind == OPK_MEMORY) {
            DEFERRED_OPERAND = SECOND_OPERAND;
            ES_LOAD_DEFERRED = 1;
            return;
        }
        if (FIRST_OPERAND.kind == OPK_REGISTER && SECOND_OPERAND.kind == OPK_IMMEDIATE && SECOND_OPERAND.value == 0) {
            insn = OP_XOR_W;
            SECOND_OPERAND.kind = OPK_REGISTER;
            SECOND_OPERAND.base = FIRST_OPERAND.base;
            break;
        }
        /* and on */
    case OP_COPY_B:
    case OP_MOV_B:
        if (FIRST_OPERAND.kind == OPK_REGISTER && SECOND_OPERAND.kind == OPK_REGISTER) {
            if (FIRST_OPERAND.base == SECOND_OPERAND.base)
                return;
            if (insn == OP_MOV_W || insn == OP_COPY_W)
                break;
            if (SECOND_OPERAND.base > 7) {          /* SI and so on have no bytes */
                insn = OP_MOV_W;
                /* match: does nothing; 2.0 has it, too */
                FIRST_OPERAND.base = FIRST_OPERAND.base;
            }
        }
        break;
    case OP_ADD_B:
    case OP_ADD_W:
        if (SECOND_OPERAND.kind == OPK_IMMEDIATE)
            if (SECOND_OPERAND.value == 1) {
                SECOND_OPERAND.kind = OPK_NONE;
                insn += OP_INC_B - OP_ADD_B;
            } else if (SECOND_OPERAND.value == 0 && !(OP_FLAGS(CURRENT_OPERATION * 2) & COPF_KEPT))
                return;
            else if (SECOND_OPERAND.value == -1) {
                SECOND_OPERAND.kind = OPK_NONE;
                insn += OP_DEC_B - OP_ADD_B;
            }
        break;
    case OP_SUB_B:
    case OP_SUB_W:
        if (SECOND_OPERAND.kind == OPK_IMMEDIATE)
            if (SECOND_OPERAND.value == 1) {
                SECOND_OPERAND.kind = OPK_NONE;
                insn += OP_DEC_B - OP_SUB_B;
            } else if (SECOND_OPERAND.value == 0 && !(OP_FLAGS(CURRENT_OPERATION * 2) & COPF_KEPT))
                return;
            else if (SECOND_OPERAND.value == -1) {
                SECOND_OPERAND.kind = OPK_NONE;
                insn += OP_INC_B - OP_SUB_B;
            }
        break;
    case OP_ARGS_DROPPED:
    case OP_SWITCH_TABLE + 1:
        return;
    }
    EMIT_PENDING_FWAIT(insn);
    EMIT_INSTRUCTION(insn);
}

/* An FWAIT that waits is written when this instruction reaches memory or leaves the function, unless it is one of the 8087, which
   waits by itself. Others leave it waiting. */
static void near pascal EMIT_PENDING_FWAIT(int insn)
{
    struct Operation near *known;
    int first_kind, second_kind;

    if (!FWAIT_PENDING)
        return;
    known = &OPERATIONS[insn];
    if (FIRST_OPERAND.kind == OPK_MEMORY || SECOND_OPERAND.kind == OPK_MEMORY || insn == OP_LEAVE || insn == OP_POP ||
        insn == OP_IRET || insn == OP_RET || insn == OP_RETF ||
        FIRST_OPERAND.kind == OPK_REGISTER && FIRST_OPERAND.base == REG_SP) {
        if (!(known->flags & OPF_FPU)) {
            first_kind = FIRST_OPERAND.kind;
            second_kind = SECOND_OPERAND.kind;
            FIRST_OPERAND.kind = OPK_NONE;
            SECOND_OPERAND.kind = OPK_NONE;
            EMIT_INSTRUCTION(OP_FWAIT);
            FIRST_OPERAND.kind = first_kind;
            SECOND_OPERAND.kind = second_kind;
        }
        FWAIT_PENDING = 0;
    }
}

/* the instruction that comes next uses a variable in a register: its lifetime reaches to there, or begins there */
static void near pascal EXTEND_LIFETIME(register unsigned variable)
{
    register unsigned lifetime;

    for (lifetime = 0; lifetime < REGISTER_DATA.used; lifetime += sizeof(struct LiveRange))
        if (LIVE_RANGE(lifetime, variable) == variable) {
            LIVE_RANGE(lifetime, last) = 0xFFFF;
            return;
        }
    lifetime = TABLE_EXTEND(&REGISTER_DATA, sizeof(struct LiveRange));
    LIVE_RANGE(lifetime, variable) = variable;
    LIVE_RANGE(lifetime, first) = 0xFFFF;
    LIVE_RANGE(lifetime, last) = 0;
}

/* the value of a constant; the high word is lost, as in NEW_CONSTANT_OPERATION */
#define CONSTANT_OF(op) (LEFT(op) + (RIGHT(op) << 16))

/* the operand for the value of an operation */
static void near pascal MAKE_OPERAND(struct Operand near *operand, unsigned number)
{
    unsigned op, segment, variable, before;

    RTL_MEMSET(operand, 0, sizeof(struct Operand));
    operand->segment = REG_NONE;
    operand->base = REG_NONE;
    operand->index = REG_NONE;
again:
    op = number * 2;
    if (OP_REG(op) != REG_NONE) {
        operand->kind = OPK_REGISTER;
        operand->base = OP_REG(op);
        return;
    }
    switch (OPCODE(op)) {
    case OP_REG_B:
    case OP_REG_W:
        operand->kind = OPK_REGISTER;
        operand->base = LEFT(op);
        return;
    case OP_AT_SP - 1:
        operand->value = CONSTANT_OF(op) - LOCALS_SIZE - PUSHED_REGISTERS_SIZE;
        operand->base = REG_BP;
        break;
    case OP_VAR_ADDRESS:
    case OP_DW_OFFSET:
        operand->kind = OPK_OFFSET;
        operand->value = RIGHT(op);
        if (VARIABLE(LEFT(op), storage) == SC_AUTO || VARIABLE(LEFT(op), storage) == SC_PARAM) {
            operand->base = REG_BP;
            operand->value = operand->value + VARIABLE(LEFT(op), offset);
            break;
        } else
            operand->symbol = VARIABLE(LEFT(op), symbol);
        return;
    case OP_VAR_SEGMENT:
    case OP_DW_SEGMENT:
        operand->kind = OPK_SEGMENT;
        operand->symbol = VARIABLE(LEFT(op), symbol);
        return;
    case OP_VAR_B:
    case OP_VAR_W:
    case OP_VAR_W_HIGH:
    case OP_VAR_FLT:
    case OP_VAR_DBL:
    case OP_VAR_LDBL:
    case OP_CALL_NEAR:
    case OP_CALL_FAR:
        variable = LEFT(op);
        if (VARIABLE(variable, storage) == SC_AUTO || VARIABLE(variable, storage) == SC_PARAM ||
            VARIABLE(variable, storage) == SC_BLOCK_STATIC) {
            if (VARIABLE(variable, flags) & VARF_IN_REGISTER) {
                if (OPTION_DEBUG)
                    EXTEND_LIFETIME(variable);
#ifndef IDE
                if (THIS_IN_REGISTER && variable == THIS_VARIABLE &&
                    (OPCODE(op) == OP_VAR_W_HIGH || OPCODE(op) == OP_VAR_W && RIGHT(op) == 2)) {
                    /* the segment of this is DS */
                    if (OP_FLAGS(op) & (COPF_FOLDED | COPF_WRITTEN) && (OPCODE(op) != OP_VAR_W || RIGHT(op) != 2)) {
                        operand->value = RIGHT(op) + VARIABLE(variable, offset);
                        operand->base = REG_BP;
                        break;
                    }
                    operand->base = REG_DS;
                } else
#endif
                    operand->base = VARIABLE(variable, register_);
                operand->kind = OPK_REGISTER;
                if (OPERATIONS[OPCODE(op)].flags & OPF_FPU || operand->base >= 16)
                    operand->base = (OP_REG_CLASS(op) & 0x3F) + operand->base + 0xF0;
                return;
            }
            if (VARIABLE(variable, storage) != SC_BLOCK_STATIC) {
                operand->value = RIGHT(op) + VARIABLE(variable, offset);
                operand->base = REG_BP;
            } else {
                operand->symbol = VARIABLE(LEFT(op), symbol);
                operand->value = RIGHT(op);
            }
        } else {
            operand->symbol = VARIABLE(LEFT(op), symbol);
            operand->value = RIGHT(op);
        }
        break;
    case OP_VARARGS:
        operand->value = PARAMS_SIZE + PARAMS_OFFSET;
        operand->base = REG_BP;
        break;
    case OP_MEM_HIGH:
    case OP_MEM_HIGH_DS:
        if (OP_FLAGS(op) & COPF_DONE) {
            number = RIGHT(op);
            goto again;
        }
        /* and on */
    case OP_MEM_B:
    case OP_MEM_W:
    case OP_MEM_W_2:
    case OP_MEM_FLT:
    case OP_MEM_DBL:
    case OP_MEM_LDBL:
    case OP_MEM_LOW:
    case OP_MEM_LOW_DS:
        ADD_TO_ADDRESS(operand, LEFT(op));
        before = op + -2;
        if (OPCODE(op) == OP_MEM_LOW)
            before -= 2;
        if (OPCODE(before) == OP_CONST_W && OP_FLAGS(before) & COPF_DEAD)       /* a displacement */
            operand->value += CONSTANT_OF(before);
        if (OPCODE(op) == OP_MEM_HIGH)
            operand->value += 2;
        if (RIGHT(op)) {
            segment = RIGHT(op) * 2;
            KNOW_REGISTER(segment);
            if (!THIS_IN_REGISTER || (OPERATIONS[OPCODE(segment)].flags & (OPF_VARIABLE | OPF_CALL)) != OPF_VARIABLE ||
                LEFT(segment) != THIS_VARIABLE)
                SET_SEGMENT(operand, OP_REG(segment));
        }
        /* a segment that the address has anyway */
        if (operand->segment == REG_DS) {
            if (operand->base != REG_BP)
                operand->segment = REG_NONE;
        } else if (operand->segment == REG_SS && operand->base == REG_BP)
            operand->segment = REG_NONE;
        break;
    case OP_CONST_B:
    case OP_CONST_W:
    case OP_CONST_D:
        operand->kind = OPK_IMMEDIATE;
        operand->value = CONSTANT_OF(op);
        return;
    }
    operand->kind = OPK_MEMORY;
}

/* an operation whose value is that of a register has this register */
static void near pascal KNOW_REGISTER(register unsigned op)
{
    if (OP_REG(op) != REG_NONE)
        return;
    if (OPCODE(op) == OP_REG_W)
        OP_REG(op) = LEFT(op);
    else if (OPCODE(op) == OP_VAR_W || OPCODE(op) == OP_VAR_W_HIGH)
        if (VARIABLE(LEFT(op), flags) & VARF_IN_REGISTER)
            OP_REG(op) = VARIABLE(LEFT(op), register_);
}

/* adds an operation that computes an address: registers, constants, a variable, and sums of these */
static void near pascal ADD_TO_ADDRESS(struct Operand near *operand, unsigned number)
{
    unsigned op = number * 2;

    KNOW_REGISTER(op);
    if (OP_REG(op) != REG_NONE) {
        if (OP_REG(op) == REG_BP)
            operand->base = OP_REG(op);
        else if (OP_REG(op) == REG_BX)
            operand->base = OP_REG(op);
        else if (OP_REG(op) == REG_SI)
            operand->index = OP_REG(op);
        else if (OP_REG(op) == REG_DI)
            operand->index = OP_REG(op);
        return;
    }
    switch (OPCODE(op)) {
    case OP_CONST_B:
    case OP_CONST_W:
    case OP_CONST_D:
        operand->value += CONSTANT_OF(op);
        break;
    case OP_VAR_ADDRESS:
        operand->value += RIGHT(op);
        if (VARIABLE(LEFT(op), storage) == SC_AUTO || VARIABLE(LEFT(op), storage) == SC_PARAM) {
            operand->base = REG_BP;
            operand->value = operand->value + VARIABLE(LEFT(op), offset);
        } else
            operand->symbol = VARIABLE(LEFT(op), symbol);
        break;
    case OP_ADD_W:
        ADD_TO_ADDRESS(operand, LEFT(op));
        ADD_TO_ADDRESS(operand, RIGHT(op));
        break;
    }
}

static void near pascal SET_SEGMENT(register struct Operand near *operand, byte reg)
{
    operand->segment = reg;
}

/* the opposite of a jump */
int far pascal INVERTED_JUMP(int jump)
{
    return INVERTED_JUMPS[jump];
}
