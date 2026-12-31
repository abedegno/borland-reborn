/* target: ovr155 */
/* tprof: ovr125 */
/* opts: -mm -O -d -Y -Z */
/* tprof bc30: ovr134 */
/* tdw bc30: seg039_02F3 */
/* td bc30: ovr163 */
/* LOADPROG.C: loads the program, here or on the other machine, with its symbols */
#include <io.h>
#include <dos.h>
#include <errno.h>
#include "WINPROG.H"
#include "SYMBOLS.H"
#include "MESSAGES.H"
#include "MENUS.H"
#include "FILES.H"
#include "TARGET.H"
#include "RUN.H"
#include "SYMLOAD.H"
#include "LOADPROG.H"
#include "OVERLAYS.H"
#include "REMOTE.H"
#include "CONFIG.H"
#include "TOOLS.H"
#ifdef PROFILER
#include "AREALIST.H"
#include "TIMER.H"
#endif

#define LINK_OLD_COPY	BY_VERSION(27, 26)		/* messages: "Program out of date on remote, send over link?" */
#define FIRST_LOAD_MESSAGE 8		/* messages: the texts for the answers 1 and more begin behind it */
#define NOT_LOADED	15		/* messages */
#define NO_AREAS	2		/* the answer when there is no memory for the areas */

#define MONITOR_LOAD	8		/* function of TD386: AX the name, CX the arguments, DX the block */
#define PSP_TERMINATE	0xA		/* in a PSP: where INT 22h and 23h go */
#define PSP_BREAK	0xE
#define OWN_FILES	5		/* the handles below belong to DOS */
#define DOS_FILES	20

#ifndef TDW
/* the block of DOS's function that loads a program without running it */
typedef struct {
	unsigned environment;
	char far *arguments;
	void far *fcb1, far *fcb2;	/* TD386 gets the program's INT 22h and 23h here */
	unsigned sp, ss, ip, cs;
} loadBlock;

extern unsigned _envseg;
#endif
#if !defined(BC30) || defined(TD286)
static char stoppedInDll;		/* the last load answered LOAD_IN_DLL */
#endif

#ifndef TDW				/* DLLS.C has execProgram() for that */
/* target->load for a program on the other machine: sends the file first when the copy there has another time */
int far loadRemote(char *name, char *arguments, unsigned *psp)
{
	char overlay[82];
	int answer;
	int sent;

	if (remoteStampOfFile(name) != fileTime(name)) {
		if (startingUp) {
			drawHintLine();
			takeScreenBack();
			placeCursor(&origin);
			hideCursor();
			startingUp = 0;
		} else
			redrawOrShow();
		if ((sent = askQuestion(&messages[LINK_OLD_COPY])) != 0) {
			setState(STATE_WAIT);
			sent = upload(name);
			if (headerOfSymbols.flags & DF_OVERLAYS) {
				strcpy(overlay, name);
				changeExt(overlay, "ovr");
				sent = upload(overlay);
			}
		}
		(void)sent;		/* match: a use that makes no code; with it Turbo C 2.01 gives sent the register SI, as TD286.EXE has it */
		if (!sent)
			return LOAD_FAILED;
	}
	if ((answer = loadProgramRemote(name, arguments, psp)) == 0)
		readRemoteState();
	return answer;
}

#ifndef TD286		/* there the part in real mode loads the program */
/* target->load for a program here. ARGUMENTS has room for one character more, and is changed to what DOS wants */
int far execProgram(char *name, char *arguments, unsigned *psp)
{
	int length;
	char *rest;
	struct xfcb first, second;
	loadBlock block;
	int file;

	if (!startingUp)
		setState(STATE_WAIT);
	block.environment = _envseg;
	if (monitorRuns) {
		block.fcb1 = programTerminated;
		block.fcb2 = breakKeyHandler;
		_DX = (unsigned)&block;
		_AX = (unsigned)name;
		_CX = (unsigned)arguments;
		_BX = MONITOR_LOAD;
		geninterrupt(MONITOR);
		if (_AX)
			return _AX;
		*psp = getPsp();
	} else {
		length = strlen(arguments);
		movmem(arguments, arguments + 1, length);
		arguments[0] = length;
		arguments[length + 1] = '\r';
		arguments[length + 2] = 0;
		block.arguments = arguments;
		rest = parsfnm(arguments + 1, &first.xfcb_fcb, 1);
		parsfnm(rest, &second.xfcb_fcb, 1);
		block.fcb1 = &first.xfcb_fcb;
		block.fcb2 = &second.xfcb_fcb;
		if (exec(name, &block) < 0) {
			if (errno == ENOMEM)		/* 8, the same as DOS's number */
				return LOAD_NO_ROOM;
			return LOAD_FAILED;
		}
		if (allowPspSwitch)
			for (file = OWN_FILES; file < DOS_FILES; file++)
				_close(file);
		*psp = getPsp();
		*(unsigned far *)MK_FP(pspNow, PSP_TERMINATE) = FP_OFF(programTerminated);
		*(unsigned far *)MK_FP(pspNow, PSP_TERMINATE + 2) = FP_SEG(programTerminated);
		*(unsigned far *)MK_FP(pspNow, PSP_BREAK) = FP_OFF(breakKeyHandler);
		*(unsigned far *)MK_FP(pspNow, PSP_BREAK + 2) = FP_SEG(breakKeyHandler);
	}
	currentDta = getdta();
	switchPsp(ourPsp);
	programCs = block.cs;
	programCounter.offset = block.ip;
	programStack = block.ss;
	REG16(esp) = block.sp + 2;
	regsOfDebuggee.es = regsOfDebuggee.ds = pspNow;
	return 0;
}
#endif

#endif

/* a program of Windows can stop in one of its DLLs, and each module has a symbol table; in Turbo Profiler from 3.0 on */
#ifndef TD286
#if !defined(PROFILER) || defined(BC30)
#define KNOWS_DLLS
#endif
#endif

/* load the program of programCommand and, when IS_NEW, its symbols; otherwise the one that is there once more. 0 when it
   went well; another answer of loadTheTable() when only the symbols are missing */
static int near pascal load(int isNew)
{
#ifdef KNOWS_DLLS
	char keepsSymbols = 0;		/* the current symbol table is the program's, and not that of a DLL */
#endif
	int answer = 0;
	int symbols = 0;
	char name[130];
	char line[128];
	char *command;
	char *arguments;

	command = copyText(programCommand);
	arguments = strchr(command, ' ');
#ifdef KNOWS_DLLS
	if (isTableOfProgram())
		keepsSymbols++;
#endif
	stoppedInDll = 0;
	unloadProgram();
	if (isNew)
		freeSymbolsEms();
	line[0] = 0;
	if (arguments) {
		char kept;

		kept = *arguments;
		*arguments++ = 0;
		strcpy(line + 1, arguments);
		line[0] = kept;
	}
	if (isNew) {
		strcpy(name, command);
		if (!absolutePath(name))
			return LOAD_FAILED;	/* bug (read, not run): COMMAND is not given back */
	} else
		strcpy(name, path);
	dispose(path);
	path = 0;
	if (!extensionIn(name)) {
		addExt(name, "COM");
		if (!fileFound(name))
			changeExt(name, "EXE");
	} else {
		char *extension;

		extension = strrchr(name, '.');
		if (stricmp(extension + 1, "COM") && stricmp(extension + 1, "EXE"))
			answer = LOAD_FAILED;
	}
#if defined(BC30) && !defined(TD286)
	if (!answer) {
		if (isNew && isWindows())
			forgetSymbols();
		if (!(isNew
#else
	if (!answer && !(isNew
#endif
	    && ((answer = loadTheTable(name)) == SYMBOLS_NO_ROOM || answer == SYMBOLS_NO_FILE))) {
#ifdef PROFILER
		if (isNew) {
			if (!answer || answer == SYMBOLS_NONE) {
				if (newAreas() == NO_AREAS) {
					answer = NO_AREAS;
					forgetSymbols();
				}
			} else
				forgetSymbols();
		}
#else
		if (isNew && answer)
			forgetSymbols();
#endif
		symbols = answer;
#if !defined(TDW) && !defined(TD286)
		ourPsp = getPsp();
#endif
		if (!startingUp)
			setState(STATE_WAIT);
		hideMouse();
		programMouse();
		answer = target->load(name, line, &pspNow);
#if defined(BC30) && !defined(TD286)
#ifndef PROFILER
		registersWere = regsOfDebuggee;
#endif
#endif
#ifdef KNOWS_DLLS
		if (keepsSymbols)
			symbolsModuleHandle = handleOfPath(name);
		if (answer == LOAD_GONE) {
			unloadProgram();
			answer = LOAD_FAILED;
		} else if (answer == LOAD_IN_DLL) {
			answer = symbols = 0;
			stoppedInDll++;
#ifdef PROFILER
			loadSymbolsFor(programCs);
#else
			if (loadSymbolsFor(programCs))
				startStage = START_IN_DLL;
			else
				startStage = START_IN_DLL_ONLY;
#endif
		}
#endif
#ifdef BC30
#ifdef TD286
		registersWere = regsOfDebuggee;
#else
		if (isNew && !answer)
			keepTable(name);
#endif
#endif
		keepProgramMouse();
		showMouse();
		if (!answer) {
			programPsp = pspNow;
			setStartFlags();
			assignString(&path, name);
			startPlace = programAt = programCounter;
			programState = PS_LOADED;
		}
	}
#if defined(BC30) && !defined(TD286)
	}
#endif
	dispose(command);
	if (answer) {
		forgetSymbols();
#ifndef PROFILER
		startWithoutProgram();
#endif
	} else
		answer = symbols;
#ifdef BC30
	if (answer && isNew) {
		setOwnTypes();
#ifndef TD286
		keepTable(name);
#endif
	}
#endif
	return answer;
}

/* LOADED or the number of a message */
int far reloadProgram(void)
{
#ifndef TDW
	int moved;
#endif
	int answer;

#ifndef TDW
	moved = programPsp;
#endif
#ifdef KNOWS_DLLS
	rememberDlls();
#endif
	answer = load(0) == LOAD_FAILED ? NOT_LOADED : LOADED;
#ifdef TDW
	if (!stoppedInDll)
		shiftSymbols(0);
#else
	if ((moved = pspNow - moved) != 0 || windowsProgram && linkOpen)
		shiftSymbols(moved);
#endif
#ifdef KNOWS_DLLS
	forgetDlls();
#endif
	if (answer == LOADED)
		PLACE_OF(&programAt, &programPlace);
	lookForOverlayNames();
	return answer;
}

/* load the program of COMMAND, or that of programCommand when it is 0. LOADED or the number of a message */
int far pascal loadCommandLine(char *command)
{
	int answer;

#ifdef PROFILER
	if (command) {
		maxAreas = 0;
		assignString(&programCommand, command);
	}
#else
	if (command)
		assignString(&programCommand, command);
#endif
	switch (answer = load(1)) {
	case 0:
#ifdef PROFILER
		keepOwnStack();
#endif
		if (!stoppedInDll)
			shiftSymbols(pspNow + (exeFile ? EXE_IMAGE : 0));
		lookForOverlayNames();
#ifndef TDW
		if (linkOpen)
			pspNow = 0;
#endif
		return LOADED;
	case LOAD_FAILED:
		answer = NOT_LOADED;
		break;
	default:
		answer = answer + FIRST_LOAD_MESSAGE;
	}
#ifndef BC30
	setOwnTypes();			/* load() does it in 3.0 */
#endif
	return answer;
}
