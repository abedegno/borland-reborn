/* target: ovr136 */
/* opts: -mm -p -Y -O -Z -d -y */
/* in 3.0: 15 at 0000 */
/* BREAKTAB.C: the breakpoints: their table, the check before a run and at a stop, their colour in the editor's text, and what the
   dialogs of Debug|Breakpoints (BREAKDLG.C) do.

   The editor keeps for a text a list of coloured runs and moves their places when the text changes. Before that the lines of the
   breakpoints go into the list, and afterwards they are read from there */
#include <dos.h>
#include "RTL.H"
#include "HANDLES.H"
#include "HEAPPOOL.H"
#include "FILES.H"
#include "FILENAME.H"
#include "TEXTS.H"
#include "NOTICE.H"
#include "KEYS.H"
#include "ENABLE.H"
#include "MENUS.H"
#include "IDEWIN.H"
#include "IDEMAIN.H"
#include "IDEMEM.H"
#include "EDITOR.H"
#include "LOADPROG.H"
#include "DIALOGS.H"
#include "DLGFUNCS.H"
#include "DIALOG.H"
#include "INPUTLIN.H"
#include "MENUCMDS.H"
#include "BREAKS.H"
#include "DEBUGGER.H"
#include "INSPITEM.H"
#include "SCRCOLRS.H"
#include "EDBUFFER.H"
#include "VERSION.H"

#ifdef BC30
#define NEAR_30		near			/* not in 2.0 */
#else
#define NEAR_30
#endif
#define RECORD_SIZE	sizeof(struct breakpoint)
#define TABLE_END	(-1)
#define IS_BREAKPOINT(b)	(*(int far *)farAddress(b) != TABLE_END)
#define NUMBERED(number)	(LOCKED(breakArray) + (number))

#ifdef BC30
#define FORGET_ADDRESS(b)	(LOCKED(b)->addressCount = 0)
#else
#define FORGET_ADDRESS(b)	(LOCKED(b)->address = 0)
#endif

#define BREAK_COLOUR	13			/* in it */
extern void enableControl(void far *control, int on);	/* OPTFUNCS.C */

/* the list of coloured runs of an editor's text; its handle is for the word in the text's record */
#define DELETED	(-2)				/* as a column */
struct run { struct textPlace place; int colour; };
struct runs { int count; struct run run[1]; };
#define RUNS(r)	((struct runs far *)farAddress(r))

#define VIEWED		0x1002			/* the answer of the button View: closes the dialog */
#define NEW_ONE		0x1001			/* that of the button New */
#define ITEM_CHOSEN	4			/* event of a list */

#ifdef BC30
struct breakpoint far *breakWithAddresses;	/* for addAddress() */
#endif
struct breakpoint far *breakArray;
struct breakpoint far *earlierBreaks;	/* the table before the dialog, for Cancel */
int breakpointCount;
int savedBreakpointCount;
int breaksHaveAddresses;
int currentBreak;			/* the bar in the list */

/* ---- the table */
void makeBreakpoints(void)
{
	if (!breakArray) {
		breakArray = MK_FP(allocOwnMemory(RECORD_SIZE + 2), 0);
		RTL_MEMSET(farAddress(breakArray), 0, RECORD_SIZE);
		*(int far *)farAddress((char far *)breakArray + RECORD_SIZE) = TABLE_END;
	}
}

/* 0: no memory */
static struct breakpoint far * near addBreakpoint(void)
{
	if (resizeHandle(FP_SEG(breakArray), (breakpointCount + 1) * RECORD_SIZE + RECORD_SIZE + 2))
		return 0;
	breakpointCount++;
	*(int far *)NUMBERED(breakpointCount + 1) = TABLE_END;
	RTL_MEMSET(NUMBERED(breakpointCount), 0, RECORD_SIZE);
	return breakArray + breakpointCount;
}

static void near removeRecord(struct breakpoint far *b)
{
	RTL_MEMMOVE(farAddress(b), LOCKED(b) + 1, (breakpointCount + 1) * RECORD_SIZE + 2 - (FP_OFF(b) + RECORD_SIZE));
	resizeHandle(FP_SEG(breakArray), (breakpointCount + 1) * RECORD_SIZE + 2 - RECORD_SIZE);
	breakpointCount--;
}

#ifndef TC101
static void near dropTable(void)
{
	if (breakArray) {
		freeHandle(FP_SEG(breakArray));
		breakArray = 0;
		breakpointCount = breaksHaveAddresses = 0;
	}
}

void deleteAllBreaks(void)
{
	dropTable();
	makeBreakpoints();
}
#endif

static void near removeNumbered(int number)
{
	removeRecord(breakArray + number);
}

static void near insertNumbered(register int number)
{
	resizeHandle(FP_SEG(breakArray), (breakpointCount + 1) * RECORD_SIZE + RECORD_SIZE + 2);
	RTL_MEMMOVE(NUMBERED(number + 1), NUMBERED(number),
		(breakpointCount + 1) * RECORD_SIZE + 2 - (FP_OFF(farAddress(breakArray)) + number * RECORD_SIZE));
	RTL_MEMSET(NUMBERED(number), 0, RECORD_SIZE);
	breakpointCount++;
}

/* ---- addresses in the program */
#ifdef BC30
/* addressesOfLine() calls this for each address. 1: no room for it */
int addAddress(void far *address)
{
	breakWithAddresses = farAddress(breakWithAddresses);
	if (breakWithAddresses->addressCount < ADDRESSES) {
		breakWithAddresses->addresses[breakWithAddresses->addressCount++] = address;
		return 0;
	}
	return 1;
}
#endif

int setOneBreak(struct breakpoint far *b)
{
#ifdef BC30
	windowHandle window;
	struct breakpoint copy;
	int line;
	int found = 0;

	copy = *LOCKED(b);
	if ((line = copy.at.line) != 0) {
		if ((window = editorOfFile(copy.fileName)) != 0)
			copy.at.line = CallEditor(window, ED_OLD_LINE_NUMBER, line);
		if (!fileExists(copy.fileName) && !window)
			return found;
		copy.at.file = lookUpFile(copy.fileName, copy.at.line);
		if (!copy.at.file)
			return found;
		breakWithAddresses = &copy;
		if (!(found = addressesOfLine(copy.at, addAddress)))
			return found;
	}
	copy.at.line = line;
	*LOCKED(b) = copy;
	return found;
#else
	windowHandle window;
	struct breakpoint copy;
	int line;

	copy = *LOCKED(b);
	if ((line = copy.at.line) != 0) {
		if ((window = editorOfFile(copy.fileName)) != 0)
			copy.at.line = CallEditor(window, ED_OLD_LINE_NUMBER, line);
		if (!fileExists(copy.fileName) && !window)
			return 0;
		copy.at.file = lookUpFile(copy.fileName, copy.at.line);
		if (!copy.at.file)
			return 0;
		if (!addressOfStart(copy.at, &copy.address))
			return 0;
	}
	copy.at.line = line;
	*LOCKED(b) = copy;
	return 1;
#endif
}

void giveFileName(int file, char *name)
{
	struct breakpoint far *b;

	for (b = breakArray + 1; IS_BREAKPOINT(b); b++)
		if (LOCKED(b)->at.file == file) {
			STRING_COPY(LOCKED(b)->fileName, name);
			setOneBreak(b);
		}
}

void loseBreaksWithoutFile(int file)
{
	struct breakpoint far *b;

	for (b = breakArray + 1; IS_BREAKPOINT(b); b++)
		if (LOCKED(b)->at.file == file)
			FORGET_ADDRESS(b);
}

/* The breakpoint in the line of B, or 0. All callers give 0 for NEVER */
static struct breakpoint far * near findSameLine(struct breakpoint far *b, int never)
{
	struct breakpoint far *other;

	for (other = breakArray + 1; IS_BREAKPOINT(other); other++)
		if (LOCKED(b)->at.line == LOCKED(other)->at.line && !never && !STRING_COMPARE(LOCKED(b)->fileName, LOCKED(other)->fileName))
			return other;
	return 0;
}

/* finds the first character of the breakpoint's line that is not a blank: the place of its coloured run */
static void near findPlace(struct breakpoint far *b, windowHandle window)
{
#ifdef TC101			/* 1.01 goes there with the cursor, and back */
	register int c;
	int number;

	if (mayDrop(window)) {
		number = LOCKED(b)->at.line;
		LOCKED(b)->savedLine = number;
	}
	CallEditor(window, ED_SET_PREV_POS);
	number = LOCKED(b)->at.line;
	EDITOR_RECORD(window)->cursor.line = number;
	CallEditor(window, ED_LEFT_OF_LINE);
	CallEditor(window, ED_SET_TEMP_POS);
#else
	register int c, number;
	int line;

	if (mayDrop(window)) {
		line = LOCKED(b)->at.line;
		LOCKED(b)->savedLine = line;
	}
	line = LOCKED(b)->at.line;
	EDITOR_RECORD(window)->temporary.line = line;
	EDITOR_RECORD(window)->temporary.column = 1;
#endif
	for (c = ' '; c && c != '\r' && c <= ' '; )
		c = CallEditor(window, ED_READ_CHAR_AT_TEMP);
	number = EDITOR_RECORD(window)->temporary.line;
	LOCKED(b)->place.line = number;
	number = EDITOR_RECORD(window)->temporary.column;
	LOCKED(b)->place.column = number;
#ifdef TC101
	CallEditor(window, ED_MOVE_TO_PREV_POS);
#endif
}

static void near dropBreakpoint(struct breakpoint far *b)
{
	removeRecord(b);
}

static void NEAR_30 redrawBreakpoints(windowHandle window)
{
	showLinesOfBreaks(window);
	paintBehind(window);
}

/* Finds the addresses of all. When one has none, the user is asked once whether such breakpoints are to go; QUIET: they stay */
int checkBreakpointLines(int quiet)
{
	struct breakpoint far *b;
	char name[PATH_SIZE];
	int answer;

	if (quiet)
		answer = ANSWER_NO;
	for (b = breakArray + 1; IS_BREAKPOINT(b); b++) {
		if (LOCKED(b)->at.line == 0)
			continue;
		if (setOneBreak(b))
			continue;
		if (!quiet) {
			STRING_COPY(name, LOCKED(b)->fileName);
			if (inEditor(name) || fileExists(name)) {
				goToPlace(name, LOCKED(b)->at.line);
				redrawBreakpoints(EDITED_WINDOW);
			}
			answer = showNoticeBox(NK_ERROR | NK_YES_NO, clearBreakpointsAsk, 0L);
			quiet = 1;
		}
		switch (answer) {
		case ANSWER_YES:
			dropBreakpoint(b--);
			redrawBreakpoints(EDITED_WINDOW);
			break;
		case ANSWER_CANCEL:
			return NO_TRAPS;
		}
	}
	return breaksHaveAddresses = 1;
}

void clearAllAddresses(void)
{
	struct breakpoint far *b;

	for (b = breakArray + 1; IS_BREAKPOINT(b); b++)
		FORGET_ADDRESS(b);
	stoppedHere.file = breaksHaveAddresses = 0;
}

#ifdef BC30
/* the breakpoint at this address, or 0 */
static struct breakpoint far * near breakAtAddress(void far *address)
{
	struct breakpoint far *b;
	struct breakpoint far *p;
	unsigned i;

	for (b = breakArray; IS_BREAKPOINT(b); b++) {
		p = farAddress(b);
		for (i = p->addressCount; i; )
			if (p->addresses[--i] == address)
				return b;
	}
	return 0;
}

int standsAtOneBreakpoint(void)
{
	return breakAtAddress(MK_FP(programRegisters->cs, programRegisters->ip)) != 0;
}
#else
int standsAtOneBreakpoint(void)
{
	struct breakpoint far *b;
	void far *here;

	here = FAR_POINTER(programRegisters->cs, programRegisters->ip);
	for (b = breakArray; IS_BREAKPOINT(b); b++)
		if (LOCKED(b)->address == here)
			break;
	return IS_BREAKPOINT(b);
}

/* the breakpoint at this address, or 0 */
static struct breakpoint far * near breakAtAddress(void far *address)
{
	struct breakpoint far *b;

	for (b = breakArray; IS_BREAKPOINT(b); b++)
		if (LOCKED(b)->address == address)
			return b;
	return 0;
}
#endif

void tellConditionalStop(sourceLine at)
{
#ifndef BC30
	void far *address;
#endif
	struct breakpoint far *b;
#ifdef BC30
	struct breakpoint found;
#endif
	char condition[256];
	char text[350];
	char name[PATH_SIZE];

#ifdef BC30
	RTL_MEMSET(&found, 0, RECORD_SIZE);
	breakWithAddresses = &found;
	if (addressesOfLine(at, addAddress)) {
		if ((b = breakAtAddress(found.addresses[0])) != 0
#else
	if (addressOfStart(at, &address)) {
		if ((b = breakAtAddress(address)) != 0
#endif
				&& LOCKED(b)->condition[0]) {
			STRING_COPY(condition, LOCKED(b)->condition);
			formatInto(text, "Conditional Breakpoint hit: %s \n In file: ", (char far *)condition);
			STRING_COPY(name, getFileName(at.file));
			showNoticeBox(NK_INFORMATION | NK_CANCEL, (char far *)text, (char far *)name, 0L);
		}
	}
}

/* An error in the condition should stop the program, too. bug (seen by running): conditionMet() returns how far the text was read, plus 1.
   Only an answer of 2 is taken for an error; with a greater one the breakpoint is passed over, without a message: `q' stops with "Undefined
   symbol", `nosuch > 1' and `i +' never stop */
int mustBreakHere(void far *address)
{
	int answer;
	struct breakpoint far *b;
	int left;
	char condition[256];
	char error[80];
	int stop = 0;

	if ((b = breakAtAddress(address)) == 0)
		return 1;
	if (LOCKED(b)->condition[0] == 0)
		stop = 1;
	else {
		STRING_COPY(condition, LOCKED(b)->condition);
#ifdef BC30
		fetchRegisters();
#endif
		if (!openEvaluator()) {
			answer = conditionMet(condition, error);
			closeEvaluator();
			switch (answer) {
			case 0:
				stop = 0;
				break;
			case 1:
				stop = 1;
				break;
#ifdef BC30
			default:
				leaveProgram();
#else
			case 2:
#endif
				showFatal(error, 0);
				stop = 1;
			}
		} else {
#ifdef BC30
			leaveProgram();
#endif
			showFatal("Out of memory setting breakpoint", 0);
			stop = 0;
		}
	}
	if (stop && LOCKED(b)->passCount) {
		if (LOCKED(b)->passesLeft) {
			LOCKED(b)->passesLeft--;
			stop = 0;
		} else {
			left = LOCKED(b)->passCount - 1;
			LOCKED(b)->passesLeft = left;
		}
	}
	return stop;
}

/* bug (read, not run): without any editor window it goes on with the editor 0. The menu does not offer the command then */
int commandToggleBreakpoint(void)
{
	struct breakpoint far *b;
	windowHandle window;
	struct breakpoint new;
	char number[80];
	int good = 1;

	window = findTopmost();
#ifdef TC101
	if (EDITED_WINDOW != window)
#else
	if (window && EDITED_WINDOW != window)
#endif
		return DONE;
	closeMenus(-1);
	RTL_MEMSET(&new, 0, RECORD_SIZE);
	new.at.line = EDITOR_RECORD(window)->cursor.line;
	copyText(new.fileName, whichFile(window));
	if (DEBUG_PROGRAM_STATE == PROGRAM_LOADED)
		good = setOneBreak(&new);
	if ((b = findSameLine(&new, 0)) != 0) {
		dropBreakpoint(b);
		redrawBreakpoints(window);
	} else {
		if (!good) {
			formatInto(number, " %d ", new.at.line);
			if (showNoticeBox(NK_WARNING | NK_YES_NO, invalidBreakpoint, (char far *)number, inModule, (char far *)new.fileName,
					insertBreakpointAsk, 0L) != ANSWER_YES)
				return DONE;
		}
		if ((b = addBreakpoint()) != 0) {
			RTL_MEMMOVE(farAddress(b), &new, RECORD_SIZE);
			findPlace(b, findTopmost());
			redrawBreakpoints(window);
			(void)0;		/* match: this copy is not joined with the one above */
		} else
			showFatal(tooManyBreakpoints, 0);
	}
	return DONE;
}

/* is there a trap at ADDRESS already? */
static int NEAR_30 findTrap(struct trap *traps, void far *address, int count)
{
	for (; count; count--)
		if ((traps++)->address == address)
			break;
	return count;
}

int collectTraps(struct trap *to)
{
	struct breakpoint far *b = breakArray;
	struct trap *trap = to;
	int count = 0;

	if (LOCKED(b)->at.line) {
		STRING_COPY(LOCKED(b)->fileName, getFileName(LOCKED(b)->at.file));
		setOneBreak(b);
	}
	if (!breaksHaveAddresses && checkBreakpointLines(0) <= 0)
		return NO_TRAPS;
#ifdef BC30
	for (b = breakArray; IS_BREAKPOINT(b); b++) {
		struct breakpoint far *p;

		if ((p = farAddress(b))->at.line) {
			unsigned i;
			void far *address;

			for (i = p->addressCount; i; )
				if (!findTrap(to, address = p->addresses[--i], count)) {
					trap->address = address;
					trap++;
					count++;
				}
		}
	}
#else
	for (b = breakArray; IS_BREAKPOINT(b); b++)
		if (LOCKED(b)->at.line && !findTrap(to, LOCKED(b)->address, count)) {
			trap->address = LOCKED(b)->address;
			trap++;
			count++;
		}
#endif
	return count;
}

/* ---- the editor's text */
void numberLinesOfWindow(windowHandle window)
{
	if (window)
		CallEditor(window, ED_NUMBER_LINES);
}

void numberAllEditors(void)
{
	struct editorWindow far *w;

	for (w = MK_FP(FP_SEG(handleAddress(editRecords)), 0); w->page != 0xFFFF; ) {
		numberLinesOfWindow(w);
		w++;
		w = MK_FP(FP_SEG(handleAddress(editRecords)), FP_OFF(w));
	}
}

void restoreBreakpointLines(windowHandle window)
{
	struct breakpoint far *b;
	int line;
	char name[PATH_SIZE];

	for (b = breakArray + 1; IS_BREAKPOINT(b); b++) {
		copyText(name, whichFile(window));
		if (!STRING_COMPARE(LOCKED(b)->fileName, name)) {
			LOCKED(b)->place.line = 0;
			line = LOCKED(b)->savedLine;
			LOCKED(b)->at.line = line;
		}
	}
}

void showLinesOfBreaks(windowHandle window)
{
	struct breakpoint far *b;
	unsigned far *text;
	struct runs far *runs;
	int count = 0;
	unsigned far *old;
	char name[PATH_SIZE];

#ifdef TC101
	if (findTopmost() != EDITED_WINDOW)
#else
	if (!EDITED_WINDOW || findTopmost() != EDITED_WINDOW)
#endif
		return;
	text = EDITOR_RECORD(window)->text;
	NEED(text);
	old = TEXT(text)->coloured;
	if (breakpointCount) {
		runs = MK_FP(!old ? allocOwnMemory(2) : handleOfWord(old), 0);
		for (b = breakArray + 1; IS_BREAKPOINT(b); b++) {
			copyText(name, whichFile(findTopmost()));
			if (LOCKED(b)->at.line && !STRING_COMPARE(LOCKED(b)->fileName, name)) {
				struct textPlace place;

				count++;
				resizeHandle(FP_SEG(runs), count * sizeof(struct run) + 2);
				if (LOCKED(b)->place.column == -1)
					findPlace(b, window);
				place = LOCKED(b)->place;
				RUNS(runs)->run[count - 1].place = place;
				RUNS(runs)->run[count - 1].colour = editorColours[BREAK_COLOUR];
				LOCKED(b)->run = count;
			} else
				LOCKED(b)->run = 0;
		}
		if (count) {
			unsigned far *new;

			RUNS(runs)->count = count;
			NEED(text);
			new = handleWord(FP_SEG(runs));
			TEXT(text)->coloured = new;
		} else {
			freeHandle(FP_SEG(runs));
			NEED(text);
			TEXT(text)->coloured = 0;
		}
	} else if (old) {
		freeHandle(handleOfWord(old));
		NEED(text);
		TEXT(text)->coloured = 0;
	}
}

/* when lines have been joined, only the last breakpoint in a line stays */
static void near dropDoubles(struct runs far *runs)
{
	struct run far *run, far *other;
	unsigned i, j;

	for (i = (runs = farAddress(runs))->count - 1; i; i--) {
		run = &runs->run[i];
		for (j = 0; j < i; j++) {
			other = &runs->run[j];
			if (other->place.line == run->place.line)
				other->place.column = DELETED;
		}
	}
}

void readBreaksBack(windowHandle window)
{
	struct breakpoint far *b;
	struct runs far *runs;
	unsigned far *text;
	unsigned far *old;
	struct run run;
	int number;

	if (!breakpointCount)
		return;
	text = EDITOR_RECORD(window)->text;
	NEED(text);
	old = TEXT(text)->coloured;
	if (!old)
		return;
	runs = MK_FP(handleOfWord(old), 0);
	dropDoubles(runs);
	for (b = breakArray + 1; IS_BREAKPOINT(b); b++) {
		if ((number = LOCKED(b)->run) != 0) {
			run = RUNS(runs)->run[number - 1];
			if (run.place.column == DELETED)
				dropBreakpoint(b--);
			else {
				LOCKED(b)->at.line = run.place.line;
				LOCKED(b)->place = run.place;
				findPlace(b, window);
			}
		}
	}
}

/* ---- the dialogs */
int pressedBreakListOk(void)
{
	return 1;
}

int testFileOfBreakpoint(void far *field, REGISTER_20 int key, int event)
{
	char name[PATH_SIZE];

	if (!(event & CD_END))
		return key;
	STRING_COPY(name, ((inputField far *)farAddress(field))->text);
	capitals(name);
	fullPath(name, name);
	if (!findCharacter(name, '.'))
		joinText(name, dottedExtension);
	STRING_COPY(((inputField far *)farAddress(field))->text, name);
	paintControls();
	return key;
}

int checkBreakLine(void far *field, REGISTER_20 int key, int event)
{
	int number;
	char text[20];

	if (!(event & CD_END))
		return key;
	STRING_COPY(text, ((inputField far *)farAddress(field))->text);
	if (!checkWordInField(&number, text, 1, -1))
		return 0;
	return key;
}

/* the button Edit: changes the breakpoint at the bar, or makes a new one */
int pressedEditButton(void)
{
	char lineText[10], passText[10];
	struct breakpoint far *b;
	int newLine;
	REGISTER_20 unsigned line;
	int isNumber;
	int inserted;
	windowHandle window;
	char name[PATH_SIZE];
	char condition[256];
	register unsigned passes;

	line = passes = 1;
	name[0] = condition[0] = 0;
	inserted = 0;
	if (*(int far *)NUMBERED(currentBreak) != TABLE_END) {
		STRING_COPY(name, NUMBERED(currentBreak)->fileName);
		STRING_COPY(condition, NUMBERED(currentBreak)->condition);
		line = NUMBERED(currentBreak)->at.line;
		passes = NUMBERED(currentBreak)->passCount;
	} else if (!(disabledCommands & 1 << CB_SOURCE)) {
		window = findTopmost();
		line = EDITOR_RECORD(window)->cursor.line;
		STRING_COPY(name, whichFile(window));
	}
	formatInto(lineText, "%u", line);
	if (passes > 1)
		formatInto(passText, "%u", passes);
	else
		passText[0] = 0;
	((inputField far *)farAddress(&fileNameField))->text = name;
	((inputField far *)farAddress(&fileNameField))->size = sizeof(name);
	((inputField far *)farAddress(&lineNumberField))->text = lineText;
	((inputField far *)farAddress(&lineNumberField))->size = sizeof(lineText);
	((inputField far *)farAddress(&conditionField))->text = condition;
	((inputField far *)farAddress(&conditionField))->size = sizeof(condition);
	((inputField far *)farAddress(&passCountField))->text = passText;
	((inputField far *)farAddress(&passCountField))->size = sizeof(passText);
	switch (showDialog(&breakEditDialog)) {
	case NEW_ONE:
		insertNumbered(currentBreak);
		inserted = 1;
		break;
	case 1:
		if (*(int far *)NUMBERED(currentBreak) == TABLE_END) {
			insertNumbered(currentBreak);
			inserted = 1;
		}
		break;
	default:
		return 0;
	}
	newLine = parseWord(lineText, &isNumber);
	passes = parseWord(passText, &isNumber);
	b = NUMBERED(currentBreak);
	b->at.line = newLine;
	b->passCount = passes > 1 ? passes : 0;
	b->passesLeft = passes > 1 ? passes - 1 : 0;
	b->place.column = -1;
	STRING_COPY(b->condition, condition);
	STRING_COPY(b->fileName, name);
	if (inserted) {
		((listPane far *)farAddress(&breakpointList))->count = breakpointCount + 1;
		currentBreak++;
		((listPane far *)farAddress(&breakpointList))->current = currentBreak;
	}
	selectThisControl(&breakpointList);
	paintControls();
	return 0;
}

int pressedBreakDelete(void)
{
	selectThisControl(&breakpointList);
	if (currentBreak <= breakpointCount) {
		removeNumbered(currentBreak);
		paintControls();
	}
	return 0;
}

int pressedViewInBreaks(void)
{
	windowHandle window;
	int line;
	char name[PATH_SIZE];

	if (*(int far *)NUMBERED(currentBreak) != TABLE_END) {
		STRING_COPY(name, NUMBERED(currentBreak)->fileName);
		if (openInEditor(name)) {
			window = findTopmost();
#ifdef TC101
			EDITOR_RECORD(window)->cursor.column = 1;
#endif
			line = NUMBERED(currentBreak)->at.line;
#ifdef TC101
			EDITOR_RECORD(window)->cursor.line = line;
#else
			CallEditor(window, ED_GOTO_POSITION, line, 1);
			CallEditor(window, ED_CENTER_FIX_SCREEN_POS);
#endif
			refreshEditor(window);
			return VIEWED;
		}
		showFatal(cannotFindFile, name);
	}
	return 0;
}

/* the button At: a breakpoint at the first line of a function */
int pressedAtBreaks(void)
{
	sourceLine at;
	struct breakpoint far *b;
	char name[128];
	struct breakpoint new;

	RTL_MEMSET(&new, 0, RECORD_SIZE);
	wordFromEditor = 1;
	takeWordAtCursor(name, sizeof(name));
	((inputField far *)farAddress(&symbolNameField))->text = name;
	((inputField far *)farAddress(&symbolNameField))->size = sizeof(name);
	switch (showDialog(&breakAtDialog)) {
	case 1:
		if (!openEvaluator()) {
			at = startLineOf(name);
			if (at.file == -1) {
				at = noLine();
				if (at.file == -1) {
					closeEvaluator();
					return 0;
				}
			}
			closeEvaluator();
			if (at.file == 0) {
				showFatal(symbolNotFound, 0);
				return 0;
			}
		} else {
			showFatal("Out of memory", 0);
			return 0;
		}
		new.at.line = at.line;
		STRING_COPY(new.fileName, getFileName(at.file));
		if (!setOneBreak(&new)) {
			showFatal(symbolNotFound, 0);
			return 0;
		}
		if ((b = addBreakpoint()) != 0) {
			new.place.column = -1;
			*LOCKED(b) = new;
			paintControls();
			break;
		}
		showFatal(tooManyBreakpoints, 0);
		return 0;
	default:
		return 0;
	}
	return 0;
}

/* is there such a file, and code for the line? */
static int near isGoodBreak(void)
{
	sourceLine at;
#ifndef BC30
	void far *address;
#endif
	int isNumber;
	char name[PATH_SIZE];
	char text[80];
#ifdef BC30
	struct breakpoint found;
#endif

	STRING_COPY(name, ((inputField far *)farAddress(&fileNameField))->text);
	if (inEditor(name) || fileExists(name)) {
		if (DEBUG_PROGRAM_STATE == PROGRAM_LOADED) {
#ifdef BC30
			RTL_MEMSET(&found, 0, RECORD_SIZE);
#endif
			STRING_COPY(text, ((inputField far *)farAddress(&lineNumberField))->text);
			at.line = parseWord(text, &isNumber);
			if ((at.file = lookUpFile(name, at.line)) == 0) {
				showFatal(cannotFindFile, name);
				return 0;
			}
#ifdef BC30
			breakWithAddresses = &found;
			if (!isNumber || !addressesOfLine(at, addAddress)) {
#else
			if (!isNumber || !addressOfStart(at, &address)) {
#endif
				formatInto(text, " %d ", at.line);
				if (showNoticeBox(NK_WARNING | NK_YES_NO, invalidBreakpoint, (char far *)text, inModule, (char far *)name,
						insertBreakpointAsk, 0L) != ANSWER_YES)
					return 0;
			}
		}
	} else {
		showFatal(cannotFindFile, name);
		return 0;
	}
	return 1;
}

int pressedNewBreakpoint(void)
{
	return isGoodBreak() ? NEW_ONE : 0;
}

int changeBreakpoint(void)
{
	return isGoodBreak() ? 1 : 0;
}

/* writes a line of the list; the last one is empty, for a new breakpoint */
void listBreaks(void far *list, register int number, int event)
{
#ifdef BC30
	char breakLine[80];
	char name[PATH_SIZE];
	register unsigned passes;
#else
	char name[PATH_SIZE];
	static char breakLine[80];
#endif

	breakLine[0] = 0;
	((listPane far *)farAddress(list))->count = breakpointCount + 1;
	if (event & ITEM_CHOSEN)
		currentBreak = number;
	if (number <= breakpointCount) {
		if (NUMBERED(number)->at.line) {
			STRING_COPY(name, NUMBERED(number)->fileName);
			shortPath(name, name, 26);
#ifdef BC30
			passes = NUMBERED(number)->passCount;
			if (passes < 1U)
				passes = 1;
#else
#define passes	NUMBERED(number)->passCount
#endif
			formatInto(breakLine, "%-26s  %-5u  %-23s  %-5u ", (char far *)name, NUMBERED(number)->at.line,
				NUMBERED(number)->condition, passes);
		}
	} else
		formatInto(breakLine, "%-26s  %-5s  %-23s  %-5s ", (char far *)emptyText, (char far *)emptyText, (char far *)emptyText,
			(char far *)emptyText);
	displayListText(list, breakLine, number, event);
}

static void near saveTable(void)
{
	unsigned size;

	size = blockSize(FP_SEG(breakArray));
	earlierBreaks = MK_FP(allocOwnMemory(size), 0);
	savedBreakpointCount = breakpointCount;
	RTL_MEMMOVE((char far *)fixHandle(FP_SEG(earlierBreaks)) + FP_OFF(earlierBreaks), farAddress(breakArray), size);
	unfixHandle(FP_SEG(earlierBreaks));
}

/* the end of the dialog; KEEP 0: the table is again what it was */
static void near endChanges(int keep)
{
	unsigned size;

	if (keep) {
		freeHandle(FP_SEG(earlierBreaks));
		return;
	}
	size = blockSize(FP_SEG(earlierBreaks));
	breakpointCount = savedBreakpointCount;
	resizeHandle(FP_SEG(breakArray), size);
	RTL_MEMMOVE((char far *)fixHandle(FP_SEG(breakArray)) + FP_OFF(breakArray), farAddress(earlierBreaks), size);
	unfixHandle(FP_SEG(breakArray));
	freeHandle(FP_SEG(earlierBreaks));
}

int commandBreakpointList(void)
{
	int result = DONE;

	saveTable();
	((listPane far *)farAddress(&breakpointList))->count = breakpointCount + 1;
	enableControl(&breakpointsAt, DEBUG_PROGRAM_STATE == PROGRAM_LOADED);
	switch (showDialog(currentArgument())) {
	case ANSWER_CANCEL:
		endChanges(0);
		break;
	case VIEWED:
		result = 1;
	default:
		endChanges(1);
	}
	return result;
}

/* the key Del works as the button Delete */
int keyInBreaks(void far *list, int key)
{
	if (keyOf(lastKey->key) == DELETE_KEY) {
		lastKey->key = 'D';
		return -1;
	}
	return key;
}
