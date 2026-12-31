/* TD.H: what all files share: places, addresses, numbers, messages and time, and with the headers that it reads memory, lists and
   strings. The names of the program are not Borland's: they say what a thing does */
#ifndef TD_H
#define TD_H

#include "CLIB.H"
#include "MEMORY.H"
#include "LISTS.H"
#include "STRINGS.H"

/* a number that is another one in Turbo Debugger 3.0, for the tables of messages, helps and hint texts have grown there */
#ifdef BC30
#define BY_VERSION(before, from30)	from30
#else
#define BY_VERSION(before, from30)	before
#endif

/* ---- places and rectangles. Both corners of a rectangle belong to it. The code often handles a place, or a
   corner, as one int, with the row in the high byte: so two places are added, too */
typedef struct {
	char column, row;
} place;
#define WHOLE(p)	(*(int *)&(p))			/* a place as one int */
#define FIRST(r)	(*(int *)&(r)->left)		/* the corners of a rectangle */
#define LAST(r)		(*(int *)&(r)->right)
#define FRAME_EDGE	0x101				/* a place: one column and one row, as wide as a frame */

typedef struct {
	char left, top, right, bottom;
} rectangle;

/* ---- an address in the program that is debugged */
typedef struct {
	unsigned offset, segment;
} address;

typedef struct {			/* a line of the source */
	int module;
	int file;			/* counts from 0 among the files of the module */
	int line;
} sourcePlace;
typedef union {
	address at;
	char far *pointer;
} location;

#define POINTER(at)	(*(void far **)&(at))		/* an address that is one of the debugger's own */

/* ---- a message: a text, and the number of its help. MESSAGES.H has their tables. TD286.EXE has the texts in DGROUP, which overlays do not
   need there; in the others they are far, each in a segment of its own */
#ifdef TD286
#define TEXT_FAR
#else
#define TEXT_FAR	far
#endif
/* the menus moved out of DGROUP with 3.0, too, but not in TD286.EXE */
#if defined(BC30) && !defined(TD286) && !defined(INSTALLER)
#define MENU_FAR	far
#else
#define MENU_FAR
#endif
typedef struct {
	char TEXT_FAR *text;
	int help;
} message;

/* ---- numbers (MINMAX.C) */
int far pascal clamp(int *n, int least, int most);
int far pascal larger(int a, int b);
int far pascal smaller(int a, int b);
unsigned long far pascal largerLong(long a, long b);
unsigned long far pascal smallerLong(long a, long b);
int far pascal between(int n, int least, int most);
int far pascal compareNumbers(unsigned a, unsigned b);		/* -1, 0 or 1 */

/* ---- time (CLOCK.C) and sound (BEEP.C) */
long far ticks(void);
void far pascal waitTicks(int n);
int far pascal formatTime(char *to);
#ifdef BC30
int far dateOrder(void);			/* of the country: 0 month first, 1 day first, 2 year first */
#endif
void far errorBeep(void);
void far shortBeep(void);

#endif
