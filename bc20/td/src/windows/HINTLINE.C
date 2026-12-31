/* target: seg009 */
/* tprof: seg026 */
/* tdw: seg023_0816 */
/* td286: seg081 */
/* td286 bc30: seg085 */
/* opts: -mm -O -d -Y -Z */
/* tprof bc30: seg031 */
/* tdw bc30: seg028_08AC */
/* tprofw bc30: seg023_1862 */
/* td bc30: seg009 */
/* HINTLINE.C: the last line of the screen, which says what the function keys do, or what a menu's item does; and the debugger's state
   at the right of the menu line. The hints change while Shift, Ctrl or Alt is down. The mouse can press them like buttons */
#include "MENUS.H"
#include "DIALOG.H"

extern char hintHeld;			/* MOUSE.C: a mouse button is down on a hint */

#define NO_STATE	(-1)			/* before the first one is set */

static hintTable current = &mainHints;
char toScreenToo = 1;			/* 0: only into the image of the screen, unless a menu is open */
char stateShown = NO_STATE;			/* STATE_ */
char *stateNames[] = {			/* in the order of STATE_ */
	"READY", "WAIT ", "RECORDING", "RUNNING", "MENU ", "PROMPT", "ERROR", "MOVE/RESIZE", "MOVE", "HELP", "STATUS",
	"PLAYBACK", "READY..."
};

static long heldSince;				/* when the shift keys were pressed */
static char delayed;				/* the time is up and the hints for them show */
static char currentModifiers;			/* the shift keys that the line is for */
char hintsStale;			/* it has to be drawn anew */

#define NOTHING_PRESSED	(-1)

/* draw the line AREA with the hints from H on, as many as it has room for; hint number PRESSED in the colour of a button that is down */
static void near pascal drawHints(rectangle *area, hint *h, int pressed)
{
	int left, n = 0;
	int *cells;
	int text, key, textPressed, keyPressed;
	int *p;

	left = widthOf(area);
	cells = newZeroed(left * sizeof(int));
	p = cells;
	text = C_MENU;
	key = C_MENU_LETTER;
	textPressed = C_HINT_PRESSED;
	keyPressed = C_KEY_PRESSED;
	if (cells) {
		unsigned char *s;

		fillWords(p, CELL(text, ' '), left);
		if (!h->text)			/* one text alone: the explanation of a menu item */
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

static void near pascal drawLastLine(hint *h, int pressed)
{
	rectangle r;

	r = ownScreen;
	r.top = r.bottom;
	drawHints(&r, h, pressed);
}

/* the hints for the shift keys that are down, or 0 */
static hint * near pascal hintsFor(int shifts)
{
	hint *h;

	if (!shifts || dialogState) {
		if (current->plain)
			return current->plain;
	} else if (shifts & SHIFT_ALT) {
		if (!dialogState && current->alt)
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

void far showHints(int shifts)
{
	hint *h;

	h = hintsFor(shifts);
	if (h)
		drawLastLine(h, NOTHING_PRESSED);
	if (hintHeld == 1)
		pressHint(lastMouseEvent()->at.column, 1);
}

#define DELAY	9			/* ticks of the clock */

/* Called again and again while the debugger waits. The hints for a shift key come when it has been down for half a second */
void far updateHints(void)
{
	char old = currentModifiers;
	int delay;

	currentModifiers = shiftKeys() & SHIFT_ALL;
	delay = dialogState && (currentModifiers & SHIFT_ALT) ? 0 : DELAY;
	if (hintsStale || (currentModifiers ^ old)) {
		if (currentModifiers && !hintsStale) {
			delayed = 0;
			heldSince = ticks();
		} else
			showHints(currentModifiers);
	} else if (!delayed && currentModifiers && ticks() >= heldSince + delay || hintsStale) {
		if (delay)
			showHints(currentModifiers);
		heldSince -= delay;
		delayed = 1;
	}
	hintsStale = 0;
}

/* draw the hints, but only into the image of the screen: redrawAll() shows all of it at once then */
void far drawHintLine(void)
{
	hintsStale = 1;
	toScreenToo = 0;
	updateHints();
	toScreenToo = 1;
}

/* the hints that show from now on; gives back the ones before, for the caller to put back */
hintTable far pascal setHints(hintTable new)
{
	hintTable old = current;

	if (current != new) {
		current = new;
		hintsStale = 1;
	}
	return old;
}

/* show STATE, a STATE_, unless it shows already */
void far pascal setState(char state)
{
	if (state != stateShown && !programShown) {
		stateShown = state;
		drawState();
	}
}

/* at the right end of the menu line */
void far drawState(void)
{
	int cells[STATE_WIDTH];
	rectangle r;
	int blank, colour;
	unsigned char *s;
	int *p;

	r = ownScreen;
	blank = C_MENU;
	colour = C_STATE;
	if (stateShown != NO_STATE && programShown == 0) {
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

/* what the hint at COLUMN of the last line does. PRESS 0: the button was released, and the answer is the hint's key, or 0. PRESS 1:
   draws the hint like a button that is down, or none when there is none; the answer is 0 */
int far pressHint(int column, int press)
{
	int x = 0;
	int code = 0;
	hint *first;
	hint *h;

	h = first = hintsFor(shiftKeys() & SHIFT_ALL);
	if (h) {
		while (h->key) {
			int width;

			width = strlen(h->key) + strlen(h->text) + 1;
			if (column >= x) {		/* match: not one condition with the next */
				if (x + width > column) {
					if (!press)
						return h->code;
					code = h->code;
					break;
				}
#ifndef BC30
				x += width + 1;
				h++;
#endif
			} else
				break;
#ifdef BC30
			x += width + 1;
			h++;
#endif
		}
		drawLastLine(first, code ? h - first : NOTHING_PRESSED);
	}
	return 0;
}
