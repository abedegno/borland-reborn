/* target: ovr143 */
/* opts: -mm -p -Y -O -Z -d -y */
/* in 3.0: 21 at 0000 */
/* DEBUGCMD.C: the debugger of the IDE: runs the program to its next stop and shows the place, shows a line of a source file,
   the dialog Evaluate/modify, and that of the call stack */
#include <dos.h>
#include "RTL.H"
#include "HEAPPOOL.H"
#include "HANDLES.H"
#include "FILES.H"
#include "FILENAME.H"
#include "TEXTS.H"
#include "NOTICE.H"
#include "OPTIONS.H"
#include "KEYS.H"
#include "MOUSE.H"
#include "VIDEO.H"
#include "USERSCR.H"
#include "STOPWTCH.H"
#include "VECTORS.H"
#include "IDEWIN.H"
#include "IDEMAIN.H"
#include "IDEMEM.H"
#include "EDITOR.H"
#include "LOADPROG.H"
#include "DIALOGS.H"
#include "DLGVARS.H"
#include "DLGFUNCS.H"
#include "DIALOG.H"
#include "INPUTLIN.H"
#include "FILEBOX.H"
#include "MENUCMDS.H"
#include "MENUS.H"
#include "DEBUGTAB.H"
#include "INSPITEM.H"
#include "BREAKS.H"
#include "DEBUGGER.H"
#include "EDBUFFER.H"
#include "NUMTEXT.H"
#include "WATCH.H"
#include "VERSION.H"

extern void afterDebugger(void);		/* does nothing */

#define VIDEO		0x10
#define STANDARD_FILES	5
#define IS_WAITING	0x0B		/* DOS: is there a key? */
#define NO_LINE		(-1)
#define WITHOUT		0x1001		/* the answer of the button Ignore, and of Evaluate's field after Enter (inferred) */
#define DISPLAY_SWAP	2		/* displaySwapping: always */

unsigned exitCode = NOT_ENDED;

/* The three fields of Evaluate/modify. Only .cursor, .shift and .errorAt are ever set, and nothing looks at them: they belonged to an older
   form of the dialog (inferred) */
struct evalField {
	const char far *title;
	int cursor, shift;
#ifdef BC30
	int unused[4];
#else
	int unused[3];
#endif
	int errorAt;			/* the column */
	int unused2;
};
#define EXPRESSION	0
#define RESULT		1
#define NEW_VALUE	2
struct evalField evalFields[3] = { { evaluateTitle }, { resultTitle }, { newValueTitle } };

int evaluateChanged;			/* a variable has got a new value */
char evalExpression[256];
unsigned long totalRunTime;
int hasValid;				/* resultLine has a value */
sourceLine stoppedHere;
unsigned long lastTime;
int canStore;				/* the result is a variable */
char resultLine[256];
char valueEntered[256];
int wasEvaluated;

/* INT 10h while repairStandardHandles() asks DOS */
void interrupt far skipVideoCall(void)
{
}

/* The standard files of DOS are not at their end any more, and no Ctrl-Break waits. When DOS writes ^C then, nothing gets to
   the screen, for INT 10h is dead and the BIOS believes that the screen has as many rows as the user program's */
void repairStandardHandles(void)
{
	int i;
	int fewer;
	void interrupt (far *before)();

	for (i = 0; i < STANDARD_FILES; i++) {
		_AX = 0x4400;
		_BX = i;
		_CX = 0;
		DOS_CALL();
		_AX = 0x4401;
		_BX = i;
		_CX = 0;
		_DX |= 0x40;
		_DH ^= _DH;
		DOS_CALL();
	}
	before = RTL_GETVECT(VIDEO);
	RTL_SETVECT(VIDEO, skipVideoCall);
	if ((fewer = !userShown && ideScreen.lastRow > userScreen.lastRow) != 0)
		biosData[BD_LAST_ROW] = userScreen.lastRow;
	_AH = IS_WAITING;
	geninterrupt(0x21);
	if (fewer)
		biosData[BD_LAST_ROW] = ideScreen.lastRow;
	RTL_SETVECT(VIDEO, before);
}

/* the button Ignore of the dialog that asks for a source file */
int pressedWithout(void)
{
	return WITHOUT;
}

/* Shows a line in an editor window. When the file is not where the symbol table says, it is looked for in the directories of /n, and
   then the user is asked. Without the file its breakpoints are given up */
int showLineOfFile(sourceLine at)
{
	char name[DIRECTORY_SIZE];
	int answer;
	windowHandle editor;
	int tried = 0, result = DONE;

	if (at.file <= 0)
		return NO_LINE;
	STRING_COPY(name, getFileName(at.file));
	while (name[0]) {
		if (fileExists(name) || inEditor(name)) {
			goToPlace(name, at.line);
			if (tried) {
				fullPath(name, name);
				setFileName(at.file, name);
				giveFileName(at.file, name);
			}
			break;
		}
		tried = 1;
#ifdef TC101
		if ((answer = runFileDialog(name, name, dottedExtension, &findSourceDialog)) == -1) {
			result = NO_LINE;
			break;
		}
		if (answer == WITHOUT) {
			name[0] = 0;
			loseBreaksWithoutFile(at.file);
			setFileName(at.file, name);
			giveFileName(at.file, name);
			result = NO_LINE;
			break;
		}
#else
		if (!findOnPath(name, sourceDirectories, 0)) {
			STRING_COPY(name, getFileName(at.file));
			if ((answer = runFileDialog(name, name, dottedExtension, &findSourceDialog)) == -1) {
				result = NO_LINE;
				break;
			}
			if (answer == WITHOUT) {
				name[0] = 0;
				result = NO_LINE;
				loseBreaksWithoutFile(at.file);
				setFileName(at.file, name);
				giveFileName(at.file, name);
				break;
			}
		}
#endif
	}
	if (result != NO_LINE && (editor = findTopmost()) != 0) {
		CallEditor(editor, ED_GOTO_OLD_LINE, at.line);
#ifndef TC101
		CallEditor(editor, ED_CENTER_FIX_SCREEN_POS);
#endif
		refreshEditor(editor);
	}
	return result;
}

/* ---- the call stack */
void stackList(void far *list, int line, int event)
{
	displayListText(list, describeCall(line), line, event);
}

/* lets the user choose a call, and shows its line. TO gets the place */
int showCallList(sourceLine *to)
{
	int result = DONE;
	listPane far *pane;
	int calls;

	calls = numberOfCalls();
	pane = farAddress(&callStackList);
	pane->count = calls;
	pane->current = pane->top = 1;
	if (!openEvaluator()) {
		if (showDialog(&callStackDialog) == 1) {
			callLine(((listPane far *)farAddress(&callStackList))->current);
			to->file = _AX;			/* match: *to = callLine(..) stores .line first */
			to->line = _DX;
			if ((result = showLineOfFile(*to)) != NO_LINE)
				result = 1;
		}
		closeEvaluator();
	} else
		showFatal("Out of memory", 0);
	return result;
}

/* the line of the source when a breakpoint is asked for by its address: not finished, there is never one (inferred) */
sourceLine noLine(void)
{
	sourceLine none;

	none.file = NO_LINE;
	return none;
}

/* nothing calls it */
int isPlaceOfSource(void)
{
	sourceLine at;

	at = noLine();
	if (at.file != NO_LINE)
		return 0;
	return 0;
}

/* ---- Evaluate/modify */
static void near clearFields(void)
{
	evalFields[EXPRESSION].cursor = evalFields[EXPRESSION].shift = evalFields[NEW_VALUE].cursor = evalFields[NEW_VALUE].shift =
		evalFields[RESULT].errorAt = 0;
}

int checkOperand(void far *field, int key, int event)
{
	if (event & CD_TITLE)
		showButtonAs(&evaluateEvaluate, ((button far *)farAddress(&evaluateEvaluate))->head.state | CD_SECOND);
	return key;
}

int checkResult(void far *field, int key, int event)
{
	if (event & CD_TITLE)
		showButtonAs(&evaluateEvaluate, ((button far *)farAddress(&evaluateEvaluate))->head.state | CD_SECOND);
	return key;
}

int checkValueNew(void far *field, int key, int event)
{
	if (event & CD_TITLE)
		showButtonAs(&evaluateModify, ((button far *)farAddress(&evaluateModify))->head.state | CD_SECOND);
	return key;
}

/* Works out the expression, unless that was done; when ONLYLOOK is 0, the new value goes into the variable. 0: there is an error in the expression,
   2: in the new value, else -1 */
static int near evaluate(int onlyLook)
{
	unsigned char error;
	textPlace from;
	int file;

	RTL_MEMSET(&from, 0, sizeof(from));
	hasValid = 0;
	if (evalExpression[0]) {
		if (!wasEvaluated) {
#ifdef TC101
			if (findTopmost() == EDITED_WINDOW) {
#else
			if (EDITED_WINDOW && findTopmost() == EDITED_WINDOW) {
#endif
				/* the names are looked up from the place of the cursor on */
				if ((file = lookUpFile(whichFile(EDITED_WINDOW), EDITOR_RECORD(EDITED_WINDOW)->cursor.line)) != 0) {
					from.line.file = file;
					from.line.line = EDITOR_RECORD(EDITED_WINDOW)->cursor.line;
					from.column = EDITOR_RECORD(EDITED_WINDOW)->cursor.column;
				}
			}
			error = expressionAsText(evalExpression, resultLine, &canStore, 1, from, 0);
			leaveProgram();
			if (error) {
				evalFields[EXPRESSION].errorAt = error - 1;
				clearFields();
				hasValid = 0;
				return EXPRESSION;
			}
			hasValid = wasEvaluated = 1;
		}
	} else {
		resultLine[0] = 0;
		canStore = 0;
	}
	if (!onlyLook) {
		if (valueEntered[0]) {
			if (canStore) {
				error = modifyExpressionValue(valueEntered, resultLine);
				leaveProgram();
				if (error) {
					evalFields[NEW_VALUE].errorAt = error - 1;
					clearFields();
					return NEW_VALUE;
				}
				hasValid = 0;
			} else {
				STRING_COPY(resultLine, OVR_ENSURE_IMAGE_LOADED(cannotModify));
				clearFields();
				evalFields[EXPRESSION].errorAt = 0;
				return EXPRESSION;
			}
		} else
			resultLine[0] = 0;
	}
	return -1;
}

int pressedEvaluateNow(void)
{
	wasEvaluated = 0;
	if (evaluate(1) < 0)
		valueEntered[0] = 0;
	paintControls();
	return 0;
}

int modifyExpression(void)
{
	if (evaluate(0) < 0)
		evaluateChanged = 1;
	paintControls();
	return 0;
}

/* Debug|Evaluate/modify. WITHWORD: the dialog begins with the word at the cursor */
int evaluateEvaluateDialog(int withWord)
{
	int result = DONE;

	hasValid = wasEvaluated = evaluateChanged = 0;
	if (!openEvaluator()) {
		evalExpression[0] = 0;
		if (withWord)
			takeWordAtCursor(evalExpression, sizeof(evalExpression));
		resultLine[0] = valueEntered[0] = 0;
		((inputField far *)farAddress(&expressionField))->text = evalExpression;
		((inputField far *)farAddress(&expressionField))->size = sizeof(evalExpression);
		((inputField far *)farAddress(&resultField))->text = resultLine;
		((inputField far *)farAddress(&resultField))->size = sizeof(resultLine);
		((inputField far *)farAddress(&newValueField))->text = valueEntered;
		((inputField far *)farAddress(&newValueField))->size = sizeof(valueEntered);
		switch (showDialog(&evaluateDialog)) {
		case WITHOUT:
			evaluate(1);
		}
		closeEvaluator();
		if (evaluateChanged) {
			redrawWatches();
			redrawAllInspectors();
			redrawRegisters();
		}
	} else
		showFatal("Out of memory", 0);
	return result;
}

int evaluateCommand(void)
{
	return evaluateEvaluateDialog(1);
}

/* ---- the program */
void endDebuggedProgram(void)
{
	if (DEBUG_PROGRAM_STATE == PROGRAM_LOADED) {
		clearRunBar();
		repairStandardHandles();
		clearAllAddresses();
		endProgram();
		updateScreen(findTopmost());
		redrawAllInspectors();
		redrawWatches();
	}
}

/* Shows where the program stands after a stop, and why, when that is not plain. .file is
   0: it has ended, and .line is the exit code (or -1: the line was too complex, and it stays where it was);
   below 0: the user has stopped it in that line, or it was ended then and .line is 0 or less */
int announceTheStop(sourceLine stop)
{
	char name[DIRECTORY_SIZE];
	char text[80];
	int shown;
	int terminated;

	text[0] = 0;
	if (stop.file == 0 && stop.line == -1) {
		STRING_COPY(text, OVR_ENSURE_IMAGE_LOADED(lineTooComplex));
		stop = stoppedHere;
	} else {
		if (stoppedHere.file != stop.file) {
			clearRunBar();
			updateScreen(findTopmost());
		}
		stoppedHere = stop;
	}
	if ((stop.file != -1 || stop.line != 0) && stop.file != 0) {
		if (stoppedHere.file < 0)
			stoppedHere.file = -stoppedHere.file;
		if (stoppedHere.line < 0)
			stoppedHere.line = -stoppedHere.line;
	}
	terminated = 0;
	if (stop.file == 0) {
		text[0] = 0;
		exitCode = stop.line;
	} else if (stop.file < 0) {
		STRING_APPEND(text, OVR_ENSURE_IMAGE_LOADED(userBreak));
		if (stop.line <= 0) {
			terminated = 1;
			STRING_APPEND(text, OVR_ENSURE_IMAGE_LOADED(andTerminated));
		} else {
			STRING_APPEND(text, OVR_ENSURE_IMAGE_LOADED(inText));
			STRING_COPY(name, getFileName(stoppedHere.file));
			shortPath(name, name, 76 - (textLength(text) + STRING_LENGTH(OVR_ENSURE_IMAGE_LOADED(pressEsc))));
			joinText(text, name);
		}
	}
	if (text[0])
		showNoticeBox(terminated ? NK_ERROR | NK_CANCEL : NK_WARNING | NK_CANCEL, (char far *)text, 0L);
	shown = showLineOfFile(stoppedHere);
#ifdef TC101
	if (shown != NO_LINE && findTopmost())
#else
	if (shown == NO_LINE)
		stoppedHere.file = 0;
	else if (findTopmost())
#endif
		markExecutionLine();
	if (stop.file == 0 || stop.file < 0 && stop.line <= 0) {
		programReset();
#ifndef TC101
		checkNewerFiles();
#endif
	}
	return DONE;
}

/* RUNDEBUG.ASM calls it before an instruction of the program that may write to the screen: shows the program's screen when
   the screens are swapped and it does not show yet, and starts the stopwatch */
void startStepping(void)
{
	if (!dualMonitor && !userShown && displaySwapping) {
		showUserScreen();
		restoreMouse(ideMouse);
	}
	startStopwatch();
}

/* the IDE's screen again when the program's shows: after an expression was worked out, which can run a function of the program */
void leaveProgram(void)
{
	if (userShown) {
		showIdeScreen();
		restoreMouse(savedMouse);
	}
}

/* HOW is GO_RUN, GO_STEP or GO_TRACE */
#ifdef BC30
static struct trap far traps[MAX_TRAPS];

#endif
sourceLine runToStop(int how)
{
#ifndef BC30
	struct trap traps[101];
#endif
	sourceLine result;
	int trapNumber;			/* the user's trap that stopped it, from 1, or 0 */
	int mode;
	int count;

	count = collectTraps(traps);
	if (count == NO_TRAPS) {
		result.file = result.line = NO_TRAPS;
		return result;
	}
	saveMouse(savedMouse);
	hideMouse();
	if (dualMonitor || !sameAdapter()) {
		getScreenState(&ideScreen);
		setBiosData(&userScreen);
		restoreMouse(ideMouse);
	} else if (displaySwapping == DISPLAY_SWAP) {
		showUserScreen();
		restoreMouse(ideMouse);
	} else
		restoreMouse(mouseAtStart);
	switch (how) {
	case GO_RUN:
		mode = HOW_RUN;
		break;
	case GO_STEP:
		mode = HOW_STEP;
		break;
	default:
		mode = HOW_TRACE;
	}
#ifndef TC101
	keysOff();
#endif
	afterHeap();
	releaseBreak(1);
	setTimerMode(2);
	startStopwatch();
	result = runUntilStop(count, traps, mode, &trapNumber);
	totalRunTime += lastTime = readStopwatch();
	setTimerMode(3);
	if (userShown) {
		saveMouse(ideMouse);
		showIdeScreen();
		refreshOutput();
	} else if (shownState == &userScreen) {
		saveMouse(ideMouse);
		getScreenState(&userScreen);
		setBiosData(&ideScreen);
		refreshOutput();
	}
	restoreMouse(savedMouse);
#ifndef TC101
	keysOn();
#endif
	catchBreak(1);
	afterDebugger();
	RTL_MEMSET(farAddress(breakArray), 0, sizeof(struct breakpoint));
	dropKeys();
	if (trapNumber)
		tellConditionalStop(result);
	return result;
}

/* ---- Options|Debugger */
#define MOST_HEAP	640

int checkHeap(void far *field, int key, int event)
{
	int size;

	if (event & CD_END) {
		size = heapSize;
		if (!checkWordInField(&size, heapSizeText, 4, MOST_HEAP))
			return 0;
		heapSize = size;
	}
	return key;
}

int commandDebugSetup(void)
{
	int before = heapSize;

	unsignedText(heapSize, heapSizeText);
	if (showDialog(currentArgument()) != 1)
		heapSize = before;
	return DONE;
}
