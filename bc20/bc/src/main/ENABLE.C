/* target: ovr181 */
/* opts: -mm -p -Y -O -Z -d -y */
/* in 3.0: 54 at 0000 */
/* ENABLE.C: which commands of the menus can be chosen now */
#include "KEYS.H"
#include "EDITOR.H"
#include "MENUS.H"
#include "MAINLOOP.H"
#include "DEBUGGER.H"
#include "ENABLE.H"

unsigned long disabledCommands = 0;

/* the commands that a key gives, too. The items of the menus have their bits themselves */
struct commandBit commandBits[COMMAND_BITS] = {
#ifdef TC101
	{ SK_SAVE, CB_SOURCE },
#else
	{ SK_SAVE, CB_EDITOR },
#endif
	{ ORDER_CUT, CB_CUT },
	{ ORDER_COPY, CB_COPY },
	{ ORDER_PASTE, CB_PASTE },
	{ ORDER_CLEAR, CB_CUT },
	{ SK_PREVIOUS_MESSAGE, CB_PREVIOUS_ERROR },
	{ SK_NEXT_MESSAGE, CB_NEXT_ERROR },
	{ GO_TO_CURSOR, CB_SOURCE },
#ifdef BC30
	{ SK_COMPILE, CB_COMPILE },
#else
	{ SK_COMPILE, CB_SOURCE },
#endif
	{ ORDER_TOGGLE_BREAKPOINT, CB_SOURCE },
	{ ORDER_CALL_STACK, CB_CALL_STACK },
	{ ORDER_NEXT_WINDOW, CB_WINDOW },
	{ ORDER_ZOOM, CB_ZOOM },
	{ SK_CLOSE, CB_WINDOW },
	{ SK_MAKE, CB_MAKE },
	{ GO_RUN, CB_RUN },
	{ SK_TRACE, CB_RUN },
	{ SK_STEP, CB_RUN },
	{ ORDER_RESET, CB_DEBUGGING },
	{ ORDER_SIZE_MOVE, CB_WINDOW },
	{ ORDER_CUT, CB_CUT },
	{ ORDER_PASTE, CB_PASTE },
	{ ORDER_COPY, CB_COPY },
	{ ORDER_CLEAR, CB_CUT }
};

void enableCommands(unsigned long mask, int off)
{
	if (off) disabledCommands |= mask;
	else disabledCommands &= ~mask;
}

/* 1 also for a command without a bit: that one is always possible */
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
