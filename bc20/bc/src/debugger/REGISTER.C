/* target: ovr177 */
/* opts: -mm -p -Y -O -Z -d -y -rd */
/* in 3.0: 45 at 0C2F */
/* REGISTER.C: the window with the registers of the debugged program */
#include "KEYS.H"
#include "SCREEN.H"
#include "SCRCOLRS.H"
#include "IDEWIN.H"
#include "NUMTEXT.H"
#include "DEBUGGER.H"
#include "HELPNUMS.H"


/* the processor's flags */
struct flagBits {
	unsigned c : 1, : 1, p : 1, : 1, a : 1, : 1, z : 1, s : 1, t : 1, i : 1, d : 1, o : 1;
};

#define LABEL_COLOUR	messageColours[TITLE_COLOUR]
#define VALUE_COLOUR	messageColours[TEXT_COLOUR]

void drawRegisters(register struct window near *w)
{
#ifdef BC30
	struct flagBits far *flags;
	char text[80];
#else
	char text[80];
	register struct flagBits near *flags;
#endif

	if (w != NO_WINDOW) {
		usePage(PAGE_OF(w));
		setColour(VALUE_COLOUR, 0);
		hexText(programRegisters->ax, text);
		writeInColour(2, 1, "AX ", LABEL_COLOUR);
		typeText(text);
		hexText(programRegisters->dx, text);
		writeInColour(10, 1, "DX ", LABEL_COLOUR);
		typeText(text);
		hexText(programRegisters->bx, text);
		writeInColour(2, 2, "BX ", LABEL_COLOUR);
		typeText(text);
		hexText(programRegisters->cx, text);
		writeInColour(10, 2, "CX ", LABEL_COLOUR);
		typeText(text);
		hexText(programRegisters->cs, text);
		writeInColour(2, 3, "CS ", LABEL_COLOUR);
		typeText(text);
		hexText(programRegisters->ip, text);
		writeInColour(10, 3, "IP ", LABEL_COLOUR);
		typeText(text);
		hexText(programRegisters->ds, text);
		writeInColour(2, 4, "DS ", LABEL_COLOUR);
		typeText(text);
		hexText(programRegisters->si, text);
		writeInColour(10, 4, "SI ", LABEL_COLOUR);
		typeText(text);
		hexText(programRegisters->es, text);
		writeInColour(2, 5, "ES ", LABEL_COLOUR);
		typeText(text);
		hexText(programRegisters->di, text);
		writeInColour(10, 5, "DI ", LABEL_COLOUR);
		typeText(text);
		hexText(programRegisters->ss, text);
		writeInColour(2, 6, "SS ", LABEL_COLOUR);
		typeText(text);
		hexText(programRegisters->sp, text);
		writeInColour(10, 6, "SP ", LABEL_COLOUR);
		typeText(text);
		hexText(programRegisters->bp, text);
		writeInColour(2, 7, "BP ", LABEL_COLOUR);
		typeText(text);
#ifdef BC30
		flags = (struct flagBits far *)&programRegisters->flags;
#else
		/* the segment is lost, but the registers are in DGROUP */
		flags = (struct flagBits near *)&programRegisters->flags;
#endif
		numberText(flags->c, text);
		writeInColour(2, 8, "c=", LABEL_COLOUR);
		typeText(text);
		numberText(flags->z, text);
		writeInColour(6, 8, "z=", LABEL_COLOUR);
		typeText(text);
		numberText(flags->s, text);
		writeInColour(10, 8, "s=", LABEL_COLOUR);
		typeText(text);
		numberText(flags->o, text);
		writeInColour(14, 8, "o=", LABEL_COLOUR);
		typeText(text);
		numberText(flags->p, text);
		writeInColour(2, 9, "p=", LABEL_COLOUR);
		typeText(text);
		numberText(flags->i, text);
		writeInColour(6, 9, "i=", LABEL_COLOUR);
		typeText(text);
		numberText(flags->a, text);
		writeInColour(10, 9, "a=", LABEL_COLOUR);
		typeText(text);
		numberText(flags->d, text);
		writeInColour(14, 9, "d=", LABEL_COLOUR);
		typeText(text);
		usePage(PAGE_OF(activeWindow));
	}
}

/* the window has the keyboard, with which nothing can be done here; returns the command that ends that */
int waitInRegisters(void)
{
	unsigned place;
	register int key;
	register struct window near *w;

	w = topOfKind(REGISTER_WINDOW);
	for (;;) {
		helpNumber = HC_REGISTER_WINDOW;
		statusText = statusForState();
		key = keyOf(READ_KEY());
		if (key < -1) break;
		if (key == MOUSE_DOWN && pageAt(lastKey->at, &place) != PAGE_OF(w)) {
			key = PRESSED_OUTSIDE;
			break;
		}
	}
	return key;
}

void redrawRegisters(void)
{
	if (kindIsOpen(REGISTER_WINDOW)) drawRegisters(topOfKind(REGISTER_WINDOW));
}
