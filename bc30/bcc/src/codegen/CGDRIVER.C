/* in BCC: 49 at 13C8 */
/* CGDRIVER.C: the order of the work on a function, from its blocks to the machine code */
#include "CODE.H"
#include "OPTIONS.H"

/* makes the code of the function in work. FILE and LINE are where it ends. */
void far pascal GENERATE_FUNCTION(int file, int line)
{
    int offset;

    INIT_SWITCH_TABLES();
    if (OPTIMIZE_JUMPS || GLOBAL_SUBEXPRESSIONS || COMPACT_LOOPS || INDUCTION_VARIABLES || SUPPRESS_RELOADS)
        RESOLVE_JUMP_TARGETS();
    if (!INDUCTION_VARIABLES && OPTIMIZE_JUMPS)
        IMPROVE_JUMPS();
    if (OPTIMIZE_JUMPS)
        IMPROVE_SWITCH_CASES();
    BEGIN_CODE_STREAM();
    LOWER_SWITCHES();
    PARAMETER_REGISTERS = 0;
    RESULT_REGISTERS = 0;
    if (CODE_FUNCTION.convention == 3 && !(TYPE_ATTRIBUTES(SYMBOL_TYPE(CODE_FUNCTION.symbol)) & (0x82)))
        CHOOSE_FASTCALL_REGISTERS();
    if (OPTIMIZE_JUMPS)
        SIMPLIFY_CONSTANT_OPERATIONS();
    if (GLOBAL_SUBEXPRESSIONS || COMPACT_LOOPS || INDUCTION_VARIABLES)
        FIND_LOOPS();
    if (INDUCTION_VARIABLES)
        REPLACE_INDUCTION_VARIABLES();
    if (COMPACT_LOOPS || MOVE_INVARIANTS)
        TEST_LOOPS_AT_THEIR_END();
    if (GLOBAL_SUBEXPRESSIONS || LOCAL_SUBEXPRESSIONS) {
        MAP_SEGMENTS_MARK_OPERANDS();
        ELIMINATE_SUBEXPRESSIONS();
    }
    if (INDUCTION_VARIABLES)
        IMPROVE_JUMPS();
    if (GLOBAL_REGISTERS)
        FIND_LIVE_VARIABLES();
    if (REMOVE_DEAD_STORES)
        IMPROVE_JUMPS();
    TALLY_WEIGHTED_USES();
    MAP_SEGMENTS_MARK_OPERANDS();
    ALLOCATE_REGISTERS(1);
    if (REGISTER_VARIABLES) {
        ASSIGN_REGISTER_VARIABLES();
        MARK_OPERANDS_AGAIN();
        ALLOCATE_REGISTERS(2);
    }
    if (GLOBAL_REGISTERS)
        FORGET_LIVE_VARIABLES();
    RESOLVE_STACK_BALANCE();
    if (!OPTIMIZE_SPEED && !(CODEGEN_FLAGS & 0x40))
        CROSS_JUMP_PASS();
    if (SUPPRESS_RELOADS)
        ELIMINATE_REDUNDANT_LOADS();
    if (CODE_FUNCTION.outer_scope) {
        offset = 0;
        if (WINDOWS_MODE == WIN_EXPORT_ALL || WINDOWS_MODE == WIN_DLL || WINDOWS_MODE == WIN_SMART) {
            if (CODE_FUNCTION.flags & 1 && !(CODE_FUNCTION.convention & 4))
                offset = -2;            /* of DS, which a function for Windows puts first */
        } else if (WINDOWS_MODE == WIN_EXPLICIT || WINDOWS_MODE == WIN_DLL_EXPLICIT)
            if (CODE_FUNCTION.flags & 1 && CODE_FUNCTION.flags & 0x82)
                offset = -2;
        ASSIGN_LOCAL_OFFSETS(CODE_FUNCTION.outer_scope, offset, 0);
        ASSIGN_LOCAL_OFFSETS(CODE_FUNCTION.outer_scope, -CODE_FUNCTION.locals_size, 1);
        CODE_FUNCTION.locals_size += offset;
        COMPUTE_PARAMS_SIZE();
    }
    if (OPTION_DEBUG) {
        REGISTER_DATA.used = 0;
        REGISTER_DATA.free = 0;
    }
    if (OPTIMIZE_JUMPS && REMOVE_DEAD_STORES) {
        RESOLVE_JUMP_TARGETS();
        IMPROVE_JUMPS();
    }
    EMIT_PROLOGUE();
    EMIT_FUNCTION_BODY(file, line);
    EMIT_EPILOGUE(file, line, 1);
    EMIT_SWITCH_TABLES();
    SHRINK_JUMPS_AND_EMIT();
    RELEASE_VARIABLE_TABLE();
    CLEAR_VARIABLE_TABLE();
}

void far pascal INIT_SWITCH_TABLES(void)
{
    SWITCH_TABLES = 0;
}

/* turns the switches of the function into compares and tables */
void far pascal LOWER_SWITCHES(void)
{
    unsigned block, next;

    for (block = CODE_FUNCTION.first_block; block; block = next) {
        next = BLOCK(block, next);      /* new blocks come behind this one */
        if (BLOCK(block, kind) == BLOCK_SWITCH)
            LOWER_SWITCH(block);
    }
}
