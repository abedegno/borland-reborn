/* target: ovr154_STAOV087 */
/* opts: -mm -G -O -Z -p -Y */
/* Role: registers: tallies loop-weighted uses of each variable over the code-node list;
   REGVARS.C scores the register-variable candidates with them. Entry points: TALLY_WEIGHTED_USES. Map of
   all sources: docs/SOURCE-MAP.md. */
/* Overview: a pass run by GENERATE_FUNCTION_CODE before register variables are chosen.
   It walks every live code op of the function's code and switch blocks and adds the
   block's CNODE_LOOP_WEIGHT to counters in the variable table, so variables used inside
   loops score higher: VAR_USE_COUNT for plain uses, VAR_INDEX_WEIGHT when the variable is
   the address of an indirect access (good in BX/SI/DI), VAR_ES_CLASS_WEIGHT when it is the
   segment part of one (good in an ES-class register), VAR_SHIFT_COUNT_USES when it is a
   shift count (good in CX; counted by one, without the weight). It also records registers a variable may not use in
   VAR_EXCLUDED_REGS. A 'variable leaf' below is an op whose table flags have OPF_VARIABLE
   and not OPF_CALL (FLAGS(r) is the op's CODE_OP_INFO_TABLE flag long). Register variables are then
   chosen from these numbers (REGVARS.C). */

#include "VERSION.H"
#include <dos.h>
#include "DATA.H"
#include "OPCODE.H"
#include "POOL.H"
extern unsigned int FLOW_BLOCK_POOL_SEG; extern unsigned int VARIABLE_TABLE_SEG;
#define FLAGS(r) (*((unsigned long near *)(CODE_OP_INFO_TABLE + FAR_B(CODE_OP_POOL_SEG,(r),COP_OPCODE)*OP_INFO_SIZE)))

/* TALLY_WEIGHTED_USES: fills the weight counters described above for the current function. */
void far pascal TALLY_WEIGHTED_USES(void)
{
    /* position is counted up but never set or read */
    REGISTER_TC unsigned int node;
    unsigned int child,position,count;
    register unsigned int entry;
    REGISTER_NOT_TC unsigned int target;
    for (node=CODE_BLOCK_LIST_HEAD; node;) {
        if (CNODE_W(node,CNODE_KIND)==BLOCK_CODE || CNODE_W(node,CNODE_KIND)==BLOCK_SWITCH) {
            entry=CNODE_W(node,CNODE_FIRST_OP)*4;
            for (count=0; CNODE_W(node,CNODE_OP_COUNT)>count;
                 entry+=4,++count,position+=2) {
                if (COP_B(entry,COP_FLAGS)&COPF_DEAD) continue;
                /* A variable leaf: count a use. A byte variable (OP_VAR_B) cannot live in SI or DI
                   (no byte halves). */
                if ((FLAGS(entry)&(OPF_VARIABLE|OPF_CALL))==OPF_VARIABLE) {
                    VAR_W(OPND_W(entry,OPND_LEFT),VAR_USE_COUNT) += CNODE_W(node,CNODE_LOOP_WEIGHT);
                    if (COP_B(entry,COP_OPCODE)==OP_VAR_B)
                        VAR_W(OPND_W(entry,OPND_LEFT),VAR_EXCLUDED_REGS) |= REG_MASK_SI_DI;
                /* Indirect accesses (OP_MEM_B to OP_MEM_LDBL): the right operand is the segment, the left
                   the address; an address 'x + constant' (OP_ADD_W whose right side has
                   OPF_NO_OPERANDS) counts for x. */
                } else if (COP_B(entry,COP_OPCODE)>=OP_MEM_B && COP_B(entry,COP_OPCODE)<=OP_MEM_LDBL) {
                    if (OPND_W(entry,OPND_RIGHT)) {
                        child=OPND_W(entry,OPND_RIGHT)*4;
                        if ((FLAGS(child)&(OPF_VARIABLE|OPF_CALL))==OPF_VARIABLE)
                            VAR_W(OPND_W(child,OPND_LEFT),VAR_ES_CLASS_WEIGHT) += CNODE_W(node,CNODE_LOOP_WEIGHT);
                    }
                    target=OPND_W(entry,OPND_LEFT)*4;
                    if (COP_B(target,COP_OPCODE)==OP_ADD_W) {
                        child=OPND_W(target,OPND_RIGHT)*4;
                        if ((FLAGS(child)&(OPF_NO_OPERANDS|OPF_CALL))==OPF_NO_OPERANDS)
                            target=OPND_W(target,OPND_LEFT)*4;
                    }
                    if ((FLAGS(target)&(OPF_VARIABLE|OPF_CALL))==OPF_VARIABLE)
                        VAR_W(OPND_W(target,OPND_LEFT),VAR_INDEX_WEIGHT) += CNODE_W(node,CNODE_LOOP_WEIGHT);
                } else if (COP_B(entry,COP_OPCODE)>=OP_SHL_B && COP_B(entry,COP_OPCODE)<=OP_SAR_W) {
                    child=OPND_W(entry,OPND_RIGHT)*4;
                    if ((FLAGS(child)&(OPF_VARIABLE|OPF_CALL))==OPF_VARIABLE)
                        ++VAR_W(OPND_W(child,OPND_LEFT),VAR_SHIFT_COUNT_USES);
                /* Any other op working in place on its left operand (COPF_ASSIGN): when that operand is
                   a variable leaf not marked COPF_WRITTEN, count the use and keep the
                   variable out of the ES-class registers. */
                } else if (COP_B(entry,COP_FLAGS)&COPF_ASSIGN) {
                    target=OPND_W(entry,OPND_LEFT)*4;
                    if ((COP_B(target,COP_FLAGS)&COPF_WRITTEN)==0 && (FLAGS(target)&(OPF_VARIABLE|OPF_CALL))==OPF_VARIABLE) {
                        VAR_W(OPND_W(target,OPND_LEFT),VAR_EXCLUDED_REGS) |= REG_MASK_ES;
                        VAR_W(OPND_W(target,OPND_LEFT),VAR_USE_COUNT) += CNODE_W(node,CNODE_LOOP_WEIGHT);
                    }
                }
            }
        }
        node = CNODE_W(node,CNODE_NEXT);
    }
}
