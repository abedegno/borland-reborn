/* in BCC: 65 at 0000 */
/* in the IDE: 129 at 0000 */
/* opts in the IDE: -K -b- */
/* NEXTBLK.C: the way from one block to the next for the optimizer. */
#include "CODE.H"

/* the next block after this one that makes code: not a label, and not where a scope begins or ends; 0 when there is none */
unsigned far pascal CODE_BLOCK_AFTER(register BLOCK_PLACE block)
{
    if (!block)
        return 0;
    while (BLOCK(block, next) && BLOCK(BLOCK(block, next), kind) != BLOCK_CODE && BLOCK(BLOCK(block, next), kind) != BLOCK_SWITCH &&
           BLOCK(BLOCK(block, next), kind) != BLOCK_ASM)
        block = (BLOCK_PLACE) BLOCK(block, next);
    return BLOCK(block, next);
}
