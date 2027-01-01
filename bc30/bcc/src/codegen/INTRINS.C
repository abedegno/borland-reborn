/* in BCC: 64 at 0000 */
/* in the IDE: 145 at 0000 */
/* opts in the IDE: -K -b- -d */
/* opts: -d */
/* INTRINS.C: functions that the compiler makes code for instead of a call (-Oi), and __emit__. Most of them become string
   instructions. The registers that these need are loaded with operations like OP_TO_CX; then the code names them as operands. */
#include "CODE.H"
#include "RTL.H"
#include "OPTIONS.H"
#include "MSG.H"
#include "SYMCLASS.H"

/* the functions, by INTRINSIC_... 255 parameters: any number of any kind */
struct Intrinsic INTRINSICS[] = {
    { "__int__", TK_VOID, 0, 1, 0, { TK_INT } },
    { "__abs__", TK_INT, 0, 1, 0, { TK_INT } },
    { "__outportb__", TK_VOID, 0, 2, 0, { TK_INT, TK_UCHAR } },
    { "__inportb__", TK_UCHAR, 0, 1, 0, { TK_INT } },
    { "__outportw__", TK_VOID, 0, 2, 0, { TK_INT, TK_UINT } },
    { "__inportw__", TK_UINT, 0, 1, 0, { TK_INT } },
    { "__emit__", TK_VOID, 0, 255, 0 },
    { "__memchr__", TK_FAR_PTR, TK_VOID, 3, 0, { TK_FAR_PTR, TK_INT, TK_UINT } },
    { "__memcmp__", TK_INT, 0, 3, 0, { TK_FAR_PTR, TK_FAR_PTR, TK_UINT } },
    { "__memcpy__", TK_FAR_PTR, TK_VOID, 3, 0, { TK_FAR_PTR, TK_FAR_PTR, TK_UINT } },
    { "__memset__", TK_FAR_PTR, TK_VOID, 3, 0, { TK_FAR_PTR, TK_INT, TK_UINT } },
    { "__stpcpy__", TK_FAR_PTR, TK_CHAR, 2, 0, { TK_FAR_PTR, TK_FAR_PTR } },
    { "__strcat__", TK_FAR_PTR, TK_CHAR, 2, 0, { TK_FAR_PTR, TK_FAR_PTR } },
    { "__strchr__", TK_FAR_PTR, TK_CHAR, 2, 0, { TK_FAR_PTR, TK_INT } },
    { "__strcmp__", TK_INT, 0, 2, 0, { TK_FAR_PTR, TK_FAR_PTR } },
    { "__strcpy__", TK_FAR_PTR, TK_CHAR, 2, 0, { TK_FAR_PTR, TK_FAR_PTR } },
    { "__strlen__", TK_UINT, 0, 1, 0, { TK_FAR_PTR } },
    { "__strncat__", TK_FAR_PTR, TK_CHAR, 3, 0, { TK_FAR_PTR, TK_FAR_PTR, TK_UINT } },
    { "__strncmp__", TK_INT, 0, 3, 0, { TK_FAR_PTR, TK_FAR_PTR, TK_UINT } },
    { "__strncpy__", TK_FAR_PTR, TK_CHAR, 3, 0, { TK_FAR_PTR, TK_FAR_PTR, TK_UINT } },
    { "__strnset__", TK_FAR_PTR, TK_CHAR, 3, 0, { TK_FAR_PTR, TK_INT, TK_UINT } },
    { "__strrchr__", TK_FAR_PTR, TK_CHAR, 2, 0, { TK_FAR_PTR, TK_INT } },
    { "__strset__", TK_FAR_PTR, TK_CHAR, 2, 0, { TK_FAR_PTR, TK_INT } },
    { "__rotl__", TK_UINT, 0, 2, 0, { TK_UINT, TK_INT } },
    { "__rotr__", TK_UINT, 0, 2, 0, { TK_UINT, TK_INT } },
    { "__fabs__", TK_DOUBLE, 0, 1, 0, { TK_DOUBLE } },
    { "__alloca__", TK_FAR_PTR, TK_VOID, 1, 0, { TK_UINT } },
    { 0 }
};

static void near pascal EMIT_INLINE_ARGUMENTS(EXPR node);
static void near pascal CHECK_EMIT_ARGUMENT_LIST(EXPR node);

/* short forms for operands */
#define REGISTER(reg)   NEW_OPERATION(OP_REG_W, 0, reg, 0)
#define WORD(number)    NEW_CONSTANT_OPERATION(OP_CONST_W, number)
#define BYTE(number)    NEW_CONSTANT_OPERATION(OP_CONST_B, number)

/* brings a value into a register */
unsigned far pascal LOAD_REGISTER(enum Register reg, unsigned value)
{
    byte op;

    switch (reg) {
    case REG_AX:
        op = OP_TO_AX;
        break;
    case REG_BX:
        op = OP_TO_BX_ES;
        break;
    case REG_CX:
        op = OP_TO_CX;
        break;
    case REG_DX:
        op = OP_TO_DX;
        break;
    case REG_DI:
        op = OP_TO_DI_ES;
        break;
    case REG_ES:
        return NEW_OPERATION(OP_TO_DI_ES, 0, 0, value);
    }
    return NEW_OPERATION(op, 0, value, 0);
}

/* the same; 'loaded' says that other registers of the instruction have their values already, so that only a MOV can come now */
static unsigned near pascal LOAD_REGISTER_LATE(enum Register reg, unsigned value, int loaded)
{
    if (!loaded)
        return LOAD_REGISTER(reg, value);
    return NEW_OPERATION(OP_MOV_W, COPF_ASSIGN, REGISTER(reg), value);
}

/* ES:DI */
void far pascal LOAD_DESTINATION(struct Value address)
{
    if (!address.high)
        address.high = REGISTER(REG_DS);
    NEW_OPERATION(OP_TO_DI_ES, 0, address.low, address.high);
}

/* DS:SI. Returns whether DS was pushed for it: -1 for the segment of a static variable, 1 for any other, 0 when DS is right. */
int far pascal LOAD_SOURCE(struct Value address)
{
    NEW_OPERATION(OP_TO_SI_ES, 0, address.low, 0);
    if (address.high) {
        register unsigned op = address.high * 2;
        enum Opcode opcode = OPCODE(op);

        if (opcode != OP_VAR_SEGMENT || SYMBOL_SEGMENT(VARIABLE(LEFT(op), symbol)) != DATA_SEGMENT &&
                                        SYMBOL_SEGMENT(VARIABLE(LEFT(op), symbol)) != BSS_SEGMENT) {
            NEW_OPERATION(OP_PUSH_W, 0, REGISTER(REG_DS), 0);
            NEW_OPERATION(OP_MOV_W, COPF_ASSIGN, REGISTER(REG_DS), address.high);
            if (opcode == OP_VAR_SEGMENT)
                return SYMBOL_CLASS(VARIABLE(LEFT(op), symbol)) <= SC_BLOCK_STATIC ? -1 : 1;
            else
                return 1;
        } else
            return 0;
    }
    return address.high != 0;
}

/* the same, but DS goes to a variable, which the caller gets */
int far pascal LOAD_SOURCE_KEEPING_DS(struct Value address, unsigned far *variable)
{
    NEW_OPERATION(OP_TO_SI_ES, 0, address.low, 0);
    if (address.high) {
        register unsigned op = address.high * 2;
        enum Opcode opcode = OPCODE(op);

        if (opcode != OP_VAR_SEGMENT || SYMBOL_SEGMENT(VARIABLE(LEFT(op), symbol)) != DATA_SEGMENT &&
                                        SYMBOL_SEGMENT(VARIABLE(LEFT(op), symbol)) != BSS_SEGMENT) {
            *variable = FIND_OR_ADD_VARIABLE(0, TK_UINT, 0);
            NEW_OPERATION(OP_MOV_W, COPF_ASSIGN, NEW_KNOWN_VARIABLE_OPERATION(OP_VAR_W, *variable, 0), REGISTER(REG_DS));
            NEW_OPERATION(OP_MOV_W, COPF_ASSIGN, REGISTER(REG_DS), address.high);
            if (opcode == OP_VAR_SEGMENT)
                return SYMBOL_CLASS(VARIABLE(LEFT(op), symbol)) <= SC_BLOCK_STATIC ? -1 : 1;
            else
                return 1;
        } else
            return 0;
    }
    return address.high != 0;
}

/* the offset into SI, the segment into CX or DX: DS gets it later */
static void near pascal LOAD_SOURCE_AND_CX(struct Value address)
{
    NEW_OPERATION(OP_TO_SI_ES, 0, address.low, 0);
    if (address.high)
        NEW_OPERATION(OP_MOV_W, COPF_ASSIGN, REGISTER(REG_CX), address.high);
    else
        NEW_OPERATION(OP_MOV_W, COPF_ASSIGN, REGISTER(REG_CX), REGISTER(REG_DS));
}

static void near pascal LOAD_SOURCE_AND_DX(struct Value address)
{
    NEW_OPERATION(OP_TO_SI_ES, 0, address.low, 0);
    if (address.high)
        NEW_OPERATION(OP_MOV_W, COPF_ASSIGN, REGISTER(REG_DX), address.high);
    else
        NEW_OPERATION(OP_MOV_W, COPF_ASSIGN, REGISTER(REG_DX), REGISTER(REG_DS));
}

/* a number of bytes into CX as a number of words. The result is 1 when a byte is left and 0 when not; for a count that is not
   a constant it is -1, and the carry says it. */
int far pascal LOAD_COUNT(unsigned count)
{
    register unsigned number = count * 2;

    if (OPCODE(number) == OP_CONST_W) {
        unsigned value = LEFT(number) + (RIGHT(number) << 16);

        LOAD_REGISTER(REG_CX, WORD(value >> 1));
        return value & 1;
    }
    LOAD_REGISTER(REG_CX, count);
    NEW_OPERATION(OP_SHR_W, COPF_ASSIGN, REGISTER(REG_CX), BYTE(1));
    return -1;
}

static void near pascal EMIT_REPEATED(int prefix, int operation)
{
    NEW_CONSTANT_OPERATION(prefix, 0L);
    NEW_CONSTANT_OPERATION(operation, 0L);
}

/* REP MOVSW or STOSW, and then one byte when 'odd' says so; 'operation' is the one for bytes */
void far pascal EMIT_STRING_MOVE(int operation, int odd)
{
    EMIT_REPEATED(OP_REP, operation + 1);
    if (odd < 0) {
        NEW_OPERATION(OP_ADC_W, COPF_ASSIGN, REGISTER(REG_CX), REGISTER(REG_CX));
        NEW_CONSTANT_OPERATION(OP_REP, 0L);
    }
    if (odd)
        NEW_CONSTANT_OPERATION(operation, 0L);
}

/* "...", and not a pointer variable */
int far pascal IS_STRING_CONSTANT(EXPR node)
{
    return node->op == EOP_ADDR && node->left.expr->op == EOP_SYMBOL && node->left.expr->left.symbol == GET_STRING_SYMBOL();
}

/* the length of a string into CX: of a constant one it is known, for others REPNZ SCASB finds it; then DI is behind the string,
   or with 'go_back' at its start again. 'with_zero' counts the 0 at its end, 'in_words' halves the number. The result is as
   that of LOAD_COUNT. */
static int near pascal LOAD_STRING_LENGTH(EXPR string, int with_zero, int go_back, int in_words)
{
    if (IS_STRING_CONSTANT(string)) {
        unsigned length = STRING_LENGTH((char far *) MK_FP(STRING_POOL.segment, string->left.expr->right.offset)) + with_zero;

        LOAD_REGISTER(REG_CX, WORD(length >> in_words));
        return length & 1;
    }
    LOAD_REGISTER(REG_AX, WORD(0));
    LOAD_REGISTER(REG_CX, WORD(0xFFFFu));
    EMIT_REPEATED(OP_REPNZ, OP_SCASB);
    NEW_OPERATION(OP_NOT_W, COPF_ASSIGN, REGISTER(REG_CX), 0);
    if (go_back)
        NEW_OPERATION(OP_SUB_W, COPF_ASSIGN, REGISTER(REG_DI), REGISTER(REG_CX));
    if (!with_zero)
        NEW_OPERATION(OP_SUB_W, COPF_ASSIGN, REGISTER(REG_CX), WORD(1));
    if (in_words)
        NEW_OPERATION(OP_SHR_W, COPF_ASSIGN, REGISTER(REG_CX), BYTE(1));
    return -1;
}

/* the operations from number 'first' on are skipped by this jump: they become a block of their own */
static void near pascal JUMP_OVER(unsigned jump, unsigned first)
{
    register unsigned before = CURRENT_BLOCK;
    register unsigned skipped = NEW_BLOCK();
    unsigned label = NEW_LABEL();

    CURRENT_BLOCK = NEW_BLOCK();
    BLOCK(before, jump) = jump;
    BLOCK(before, target) = label;
    BLOCK(before, count) = first - BLOCK(before, first);
    BLOCK(skipped, jump) = 0;
    BLOCK(skipped, first) = first;
    BLOCK(skipped, count) = NEXT_OPERATION - first;
    JOIN_BLOCK_CHAINS(before, skipped);
    JOIN_BLOCK_CHAINS(skipped, label);
    JOIN_BLOCK_CHAINS(label, CURRENT_BLOCK);
}

/* makes the code for some arguments; the one that needs most registers comes first */
void far pascal GENERATE_ARGUMENTS_BY_WEIGHT(int count, EXPR far *nodes, struct Value far *results)
{
    int best;
    int i;
    int most;

    for (i = 0; i < count; i++) {
        results[i].low = results[i].high = 0;
        NEEDED_REGISTERS(nodes[i]) = abs(NEEDED_REGISTERS(nodes[i]));
    }
    for (;;) {
        most = -1;
        for (i = 0; i < count; i++) {
            if (results[i].low == 0 && NEEDED_REGISTERS(nodes[i]) > most) {
                most = NEEDED_REGISTERS(nodes[i]);
                best = i;
            }
        }
        if (most < 0)
            break;
        results[best] = GENERATE_EXPRESSION(nodes[best], 1);
    }
}

#define END_BLOCK(block)    BLOCK(block, count) = NEXT_OPERATION - BLOCK(block, first)

/* alloca: rounds the size up, takes it from SP and, when the stack is large enough, gives the place; otherwise 0 */
static struct Value far pascal GENERATE_ALLOCA(EXPR size)
{
    struct Value taken, none, result;
    struct Value value;
    unsigned new_sp, too_deep, none_block;
    unsigned other;
    unsigned jump;
    SYMBOL limit;
    unsigned fits, done;
    register unsigned block;
    register unsigned operation;

    fits = NEW_LABEL();
    done = NEW_LABEL();
    CURRENT_BLOCK = block = NEW_BLOCK();
    value = GENERATE_EXPRESSION(size, 1);
    operation = NEW_OPERATION(OP_INC_W, 0, value.low, 0);
    other = WORD(0xFFFEu);
    operation = NEW_OPERATION(OP_AND_W, 0, operation, other);
    new_sp = NEW_OPERATION(OP_NEG_W, 0, operation, 0);
    new_sp = NEW_OPERATION(OP_ADD_W, 0, new_sp, REGISTER(REG_SP));
    END_BLOCK(CURRENT_BLOCK);
    APPEND_BLOCK_CHAIN(FUNCTION_NUMBER, block, 1);
    CODEGEN_FLAGS |= CGF_SP_MOVED;
    if (CODE_FUNCTION.locals_size > 200) {
        too_deep = NEW_LABEL();
        CURRENT_BLOCK = block = NEW_BLOCK();
        operation = REGISTER(REG_BP);
        other = REGISTER(REG_SP);
        NEW_OPERATION(OP_CMP_W, 0, operation, other);
        END_BLOCK(CURRENT_BLOCK);
        BLOCK(CURRENT_BLOCK, jump) = JUMP_JA;
        BLOCK(CURRENT_BLOCK, target) = too_deep;
        APPEND_BLOCK_CHAIN(FUNCTION_NUMBER, block, 1);
    }
    CURRENT_BLOCK = block = NEW_BLOCK();
    if (MEMORY_MODEL == MODEL_HUGE) {
        limit = DECLARE_NAMED_GLOBAL("_stklen", 0);
        operation = NEW_VARIABLE_OPERATION(OP_VAR_ADDRESS, limit, 0, 0x10);
        other = NEW_VARIABLE_OPERATION(OP_VAR_SEGMENT, limit, 0, 0x10);
        operation = NEW_OPERATION(OP_MEM_W, 0, operation, other);
        jump = JUMP_JB;
    } else if (SS_EQUALS_DS) {
        jump = JUMP_JA;
        limit = DECLARE_NAMED_GLOBAL("__brklvl", 0);
        operation = NEW_VARIABLE_OPERATION(OP_VAR_W, limit, 0, 0);
    } else {
        if (MEMORY_MODEL == MODEL_LARGE || MEMORY_MODEL == MODEL_COMPACT) {
            jump = JUMP_JB;
            limit = DECLARE_NAMED_GLOBAL("_stklen", 0);
        } else {
            jump = JUMP_JA;
            limit = DECLARE_NAMED_GLOBAL("__brklvl", 0);
        }
        operation = NEW_VARIABLE_OPERATION(OP_VAR_W, limit, 0, 0);
    }
    NEW_OPERATION(OP_CMP_W, 0, new_sp, operation);
    END_BLOCK(CURRENT_BLOCK);
    BLOCK(CURRENT_BLOCK, jump) = jump;
    BLOCK(CURRENT_BLOCK, target) = fits;
    APPEND_BLOCK_CHAIN(FUNCTION_NUMBER, block, 1);
    if (CODE_FUNCTION.locals_size > 200)
        APPEND_BLOCK_CHAIN(FUNCTION_NUMBER, too_deep, 1);
    none_block = NEW_BLOCK();
    none.low = WORD(0);
    if (MEMORY_MODEL == MODEL_LARGE || MEMORY_MODEL == MODEL_COMPACT || MEMORY_MODEL == MODEL_HUGE)
        none.high = WORD(0);
    else
        none.high = 0;
    none.low = NEW_OPERATION(OP_SELECT, 0, none.low, 0);
    if (none.high)
        none.high = NEW_OPERATION(OP_SELECT, 0, none.high, 0);
    END_BLOCK(none_block);
    BLOCK(none_block, jump) = JUMP_JMP;
    BLOCK(none_block, target) = done;
    APPEND_BLOCK_CHAIN(FUNCTION_NUMBER, none_block, 1);
    APPEND_BLOCK_CHAIN(FUNCTION_NUMBER, fits, 1);
    CURRENT_BLOCK = block = NEW_BLOCK();
    BLOCK(block, first) = NEXT_OPERATION;
    taken.low = NEW_OPERATION(OP_MOV_W, COPF_ASSIGN, REGISTER(REG_SP), new_sp);
    taken.low = NEW_OPERATION(OP_SELECT, 0, taken.low, 0);
    if (none.high)
        taken.high = NEW_OPERATION(OP_SELECT, 0, REGISTER(REG_SS), 0);
    else
        taken.high = 0;
    END_BLOCK(block);
    APPEND_BLOCK_CHAIN(FUNCTION_NUMBER, block, 1);
    APPEND_BLOCK_CHAIN(FUNCTION_NUMBER, done, 1);
    CURRENT_BLOCK = block = NEW_BLOCK();
    result.low = NEW_OPERATION(OP_SEQUENCE, 0, none.low, taken.low);
    if (none.high)
        result.high = NEW_OPERATION(OP_SEQUENCE, 0, none.high, taken.high);
    END_BLOCK(block);
    APPEND_BLOCK_CHAIN(FUNCTION_NUMBER, block, 1);
    return result;
}

/* whether a name of a static object or an intrinsic function is in an expression */
static int near pascal HAS_STATIC_NAME(EXPR node)
{
    int found;

    if (node->op == EOP_CALL)
        return SYMBOL_CLASS(node->left.expr->left.symbol) == SC_INTRINSIC;
    else if (node->op > EOP_ELLIPSIS && node->op <= EOP_FAR_ADDR) {
        found = HAS_STATIC_NAME(node->left.expr);
        if (found)
            return 1;
        else
            return HAS_STATIC_NAME(node->right.expr);
    } else if (node->op > EOP_FAR_ADDR && node->op <= EOP_ADDR || node->op == EOP_CAST)
        return HAS_STATIC_NAME(node->left.expr);
    return node->op == EOP_SYMBOL;
}

/* whether a call is in it. The length of a string constant is none. */
static int near pascal HAS_CALL(EXPR node)
{
    int found;

    if (node->op > EOP_ELLIPSIS && node->op <= EOP_FAR_ADDR) {
        found = HAS_CALL(node->left.expr);
        if (found)
            return 1;
        else
            return HAS_CALL(node->right.expr);
    } else if (node->op > EOP_FAR_ADDR && node->op <= EOP_ADDR || node->op == EOP_CAST)
        return HAS_CALL(node->left.expr);
    if (node->op == EOP_CALL) {
        if (SYMBOL_CLASS(node->left.expr->left.symbol) == SC_INTRINSIC)
            return SYMBOL_OFFSET(node->left.expr->left.symbol) != INTRINSIC_STRLEN || !IS_STRING_CONSTANT(node->right.expr);
        else
            return 1;
    } else
        return 0;
}

#define CLEAR_DIRECTION() \
        if (WINDOWS_MODE) \
            NEW_CONSTANT_OPERATION(OP_CLD, 0L);
#define KEEP_DI() \
            LOAD_REGISTER(REG_BX, REGISTER(REG_DI));
/* the pointers of two arguments into DS:SI and ES:DI. Here the second one needs ES or DX for its own code, so the segment of the
   source waits in a register. */
#define LOAD_SOURCE_FIRST(destination, source, cx_is_used) \
            { \
                if (cx_is_used) { \
                    segment_register = REG_DX; \
                    LOAD_SOURCE_AND_DX(GENERATE_EXPRESSION(source, 1)); \
                } else { \
                    segment_register = REG_CX; \
                    LOAD_SOURCE_AND_CX(GENERATE_EXPRESSION(source, 1)); \
                } \
                LOAD_DESTINATION(GENERATE_EXPRESSION(destination, 1)); \
                ds_pushed = 1; \
                NEW_OPERATION(OP_PUSH_W, 0, REGISTER(REG_DS), 0); \
                NEW_OPERATION(OP_MOV_W, COPF_ASSIGN, REGISTER(REG_DS), REGISTER(segment_register)); \
            }
/* after REPZ CMPSB: AX = -1, 0 or 1 */
#define COMPARISON_RESULT() \
            EMIT_REPEATED(OP_REPZ, OP_CMPSB); \
            number = NEXT_OPERATION; \
            NEW_OPERATION(OP_SBB_W, COPF_ASSIGN, REGISTER(REG_AX), REGISTER(REG_AX)); \
            result.low = NEW_OPERATION(OP_SBB_W, COPF_ASSIGN, REGISTER(REG_AX), WORD(-1L)); \
            JUMP_OVER(JUMP_JE, number);
/* strncpy: CX = the smaller one of the length of the source and the number, DX = the zeros to write after it */
#define LIMIT_LENGTH() \
                LOAD_REGISTER(REG_DX, values[2].low); \
                NEW_OPERATION(OP_SUB_W, COPF_ASSIGN, REGISTER(REG_DX), REGISTER(REG_CX)); \
                first = NEXT_OPERATION; \
                NEW_OPERATION(OP_ADD_W, COPF_ASSIGN, REGISTER(REG_CX), REGISTER(REG_DX)); \
                LOAD_REGISTER(REG_DX, WORD(0)); \
                JUMP_OVER(JUMP_JAE, first); \
                rest = NEW_CONSTANT_OPERATION(OP_FROM_DX, 0L); \
                length = NEW_CONSTANT_OPERATION(OP_FROM_CX, 0L); \
                NEW_OPERATION(OP_SHR_W, COPF_ASSIGN, REGISTER(REG_CX), BYTE(1)); \
                odd = -1;

/* the code of a call of an intrinsic function; the low word of the result is 0 for any other */
struct Value far pascal GENERATE_INTRINSIC_CALL(EXPR call, enum Flag want_value)
{
    EXPR function, argument;
    int count, index;
    SYMBOL symbol;
    struct Intrinsic far *description;
    struct Value result;
    struct Value temp;
    unsigned first;                     /* the first operation that a jump skips */
    unsigned last, last2;
    register int ds_pushed;
    int number;                         /* which function */
    signed char segment_register;
    EXPR args[4];
    struct Value values[4];

    result.low = result.high = 0;
    if (call->left.expr->op != EOP_SYMBOL)
        return result;
    function = call->left.expr;
    symbol = function->left.symbol;
    if (SYMBOL_CLASS(symbol) != SC_INTRINSIC)
        return result;
    description = &INTRINSICS[SYMBOL_OFFSET(symbol)];
    argument = call->right.expr;
    count = (signed char) description->params;
    if (KIND_SIZES[(char) description->result].code != KIND_SIZES[call->kind].code) {
        REPORT_FATAL(MSG_BAD_INTRINSIC);
        return result;
    }
    if (argument && count >= 0) {
        index = 1;
        while (argument->op == EOP_LIST) {
            if (index <= 0 || description->param_kinds[index - 1] != argument->left.expr->kind) {
                REPORT_FATAL(MSG_BAD_INTRINSIC);
                return result;
            }
            args[index - 1] = argument->left.expr;
            index++;
            argument = argument->right.expr;
        }
        if (index != count || description->param_kinds[count - 1] != argument->kind) {
            REPORT_FATAL(MSG_BAD_INTRINSIC);
            return result;
        }
        args[count - 1] = argument;
    } else if (count > 0) {
        REPORT_FATAL(MSG_BAD_INTRINSIC);
        return result;
    }
    ds_pushed = 0;
    number = SYMBOL_OFFSET(symbol);
    if (number != INTRINSIC_ALLOCA && number != INTRINSIC_EMIT && number != INTRINSIC_STRCMP &&
        number != INTRINSIC_STRNCMP && number != INTRINSIC_MEMCPY && number != INTRINSIC_MEMCMP)
        GENERATE_ARGUMENTS_BY_WEIGHT(count, args, values);
    if (number >= INTRINSIC_MEMCHR)
        OPTIMIZATIONS_DONE |= 0x80L;
    switch (number) {
    case INTRINSIC_ABS:
        temp = values[0];
        temp.low = NEW_OPERATION(OP_CWD, 0, temp.low, 0);
        temp.high = REGISTER(REG_DX);
        temp.low = NEW_OPERATION(OP_XOR_W, 0, temp.low, temp.high);
        result.low = NEW_OPERATION(OP_SUB_W, 0, temp.low, temp.high);
        break;
    case INTRINSIC_OUTPORTB:
        result.low = NEW_OPERATION(OP_OUT_B, 0, values[0].low, values[1].low);
        break;
    case INTRINSIC_INPORTB:
        NEW_OPERATION(OP_IN_B, 0, REGISTER(REG_AX), values[0].low);
        result.low = NEW_CONSTANT_OPERATION(OP_FROM_AX, 0L);
        break;
    case INTRINSIC_OUTPORTW:
        result.low = NEW_OPERATION(OP_OUT_W, 0, values[0].low, values[1].low);
        break;
    case INTRINSIC_INPORTW:
        NEW_OPERATION(OP_IN_W, 0, REGISTER(REG_AX), values[0].low);
        result.low = NEW_CONSTANT_OPERATION(OP_FROM_AX, 0L);
        break;
    case INTRINSIC_INT:
        if (args[0]->op == EOP_CONST) {
            if ((unsigned) args[0]->left.number > 255) {
                REPORT_FATAL(MSG_BAD_INTRINSIC);
                return result;
            }
            result.low = NEW_CONSTANT_OPERATION(OP_INT, args[0]->left.number & 255);
        } else {                        /* a call through the vector */
            unsigned segment, zero;
            unsigned vector;

            temp = values[0];
            vector = NEW_OPERATION(OP_SHL_W, 0, temp.low, BYTE(1));
            vector = NEW_OPERATION(OP_SHL_W, 0, vector, BYTE(1));
            NEW_OPERATION(OP_PUSHF, 0, 0, 0);
            NEW_OPERATION(OP_CLI, 0, 0, 0);
            zero = WORD(0);
            segment = NEW_OPERATION(OP_MEM_HIGH, 0, vector, zero);
            vector = NEW_OPERATION(OP_MEM_LOW, 0, vector, zero);
            result.low = NEW_OPERATION(OP_CALL_FAR_PTR, 0, vector, segment);
        }
        break;
    case INTRINSIC_EMIT:
        EMIT_INLINE_ARGUMENTS(argument);
        result.low = 1;
        break;
    case INTRINSIC_MEMCHR:
        LOAD_REGISTER(REG_AX, values[1].low);
        LOAD_REGISTER(REG_CX, values[2].low);
        LOAD_DESTINATION(values[0]);
        CLEAR_DIRECTION()
        EMIT_REPEATED(OP_REPNZ, OP_SCASB);
        first = NEXT_OPERATION;         /* not found */
        NEW_OPERATION(OP_TO_DI_ES, 0, WORD(1), WORD(0));
        JUMP_OVER(JUMP_JE, first);
        NEW_OPERATION(OP_SUB_W, COPF_ASSIGN, REGISTER(REG_DI), WORD(1));
        result.low = NEW_CONSTANT_OPERATION(OP_FROM_DI, 0L);
        break;
    case INTRINSIC_MEMCPY: {
        int count_first = 0;            /* whether the number of bytes comes first */
        int odd = 0;

        if (HAS_CALL(args[2]))
            count_first = 1;
        if (!IS_SIMPLE_ADDRESS(args[2]))
            values[2] = GENERATE_EXPRESSION(args[2], 1);
        if (!HAS_STATIC_NAME(args[0])) {
            count_first = 1;
            if (IS_SIMPLE_ADDRESS(args[2]))
                values[2] = GENERATE_EXPRESSION(args[2], 1);
            NEW_OPERATION(OP_TO_CX, 0, values[2].low, 0);
            ds_pushed = LOAD_SOURCE(GENERATE_EXPRESSION(args[1], 1));
            LOAD_DESTINATION(GENERATE_EXPRESSION(args[0], 1));
        } else if (!NEEDS_OTHER_SEGMENT(args[1])) {
            LOAD_DESTINATION(GENERATE_EXPRESSION(args[0], 1));
            ds_pushed = LOAD_SOURCE(GENERATE_EXPRESSION(args[1], 1));
        } else
            LOAD_SOURCE_FIRST(args[0], args[1], count_first)
        if (want_value)
            KEEP_DI()
        CLEAR_DIRECTION()
        if (count_first && odd)
            EMIT_STRING_MOVE(OP_MOVSB, odd);
        else {
            if (!count_first && IS_SIMPLE_ADDRESS(args[2]))
                values[2] = GENERATE_EXPRESSION(args[2], 1);
            EMIT_STRING_MOVE(OP_MOVSB, LOAD_COUNT(values[2].low));
        }
        result.low = NEW_CONSTANT_OPERATION(OP_FROM_BX, 0L);
        break;
    }
    case INTRINSIC_MEMCMP:
        if (HAS_STATIC_NAME(args[1])) {
            GENERATE_ARGUMENTS_BY_WEIGHT(2, &args[1], &values[1]);
            ds_pushed = LOAD_SOURCE(GENERATE_EXPRESSION(args[0], 1));
        } else {
            ds_pushed = LOAD_SOURCE(GENERATE_EXPRESSION(args[0], 1));
            GENERATE_ARGUMENTS_BY_WEIGHT(2, &args[1], &values[1]);
        }
        LOAD_DESTINATION(values[1]);
        LOAD_REGISTER(REG_CX, values[2].low);
        CLEAR_DIRECTION()
        EMIT_REPEATED(OP_REPZ, OP_CMPSB);
        /* the last two bytes that were compared, as words in AX and CX */
        last = NEW_OPERATION(OP_ADD_W, 0, REGISTER(REG_SI), WORD(-1L));
        last = NEW_OPERATION(OP_MEM_B, 0, last, 0);
        NEW_OPERATION(OP_TO_AL, 0, last, 0);
        last = NEW_CONSTANT_OPERATION(OP_REG_B, REG_AX + 1);
        NEW_OPERATION(OP_XOR_B, 0, last, last);
        last2 = NEW_OPERATION(OP_ADD_W, 0, REGISTER(REG_DI), WORD(-1L));
        last2 = NEW_OPERATION(OP_MEM_B, 0, last2, REGISTER(REG_ES));
        NEW_OPERATION(OP_TO_CL, 0, last2, 0);
        last2 = NEW_CONSTANT_OPERATION(OP_REG_B, REG_CX + 1);
        NEW_OPERATION(OP_XOR_B, 0, last2, last2);
        result.low = NEW_OPERATION(OP_SUB_W, COPF_ASSIGN, REGISTER(REG_AX), REGISTER(REG_CX));
        break;
    case INTRINSIC_MEMSET: {
        unsigned ah, al;

        LOAD_DESTINATION(values[0]);
        LOAD_REGISTER(REG_AX, values[1].low);
        al = NEW_CONSTANT_OPERATION(OP_REG_B, REG_AX);
        ah = NEW_CONSTANT_OPERATION(OP_REG_B, REG_AX + 1);
        NEW_OPERATION(OP_MOV_B, COPF_ASSIGN, ah, al);
        if (want_value)
            KEEP_DI()
        CLEAR_DIRECTION()
        EMIT_STRING_MOVE(OP_STOSB, LOAD_COUNT(values[2].low));
        result.low = NEW_CONSTANT_OPERATION(OP_FROM_BX, 0L);
        break;
    }
    case INTRINSIC_STRCHR:
    case INTRINSIC_STRRCHR: {
        int first;
        int search_end;
        register int step = number == INTRINSIC_STRCHR ? 1 : -1;         /* forwards or backwards */

        search_end = !IS_STRING_CONSTANT(args[0]);
        LOAD_DESTINATION(values[0]);
        values[0].low = NEW_CONSTANT_OPERATION(OP_FROM_DI, 0L);
        values[0].high = NEW_CONSTANT_OPERATION(OP_FROM_ES, 0L);
        if (WINDOWS_MODE && search_end)
            NEW_CONSTANT_OPERATION(OP_CLD, 0L);
        LOAD_STRING_LENGTH(args[0], 1, 0, 0);
        LOAD_REGISTER_LATE(REG_AX, values[1].low, search_end);
        LOAD_DESTINATION(values[0]);
        if (step > 0) {
            if (search_end)
                NEW_OPERATION(OP_SUB_W, COPF_ASSIGN, REGISTER(REG_DI), REGISTER(REG_CX));
        } else {
            if (!search_end)
                NEW_OPERATION(OP_ADD_W, COPF_ASSIGN, REGISTER(REG_DI), REGISTER(REG_CX));
            NEW_OPERATION(OP_SUB_W, COPF_ASSIGN, REGISTER(REG_DI), WORD(1));
            NEW_CONSTANT_OPERATION(OP_STD, 0L);
        }
        EMIT_REPEATED(OP_REPNZ, OP_SCASB);
        first = NEXT_OPERATION;         /* not found */
        NEW_OPERATION(OP_TO_DI_ES, 0, WORD(step), WORD(0));
        JUMP_OVER(JUMP_JE, first);
        NEW_OPERATION(OP_SUB_W, COPF_ASSIGN, REGISTER(REG_DI), WORD(step));
        if (step < 0)
            NEW_CONSTANT_OPERATION(OP_CLD, 0L);
        result.low = NEW_CONSTANT_OPERATION(OP_FROM_DI, 0L);
        break;
    }
    case INTRINSIC_STRCMP: {
        int odd;
        signed char segment_register;
        unsigned number;

        if (!HAS_STATIC_NAME(args[1])) {
            ds_pushed = LOAD_SOURCE(GENERATE_EXPRESSION(args[0], 1));
            LOAD_DESTINATION(GENERATE_EXPRESSION(args[1], 1));
        } else if (!NEEDS_OTHER_SEGMENT(args[0])) {
            LOAD_DESTINATION(GENERATE_EXPRESSION(args[1], 1));
            ds_pushed = LOAD_SOURCE(GENERATE_EXPRESSION(args[0], 1));
        } else
            LOAD_SOURCE_FIRST(args[1], args[0], HAS_CALL(args[1]))
        values[1].low = NEW_CONSTANT_OPERATION(OP_FROM_DI, 0L);
        values[1].high = NEW_CONSTANT_OPERATION(OP_FROM_ES, 0L);
        CLEAR_DIRECTION()
        odd = LOAD_STRING_LENGTH(args[1], 1, 1, 0);
        number = NEW_CONSTANT_OPERATION(OP_FROM_CX, 0L);
        LOAD_REGISTER(REG_CX, number);
        if (odd != -1 || ds_pushed == -1)
            NEW_OPERATION(OP_XOR_W, COPF_ASSIGN, REGISTER(REG_AX), REGISTER(REG_AX));
        COMPARISON_RESULT()
        break;
    }
    case INTRINSIC_STRNCMP: {
        int odd;
        int count_done = 0;
        signed char segment_register;
        unsigned number;

        if (HAS_STATIC_NAME(args[2]) || NEEDS_OTHER_SEGMENT(args[2])) {
            values[2] = GENERATE_EXPRESSION(args[2], 1);
            count_done = 1;
            LOAD_REGISTER(REG_DX, values[2].low);
        }
        if (!HAS_STATIC_NAME(args[1])) {
            ds_pushed = LOAD_SOURCE(GENERATE_EXPRESSION(args[0], 1));
            LOAD_DESTINATION(GENERATE_EXPRESSION(args[1], 1));
        } else if (!NEEDS_OTHER_SEGMENT(args[0])) {
            LOAD_DESTINATION(GENERATE_EXPRESSION(args[1], 1));
            ds_pushed = LOAD_SOURCE(GENERATE_EXPRESSION(args[0], 1));
        } else
            LOAD_SOURCE_FIRST(args[1], args[0], HAS_CALL(args[1]))
        values[1].low = NEW_CONSTANT_OPERATION(OP_FROM_DI, 0L);
        values[1].high = NEW_CONSTANT_OPERATION(OP_FROM_ES, 0L);
        CLEAR_DIRECTION()
        if (IS_STRING_CONSTANT(args[0])) {
            odd = LOAD_STRING_LENGTH(args[0], 1, 1, 0);
            number = NEW_CONSTANT_OPERATION(OP_FROM_CX, 0L);
            LOAD_REGISTER(REG_CX, number);
        } else {
            odd = LOAD_STRING_LENGTH(args[1], 1, 1, 0);
            number = NEW_CONSTANT_OPERATION(OP_FROM_CX, 0L);
            LOAD_REGISTER(REG_CX, number);
        }
        if (!count_done) {
            values[2] = GENERATE_EXPRESSION(args[2], 1);
            LOAD_REGISTER(REG_DX, values[2].low);
        }
        NEW_OPERATION(OP_CMP_W, 0, REGISTER(REG_DX), REGISTER(REG_CX));
        first = NEXT_OPERATION;
        LOAD_REGISTER(REG_CX, REGISTER(REG_DX));
        JUMP_OVER(JUMP_JAE, first);
        number = NEW_CONSTANT_OPERATION(OP_FROM_CX, 0L);
        LOAD_REGISTER(REG_CX, number);
        if (odd != -1 || ds_pushed == -1)
            NEW_OPERATION(OP_XOR_W, COPF_ASSIGN, REGISTER(REG_AX), REGISTER(REG_AX));
        COMPARISON_RESULT()
        break;
    }
    case INTRINSIC_STPCPY:
    case INTRINSIC_STRCPY:
    case INTRINSIC_STRNCPY: {
        unsigned length, rest;
        int odd;
        int search_end = !IS_STRING_CONSTANT(args[1]);
        int which = number;

        CLEAR_DIRECTION()
        if (search_end) {
            LOAD_DESTINATION(values[1]);
            values[1].low = NEW_CONSTANT_OPERATION(OP_FROM_DI, 0L);
            values[1].high = NEW_CONSTANT_OPERATION(OP_FROM_ES, 0L);
            odd = LOAD_STRING_LENGTH(args[1], 1, 1, which != INTRINSIC_STRNCPY);
            LOAD_DESTINATION(values[0]);
            if (which == INTRINSIC_STRNCPY) {
                LIMIT_LENGTH()
            }
            ds_pushed = LOAD_SOURCE(values[1]);
        } else {
            LOAD_DESTINATION(values[0]);
            ds_pushed = LOAD_SOURCE(values[1]);
            odd = LOAD_STRING_LENGTH(args[1], 1, 1, which != INTRINSIC_STRNCPY);
        }
        if (which == INTRINSIC_STRNCPY && !search_end) {
            LIMIT_LENGTH()
        } else
            length = NEW_CONSTANT_OPERATION(OP_FROM_CX, 0L);
        LOAD_DESTINATION(values[0]);
        if (want_value && which != INTRINSIC_STPCPY)
            KEEP_DI()
        LOAD_REGISTER(REG_CX, length);
        EMIT_STRING_MOVE(OP_MOVSB, odd);
        if (want_value && which == INTRINSIC_STPCPY) {
            KEEP_DI()
            NEW_OPERATION(OP_SUB_W, COPF_ASSIGN, REGISTER(REG_BX), WORD(1));
        } else if (which == INTRINSIC_STRNCPY) {
            LOAD_REGISTER(REG_CX, rest);
            LOAD_REGISTER(REG_AX, WORD(0));
            EMIT_REPEATED(OP_REP, OP_STOSB);
        }
        result.low = NEW_CONSTANT_OPERATION(OP_FROM_BX, 0L);
        break;
    }
    case INTRINSIC_STRCAT:
    case INTRINSIC_STRNCAT: {
        unsigned length;
        int limited = number == INTRINSIC_STRNCAT;
        int search_end = !IS_STRING_CONSTANT(args[1]);
        unsigned saved_ds = 0;

        CLEAR_DIRECTION()
        if (search_end) {
            LOAD_DESTINATION(values[1]);
            values[1].low = NEW_CONSTANT_OPERATION(OP_FROM_DI, 0L);
            values[1].high = NEW_CONSTANT_OPERATION(OP_FROM_ES, 0L);
            LOAD_STRING_LENGTH(args[1], 1, 1, 0);
            length = NEW_CONSTANT_OPERATION(OP_FROM_CX, 0L);
            LOAD_DESTINATION(values[0]);
            LOAD_SOURCE_KEEPING_DS(values[1], &saved_ds);
            LOAD_REGISTER(REG_CX, WORD(0xFFFFu));
            if (want_value)
                KEEP_DI()
            LOAD_REGISTER(REG_AX, WORD(0));
            EMIT_REPEATED(OP_REPNZ, OP_SCASB);
            NEW_OPERATION(OP_SUB_W, COPF_ASSIGN, REGISTER(REG_DI), WORD(1));
            LOAD_REGISTER(REG_CX, length);
        } else {
            LOAD_DESTINATION(values[0]);
            ds_pushed = LOAD_SOURCE(values[1]);
            LOAD_REGISTER(REG_CX, WORD(0xFFFFu));
            if (want_value)
                KEEP_DI()
            LOAD_REGISTER(REG_AX, WORD(0));
            EMIT_REPEATED(OP_REPNZ, OP_SCASB);
            NEW_OPERATION(OP_SUB_W, COPF_ASSIGN, REGISTER(REG_DI), WORD(1));
            LOAD_STRING_LENGTH(args[1], 1, 1, 0);
        }
        if (limited) {
            LOAD_REGISTER(REG_DX, values[2].low);
            NEW_OPERATION(OP_CMP_W, 0, REGISTER(REG_DX), REGISTER(REG_CX));
            first = NEXT_OPERATION;
            LOAD_REGISTER(REG_CX, REGISTER(REG_DX));
            JUMP_OVER(JUMP_JAE, first);
            length = NEW_CONSTANT_OPERATION(OP_FROM_CX, 0L);
        }
        EMIT_REPEATED(OP_REP, OP_MOVSB);
        if (limited) {
            if (!search_end)
                LOAD_REGISTER(REG_AX, WORD(0));
            NEW_CONSTANT_OPERATION(OP_STOSB, 0L);
        }
        result.low = NEW_CONSTANT_OPERATION(OP_FROM_BX, 0L);
        if (saved_ds)
            NEW_OPERATION(OP_MOV_W, COPF_ASSIGN, REGISTER(REG_DS), NEW_KNOWN_VARIABLE_OPERATION(OP_VAR_W, saved_ds, 0));
        break;
    }
    case INTRINSIC_STRLEN:
        if (!IS_STRING_CONSTANT(args[0])) {
            LOAD_DESTINATION(values[0]);
            CLEAR_DIRECTION()
        }
        LOAD_STRING_LENGTH(args[0], 0, 0, 0);
        result.low = NEW_CONSTANT_OPERATION(OP_FROM_CX, 0L);
        break;
    case INTRINSIC_STRNSET:
    case INTRINSIC_STRSET:
        LOAD_DESTINATION(values[0]);
        if (want_value)
            KEEP_DI()
        CLEAR_DIRECTION()
        LOAD_STRING_LENGTH(args[0], 0, 1, 0);
        if (number == INTRINSIC_STRNSET) {
            LOAD_REGISTER(REG_DX, values[2].low);
            NEW_OPERATION(OP_CMP_W, 0, REGISTER(REG_CX), REGISTER(REG_DX));
            first = NEXT_OPERATION;
            LOAD_REGISTER(REG_CX, REGISTER(REG_DX));
            JUMP_OVER(JUMP_JBE, first);
        }
        LOAD_REGISTER_LATE(REG_AX, values[1].low, !IS_STRING_CONSTANT(args[0]));
        EMIT_REPEATED(OP_REP, OP_STOSB);
        result.low = NEW_CONSTANT_OPERATION(OP_FROM_BX, 0L);
        break;
    case INTRINSIC_ROTL:
        result.low = NEW_OPERATION(OP_ROL_W, 0, values[0].low, values[1].low);
        break;
    case INTRINSIC_ROTR:
        result.low = NEW_OPERATION(OP_ROR_W, 0, values[0].low, values[1].low);
        break;
    case INTRINSIC_FABS:
        result.low = NEW_OPERATION(OP_FABS, 0, values[0].low, 0);
        break;
    case INTRINSIC_ALLOCA:
        result = GENERATE_ALLOCA(args[0]);
        return result;
    default:
        REPORT_FATAL(MSG_BAD_INTRINSIC);
    }
    if (ds_pushed)
        NEW_OPERATION(OP_POP, 0, REGISTER(REG_DS), 0);
    if (want_value && description->result == TK_FAR_PTR) {
        NEW_OPERATION(OP_MOV_W, COPF_ASSIGN, REGISTER(REG_AX), REGISTER(REG_ES));
        result.high = NEW_CONSTANT_OPERATION(OP_FROM_AX, 0L);
    }
    return result;
}

/* the arguments of __emit__ as bytes in the code. An integer from 0 to 255 is one byte. The address of a variable on the stack is
   its distance from BP, so the variables get their places now; of any other object it is the offset, the segment or both. */
static void near pascal EMIT_INLINE_ARGUMENTS(EXPR node)
{
    EXPR object;
    register unsigned variable;
    int kind;

    if (node->op == EOP_LIST) {
        EMIT_INLINE_ARGUMENTS(node->left.expr);
        EMIT_INLINE_ARGUMENTS(node->right.expr);
        return;
    }
    if ((node->kind == TK_SHORT || node->kind == TK_INT) && node->op == EOP_CONST && node->left.number >= 0 &&
        node->left.number <= 255)
        kind = TK_CHAR;
    else
        kind = node->kind;
    switch (node->op) {
    case EOP_ADDR:
        object = node->left.expr;
        if (object->op == EOP_PARAM || object->op == EOP_AUTO) {
            variable = FIND_OR_ADD_VARIABLE(object->left.symbol, object->kind, object->flags);
            VARIABLE(variable, use_count)++;
            if (VARIABLE(variable, storage) != SC_PARAM) {
                int large;
                TYPE type = 0;

                if (VARIABLE(variable, kind) == TK_ARRAY)
                    type = SYMBOL_TYPE(VARIABLE(variable, symbol));
                if (type && VARIABLE(variable, kind) > TK_HUGE_PTR)
                    large = (unsigned) TYPE_SIZE(type) > 10;
                else
                    large = (char) KIND_SIZES[VARIABLE(variable, kind)].size > 10;
                ASSIGN_LOCAL_OFFSETS(CODE_FUNCTION.outer_scope, -CODE_FUNCTION.locals_size, large);
            } else if (CODE_FUNCTION.outer_scope) {
                CODE_FUNCTION.header_size = 2;
                ASSIGN_PARAM_OFFSETS();
            }
            VARIABLE(variable, flags) = VARF_IN_MEMORY;
            NEW_CONSTANT_OPERATION(OP_DB, (long) (unsigned) VARIABLE(variable, offset));
            return;
        }
        switch (kind) {
        case TK_NEAR_PTR:
            NEW_VARIABLE_OPERATION(OP_DW_OFFSET, object->left.symbol, object->right.offset, object->flags);
            return;
        case TK_SEG_PTR:
            NEW_VARIABLE_OPERATION(OP_DW_SEGMENT, object->left.symbol, 0, object->flags);
            return;
        case TK_FAR_PTR:
        case TK_HUGE_PTR:
            NEW_VARIABLE_OPERATION(OP_DW_OFFSET, object->left.symbol, object->right.offset, object->flags);
            NEW_VARIABLE_OPERATION(OP_DW_SEGMENT, object->left.symbol, 0, object->flags);
            return;
        default:
            REPORT_FATAL(MSG_BAD_INTRINSIC);
        }
        break;
    case EOP_CONST:
        switch (kind) {
        case TK_CHAR:
        case TK_UCHAR:
            NEW_CONSTANT_OPERATION(OP_DB, node->left.number & 0xFF);
            return;
        default:
            NEW_CONSTANT_OPERATION(OP_DW, node->left.number & 0xFFFFL);
            return;
        case TK_LONG:
        case TK_ULONG:
        case TK_FAR_PTR:
        case TK_HUGE_PTR:
            /* without a return here every long constant ends with the fatal message (in 2.0 the same was seen by running) */
            NEW_CONSTANT_OPERATION(OP_DW, node->left.number & 0xFFFFL);
            NEW_CONSTANT_OPERATION(OP_DW, node->left.number >> 16);
        }
        /* fall through */
    default:
        REPORT_FATAL(MSG_BAD_INTRINSIC);
    }
}

/* the parser calls this for a call of an intrinsic function: only the arguments of __emit__ are checked, and they must be
   constants or addresses */
void far pascal CHECK_EMIT_ARGUMENTS(int intrinsic, EXPR arguments)
{
    if (intrinsic != INTRINSIC_EMIT)
        return;
    if (!arguments)
        REPORT_ERROR(MSG_TOO_FEW_PARAMETERS_TO, (char far *) "__emit__");
    CHECK_EMIT_ARGUMENT_LIST(arguments);
}

static void near pascal CHECK_EMIT_ARGUMENT_LIST(EXPR node)
{
    EXPR argument;

    while (node->op == EOP_LIST) {
        argument = node->left.expr;
        for (;;) {
            switch (argument->op) {
            case EOP_ADDR:
            case EOP_CONST:
            case EOP_REAL_CONST:
                goto next;
            case EOP_CAST:
                argument = argument->left.expr;
                break;
            default:
                REPORT_ERROR(MSG_ILLEGAL_EMIT_PARAMETER);
                return;
            }
        }
next:
        node = node->right.expr;
    }
    for (;;) {
        switch (node->op) {
        case EOP_ADDR:
        case EOP_CONST:
        case EOP_REAL_CONST:
            return;
        case EOP_CAST:
            node = node->left.expr;
            break;
        default:
            REPORT_ERROR(MSG_ILLEGAL_EMIT_PARAMETER);
            return;
        }
    }
}
