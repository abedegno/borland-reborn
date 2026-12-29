/* COMMANDS.H: the commands of the menus */
#ifndef COMMANDS_H
#define COMMANDS_H

/* a command that is not always possible, and its bit in disabledCommands */
struct commandBit { int command; char bit; char unused; };
#define COMMAND_BITS	24
extern unsigned long disabledCommands;			/* DS:2990 */
extern struct commandBit commandBits[COMMAND_BITS];	/* DS:2994 */

/* ---- ENABLE.C */
extern void enableCommands(unsigned long mask, int off);
extern int isEnabled(int command);

#endif
