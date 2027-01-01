/* in BCC: 52 at 135E */
/* in the IDE: 132 at 144E */
/* opts in the IDE: -K -b- */
/* VARUSES.C: counts the uses of each variable of a function, for REGVARS.C. A use counts as often as its block runs (by a guess),
   so the variables of loops come first. */
#include "CODE.H"
#include "OPCODE.H"

#define IS_VARIABLE(op)     ((OPERATIONS[OPCODE(op)].flags & (OPF_VARIABLE | OPF_CALL)) == OPF_VARIABLE)
#define IS_CONSTANT(op)     ((OPERATIONS[OPCODE(op)].flags & (OPF_NO_OPERANDS | OPF_CALL)) == OPF_NO_OPERANDS)

void far pascal TALLY_WEIGHTED_USES(void)
{
    OPERATION operand;
    unsigned count, place;
    BLOCK_PLACE block;
    register OPERATION op, target;

    for (block = (BLOCK_PLACE) CODE_FUNCTION.first_block; block; block = (BLOCK_PLACE) BLOCK(block, next))
        if (BLOCK(block, kind) == BLOCK_CODE || BLOCK(block, kind) == BLOCK_SWITCH) {
            place = BLOCK(block, first) << 1;
            op = OPERATION_AT(BLOCK(block, first));
            for (count = 0; BLOCK(block, count) > count; op++, count++, place += 2) {
                if (OP_FLAGS(op) & COPF_DEAD)
                    continue;
                if (place < TARGET_VARIABLES.used && *(unsigned far *) MK_FP(TARGET_VARIABLES.segment, place))
                    VARIABLE(*(unsigned far *) MK_FP(TARGET_VARIABLES.segment, place), use_count) += BLOCK_INFO(block, weight);
                if (IS_VARIABLE(op)) {
                    VARIABLE(LEFT(op), use_count) += BLOCK_INFO(block, weight);
                    if (OPCODE(op) == OP_VAR_B)
                        VARIABLE(LEFT(op), excluded) |= WORD_ONLY_REGISTERS;
                } else if (OPCODE(op) >= OP_MEM_B && OPCODE(op) <= OP_MEM_LDBL) {
                    if (RIGHT(op)) {
                        operand = OPERATION_AT(RIGHT(op));
                        if (IS_VARIABLE(operand))
                            VARIABLE(LEFT(operand), segment_uses) += BLOCK_INFO(block, weight);
                    }
                    /* an address with a constant added counts for the rest of it */
                    target = OPERATION_AT(LEFT(op));
                    if (OPCODE(target) == OP_ADD_W) {
                        operand = OPERATION_AT(RIGHT(target));
                        if (IS_CONSTANT(operand))
                            target = OPERATION_AT(LEFT(target));
                    }
                    if (IS_VARIABLE(target))
                        VARIABLE(LEFT(target), index_uses) += BLOCK_INFO(block, weight);
                } else if (OPCODE(op) >= OP_SHL_B && OPCODE(op) <= OP_SAR_W) {
                    operand = OPERATION_AT(RIGHT(op));
                    if (IS_VARIABLE(operand))
                        VARIABLE(LEFT(operand), shift_uses)++;
                } else if (OP_FLAGS(op) & COPF_ASSIGN) {
                    target = OPERATION_AT(LEFT(op));
                    if (!(OP_FLAGS(target) & COPF_WRITTEN) && IS_VARIABLE(target) && !(OP_FLAGS(op) & COPF_DONE)) {
                        VARIABLE(LEFT(target), excluded) |= SEGMENT_REGISTERS;
                        VARIABLE(LEFT(target), use_count) += BLOCK_INFO(block, weight);
                    }
                }
            }
        }
}
