/* in BCC: 52 at 0000 */
/* in the IDE: 132 at 0000 */
/* opts in the IDE: -K -b- */
/* REGVARS.C: the table of the variables that the code of a function uses, and which of them live in registers. The weights that
   decide it come from VARUSES.C. */
#include "CODE.H"
#include "RTL.H"
#include "OPTIONS.H"

#ifndef IDE
unsigned THIS_VARIABLE;
#endif

/* REGALLOC.C: where the variables and the rows begin in REGISTER_DATA; see CANDIDATE_COUNT */
extern struct Variable near * near *CANDIDATES;
extern unsigned CONFLICTS;
#define CANDIDATE(i)    (*(unsigned far *) MK_FP(REGISTER_DATA.segment, CANDIDATES + (i)))

void far pascal ASSIGN_BY_LIFE(void);
void far pascal ASSIGN_FPU_REGISTERS(void);
void far pascal ASSIGN_BY_SCOPE(void);
static void near pascal FIND_BEST_VARIABLE(unsigned scope, unsigned far *best, unsigned far *best_variable, unsigned far *best_scope,
                                           signed char far *best_register);
static void near pascal CLAIM_IN_SCOPES(unsigned scope, unsigned mask);
static unsigned near pascal REGISTER_VALUE(struct Variable near *variable, signed char far *reg, unsigned mask);
static unsigned near pascal FPU_REGISTER_VALUE(unsigned variable, signed char far *reg, unsigned mask);

#define ALL_VARIABLES(variable) variable = 2; variable < VARIABLES.used; variable += sizeof(struct Variable)

void far pascal ASSIGN_REGISTER_VARIABLES(void)
{
    if (!GLOBAL_REGISTERS)
        ASSIGN_BY_SCOPE();
    else
        ASSIGN_BY_LIFE();
}

/* The best variable gets a register, and so on, until no one is left that is worth it. Two variables can have the same register
   when they are not in use at the same time. */
void far pascal ASSIGN_BY_LIFE(void)
{
    int i, number;
    unsigned row, variable, chosen, value, best;
    signed char reg, chosen_register;
    unsigned mask, free;

    free = FREE_REGISTER_MASK();
    if (!free)
        return;
    for (ALL_VARIABLES(variable))
        VARIABLE(variable, excluded) |= ~free;
    for (;;) {
        best = 1;
        chosen = 0;
        chosen_register = 0;
        for (ALL_VARIABLES(variable)) {
            value = REGISTER_VALUE((struct Variable near *) variable, &reg, ~VARIABLE(variable, excluded));
            if (value > best) {
                chosen = variable;
                best = value;
                chosen_register = reg;
            }
        }
        if (!chosen)
            break;
        VARIABLE(chosen, flags) |= VARF_IN_REGISTER;
        VARIABLE(chosen, register_) = chosen_register;
        if (VARIABLE(chosen, symbol)) {
            SET_SYMBOL_REGISTER(VARIABLE(chosen, symbol), chosen_register);
            OPTIMIZATIONS_DONE |= 0x10;
        }
        row = CONFLICTS;
        mask = 1 << chosen_register;
        CLAIMED_REGISTERS |= mask;
        number = VARIABLE(chosen, number);
        for (i = 0; i < CANDIDATE_COUNT; i++, row += SET_SIZE)
            if (1 << (number & 7) & *(byte far *) MK_FP(REGISTER_DATA.segment, row + (number >> 3)))
                VARIABLE(CANDIDATE(i), excluded) |= mask;
    }
    ASSIGN_FPU_REGISTERS();
    REGISTER_DATA.used = 0;
    REGISTER_DATA.free = 0;
}

/* the same for real variables and the registers of the 8087 */
void far pascal ASSIGN_FPU_REGISTERS(void)
{
    int i, number;
    unsigned row, variable, chosen, best, value;
    signed char reg, chosen_register;
    unsigned mask, free;

    free = FREE_FPU_REGISTERS();
    if (!free)
        return;
    for (ALL_VARIABLES(variable))
        if (KIND_FLAGS[VARIABLE(variable, kind)] & KF_REAL)
            VARIABLE(variable, excluded) = ~free;
    CLAIMED_FPU_REGISTERS = 0;
    for (;;) {
        best = 1;
        chosen = 0;
        chosen_register = 0;
        for (ALL_VARIABLES(variable)) {
            value = FPU_REGISTER_VALUE(variable, &reg, ~VARIABLE(variable, excluded));
            if (value > best) {
                chosen = variable;
                best = value;
                chosen_register = reg;
            }
        }
        if (!chosen)
            return;
        VARIABLE(chosen, flags) |= VARF_IN_REGISTER;
        VARIABLE(chosen, register_) = chosen_register + 16;
        if (VARIABLE(chosen, symbol)) {
            SET_SYMBOL_REGISTER(VARIABLE(chosen, symbol), chosen_register);
            OPTIMIZATIONS_DONE |= 0x10;
        }
        row = CONFLICTS;
        mask = 1 << chosen_register;
        CLAIMED_FPU_REGISTERS |= mask;
        number = VARIABLE(chosen, number);
        /* match: two operations without code, as of an empty macro. The optimizer's hash, and so the order of what it moves out of the loop,
           depends on their number. */
        (void) 0;
        (void) 0;
        for (i = 0; i < CANDIDATE_COUNT; i++, row += SET_SIZE) {
            if (!(KIND_FLAGS[VARIABLE(CANDIDATE(i), kind)] & KF_REAL))
                continue;
            if (1 << (number & 7) & *(byte far *) MK_FP(REGISTER_DATA.segment, row + (number >> 3)))
                VARIABLE(CANDIDATE(i), excluded) |= mask;
        }
    }
}

/* The same without -Oe: a variable has its register in all of its scope. Each scope knows which registers are taken: by itself, by
   those around it, and in Block.first also by those inside. */
void far pascal ASSIGN_BY_SCOPE(void)
{
    register unsigned scope, mask;
    unsigned outer, free, chosen_scope, chosen, best;
    signed char reg;

    outer = CODE_FUNCTION.outer_scope;
    free = FREE_REGISTER_MASK();
    if (!free)
        return;
    for (;;) {
        chosen_scope = 0;
        chosen = 0;
        best = 1;
        reg = 0;
        FIND_BEST_VARIABLE(outer, &best, &chosen, &chosen_scope, &reg);
        if (!chosen)
            break;
        VARIABLE(chosen, flags) |= VARF_IN_REGISTER;
        VARIABLE(chosen, register_) = reg;
        if (VARIABLE(chosen, symbol))
            SET_SYMBOL_REGISTER(VARIABLE(chosen, symbol), reg);
        mask = 1 << reg;
        CLAIMED_REGISTERS |= mask;
        BLOCK_EXTRA(chosen_scope, used_registers) |= mask;
        for (scope = chosen_scope; scope; scope = BLOCK(scope, target))
            BLOCK(scope, first) |= mask;
        CLAIM_IN_SCOPES(BLOCK_INFO(chosen_scope, u.scope.inner), mask);
    }
}

/* looks for a better variable than BEST says, in a scope and those inside */
static void near pascal FIND_BEST_VARIABLE(register unsigned scope, unsigned far *best, unsigned far *best_variable, unsigned far *best_scope,
                                           signed char far *best_register)
{
    unsigned mask;
    signed char reg;
    unsigned value, variable;

    mask = ~(BLOCK(scope, first) | USED_REGISTERS);
    if (mask)
        for (ALL_VARIABLES(variable)) {
            if (VARIABLE(variable, scope) != scope)
                continue;
            value = REGISTER_VALUE((struct Variable near *) variable, &reg, mask);
            if (*best < value) {
                *best_variable = variable;
                *best_scope = scope;
                *best = value;
                *best_register = reg;
            }
        }
    for (scope = BLOCK_INFO(scope, u.scope.inner); scope; scope = BLOCK_INFO(scope, u.scope.sibling))
        FIND_BEST_VARIABLE(scope, best, best_variable, best_scope, best_register);
}

/* a register is taken in a scope, those beside it and those inside */
static void near pascal CLAIM_IN_SCOPES(register unsigned scope, register unsigned mask)
{
    while (scope) {
        BLOCK(scope, first) |= mask;
        BLOCK_EXTRA(scope, used_registers) |= mask;
        CLAIM_IN_SCOPES(BLOCK_INFO(scope, u.scope.inner), mask);
        scope = BLOCK_INFO(scope, u.scope.sibling);
    }
}

/* the number of the lowest bit that is set */
static int near pascal FIRST_REGISTER(unsigned mask)
{
    unsigned bit;
    signed char reg;

    for (reg = 0, bit = 1; !(bit & mask); bit <<= 1, reg++)
        ;
    return reg;
}

/* how much it is worth to have a variable in one of the registers of MASK, and in which one; 0 when it cannot be there */
static unsigned near pascal REGISTER_VALUE(register struct Variable near *variable, signed char far *reg, register unsigned mask)
{
    unsigned value, cost, byte_registers;

    if (!variable)
        return 0;
    if (VARIABLE(variable, flags) & (VARF_IN_REGISTER | VARF_IN_MEMORY | 0x80))
        return 0;
    /* the second word of a pair */
    if (VARIABLE(variable, flags) & 1 && variable > 2 &&
        VARIABLE(variable, symbol) == VARIABLE((struct Variable near *) variable - 1, symbol))
        return 0;
    mask &= ~VARIABLE(variable, excluded);
    if (!mask)
        return 0;
    switch (VARIABLE(variable, kind)) {
    case TK_CHAR:
    case TK_UCHAR:
        byte_registers = BYTE_REGISTERS_MASK();
        if (!(byte_registers & mask))
            return 0;
        if (VARIABLE(variable, shift_uses) && COUNT_REGISTERS & mask)
            mask &= COUNT_REGISTERS;
        *reg = FIRST_REGISTER(mask);
        break;
    case TK_SHORT:
    case TK_USHORT:
    case TK_INT:
    case TK_UINT:
    case TK_NEAR_PTR:
    case TK_SEG_PTR:
    case TK_ENUM:
        if (VARIABLE(variable, index_uses) && INDEX_REGISTERS & mask)
            if (VARIABLE(variable, segment_uses) > VARIABLE(variable, index_uses) && SEGMENT_REGISTERS & mask)
                mask &= SEGMENT_REGISTERS;
            else
                mask &= INDEX_REGISTERS;
        else if (VARIABLE(variable, segment_uses) && SEGMENT_REGISTERS & mask)
            mask &= SEGMENT_REGISTERS;
        if (!VARIABLE(variable, segment_uses))
            mask &= ~SEGMENT_REGISTERS;
        if (!mask)
            return 0;
        *reg = FIRST_REGISTER(mask);
        break;
    default:
        return 0;
    }
    if (VARIABLE(variable, flags) & VARF_WANTED)
        value = 0x8000;
    else if (1 << VARIABLE(variable, preferred_register) & mask) {
        value = 2;
        *reg = VARIABLE(variable, preferred_register);
    } else
        value = 0;
    value += VARIABLE(variable, use_count);
    if (INDEX_REGISTERS & 1 << *reg)
        value += VARIABLE(variable, index_uses);
    if (SEGMENT_REGISTERS & 1 << *reg)
        value += VARIABLE(variable, segment_uses);
    if (COUNT_REGISTERS & 1 << *reg)
        value += VARIABLE(variable, shift_uses);
    if (VARIABLE(variable, storage) == SC_PARAM)
        if (VARIABLE(variable, preferred_register))
            cost = 0;
        else
            cost = 2;
    else
        cost = 1;
    if (value < cost)
        return 0;
    return value - cost;
}

/* the same for a real variable and the registers of the 8087 */
static unsigned near pascal FPU_REGISTER_VALUE(register unsigned variable, signed char far *reg, unsigned mask)
{
    unsigned value, cost;

    if (!variable)
        return 0;
    if (VARIABLE(variable, flags) & (VARF_IN_REGISTER | VARF_IN_MEMORY))
        return 0;
    if (!mask)
        return 0;
    if (!(KIND_FLAGS[VARIABLE(variable, kind)] & KF_REAL))
        return 0;
    if (!FAST_FLOAT && VARIABLE(variable, kind) != TK_LDOUBLE)
        return 0;
    *reg = FIRST_REGISTER(mask);
    if (VARIABLE(variable, flags) & VARF_WANTED)
        value = 0x8000;
    else
        value = 0;
    value += VARIABLE(variable, use_count);
    cost = VARIABLE(variable, storage) == SC_PARAM ? 1 : 1;
    if (value < cost)
        return 0;
    return value - cost;
}

/* the place of a symbol in VARIABLES, with symbol 0 that of a new temporary one of the kind KIND. FLAGS: 2 volatile (probably),
   8 declared register, 10h the two words of it are variables of their own. */
int far pascal FIND_OR_ADD_VARIABLE(SYMBOL symbol, int kind, byte flags)
{
    register unsigned variable, high;
    int storage, own_kind;

    if (symbol && (variable = GET_SYMBOL_VARIABLE(symbol), variable))
        return variable;
    variable = TABLE_EXTEND(&VARIABLES, sizeof(struct Variable));
    RTL_MEMSET(MK_FP(VARIABLES.segment, variable), 0, sizeof(struct Variable));
    VARIABLE(variable, symbol) = symbol;
    VARIABLE(variable, preferred_register) = REG_NONE;
    if (symbol) {
        SET_SYMBOL_VARIABLE(symbol, variable);
        VARIABLE(variable, type) = SYMBOL_TYPE(symbol);
        VARIABLE(variable, kind) = KIND_OF_TYPE(VARIABLE(variable, type));
        VARIABLE(variable, segment) = SYMBOL_SEGMENT(symbol);
        VARIABLE(variable, storage) = storage = SYMBOL_CLASS(symbol);
        VARIABLE(variable, scope) = CURRENT_SCOPE_BLOCK;
        if (storage == SC_PARAM && CODE_FUNCTION.convention == 4)       /* interrupt */
            VARIABLE(variable, flags) = VARF_IN_MEMORY;
        else if (flags & 8)
            VARIABLE(variable, flags) = VARF_WANTED;
        else if (REGISTER_VARIABLES == 2)
            VARIABLE(variable, flags) = VARF_IN_MEMORY;
        else if (storage != SC_PARAM && storage != SC_AUTO)
            VARIABLE(variable, flags) = VARF_IN_MEMORY;
        if (flags & 2)
            VARIABLE(variable, flags) |= 0x80;
        if (flags & 0x10)
            VARIABLE(variable, flags) |= 1;
        if (storage != SC_AUTO)
            VARIABLE(variable, flags) |= VARF_ASSIGNED;
#ifndef IDE
        if (THIS_IN_REGISTER && IS_THIS(symbol)) {
            VARIABLE(variable, flags) |= VARF_IN_REGISTER;
            VARIABLE(variable, segment) = -2;
            VARIABLE(variable, register_) = REG_SI;
            THIS_VARIABLE = variable;
        }
#endif
        own_kind = VARIABLE(variable, kind);
        if ((VARIABLE(variable, storage) == SC_AUTO || VARIABLE(variable, storage) == SC_PARAM) &&
            (own_kind == TK_LONG || own_kind == TK_ULONG || own_kind == TK_FAR_PTR || own_kind == TK_HUGE_PTR)) {
            /* the second word has a record of its own behind this one */
            high = TABLE_EXTEND(&VARIABLES, sizeof(struct Variable));
            RTL_MEMSET(MK_FP(VARIABLES.segment, high), 0, sizeof(struct Variable));
            VARIABLE(high, storage) = SC_AUTO;
            VARIABLE(high, symbol) = symbol;
            VARIABLE(high, scope) = VARIABLE(variable, scope);
            VARIABLE(high, kind) = TK_UINT;
            VARIABLE(high, preferred_register) = REG_NONE;
            VARIABLE(high, flags) = VARIABLE(variable, flags);
            if (own_kind == TK_LONG || own_kind == TK_ULONG)
                VARIABLE(high, flags) |= VARF_IN_MEMORY;
            if (own_kind >= TK_ULONG) {
                VARIABLE(high, flags) |= 1;
                VARIABLE(variable, flags) |= 1;
            }
#ifndef IDE
            if (THIS_IN_REGISTER && IS_THIS(symbol)) {
                VARIABLE(high, flags) |= VARF_IN_REGISTER;
                VARIABLE(high, register_) = REG_DS;
                VARIABLE(high, segment) = -2;
            }
#endif
        }
    } else {
        VARIABLE(variable, scope) = CODE_FUNCTION.outer_scope;
        VARIABLE(variable, kind) = kind;
        VARIABLE(variable, storage) = SC_AUTO;
    }
    return variable;
}

/* for a use that needs the variable in memory */
void far pascal COUNT_VARIABLE_USE(int variable)
{
    VARIABLE(variable, flags) |= VARF_IN_MEMORY;
    VARIABLE(variable, use_count)++;
}

/* the end of a function: the symbols forget their variables */
void far pascal RELEASE_VARIABLE_TABLE(void)
{
    register unsigned variable;

    for (ALL_VARIABLES(variable))
        if (VARIABLE(variable, symbol))
            SET_SYMBOL_VARIABLE(VARIABLE(variable, symbol), 0);
    VARIABLES.free = 0;
    VARIABLES.used = 2;
    RESET_TEMP_POOL();
}
