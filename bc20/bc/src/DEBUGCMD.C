/* target: ovr143 */
/* opts: -mm -p -Y -O -Z -d -y */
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
#include "DLGTOOLS.H"
#include "MENUCMDS.H"
#include "MENUS.H"
#include "DEBUGTAB.H"
#include "BREAKS.H"
#include "DEBUGGER.H"

extern void DOS_CALL(void);			/* 02C3:0008: INT 21h with the registers as they are */
extern void interrupt (far *RTL_GETVECT(int))();
extern void RTL_SETVECT(int, void interrupt (far *)());
extern void afterHeap(void);
extern int IN_EDITOR(char far *name);		/* 1205:0076 */
extern void unsignedText(unsigned number, char far *to);
extern char fileFromSwitch[];			/* DS:00C0: /n */

extern int numberOfCalls(void);			/* 1304:0000 */
extern char far *describeCall(int number);	/* 1304:003C */
extern sourceLine callLine(int number);		/* 1304:02AC */
extern char dottedExtension[];			/* DS:220E: .CPP, or what the user has chosen */
extern int runFileDialog(char *name, char *result, char *extension, dialog far *which);	/* 11EC:1C3F */
extern void afterDebugger(void);		/* 0596:44B1: does nothing */
extern void dropKeys(void);		/* 04EF:0134 */

#define VIDEO		0x10
#define STANDARD_FILES	5
#define IS_WAITING	0x0B		/* DOS: is there a key? */
#define NO_LINE		(-1)
#define WITHOUT		0x1001		/* the answer of the button Ignore, and of Evaluate's field after Enter (inferred) */
#define DISPLAY_SWAP	2		/* displaySwapping: always */

unsigned stoppedSegment = 0xFFFF;

/* The three fields of Evaluate/modify. Only .cursor, .shift and .errorAt are ever set, and nothing looks at them: they belonged to an older
   form of the dialog (inferred) */
struct evalField {
	const char far *title;
	int cursor, shift;
	int unused[3];
	int errorAt;			/* the column */
	int unused2;
};
#define EXPRESSION	0
#define RESULT		1
#define NEW_VALUE	2
struct evalField evalFields[3] = { { evaluateTitle }, { resultTitle }, { newValueTitle } };

int evaluateChanged;			/* a variable has got a new value */
char evalExpression[256];
long totalRunTime;
int hasValid;				/* resultLine has a value */
sourceLine stoppedHere;
long lastTime;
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
		if (fileExists(name) || IN_EDITOR(name)) {
			openAtLine(name, at.line);
			if (tried) {
				fullPath(name, name);
				setFileName(at.file, name);
				giveFileName(at.file, name);
			}
			break;
		}
		tried = 1;
		if (!findOnPath(name, fileFromSwitch, 0)) {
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
	}
	if (result != NO_LINE && (editor = editorOnTop()) != 0) {
		CallEditor(editor, ED_GOTO_OLD_LINE, at.line);
		CallEditor(editor, ED_CENTER_FIX_SCREEN_POS);
		showCursorLine(editor);
	}
	return result;
}

/* ---- the call stack */
int stackList(void far *list, int line, int event)
{
	return drawListLine(list, describeCall(line), line, event);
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
		if (runDialog(&callStackDialog) == 1) {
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
	if (event & 0x100)
		drawControl(&evaluateEvaluate, ((button far *)farAddress(&evaluateEvaluate))->head.state | 2);
	return key;
}

int checkResult(void far *field, int key, int event)
{
	if (event & 0x100)
		drawControl(&evaluateEvaluate, ((button far *)farAddress(&evaluateEvaluate))->head.state | 2);
	return key;
}

int checkValueNew(void far *field, int key, int event)
{
	if (event & 0x100)
		drawControl(&evaluateModify, ((button far *)farAddress(&evaluateModify))->head.state | 2);
	return key;
}

/* Works out the expression, unless that was done; when ONLYLOOK is 0, the new value goes into the variable. 0: there is an error in the expression,
   2: in the new value, else -1 */
static int near evaluate(int onlyLook)
{
	unsigned char error;
	textPosition from;
	int file;

	RTL_MEMSET(&from, 0, sizeof(from));
	hasValid = 0;
	if (evalExpression[0]) {
		if (!wasEvaluated) {
			if (EDITED_WINDOW && editorOnTop() == EDITED_WINDOW) {
				/* the names are looked up from the place of the cursor on */
				if ((file = lookUpFile(WINDOW_FILE_NAME(EDITED_WINDOW), EDITOR_RECORD(EDITED_WINDOW)->cursor.line)) != 0) {
					from.file = file;
					from.line = EDITOR_RECORD(EDITED_WINDOW)->cursor.line;
					from.column = EDITOR_RECORD(EDITED_WINDOW)->cursor.column;
				}
			}
			error = evaluateText(evalExpression, resultLine, &canStore, 1, from, 0);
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
				error = storeText(valueEntered, resultLine);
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
	redrawDialog();
	return 0;
}

int modifyExpression(void)
{
	if (evaluate(0) < 0)
		evaluateChanged = 1;
	redrawDialog();
	return 0;
}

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
		switch (runDialog(&evaluateDialog)) {
		case WITHOUT:
			evaluate(1);
		}
		closeEvaluator();
		if (evaluateChanged) {
			redrawWatches();
			redrawInspectors();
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
		removeStopBar();
		repairStandardHandles();
		clearAllAddresses();
		endProgram();
		redrawEditor(editorOnTop());
		redrawInspectors();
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
			removeStopBar();
			redrawEditor(editorOnTop());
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
		stoppedSegment = stop.line;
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
	if (shown == NO_LINE)
		stoppedHere.file = 0;
	else if (editorOnTop())
		showStopBar();
	if (stop.file == 0 || stop.file < 0 && stop.line <= 0) {
		restoreDebugger();
		askForChangedFiles();
	}
	return DONE;
}

void startStepping(void)
{
	if (!dualMonitor && !userShown && displaySwapping) {
		showUserScreen();
		restoreMouse(ideMouse);
	}
	startStopwatch();
}

void leaveProgram(void)
{
	if (userShown) {
		showIdeScreen();
		restoreMouse(savedMouse);
	}
}

/* HOW is GO_RUN, GO_STEP or GO_TRACE */
sourceLine runToStop(int how)
{
	struct trap traps[101];
	sourceLine result;
	int where;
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
		mode = 2;
		break;
	case GO_STEP:
		mode = 1;
		break;
	default:
		mode = 0;
	}
	keysOff();
	afterHeap();
	releaseBreak(1);
	setTimerMode(2);
	startStopwatch();
	result = RUNDEBUGGER(count, traps, mode, &where);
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
	keysOn();
	catchBreak(1);
	afterDebugger();
	RTL_MEMSET(farAddress(breakpoints), 0, sizeof(struct breakpoint));
	dropKeys();
	if (where)
		tellConditionalStop(result);
	return result;
}

/* ---- Options|Debugger */
#define FIELD_LEFT	0x400
#define MOST_HEAP	640

int checkHeap(void far *field, int key, int event)
{
	int size;

	if (event & FIELD_LEFT) {
		size = heapSize;
		if (!numberInRange(&size, heapSizeText, 4, MOST_HEAP))
			return 0;
		heapSize = size;
	}
	return key;
}

int commandDebugSetup(void)
{
	int before = heapSize;

	unsignedText(heapSize, heapSizeText);
	if (runDialog(currentArgument()) != 1)
		heapSize = before;
	return DONE;
}
