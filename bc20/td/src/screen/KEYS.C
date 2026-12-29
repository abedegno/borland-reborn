/* target: seg015 */
/* tprof: seg029 */
/* tdw: seg023_15D2 */
/* td286: seg084 */
/* opts: -mm -O -d -Y -Z */
/* also at: 0821 */
/* KEYS.C: reads the keyboard, does the commands of the keys that work everywhere, and records and plays macros */
#include "MESSAGES.H"
#include "COMMANDS.H"
#include "HELP.H"
#include "TASKS.H"
#include "KEYLOG.H"
#include "RUN.H"
#include "LOADPROG.H"
#include "GETINFO.H"
#include "CONFIG.H"
#include "TOOLS.H"
#include "SCREEN.H"
#ifdef TDW
#include "WINSELF.H"
#endif

/* variables that the headers declare */
char statusToShow;
int waitingKey;
char macroState;

#define HELP_INDEX	1		/* number of a help text: the index (inferred) */

/* messages */
#define SPACE_FOR_MACROS 21
#define PRESS_KEY_TO_SET 22
#define ALREADY_RECORDS	23
#define OVERWRITE_MACRO	24
#define PRESS_KEY_TO_DELETE 25

char mouseHidden = 1;
#ifdef TDW
char drawingPointer = 0;
#else
char unusedInKeys = 0;			/* nothing looks at it */
#endif
char startingUp = 1;			/* the screen has not been drawn yet */
char altLetters[K_ALT_M - K_ALT_Q + 1] = "QWERTYUIOP\0\0\0\0ASDFGHJKL\0\0\0\0\0ZXCVBNM";
char altDigits[K_ALT_0 - K_ALT_1 + 1] = "1234567890";

#define MACROS		20
#define MACRO_KEYS	256		/* the keys of all macros together, each macro with a 0 behind it */
typedef struct {
	int key;
	unsigned char first;		/* place of its first key in macroKeys */
} macro;
macro macros[MACROS + 1];	/* the first with key 0 ends them; it is the place for the next one */
extern int macroKeys[MACRO_KEYS];	/* TOOLS.C, among the settings */
#ifndef INSTALLER
static int *replayPosition;			/* the next one of the macro that is played */
static int macroKey;			/* the key of the macro that is recorded */
#endif
static unsigned char nextMacro;		/* the place in macroKeys for the next key of a new macro: so many are in use */
static char macrosInSet;			/* how many macros there are */

static int near pascal isAltLetter(int key)
{
	return key >= K_ALT_Q && key <= K_ALT_M;
}

static int near pascal isAltDigit(int key)
{
	return key >= K_ALT_1 && key <= K_ALT_0;
}

int far pascal altCharacter(int key)
{
	if (isAltLetter(key))
		return altLetters[key - K_ALT_Q];
	if (isAltDigit(key))
		return altDigits[key - K_ALT_1];
	return 0;
}

/* Alt-X. The user is asked first when the program was stopped somewhere within Windows */
void far askLeave(void)
{
#if defined(PROFILER) || defined(INSTALLER) || defined(TD286)
	leave();
#else
	if (mayLeaveWindows())
		leave();
#endif
}

/* the keys that work everywhere: 0 when KEY was one and is done with, K_MENU when it opens a menu, else KEY */
static int near pascal everywhereKey(int key)
{
	int c;
	window *w;

	if (!errorBoxRuns && macroState != MACRO_ASKS && macroState != MACRO_DELETES) {
		if ((key == K_F1 || key == K_ALT_F1 || key == K_SHIFT_F1) && !memoryMessageShows) {
			takeKey();
			if (key == K_SHIFT_F1)
				helpId = HELP_INDEX;
			showHelp(key == K_ALT_F1);
			if (menuIsWanted())
				key = K_MENU;
			else
				key = 0;
		} else if (boxShows != BOX_MESSAGE) {
#ifndef INSTALLER
			if (key == K_ALT_MINUS) {
				takeKey();
				stopRecordingMacro();
				key = 0;
			} else if (key == K_ALT_EQUALS) {
				takeKey();
				createMacro();
				key = 0;
			} else
#endif
			if ((dialogState || menusOpen > 1) && !dragging && !memoryMessageShows && key == K_CTRL_F5) {
				takeKey();
				moveOrResize(1);
				updateHints();
			} else if (!dialogState) {
				if (key == K_ALT_X) {
					takeKey();
#if defined(PROFILER) || defined(INSTALLER)
					leave();
#else
					askLeave();
#endif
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
#ifndef INSTALLER
					} else if (key == K_F10) {
						takeKey();
						openMenuBar();
						key = K_MENU;
					} else if ((key == K_ALT_F10 || key == K_CTRL_F10) && (w = frontWindow) != 0 && !(w->flags & WF_ICON)) {
						takeKey();
						openPopup();
						key = K_MENU;
#endif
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

/* Also what goes on while the debugger waits: tasks, hints, the first drawing of the screen, a status that was put off */
int far keyWaits(void)
{
	int key;

#ifdef TDW
	if (programShown) {
		takeScreenBack();
		drawState();
	}
	setLockKeys();
	obeyTurboPascal();
#endif
#ifndef INSTALLER
	nextTask();
	breakWanted = 0;
#if defined(TDW) || defined(TD286)
	ctrlBreakHit = 0;
#endif
#endif
	showMouseAgain();
	if (startingUp) {
		startingUp = 0;
		showAbout();
		showWindow(frontWindow);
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
	int key = 0;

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

/* readMacros() and readMacroKeys() have to come in this order, as in the file: the end of the keys is found from the last macro */
int far pascal readMacros(int file, int size)
{
	macro *m = macros;
	int ok;

	ok = readRecordFromFile(file, size = smaller(size, sizeof macros), macros);
	if (ok) {
		ok = size;
		macrosInSet = 0;
		while (m->key) {
			m++;
			macrosInSet++;
		}
		m--;
	}
	return ok;
}

int far pascal readMacroKeys(int file, int size)
{
	int ok;

	ok = readRecordFromFile(file, size = smaller(size, sizeof macroKeys), macroKeys);
	nextMacro = macros[macrosInSet - 1].first;
	while (macroKeys[nextMacro++])
		;
	return ok ? size : 0;
}

int far pascal writeMacros(int file)
{
	return writeRecordToFile(file, CR_MACROS, sizeof macros, macros)
		? writeRecordToFile(file, CR_MACRO_KEYS, sizeof macroKeys, macroKeys) : 0;
}

#ifndef INSTALLER
/* bug (read, not run): the length for movmem() is a number of macros, not of their bytes, so that of many macros the last ones are not moved.
   bug (read, not run): the keys of the later macros stay where they are in macroKeys, although FIRST and nextMacro are lowered: these macros
   play other keys from then on */
static void near pascal removeMacro(macro *m)
{
	int n;

	if (m[1].key == 0) {
		nextMacro = m->first;
		m->key = 0;
	} else {
		nextMacro -= n = m[1].first - m->first;
		movmem(m + 1, m, MACROS - (m - macros));
		for (; m->key; m++)
			m->first -= n;
	}
	macrosInSet--;
}

#define FM_PLAY		0		/* findMacro(): begin to play it */
#define FM_CREATE	1		/* remove the old one, if the user agrees */
#define FM_DELETE	2		/* remove it */

/* 0: the key has no macro. 1: it has one, and with FM_PLAY it is being played. 2: it had one, which has been removed */
static int near pascal findMacro(int key, int what)
{
	macro *m = macros;
	int n = 0;

	for (; n < MACROS && m->key; n++, m++) {
		if (m->key == key) {
			if (what == FM_PLAY) {
				macroState = MACRO_PLAYS;
				replayPosition = &macroKeys[m->first];
				return 1;
			}
#ifdef PROFILER
			if (what == FM_DELETE || askQuestion(&messages[OVERWRITE_MACRO]) == 1) {
#else
			if (what == FM_DELETE || recordsKeys || playsKeys || askQuestion(&messages[OVERWRITE_MACRO]) == 1) {
#endif
				removeMacro(m);
				replayPosition = &macroKeys[nextMacro];
				return 2;
			}
			return 1;
		}
	}
	return 0;
}

#endif
static int near biosGetKey(void)
{
	return biosKey(GET_KEY);
}

#ifndef INSTALLER
/* FULL: because there is no room for more keys */
static void near pascal endRecording(int full)
{
	macroState = MACRO_NONE;
	if (full == 1)
		showMessage(&messages[SPACE_FOR_MACROS]);
	macroKeys[nextMacro] = 0;
	nextMacro++;
}

#endif
int far fetchKey(void)
{
	int key;

	if (waitingKey) {
		key = waitingKey;
		waitingKey = 0;
		return key;
	}
#ifndef INSTALLER
	if (macroState == MACRO_PLAYS) {
		while ((key = *replayPosition++) != 0) {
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
#endif
	return biosGetKey();
}

#ifndef INSTALLER
/* adds KEY to the macro. The macro's own key ends it, and the answer is 0 then */
static int near pascal recordMacroKey(int key)
{
	if (key == macroKey)
		endRecording(0);
	else if (nextMacro == MACRO_KEYS - 1)
		endRecording(1);
	else
		return macroKeys[nextMacro++] = key;
	return 0;
}

#endif
int far takeKey(void)
{
	int given = waitingKey;
	int key;

	showState();
	key = fetchKey();
	cursorOff();
#ifndef INSTALLER
	if (macroState == MACRO_ASKS) {
		macroState = MACRO_NONE;
		if ((char)key != K_ESC && findMacro(key, FM_CREATE) != 1) {
			macros[macrosInSet].key = key;
			macros[macrosInSet].first = nextMacro;
			macrosInSet++;
			macroState = MACRO_RECORDS;
			return macroKey = key;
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
#endif
	return key;
}

#ifndef INSTALLER
/* "Create": the next key gets a macro, and the keys behind it are recorded. While one is being recorded already it can be given up for
   the new one */
int far createMacro(void)
{
	char waits;
	int ok = 1;

	if (nextMacro >= MACRO_KEYS - 1 || macrosInSet == MACROS)
		showMessage(&messages[SPACE_FOR_MACROS]);
	else {
		waits = waitAfterMessage;
		if (macroState == MACRO_RECORDS) {
			if (askQuestion(&messages[ALREADY_RECORDS]) != 1) {
				nextMacro--;
				return ok;
			}
			findMacro(macroKey, FM_DELETE);
		}
		waitAfterMessage = 1;
		macroState = MACRO_ASKS;
		if ((ok = askForKey(&messages[PRESS_KEY_TO_SET])) == 0)
			macroState = MACRO_NONE;
		waitAfterMessage = waits;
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
	char waits = waitAfterMessage;

	waitAfterMessage = 1;
	macroState = MACRO_DELETES;
	askForKey(&messages[PRESS_KEY_TO_DELETE]);
	waitAfterMessage = waits;
	return 0;
}

int far deleteAllMacros(void)
{
	setmem(macros, sizeof macros, 0);
	setmem(macroKeys, sizeof macroKeys, 0);
	macrosInSet = 0;
	nextMacro = 0;
	return 0;
}

#endif
/* the next key, or 0. It stays where it is, but a key that has a macro is taken, and the first key of the macro comes in its place */
static int near waitingBiosKey(void)
{
	int key;

	if (waitingKey) {
		key = waitingKey;
		return key;
	}
#ifdef INSTALLER
	if (ctrlBreakHit == 1) {			/* the interrupt key left a key that nobody wants */
		biosKey(GET_KEY);
		ctrlBreakHit++;
	}
#else
	if (macroState == MACRO_PLAYS) {
		if ((key = *replayPosition) != 0)
			return key;
		macroState = MACRO_NONE;
	}
#endif
	key = biosKey(KEY_WAITS);
#ifndef INSTALLER
	if (macroState == MACRO_NONE && findMacro(key, FM_PLAY)) {
		biosGetKey();
		return peekKey();
	}
	if (macroState == MACRO_RECORDS && key == macroKey) {
		endRecording(0);
		biosGetKey();
		return 0;
	}
#endif
	return key;
}

int far peekKey(void)
{
	int key;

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
#ifdef TDW
	return key;			/* biosKey() gives such numbers itself */
#else
	int c;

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
	c = key & 0xFF;
	if (c == 0)
		return key >> 8 & 0xFF | 0x100;
	if (c < ' ')
		return c;
	return key;
#endif
}

int far pascal isDeleteKey(int key)
{
	return key == K_DEL || key == K_CTRL_Y;
}
