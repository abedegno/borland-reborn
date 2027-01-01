/* in BCC: 49 at 160E */
/* in the IDE: 130 at 135A */
/* opts in the IDE: -K -b- */
/* SWITCHES.C: the switch statements of a function; SWITCH.C makes the code of each */
#include "CODE.H"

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
