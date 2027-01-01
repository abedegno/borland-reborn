/* in BCC: 58 at 0000 */
/* in the IDE: 139 at 0000 */
/* opts in the IDE: -K -b- */
/* CODEPASS.C: passes over the operations of a function before they get registers, and the sets of registers that there are */
#include "CODE.H"
#include "OPTIONS.H"
#include "SYMCLASS.H"

/* the registers for the parameters of a _fastcall function, in the order in which they are given out */
static int WORD_PARAM_REGISTERS[3] = { REG_AX, REG_DX, REG_BX };
static int POINTER_PARAM_REGISTERS[3] = { REG_BX, REG_AX, REG_DX };

unsigned PARAMETER_REGISTERS, RESULT_REGISTERS;

#define GIVE_REGISTER(registers) \
    for (i = 0; i < 3; i++) \
        if (!(used & 1 << registers[i])) { \
            VARIABLE(variable, preferred_register) = registers[i]; \
            used |= 1 << VARIABLE(variable, preferred_register); \
            break; \
        }

/* a _fastcall function: the registers that its parameters come in and its result goes out in */
void far pascal CHOOSE_FASTCALL_REGISTERS(void)
{
    int i = 0;
    unsigned used = 0;
    unsigned variable;

    for (variable = 2; variable < VARIABLES.used; variable += sizeof(struct Variable)) {
        if (VARIABLE(variable, storage) != SC_PARAM)
            continue;
        switch (VARIABLE(variable, kind)) {
        case TK_CHAR: case TK_UCHAR: case TK_SHORT: case TK_USHORT: case TK_INT: case TK_UINT:
        case TK_SEG_PTR: case TK_ENUM:
            if (VARIABLE(variable, flags) & 1)
                continue;
            GIVE_REGISTER(WORD_PARAM_REGISTERS)
            break;
        case TK_NEAR_PTR:
            if (VARIABLE(variable, flags) & 1)
                continue;
            GIVE_REGISTER(POINTER_PARAM_REGISTERS)
            break;
        case TK_LONG: case TK_ULONG:
            if (used & REGS_DX_AX)
                continue;
            used |= REGS_DX_AX;
            VARIABLE(variable, preferred_register) = REG_DX;
            ((struct Variable far *) MK_FP(VARIABLES.segment, variable))[1].preferred_register = REG_AX;    /* its second word */
            break;
        }
    }
    PARAMETER_REGISTERS |= used;
    switch (KIND_OF_TYPE(CODE_FUNCTION.result)) {
    case TK_STRUCT: {
        unsigned size = TYPE_SIZE(CODE_FUNCTION.result);

        if (size <= 2)
            RESULT_REGISTERS |= 1 << REG_AX;
        else
            RESULT_REGISTERS |= REGS_DX_AX;
        return;
    }
    case TK_CHAR: case TK_UCHAR: case TK_SHORT: case TK_USHORT: case TK_INT: case TK_UINT:
    case TK_NEAR_PTR: case TK_SEG_PTR: case TK_ENUM:
        RESULT_REGISTERS |= 1 << REG_AX;
        return;
    case TK_LONG: case TK_ULONG: case TK_FAR_PTR: case TK_HUGE_PTR:
        RESULT_REGISTERS |= REGS_DX_AX;
    }
}

static void near pascal SIMPLIFY_BLOCK_CONSTANTS(unsigned block);

/* takes out AND, OR and XOR with 0, and AND and OR with FFFFh */
void far pascal SIMPLIFY_CONSTANT_OPERATIONS(void)
{
    register unsigned block = CODE_FUNCTION.first_block;

    while (block) {
        switch (BLOCK(block, kind)) {
        case BLOCK_CODE:
        case BLOCK_SWITCH:
            SIMPLIFY_BLOCK_CONSTANTS(block);
        }
        block = BLOCK(block, next);
    }
}

#define IS_CALL(op)     (OPCODE(op) >= OP_CALL_NEAR_PTR && OPCODE(op) <= OP_CALL_FAR)
#define IS_MEMORY(op)   (OPCODE(op) >= OP_MEM_B && OPCODE(op) <= OP_MEM_HIGH)
#define IS_CONSTANT(op) (OPCODE(op) == OP_CONST_W || OPCODE(op) == OP_CONST_B)
/* an int: the high word is lost in the shift (only read in the code) */
#define INT_VALUE(op)   (LEFT(op) + (RIGHT(op) << 16))

/* 'op' becomes the constant 'value' of the operand 'constant'; the other operand has one use less */
#define MAKE_CONSTANT(op, constant, other, value) \
    OP_FLAGS(constant) |= COPF_DEAD; \
    OP_FLAGS(other) &= ~COPF_USED; \
    OPCODE(op) = OPCODE(constant); \
    LEFT(op) = value; \
    RIGHT(op) = 0

/* 'op' becomes its operand 'from'; both operands go */
#define MAKE_COPY(op, from) \
    byte flags = OP_FLAGS(op); \
    \
    OPCODE(op) = OPCODE(from); \
    OP_FLAGS(op) = OP_FLAGS(from); \
    OP_REGISTER(op) = OP_REGISTER(from); \
    LEFT(op) = LEFT(from); \
    RIGHT(op) = RIGHT(from); \
    OP_FLAGS(right) |= COPF_DEAD; \
    OP_FLAGS(left) |= COPF_DEAD; \
    if (flags & COPF_USED) \
        OP_FLAGS(op) |= COPF_USED; \
    else \
        OP_FLAGS(op) &= ~COPF_USED

static void near pascal SIMPLIFY_BLOCK_CONSTANTS(unsigned block)
{
    unsigned count, number;
    register unsigned op, left;
    unsigned right;
    int value;

    count = BLOCK(block, count);
    number = BLOCK(block, first) + count - 1;
    op = number * 2;
    for (; count; count--, op -= 2) {
        if (OP_FLAGS(op) & (COPF_DEAD | COPF_ASSIGN))
            continue;
        if (!(OP_FLAGS(op) & COPF_USED))
            continue;
        switch (OPCODE(op)) {
        case OP_VARARGS:
            CODEGEN_FLAGS |= CGF_USES_VARARGS;
            break;
        case OP_AND_B:
        case OP_AND_W:
            if (count <= 1)
                break;
            right = RIGHT(op) * 2;
            left = LEFT(op) * 2;
            if (IS_CALL(left))
                break;
            if (IS_CALL(right))
                break;
            if (IS_CONSTANT(right)) {
                value = INT_VALUE(right);
                if (!value) {
                    MAKE_CONSTANT(op, right, left, 0);
                } else if (value == -1 && !IS_MEMORY(left) && !(OP_FLAGS(left) & (COPF_PAIR_FIRST | COPF_PAIR_SECOND))) {
                    MAKE_COPY(op, left);
                }
            } else if (IS_CONSTANT(right)) {    /* left is meant: as it is, this is never true (only read in the code) */
                value = INT_VALUE(left);
                if (!value) {
                    MAKE_CONSTANT(op, left, right, 0);
                } else if (value == -1 && !IS_MEMORY(left) && !(OP_FLAGS(left) & (COPF_PAIR_FIRST | COPF_PAIR_SECOND))) {
                    MAKE_COPY(op, right);
                }
            }
            break;
        case OP_OR_B:
        case OP_OR_W:
        case OP_XOR_B:
        case OP_XOR_W:
            if (count <= 1)
                break;
            right = RIGHT(op) * 2;
            left = LEFT(op) * 2;
            if (IS_CALL(left))
                break;
            if (IS_CALL(right))
                break;
            if (IS_CONSTANT(right)) {
                value = INT_VALUE(right);
                if (!value && !IS_MEMORY(left)) {
                    MAKE_COPY(op, left);
                } else if (value == -1 && (OPCODE(op) == OP_OR_W || OPCODE(op) == OP_OR_B)) {
                    MAKE_CONSTANT(op, right, left, -1);
                }
            } else if (IS_CONSTANT(left)) {
                value = INT_VALUE(left);
                if (!value && !IS_MEMORY(right)) {
                    MAKE_COPY(op, right);
                } else if (value == -1 && (OPCODE(op) == OP_OR_W || OPCODE(op) == OP_OR_B)) {
                    MAKE_CONSTANT(op, left, right, -1);
                }
            }
            break;
        }
    }
}

/* the registers that no variable has yet */
unsigned far pascal FREE_REGISTER_MASK(void)
{
    USED_REGISTERS |= (USED_REGISTERS & REGS_HIGH_BYTES) >> 1;
    USED_REGISTERS |= ~REGS_ANY;
    return REGS_ANY & ~USED_REGISTERS;
}

/* the registers that the variables of a scope leave */
unsigned far pascal BLOCK_FREE_REGISTERS(register unsigned block)
{
#ifdef IDE
    return REGS_ANY & ~BLOCK_EXTRA(block, used_registers);
#else
    unsigned registers = REGS_ANY & ~BLOCK_EXTRA(block, used_registers);

    if (THIS_IN_REGISTER)
        registers |= REGS_DS;
    return registers;
#endif
}

int far pascal ALLOCATABLE_REGISTERS_MASK(void)
{
    return REGS_ANY;
}

int far pascal BYTE_REGISTERS_MASK(void)
{
    return REGS_GENERAL;
}

/* the register class that has only this register in it */
int far pascal REGISTER_HINT_CODE(signed char reg, unsigned size)
{
    if (size == 1)
        return reg + 1;
    else
        return reg + 9;
}

/* the class of a register variable of this size, for an operation of the class 'register_class' */
int far pascal REGISTER_CLASS_FOR_SIZE(int size, register int register_class)
{
    if (size > 1)
        return 11;
    else if (CLASS_IS_WORD[register_class])
        return 9;
    else
        return 1;
}

/* the registers of OP_FROM_AX to OP_FROM_ES */
static char FROM_REGISTERS[] = { REG_AX, REG_DX, REG_CX, REG_BX, REG_DI, REG_ES };

/* whether an operation needs some of these registers */
int far pascal USES_REGISTERS(unsigned registers, unsigned operation)
{
    register unsigned op = operation * 2;
    if (OPCODE(op) >= OP_FROM_AX && OPCODE(op) <= OP_FROM_ES) {
        char reg = FROM_REGISTERS[OPCODE(op) - OP_FROM_AX];

        return !(1 << reg & registers);
    }
    if (IS_MEMORY(op) && OP_FLAGS(op) & COPF_FOLDED && registers & (REGS_SI_DI | 1 << REG_BX))
        return 1;
    if (IS_CALL(op) && registers)
        return 1;
    return 0;
}

/* a copy, or the first half of a far pointer or long that is read through a pointer and becomes one LES or LDS */
int far pascal IS_COPY_OR_LONG_MEM_PAIR(register unsigned op)
{
    if (OPCODE(op) == OP_COPY_W || OPCODE(op) == OP_COPY_B)
        return !(OP_FLAGS(op) & COPF_DEAD);
    if (OPCODE(op) != OP_MEM_HIGH && OPCODE(op) != OP_MEM_HIGH_DS)
        return 0;
    if (OPCODE(op) == OP_MEM_HIGH) {
        if (OPCODE(op + 2) != OP_MEM_LOW)
            return 0;
        if (OP_FLAGS(op) & COPF_DEAD)
            return 0;
        if (OP_FLAGS(op + 2) & COPF_DEAD)
            return 0;
        if (OP_FLAGS(op) & COPF_FOLDED)
            return 1;
        if (OP_FLAGS(op + 2) & COPF_FOLDED)
            return 1;
        return OP_REG_CLASS(op) != RC_ES;
    }
    if (OP_FLAGS(op) & COPF_DEAD)
        return 0;
    if (OP_FLAGS(op + 2) & COPF_DEAD)
        return 0;
    if (OP_FLAGS(op) & COPF_FOLDED)
        return 1;
    if (OP_FLAGS(op + 2) & COPF_FOLDED)
        return 1;
    return OP_REG_CLASS(op) != RC_SEGMENT;
}

/* the same without the copies. Whether the first half is dead is not looked at. */
int far pascal IS_LONG_MEM_PAIR(register unsigned op)
{
    if (OPCODE(op) != OP_MEM_HIGH && OPCODE(op) != OP_MEM_HIGH_DS)
        return 0;
    if (OPCODE(op) == OP_MEM_HIGH) {
        if (OPCODE(op + 2) != OP_MEM_LOW)
            return 0;
        if (OP_FLAGS(op + 2) & COPF_DEAD)
            return 0;
        if (OP_FLAGS(op + 2) & COPF_FOLDED)
            return 1;
        return OP_REG_CLASS(op) != RC_ES;
    }
    if (OP_FLAGS(op + 2) & COPF_DEAD)
        return 0;
    if (OP_FLAGS(op + 2) & COPF_FOLDED)
        return 1;
    return OP_REG_CLASS(op) != RC_SEGMENT;
}

static void near pascal MARK_BLOCK_OPERANDS(unsigned block);

/* Two things. The segment of a variable that CS or DS points to becomes that register (not CS with overlays, where code can
   move); and every operation learns which operands its instruction can take directly. */
void far pascal MAP_SEGMENTS_MARK_OPERANDS(void)
{
    register unsigned op;
    register struct Variable near *variable;

    {
        unsigned count;

        for (op = 2, count = NEXT_OPERATION - 1; count; count--, op += 2) {
            if (OPCODE(op) != OP_VAR_SEGMENT)
                continue;
            if (!VARIABLE(LEFT(op), symbol))
                continue;
            variable = (struct Variable near *) LEFT(op);
            if (VARIABLE(variable, flags) & 1)
                continue;
            if (VARIABLE(variable, segment) == CODE_SEGMENT) {
                if (OPTION_OVERLAY_CODE)
                    continue;
                LEFT(op) = REG_CS;
                OPCODE(op) = OP_REG_W;
            } else if (VARIABLE(variable, segment) == DATA_SEGMENT || VARIABLE(variable, segment) == BSS_SEGMENT && !DATA_IS_FAR) {
#ifdef IDE
                LEFT(op) = REG_DS;
                OPCODE(op) = OP_REG_W;
            }
#else
                /* a member function with its object at DS:SI has another DS */
                if (!THIS_IN_REGISTER || !IS_MEMBER(CODE_FUNCTION.symbol) || IS_STATIC_MEMBER(CODE_FUNCTION.symbol)) {
                    LEFT(op) = REG_DS;
                    OPCODE(op) = OP_REG_W;
                }
            }
            if (THIS_IN_REGISTER && variable == (struct Variable near *) THIS_VARIABLE) {
                LEFT(op) = REG_DS;
                OPCODE(op) = OP_REG_W;
            }
#endif
        }
    }
    op = CODE_FUNCTION.first_block;
    while (op) {
        switch (BLOCK(op, kind)) {
        case BLOCK_CODE:
        case BLOCK_SWITCH:
            MARK_BLOCK_OPERANDS(op);
        }
        op = BLOCK(op, next);
    }
}

/* forms that an operand of an instruction may have without a load of its own */
#define FORM_REGISTER  1
#define FORM_IMMEDIATE 2
#define FORM_MEMORY    4
#define FORM_SEGREG    8                /* a segment register */
#define FORM_ANY       (FORM_REGISTER | FORM_IMMEDIATE | FORM_MEMORY)

static unsigned near pascal MARK_OPERAND(unsigned operand, unsigned forms, unsigned parent, int wanted);
static unsigned near pascal REGISTER_OF_OPERATION(register unsigned op);
static void near pascal MARK_SEGMENT_OPERAND(unsigned operand);
static void near pascal MARK_ADDRESS(unsigned operand);

#define MARK(operand, forms) MARK_OPERAND(operand, forms, flags, known->operand_size)

/* marks the operands that the instructions of a block can take, from the last operation to the first */
static void near pascal MARK_BLOCK_OPERANDS(unsigned block)
{
    unsigned count, number, left, right, mode, flags;
    register unsigned op;
    register struct Operation near *known;

    count = BLOCK(block, count);
    number = BLOCK(block, first) + count - 1;
    op = number * 2;
    for (; count; count--, op -= 2) {
        OP_REG(op) = REG_NONE;
        OP_REG_CLASS(op) = 0;
        if (OP_FLAGS(op) & (COPF_FOLDED | COPF_DEAD))
            continue;
        known = &OPERATIONS[OPCODE(op)];
        flags = known->flags;
        if (flags & (unsigned) (OPF_VARIABLE | OPF_NO_OPERANDS | OPF_NO_USE))
            continue;
        mode = FORM_ANY;
        switch (OPCODE(op)) {
        case OP_SELECT: case OP_SEQUENCE: case OP_OUT_B: case OP_OUT_W: case OP_IN_B: case OP_IN_W:
        case OP_TO_AX_DX: case OP_TO_BX_CX: case OP_TO_CL: case OP_TO_BX_ES: case OP_TO_SI_ES: case OP_TO_DI_ES:
            break;
        case OP_FADD_LDBL: case OP_FSUB_LDBL: case OP_FSUBR_LDBL: case OP_FMUL_LDBL: case OP_FDIV_LDBL: case OP_FDIVR_LDBL:
        case OP_FCOMP_LDBL:
            if (OP_FLAGS(op) & COPF_ASSIGN)
                MARK(LEFT(op), FORM_REGISTER | FORM_MEMORY);
            else
                MARK(RIGHT(op), FORM_REGISTER);
            break;
        case OP_FADD_FLT: case OP_FADD_DBL: case OP_FSUB_FLT: case OP_FSUB_DBL: case OP_FSUBR_FLT: case OP_FSUBR_DBL:
        case OP_FMUL_FLT: case OP_FMUL_DBL: case OP_FDIV_FLT: case OP_FDIV_DBL: case OP_FDIVR_FLT: case OP_FDIVR_DBL:
        case OP_FCOMP_FLT: case OP_FCOMP_DBL:
            if (OP_FLAGS(op) & COPF_ASSIGN)
                MARK(LEFT(op), FORM_REGISTER | FORM_MEMORY);
            else
                MARK(RIGHT(op), FORM_REGISTER | FORM_MEMORY);
            break;
        case OP_FISTP_W: case OP_FISTP_D: case OP_FISTP_Q: case OP_FIST_W: case OP_FIST_D: case OP_FIST_Q:
        case OP_FST_FLT: case OP_FST_DBL: case OP_FSTP_FLT: case OP_FSTP_DBL: case OP_FSTP_LDBL:
            MARK(LEFT(op), FORM_REGISTER | FORM_MEMORY);
            break;
        case OP_MEM_B: case OP_MEM_W: case OP_MEM_W_2: case OP_MEM_FLT: case OP_MEM_DBL: case OP_MEM_LDBL:
        case OP_MEM_LOW: case OP_MEM_HIGH: case OP_MEM_HIGH_DS: case OP_MEM_LOW_DS:
            MARK_ADDRESS(LEFT(op));
            MARK_SEGMENT_OPERAND(RIGHT(op));
            break;
        case OP_SHL_B: case OP_SHL_W: case OP_SHR_B: case OP_SHR_W: case OP_SAR_B: case OP_SAR_W:
        case OP_RCR_W: case OP_RCL_W: case OP_ROL_W: case OP_ROR_W:
            right = RIGHT(op) * 2;
            if (OPCODE(right) == OP_CONST_B || OPCODE(right) == OP_CONST_W) {
                if (TARGET_CPU || LEFT(right) + ((unsigned long) RIGHT(right) << 16) <= 3)
                    OP_FLAGS(right) |= COPF_FOLDED;
            } else if (REGISTER_OF_OPERATION(right) == REG_CX)
                OP_FLAGS(right) |= COPF_FOLDED;
            if (!(OP_FLAGS(op) & COPF_ASSIGN))
                mode = 0;
            MARK(LEFT(op), mode);
            break;
        case OP_POP:
            mode = FORM_REGISTER | FORM_MEMORY | FORM_SEGREG;
            MARK(LEFT(op), mode);
            break;
        case OP_CALL_FAR_PTR:
            /* both words, or none */
            right = RIGHT(op) * 2;
            left = LEFT(op) * 2;
            MARK(RIGHT(op), FORM_MEMORY);
            MARK(LEFT(op), FORM_MEMORY);
            if (OPCODE(left) == OP_MEM_LOW && OPCODE(right) == OP_MEM_HIGH && LEFT(right) == LEFT(left) &&
                RIGHT(right) == RIGHT(left) && OP_FLAGS(right) & COPF_FOLDED && OP_FLAGS(left) & COPF_FOLDED)
                continue;
            if (OPCODE(left) == OP_VAR_W && OPCODE(right) == OP_VAR_W_HIGH && LEFT(left) == LEFT(right) &&
                RIGHT(left) == RIGHT(right) - 2 && OP_FLAGS(right) & COPF_FOLDED && OP_FLAGS(left) & COPF_FOLDED)
                continue;
            OP_FLAGS(right) &= ~COPF_FOLDED;
            OP_FLAGS(left) &= ~COPF_FOLDED;
            break;
        case OP_PUSH_B:
            if (TARGET_CPU == 0)
                mode = FORM_REGISTER | FORM_SEGREG;
            else
                mode = FORM_REGISTER | FORM_IMMEDIATE | FORM_SEGREG;
            MARK(LEFT(op), mode);
            break;
        case OP_PUSH_W:
            if (TARGET_CPU == 0)
                mode = FORM_REGISTER | FORM_MEMORY | FORM_SEGREG;
            else
                mode = FORM_ANY | FORM_SEGREG;
        case OP_CALL_NEAR_PTR: case OP_CALL_NEAR: case OP_CALL_FAR: case OP_LEA:
            MARK(LEFT(op), mode);
            break;
        case OP_COPY_W:
            mode = FORM_ANY | FORM_SEGREG;
            MARK(LEFT(op), mode);
            break;
        case OP_CMP_B: case OP_CMP_W:
            if (LEFT(op) < RIGHT(op)) {
                unsigned second = RIGHT(op) * 2;

                if (OPCODE(second) == OP_MEM_HIGH && OP_FLAGS(second) & COPF_DONE || OPCODE(second) == OP_MEM_HIGH_DS ||
                    THIS_IN_REGISTER && OPCODE(second) == OP_VAR_W_HIGH && LEFT(second) == THIS_VARIABLE)
                    mode &= ~FORM_MEMORY;
                mode = MARK(RIGHT(op), mode);
                if (!(flags & (unsigned) OPF_STORES_LEFT) || !(OP_FLAGS(op) & COPF_USED))
                    MARK(LEFT(op), mode & ~FORM_IMMEDIATE);
            } else {
                mode = MARK(LEFT(op), mode & ~FORM_IMMEDIATE);
                if (!(flags & (unsigned) OPF_STORES_LEFT) || !(OP_FLAGS(op) & COPF_USED))
                    MARK(RIGHT(op), mode);
            }
            break;
        case OP_MOV_W:
            mode = FORM_REGISTER | FORM_MEMORY | FORM_SEGREG;
        default:
            if (flags & (unsigned) OPF_NO_RESULT || OP_FLAGS(op) & COPF_ASSIGN) {
                mode = MARK(LEFT(op), mode & ~FORM_IMMEDIATE);
                if (!(flags & (unsigned) OPF_STORES_LEFT) || !(OP_FLAGS(op) & COPF_USED)) {
                    MARK(RIGHT(op), mode);
                    if (THIS_IN_REGISTER) {
                        if (OPCODE(RIGHT(op) * 2) == OP_VAR_W_HIGH && LEFT(RIGHT(op) * 2) == THIS_VARIABLE)
                            OP_FLAGS(RIGHT(op) * 2) &= ~COPF_FOLDED;
                    }
                }
            } else {
                MARK(RIGHT(op), mode);
                MARK(LEFT(op), 0);
            }
        }
    }
}

/* marks 'operand' as part of the instruction 'parent' (the flags of its operation) if the form is one of 'forms'. 'wanted' is the
   size of its operands. Returns the forms that the other operand may have. */
static unsigned near pascal MARK_OPERAND(unsigned operand, unsigned forms, unsigned parent, int wanted)
{
    int size;
    register unsigned op, variable;

    if (!operand)
        return FORM_ANY;
    RETURN_IF_TARGET(operand, FORM_ANY)
    op = operand * 2;
    if (OPCODE(op) == OP_ON_STACK) {
        if (forms & FORM_MEMORY) {
            OP_FLAGS(op) |= COPF_FOLDED;
            return FORM_REGISTER | FORM_IMMEDIATE;
        }
        return FORM_ANY;
    }
    size = OPERATIONS[OPCODE(op)].result_size;
    if (wanted && size != wanted && size <= 3 && wanted <= 3)
        return FORM_ANY;
    switch (OPCODE(op)) {
    case OP_VAR_ADDRESS:
        variable = LEFT(op);
        if (VARIABLE(variable, storage) == SC_AUTO || VARIABLE(variable, storage) == SC_PARAM)
            return FORM_ANY;
    case OP_CONST_B: case OP_CONST_W: case OP_VAR_SEGMENT:
        if (forms & FORM_IMMEDIATE && parent & (unsigned) OPF_IMMEDIATE)
            OP_FLAGS(op) |= COPF_FOLDED;
        return FORM_ANY;
    case OP_REG_W:
        if (LEFT(op) >= REG_ES && LEFT(op) <= REG_SS) {
            if (forms & FORM_SEGREG)
                OP_FLAGS(op) |= COPF_FOLDED;
            return FORM_REGISTER | FORM_MEMORY;
        }
    case OP_REG_B:
        if (forms & FORM_REGISTER)
            OP_FLAGS(op) |= COPF_FOLDED;
        return FORM_ANY;
    case OP_MEM_B: case OP_MEM_W: case OP_MEM_W_2: case OP_MEM_FLT: case OP_MEM_DBL: case OP_MEM_LDBL:
    case OP_MEM_LOW: case OP_MEM_HIGH: case OP_MEM_HIGH_DS: case OP_MEM_LOW_DS:
        if (forms & FORM_MEMORY) {
            OP_FLAGS(op) |= COPF_FOLDED;
            MARK_ADDRESS(LEFT(op));
            MARK_SEGMENT_OPERAND(RIGHT(op));
            return forms & (FORM_REGISTER | FORM_SEGREG) | FORM_IMMEDIATE;
        }
        break;
    case OP_VAR_B:
        variable = LEFT(op);
        if (VARIABLE(variable, flags) & VARF_IN_REGISTER) {
            if ((signed char) VARIABLE(variable, register_) > 7)
                return FORM_ANY;
            if (forms & FORM_REGISTER)
                OP_FLAGS(op) |= COPF_FOLDED;
            return FORM_ANY;
        }
        if (forms & FORM_MEMORY) {
            OP_FLAGS(op) |= COPF_FOLDED;
            return FORM_REGISTER | FORM_IMMEDIATE;
        }
        break;
    case OP_VAR_W: case OP_VAR_W_HIGH: case OP_VAR_FLT: case OP_VAR_DBL: case OP_VAR_LDBL:
        variable = LEFT(op);
        if (VARIABLE(variable, flags) & VARF_IN_REGISTER) {
            if ((signed char) VARIABLE(variable, register_) >= REG_ES && (signed char) VARIABLE(variable, register_) <= REG_SS) {
                if (forms & FORM_SEGREG)
                    OP_FLAGS(op) |= COPF_FOLDED;
                return FORM_REGISTER | FORM_MEMORY;
            }
            if (forms & FORM_REGISTER)
                OP_FLAGS(op) |= COPF_FOLDED;
            return forms & (FORM_REGISTER | FORM_SEGREG) | FORM_ANY;
        }
    case OP_ON_STACK:
        if (forms & FORM_MEMORY) {
            OP_FLAGS(op) |= COPF_FOLDED;
            return forms & (FORM_REGISTER | FORM_SEGREG) | FORM_IMMEDIATE;
        }
    }
    return forms & (FORM_REGISTER | FORM_SEGREG) | FORM_ANY;
}

/* the register that an operation stands for, itself or as a variable; 0, which is AX as well, for none */
static unsigned near pascal REGISTER_OF_OPERATION(register unsigned op)
{
    if (OPCODE(op) == OP_REG_W || OPCODE(op) == OP_REG_B)
        return LEFT(op);
    else if ((OPCODE(op) == OP_VAR_W || OPCODE(op) == OP_VAR_W_HIGH || OPCODE(op) == OP_VAR_B) &&
             VARIABLE(LEFT(op), flags) & VARF_IN_REGISTER)
        return (signed char) VARIABLE(LEFT(op), register_);
    else
        return 0;
}

/* whether it can be the constant part of an address */
static int near pascal IS_CONSTANT_PART(register unsigned op)
{
    if (OPCODE(op) == OP_CONST_W || OPCODE(op) == OP_VAR_SEGMENT)
        return 1;
    else if (OPCODE(op) == OP_VAR_ADDRESS) {
        if (VARIABLE(LEFT(op), storage) == SC_AUTO || VARIABLE(LEFT(op), storage) == SC_PARAM)
            return 0;
        else
            return 1;
    } else
        return 0;
}

/* whether it is the address of a variable on the stack: BP and a constant */
static int near pascal IS_FRAME_ADDRESS(register unsigned op)
{
    if (OPCODE(op) == OP_VAR_ADDRESS) {
        if (VARIABLE(LEFT(op), storage) == SC_AUTO || VARIABLE(LEFT(op), storage) == SC_PARAM)
            return 1;
        else
            return 0;
    } else
        return 0;
}

/* RETURN_IF_TARGET for 'operand', with its place in 'op'. match: the place is computed twice */
#define RETURN_IF_OPERAND_IS_TARGET() \
    op = operand * 2; \
    if (op < TARGET_VARIABLES.used && *(unsigned far *) MK_FP(TARGET_VARIABLES.segment, op)) \
        return; \
    op = operand * 2;

/* the segment of an address needs no load when a segment register has it */
static void near pascal MARK_SEGMENT_OPERAND(unsigned operand)
{
    register unsigned op;

    if (!operand)
        return;
    RETURN_IF_OPERAND_IS_TARGET()
#ifndef IDE
    if ((OPERATIONS[OPCODE(op)].flags & (OPF_VARIABLE | OPF_CALL)) == OPF_VARIABLE) {
        if (THIS_IN_REGISTER && LEFT(op) == THIS_VARIABLE)
            OP_FLAGS(op) |= COPF_FOLDED;
    } else
#endif
    if (REGISTER_OF_OPERATION(op) >= REG_ES && REGISTER_OF_OPERATION(op) <= REG_SS)
        OP_FLAGS(op) |= COPF_FOLDED;
}

/* marks the parts of an address that [BX or BP + SI or DI + constant] can hold */
static void near pascal MARK_ADDRESS(unsigned operand)
{
    register unsigned op, right;
    unsigned left, index;

    RETURN_IF_OPERAND_IS_TARGET()
    if (OP_FLAGS(op) & COPF_ASSIGN)
        return;
    switch (OPCODE(op)) {
    case OP_REG_W:
        switch (LEFT(op)) {
        case REG_BX: case REG_SI: case REG_DI: case REG_BP:
            OP_FLAGS(op) |= COPF_FOLDED;
            OP_REG(op) = LEFT(op);
        }
        break;
    case OP_VAR_W:
        right = LEFT(op);
        if ((VARIABLE(right, flags) & VARF_IN_REGISTER) == 0)
            break;
        switch ((signed char) VARIABLE(right, register_)) {
        case REG_BX: case REG_SI: case REG_DI: case REG_BP:
            OP_FLAGS(op) |= COPF_FOLDED;
        }
        break;
    case OP_CONST_W: case OP_VAR_ADDRESS:
        OP_FLAGS(op) |= COPF_FOLDED;
        break;
    case OP_ADD_W:
        if (OP_FLAGS(op) & COPF_PAIR_FIRST)
            break;
        left = LEFT(op) * 2;
        right = RIGHT(op) * 2;
        if (IS_CONSTANT_PART(right)) {
            MARK_ADDRESS(LEFT(op));
            OP_FLAGS(right) |= COPF_FOLDED;
            OP_FLAGS(op) |= COPF_FOLDED;
            break;
        }
        if (IS_CONSTANT_PART(left)) {
            MARK_ADDRESS(RIGHT(op));
            OP_FLAGS(left) |= COPF_FOLDED;
            OP_FLAGS(op) |= COPF_FOLDED;
            return;
        }
        switch (REGISTER_OF_OPERATION(left)) {
        case REG_SI: case REG_DI:
            if (IS_FRAME_ADDRESS(right))
                OP_FLAGS(right) |= COPF_FOLDED;
            OP_FLAGS(left) |= COPF_FOLDED;
            OP_FLAGS(op) |= COPF_FOLDED;
            return;
        case REG_BX:
            return;
        case REG_BP:
            index = REGISTER_OF_OPERATION(right);
            if (index == REG_SI || index == REG_DI)
                OP_FLAGS(right) |= COPF_FOLDED;
            OP_FLAGS(left) |= COPF_FOLDED;
            OP_FLAGS(op) |= COPF_FOLDED;
            return;
        }
        switch (REGISTER_OF_OPERATION(right)) {
        case REG_SI: case REG_DI:
            if (IS_FRAME_ADDRESS(left))
                OP_FLAGS(left) |= COPF_FOLDED;
        case REG_BX: case REG_BP:
            OP_FLAGS(right) |= COPF_FOLDED;
            OP_FLAGS(op) |= COPF_FOLDED;
        }
    }
}

/* chooses the operands of the instructions again, from the start */
void far pascal MARK_OPERANDS_AGAIN(void)
{
    register unsigned op;

    {
        unsigned count;

        for (count = NEXT_OPERATION - 1, op = 2; count; count--, op += 2)
            OP_FLAGS(op) &= ~COPF_FOLDED;
    }
    op = CODE_FUNCTION.first_block;
    while (op) {
        switch (BLOCK(op, kind)) {
        case BLOCK_CODE:
        case BLOCK_SWITCH:
            MARK_BLOCK_OPERANDS(op);
        }
        op = BLOCK(op, next);
    }
}
