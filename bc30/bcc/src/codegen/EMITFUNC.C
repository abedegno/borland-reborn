/* in BCC: 56 at 0000 */
/* EMITFUNC.C: writes the code of a function. It goes through the blocks and through the operations of each, and turns them into
   instructions with the functions of EMITINSN.C. The numbers of operations and of instructions are the same, so most operations
   are written with their own number. An operation that is part of another's instruction (COPF_FOLDED) makes none of its own.
   Before each operation come the moves that the register allocator put into REGISTER_HISTORY. */
#include "CODE.H"
#include "OPTIONS.H"
#include "SYMCLASS.H"

extern int far CTRL_C_PRESSED;
void far pascal EXIT_INTERRUPTED(void);
extern byte NEAR_HELPER_CALLS;
/* REGALLOC.C: the operation in work. It is not in CODE.H: that would change the order of the variables there. */
extern unsigned OPERATION_NUMBER;

unsigned HISTORY_CURSOR;                /* the next move in REGISTER_HISTORY */
char OPERANDS_SWAPPED;                  /* the operands on the 8087 stack are the other way round */
unsigned long OUTER_SCOPE_END;

/* a move that has to wait until the address in the register has been used */
int PENDING_MOVE_IS_WORD = 0;
byte PENDING_MOVE_TO = REG_NONE;
byte PENDING_MOVE_FROM = REG_NONE;

char near *HELPER_NAMES[] = { "lxmul@" };

/* a constant of an operation */
#define LONG_VALUE(op)  (LEFT(op) + ((unsigned long) RIGHT(op) << 16))
#define INT_VALUE(op)   (LEFT(op) + (RIGHT(op) << 16))
#define HAS_JUMP(block) (BLOCK(block, jump) & JUMP_KIND_MASK)
/* the jump at the end of a block. The last argument: it has to keep its length. */
#define JUMP_FROM(block) \
    EMIT_JUMP(BLOCK(block, jump), BLOCK(block, target), \
              BLOCK(block, flags) & BLOCKF_JUMP_FIXED && \
              ((BLOCK(block, jump) & JUMP_KIND_MASK) != JUMP_JMP || BLOCK(block, jump) & JUMP_SHORT))
#define CODE_POSITION() (SEGMENT(CURRENT_SEGMENT, position) - CODE_FUNCTION.code_start)
#define REGISTER_RANGES_END ((struct RegisterRange near *) REGISTER_DATA.used)
#define MOVE_OF_SIZE(size)  OP_OF_SIZE(OP_MOV_B, size)
#define THIS_DS_LOAD() EMIT_INSN_REG_STACK(OP_MOV_W, REG_DS, VARIABLE(THIS_VARIABLE, offset) + 2)

/* an assignment to the segment of 'this': it goes to DS, too */
#define IS_THIS_STORE(op) \
    (THIS_IN_REGISTER && OPCODE(LEFT(op) * 2) == OP_VAR_W_HIGH && LEFT(LEFT(op) * 2) == THIS_VARIABLE)

static void near FLUSH_ES_LOAD(void);
static void near pascal RELOAD_DS(SYMBOL function);
static void near pascal EMIT_BLOCK_INSTRUCTIONS(struct Block near *block);
static void near pascal EMIT_HELPER_CALL(OPERATION op, struct Operation near *operation);
static void near pascal EMIT_ASSIGNMENT_VALUE(OPERATION op, struct Operation near *operation);
static void near pascal EMIT_FPU_ASSIGNMENT_VALUE(OPERATION op);
static int near pascal MOVE_FOR(int opcode);
static void near pascal EMIT_REGISTER_HISTORY(unsigned number);
static void near pascal STORE_FPU_TARGET(struct Variable near *variable, OPERATION op);
static void near pascal STORE_TARGET(struct Variable near * near *target, OPERATION op);

/* 'file' and 'line' are those of the end of the function */
void far pascal EMIT_FUNCTION_BODY(int file, int line)
{
    register struct Block near *block;

    OUTER_SCOPE_END = 0;
    for (block = (struct Block near *) CODE_FUNCTION.first_block; block; block = (struct Block near *) BLOCK(block, next)) {
        BEGIN_BLOCK((unsigned) block);
        HISTORY_CURSOR = BLOCK_EXTRA(block, history);
        if (CTRL_C_PRESSED)
            EXIT_INTERRUPTED();
        switch (BLOCK(block, kind)) {
        case BLOCK_ASM:
            EMIT_ASM_STATEMENT(BLOCK_EXTRA(block, data), 1);
            if (HAS_JUMP(block))
                JUMP_FROM(block);
            break;
        case BLOCK_SCOPE_ENTRY:
            if (OPTION_DEBUG)
                ENTER_DEBUG_SCOPE();
            break;
        case BLOCK_SCOPE_EXIT:
            if (OPTION_DEBUG) {
                register unsigned next = BLOCK(block, next);

                /* the outer scope ends after the code that leaves the function */
                if (next == 0 || next == 2)
                    OUTER_SCOPE_END = (unsigned long) BLOCK_EXTRA(BLOCK(block, target), data);
                else
                    LEAVE_DEBUG_SCOPE((unsigned long) BLOCK_EXTRA(BLOCK(block, target), data));
            }
            break;
        case BLOCK_CODE:
            EMIT_BLOCK_INSTRUCTIONS(block);
            if (HAS_JUMP(block))
                /* for speed the function is left right here */
                if (BLOCK(block, jump) == JUMP_JMP && BLOCK(block, target) == CODE_FUNCTION.last_block && OPTIMIZE_SPEED) {
                    register unsigned size = PUSHED_REGISTERS_SIZE;

                    EMIT_EPILOGUE(file, line, 0);
                    PUSHED_REGISTERS_SIZE = size;
                } else
                    JUMP_FROM(block);
            break;
        case BLOCK_SWITCH:
            EMIT_BLOCK_INSTRUCTIONS(block);
            if (BLOCK(block, flags) & BLOCKF_JUMP_TABLE) {
                EMIT_INSN_REG_IMM(OP_SHL_W, REG_BX, 1);
                EMIT_SWITCH_TABLE_JUMP(BLOCK_EXTRA(block, used_registers));
            } else
                JUMP_FROM(block);
        }
    }
    if (OPTION_DEBUG) {
        register struct RegisterRange near *range;

        for (range = 0; range < REGISTER_RANGES_END; range++)
            if (REGISTER_RANGE(range, end) == 0xFFFF || REGISTER_RANGE(range, end) == 0) {
                REGISTER_RANGE(range, end) = CODE_POSITION();
                break;
            }
    }
}

/* writes the load of ES that EMITINSN.C has kept back */
static void near FLUSH_ES_LOAD(void)
{
    if (ES_LOAD_DEFERRED) {
        FIRST_OPERAND.kind = 1;
        FIRST_OPERAND.reg = REG_ES;
        SECOND_OPERAND = DEFERRED_OPERAND;
        EMIT_INSTRUCTION(OP_MOV_W);
        ES_LOAD_DEFERRED = 0;
    }
}

/* after a call: DS is that of the object again. 'function', which was called, is not used. */
static void near pascal RELOAD_DS(SYMBOL function)
{
    THIS_DS_LOAD();
}

/* DS for a function that is no member */
#define LOAD_DATA_DS() \
    if (WINDOWS_MODE) \
        EMIT_INSN_REG_REG(OP_MOV_W, REG_DS, REG_SS); \
    else { \
        EMIT_LOAD_DGROUP(REG_AX); \
        EMIT_INSN_REG_REG(OP_MOV_W, REG_DS, REG_AX); \
    }

static void near pascal EMIT_BLOCK_INSTRUCTIONS(struct Block near *block)
{
    unsigned count, number;
    register OPERATION op;
    char saved, saved_register;
    struct Variable near * near *target;
    register struct Operation near *operation;
    unsigned value;

    count = BLOCK(block, count);
    number = BLOCK(block, first);
    for (op = OPERATION_AT(number), target = TARGET_AT(number); count;
         STORE_TARGET(target, op), target++, count--, number++, op++) {
        OPERATION_NUMBER = number;
        EMIT_REGISTER_HISTORY(number);
        if (OP_FLAGS(op) & (COPF_FOLDED | COPF_DEAD)) {
            if (OPCODE(op) == OP_LINE)
                EMIT_LINE_NUMBER(LEFT(op), RIGHT(op));
            continue;
        }
        operation = &OPERATIONS[OPCODE(op)];
        if (operation->flags & OPF_NO_CODE)
            continue;
        if (operation->flags & OPF_HELPER) {
            EMIT_HELPER_CALL(op, operation);
            continue;
        }
        if ((unsigned) target < TABLE_80CA.used && TARGET_VARIABLE(target))
            OP_FLAGS(op) |= COPF_USED;
        switch (OPCODE(op)) {
        case OP_REG_B: case OP_REG_W:
            if ((OP_FLAGS(op) & COPF_USED) == 0)
                break;
            if ((char) OP_REGISTER_NUMBER(op) != LEFT(op))
                EMIT_INSN_REG_REG(MOVE_FOR(OPCODE(op)), OP_REGISTER_NUMBER(op), LEFT(op));
            break;
        case OP_SWITCH_JUMP:
            EMIT_SWITCH_JUMP(INT_VALUE(op));
            break;
        case OP_DROP_ARGS:
            if (LONG_VALUE(op)) {
                if (!OPTIMIZE_SPEED && (LONG_VALUE(op) <= 2 || TARGET_CPU == 0 && LONG_VALUE(op) <= 4)) {
                    if (LONG_VALUE(op) > 2)
                        EMIT_INSN_REG(OP_POP, REG_CX);
                    EMIT_INSN_REG(OP_POP, REG_CX);
                    /* only read in the code: SP_OFFSET is not changed after these */
                } else {
                    int size = INT_VALUE(op);

                    if (size < 0)
                        EMIT_INSN_REG_IMM(OP_SUB_W, REG_SP, -size);
                    else
                        EMIT_INSN_REG_IMM(OP_ADD_W, REG_SP, size);
                    SP_OFFSET -= (int) INT_VALUE(op);
                }
            }
            break;
        case OP_PUSH_W:
            /* the moves for what follows the push have to come before it */
            if (count >= 2) {
                if (OPCODE(op + 1) == OP_REG_W && LEFT(op + 1) == REG_DS && OPCODE(op + 2) == OP_MOV_W)
                    EMIT_REGISTER_HISTORY(number + 2);
                if (count >= 5 && OPCODE(op + 4) == OP_TO_CX)
                    EMIT_REGISTER_HISTORY(number + 4);
            }
            goto other_operation;
        case OP_PUSHF:
            EMIT_INSN_NO_OPERANDS(OP_PUSHF);
            if (OP_FLAGS(op) & COPF_USED)
                EMIT_INSN_REG(OP_POP, OP_REGISTER_NUMBER(op));
            break;
        case OP_POPF:
            EMIT_INSN_NO_OPERANDS(OP_POPF);
            if (OP_FLAGS(op) & COPF_USED) {
                EMIT_INSN_NO_OPERANDS(OP_PUSHF);
                EMIT_INSN_REG(OP_POP, OP_REGISTER_NUMBER(op));
            }
            break;
        case OP_INT:
            OPCODE(op) = OP_CONST_W;
            EMIT_INSN_NODE(OP_INT, number);
            break;
        case OP_COPY_B: case OP_COPY_W: case OP_COPY_W_SAME:
            if (OP_FLAGS(op) & COPF_USED)
                EMIT_INSN_REG_NODE(MOVE_OF_SIZE(operation->result_size), OP_REGISTER_NUMBER(op), LEFT(op));
            break;
        case OP_LEA:
            if ((OP_FLAGS(op) & COPF_USED) == 0)
                break;
            EMIT_INSN_REG_NODE(OPCODE(op), OP_REGISTER_NUMBER(op), LEFT(op));
            break;
        case OP_VARARGS:
            if ((OP_FLAGS(op) & COPF_USED) == 0)
                break;
            saved_register = OP_REGISTER_NUMBER(op);
            OP_REGISTER_NUMBER(op) = REG_NONE;
            EMIT_INSN_REG_NODE(OP_LEA, saved_register, number);
            OP_REGISTER_NUMBER(op) = saved_register;
            break;
        case OP_DB:
            FLUSH_ES_LOAD();
            EMIT_BYTE(INT_VALUE(op));
            break;
        case OP_DW:
            FLUSH_ES_LOAD();
            EMIT_BYTE(INT_VALUE(op));
            EMIT_BYTE(LONG_VALUE(op) >> 8);
            break;
        case OP_DW_SEGMENT: case OP_DW_OFFSET:
            EMIT_INSN_NODE(OPCODE(op), number);
            break;
        case OP_VAR_W_HIGH:
            if ((OP_FLAGS(op) & COPF_USED) == 0)
                break;
            saved = OP_REGISTER_NUMBER(op);
            OP_REGISTER_NUMBER(op) = REG_NONE;
            EMIT_INSN_REG_NODE(OP_MOV_W, saved, number);
            OP_REGISTER_NUMBER(op) = saved;
            break;
        case OP_MEM_HIGH: {
            register OPERATION other;

            if ((OP_FLAGS(op) & COPF_USED) == 0)
                break;
            other = op + 1;
            saved = OP_REGISTER_NUMBER(op);
            OP_REGISTER_NUMBER(op) = REG_NONE;
            if ((OP_FLAGS(other) & (COPF_FOLDED | COPF_DEAD | COPF_USED)) == COPF_USED && saved == REG_ES) {
                /* the next one loads the offset of the same address: one LES does both */
                OP_FLAGS(other) |= COPF_DEAD;
                EMIT_REGISTER_HISTORY(number + 1);
                if (OPCODE(op) == OP_MEM_HIGH)
                    OPCODE(op) = OP_MEM_W;
                else
                    RIGHT(op) -= 2;
                if (OP_FLAGS(op) & COPF_DONE)
                    EMIT_INSN_REG_NODE(OP_MOV_W, OP_REGISTER_NUMBER(other), number);
                else
                    EMIT_INSN_REG_NODE(OP_LES, OP_REGISTER_NUMBER(other), number);
            } else if (OP_FLAGS(op) & COPF_DONE) {
                char segment = OP_REGISTER_NUMBER(RIGHT(op) * 2);

                EMIT_INSN_REG_REG(OP_MOV_W, saved, segment);
            } else
                EMIT_INSN_REG_NODE(OP_MOV_W, saved, number);
            OP_REGISTER_NUMBER(op) = saved;
            break;
        }
        case OP_MEM_B: case OP_MEM_W: case OP_MEM_LOW: case OP_MEM_HIGH_DS: case OP_MEM_LOW_DS:
            if ((OP_FLAGS(op) & COPF_USED) == 0)
                break;
            saved = OP_REGISTER_NUMBER(op);
            OP_REGISTER_NUMBER(op) = REG_NONE;
            EMIT_INSN_REG_NODE(MOVE_OF_SIZE(operation->result_size), saved, number);
            OP_REGISTER_NUMBER(op) = saved;
            break;
        case OP_SWITCH_TABLE:
            EMIT_SWITCH_TABLE(INT_VALUE(op));
            break;
        case OP_ARGS_DROPPED:
            SP_OFFSET -= (int) INT_VALUE(op);
            break;
        case OP_SELECT: case OP_NEED_REGS: case OP_SPILL_REGS: case OP_TO_FPU_TOP:
            break;
        case OP_FLD_ST:
            if (OP_FLAGS(op) & COPF_USED)
                EMIT_INSN_REG(OPCODE(op), INT_VALUE(op));
            break;
        case OP_FFREE: case OP_FDECSTP:
            EMIT_INSN_REG(OPCODE(op), INT_VALUE(op));
            break;
        case OP_FSTSW:
            EMIT_INSN_NODE(OPCODE(op), LEFT(op));
            break;
        case OP_FPU_TOP:
            if ((OP_FLAGS(op) & COPF_USED) == 0)
                EMIT_INSN_NO_OPERANDS(OP_FPOP);
            break;
        case OP_FPOP: case OP_FXCH:
            EMIT_INSN_NO_OPERANDS(OPCODE(op));
            break;
        case OP_SEQUENCE:
            if ((OP_FLAGS(op) & COPF_USED) == 0 && RIGHT(op) && FPU_STACK_OPERAND_OR_ZERO(LEFT(RIGHT(op) * 2)))
                EMIT_INSN_NO_OPERANDS(OP_FPOP);
            else if (OP_FLAGS(op) & COPF_USED) {
                saved = GET_ASSIGNED_REGISTER(LEFT(op));
                if ((char) OP_REGISTER_NUMBER(op) != saved)
                    EMIT_INSN_REG_REG(OP_MOV_W, OP_REGISTER_NUMBER(op), saved);
            }
            break;
        case OP_MEM_FLT: case OP_MEM_DBL: case OP_MEM_LDBL:
            if (OP_FLAGS(op) & COPF_USED)
                EMIT_INSN_NODE(OP_FLD_OF_SIZE(operation->result_size), number);
            break;
        case OP_FCOMP_FLT: case OP_FCOMP_DBL: case OP_FCOMP_LDBL:
            if (RIGHT(op) && OP_FLAGS(RIGHT(op) * 2) & COPF_FOLDED)
                EMIT_INSN_NODE(OPCODE(op), RIGHT(op));
            else {
                if (!OPERANDS_SWAPPED && HAS_JUMP(block))
                    BLOCK(block, jump) = REMAP_JUMP_KIND(BLOCK(block, jump));
                EMIT_INSN_NO_OPERANDS(OPCODE(op));
            }
            OPERANDS_SWAPPED = 0;
            break;
        case OP_ZERO_EXTEND:
            saved = OP_REGISTER_NUMBER(op);
            saved += 1;                 /* AH for AX, and so on */
            EMIT_INSN_REG_IMM(OP_MOV_B, saved, 0);
            break;
        case OP_CBW: case OP_CWD:
            EMIT_INSN_NO_OPERANDS(OPCODE(op));
            break;
        case OP_VAR_ADDRESS: {
            struct Variable near *variable;

            if ((OP_FLAGS(op) & COPF_USED) == 0)
                break;
            variable = (struct Variable near *) LEFT(op);
            if (VARIABLE(variable, storage) != SC_AUTO && VARIABLE(variable, storage) != SC_PARAM)
                goto other_operation;
            saved_register = OP_REGISTER_NUMBER(op);
            OP_REGISTER_NUMBER(op) = REG_NONE;
            OPCODE(op) = OP_VAR_W;
            EMIT_INSN_REG_NODE(OP_LEA, saved_register, number);
            OP_REGISTER_NUMBER(op) = saved_register;
            break;
        }
        case OP_STACK_SLOT:
            /* the variable lies where SP will be */
            value = LEFT(op);
            if (VARIABLE(value, offset) == 0) {
                register unsigned size = (unsigned) TYPE_SIZE(VARIABLE(value, type));

                size += size & 1;
                VARIABLE(value, offset) = -(size + CODE_FUNCTION.locals_size + SP_OFFSET);
            }
            goto other_operation;
        case OP_CALL_FAR_PTR: {
            register OPERATION other = OPERATION_AT(LEFT(op));
            if ((OP_FLAGS(other) & COPF_FOLDED) == 0) {
                /* the address is in registers: RETF jumps to it */
                EMIT_INSN_REG(OP_PUSH_W, REG_CS);
                EMIT_RETURN_ADDRESS();
                EMIT_INSN_NODE(OP_PUSH_W, RIGHT(op));
                EMIT_INSN_NODE(OP_PUSH_W, LEFT(op));
                EMIT_INSN_NO_OPERANDS(OP_RETF);
                break;
            }
        }
        case OP_CALL_NEAR_PTR:
            if (THIS_CHANGES_DS())
                LOAD_DATA_DS();
            EMIT_INSN_NODE(OPCODE(op), LEFT(op));
            if (THIS_CHANGES_DS())
                THIS_DS_LOAD();
            break;
        case OP_CALL_NEAR: case OP_CALL_FAR:
            if (THIS_CHANGES_DS() && !sub_40_031E(VARIABLE(LEFT(op), symbol)))
                LOAD_DATA_DS();
            saved_register = OP_REGISTER_NUMBER(op);
            OP_REGISTER_NUMBER(op) = REG_NONE;
            RIGHT(op) = 0;
            EMIT_INSN_NODE(OPCODE(op), number);
            OP_REGISTER_NUMBER(op) = saved_register;
            if (THIS_CHANGES_DS() && !sub_40_031E(VARIABLE(LEFT(op), symbol)) &&
                (!sub_40_02E6(VARIABLE(LEFT(op), symbol)) || OP_FLAGS(op) & COPF_DONE))
                RELOAD_DS(VARIABLE(LEFT(op), symbol));
            break;
        case OP_IMUL_W_CONST:
            EMIT_INSN_REG_NODE_IMM(OPCODE(op), OP_REGISTER_NUMBER(op), LEFT(op), INT_VALUE(RIGHT(op) * 2));
            break;
        case OP_IMOD_B:
            OP_REGISTER_NUMBER(op) = REG_AX + 1;        /* AH */
            goto other_operation;
        case OP_SHL_B: case OP_SHL_W: case OP_SHR_B: case OP_SHR_W: case OP_SAR_B: case OP_SAR_W: case OP_RCR_W: case OP_RCL_W:
        case OP_ROL_W: case OP_ROR_W: {
            OPERATION other = OPERATION_AT(RIGHT(op));
            if (OPCODE(other) == OP_CONST_B && OP_FLAGS(other) & COPF_FOLDED && TARGET_CPU == 0) {
                /* the 8086 shifts by one or by CL */
                for (value = INT_VALUE(other); value > 0; value--)
                    EMIT_INSN_NODE_IMM(OPCODE(op), LEFT(op), 1);
                if ((OP_FLAGS(op) & (COPF_ASSIGN | COPF_USED)) == (COPF_ASSIGN | COPF_USED)) {
                    value = (char) GET_ASSIGNED_REGISTER(LEFT(op));
                    if ((char) OP_REGISTER_NUMBER(op) != value)
                        EMIT_INSN_REG_NODE(MOVE_OF_SIZE(operation->result_size), OP_REGISTER_NUMBER(op), LEFT(op));
                }
                break;
            }
        }
        default:
other_operation:
            if (operation->flags & OPF_FPU) {
                if (operation->flags & OPF_VARIABLE) {
                    if (OP_FLAGS(op) & COPF_USED)
                        EMIT_INSN_NODE(OP_FLD_OF_SIZE(operation->result_size), number);
                } else if (OP_FLAGS(op) & COPF_ASSIGN) {
                    if (OP_FLAGS(op) & COPF_USED)
                        EMIT_FPU_ASSIGNMENT_VALUE(op);
                    else if (OP_FLAGS(op) & COPF_DONE) {
                        if (RIGHT(op) && (OP_FLAGS(RIGHT(op) * 2) & COPF_DEAD) == 0)
                            EMIT_INSN_NO_OPERANDS(OP_FPOP);
                    } else if (operation->flags & OPF_STORES_LEFT)
                        EMIT_INSN_NODE(OPCODE(op), LEFT(op));
                    else
                        EMIT_FPU_OP_ON_OPERAND(OPCODE(op), LEFT(op));
                } else {
                    if (RIGHT(op) && OP_FLAGS(RIGHT(op) * 2) & COPF_FOLDED)
                        EMIT_INSN_NODE(OPCODE(op), RIGHT(op));
                    else if (OPERANDS_SWAPPED)
                        EMIT_INSN_NO_OPERANDS(SWAP_OPERAND_OPCODE(OPCODE(op)));
                    else
                        EMIT_INSN_NO_OPERANDS(OPCODE(op));
                    if ((OP_FLAGS(op) & COPF_USED) == 0)
                        EMIT_INSN_NO_OPERANDS(OP_FPOP);
                }
                OPERANDS_SWAPPED = 0;
                break;
            }
            if (operation->flags & (OPF_VARIABLE | OPF_NO_OPERANDS)) {
                if ((OP_FLAGS(op) & COPF_USED) == 0) {
                    if (count > 1)
                        break;
                    /* the last one, and a jump looks at its value */
                    if ((BLOCK(block, jump) & JUMP_KIND_MASK) == JUMP_JMP || (BLOCK(block, jump) & JUMP_KIND_MASK) == JUMP_NONE)
                        break;
                    EMIT_INSN_NODE_IMM(OP_OF_SIZE(OP_CMP_B, operation->result_size), number, 0);
                    break;
                }
                saved = OP_REGISTER_NUMBER(op);
                OP_REGISTER_NUMBER(op) = REG_NONE;
                EMIT_INSN_REG_NODE(MOVE_OF_SIZE(operation->result_size), saved, number);
                OP_REGISTER_NUMBER(op) = saved;
                break;
            }
            saved = GET_ASSIGNED_REGISTER(LEFT(op));
            if ((OP_FLAGS(op) & COPF_ASSIGN) == 0) {
                if (OP_FLAGS(op) & COPF_USED) {
                    if (RIGHT(op))
                        EMIT_INSN_REG_NODE(OPCODE(op), OP_REGISTER_NUMBER(op), RIGHT(op));
                    else if (LEFT(op))
                        EMIT_INSN_REG(OPCODE(op), OP_REGISTER_NUMBER(op));
                    else
                        EMIT_INSN_NO_OPERANDS(OPCODE(op));
                } else if (RIGHT(op))
                    EMIT_INSN_NODE_NODE(OPCODE(op), LEFT(op), RIGHT(op));
                else if (LEFT(op))
                    EMIT_INSN_NODE(OPCODE(op), LEFT(op));
                else
                    EMIT_INSN_NO_OPERANDS(OPCODE(op));
            } else if (OP_FLAGS(op) & COPF_USED) {
                if (RIGHT(op))
                    EMIT_ASSIGNMENT_VALUE(op, operation);
                else if (LEFT(op))
                    EMIT_INSN_NODE(OPCODE(op), LEFT(op));
                else
                    EMIT_INSN_NO_OPERANDS(OPCODE(op));
            } else if ((OP_FLAGS(op) & COPF_DONE) == 0) {
                if (RIGHT(op)) {
                    EMIT_INSN_NODE_NODE(OPCODE(op), LEFT(op), RIGHT(op));
                    if (IS_THIS_STORE(op))
                        EMIT_INSN_REG_NODE(OP_MOV_W, REG_DS, RIGHT(op));
                } else if (LEFT(op))
                    EMIT_INSN_NODE(OPCODE(op), LEFT(op));
                else
                    EMIT_INSN_NO_OPERANDS(OPCODE(op));
            }
            if (OPTION_DEBUG) {
                /* FFFFh stands for this place */
                register struct RegisterRange near *range;

                for (range = 0; range < REGISTER_RANGES_END; range++) {
                    if (REGISTER_RANGE(range, start) == 0xFFFF)
                        REGISTER_RANGE(range, start) = CODE_POSITION();
                    if (REGISTER_RANGE(range, end) == 0xFFFF)
                        REGISTER_RANGE(range, end) = CODE_POSITION();
                }
            }
        }
    }
    if (WAIT_PENDING) {
        FIRST_OPERAND.kind = 0;
        SECOND_OPERAND.kind = 0;
        EMIT_INSTRUCTION(OP_FWAIT);
        WAIT_PENDING = 0;
    }
    FLUSH_ES_LOAD();
    EMIT_REGISTER_HISTORY(-number);
}

/* an operation that a function of the run-time library does */
static void near pascal EMIT_HELPER_CALL(register OPERATION op, register struct Operation near *operation)
{
    byte saved;

    saved = OP_REGISTER_NUMBER(op);
    OPCODE(op) = OP_VAR_W;
    OP_REGISTER_NUMBER(op) = REG_NONE;
    LEFT(op) = FIND_OR_ADD_VARIABLE(DECLARE_NAMED_GLOBAL(HELPER_NAMES[*(unsigned near *) operation->code], 1), 0, 0x10);
    RIGHT(op) = 0;
    if (MEMORY_MODEL == MODEL_TINY) {
        /* it returns far, and CS is the same */
        EMIT_INSN_REG(OP_PUSH_W, REG_CS);
        EMIT_INSN_NODE(OP_CALL_NEAR, OPERATION_NUMBER);
    } else if (NEAR_HELPER_CALLS)
        EMIT_INSN_NODE(OP_CALL_NEAR, OPERATION_NUMBER);
    else
        EMIT_INSN_NODE(OP_CALL_FAR, OPERATION_NUMBER);
    OP_REGISTER_NUMBER(op) = saved;
}

/* an assignment whose value is used: then it has to go to the register of the operation, too */
static void near pascal EMIT_ASSIGNMENT_VALUE(register OPERATION op, register struct Operation near *operation)
{
    byte right, left;

    right = GET_ASSIGNED_REGISTER(RIGHT(op));
    left = GET_ASSIGNED_REGISTER(LEFT(op));
    if (OPERATIONS[OPCODE(op)].flags & OPF_STORES_LEFT) {
        if ((OP_FLAGS(op) & COPF_DONE) == 0) {
            EMIT_INSN_NODE_NODE(OPCODE(op), LEFT(op), RIGHT(op));
            if (IS_THIS_STORE(op))
                EMIT_INSN_REG_NODE(OP_MOV_W, REG_DS, RIGHT(op));
        }
        if (PENDING_MOVE_TO != REG_NONE) {
            EMIT_INSN_REG_REG(PENDING_MOVE_IS_WORD + OP_MOV_B, PENDING_MOVE_TO, PENDING_MOVE_FROM);
            PENDING_MOVE_TO = REG_NONE;
        }
        if (OP_REGISTER_NUMBER(op) != right)
            if (right != REG_NONE) {
                OPERATION target = OPERATION_AT(LEFT(op));

                if (OPCODE(target) == OP_MEM_HIGH && USES_REGISTER_VARIABLE(1 << OP_REGISTER_NUMBER(op), LEFT(op))) {
                    /* the address of the other half of the value is in this register */
                    PENDING_MOVE_TO = OP_REGISTER_NUMBER(op);
                    PENDING_MOVE_FROM = right;
                    PENDING_MOVE_IS_WORD = operation->result_size - 1;
                } else
                    EMIT_INSN_REG_REG(MOVE_OF_SIZE(operation->result_size), OP_REGISTER_NUMBER(op), right);
            } else
                EMIT_INSN_REG_NODE(MOVE_OF_SIZE(operation->result_size), OP_REGISTER_NUMBER(op), LEFT(op));
    } else if (left != REG_NONE) {
        EMIT_INSN_REG_NODE(OPCODE(op), left, RIGHT(op));
        if (OP_REGISTER_NUMBER(op) != left)
            EMIT_INSN_REG_REG(MOVE_OF_SIZE(operation->result_size), OP_REGISTER_NUMBER(op), left);
    } else if (OP_REGISTER_NUMBER(op) != REG_NONE) {
        EMIT_INSN_NODE_NODE(OPCODE(op), LEFT(op), RIGHT(op));
        EMIT_INSN_REG_NODE(MOVE_OF_SIZE(operation->result_size), OP_REGISTER_NUMBER(op), LEFT(op));
    } else
        EMIT_INSN_REG_NODE(OPCODE(op), left, RIGHT(op));
}

/* the same for the 8087: the value has to stay on its stack */
static void near pascal EMIT_FPU_ASSIGNMENT_VALUE(register OPERATION op)
{
    if (OP_FLAGS(op) & COPF_DONE)
        return;
    if (OPCODE(op) == OP_FSTP_LDBL) {
        OPERATION target = OPERATION_AT(LEFT(op));

        if (OPERATIONS[OPCODE(target)].flags & OPF_VARIABLE) {
            struct Variable near *variable = (struct Variable near *) LEFT(target);

            if (VARIABLE(variable, flags) & VARF_IN_REGISTER) {
                EMIT_INSN_NODE(OP_FST_FLT, LEFT(op));
                return;
            }
        }
        EMIT_INSN_REG(OP_FLD_ST, 0);    /* there is no FST for a long double */
        EMIT_INSN_NODE(OPCODE(op), LEFT(op));
    } else if (FAST_FLOAT)
        EMIT_INSN_NODE(OPCODE(op) - OP_FSTP_FLT + OP_FST_FLT, LEFT(op));
    else {
        EMIT_INSN_NODE(OPCODE(op), LEFT(op));
        EMIT_INSN_NODE(OPCODE(op) - OP_FSTP_FLT + OP_FLD_FLT, LEFT(op));
    }
}

/* the MOV for the result of an operation */
static int near pascal MOVE_FOR(int opcode)
{
    if (OPERATIONS[opcode].result_size != 1)
        return OP_MOV_W;
    return OP_MOV_B;
}

/* what the register allocator wants done before an operation; with the negative number of the last one what comes after it */
static void near pascal EMIT_REGISTER_HISTORY(unsigned number)
{
    while (HISTORY_CURSOR < REGISTER_HISTORY.used && REGISTER_MOVE(HISTORY_CURSOR, before) == number) {
        register OPERATION op = OPERATION_AT(REGISTER_MOVE(HISTORY_CURSOR, value));
        byte reg = REGISTER_MOVE(HISTORY_CURSOR, reg);

        switch (REGISTER_MOVE(HISTORY_CURSOR, action)) {
        case HIST_EXCHANGE:
            EMIT_INSN_REG_REG(OP_XCHG, reg, OP_REGISTER_NUMBER(op));
            OP_REGISTER_NUMBER(REGISTER_MOVE(HISTORY_CURSOR, partner) * 2) = OP_REGISTER_NUMBER(op);
            OP_REGISTER_NUMBER(op) = reg;
            break;
        case HIST_PUSH:
            EMIT_INSN_REG(OP_PUSH_W, OP_REGISTER_NUMBER(op));
            break;
        case HIST_POP:
            OP_REGISTER_NUMBER(op) = reg;
            EMIT_INSN_REG(OP_POP, reg);
            break;
        case HIST_MOVE:
            EMIT_INSN_REG_REG(REGISTER_MOVE(HISTORY_CURSOR, is_word) & 1 ? OP_MOV_W : OP_MOV_B, reg, OP_REGISTER_NUMBER(op));
            OP_REGISTER_NUMBER(op) = reg;
            break;
        case HIST_FPU_SPILL:
            EMIT_INSN_LOCAL(OP_FSTP_LDBL, REGISTER_MOVE(HISTORY_CURSOR, partner));
            break;
        case HIST_FPU_RELOAD:
            EMIT_INSN_LOCAL(OP_FLD_LDBL, REGISTER_MOVE(HISTORY_CURSOR, partner));
            OPERANDS_SWAPPED = reg;
            break;
        }
        HISTORY_CURSOR += sizeof(struct RegisterMove);
    }
}

/* the value on the 8087 stack goes to a variable, and stays */
static void near pascal STORE_FPU_TARGET(register struct Variable near *variable, register OPERATION op)
{
    if (VARIABLE(variable, flags) & VARF_IN_REGISTER)
        EMIT_INSN_REG(OP_FSTP_FLT, VARIABLE(variable, register_) + REGISTER_CLASS(op) - REG_SS);
    else if (VARIABLE(variable, kind) == TK_LDOUBLE) {
        EMIT_INSN_REG(OP_FLD_ST, 0);
        EMIT_INSN_VARIABLE_REG(OP_FSTP_LDBL, (unsigned) variable, REG_NONE);
    } else
        EMIT_INSN_VARIABLE_REG(VARIABLE(variable, kind) - TK_FLOAT + OP_FST_FLT, (unsigned) variable, REG_NONE);
}

/* after an operation: puts its value into the variable of TABLE_80CA, if it has one there */
static void near pascal STORE_TARGET(struct Variable near * near *target, OPERATION op)
{
    if ((unsigned) target < TABLE_80CA.used && TARGET_VARIABLE(target) &&
        ((OP_FLAGS(op) & COPF_DEAD) == 0 || OPCODE(op) == OP_MEM_LOW)) {
        struct Variable near *variable = TARGET_VARIABLE(target);

        if (KIND_FLAGS[VARIABLE(variable, kind)] & KF_REAL)
            STORE_FPU_TARGET(variable, op);
        else
            EMIT_INSN_VARIABLE_REG(MOVE_FOR(OPCODE(op)), (unsigned) variable, OP_REGISTER_NUMBER(op));
    }
}
