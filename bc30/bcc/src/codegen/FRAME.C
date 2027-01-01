/* in BCC: 57 at 0000 */
/* in the IDE: 138 at 0000 */
/* opts in the IDE: -K -b- */
/* FRAME.C: the code at the start and the end of a function, and the places of its variables in the stack: the parameters above BP,
   the other variables below it, then the registers that are saved */
#include "OUTPUT.H"
#include "OPTIONS.H"
#include "SYMCLASS.H"

#define PUSH(reg)       EMIT_INSN_REG(OP_PUSH_W, reg)
#define POP(reg)        EMIT_INSN_REG(OP_POP, reg)
#define MOVE(to, from)  EMIT_INSN_REG_REG(OP_MOV_W, to, from)

/* for Windows: gets the value for DS into AX */
static void near pascal EMIT_WINDOWS_DS_LOAD(void)
{
    switch (WINDOWS_MODE) {
    case WIN_EXPLICIT:
        if (CODE_FUNCTION.flags & CF_EXPORT) {
            MOVE(REG_AX, REG_DS);
            EMIT_INSN_NO_OPERANDS(OP_NOP);
            break;
        } else if (CODE_FUNCTION.flags & CF_LOAD_DS) {
            MOVE(REG_AX, REG_SS);
            EMIT_INSN_NO_OPERANDS(OP_NOP);
        }
        break;
    case WIN_EXPORT_ALL:
        MOVE(REG_AX, REG_DS);
        EMIT_INSN_NO_OPERANDS(OP_NOP);
        break;
    case WIN_DLL:
        EMIT_LOAD_DGROUP(REG_AX);
        break;
    case WIN_SMART:
        MOVE(REG_AX, REG_SS);
        EMIT_INSN_NO_OPERANDS(OP_NOP);
        break;
    case WIN_DLL_EXPLICIT:
        if (CODE_FUNCTION.flags & (CF_LOAD_DS | CF_EXPORT))
            EMIT_LOAD_DGROUP(REG_AX);
        break;
    }
}

/* whether the function sets DS from AX */
static int near pascal SETS_DS(void)
{
    switch (WINDOWS_MODE) {
    case WIN_EXPORT_ALL:
    case WIN_DLL:
    case WIN_SMART:
        return CODE_FUNCTION.flags & CF_FAR;
    case WIN_EXPLICIT:
    case WIN_DLL_EXPLICIT:
        return CODE_FUNCTION.flags & CF_FAR && CODE_FUNCTION.flags & (CF_LOAD_DS | CF_EXPORT);
    }
    return 0;
}

#define RESERVE_LOCALS() \
    if (CODE_FUNCTION.locals_size) \
        EMIT_INSN_REG_IMM(OP_SUB_W, REG_SP, CODE_FUNCTION.locals_size)
#define CALL_HELPER(opcode) \
    call = NEW_VARIABLE_OPERATION(opcode, name, 0, 16); \
    OP_REG(call * 2) = REG_NONE; \
    EMIT_INSN_NODE(opcode, call)

/* for Windows: the frame, DS, the variables and SI and DI */
static void near pascal EMIT_FRAME_SETUP(void)
{
    SYMBOL name;
    unsigned call;

    if (CODE_FUNCTION.flags & CF_FAR ? 1 :
        CODE_FUNCTION.locals_size || CODE_FUNCTION.params_size || CODEGEN_FLAGS & CGF_USES_VARARGS || STACK_BALANCE_NEEDED ||
        STANDARD_FRAME) {
        CODE_FUNCTION.header_size = 2;
        if (CODE_FUNCTION.flags & CF_FAR)
            EMIT_INSN_REG(OP_INC_W, REG_BP);
        PUSH(REG_BP);
        MOVE(REG_BP, REG_SP);
        SP_OFFSET = 0;
        if (SETS_DS()) {
            PUSH(REG_DS);
            PUSHED_REGISTERS_SIZE += 2;
            MOVE(REG_DS, REG_AX);
        }
#ifndef IDE
        else if (THIS_CHANGES_DS()) {
            PUSH(REG_DS);
            PUSHED_REGISTERS_SIZE += 2;
        }
#endif
        if (OPTION_STACK_CHECK) {
            EMIT_INSN_REG_IMM(OP_MOV_W, REG_AX, CODE_FUNCTION.locals_size);
            if (MEMORY_MODEL == MODEL_SMALL || MEMORY_MODEL == MODEL_COMPACT) {
                name = DECLARE_NAMED_GLOBAL("N_CHKSTK@", 1);
                CALL_HELPER(OP_CALL_NEAR);
            } else {
                name = DECLARE_NAMED_GLOBAL("F_CHKSTK@", 1);
                CALL_HELPER(OP_CALL_FAR);
            }
        } else
            RESERVE_LOCALS();
        CODE_FUNCTION.flags |= CF_FRAME;
    } else
        CODE_FUNCTION.flags &= ~CF_FRAME;
    if (USED_REGISTERS & REGS_SI) {
        PUSH(REG_SI);
        PUSHED_REGISTERS_SIZE += 2;
    }
    if (USED_REGISTERS & REGS_DI) {
        PUSH(REG_DI);
        PUSHED_REGISTERS_SIZE += 2;
    }
}

static void near pascal EMIT_PARAM_MOVES(void);

/* _saveregs: all registers, as PUSHA has them, and DS and ES */
#define SAVE_ALL_REGISTERS() \
    CODE_FUNCTION.header_size = 20; \
    USED_REGISTERS |= REGS_SI_DI; \
    PUSH(REG_AX); \
    PUSH(REG_CX); \
    PUSH(REG_DX); \
    PUSH(REG_BX); \
    PUSH(REG_SP); \
    PUSH(REG_BP); \
    PUSH(REG_SI); \
    PUSH(REG_DI); \
    PUSH(REG_DS); \
    PUSH(REG_ES); \
    if (CODE_FUNCTION.flags & CF_LOAD_DS) { \
        EMIT_LOAD_DGROUP(REG_BP); \
        MOVE(REG_DS, REG_BP); \
    } \
    MOVE(REG_BP, REG_SP); \
    SP_OFFSET = 0; \
    RESERVE_LOCALS(); \
    CODE_FUNCTION.flags |= CF_FRAME

/* what follows when the frame is there */
#define FINISH_PROLOGUE() \
    EMIT_FPU_SLOT_FILLS(); \
    if (CODE_FUNCTION.outer_scope) { \
        ASSIGN_PARAM_OFFSETS(); \
        if (OPTION_DEBUG && ASSEMBLY_OUTPUT) \
            EMIT_PARAMETERS_DEBUG(); \
        EMIT_PARAM_MOVES(); \
    } \
    if (CODE_FUNCTION.flags & CF_FRAME) \
        MARK_ASSIGNED(CODE_FUNCTION.symbol)

static void near pascal EMIT_WINDOWS_PROLOGUE(void)
{
    if (CODE_FUNCTION.flags & CF_FAR)
        EMIT_WINDOWS_DS_LOAD();
    if (CODE_FUNCTION.flags & CF_SAVE_ALL) {
        SAVE_ALL_REGISTERS();
    } else
        EMIT_FRAME_SETUP();
    FINISH_PROLOGUE();
}

static void near pascal EMIT_FRAME_TEARDOWN(void);

/* _saveregs: the result goes into the places of AX and DX, and all registers come back. BX is taken twice: the first time it is
   the SP that PUSHA would have saved. */
#define RESTORE_ALL_REGISTERS() \
    register unsigned registers; \
    \
    registers = 1; \
    switch (KIND_OF_TYPE(CODE_FUNCTION.result)) { \
    default: \
        break; \
    case TK_STRUCT: { \
        unsigned size = TYPE_SIZE(CODE_FUNCTION.result); \
\
        if (size <= 4 && size > 2) \
            registers |= 4; \
        else if (CODE_FUNCTION.flags & CF_FAR) \
            registers |= 4; \
        break; \
    } \
    case TK_LONG: case TK_ULONG: case TK_FAR_PTR: case TK_HUGE_PTR: \
        registers |= 4; \
        break; \
    case TK_FLOAT: case TK_DOUBLE: case TK_LDOUBLE: case TK_VOID: \
        registers = 0; \
        break; \
    } \
    if (registers) { \
        EMIT_INSN_STACK_REG(OP_MOV_W, CODE_FUNCTION.header_size - 2, REG_AX); \
        if (registers & 4) \
            EMIT_INSN_STACK_REG(OP_MOV_W, CODE_FUNCTION.header_size - 4, REG_DX); \
    } \
    MOVE(REG_SP, REG_BP); \
    POP(REG_ES); \
    POP(REG_DS); \
    POP(REG_DI); \
    POP(REG_SI); \
    POP(REG_BP); \
    POP(REG_BX); \
    POP(REG_BX); \
    POP(REG_DX); \
    POP(REG_CX); \
    POP(REG_AX); \
    { \
        unsigned opcode = CODE_FUNCTION.flags & CF_FAR ? OP_RETF : OP_RET; \
\
        RETURN(opcode); \
    }

#define TAKES_PARAMS() (CODE_FUNCTION.convention == 2 || CODE_FUNCTION.convention == 3)
#define RETURN(opcode) \
    if (TAKES_PARAMS() && CODE_FUNCTION.params_size) \
        EMIT_INSN_REG_IMM(opcode, REG_CS, CODE_FUNCTION.params_size); \
    else \
        EMIT_INSN_NO_OPERANDS(opcode)
#define DROP_FPU_SLOTS() EMIT_FPU_SLOT_DROPS(KIND_FLAGS[KIND_OF_TYPE(CODE_FUNCTION.result)] & KF_REAL)

static void near pascal EMIT_WINDOWS_EPILOGUE(register int is_last)
{
    unsigned locals_size;

    if (!is_last)
        locals_size = CODE_FUNCTION.locals_size;
    if (CODE_FUNCTION.flags & CF_SAVE_ALL) {
        RESTORE_ALL_REGISTERS();
    } else {
        register unsigned item = CODE_FUNCTION.flags & CF_FAR ? OP_RETF : OP_RET;

        if (USED_REGISTERS & REGS_DI)
            POP(REG_DI);
        if (USED_REGISTERS & REGS_SI)
            POP(REG_SI);
#ifdef IDE
        if (SETS_DS()) {
#else
        if (SETS_DS() || THIS_CHANGES_DS()) {
#endif
            if (CODE_FUNCTION.locals_size)
                EMIT_INSN_REG_STACK(OP_LEA, REG_SP, -2);
            POP(REG_DS);
            CODE_FUNCTION.locals_size = 0;
        }
        DROP_FPU_SLOTS();
        EMIT_FRAME_TEARDOWN();
        if (CODE_FUNCTION.flags & CF_FAR)
            EMIT_INSN_REG(OP_DEC_W, REG_BP);
        RETURN(item);
    }
    if (!is_last)
        CODE_FUNCTION.locals_size = locals_size;
}

void far pascal EMIT_PROLOGUE(void)
{
#ifndef IDE
    SYMBOL name;
    unsigned call;
#endif

    if (OPTION_DEBUG || OPTION_LINE_NUMBERS || ASSEMBLY_OUTPUT)
        EMIT_LINE_NUMBER(CODE_FUNCTION.file, CODE_FUNCTION.line);
    PUSHED_REGISTERS_SIZE = 0;
    PLACE_SYMBOL(CODE_FUNCTION.symbol);
    CODE_FUNCTION.code_start = (unsigned) SEGMENT(SELECTED_SEGMENT, size);
    if (CODE_FUNCTION.outer_scope && OPTION_DEBUG)
        ENTER_DEBUG_SCOPE();
    CODE_FUNCTION.header_size = 0;
    USED_REGISTERS |= CLAIMED_REGISTERS;
    if (WINDOWS_MODE && CODE_FUNCTION.convention != 4) {
        EMIT_WINDOWS_PROLOGUE();
        return;
    }
    if (CODE_FUNCTION.convention == 4) {                /* an interrupt function */
        CODE_FUNCTION.flags |= CF_FAR;
        CODE_FUNCTION.header_size = 18;
        USED_REGISTERS |= REGS_SI_DI;
        PUSH(REG_AX);
        PUSH(REG_BX);
        PUSH(REG_CX);
        PUSH(REG_DX);
        PUSH(REG_ES);
        PUSH(REG_DS);
        PUSH(REG_SI);
        PUSH(REG_DI);
        PUSH(REG_BP);
        EMIT_LOAD_DGROUP(REG_BP);
        MOVE(REG_DS, REG_BP);
        if (CODE_FUNCTION.locals_size || CODE_FUNCTION.params_size || STACK_BALANCE_NEEDED || STANDARD_FRAME) {
            MOVE(REG_BP, REG_SP);
            SP_OFFSET = 0;
        }
        RESERVE_LOCALS();
        CODE_FUNCTION.flags |= CF_FRAME;
    } else if (CODE_FUNCTION.flags & CF_SAVE_ALL) {
        SAVE_ALL_REGISTERS();
    } else {
        if (CODE_FUNCTION.locals_size || CODE_FUNCTION.params_size || CODEGEN_FLAGS & CGF_USES_VARARGS ||
            STACK_BALANCE_NEEDED || OPTION_OVERLAY_CODE && CODE_FUNCTION.flags & CF_FAR || STANDARD_FRAME) {
            CODE_FUNCTION.header_size = 2;
            if (TARGET_CPU && !OPTIMIZE_SPEED && !SIGNED_OVERLAY_CODE && CODE_FUNCTION.locals_size > 0) {
                EMIT_INSN_REG_IMM(OP_ENTER, REG_CS, CODE_FUNCTION.locals_size);         /* REG_CS has no meaning here */
                SP_OFFSET = 0;
            } else {
                if (OPTION_OVERLAY_CODE == 1 && CODE_FUNCTION.flags & CF_OVERLAY ||
                    OPTION_OVERLAY_CODE == 2 && CODE_FUNCTION.flags & CF_FAR)
                    EMIT_INSN_REG(OP_INC_W, REG_BP);
                PUSH(REG_BP);
                MOVE(REG_BP, REG_SP);
                SP_OFFSET = 0;
                RESERVE_LOCALS();
            }
            CODE_FUNCTION.flags |= CF_FRAME;
        } else
            CODE_FUNCTION.flags &= ~CF_FRAME;
        if (USED_REGISTERS & REGS_SI) {
            PUSH(REG_SI);
            PUSHED_REGISTERS_SIZE += 2;
        }
        if (USED_REGISTERS & REGS_DI) {
            PUSH(REG_DI);
            PUSHED_REGISTERS_SIZE += 2;
        }
        if (CODE_FUNCTION.flags & CF_LOAD_DS || MEMORY_MODEL == MODEL_HUGE) {
            PUSH(REG_DS);
            PUSHED_REGISTERS_SIZE += 2;
            if (CODE_FUNCTION.flags & CF_KEEP_AX) {
                PUSH(REG_AX);
                EMIT_LOAD_DGROUP(REG_AX);
                MOVE(REG_DS, REG_AX);
                POP(REG_AX);
            } else {
                EMIT_LOAD_DGROUP(REG_AX);
                MOVE(REG_DS, REG_AX);
            }
        }
#ifndef IDE
        else if (THIS_CHANGES_DS()) {
            PUSH(REG_DS);
            PUSHED_REGISTERS_SIZE += 2;
        }
        if (PROFILE_OPTION) {
            name = DECLARE_NAMED_GLOBAL("__MCOUNT", 1);
            if (CODEGEN_FLAGS & CGF_DEFAULT_CODE) {
                if (SIGNED_MODEL > MODEL_MEDIUM)
                    PUSH(REG_CS);
                CALL_HELPER(OP_CALL_NEAR);
            } else {
                CALL_HELPER(OP_CALL_FAR);
            }
        }
#endif
    }
    FINISH_PROLOGUE();
}

static void near pascal EMIT_FRAME_TEARDOWN(void)
{
    if (CODE_FUNCTION.locals_size) {
        if (TARGET_CPU == 0) {
            MOVE(REG_SP, REG_BP);
            POP(REG_BP);
        } else
            EMIT_INSN_NO_OPERANDS(OP_LEAVE);
    } else if (CODE_FUNCTION.flags & CF_FRAME)
        POP(REG_BP);
    else
        return;
}

/* the end of a function. It can return in several places; 'is_last' is 0 for all but the one at the end of the code. */
void far pascal EMIT_EPILOGUE(int file, int line, register int is_last)
{
    int sp_offset = SP_OFFSET;

    if (is_last && (OPTION_DEBUG || OPTION_LINE_NUMBERS || ASSEMBLY_OUTPUT))
        EMIT_LINE_NUMBER(file, line);
    if (WINDOWS_MODE && CODE_FUNCTION.convention != 4)
        EMIT_WINDOWS_EPILOGUE(is_last);
    else if (CODE_FUNCTION.convention == 4) {
        DROP_FPU_SLOTS();
        EMIT_FRAME_TEARDOWN();
        POP(REG_DI);
        POP(REG_SI);
        POP(REG_DS);
        POP(REG_ES);
        POP(REG_DX);
        POP(REG_CX);
        POP(REG_BX);
        POP(REG_AX);
        EMIT_INSN_NO_OPERANDS(OP_IRET);
    } else if (CODE_FUNCTION.flags & CF_SAVE_ALL) {
        RESTORE_ALL_REGISTERS();
    } else {
        unsigned item;

        if (CODEGEN_FLAGS & CGF_SP_MOVED) {
            if (PUSHED_REGISTERS_SIZE)
                EMIT_INSN_REG_STACK(OP_LEA, REG_SP, -(PUSHED_REGISTERS_SIZE + CODE_FUNCTION.locals_size));
            if (is_last)
                CODEGEN_FLAGS &= ~CGF_SP_MOVED;
        }
#ifdef IDE
        if (CODE_FUNCTION.flags & CF_LOAD_DS || MEMORY_MODEL == MODEL_HUGE)
#else
        if (CODE_FUNCTION.flags & CF_LOAD_DS || MEMORY_MODEL == MODEL_HUGE || THIS_CHANGES_DS())
#endif
            POP(REG_DS);
        if (USED_REGISTERS & REGS_DI)
            POP(REG_DI);
        if (USED_REGISTERS & REGS_SI)
            POP(REG_SI);
        DROP_FPU_SLOTS();
        EMIT_FRAME_TEARDOWN();
        if ((CODE_FUNCTION.locals_size || CODE_FUNCTION.flags & CF_FRAME) &&
            (OPTION_OVERLAY_CODE == 1 && CODE_FUNCTION.flags & CF_OVERLAY ||
             OPTION_OVERLAY_CODE == 2 && CODE_FUNCTION.flags & CF_FAR))
            EMIT_INSN_REG(OP_DEC_W, REG_BP);
        item = CODE_FUNCTION.flags & CF_FAR ? OP_RETF : OP_RET;
        RETURN(item);
    }
    if (is_last) {
        if (CODE_FUNCTION.outer_scope && OPTION_DEBUG) {
            LEAVE_DEBUG_SCOPE(OUTER_SCOPE_END);
            LEAVE_DEBUG_SCOPE(0xFFFE);
        }
        END_FUNCTION();
    } else
        SP_OFFSET = sp_offset;
}

/* for the next function */
void far pascal CLEAR_VARIABLE_TABLE(void)
{
    VARIABLES.free = 0;
    VARIABLES.used = 2;
    STACK_BALANCE_NEEDED = 0;
}

#define NO_STACK_PLACE 0x40             /* in Variable.flags */
#define NEXT_VARIABLE(variable) variable += sizeof(struct Variable)

/* gives the variables of a scope their places, downward from 'offset': with 'large' 0 those of up to 10 bytes, and the parameters
   that come in registers; with 1 the larger ones. The scopes in it follow, each from the same place on. Returns how much room
   they all take. */
unsigned far pascal ASSIGN_LOCAL_OFFSETS(unsigned block, unsigned offset, int large)
{
    register unsigned variable, size;
    unsigned inner, deepest;

    if (!large)
        for (variable = 2; variable < VARIABLES.used; NEXT_VARIABLE(variable)) {
            if (VARIABLE(variable, storage) != SC_PARAM)
                continue;
            if (VARIABLE(variable, preferred_register) == REG_NONE)
                continue;
            if (VARIABLE(variable, flags) & VARF_IN_REGISTER || VARIABLE(variable, flags) & NO_STACK_PLACE)
                continue;
            if (VARIABLE(variable, type) && VARIABLE(variable, kind) > TK_HUGE_PTR)
                size = TYPE_SIZE(VARIABLE(variable, type));
            else
                size = (char) KIND_SIZES[VARIABLE(variable, kind)].size;
            VARIABLE(variable, offset) = offset - size;
            if (VARIABLE(variable, kind) > TK_UCHAR)
                VARIABLE(variable, offset) &= ~1;
            if (VARIABLE(variable, symbol))
                SET_SYMBOL_OFFSET(VARIABLE(variable, symbol), VARIABLE(variable, offset));
            offset = VARIABLE(variable, offset);
        }
    for (variable = 2; variable < VARIABLES.used; NEXT_VARIABLE(variable)) {
        if (VARIABLE(variable, scope) != block)
            continue;
        if (VARIABLE(variable, storage) != SC_AUTO)
            continue;
        if (VARIABLE(variable, use_count) == 0 || VARIABLE(variable, flags) & VARF_IN_REGISTER ||
            VARIABLE(variable, flags) & NO_STACK_PLACE)
            continue;
        if (VARIABLE(variable, kind) == TK_ARRAY)
            VARIABLE(variable, type) = SYMBOL_TYPE(VARIABLE(variable, symbol));
        if (VARIABLE(variable, type) && VARIABLE(variable, kind) > TK_HUGE_PTR)
            size = TYPE_SIZE(VARIABLE(variable, type));
        else
            size = (char) KIND_SIZES[VARIABLE(variable, kind)].size;
        if (size > 10) {
            if (!large)
                continue;
        } else if (large)
            continue;
        VARIABLE(variable, offset) = offset - size;
        if (VARIABLE(variable, kind) > TK_UCHAR)
            VARIABLE(variable, offset) &= ~1;
        if (VARIABLE(variable, symbol))
            SET_SYMBOL_OFFSET(VARIABLE(variable, symbol), VARIABLE(variable, offset));
        offset = VARIABLE(variable, offset);
    }
    deepest = -offset;
    inner = BLOCK_INFO(block, u.scope.inner);
    while (inner) {
        size = ASSIGN_LOCAL_OFFSETS(inner, offset, large);
        if (size > deepest)
            deepest = size;
        inner = BLOCK_INFO(inner, u.scope.sibling);
    }
    CODE_FUNCTION.locals_size = deepest + 1 & ~1;
    return deepest;
}

/* a float without a prototype comes as a double */
#define IS_PROMOTED_FLOAT(variable) (VARIABLE(variable, kind) == TK_FLOAT && !CODE_FUNCTION.params)

/* how much room the parameters in the stack take, each of them whole words */
void far pascal COMPUTE_PARAMS_SIZE(void)
{
    register unsigned variable, total = 0;

    for (variable = 2; variable < VARIABLES.used; NEXT_VARIABLE(variable)) {
        if (VARIABLE(variable, storage) != SC_PARAM)
            continue;
        if (VARIABLE(variable, preferred_register) != REG_NONE)
            continue;
        if (IS_PROMOTED_FLOAT(variable))
            total += 8;
        else {
            if (VARIABLE(variable, kind) <= TK_ULONG)
                total += (unsigned) TYPE_SIZE(TYPE_OF_KIND(VARIABLE(variable, kind)));
            else
                total += (unsigned) TYPE_SIZE(VARIABLE(variable, type));
            if (total & 1)
                total++;
        }
    }
    CODE_FUNCTION.params_size = total;
}

/* gives the parameters their places; the first one of a pascal function is the farthest */
void far pascal ASSIGN_PARAM_OFFSETS(void)
{
    register unsigned variable;
    TYPE type;
    int size;
    unsigned position, base;

    if (CODE_FUNCTION.convention == 4)
        base = 0;
    else {
        if (CODE_FUNCTION.flags & CF_FAR)
            base = 4;
        else
            base = 2;
        base += CODE_FUNCTION.header_size;
    }
    PARAMS_OFFSET = base;
    if (TAKES_PARAMS())
        position = CODE_FUNCTION.params_size;
    else
        position = 0;
    for (variable = 2; variable < VARIABLES.used; NEXT_VARIABLE(variable)) {
        if (VARIABLE(variable, storage) != SC_PARAM)
            continue;
        if (VARIABLE(variable, preferred_register) != REG_NONE)
            continue;
        type = VARIABLE(variable, type);
        if (IS_PROMOTED_FLOAT(variable))
            size = 8;
        else {
            if (VARIABLE(variable, kind) <= TK_ULONG)
                type = TYPE_OF_KIND(VARIABLE(variable, kind));
            size = TYPE_SIZE(type);
            if (size & 1)
                size++;
        }
        if (TAKES_PARAMS()) {
            position -= size;
            VARIABLE(variable, offset) = position + base;
            if (VARIABLE(variable, symbol))
                SET_SYMBOL_OFFSET(VARIABLE(variable, symbol), VARIABLE(variable, offset));
        } else {
            VARIABLE(variable, offset) = position + base;
            if (VARIABLE(variable, symbol))
                SET_SYMBOL_OFFSET(VARIABLE(variable, symbol), VARIABLE(variable, offset));
            position += size;
        }
    }
}

static void near pascal MOVE_PARAM(unsigned variable);

/* the parameters get to where the function wants them: from registers to the stack or to other registers, and from the stack to
   registers */
static void near pascal EMIT_PARAM_MOVES(void)
{
    register unsigned variable;
    unsigned first, second, index;
    byte reg, from, to;
    unsigned moves[4];
    int moved, i;
    unsigned taken = 0;                 /* registers with a parameter that has to move yet */
    int count = 0;
    unsigned range;

    for (variable = 2; variable < VARIABLES.used; NEXT_VARIABLE(variable)) {
        if (VARIABLE(variable, storage) != SC_PARAM)
            continue;
        if (VARIABLE(variable, flags) & VARF_IN_REGISTER)
            continue;
        if (IS_PROMOTED_FLOAT(variable)) {
            first = NEW_VARIABLE_OPERATION(OP_VAR_DBL, VARIABLE(variable, symbol), 0, 0);
            OP_REG(first * 2) = REG_NONE;
            second = NEW_VARIABLE_OPERATION(OP_VAR_FLT, VARIABLE(variable, symbol), 0, 0);
            OP_REG(second * 2) = REG_NONE;
            EMIT_INSN_NODE(OP_FLD_DBL, first);
            EMIT_INSN_NODE(OP_FSTP_FLT, second);
            EMIT_INSN_NO_OPERANDS(OP_FWAIT);
        } else if (VARIABLE(variable, preferred_register) != REG_NONE) {
            first = NEW_VARIABLE_OPERATION(OP_VAR_W, VARIABLE(variable, symbol), 0, 0);
            index = first * 2;
            LEFT(index) = variable;
            OP_REG(index) = REG_NONE;
            switch (VARIABLE(variable, kind)) {
            case TK_CHAR: case TK_UCHAR:
                OPCODE(index) = OP_VAR_B;
                EMIT_INSN_NODE_REG(OP_MOV_B, first, VARIABLE(variable, preferred_register));
                break;
            case TK_LONG: case TK_ULONG:
                EMIT_INSN_NODE_REG(OP_MOV_W, first, REG_AX);
                RIGHT(index) += 2;
                EMIT_INSN_NODE_REG(OP_MOV_W, first, REG_DX);
                break;
            default:
                EMIT_INSN_NODE_REG(OP_MOV_W, first, VARIABLE(variable, preferred_register));
            }
        }
    }
    for (variable = 2; variable < VARIABLES.used; NEXT_VARIABLE(variable)) {
        if (VARIABLE(variable, storage) != SC_PARAM)
            continue;
        if ((VARIABLE(variable, flags) & VARF_IN_REGISTER) == 0)
            continue;
        if (VARIABLE(variable, preferred_register) == REG_NONE)
            continue;
        if (VARIABLE(variable, preferred_register) == VARIABLE(variable, register_))
            continue;
        moves[count++] = variable;
    }
    for (i = 0; i < count; i++) {
        variable = moves[i];
        taken |= 1 << VARIABLE(variable, preferred_register);
    }
    for (;;) {
        /* those whose new register is free */
        do {
            moved = 0;
            for (i = 0; i < count; i++) {
                variable = moves[i];
                if (!(1 << VARIABLE(variable, register_) & taken)) {
                    MOVE_PARAM(variable);
                    taken &= ~(1 << VARIABLE(variable, preferred_register));
                    moves[i] = moves[count - 1];
                    count--;
                    moved = 1;
                }
            }
        } while (moved);
        if (!count)
            break;
        /* a ring: one exchange, and the one that was in the other register is now in this one */
        variable = moves[count - 1];
        to = VARIABLE(variable, register_);
        from = VARIABLE(variable, preferred_register);
        EMIT_INSN_REG_REG(OP_XCHG, to, from);
        count--;
        taken &= ~(1 << to);
        for (i = 0; i < count; i++) {
            variable = moves[i];
            if (VARIABLE(variable, preferred_register) == to) {
                if (VARIABLE(variable, register_) == from) {
                    moves[i] = moves[count - 1];
                    count--;
                    taken &= ~(1 << from);
                }
                VARIABLE(variable, preferred_register) = from;
                break;
            }
        }
    }
    for (variable = 2; variable < VARIABLES.used; NEXT_VARIABLE(variable)) {
        if (VARIABLE(variable, storage) != SC_PARAM)
            continue;
        if ((VARIABLE(variable, flags) & VARF_IN_REGISTER) == 0)
            continue;
        if (VARIABLE(variable, preferred_register) != REG_NONE)
            continue;
        reg = VARIABLE(variable, register_);
        VARIABLE(variable, flags) &= ~VARF_IN_REGISTER;         /* for the moment it is in the stack */
        if (KIND_FLAGS[VARIABLE(variable, kind)] & KF_REAL) {
            int kind = VARIABLE(variable, kind);

            if (IS_PROMOTED_FLOAT(variable))
                kind = TK_DOUBLE;
            EMIT_INSN_LOCAL(kind + (OP_FLD_FLT - TK_FLOAT), variable);
            EMIT_INSN_REG(OP_FSTP_FLT, reg + 0xF1);
        } else if (VARIABLE(variable, kind) > TK_UCHAR) {
            second = NEW_VARIABLE_OPERATION(OP_VAR_W, VARIABLE(variable, symbol), 0, 0);
            index = second * 2;
            LEFT(index) = variable;
            OP_REG(index) = REG_NONE;
#ifndef IDE
            if (HAS_THIS_IN_REGISTER() && variable == THIS_VARIABLE) {
                if (MEMORY_MODEL != MODEL_LARGE)
                    EMIT_INSN_REG_NODE(OP_MOV_W, reg, second);
                else
                    EMIT_INSN_REG_NODE(OP_LDS, reg, second);
            } else
#endif
                EMIT_INSN_REG_NODE(OP_MOV_W, reg, second);
        } else {
            second = NEW_VARIABLE_OPERATION(OP_VAR_B, VARIABLE(variable, symbol), 0, 0);
            OP_REG(second * 2) = REG_NONE;
            EMIT_INSN_REG_NODE(OP_MOV_B, reg, second);
        }
        VARIABLE(variable, flags) |= VARF_IN_REGISTER;
        range = TABLE_EXTEND(&REGISTER_DATA, sizeof(struct LiveRange));
        LIVE_RANGE(range, variable) = variable;
        LIVE_RANGE(range, first) = (unsigned) SEGMENT(SELECTED_SEGMENT, size) - CODE_FUNCTION.code_start;
        LIVE_RANGE(range, last) = 0;
    }
}

/* a parameter that came in a register goes to the one that the function has it in */
static void near pascal MOVE_PARAM(register unsigned variable)
{
    byte reg = VARIABLE(variable, register_);

    if (VARIABLE(variable, kind) > TK_UCHAR)
        EMIT_INSN_REG_REG(OP_MOV_W, reg, VARIABLE(variable, preferred_register));
    else
        EMIT_INSN_REG_REG(OP_MOV_B, reg, VARIABLE(variable, preferred_register));
}
