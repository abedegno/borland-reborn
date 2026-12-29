/* target: seg009 */
/* opts: -mm -O -d -Y -Z */
/* HINTLINE.C: the last line of the screen, which says what the function keys do, and the debugger's state at the right of
   the menu line */
#include "B2.H"

extern struct hints mainHints;		/* 1FE4h (ovr103) */

static hintTable current = &mainHints;
char toScreenToo = 1;			/* 0: only into the image of the screen, unless a menu is open */
char stateShown = -1;			/* STATE_ */
char *stateNames[] = {
	"READY", "WAIT ", "RECORDING", "RUNNING", "MENU ", "PROMPT", "ERROR", "MOVE/RESIZE", "MOVE", "HELP", "STATUS",
	"PLAYBACK", "READY..."
};

char shiftsNow;				/* the shift keys that the line is for */
char delayed;				/* the time is up and the hints for them show */
long hintsSince;
char hintsStale;			/* it has to be drawn anew */

#define NOTHING_PRESSED	(-1)

/* the line AREA with the hints from H on; hint number PRESSED in the colour of a button that is down */
static void near pascal drawHints(rectangle *area, hint *h, int pressed)
{
	int left, n = 0;
	int *cells;
	int text, key, textPressed, keyPressed;
	register int *p;
	register unsigned char *s;

	left = widthOf(area);
	p = cells = newZeroed(left * sizeof(int));
	text = C_MENU;
	key = C_MENU_LETTER;
	textPressed = C_HINT_PRESSED;
	keyPressed = C_KEY_PRESSED;
	if (cells) {
		fillWords(p, CELL(text, ' '), left);
		if (!h->text)
			p++;
		while ((s = (unsigned char *)h->key) != 0) {
			if ((left -= strlen((char *)s) + strlen(h->text) + 1) < 0)
				break;
			while (*s)
				*p++ = CELLOF(n == pressed ? keyPressed : key, *s++);
			s = (unsigned char *)h->text;
			if (s) {
				*p++ = CELL(n == pressed ? textPressed : text, '-');
				while (*s)
					*p++ = CELLOF(n == pressed ? textPressed : text, *s++);
			}
			p++;
			left--;
			h++;
			n++;
		}
		if ((toScreenToo || menusOpen) && !programShown)
			toScreen(cells, area);
		drawPart(cells, area);
		dispose(cells);
	}
}

static void near pascal drawLastLine(register hint *h, register int pressed)
{
	rectangle r;

	r = ownScreen;
	r.top = r.bottom;
	drawHints(&r, h, pressed);
}

/* the hints for the shift keys that are down, or 0 */
static hint * near pascal hintsFor(register int shifts)
{
	register hint *h;

	if (!shifts || dialogDepth) {
		if (current->plain)
			return current->plain;
	} else if (shifts & SHIFT_ALT) {
		if (!dialogDepth && current->alt)
			return current->alt;
	} else if (shifts & SHIFT_CTRL) {
		if (current->ctrl) {
			if ((h = (*current->ctrl)()) != 0)
				return h;
			return current->plain;
		}
	} else if (shifts & SHIFT_SHIFT) {
		if (current->shift)
			return current->shift;
	}
	return 0;
}

void far showHints(register int shifts)
{
	register hint *h;

	if ((h = hintsFor(shifts)) != 0)
		drawLastLine(h, NOTHING_PRESSED);
	if (hintHeld == 1)
		pressHint(lastMouseEvent()->at.column, 1);
}

#define DELAY	9			/* ticks */

/* Called again and again while the debugger waits. The hints for a shift key come when it has been down for half a second */
void far updateHints(void)
{
	char old = shiftsNow;
	register int delay;

	shiftsNow = shiftKeys() & SHIFT_ALL;
	delay = dialogDepth && (shiftsNow & SHIFT_ALT) ? 0 : DELAY;
	if (hintsStale || (shiftsNow ^ old)) {
		if (shiftsNow && !hintsStale) {
			delayed = 0;
			hintsSince = ticks();
		} else
			showHints(shiftsNow);
	} else if (!delayed && shiftsNow && ticks() >= hintsSince + delay || hintsStale) {
		if (delay)
			showHints(shiftsNow);
		hintsSince -= delay;
		delayed = 1;
	}
	hintsStale = 0;
}

/* only into the image of the screen */
void far drawMenuLine(void)
{
	hintsStale = 1;
	toScreenToo = 0;
	updateHints();
	toScreenToo = 1;
}

hintTable far pascal setHints(register hintTable new)
{
	hintTable old = current;

	if (current != new) {
		current = new;
		hintsStale = 1;
	}
	return old;
}

void far pascal setState(char state)
{
	if (state != stateShown && !programShown) {
		stateShown = state;
		drawState();
	}
}

#define STATE_WIDTH	11

void far drawState(void)
{
	rectangle r;
	int blank, colour;
	int cells[STATE_WIDTH];
	register unsigned char *s;
	register int *p;

	r = ownScreen;
	blank = C_MENU;
	colour = C_STATE;
	if (stateShown != -1 && programShown == 0) {
		r.bottom = r.top;
		r.left = r.right - (STATE_WIDTH - 1);
		fillWords(cells, CELL(blank, ' '), STATE_WIDTH);
		s = (unsigned char *)stateNames[stateShown];
		p = cells + STATE_WIDTH - strlen((char *)s);
		while (*s)
			*p++ = CELLOF(colour, *s++);
		drawPart(cells, &r);
		toScreen(cells, &r);
	}
}

int far pressHint(int column, int press)
{
	register int x = 0;
	int code = 0;
	hint *first;
	int width;
	register hint *h;

	if ((h = first = hintsFor(shiftKeys() & SHIFT_ALL)) != 0) {
		while (h->key) {
			width = strlen(h->key) + strlen(h->text) + 1;
			if (column >= x) {		/* match: not one condition with the next */
				if (x + width > column) {
					if (!press)
						return h->code;
					code = h->code;
					break;
				}
				x += width + 1;
				h++;
			} else
				break;
		}
		drawLastLine(first, code ? h - first : NOTHING_PRESSED);
	}
	return 0;
}
