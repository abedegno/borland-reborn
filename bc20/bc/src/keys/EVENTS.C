/* target: seg033 */
/* opts: -mm -p -Y -O -Z -d -y */
/* in 3.0: 29 at 0000 */
/* EVENTS.C: what the user does: the queue of keys and events of the mouse, which KEYQUEUE.ASM and MOUSEINT.ASM fill; and the status line,
   whose items the mouse can press like keys */
#include <dos.h>
#include "VERSION.H"
#include "RTL.H"
#include "HANDLES.H"
#include "SCREEN.H"
#include "SCRCOLRS.H"
#include "VIDEO.H"
#include "KEYS.H"
#include "MOUSE.H"
#include "IDEWIN.H"
#include "MENUS.H"
#include "HELPFILE.H"
#include "MESSAGE.H"
#include "LOADPROG.H"
#include "FILENAME.H"

#define QUEUE_LENGTH	128
#define REPEAT_DELAY	4		/* ticks until a button that is held down repeats its meaning */
#define ANY_KEY		(-1)		/* for refreshStatus() */
#define COLOUR_CODE	'\xFF'		/* in the text of an item, see showText() */

#define ITEM(p)		((statusItem far *)farAddress(p))
/* an item in its usual colours */
#define SHOW_ITEM(p)	setColour(statusColours[PLAIN_COLOUR], 0); moveCursor(ITEM(p)->left, 0); showText(ITEM(p)->text)

unsigned long repeatMoment;		/* when a button that is held down gives its command again; 0: not begun */
statusItem far *drawnLine;		/* what the status line shows */
int dialogActive;
char lastDirectory[64];			/* for DOSFILE.ASM: the current directory of a drive, */
char lastDirectoryDrive;		/* and that drive; 0: ask DOS */
struct keyEvent keyQueue[QUEUE_LENGTH];
statusItem far *heldStatus;		/* the line that showStatus() has put there; it stays until the next key */

struct keyEvent *nextKey = keyQueue;		/* the oldest one in the queue */
struct keyEvent *freeKey = keyQueue;		/* the place behind the newest one; the queue is empty when both are equal */
struct keyEvent *keyQueueStart = keyQueue;
struct keyEvent *keyQueueEnd = keyQueue + QUEUE_LENGTH;
struct keyEvent *lastKey = keyQueue;		/* the one that was taken last */
struct keyEvent *newestKey = keyQueue;		/* a movement of the mouse takes the place of the one before */
int givenMeaning = -1, givenCommand = -1;
int dropMouse = 0;			/* leave out what the mouse does until a button goes down, or a key */
int noHelp = 0;				/* F1 is a key like others */
statusItem far *statusText = usualStatus;
statusItem far *unusedStatus = usualStatus;	/* nothing uses it */
unsigned char windowsOpen = 0;

/* writes TEXT at the cursor. A byte FFh is followed by a colour, 1 to 6 for statusColours[], or by a column and 80h to go to */
static void near showText(char far *text)
{
	char *next;
	register char *code;
	register char *from;
	int colour = statusColours[PLAIN_COLOUR];
	char copy[2 * SCREEN_COLUMNS];

	from = copy;
	STRING_COPY(copy, farAddress(text));
	do {
		setColour(colour, 0);
		code = findCharacter(from, COLOUR_CODE);
		if (!code)
			typeText(from);
		else {
			*code++ = 0;
			typeText(from);
			switch (*code) {
				case 1: colour = statusColours[0]; break;
				case 2: colour = statusColours[1]; break;
				case 3: colour = statusColours[2]; break;
				case 4: colour = statusColours[3]; break;
				case 5: colour = statusColours[4]; break;
				case 6: colour = statusColours[5]; break;
				default:
					if (*code & 0x80) moveCursor(*code & 0x7F, 0);
			}
		}
		from = code + 1;
	} while (code && *from);
}

/* columns that it takes */
char far itemWidth(char far *text)
{
	int width = 0;

	text = farAddress(text);
	while (*text)
		if (*text++ == COLOUR_CODE) width--;
		else width++;
	return width;
}

void far showStatusLine(statusItem far *items)
{
	int page, column;
	register int i;

	page = usePage(boxes[STATUS_LINE_BOX].page);
	moveCursor(1, 1);
	setColour(statusColours[PLAIN_COLOUR], 0);
	column = 1;
	for (i = 0; ; i++) {
		statusItem far *item;

		if (!(item = ITEM(items) + i)->text) break;
#ifdef BC30
		if (item->when == ST_ALTERNATE && !alternateKeys) {
			item->left = SCREEN_COLUMNS + 1;	/* the mouse cannot be there */
			continue;
		}
		if (item->when == ST_CUA && alternateKeys) {
			item->left = SCREEN_COLUMNS + 1;
			continue;
		}
#endif
		item->left = column;
		column += itemWidth(item->text);
		(item = ITEM(items) + i)->right = column;
		showText(item->text);
	}
	{
		struct page far *line = pageRecord();
		unsigned width = line->textRight - line->textLeft + 1;

		while (column++ <= width) typeText(" ");
	}
	usePage(page);
}

/* the hint about an item of a menu or a dialog */
void far setHint(char far *hint)
{
	if (statusText != hintStatus || ITEM(hintStatus)[2].text != hint) {
		ITEM(hintStatus)[2].text = hint;
		statusText = hintStatus;
		drawnLine = 0;
	}
}

/* the line for a time when no window has one of its own */
statusItem far *far statusForState(void)
{
	if (DEBUG_PROGRAM_STATE) return debugStatus;
	if (countedLines) return nextMessageStatus;
	return usualStatus;
}

/* shows statusText if it is not there yet. MEANING is that of the key that was pressed; it does not matter but for REDRAW_STATUS */
void far refreshStatus(int meaning)
{
	if (!!windowsOpen) {
#ifdef TC101
		if (statusText != drawnLine || meaning == REDRAW_STATUS)
			showStatusLine(heldStatus ? heldStatus : (drawnLine = statusText));
#else
		if (statusText != drawnLine && !heldStatus || meaning == REDRAW_STATUS) {
			showStatusLine(drawnLine = statusText);
		}
#endif
	}
}

/* shows ITEMS until the next key */
void far showStatus(statusItem far *items)
{
	if (!heldStatus) {
#ifdef TC101
		showStatusLine(heldStatus = items);
#else
		showStatusLine(items);
		heldStatus = items;
#endif
	}
}

/* gives the last key back to the queue, as KEY */
void far pushKey(REGISTER_20 int key)
{
	if (key) (nextKey = lastKey)->key = key;
}

/* the key that stands for a command, for pushKey() */
int far command(int number)
{
	givenCommand = number;
	return KEY_COMMAND;
}

/* the same for a meaning. It repeats while the button is down */
int far mouseKey(int meaning)
{
	givenMeaning = meaning;
	repeatMoment = 0;
	return KEY_MEANING;
}

/* lets resident programs work */
void far idle(void)
{
	geninterrupt(0x28);
	_DI = _DI;
}

void far dropKey(void)
{
	if (++nextKey == keyQueueEnd) nextKey = keyQueueStart;
}

/* is there a key? It becomes lastKey, but it stays in the queue */
int far keyReady(void)
{
again:
	idle();
	collectKeys();
	if (freeKey != nextKey) {
		if (!nextKey->key) {
			dropKey();
			goto again;
		}
		lastKey = nextKey;
		if (dropMouse) {
			switch (keyOf(lastKey->key)) {
				case MOUSE_MOVED:
				case MOUSE_UP:
				case MOUSE_TWICE:
					dropKey();
					goto again;
			}
			dropMouse = 0;
		}
		return 1;
	}
	return 0;
}

int far nextEvent(void)
{
	while (!keyReady()) ;
	dropKey();
	return lastKey->key;
}

/* KEY, a button of the mouse, went down. On the status line: the item under the mouse is marked until the button is up, and the result is its key */
int far followMouse(register int key)
{
	statusItem far *items;
	statusItem far *chosen = 0;
	unsigned column;
	int page;
	int begun = 0;
	int itemKey = -1;
	int meaning = MOUSE_MOVED;
	register char *to;
	char far *from;
	statusItem far *item;
	char text[SCREEN_COLUMNS];
	register int i;

	if ((unsigned char)(lastKey->at >> 8) == ideScreen.rows) {
		watchMoves(1);
		items = heldStatus ? heldStatus : drawnLine;
		page = usePage(boxes[STATUS_LINE_BOX].page);
		for (;;) {
			if (begun++) {
				if ((meaning = keyOf(nextEvent())) == MOUSE_UP) {
					watchMoves(0);
					pushKey(key = command(itemKey));
					if (chosen) {
						SHOW_ITEM(chosen);
						chosen = 0;
					}
					break;
				}
			}
			if (meaning == MOUSE_MOVED) {
				itemKey = -1;
				if ((unsigned char)(lastKey->at >> 8) == ideScreen.rows) {
					column = (unsigned char)lastKey->at;
					for (i = 0; ; i++) {
						item = ITEM(items) + i;
						if (!ITEM(item)->text) {
							if (chosen) {
								SHOW_ITEM(chosen);
								chosen = 0;
							}
							break;
						}
						item = ITEM(items) + i;
						if (ITEM(item)->left <= column && ITEM(item)->right > column) {
							itemKey = ITEM(item)->key;
							if (item != chosen) {
								if (chosen) {
									SHOW_ITEM(chosen);
								}
								chosen = item = ITEM(items) + i;
								if (ITEM(item)->key != SK_NONE) {
									to = text;
									from = farAddress(ITEM(item)->text);
									while ((*to = *from) != 0)
										if (*from++ == COLOUR_CODE) from++;
										else to++;
									setColour(statusColours[CHOSEN_COLOUR], 0);
									moveCursor(ITEM(item)->left, 0);
									typeText(text);
								}
							}
							break;
						}
					}
				} else if (chosen) {
					SHOW_ITEM(chosen);
					chosen = 0;
				}
			}
		}
		usePage(page);
	}
	return key;
}

/* what waits in the queue, or 0; the mouse's buttons are already a command. It stays there */
int far getEvent(void)
{
	register int key = 0, meaning;
	int clicked;
	static int gettingEvent;	/* above 0 while this works */

	idle();
	collectKeys();
	if (!gettingEvent++) {
		if (givenCommand != -1 && lastKey != nextKey) givenCommand = -1;
		if (keyReady()) {
			key = lastKey->key;
			if ((meaning = keyOf(key)) == MOUSE_DOWN || meaning == MOUSE_TWICE) {
				if ((clicked = keyForClick(meaning)) != 0) key = clicked;
				else key = followMouse(key);
			} else if (givenMeaning != -1) {
				if (meaning == MOUSE_UP) givenMeaning = -1;
				else key = KEY_MEANING;
			}
			lastKey->key = key;
		} else if (givenMeaning != -1 && lastKey != nextKey) {
			if (repeatMoment) {
				if (clockTicks() > repeatMoment) {
					nextKey = lastKey;
					repeatMoment = clockTicks();
				}
			} else repeatMoment = clockTicks() + REPEAT_DELAY;
		}
		gettingEvent = 0;
	}
	return key;
}

/* the key that waits, or 0. givesHelp: F1 shows help and is no key for the caller. The question about Num Lock and the others is there twice */
int far peekAnyKey(int givesHelp)
{
	register int key, meaning;

	refreshStatus(ANY_KEY);
	lastDirectoryDrive = 0;
	for (;;) {
		if ((key = getEvent()) == 0) break;
		meaning = keyOf(key);
		if (meaning == NUM_LOCK || meaning == SCROLL_LOCK || meaning == CAPS_LOCK) {
			dropKey();
			continue;
		}
		if (meaning == NUM_LOCK || meaning == SCROLL_LOCK || meaning == CAPS_LOCK) {
			dropKey();
			continue;
		}
		if (meaning == ALT_KEY || meaning == CTRL_KEY || meaning == SHIFT_KEY) {
			refreshStatus(meaning);
			if (!dialogActive || meaning == SHIFT_KEY) {
				dropKey();
				continue;
			}
		}
		if (!noHelp && givesHelp && (key == KEY_F1 || key == KEY_COMMAND && givenCommand == SK_HELP)) {
			nextEvent();
			showHelp();
			key = 0;
		}
		break;
	}
	return key;
}

int far PEEK_KEY(void)
{
	return peekAnyKey(0);
}

int far peekInput(void)
{
	return peekAnyKey(1);
}

/* waits for a key and takes it */
int far readAnyKey(int givesHelp)
{
	while (!peekAnyKey(givesHelp)) ;
	heldStatus = 0;
	return nextEvent();
}

int far READ_KEY(void)
{
	return readAnyKey(0);
}

int far nextInput(void)
{
	return readAnyKey(1);
}
