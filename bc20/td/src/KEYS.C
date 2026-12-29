/* target: seg015 */
/* opts: -mm -O -d -Y -Z */
/* also at: 0821 */
/* KEYS.C: reads the keyboard, does the commands of the keys that work everywhere, and records and plays macros */
#include "B2.H"
#include "B4.H"
#include "C5.H"

extern char startingUp;			/* 1FA6h: the screen has not been drawn yet */
extern char errorBoxRuns, outOfMemoryShows;
extern char ctrlBreakHit, breakWanted;
extern char recordsKeys, playsKeys;	/* the keys of the program are recorded or played */
extern char statusToShow;		/* why the program stopped is still to be shown */
extern char option2D25;			/* saved, set and restored here, and used nowhere else */

int far biosKey(int function);
#define GET_KEY		0
#define KEY_WAITS	1
#define GET_SHIFTS	2
void far nextTask(void);
void far leave(void);
int far mayLeaveWindows(void);
void far showMouseAgain(void);
void far showState(void);
void far cursorOff(void);
int far showStatus(void);		/* RUN.C */

#define HELP_INDEX	1		/* number of a help text: the index (inferred) */

#define SPACE_FOR_MACROS 21		/* messages */
#define PRESS_KEY_TO_SET 22
#define ALREADY_RECORDS	23
#define OVERWRITE_MACRO	24
#define PRESS_KEY_TO_DELETE 25

char altLetters[K_ALT_M - K_ALT_Q + 1] = "QWERTYUIOP\0\0\0\0ASDFGHJKL\0\0\0\0\0ZXCVBNM";
char altDigits[K_ALT_0 - K_ALT_1 + 1] = "1234567890";

#define MACROS		20
#define MACRO_KEYS	256		/* the keys of all macros together, each macro with a 0 behind it */
typedef struct {
	int key;
	unsigned char first;		/* place of its first key in macroKeys */
} macro;
extern macro macros[MACROS + 1];	/* 89AEh. The first with key 0 ends them; it is the place for the next one */
extern int macroKeys[MACRO_KEYS];	/* 3037h */
extern int *playedKey;			/* 89ACh */
extern int recordedMacro;		/* 89EEh: the key of the macro that is recorded */
extern unsigned char keysUsed;		/* 89F4h */
extern char macroCount;			/* 89F5h */

static int near pascal isAltLetter(register int key)
{
	return key >= K_ALT_Q && key <= K_ALT_M;
}

static int near pascal isAltDigit(register int key)
{
	return key >= K_ALT_1 && key <= K_ALT_0;
}

int far pascal altCharacter(register int key)
{
	if (isAltLetter(key))
		return altLetters[key - K_ALT_Q];
	if (isAltDigit(key))
		return altDigits[key - K_ALT_1];
	return 0;
}

void far askLeave(void)
{
	if (mayLeaveWindows())
		leave();
}

/* the keys that work everywhere: 0 when KEY was one and is done with, K_MENU when it opens a menu, else KEY */
static int near pascal everywhereKey(register int key)
{
	register int c;
	window *w;

	if (!errorBoxRuns && macroState != MACRO_ASKS && macroState != MACRO_DELETES) {
		if ((key == K_F1 || key == K_ALT_F1 || key == K_SHIFT_F1) && !outOfMemoryShows) {
			takeKey();
			if (key == K_SHIFT_F1)
				helpNumber = HELP_INDEX;
			showHelp(key == K_ALT_F1);
			if (menuIsWanted())
				key = K_MENU;
			else
				key = 0;
		} else if (boxShows != BOX_MESSAGE) {
			if (key == K_ALT_MINUS) {
				takeKey();
				stopRecordingMacro();
				key = 0;
			} else if (key == K_ALT_EQUALS) {
				takeKey();
				createMacro();
				key = 0;
			} else if ((dialogDepth || menusOpen > 1) && !dragging && !outOfMemoryShows && key == K_CTRL_F5) {
				takeKey();
				moveOrResize(1);
				updateHints();
			} else if (!dialogDepth) {
				if (key == K_ALT_X) {
					takeKey();
					askLeave();
					key = 0;
				} else if (boxShows != BOX_MESSAGE && !menuHasNext) {
					if (key == K_ALT_BLANK)
						c = ' ';
					else
						c = altCharacter(key);
					if (c && (c = lookUpMenu(c)) != -1) {
						takeKey();
						openNumbered(c);
						key = K_MENU;
					} else if (key == K_F10) {
						takeKey();
						openMenuBar();
						key = K_MENU;
					} else if ((key == K_ALT_F10 || key == K_CTRL_F10) && (w = currentWindow) != 0 && !(w->flags & WF_ICON)) {
						takeKey();
						openPopup();
						key = K_MENU;
					} else if (takeHotKey(key)) {
						takeKey();
						key = K_MENU;
					}
				}
			}
		}
	}
	return key;
}

int far keyWaits(void)
{
	register int key;

	nextTask();
	breakWanted = 0;
	showMouseAgain();
	if (startingUp) {
		startingUp = 0;
		showAbout();
		showWindow(currentWindow);
		if (boxShows != 0)
			showWindow(dialogWindow);
	}
	if (statusToShow && !boxShows) {
		statusToShow = 0;
		redrawOrShow();
		showStatus();
	}
	updateHints();
	if (menuIsWanted())
		return K_MENU;
	if ((key = peekKey()) != 0)
		return everywhereKey(ownCode(key));
	return 0;
}

int far readKey(void)
{
	register int key = 0;

	while (key == 0 && !menuIsWanted()) {
		while ((key = keyWaits()) == 0)
			;
		if (!menuIsWanted())
			takeKey();
	}
	if (menuIsWanted())
		key = K_MENU;
	return key;
}

int far pascal readMacros(int file, int size)
{
	register macro *m = macros;
	register int ok;

	if ((ok = readRecordFromFile(file, size = smaller(size, sizeof macros), macros)) != 0) {
		ok = size;
		macroCount = 0;
		while (m->key) {
			m++;
			macroCount++;
		}
		m--;
	}
	return ok;
}

int far pascal readMacroKeys(int file, register int size)
{
	int ok;

	ok = readRecordFromFile(file, size = smaller(size, sizeof macroKeys), macroKeys);
	keysUsed = macros[macroCount - 1].first;
	while (macroKeys[keysUsed++])
		;
	return ok ? size : 0;
}

int far pascal writeMacros(register int file)
{
	return writeRecordToFile(file, 8, sizeof macros, macros) ? writeRecordToFile(file, 9, sizeof macroKeys, macroKeys) : 0;
}

/* bug: the length for movmem() is a number of macros, not of their bytes, so that of many macros the last ones are not moved.
   bug: the keys of the later macros stay where they are in macroKeys, although FIRST and keysUsed are lowered: these macros
   play other keys from then on */
static void near pascal removeMacro(register macro *m)
{
	int n;

	if (m[1].key == 0) {
		keysUsed = m->first;
		m->key = 0;
	} else {
		keysUsed -= n = m[1].first - m->first;
		movmem(m + 1, m, MACROS - (m - macros));
		for (; m->key; m++)
			m->first -= n;
	}
	macroCount--;
}

#define FM_PLAY		0		/* findMacro(): begin to play it */
#define FM_CREATE	1		/* remove the old one, if the user agrees */
#define FM_DELETE	2		/* remove it */

/* 0: the key has no macro. 1: it has one, and with FM_PLAY it is being played. 2: it had one, which has been removed */
static int near pascal findMacro(int key, int what)
{
	register macro *m = macros;
	register int n = 0;

	for (; n < MACROS && m->key; n++, m++) {
		if (m->key == key) {
			if (what == FM_PLAY) {
				macroState = MACRO_PLAYS;
				playedKey = &macroKeys[m->first];
				return 1;
			}
			if (what == FM_DELETE || recordsKeys || playsKeys || askQuestion(&messages[OVERWRITE_MACRO]) == 1) {
				removeMacro(m);
				playedKey = &macroKeys[keysUsed];
				return 2;
			}
			return 1;
		}
	}
	return 0;
}

static int near biosGetKey(void)
{
	return biosKey(GET_KEY);
}

static void near pascal endRecording(register int full)
{
	macroState = MACRO_NONE;
	if (full == 1)
		showMessage(&messages[SPACE_FOR_MACROS]);
	macroKeys[keysUsed] = 0;
	keysUsed++;
}

int far fetchKey(void)
{
	register int key;

	if (waitingKey) {
		key = waitingKey;
		waitingKey = 0;
		return key;
	}
	if (macroState == MACRO_PLAYS) {
		while ((key = *playedKey++) != 0) {
			if (ctrlBreakHit) {
				ctrlBreakHit = 0;
				breakWanted = 0;
				redrawOrShow();
				macroState = MACRO_NONE;
				return key;
			}
			return key;
		}
		macroState = MACRO_NONE;
	}
	return biosGetKey();
}

/* add KEY to the macro. The macro's own key ends it, and the answer is 0 then */
static int near pascal recordMacroKey(register int key)
{
	if (key == recordedMacro)
		endRecording(0);
	else if (keysUsed == MACRO_KEYS - 1)
		endRecording(1);
	else
		return macroKeys[keysUsed++] = key;
	return 0;
}

int far takeKey(void)
{
	register int given = waitingKey;
	int key;

	showState();
	key = fetchKey();
	cursorOff();
	if (macroState == MACRO_ASKS) {
		macroState = MACRO_NONE;
		if ((char)key != K_ESC && findMacro(key, FM_CREATE) != 1) {
			macros[macroCount].key = key;
			macros[macroCount].first = keysUsed;
			macroCount++;
			macroState = MACRO_RECORDS;
			return recordedMacro = key;
		}
		return 0;
	}
	if (macroState == MACRO_RECORDS && !given)
		return recordMacroKey(key);
	if (macroState == MACRO_DELETES) {
		macroState = MACRO_NONE;
		findMacro(key, FM_DELETE);
	} else if (findMacro(key, FM_PLAY))
		key = takeKey();
	return key;
}

int far createMacro(void)
{
	char old;
	register int ok = 1;

	if (keysUsed >= MACRO_KEYS - 1 || macroCount == MACROS)
		showMessage(&messages[SPACE_FOR_MACROS]);
	else {
		old = option2D25;
		if (macroState == MACRO_RECORDS) {
			if (askQuestion(&messages[ALREADY_RECORDS]) != 1) {
				keysUsed--;
				return ok;
			}
			findMacro(recordedMacro, FM_DELETE);
		}
		option2D25 = 1;
		macroState = MACRO_ASKS;
		if ((ok = askForKey(&messages[PRESS_KEY_TO_SET])) == 0)
			macroState = MACRO_NONE;
		option2D25 = old;
	}
	return ok;
}

int far stopRecordingMacro(void)
{
	if (macroState == MACRO_RECORDS)
		endRecording(0);
	return 1;
}

int far deleteMacro(void)
{
	char old = option2D25;

	option2D25 = 1;
	macroState = MACRO_DELETES;
	askForKey(&messages[PRESS_KEY_TO_DELETE]);
	option2D25 = old;
	return 0;
}

int far deleteAllMacros(void)
{
	setmem(macros, sizeof macros, 0);
	setmem(macroKeys, sizeof macroKeys, 0);
	macroCount = 0;
	keysUsed = 0;
	return 0;
}

static int near waitingBiosKey(void)
{
	register int key;

	if (waitingKey) {
		key = waitingKey;
		return key;
	}
	if (macroState == MACRO_PLAYS) {
		if ((key = *playedKey) != 0)
			return key;
		macroState = MACRO_NONE;
	}
	key = biosKey(KEY_WAITS);
	if (macroState == MACRO_NONE && findMacro(key, FM_PLAY)) {
		biosGetKey();
		return peekKey();
	}
	if (macroState == MACRO_RECORDS && key == recordedMacro) {
		endRecording(0);
		biosGetKey();
		return 0;
	}
	return key;
}

int far peekKey(void)
{
	register int key;

	if ((key = waitingBiosKey()) != 0)
		cursorOff();
	else {
		if (!boxShows)
			redrawOrShow();
		showState();
	}
	return key;
}

int far shiftKeys(void)
{
	return biosKey(GET_SHIFTS);
}

/* the BIOS's codes */
#define BIOS_EXTENDED	0xE0		/* in the low byte: a key that only the 101-key keyboard has */
#define BIOS_BLANK	0x3920
#define BIOS_UP		0x4800
#define BIOS_LEFT	0x4B00
#define BIOS_RIGHT	0x4D00
#define BIOS_DOWN	0x5000

int far pascal ownCode(int key)
{
	register int c;

	if ((char)key == (char)BIOS_EXTENDED)
		key &= 0xFF00;
	switch (key) {
	case K_TAB:
		return K_TAB;
	case K_BACKSPACE:
		return K_BACKSPACE;
	case K_ENTER:
		return K_ENTER;
	}
	if ((shiftKeys() & SHIFT_ALT) && key == BIOS_BLANK)
		return K_ALT_BLANK;
	if ((shiftKeys() & SHIFT_SHIFT) && macroState != MACRO_PLAYS) {
		switch (key) {
		case BIOS_UP:
			return K_SHIFT_UP;
		case BIOS_DOWN:
			return K_SHIFT_DOWN;
		case BIOS_LEFT:
			return K_SHIFT_LEFT;
		case BIOS_RIGHT:
			return K_SHIFT_RIGHT;
		}
	}
	if ((c = key & 0xFF) == 0)
		return key >> 8 & 0xFF | 0x100;
	if (c < ' ')
		return c;
	return key;
}

int far pascal isDeleteKey(register int key)
{
	return key == K_DEL || key == K_CTRL_Y;
}
