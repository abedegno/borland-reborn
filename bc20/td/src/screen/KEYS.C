/* target: seg015 */
/* tprof: seg029 */
/* tdw: seg023_15D2 */
/* td286: seg084 */
/* td286 bc30: seg088 */
/* opts: -mm -O -d -Y -Z */
/* tprof bc30: seg034 */
/* tdw bc30: seg030_0000 */
/* tprofw bc30: seg026_010C */
/* td bc30: seg015 */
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
#include "ASK.H"
#include "TOOLS.H"
#include "SCREEN.H"
#ifdef BC30
#include "TEXTS.H"
#endif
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
#ifdef BC30
#ifdef PROFILER
#define PICK_MACRO	9		/* in listTitles */
#else
#define PICK_MACRO	11
#endif
#else
#define PRESS_KEY_TO_DELETE 25
#endif

char mouseHidden = 1;
#ifdef TDW
char drawingPointer = 0;
#else
char unusedInKeys = 0;			/* nothing looks at it */
#endif
char startingUp = 1;			/* the screen has not been drawn yet */
#ifdef BC30
int hotKeys[] = {			/* the keys of the commands from HK_HELP on */
#ifdef PROFILER
	0, K_F1, K_ALT_F1, K_SHIFT_F1, K_F2, K_ALT_F2, K_CTRL_F2, K_F3, K_F5, K_F6, K_F9,
	K_ALT_F3, K_ALT_F5, K_ALT_F6, K_CTRL_F5, K_F10, K_ALT_F10, K_SHIFT_F6, K_ALT_X, K_ALT_EQUALS, K_ALT_MINUS, K_ALT_BLANK, 0, 0, 0
#else
	0, K_F1, K_ALT_F1, K_SHIFT_F1, K_F2, K_ALT_F2, K_CTRL_F2, K_F3, K_F4, K_F5, K_F6, K_F7, K_F8, K_F9,
	K_ALT_F3, K_ALT_F4, K_ALT_F5, K_ALT_F6, K_ALT_F7, K_ALT_F8, K_ALT_F9, K_CTRL_F4, K_CTRL_F5, K_CTRL_F7,
	K_F10, K_ALT_F10, K_SHIFT_F6, K_ALT_X, K_ALT_EQUALS, K_ALT_MINUS, K_ALT_BLANK, K_SHIFT_F3, K_SHIFT_F4, 0
#endif
};
#endif
char altLetters[K_ALT_M - K_ALT_Q + 1] = "QWERTYUIOP\0\0\0\0ASDFGHJKL\0\0\0\0\0ZXCVBNM";
char altDigits[K_ALT_0 - K_ALT_1 + 1] = "1234567890";
#ifdef BC30
/* names of the keys without a character; the index is the scan code */
#define FIRST_KEY	0x38
#define FIRST_KEY2	0x70
#define LETTER_OF_CTRL	0x40
static char *keyNames[] = {		/* from FIRST_KEY on */
	0, 0, 0, f1Text, "F2", f3Text, f4Text, f5Text, f6Text, f7Text, f8Text, f9Text, f10Text, 0, 0, "Home",
	"Up", "PgUp", 0, "Left", 0, "Rt", 0, "End", "Down", "PgDn", "Ins", "Del", 0, 0, 0, 0
};
static char *keyNames2[] = {		/* from FIRST_KEY2 on */
	0, 0, 0, "Ctrl-Left", "Ctrl-Rt", "Ctrl-End", "Ctrl-PgDn", "Ctrl-Home",
	"Alt-1", "Alt-2", "Alt-3", "Alt-4", "Alt-5", "Alt-6", "Alt-7", "Alt-8", "Alt-9", "Alt-0", "Alt -", "Alt =",
	"Ctrl-PgUp", 0, 0, 0
};
static char *otherNames[] = {		/* see keyName() */
	"Shft-Up", "Shft-Dn", "Shft-Left", "Shft-Rt", "Shft-Home", "Shft-PgUp", "Shft-End", "Shft-PgDn", "Backspc", "Tab"
};
static char ctrlSigns[4] = { '\\', ']', '^', '_' };	/* Ctrl and one of these: 1Ch to 1Fh */
static int windowKeys[K_ALT_0 - K_ALT_1 + 1] = {	/* the commands of Alt-1 to Alt-9 and Alt-0 */
	HK_WINDOW0 + 1, HK_WINDOW0 + 2, HK_WINDOW0 + 3, HK_WINDOW0 + 4, HK_WINDOW0 + 5, HK_WINDOW0 + 6, HK_WINDOW0 + 7,
	HK_WINDOW0 + 8, HK_WINDOW0 + 9, HK_WINDOW0
};
int hotKey;				/* the command of the key that was pressed last, HK_, or 0 */
#endif

#define MACROS		20
#define MACRO_KEYS	256		/* the keys of all macros together, each macro with a 0 behind it */
typedef struct {
	int key;
	unsigned char first;		/* place of its first key in macroKeys */
} macro;
static char macrosInSet;			/* how many macros there are */
#ifndef INSTALLER
static int *replayPosition;			/* the next one of the macro that is played */
static int macroKey;			/* the key of the macro that is recorded */
#endif
static unsigned char nextMacro;		/* the place in macroKeys for the next key of a new macro: so many are in use */
macro macros[MACROS + 1];	/* the first with key 0 ends them; it is the place for the next one */
#ifdef BC30
static char theName[10];		/* the result of keyName() */
#endif
extern int macroKeys[MACRO_KEYS];	/* TOOLS.C, among the settings */

static int near pascal isAltLetter(int key)
{
	return key >= K_ALT_Q && key <= K_ALT_M;
}

static int near pascal isAltDigit(int key)
{
	return key >= K_ALT_1 && key <= K_ALT_0;
}

#ifdef BC30
int far sizeOfHotKeys(void)
{
	return sizeof hotKeys;
}

int far hotKeyOf(int number)
{
	if (number < HK_WINDOW0)
		return hotKeys[number];
	return 0;
}

char * far keyName(unsigned key)
{
	theName[0] = 0;
	if (key != 0) {
		if (!HAS_CHARACTER(key)) {
			if (isAltLetter(key)) {
				strcpy(theName, "Alt-");
				theName[4] = altLetters[key - K_ALT_Q];
				theName[5] = 0;
			} else if (key == K_SHIFT_TAB)
				strcpy(theName, "BackTab");
			else {
#ifndef TD286					/* match: the two compilers give out their registers in another order */
				char *name;
				unsigned code;
#else
				unsigned code;
				char *name;
#endif

				if (key >= K_SHIFT_F1 && key <= K_ALT_F10) {
					if (key >= K_ALT_F1) {
						strcpy(theName, "Alt-");
						key = key + K_F1 - K_ALT_F1;
					} else if (key >= K_CTRL_F1) {
						strcpy(theName, "Ctrl-");
						key = key + K_F1 - K_CTRL_F1;
					} else {
						strcpy(theName, "Shft-");
						key = key + K_F1 - K_SHIFT_F1;
					}
				}
				code = key & 0xFF;
				if (code < FIRST_KEY + sizeof keyNames / sizeof keyNames[0])
					name = keyNames[code - FIRST_KEY];
				else
					name = keyNames2[code - FIRST_KEY2];
				if (name)
					strcat(theName, name);
			}
		} else if (key < ' ') {
			if (key <= 'Z' - LETTER_OF_CTRL) {
				strcpy(theName, "Ctrl-");
				theName[5] = key + LETTER_OF_CTRL;
				theName[6] = 0;
			} else if (key == K_ESC)
				strcpy(theName, "Esc");
			else {
				strcpy(theName, "Ctrl-");
				theName[5] = ctrlSigns[key - (K_ESC + 1)];
				theName[6] = 0;
			}
		} else {
			int other = 0;

			switch (key) {
			case K_SHIFT_UP:
				other = 1;
				break;
			case K_SHIFT_DOWN:
				other = 2;
				break;
			case K_SHIFT_LEFT:
				other = 3;
				break;
			case K_SHIFT_RIGHT:
				other = 4;
				break;
			case K_SHIFT_HOME:
				other = 5;
				break;
			case K_SHIFT_PGUP:
				other = 6;
				break;
			case K_SHIFT_END:
				other = 7;
				break;
			case K_SHIFT_PGDN:
				other = 8;
				break;
			case K_BACKSPACE:
				other = 9;
				break;
			case K_TAB:
				other = 10;
				break;
			case K_ENTER:
				strcpy(theName, "Enter");
				break;
			case K_SPACE:
				strcpy(theName, "Space");
				break;
			default:
				theName[0] = key;
				theName[1] = 0;
				break;
			}
			if (other)
				strcpy(theName, otherNames[other - 1]);
		}
	}
	return theName;
}

char * far hotKeyName(int number)
{
	return keyName(hotKeyOf(number));
}

/* is hotKey one of the three for help? */
static int near isHelpKey(void)
{
	return hotKey == HK_HELP || hotKey == HK_LAST_HELP || hotKey == HK_HELP_INDEX;
}

static int near isMacroCommand(void)
{
	return hotKey == HK_CREATE_MACRO || hotKey == HK_STOP_RECORDING;
}

/* While a dialog is open only a few commands are left */
void far findHotKey(int key)
{
	int *p = hotKeys + 1;

	hotKey = 0;
	for (; *p; p++)
		if (*p == key) {
			hotKey = p - hotKeys;
			break;
		}
	if (isAltDigit(key))
		hotKey = windowKeys[key - K_ALT_1];
	if (hotKey && dialogState && !isHelpKey() && !isMacroCommand() && hotKey != HK_MOVE_RESIZE && hotKey != HK_PASTE)
		hotKey = 0;
}
#endif

int far pascal altCharacter(int key)
{
	if (isAltLetter(key))
		return altLetters[key - K_ALT_Q];
	if (isAltDigit(key))
		return altDigits[key - K_ALT_1];
	return 0;
}

/* there may be a program of Windows; in Turbo Profiler from 3.0 on */
#if !defined(INSTALLER) && !defined(TD286)
#if !defined(PROFILER) || defined(BC30)
#define FOR_WINDOWS
#endif
#endif

/* Alt-X. The user is asked first when the program was stopped somewhere within Windows */
void far askLeave(void)
{
#ifndef FOR_WINDOWS
	leave();
#else
	if (mayLeaveWindows())
		leave();
#endif
}

/* the keys that work everywhere: 0 when KEY was one and is done with, K_MENU when it opens a menu, else KEY */
#ifdef BC30
static int near pascal everywhereKey(int key)
{
	int c;

	if (!errorBoxRuns && macroState != MACRO_ASKS) {
		findHotKey(key);
		if (hotKey && hotKey != HK_ALT_BLANK) {
			if (isHelpKey() && !memoryMessageShows) {
				c = hotKey;
				hotKey = 0;
				takeKey();
				if (c == HK_HELP_INDEX)
					helpId = HELP_INDEX;
				showHelp(c == HK_LAST_HELP);
				if (menuIsWanted())
					key = K_MENU;
				else
					key = 0;
			} else if (boxShows != BOX_MESSAGE) {
#ifndef INSTALLER
				if (hotKey == HK_STOP_RECORDING) {
					hotKey = 0;
					takeKey();
					stopRecordingMacro();
					key = 0;
				} else if (hotKey == HK_CREATE_MACRO) {
					hotKey = 0;
					takeKey();
					createMacro();
					key = 0;
				} else
#endif
				if ((dialogState || menusOpen > 1) && !dragging && !memoryMessageShows && hotKey == HK_MOVE_RESIZE) {
					takeKey();
					moveOrResize(1);
					updateHints();
				} else if (!dialogState) {
					if (hotKey == HK_LEAVE) {
						takeKey();
						hotKey = 0;
#if defined(PROFILER) || defined(INSTALLER)
						leave();
#else
						askLeave();
#endif
						key = 0;
					} else if (boxShows != BOX_MESSAGE && !menuHasNext) {
#ifndef INSTALLER
						if (hotKey == HK_MENU_LINE) {
							hotKey = 0;
							takeKey();
							openMenuBar();
							key = K_MENU;
						} else if (hotKey == HK_LOCAL_MENU && frontWindow) {
							hotKey = 0;
							takeKey();
							openPopup();
							key = K_MENU;
						} else
#endif
						{
							takeKey();
							key = K_MENU;
						}
					} else
						hotKey = 0;
				} else {
					takeKey();
					if (hotKey == HK_PASTE)
						waitingKey = key = K_PASTE;
					else
						key = 0;
					hotKey = 0;
				}
			}
		} else if (!dialogState) {
			if (hotKey == HK_ALT_BLANK) {
				c = ' ';
				hotKey = 0;
			} else
				c = altCharacter(key);
			if (c && (c = lookUpMenu(c)) != -1) {
				takeKey();
				openNumbered(c);
				key = K_MENU;
			}
		} else
			hotKey = 0;
	}
	return key;
}
#else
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
#endif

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
	int n;

#ifdef BC30
#ifdef TD286
	if (key == K_SPACE && shiftKeys() & SHIFT_ALT)
		return 0;
#else
	if (key != K_SPACE || !(shiftKeys() & SHIFT_ALT))
#endif
#endif
	for (n = 0; n < MACROS && m->key; n++, m++) {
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
#ifdef BC30
/* would KEY play the macro that is being recorded, through the macros of its own keys? The new macro would never end then */
static int near playsNewMacro(int key)
{
	macro *m = macros;
	int found = 0;
#ifndef TD286
	int n;
#endif
	int *p;
	int k;
#ifdef TD286
	int n;
#endif

	for (n = 0; n < MACROS && m->key && !found; n++, m++)
		if (m->key == key) {
			p = &macroKeys[m->first];
			while ((k = *p++) != 0 && !found)
				if (k == macroKey)
					found = 1;
				else
					found = playsNewMacro(k);
		}
	return found;
}

#endif
/* adds KEY to the macro. The macro's own key ends it, and the answer is 0 then */
static int near pascal recordMacroKey(int key)
{
#ifdef BC30
#ifdef TD286
	if (key != macroKey) {
		if (nextMacro == MACRO_KEYS - 1) {
			endRecording(1);
			return 0;
		}
		if (!playsNewMacro(key))
			return macroKeys[nextMacro++] = key;
	}
	endRecording(0);
#else
	if (key == macroKey)
		endRecording(0);
	else if (nextMacro == MACRO_KEYS - 1)
		endRecording(1);
	else if (!playsNewMacro(key))
		return macroKeys[nextMacro++] = key;
	else
		endRecording(0);
#endif
#else
	if (key == macroKey)
		endRecording(0);
	else if (nextMacro == MACRO_KEYS - 1)
		endRecording(1);
	else
		return macroKeys[nextMacro++] = key;
#endif
	return 0;
}

#endif
#ifdef BC30
/* may KEY have a macro? Not Esc, Enter and Alt with the space bar. The installers have the function too, but do not call it */
static int near mayHaveMacro(int key)
{
	return (char)key != K_ESC && key != K_ENTER && !(key == K_SPACE && shiftKeys() & SHIFT_ALT);
}

#endif
int far takeKey(void)
{
#ifdef BC30
	int key;
	int given = waitingKey;
#else
	int given = waitingKey;
	int key;
#endif

	showState();
	key = fetchKey();
	cursorOff();
#ifndef INSTALLER
	if (macroState == MACRO_ASKS) {
		macroState = MACRO_NONE;
#ifdef BC30
		if (mayHaveMacro(key) && findMacro(key, FM_CREATE) != 1) {
#else
		if ((char)key != K_ESC && findMacro(key, FM_CREATE) != 1) {
#endif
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
#ifndef BC30
	if (macroState == MACRO_DELETES) {
		macroState = MACRO_NONE;
		findMacro(key, FM_DELETE);
	} else
#endif
	if (findMacro(key, FM_PLAY))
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

#ifdef BC30
/* the list of the keys that have macros, for "Remove" */
static char * far macroKeyName(int n, void far *context)
{
	return keyName(ownCode(macros[(unsigned)n - 1].key));
}

static int far countMacros(void)
{
	return macrosInSet;
}

int far deleteMacro(void)
{
	unsigned n;

	if (macrosInSet) {
		n = pickFromList(&listTitles[PICK_MACRO], macroKeyName, (lineCounter)countMacros, 0, 0, 0);
		if (n)
			findMacro(macros[n - 1].key, FM_DELETE);
	}
	return 0;
}
#else
int far deleteMacro(void)
{
	char waits = waitAfterMessage;

	waitAfterMessage = 1;
	macroState = MACRO_DELETES;
	askForKey(&messages[PRESS_KEY_TO_DELETE]);
	waitAfterMessage = waits;
	return 0;
}
#endif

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
#ifdef BC30
	case K_TAB:
	case K_BACKSPACE:
	case K_ENTER:
	case K_PASTE:
		return key;
#else
	case K_TAB:
		return K_TAB;
	case K_BACKSPACE:
		return K_BACKSPACE;
	case K_ENTER:
		return K_ENTER;
#endif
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
