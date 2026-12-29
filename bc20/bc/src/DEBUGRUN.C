/* target: ovr145 */
/* opts: -mm -p -Y -O -Z -d -y */
/* DEBUGRUN.C: starts the user's program, under the debugger or without it, lets it go on, and calls DOS */
#include <dos.h>
#include "RTL.H"
#include "HANDLES.H"
#include "FILES.H"
#include "FILENAME.H"
#include "CATCH.H"
#include "ROOM.H"
#include "TEXTS.H"
#include "IDETEXT.H"
#include "NOTICE.H"
#include "OPTIONS.H"
#include "BUILD.H"
#include "LINKER.H"
#include "VIDEO.H"
#include "IDEWIN.H"
#include "IDEMAIN.H"
#include "IDEMEM.H"
#include "EDITOR.H"
#include "LOADPROG.H"
#include "PROJFILE.H"
#include "MENUCMDS.H"
#include "BREAKS.H"
#include "DEBUGTAB.H"
#include "DEBUGGER.H"

extern long ROOM_LEFT(void);			/* 0524:0045 */
extern char far *RTL_GETENV(char far *name);
extern int programKept;				/* DS:921E: the program runs without the debugger, and the IDE makes room for it */
extern unsigned long programRoom;		/* DS:9E9C: the free memory before the program was loaded */

#define HELP_OF_MESSAGES 4			/* the number of its help topic marks the Message window */
#define PARAGRAPHS(kilobytes)	((kilobytes) << 6)

/* says why the program cannot start. RESULT is that of loadSymbols() or loadProgram() */
void reportStart(int result, char near *program)
{
	const char far *text;

	switch (result) {
	case -3:
		text = notAnExe;
		break;
	case -5:
		text = badDebugInfo;
		break;
	case -2:
		text = cannotFindFile;
		break;
	case -4:
		text = notEnoughMemory;
		program = 0;
		break;
	case -6:
		text = cannotLoad;
		break;
	case -9:
		text = cannotRunWindows;
		break;
	default:
		text = dosExecError;
	}
	showFatal(text, program ? (char far *)program : 0);
}

/* runs to the next stop and shows it in all windows */
static int near runAndShow(int how)
{
	sourceLine stop;

	stop = runToStop(how);
	if (stop.file == NO_TRAPS)
		return -1;
	how = announceTheStop(stop);
	redrawWatches();
	redrawRegisters();
	redrawInspectors();
	return how;
}

/* "Go to cursor": puts the first breakpoint there. GO_RUN, or -1 after a message */
static int near breakAtCursor(void)
{
	char name[DIRECTORY_SIZE];
	int file, oldLine, line;
	int result = GO_RUN;

	STRING_COPY(name, WINDOW_FILE_NAME(EDITED_WINDOW));
	if ((oldLine = CallEditor(EDITED_WINDOW, ED_OLD_LINE_NUMBER, EDITOR_RECORD(EDITED_WINDOW)->cursor.line)) == 0) {
		showFatal(noCodeForLine, 0);
		result = -1;
	} else if ((file = lookUpFile(name, oldLine)) != 0) {
		STRING_COPY(LOCKED(breakpoints)->fileName, name);
		line = EDITOR_RECORD(EDITED_WINDOW)->cursor.line;
		LOCKED(breakpoints)->at.line = line;
		LOCKED(breakpoints)->at.file = file;
		if (!setOneBreak(breakpoints)) {
			showFatal(noCodeForLine, 0);
			result = -1;
		}
	} else {
		showFatal(fileNotInProgram, WINDOW_FILE_NAME(EDITED_WINDOW));
		result = -1;
	}
	return result;
}

/* Loads the program with its symbols and goes to the main function, or runs it without the debugger when it has no symbols */
int startOnly(int how)
{
	sourceLine loaded, at;
	void far *start;
	unsigned length;
	register int result = -1;

	if (saveFilesAndDesktop(2, 0) < 0)
		return;			/* with what saveFilesAndDesktop() has given */
	stoppedSegment = 0xFFFF;
	restoreDebugger();
	programRoom = ROOM_LEFT();
	loadCommandLine(programArguments);
	programKept = 0;
	if (debugInfo)
		loaded.file = loaded.line = -1;
	else {
		loaded = loadSymbols(programFile, PARAGRAPHS(heapSize));
		closeOldInspectors();
	}
	if (loaded.file == -1) {
		if (loaded.line == -1) {
			if (how != GO_RUN || breakpointCount)
				if (showNoticeBox(NK_WARNING | NK_YES_NO, noDebugInfoAsk, 0L) != ANSWER_YES) {
					restoreDebugger();
					goto end;
				}
			programKept = 1;
			PIN_SEGMENT(FP_SEG(runUntilStop));
			runProgram(programFile, programArguments, 0, -1);
			UNPIN_SEGMENT(FP_SEG(runUntilStop));
		} else
			reportStart(loaded.line, programFile);
		goto end;
	}
	if (checkBreakpointLines(0) == NO_TRAPS) {
		restoreDebugger();
		goto end;
	}
	if (how == GO_TO_CURSOR && (how = breakAtCursor()) == -1)
		goto end;
	if (standsAtOneBreakpoint())
		how = GO_STEP;
	switch (how) {
	case GO_TRACE:
	case GO_STEP:
		at = lookUpLine(MK_FP(programRegisters->cs, programRegisters->ip), &start, &length);
		if (at.file) {
			loaded = at;
			result = announceTheStop(loaded);
			redrawWatches();
			goto lost;
		}
		if ((unsigned)loaded.file > 0 && (unsigned)loaded.line > 0) {
			LOCKED(breakpoints)->at.line = loaded.line;
			LOCKED(breakpoints)->at.file = loaded.file;
		} else if (showNoticeBox(NK_WARNING | NK_YES_NO, noDebugInfoAtStart, 0L) != ANSWER_YES) {
			restoreDebugger();
			(void)0;		/* match: keeps this copy apart from the first */
			goto end;
		}
	}
	result = how;
lost:
	userScreenLost = 1;
end:
	return result;
}

int runFromStart(int how)
{
	if (DEBUG_PROGRAM_STATE != PROGRAM_LOADED) {
		how = makeAndRun(how);
		totalRunTime = lastTime = 0;
	}
	return how;
}

/* asks whether to make the program again when a source file has changed: ANSWER_YES, ANSWER_NO or -1 */
static int near askToMake(void)
{
	int answer = ANSWER_NO;

	if (linkState) {
		if ((answer = showNoticeBox(NK_WARNING | NK_YES_NO, sourceModifiedAsk, 0L)) == ANSWER_YES)
			restoreDebugger();
		if (answer != -1)
			linkState = 0;
	}
	return answer;
}

/* 1: the Message window is the active one */
int continueProgram(int how)
{
	int answer;

	if ((answer = askToMake()) == -1)
		return -1;
	if (answer == ANSWER_YES || DEBUG_PROGRAM_STATE != PROGRAM_LOADED)
		restoreDebugger();
	else {
		if (how == GO_TO_CURSOR && (how = breakAtCursor()) == -1)
			return -1;
		how = runAndShow(how);
		if (how != -1 && activeWindow != NO_WINDOW && OF(activeWindow, kind)->help == HELP_OF_MESSAGES)
			how = 1;
	}
	return how;
}

void restoreDebugger(void)
{
	if (DEBUG_PROGRAM_STATE) {
		endDebuggedProgram();
		closeSymbols();
		if (!userShown)
			redrawWatches();
	}
}

void dosShell(void)
{
	char name[80];

	if (CATCH_ERROR()) {
		catchDepth--;
		return;
	}
	STRING_COPY(name, RTL_GETENV("COMSPEC"));
	if (!fileExists(name)) {
		showFatal(cannotFindFile, name);
		catchDepth--;
		return;
	}
	if (C45_SETJUMP(&catches[catchDepth])) {
		catchDepth--;
		return;
	}
	runProgram(name, emptyText, 5, -1);
	catchDepth--;
}
