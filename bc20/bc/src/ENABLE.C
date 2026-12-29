/* target: ovr181 */
/* opts: -mm -p -Y -O -Z -d -y */
/* which commands of the menus can be chosen now */
#include "COMMANDS.H"

void enableCommands(unsigned long mask, int off)
{
    if (off) disabledCommands |= mask;
    else disabledCommands &= ~mask;
}

int isEnabled(int command)
{
    struct commandBit *p = commandBits;
    int n = COMMAND_BITS;
    while (n--) {
        if (p->command == command) return (disabledCommands & (1L << p->bit)) == 0;
        p++;
    }
    return 1;
}
