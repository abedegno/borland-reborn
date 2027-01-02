/* target: ovr145 */
/* opts: -mm -p -Y -O -Z -d -y */
/* in 3.0: 22 at 0000 */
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
#include "BREAKS.H"
#include "DEBUGTAB.H"
#include "DEBUGGER.H"
#include "COMPILER.H"
#include "WATCH.H"
#include "MAINLOOP.H"

int heapSize = 64;
int programKept;		/* the program runs without the debugger, and the IDE makes room for it */

#define PARAGRAPHS(kilobytes)	((kilobytes) << 6)

/* says why the program cannot start. RESULT is that of loadSymbols() or loadProgram() */
void reportStart(int result, char *program)
{
	const char far *text;

	switch (result) {
	case NOT_A_PROGRAM:
		text = notAnExe;
		break;
	case WRONG_SYMBOLS:
		text = badDebugInfo;
		break;
	case NOT_FOUND:
		text = cannotFindFile;
		break;
	case NO_MEMORY:
		text = notEnoughMemory;
		program = 0;
		break;
	case -6:			/* loadProgram(): another error */
		text = cannotLoad;
		break;
#ifndef TC101
	case WINDOWS_PROGRAM:
		text = cannotRunWindows;
		break;
#endif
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
	redrawAllInspectors();
	return how;
}

/* "Go to cursor": puts the first breakpoint there. GO_RUN, or -1 after a message */
static int near breakAtCursor(void)
{
	char name[DIRECTORY_SIZE];
	int file, oldLine, line;
	int result = GO_RUN;

	STRING_COPY(name, whichFile(EDITED_WINDOW));
	if ((oldLine = CallEditor(EDITED_WINDOW, ED_OLD_LINE_NUMBER, EDITOR_RECORD(EDITED_WINDOW)->cursor.line)) == 0) {
		showFatal(noCodeForLine, 0);
		result = -1;
	} else if ((file = lookUpFile(name, oldLine)) != 0) {
		STRING_COPY(LOCKED(breakArray)->fileName, name);
		line = EDITOR_RECORD(EDITED_WINDOW)->cursor.line;
		LOCKED(breakArray)->at.line = line;
		LOCKED(breakArray)->at.file = file;
		if (!setOneBreak(breakArray)) {
			showFatal(noCodeForLine, 0);
			result = -1;
		}
	} else {
		showFatal(fileNotInProgram, whichFile(EDITED_WINDOW));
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

#ifdef TC101
	if (saveFilesAndDesktop(2) < 0)
#else
	if (saveFilesAndDesktop(2, 0) < 0)
#endif
		return;			/* with what saveFilesAndDesktop() has given */
	exitCode = NOT_ENDED;
	programReset();
	programRoom = ROOM_LEFT();
	loadCommandLine(programArguments);
	programKept = 0;
	if (debugInfo != DEBUG_INFO_ON)
		loaded.file = loaded.line = -1;
	else {
		loaded = loadSymbols(programFile, PARAGRAPHS(heapSize));
		closeInvalidInspectors();
	}
	if (loaded.file == -1) {
		if (loaded.line == -1) {
			if (how != GO_RUN || breakpointCount)
				if (showNoticeBox(NK_WARNING | NK_YES_NO, noDebugInfoAsk, 0L) != ANSWER_YES) {
					programReset();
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
		programReset();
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
			LOCKED(breakArray)->at.line = loaded.line;
			LOCKED(breakArray)->at.file = loaded.file;
		} else if (showNoticeBox(NK_WARNING | NK_YES_NO, noDebugInfoAtStart, 0L) != ANSWER_YES) {
			programReset();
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

/* when no program is loaded, makes it first. Returns HOW, or what makeAndRun() has put in its place */
int runFromStart(int how)
{
	if (DEBUG_PROGRAM_STATE != PROGRAM_LOADED) {
#ifdef BC30
		if ((how = makeAndRun(how)) == -1)
			endDebuggedProgram();
#else
		how = makeAndRun(how);
#endif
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
			programReset();
		if (answer != -1)
			linkState = 0;
	}
	return answer;
}

/* Lets the stopped program go on as HOW says (GO_). When a source file has changed and the user wants the program made again, or when
   no program is loaded, it ends the program and gives HOW back. Else -1 when the program did not run (a message was left, there is no
   code at the cursor, the breakpoints were not accepted), 1 when the Message window is the active one after the stop, or what
   announceTheStop() gives */
int continueProgram(int how)
{
	int answer;

	if ((answer = askToMake()) == -1)
		return -1;
	if (answer == ANSWER_YES || DEBUG_PROGRAM_STATE != PROGRAM_LOADED)
		programReset();
	else {
		if (how == GO_TO_CURSOR && (how = breakAtCursor()) == -1)
			return -1;
		how = runAndShow(how);
#ifdef TC101
		if (how != -1 && OF(activeWindow, kind)->part == PART_MESSAGES)
#else
		if (how != -1 && activeWindow != NO_WINDOW && OF(activeWindow, kind)->part == PART_MESSAGES)
#endif
			how = 1;
	}
	return how;
}

/* Run|Program reset: ends the program that is being debugged and forgets its symbols */
void programReset(void)
{
	if (DEBUG_PROGRAM_STATE) {
		endDebuggedProgram();
		closeSymbols();
		if (!userShown)
			redrawWatches();
	}
}

/* File|DOS shell: runs the command interpreter that COMSPEC names */
void dosShell(void)
{
	char name[PATH_SIZE];

	if (CATCH_ERROR()) {
		catchDepth--;
		return;
	}
	STRING_COPY(name, RTL_GETENV(comspecName));
	if (!fileExists(name)) {
		showFatal(cannotFindFile, name);
		catchDepth--;
		return;
	}
	if (SET_JUMP(&catches[catchDepth])) {
		catchDepth--;
		return;
	}
	runProgram(name, emptyText, RUN_NOW | DOS_SHELL, -1);
	catchDepth--;
}
