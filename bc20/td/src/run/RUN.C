/* target: seg039 */
/* tdw: seg030_0000 */
/* td286: seg098 */
/* td286 bc30: seg102 */
/* opts: -mm -O -d -Y -Z */
/* tdw bc30: seg038_0000 */
/* td bc30: seg038 */
/* RUN.C: runs the program in all ways that there are, from one instruction to "until something happens", and decides
   what to do when it stops. programStopped() is where SWITCH.C comes to each time: often it only goes on again, because
   what the user has asked for is not done. The debugger's stack begins anew at each stop, so goOn() does not return.

   A line is run by LINESCAN.ASM's points. If there are too many for it, the line is run by single instructions */
#include <dos.h>
#if defined(BC30) && !defined(TD286)
#include "PROGRAM.H"			/* match: first, for the order of the variables */
#ifdef TDW
extern char wordsKept;			/* RUN.H */
#include "LINESCAN.H"
#include "HISTORY.H"
#endif
#endif
#include "VECTORS.H"			/* match: before PROGRAM.H, for the order of two variables of TD286.EXE 3.0 */
#include "LINESCAN.H"
#include "WINDOWS.H"
#include "BREAKS.H"
#include "PROGRAM.H"
#include "LOADPROG.H"
#include "COMMANDS.H"
#include "ASK.H"
#include "TASKS.H"
#include "KEYLOG.H"
#include "RUN.H"
#include "LOGWIN.H"
#include "EXPR.H"
#include "DISASM.H"
#include "HISTORY.H"
#include "OVERLAYS.H"
#include "PASUNITS.H"
#include "REMOTE.H"
#include "MSGWIN.H"
#include "HWBREAK.H"
#include "BREAKWIN.H"
#include "WATCHES.H"
#include "INSPECT.H"
#include "CLASSWIN.H"
#include "CPUWIN.H"
#include "MODWIN.H"
#include "STACKWIN.H"
#include "HISTWIN.H"
#include "CONFIG.H"
#include "TOOLS.H"
#include "TEXTS.H"
#ifdef TDW
#include "WINAPI.H"
#include "WINSELF.H"
#endif

#ifdef TD286
#include "PROTECT.H"
/* TD286.EXE does not debug programs for Windows, and does not save the coprocessor's state around the program here. The
   program's vectors are with the part in real mode */
#define isWindows()		0
#define mayLeaveWindows()	1
#define saveFpu()
#define restoreFpu()
#define programVector		vectorOfProgram
#endif

#ifdef TD286
/* names of this source alone that have to fit another order of the variables there */
#define tenthsDigits typedDelayText
#define runToUnfinished unfinishedAgain
#define scannedMap pointsScannedMap
#define pointKind kindPoint
#define jumpBack returnBack
#define callingAt callingCall
#define stackAfterCall returnAfter
#define currentLineBegin firstCurrent
#define hiddenByte hiddenReplaced
#define scanStart scanFromStart
#define delayStartTicks startTimeBegan
#endif

/* ---- instructions */
#define I_RETF		0xCB
#define I_INT		0xCD
#define I_PUSHF		0x9C
#define I_CALL_FAR	0x9A
#define I_CALL		0xE8
#define I_GROUP		0xFF		/* calls and jumps through memory, and others */
#define MR_OPERATION	0x38		/* the parts of its second byte */
#define MR_CALL		0x10
#define MR_CALL_FAR	0x18
#define MR_MODE		0xC0
#define MR_BYTE		0x40		/* a displacement of one byte follows */
#define MR_WORD		0x80
#define MR_OPERAND	7
#define MR_DIRECT	6		/* in MR_OPERAND, with the mode 0: an address of a word follows */
#define EMULATOR_FIRST	0x34		/* interrupts of the 8087 emulator */
#define EMULATOR_LAST	0x3D
#define EMULATOR_VECTORS 0x3F		/* the last one that is kept */
#define VECTORS_OF_EMULATOR (EMULATOR_VECTORS - EMULATOR_FIRST + 1)
#define EMULATOR_MARK	0x87756D65L	/* "em", and 75h 87h: at the start of the emulator's data */
#define I_IRET		0xCF

#define DOS		0x21
#define DOS_SET_PSP	0x50
#define DOS_GET_PSP	0x51
#define DOS_EXIT_CODE	0x4D
#define EXIT_RESIDENT	0x300		/* the high byte of the exit code */
#define DOS_GET_DEVICE	0x4400
#define DOS_SET_DEVICE	0x4401
#define NOT_AT_END	0x40

#define TITLE_ADDRESS	BY_VERSION(36, 35)		/* headings: "Enter code address to execute to" */
#define TITLE_ANIMATE	BY_VERSION(37, 36)		/* "Enter animate delay (10ths of sec)" */
#define PROGRAM_ENDED	BY_VERSION(28, 27)		/* messages: "Program already terminated, Reload?" */
#define SYNTAX_ERROR	BY_VERSION(63, 60)		/* errors */
#define HELP_STATUS	BY_VERSION(367, 378)

#define NO_ANIMATION	-1		/* stepDelay */
#define CALL_STACK	512		/* bytes for the debugger, while a function of the program runs for it */

#if defined(BC30) && !defined(TD286)
/* variables that the headers declare, in the order that PROGRAM.H gives them */
char resumeManner;
struct regs regsOfDebuggee, registersWere;
sourcePlace programPlace, nextLinePlace;
address lineAfter, programAt;
char reloadingPart;
char stoppedAt[STOPPED_AT - 1];	/* bug (read, not run): stateText() puts a 0 behind the last byte when the state has no text.
				   That byte is reloadingPart */
char messageShown;
unsigned ourPsp, pspNow, programPsp;
int savedStackPointer;

/* and those of this source */
static char lineFoundAlready;			/* programPlace is up to date */
static long delayStartTicks;			/* ticks() when the program stopped */
static address gotoAddress;
static char runToUnfinished;		/* gotoAddress has to get the temporary breakpoint again */
static breakCondition *namedTest;	/* the first condition of the rule that stops the program, or 0: stoppedAt names it */
static breakpoint *which;		/* the breakpoint that stops it */
static address callingAt;			/* the function that callProgram() runs; it returns to here, too */
static char hiddenByte;			/* what INT 3 has replaced at callingAt */
static unsigned stackAfterCall;			/* when this is SP again, the function has returned */
static taskState jumpBack;
static char typeOfStop;			/* what the temporary breakpoint of BREAKS.C is for: UNTIL_ */
char onStopPoint;
static char keptRunMode;
static char evaluating;			/* a breakpoint's expression is being worked out */
static char scannedMap[MAP_WORDS];		/* for startScan() */
static char codeStops[POINT_BYTES];
static address currentLineBegin;			/* where the scan of a line begins */
static unsigned scanStart;		/* offset of the line's first instruction */
static int scannedLength;
static int pointKind;			/* the kind of the point that was reached last */
static address resumeFrom;		/* after a call that is run as a whole and not recorded; segment 0: none */
#ifndef TDW
handler vectorsOfEmulator[VECTORS_OF_EMULATOR];	/* the program's */
#endif
handler fpuHandlerAtStart;
static char tenthsDigits[4];
#else
/* variables that the headers declare */
struct regs regsOfDebuggee;
char messageShown;
handler fpuHandlerAtStart;
#ifdef BC30
struct regs registersWere;
#endif
static char evaluating;			/* a breakpoint's expression is being worked out */
char reloadingPart;
unsigned pspNow;
sourcePlace programPlace;
static char lineFoundAlready;			/* programPlace is up to date */
char onStopPoint;
char stoppedAt[STOPPED_AT - 1];	/* bug (read, not run): stateText() puts a 0 behind the last byte when the state has no text.
				   In TD286.EXE that byte is reloadingPart; in TD.EXE it is padding */
int savedStackPointer;
static char codeStops[POINT_BYTES];
unsigned ourPsp;
address programAt, lineAfter;
static char keptRunMode;
static address resumeFrom;		/* after a call that is run as a whole and not recorded; segment 0: none */
static char typeOfStop;			/* what the temporary breakpoint of BREAKS.C is for: UNTIL_ */
char resumeManner;
sourcePlace nextLinePlace;

/* ---- variables of the program that is debugged, or of the way it runs */
static address currentLineBegin;			/* where the scan of a line begins */
static char runToUnfinished;		/* gotoAddress has to get the temporary breakpoint again */
static long delayStartTicks;			/* ticks() when the program stopped */
static char scannedMap[MAP_WORDS];		/* for startScan() */
static int pointKind;			/* the kind of the point that was reached last */
static unsigned scanStart;		/* offset of the line's first instruction */
static address callingAt;			/* the function that callProgram() runs; it returns to here, too */
static address gotoAddress;
static int scannedLength;
#ifdef BC30
#define which reachedBreak		/* a name for the order of the variables */
static breakpoint *which;		/* the one that stops the program */
static breakCondition *namedTest;	/* and the first condition of its rule, or 0: stoppedAt names it */
#endif
static taskState jumpBack;
static unsigned stackAfterCall;			/* when this is SP again, the function has returned */
static char hiddenByte;			/* what INT 3 has replaced at callingAt */
#if defined(TD286) || defined(BC30)
unsigned programPsp;		/* PROGMEM.C has it in the other programs */
#endif
#ifndef TD286
#ifndef TDW
handler vectorsOfEmulator[VECTORS_OF_EMULATOR];	/* the program's */
#endif
#endif
static char tenthsDigits[4];
#endif

/* ---- data */
char programIsResident = 0;
static char globalText[] = "Global breakpoint %s";
char *stateTexts[] = {			/* by PS_ */
	"No program loaded", "Control Break", traceText, "Breakpoint at %s", "%s", "Loaded", noText, noText, stepText, noText,
	"Interrupt", "Stopped at %s", globalText, "NMI Interrupt", globalText, noText, "Exception %s",
	"Hardware device driver stuck", "Divide by zero"
#ifdef TDW
	, noText, noText, noText, "Window message breakpoint at %s", "Stopped at DLL startup"
#endif
};
char stepDelay = NO_ANIMATION;
char callRuns = 0;
static unsigned char prefixes[] = {	/* for lookUp(): only whether it finds them matters */
	9,
	0xF2, 0, 0xF3, 0, 0xF0, 0, 0x26, 0, 0x36, 0, 0x2E, 0, 0x3E, 0, 0x66, 0, 0x67, 0
};
static list *addresses = 0;		/* what was typed for "Execute to" */
#ifndef TDW
static unsigned char writesMemory[15] = {	/* a bit for each instruction from 88h to 0FFh */
	0x0F, 0, 0, 0x3F, 0x3C, 0, 0, 0xC0
};
#endif
static char animateDelay = 3;		/* in tenths of a second */
/* by resumeManner: 1 when the command, in a program that is loaded again for it, only goes to the start of the source.
   bug (read, not run): RUN_INTO_INTS is 11, behind the end: Alt-F7 after the end of the program */
static char goesToStart[10] = { 0, 0, 1, 1, 1, 1, 0, 0, 0, 1 };

/* the steps are kept: for "Back trace" */
#ifdef BC30
#define HAS_HISTORY	(historyExists != 0 && recordAll != 0)
#else
#define HAS_HISTORY	(historyExists != 0)
#endif

static int near watchLine(void);
static void near goOn(void);
static void near findPlace(void);

/* puts the text for programState, with stoppedAt in it, into TO */
void far pascal stateText(char *to)
{
	stoppedAt[STOPPED_AT - 1 - strlen(stateTexts[programState])] = 0;
	sprintf(to, stateTexts[programState], stoppedAt);
}

/* ---- the program's registers */

/* an INT 3 has run: back to where it is */
static void near backOverBreakpoint(void)
{
#ifndef TDW				/* WINDEBUG.DLL has done that */
	if (linkOpen == 0 || windowsProgram == 0) {
		programCounter.offset--;
		programAt.offset--;
	}
#endif
}

/* the reverse: goes on behind the INT 3 */
static void near passBreakpoint(void)
{
	programCounter.offset++;
	programAt.offset++;
}

/* with the trap flag the program runs only one instruction */
static void near setTrap(void)
{
	regsOfDebuggee.flags.trap = 1;
}

static void near clearTrap(void)
{
	regsOfDebuggee.flags.trap = 0;
}

#if !defined(TDW) && !defined(TD286)
/* the PSP that DOS uses: of the program, or the debugger's own (ourPsp) */
unsigned far getPsp(void)
{
	union REGS r;

	r.h.ah = DOS_GET_PSP;
	intdos(&r, &r);
	return r.x.bx;
}

void far pascal setPsp(unsigned psp)
{
	union REGS r;

	if (!linkOpen) {
		r.h.ah = DOS_SET_PSP;
		r.x.bx = psp;
		intdos(&r, &r);
	}
}

void far pascal switchPsp(unsigned psp)
{
	if (allowPspSwitch != 0)
		setPsp(psp);
}
#endif

/* puts WORD on the program's stack */
static void near pascal push(int word)
{
	address at;

	at.segment = programStack;
	REG16(esp) -= 2;
	at.offset = REG16(esp);
	writeBlock(&word, &at, sizeof(word));
}

/* the program's flags, but with the trap flag off */
static void near pushFlags(void)
{
	clearTrap();
	push(FLAGS16);
}

/* ---- instructions */

/* the length of an instruction that can be run as a whole, behind its prefixes; 0 for others. LOOP is one, but not
   where a line is recorded */
static int near lengthOfWhole(int prefixBytes)
{
	unsigned char c;
	address at;

	at = programCounter;
	at.offset += prefixBytes;
	c = readByte(&at);
	if (c >= 0xA4 && c <= 0xA7 || c >= 0xAA && c <= 0xAF)		/* string instructions */
		return 1;
	if (c >= 0xE0 && c <= 0xE2 && resumeManner != RUN_STEP_SLOWLY)
		return 2;
	if (c == I_CALL)
		return 3;
	if (c == I_CALL_FAR)
		return 5;
	if (c == I_GROUP) {
		unsigned char modeByte;

		at.offset++;
		modeByte = readByte(&at);
		if ((modeByte & MR_OPERATION) == MR_CALL || (modeByte & MR_OPERATION) == MR_CALL_FAR) {
			unsigned char mode = modeByte & MR_MODE;

			if (!mode)
				return (modeByte & MR_OPERAND) == MR_DIRECT ? 4 : 2;
			if (mode == MR_BYTE)
				return 3;
			if (mode == MR_WORD)
				return 4;
			return 2;
		}
	}
	return 0;
}

/* 1 when a prefix is at AT */
static int near pascal isPrefix(address *at)
{
	return lookUp(prefixes, readByte(at)) == -1 ? 0 : 1;
}

/* the length, with its prefixes, of an instruction that is run as a whole by "step over", or 0 */
static int near lengthToStepOver(void)
{
#if defined(BC30) && !defined(TD286)
	int length;
	address at;
	int prefixBytes;
#else
	address at;
	int prefixBytes;
	int length;
#endif

	at = programCounter;
	for (prefixBytes = 0; ; prefixBytes++, at.offset++)
		if (!isPrefix(&at))
			return (length = lengthOfWhole(prefixBytes)) != 0 ? length + prefixBytes : 0;
}

/* 1 when the program is run by lines of the source, not by instructions */
int far runsByLines(void)
{
	return resumeManner >= RUN_TRACE_LINE && resumeManner <= RUN_CHECK_LINES;
}

#ifndef TD286
/* the library functions of Windows are run as a whole: 1 when the next instruction calls one, and a breakpoint waits behind it */
static int near stepOverLibrary(void)
{
	address at;
	int c;

	if (isWindows()) {
		c = (unsigned char)readByte(&programCounter);
		at = programCounter;
		if ((resumeManner == RUN_TRACE_SLOWLY || resumeManner == RUN_CHECK) && (c == I_CALL_FAR || c == I_GROUP)
		 && followCall(&at) && !isLoadedSegment(at.segment)) {
			int length = lengthToStepOver();
			address after;

			after = programAt;
			after.offset += length;
			typeOfStop = UNTIL_CALL;
			setTemporary(&after);
			if (!onStopPoint)
				clearTrap();
			return 1;
		}
	}
	return 0;
}
#endif

/* as if the program had stopped: with a new stack */
static void far stopHere(void)
{
	_SP = savedStackPointer;
	_BP = 0;
	programStopped();
}

/* the temporary breakpoint still waits for a call or an interrupt to return */
static int far waitsForReturn(void)
{
	return (typeOfStop == UNTIL_CALL || typeOfStop == UNTIL_INT) && temporaryBreakpoint()->ISWAITING != 0;
}

/* goes on with the program in the way of resumeManner. An interrupt instruction is not run with the trap flag set, because
   the processor would clear that: it is imitated, or run as a whole */
static void near goOn(void)
{
	if (resumeManner == RUN_STEP || resumeManner == RUN_STEP_SLOWLY && !waitsForReturn()) {
		int length;

		if ((length = lengthToStepOver()) != 0) {
			address after;

			after = programAt;
			after.offset += length;
			typeOfStop = UNTIL_CALL;
			setTemporary(&after);
			if (!onStopPoint)
				clearTrap();
		} else {
			onStopPoint = 0;
			setTrap();
		}
	}
	if (regsOfDebuggee.flags.trap) {
		unsigned char c;
		address at;
		char isInt, isReturn;

		isInt = (c = readByte(&programCounter)) == I_INT;
		isReturn = 0;
		/* bug (read, not run): with RUN_INTO_INTS the handler's address stays on the stack, where RETF would have taken it, and
		   the handler's IRET returns to it. And NUMBER, below, has no value when no interrupt has this address */
		if (c == I_RETF) {			/* used as a call of an interrupt: its address and flags are on the stack */
			isReturn = 1;
			at.segment = programStack;
			at.offset = REG16(esp) + 2;
			isInt = (unsigned)readWord(&at) < pspNow;
		}
		if (withOverlays != 0 && readWord(&programCounter) == overlayInstruction) {
			if (HAS_HISTORY)
				clearHistory(0);
			clearTrap();
		} else if (isInt != 0) {
			address target;
			unsigned char number;

			target = programCounter;
			if (isReturn != 0) {		/* which interrupt has this address? */
				int i;
				address entry, table;

				table.segment = 0;
				table.offset = 0;
				at.offset -= 2;
				readBlock(&at, &at, 4);
				for (i = 0; i < 256; i++, table.offset += 4) {
					readBlock(&entry, &table, sizeof(entry));
					if (memcmp(&entry, &at, 4) == 0) {
						number = i;
						break;
					}
				}
			} else {
				target.offset++;
				number = readByte(&target);
			}
			/* bug (read, not run): no number is both below EMULATOR_FIRST and above EMULATOR_LAST: with a
			   breakpoint here an interrupt is never imitated */
			if (!isWindows() && (resumeManner == RUN_INTO_INTS
			 || onStopPoint != 0 && number < EMULATOR_FIRST && number > EMULATOR_LAST)) {
				address here;

				here = programCounter;
				if (HAS_HISTORY)
					saveStep();
				if (!isReturn) {
					here.offset += 2;
					pushFlags();
					push(here.segment);
					push(here.offset);
				}
				if (linkOpen != 0) {
					address vector;

					vector.segment = 0;
					vector.offset = number * 4;
					readBlock(&programCounter, &vector, 4);
				} else
#ifdef TDW
					regsOfDebuggee.flags.interrupts = 0;
#else
					*(handler *)&programCounter = programVector(number);
				regsOfDebuggee.flags.interrupts = 0;
#endif
				goto imitated;
			}
			onStopPoint = 0;
			if (typeOfStop == UNTIL_ADDRESS && temporaryBreakpoint()->ISWAITING != 0)
				runToUnfinished = 1;
			target.offset = programCounter.offset + disassemble(&programCounter, 0, 0);
			typeOfStop = UNTIL_INT;
			setTemporary(resumeFrom.segment == 0 ? &target : &resumeFrom);
			resumeFrom.segment = 0;
			if (HAS_HISTORY)
				clearHistory(0);
			clearTrap();
		} else if (c == I_PUSHF && !isWindows()) {	/* the trap flag must not be in what it pushes */
			if (HAS_HISTORY)
				saveStep();
			pushFlags();
			programCounter.offset++;
			programAt.offset++;
			programState = PS_STEP;
			stopHere();
		} else if (c == INT3) {
			programCounter.offset++;
			programAt.offset++;
imitated:
			programState = PS_STEP;
			stopHere();
		}
#ifndef TD286
		else if (stepOverLibrary())
			;
#endif
#ifdef TDW
		/* a far call to code with more rights: what it changes is not recorded */
#ifdef BC30
		else if (historyExists != 0 && c == I_CALL_FAR &&
#else
		else if (HAS_HISTORY && c == I_CALL_FAR &&
#endif
		  (wordAt(programCs, REG16(ip) + 3) & 3) == 0)
			clearHistory(0);
#endif
	}
	if (HAS_HISTORY) {
		if (regsOfDebuggee.flags.trap) {
			saveStep();
			if (resumeFrom.segment == 0) {
				address at;
				int length;

				at = programCounter;
				if ((length = followCall(&at)) != 0) {
					codeToStubSegment(&at);
					if (PLACE_OF(&at, &programPlace) == 0) {
						resumeFrom = programAt;
						resumeFrom.offset += length;
					}
				}
			}
		} else
			clearHistory(0);
	}
	if (!runsByLines() || screenSwapping == SWAP_ALWAYS)
		giveScreenIfNeeded();
	callTarget();
}

/* puts the points into the line where the program stands. 0 when it has to be run by instructions */
static int near watchLine(void)
{
	int hasNext;

	if (resumeManner != RUN_TO_SOURCE) {
		currentLineBegin = programAt;
		hasNext = rangeForLineAddress(&currentLineBegin, &scanStart, &scannedLength);
		if (scannedLength != 0) {
			startScan(scannedMap, MAP_WORDS, (scanPoint *)codeStops, POINT_BYTES);
			startsPassed = scanStart != currentLineBegin.offset;
			if (scanLine(currentLineBegin.segment, currentLineBegin.offset, scanStart, scannedLength, resumeManner)) {
				if (hasNext)
					addExit(currentLineBegin.segment, scanStart + scannedLength);
				if (!programShown)
					hideMouse();
				return 1;
			}
			if (resumeManner == RUN_STEP_LINE)
				resumeManner = RUN_STEP;
			else {
				if (resumeManner == RUN_CHECK_LINES)
					resumeManner = RUN_CHECK;
				else
					resumeManner = RUN_TRACE;
				setTrap();
			}
#if !defined(TDW) || !defined(BC30)
		} else if (dosDepth()) {
			clearTrap();
			resumeManner = RUN_FREELY;
#endif
		} else {
			keptRunMode = resumeManner;
			resumeManner = RUN_TO_SOURCE;
			setTrap();
		}
	}
	return 0;
}

/* a step is one instruction, and not a line: in the CPU window, or without source */
static int near stepsInstructions(void)
{
	return frontWindow->kind == W_CPU || !findKind(W_MODULE) && findKind(W_CPU) || programPlace.line == 0;
}

/* as if the program had run into the INT 3 where it stands */
static void near breakpointHit(void)
{
#ifndef TDW
	passBreakpoint();
#endif
	programState = PS_BREAKPOINT;
	stopHere();
}

/* 1 when a breakpoint, also the temporary one, is where the program stands */
static int near isAtBreakpoint(void)
{
#ifdef TD286
	return breakpointAt(&programAt) || isTemporary(&programAt);
#else
	return breakpointAt(&programAt) || isMessageBreak(&programAt) || isTemporary(&programAt);
#endif
}

/* ---- the commands */

/* runs the program in the way of resumeManner */
static void near go(void)
{
	char isInt3;
	window *w;

#ifdef TDW
	hidePointer();
#endif
	resumeFrom.segment = onStopPoint = 0;
	if (programCanRun() || mayRun()) {
		w = frontWindow;
#ifdef BC30
		registersWere = regsOfDebuggee;
#endif
		if (reloadingPart == RELOAD_AND_RUN) {
			clearTrap();
			reloadingPart = RELOAD_TO_START;
			runToStart();
			reloadingPart = RELOAD_TO_ENTRY;
		} else {
			if (resumeManner == RUN_FREELY && needsStepping() && !reloadingPart)
				if ((resumeManner = stepsInstructions() ? RUN_CHECK : RUN_CHECK_LINES) == RUN_CHECK)
					setTrap();
			if (w->kind == W_MODULE)
				leaveModuleWindow(w);
			programState = PS_RUNNING;
			if (startingUp == 0 && reloadingPart == 0)
				setState(STATE_RUNNING);
			if (isAtBreakpoint()) {
				if (!reloadingPart) {
					if (!regsOfDebuggee.flags.trap) {
						setTrap();
						onStopPoint = 1;
					}
				} else
					breakpointHit();
			}
			if (runsByLines()) {
				isInt3 = (unsigned char)readByte(&programCounter) == INT3;
				if (watchLine()) {
					if (isInt3 != 0)
						passBreakpoint();
					else if (onStopPoint != 0 && findScanPoint(programAt.segment, programAt.offset) != -1)
						onStopPoint = 0;
					if (!onStopPoint)
						clearTrap();
				}
			}
			restoreFpu();
			goOn();
		}
	}
}

/* runs until the function that is active returns to its caller */
void far runToReturn(void)
{
	activation *caller;
	pairs *calls;
	address at;

	calls = callList();
	caller = secondOf(calls, 2);
	if (caller) {
		at.segment = caller->at.segment;
		at.offset = caller->at.offset;
		typeOfStop = UNTIL_RETURN;
		setTemporary(&at);
		runProgram();
	} else
		shortBeep();
}

/* runs until the program comes to A, if a breakpoint can be there */
void far pascal runToAddress(address *a)
{
	if (canBreakAt(a)) {
		typeOfStop = UNTIL_ADDRESS;
		gotoAddress = *a;
		setTemporary(a);
		runProgram();
	}
}

/* asks where to run to. Gives the text of an address, or 0.
   bug (read, not run): executeTo(), which calls this, never gives the memory of the text back */
char * far askRunAddress(void)
{
	char *answer, *proposal;

	if (!programCanRun()) {
		if (!mayRun())
			return 0;
		updateScreen(1);
	}
#ifdef BC30
	answer = editWithHistory(&headings[TITLE_ADDRESS], &addresses, proposal = wordAtCursor(frontWindow, 1), PASTE_LOCATION);
#else
	answer = editWithHistory(&headings[TITLE_ADDRESS], &addresses, proposal = wordAtCursor(frontWindow, 1));
#endif
	dispose(proposal);
	return answer;
}

/* runs until the program comes to the address TEXT. Comes back only when it could not: 0 when TEXT is no address */
int far runToText(char *text)
{
	address at;
	int found;

	if ((found = evaluateAddress(text, &at, programCs)) != 0)
		runToAddress(&at);
	forgetCursorPlace();
	return found;
}

/* the same for the address at the cursor of a Module or CPU window */
int far runToCursor(void)
{
	address at;

	if (frontWindow != 0 && (frontWindow->kind == W_MODULE || frontWindow->kind == W_CPU) && scopeOfNames(&at))
		runToAddress(&at);
	shortBeep();				/* runToAddress() has not returned, if it could run the program */
	return 0;
}

/* runs the program freely; an INT 3 of its own, where it stands, is left out */
void far runProgram(void)
{
	resumeManner = RUN_FREELY;
	clearTrap();
	if ((unsigned char)readByte(&programCounter) == INT3) {
		programAt.offset++;
		programCounter.offset++;
	}
	go();
}

#define DOS_SEGMENTS	0x500		/* below this DOS is taken to be */

/* SEGMENT is the screen's, or DOS's, whose functions may write to the screen */
int far pascal isScreenSegment(unsigned segment)
{
	return segment >= SCREEN_MEMORY && segment < SCREEN_MEMORY_END || segment < DOS_SEGMENTS;
}

/* the next instruction may write to the screen, by its segments */
int far writesToScreen(void)
{
#ifdef TDW
	return 0;
#else
	unsigned char c;
	address at;

	at = programCounter;
	while (isPrefix(&at))
		at.offset++;
	c = readByte(&at);
	if (c >= 0x88 && (isScreenSegment(regsOfDebuggee.ds) || isScreenSegment(regsOfDebuggee.es))) {
		c -= 0x88;
		return writesMemory[c >> 3] & 1 << (c & 7);
	}
	return 0;
#endif
}

/* "Step over": one instruction or line, with the calls in it as a whole */
void far stepOver(void)
{
	if (mayLeaveWindows()) {
		resumeManner = stepsInstructions() ? RUN_STEP : recordAll != 0 ? RUN_STEP_SLOWLY : RUN_STEP_LINE;
		go();
	}
}

/* the first step of "Animate"; programStopped() does the others */
void far animateStep(void)
{
	updateHints();
	traceInto();
}

/* there is a program that can run in this mode, or the user lets it be loaded again */
int far canRun(char mode)
{
	char kept = resumeManner;
	int can = 0;

	resumeManner = mode;
	if (programCanRun() || mayRun())
		can = 1;
	resumeManner = kept;
	return can;
}

/* asks how long to wait between the steps of "Animate". 1 when they can begin; stepDelay is set then */
int far askAnimate(void)
{
	int can = 0;
	char *text;
	int tenths;

	sprintf(tenthsDigits, "%d", animateDelay);
	text = askLine(&headings[TITLE_ANIMATE], tenthsDigits);
	if (text) {
#if defined(BC30) && !defined(TD286)
		tenths = numberOf(text);
		if (tenths >= 0) {
#else
		if ((tenths = numberOf(text)) >= 0) {
#endif
			/* bug (read, not run): it is a char, and only a negative one is cut: 150 tenths become 14 ticks */
			stepDelay = tenths * 18 / 10;
			if (stepDelay < 0)
				stepDelay = 127;
			animateDelay = tenths;
			can = canRun(RUN_TRACE);
		} else
			showMessage(&errors[SYNTAX_ERROR]);
		dispose(text);
	}
	return can;
}

/* the same for two of the modes */
int far canRunFreely(void)
{
	return canRun(RUN_FREELY);
}

int far canStep(void)
{
	return canRun(RUN_TRACE);
}

/* "Trace into": one instruction or line, and into a function that is called */
void far traceInto(void)
{
	if (mayLeaveWindows()) {
		resumeManner = stepsInstructions() ? RUN_TRACE : recordAll != 0 ? RUN_TRACE_SLOWLY : RUN_TRACE_LINE;
		if (resumeManner != RUN_TRACE_LINE)
			setTrap();
		go();
	}
}

/* one instruction, and into an interrupt, too */
void far traceIntoInts(void)
{
	resumeManner = RUN_INTO_INTS;
	setTrap();
	go();
}

/* ---- breakpoints with conditions */

/* these two go round the evaluation of an expression, as that can call functions of the program */
static void near beforeEvaluating(void)
{
	evaluating = 1;
	saveFpu();
	if (runsByLines())
		dropScanPoints();
}

static void near afterEvaluating(void)
{
	evaluating = 0;
	if (runsByLines())
		watchLine();
	restoreFpu();
}

#ifdef BC30
/* does an action of a rule. 0 for the one that stops the program */
int far doAction(breakAction *a)
{
	char goesOn = 1;

	switch (a->kind) {
	case BA_BREAK:
		goesOn = 0;
		break;
	case BA_EXECUTE:
		beforeEvaluating();
		testIsTrue(a->what.code, a->what.steps, a->what.types, a->what.typeCount);
		afterEvaluating();
		break;
	case BA_ENABLE:
		enableGroup(a->group);
		break;
	case BA_DISABLE:
		disableGroup(a->group);
		break;
	case BA_LOG:
		beforeEvaluating();
		logAction(which, a);
		afterEvaluating();
	}
	return goesOn;
}

/* the conditions of the rule hold: counts, and does the actions when it is time. 1 when the program is to stop */
static int near doRule(breakRule *r)
{
	if (r->passCount > 1) {
		r->passCount--;
		return 0;
	}
	if (listCount(r->actions) == 0)
		return 1;
	return !forEach(r->actions, (visitor)doAction, 0);
}

int far conditionHolds(breakCondition *c)
{
	char holds = 0;
	int i;

	switch (c->kind) {
	default:
		break;
	case BC_ALWAYS:
	case BC_HARDWARE:
		holds = 1;
		break;
	case BC_CHANGED:
		if (c->when.memory.where > BW_MEMORY) {
			char *now;

			if (c->when.memory.at.segment == -1)
				now = (char *)&regsOfDebuggee + registerPlaces[c->when.memory.at.offset + 2];
			else
				now = (char *)c->when.memory.at.offset;
			if (c->when.memory.where > BW_REGISTER) {
				address at;

				scopeAddress(&at, c->when.memory.where - 2);
				if (scopeOfAddress(&at) != scopeOfAddress(&programAt))
					break;
			}
			if (memcmp(now, c->when.memory.contents, c->when.memory.size)) {
				holds = 1;
				statusToShow = 1;
			}
		} else {
			if (c->when.memory.at.segment >= SCREEN_MEMORY && c->when.memory.at.segment < SCREEN_MEMORY_END)
				saveProgramScreen();
			for (i = 0; i < c->when.memory.size; i++)
				if (byteAt(c->when.memory.at.segment, c->when.memory.at.offset + i) != c->when.memory.contents[i]) {
					holds = 1;
					statusToShow = 1;
					break;
				}
		}
		if (holds != 0)
			keepContents(c);
		break;
	case BC_TRUE:
		beforeEvaluating();
		if ((holds = testIsTrue(c->when.test.code, c->when.test.steps, c->when.test.types, c->when.test.typeCount)) != 0)
			statusToShow = 1;
		afterEvaluating();
	}
	return holds;
}

/* 0 when the rule stops the program */
int far tryRule(breakRule *r)
{
	int stops = 0;

	if (forEach(r->conditions, (visitor)conditionHolds, 0)) {
		stops = doRule(r);
		if (programState == PS_ENDED)
			stops = 1;
		else if (!stops)
			statusToShow = 0;
		else {
			namedTest = listItem(r->conditions, 1);
			programState = PS_BREAKPOINT;
		}
		if (!stops)
			temporaryBreakpoint()->group = wordsKept;
	}
	return !stops;
}

/* does what a breakpoint has to do when the program is there. 1 when the program is to stop: a rule says so, or there is none */
static int near tryBreakpoint(breakpoint *b)
{
	if (listCount(b->rules) == 0)
		return 1;
	return !forEach(b->rules, (visitor)tryRule, 0);
}
#else
/* does what a breakpoint has to do when the program is there. 1 when the program is to stop */
static int near tryBreakpoint(breakpoint *b)
{
	char happened = 0;
	char stops = 0;
	int i;

	switch (b->condition) {
	case BC_ALWAYS:
	case BC_HARDWARE:
		happened = 1;
		break;
	case BC_CHANGED:
		if (b->when.memory.where > BW_MEMORY) {
			if (b->when.memory.where > BW_REGISTER) {
				address at;

				scopeAddress(&at, b->when.memory.where - 2);
				if (scopeOfAddress(&at) != scopeOfAddress(&programAt))
					break;
			}
			if (memcmp((void *)b->when.memory.at.offset, b->when.memory.contents, b->when.memory.size)) {
				happened = 1;
				statusToShow = 1;
			}
		} else {
			if (b->when.memory.at.segment >= SCREEN_MEMORY && b->when.memory.at.segment < SCREEN_MEMORY_END)
				saveProgramScreen();
			for (i = 0; i < b->when.memory.size; i++)
				if (byteAt(b->when.memory.at.segment, b->when.memory.at.offset + i) != b->when.memory.contents[i]) {
					happened = 1;
					statusToShow = 1;
					break;
				}
		}
		if (happened != 0)
			keepContents(b);
		break;
	case BC_TRUE:
		beforeEvaluating();
		if ((happened = testIsTrue(b->when.test.code, b->when.test.steps, b->when.test.types, b->when.test.typeCount)) != 0)
			statusToShow = 1;
		afterEvaluating();
	}
	if (happened != 0) {
		if (b->passCount > 1)
			b->passCount--;
		else
			switch (b->actionKind) {
			case BA_BREAK:
				stops = 1;
				break;
			case BA_EXECUTE:
				beforeEvaluating();
				testIsTrue(b->action.code, b->action.steps, b->action.types, b->action.typeCount);
				afterEvaluating();
				break;
			case BA_LOG:
				beforeEvaluating();
				logAction(b);
				afterEvaluating();
			}
	}
	if (programState == PS_ENDED)
		stops = 1;
	else if (!stops)
		statusToShow = 0;
	else
		programState = PS_BREAKPOINT;
	if (!stops)
		temporaryBreakpoint()->passCount = wordsKept;
	return stops;
}
#endif

/* the breakpoints that are looked at everywhere. *WHICH becomes the one that stops the program */
static int near pascal tryGlobals(breakpoint **which)
{
	char stops = 0;
	breakpoint *b;
	int n = 1;

	while ((b = breakpointNumbered(n++)) != 0 && b->isGlobal != 0)
		if (!b->disabled && b->u.hardware == NO_HARDWARE && (stops = tryBreakpoint(b)) != 0) {
			*which = b;
			if (programState != PS_ENDED)
				programState = PS_GLOBAL;
			break;
		}
	return stops;
}

/* goes on as STEPDONE.C has said. Returns only when a line is done: -1, or, when the program runs freely, whether there is
   a breakpoint here */
static int near pascal decide(int how, breakpoint **which)
{
	switch (how) {
	case GO_STOP:
#if defined(BC30) && !defined(TD286)
		if (resumeManner == RUN_CHECK_LINES && !tryGlobals(which))
			return isAtBreakpoint();
		_AX = -1;		/* match: `return -1' jumps to the other jump */
		return;
#else
		if (resumeManner == RUN_CHECK_LINES && !tryGlobals(which))
			_AX = isAtBreakpoint();
		else
			_AX = -1;
		return;			/* match: with the value in a return statement the second jump is another one */
#endif
	case GO_NEXT_LINE:
		watchLine();
		break;
	case GO_STEP:
		setTrap();
		break;
	case GO_RUN:
		callTarget();
		break;
	case GO_SCAN:
		currentLineBegin = programAt;
		scanLine(currentLineBegin.segment, currentLineBegin.offset, scanStart, scannedLength, resumeManner);
#if defined(BC30) && !defined(TD286)
		break;
	case GO_ON:
		break;
#endif
	}
	goOn();
}

/* ---- the program has stopped */

/* the program has ended: puts its exit code into stoppedAt, and finds out whether it stays resident */
static void near programHasEnded(void)
{
	int file;
	char *text;
	union REGS r;
	int code;

	for (file = 0; file < 5; file++) {	/* its standard files: "not at the end" again, after a Ctrl-Z */
		_AX = DOS_GET_DEVICE;
		_BX = file;
		_CX = 0;
		geninterrupt(DOS);
		_AX = DOS_SET_DEVICE;
		_BX = file;
		_CX = 0;
		_DX |= NOT_AT_END;
		_DH ^= _DH;		/* match: _DH = 0 gives a MOV */
		geninterrupt(DOS);
	}
	r.h.ah = DOS_EXIT_CODE;
	intdos(&r, &r);
#if defined(TD286) || defined(TDW) && !defined(BC30)
	code = codeAtExit;
#elif defined(TDW)
	/* bug (read, not run): there is no codeAtExit here any more, and DOS is asked in the debugger's name */
	code = r.x.ax;
#else
	code = linkOpen != 0 ? codeAtExit : r.x.ax;
#endif
	text = "Terminated, exit code %d";
	programIsResident = (code & 0xFF00) == EXIT_RESIDENT;
	if (programIsResident) {
		code &= 0xFF;
		text = "Resident, exit code %d";
	}
	sprintf(stoppedAt, text, code);
	statusToShow = 1;
	if (HAS_HISTORY)
		clearHistory(0);
}

/* brings all windows up to date, and shows the place in a Module window or the CPU window */
void far showWhereStopped(void)
{
	window *cpu;
	int shown;

	reopenFiles();
	redraw = 1;
	refreshStackWindows();
	refreshVariables();
	refreshTheHierarchy();
	changedKind(W_BREAKPOINTS);
	programChanged();
	if (programPlace.line != 0)
		switchToModule(programPlace.module);
	if (!startStage) {
		updateArrowsIn(&programPlace);
#ifdef BC30
		if (!hasFpu() && (cpu = findKind(W_COPROCESSOR)) != 0) {	/* the program may be on another machine now (inferred) */
			bringToFront(cpu);
			closeCurrent();
			forgetClosed();
		}
#endif
		if (!findKind(W_CPU) && (!findKind(W_MODULE) || programPlace.line <= 0) && programState != PS_ENDED) {
			if (programPlace.line > 0)
				buildModuleWindow(0, &programPlace, 0);
			else
				revealCpuWindow();
		} else {
			shown = findPlaceInModule(&programPlace, 0);
			if (programState != PS_ENDED) {
				cpu = findKind(W_CPU);
				if (!shown && !cpu || programPlace.line <= 0 && frontWindow->kind == W_MODULE)
					revealCpuWindow();
#ifdef BC30
				else if (cpu && !(cpu->flags & WF_ICON))
#else
				else if (cpu)
#endif
					displayProgramInCpu(cpu);
			}
		}
	} else {
		startStage = 0;
		if (!reloadingPart)
			showBreakpoints();
		if (isWindows() && findKind(W_CPU))
			revealCpuWindow();
	}
	updateHistoryCounts();
#ifdef BC30
	if (frontWindow != 0)
#else
	if (frontWindow != 0 && !(frontWindow->flags & WF_CHANGED))
#endif
		tellPane(PS_ENTER);
}

/* SWITCH.C comes here with the debugger's stack, and why is in programState. This returns to where the command came from
   when the user is to see the stop; otherwise goOn() has run the program again */
void far programStopped(void)
{
	address at;
#ifndef BC30
	breakpoint *which;
#endif
	int isInt3 = 0;				/* the program has come to an INT 3 */
	int how;
	int n;

	if (programState == PS_ENDED) {
#if defined(TDW) || defined(TD286)
		suspendFiles();
#else
		if (!allowPspSwitch) {
			setPsp(ourPsp);
			suspendFiles();
		}
#endif
		if (!isWindows())
			programCounter.segment = programCounter.offset = 0;
	}
	programAt = programCounter;
	if (callRuns > 0) {			/* a function that callProgram() has called */
		writeByte(&callingAt, hiddenByte);
		if (REG16(esp) >= stackAfterCall || programState != PS_STEP && programState != PS_BREAKPOINT) {
			callRuns = 0;
			jumpFrame(&jumpBack, 1);
		}
		if (programState == PS_STEP) {
			clearTrap();
			writeByte(&callingAt, INT3);
		} else {			/* the function has called itself, or returned */
			backOverBreakpoint();
			setTrap();
		}
		callTarget();
	}
	lineFoundAlready = 0;
	how = -1;
	which = 0;
	if (programState != PS_BREAKPOINT)
		codeToStubSegment(&programAt);
	if (stepDelay != NO_ANIMATION)
		delayStartTicks = ticks();
	staleStack = 1;
	if (isWindows())
		loadSymbolsFor(programCs);
	if (programState == PS_STEP) {
#if defined(TDW) && defined(BC30)
		int number;			/* the processor stops behind the instruction that has touched the memory */

		if ((number = hardwareBreakReached()) != 0) {
			if (!tryBreakpoint(which = breakpointNumbered(breakpointOfHardware(number))))
				goOn();
			else
				programState = PS_HARDWARE;
		}
#endif
stepped:
		if (onStopPoint != 0) {	/* the instruction at the breakpoint is done: the run can begin */
			onStopPoint = 0;
			if (isAtBreakpoint()) {
				if (resumeManner != RUN_TRACE && resumeManner != RUN_INTO_INTS)
					breakpointHit();
			} else {
				if (resumeManner == RUN_FREELY || runsByLines() || waitsForReturn())
					clearTrap();
				else
					setTrap();
				if (!runsByLines() || screenSwapping == SWAP_ALWAYS)
					giveScreenIfNeeded();
				if (HAS_HISTORY && !regsOfDebuggee.flags.trap)
					clearHistory(0);
				callTarget();
			}
		} else if (runsByLines()) {
			clearTrap();
			how = decide(pointPassed(pointKind), &which);
		} else
			switch (resumeManner) {
			case RUN_TRACE:
			case RUN_TRACE_SLOWLY:
			case RUN_INTO_INTS:
				programState = PS_STEP;
				break;
			case RUN_STEP:
			case RUN_STEP_SLOWLY:
				programState = PS_LINE;
				break;
			case RUN_CHECK:
				if (tryGlobals(&which))
					break;
#ifdef BC30
				if (isInt3 == 0 && isAtBreakpoint())
#else
				if (isInt3 == 0 && ((unsigned char)readByte(&programCounter) == INT3 || isTemporary(&programAt)))
#endif
					breakpointHit();
				setTrap();
				goto runOn;
			case RUN_TO_SOURCE:
				if (!lineFoundAlready) {
					findPlace();
					lineFoundAlready = 1;
				}
				if (programPlace.line <= 0) {
#if defined(TDW) && defined(BC30)
					setTrap();
#else
					if (!dosDepth())
						setTrap();
					else {
						clearTrap();
						resumeManner = RUN_FREELY;
					}
#endif
					goOn();
				}
				if ((resumeManner = keptRunMode) == RUN_CHECK_LINES) {
					clearTrap();
					how = decide(GO_STOP, &which);
				}
				break;
			}
	} else if (programState == PS_BREAKPOINT || programState == PS_GLOBAL) {
		int kept = pointKind;
#ifdef BC30
		namedTest = 0;
#endif
		backOverBreakpoint();
		isInt3 = 1;
		codeToStubSegment(&programAt);
		n = breakpointAt(&programAt);
		if (runsByLines() && (pointKind = findScanPoint(programAt.segment, programAt.offset)) != -1) {
			how = decide(pointReached(pointKind), &which);
			if (resumeManner == RUN_STEP_LINE)
				programState = PS_LINE;
			else if (resumeManner == RUN_TRACE_LINE)
				programState = PS_STEP;
		} else if (n == 0) {
#ifndef TD286
			breakpoint *b;

			if ((b = (breakpoint *)messageArrived()) != 0) {
				if ((int)b < 0) {
#ifdef BC30
					if ((int)b != -2)
						temporaryBreakpoint()->group = wordsKept;
#else
					temporaryBreakpoint()->passCount = wordsKept;
#endif
					setTrap();
					onStopPoint = 1;
					goOn();
				}
				programState = PS_MESSAGE;
				goto decided;
			}
#endif
temporary:
#ifdef BC30
			(which = temporaryBreakpoint())->group = 0;
#else
			which = temporaryBreakpoint();
			which->passCount = 0;
#endif
			programState = PS_ARRIVED;
			if (typeOfStop != UNTIL_ADDRESS) {
				findPlace();
				lineFoundAlready = 1;
				if (typeOfStop == UNTIL_RETURN) {
					if (programPlace.line <= 0) {
						resumeManner = RUN_TRACE_LINE;
						watchLine();
						goOn();
					}
				} else if (typeOfStop == UNTIL_INT || typeOfStop == UNTIL_CALL) {
#if defined(BC30) && !defined(TD286)
					if (resumeManner == RUN_FREELY)
						onStopPoint = 1;
					else
						pointKind = kept;
					goto stepped;
#else
					if (resumeManner == RUN_FREELY) {
						onStopPoint = 1;
						goto stepped;
					}
					pointKind = kept;
					goto stepped;
#endif
				} else if (typeOfStop == UNTIL_OVERLAY) {
					programState = PS_STEP;
					goto stepped;
				}
			}
		}
		if (n != 0) {
			breakpoint *b;
			char stops;

			stops = 0;
#ifdef BC30
			while ((b = breakpointNumbered(n++)) != 0 && compareAddresses(&b->at, &programAt) == 0) {
				which = b;
#ifndef TD286
				stops = tryBreakpoint(b);
				if (!stops)
#else
				if ((stops = tryBreakpoint(b)) == 0)
#endif
					which = 0;
			}
#else
			while ((b = breakpointNumbered(n++)) != 0 && compareAddresses(&b->at, &programAt) == 0)
				if ((stops = tryBreakpoint(b)) != 0)
					which = b;
#endif
			if (!stops && (programState == PS_BREAKPOINT || programState == PS_GLOBAL)) {
				if (compareAddresses(&temporaryBreakpoint()->at, &programAt) == 0) {
					n = 0;
					goto temporary;
				}
				setTrap();
				onStopPoint = 1;
				goOn();
			}
		}
	}
#ifndef TDW
	else if (programState == PS_HARDWARE) {
		if (hardwareIndex == HARDWARE_KEY)
			programState = PS_BREAK_KEY2;
		else if (!tryBreakpoint(which = breakpointNumbered(breakpointOfHardware(hardwareIndex))))
			goOn();
		else
			programState = PS_HARDWARE;
	}
#endif
decided:
	dropScanPoints();
	if (how == 0) {
		watchLine();
runOn:
		if (resumeFrom.segment == programAt.segment && resumeFrom.offset == programAt.offset)
			resumeFrom.segment = 0;
		if (runToUnfinished != 0) {
			typeOfStop = UNTIL_ADDRESS;
			setTemporary(&gotoAddress);
			runToUnfinished = 0;
		}
		goOn();
	} else if (how > 0)
		breakpointHit();
	findPlaceOnce();
	if ((programState == PS_STEP || programState == PS_LINE) && (resumeManner == RUN_TRACE_SLOWLY || resumeManner == RUN_STEP_SLOWLY)
	 && programPlace.line <= 0) {
		if (resumeFrom.segment == programAt.segment && resumeFrom.offset == programAt.offset)
			resumeFrom.segment = 0;
		if (isAtBreakpoint())
			breakpointHit();
		setTrap();
		goOn();
	}
	if (programPlace.line == 0)
		setmem(&programPlace, sizeof(sourcePlace), 0);
	saveFpu();
	takeScreenBack();
	switch (programState) {
	case PS_BREAKPOINT:
	case PS_ARRIVED:
		symbolicAddress(&programAt, stoppedAt, which->nameKind);
#ifdef BC30
		if (namedTest && namedTest->kind == BC_TRUE) {
			sprintf(scratch, " \"%s\" true", namedTest->when.test.text);
#else
		if (which->condition == BC_TRUE) {
			sprintf(scratch, " \"%s\" true", which->when.test.text);
#endif
			strncat(stoppedAt, scratch, STOPPED_AT - 2 - strlen(stoppedAt));
		}
		break;
#ifdef TDW
	case PS_MESSAGE:
		symbolicAddress(&programAt, stoppedAt, NAME_ANY);
		break;
#endif
	case PS_HARDWARE:
	case PS_GLOBAL:
		temporaryBreakpoint()->ISWAITING = 0;
		sprintf(stoppedAt, "%d at ", which->at.offset);
		symbolicAddress(&programAt, stoppedAt + strlen(stoppedAt), NAME_ANY);
		statusToShow = 1;
		break;
	case PS_ENDED:
		programHasEnded();
		break;
	case PS_EXCEPTION:
		sprintf(stoppedAt, "%d, Error code %d", exceptionNumber, errorCode);
		statusToShow = 1;
		break;
	case PS_NMI:
	case PS_DRIVER_STUCK:
	case PS_DIVIDE:
		statusToShow = 1;
	}
	showWhereStopped();
	if (programState == PS_ENDED && whereError(&at))
		showCode(&at, 1);
#ifdef BC30
	if (reloadingPart != 0) {
		registersWere = regsOfDebuggee;
		keepAllContents();
	}
#else
	if (reloadingPart != 0)
		keepAllContents();
#endif
	if (stepDelay != NO_ANIMATION) {
		if (programState == PS_STEP || programState == PS_LINE || reloadingPart != 0) {
			menusOpen = 0;
			reloadingPart = RELOAD_TO_ENTRY;
			redrawOrShow();
			while (ticks() < delayStartTicks + stepDelay)
				;
#ifdef TDW
			if (!ctrlBreakHit && !keyWaits()) {
				showPointer();
				traceInto();
			}
#else
			if (!ctrlBreakHit && !keyWaits())
				traceInto();
#endif
			if (!ctrlBreakHit)
				readKey();
		}
		stepDelay = NO_ANIMATION;
	}
	logStop(&programCounter);
	reloadingPart = RELOAD_TO_ENTRY;
	runToUnfinished = 0;
	if (!startingUp && !linkOpen && !playsBack()) {
		while (biosKey(1))		/* keys that the program has not read */
			biosKey(0);
		dropMouseEvents();
	}
	if (programState != PS_STEP && programState != PS_LINE) {
		char text[80];

		stateText(text);
		recordLine(text);
	}
	typeOfStop = UNTIL_NONE;
#ifdef TDW
	showPointer();
#endif
	mainLoop();
}

/* shows why the program has stopped */
int far showStatus(void)
{
	message status;

	messageShown = 1;
	status.text = stateTexts[programState];
	status.help = HELP_STATUS;
	showWithoutBeep(&status, stoppedAt);
	messageShown = 0;
	return 0;
}

/* runs a function of the program. It returns to its own first instruction: there an INT 3 waits after that has run once,
   and SP shows whether it has returned. HOW: CALL_. With OWNSTACK the debugger gets another stack for that time, and the program its
   screen.
   match: it is an int, but gives no value */
int far pascal callProgram(address *function, int how, int ownStack)
{
	int keptSP = savedStackPointer;
	char *stack;
	int wasShown = programShown;

	callRuns = 1;
	stack = newZeroed(CALL_STACK);
	if (stack) {
		if (ownStack != 0)
			savedStackPointer = (int)(stack + CALL_STACK);
		if (!saveFrame(&jumpBack)) {
			int saveBP = how & CALL_SAVE_BP;
			how &= ~CALL_SAVE_BP;
			stackAfterCall = REG16(esp);
			callingAt = programCounter = *function;
			hiddenByte = readByte(&programCounter);
			if (saveBP != 0)
				push(REG16(ebp));
			if (how) {
				if (how == CALL_FLAGS)
					push(FLAGS16);
				push(programCs);
			}
			push(programCounter.offset);
			setTrap();
			if (wasShown == 0 && ownStack != 0) {
				if (!windowsDrawn)
					updateScreen(menuWindow != 0 || dialogWindow != 0);
				hideMouse();
				showScreen();
				giveScreen();
			}
			restoreFpu();
			callTarget();
		}
		if (programState == PS_ENDED)
			programHasEnded();
		saveFpu();
		if (wasShown == 0 && !evaluating && ownStack != 0)
			takeScreenBack();
		dispose(stack);
		savedStackPointer = keptSP;
	} else
		outOfMemory();
}

/* when the program has ended, asks whether it is to be loaded again. 1 when it was; 0 also, with a message, when there is no program
   to run */
int far mayRun(void)
{
	char stage;			/* RELOAD_TO_ENTRY or RELOAD_AND_RUN */

	if (programState == PS_ENDED) {
		statusToShow = 0;
		if (askQuestion(&messages[PROGRAM_ENDED]) == 1) {
			stage = goesToStart[resumeManner] != 0 || stepDelay != NO_ANIMATION;
			return reloadAndRun(stage);
		}
	} else
		showMessage(&messages[NO_PROGRAM_TO_RUN]);
	return 0;
}

/* ---- the 8087 emulator in the program */

#if !defined(TDW) && !defined(TD286)
/* the vectors that an emulator in the program sets */
void far keepEmulatorVectors(void)
{
	int n;

	for (n = EMULATOR_FIRST; n <= EMULATOR_VECTORS; n++)
		vectorsOfEmulator[n - EMULATOR_FIRST] = vectorOf(n);
}

void far restoreEmulatorVectors(void)
{
	int n;

	if (vectorsOfEmulator[0] != 0)
		for (n = EMULATOR_FIRST; n <= EMULATOR_VECTORS; n++)
			setVector(n, vectorsOfEmulator[n - EMULATOR_FIRST]);
}
#endif

#ifdef TD286
/* TD286.EXE does not look for an emulator in the program */
int far emulatorLoaded(void)
{
	return 0;
}
#else
#ifdef TDW
/* with an 8087 WIN87EM.DLL's registers are of no use */
int far emulatorLoaded(void)
{
	if (_8087 != 0)
		return 0;
	return usesEmulator();
}
#else
/* the word before interrupt 34h's handler has the address of its data, which begin with a mark */
int far emulatorLoaded(void)
{
	location v;
	long mark;
	address data;

	v.pointer = (char far *)vectorOf(EMULATOR_FIRST);
	if (v.pointer != 0 && *(unsigned char far *)v.pointer != I_IRET && v.pointer != (char far *)fpuHandlerAtStart) {
		v.at.offset -= 2;
		data.segment = programStack;
		data.offset = readWord(&v.at);
		readBlock(&mark, &data, sizeof(mark));
		return mark == EMULATOR_MARK;
	}
	return 0;
}
#endif
#endif

/* the program stands at its start, or not far from it: DS is still its PSP */
int far isAtStart(void)
{
	return pspNow == regsOfDebuggee.ds;
}

/* the overlay manager has done something with the overlay whose stub is SEGMENT. KIND: OVERLAY_CALLED, OVERLAY_GONE, or it
   was loaded for a return. OFFSET: where the program goes on in it, or 0FFFFh when it does not go there now */
void far pascal overlayEvent(int kind, unsigned segment, unsigned offset)
{
	int waits = 0;

	if (kind == OVERLAY_GONE) {
		if (runsByLines())
			takePointsFrom(segment);
		liftFrom(segment);
	} else {
		if (offset != 0xFFFF) {
			if (runsByLines()) {
				if (kind != OVERLAY_CALLED)
					putPointsIn(segment);
				waits = waitsForOverlay();
			}
			if (waits != 0 || resumeManner == RUN_TRACE || resumeManner == RUN_CHECK || resumeManner == RUN_TRACE_SLOWLY
			 || resumeManner == RUN_INTO_INTS || resumeManner == RUN_STEP_SLOWLY && temporaryBreakpoint()->ISWAITING == 0) {
				address at;

				liftTemporary();
				at.segment = segment;
				at.offset = offset;
				typeOfStop = UNTIL_OVERLAY;
				setTemporary(&at);
				if (kind == OVERLAY_CALLED)
					plantTemporaryIn(segment);
			}
		}
		if (kind != OVERLAY_CALLED)
			plantIn(segment);
	}
}

/* ---- where the program stands */

/* fills programPlace; the line is 0 in the stub of an overlay */
static void near findPlace(void)
{
	if (withOverlays != 0 && inStub(programCs)) {
		programPlace.line = 0;
		programPlace.module = 0;
	} else
		PLACE_OF(&programAt, &programPlace);
}

/* the same, unless it was done since the program has stopped */
void far findPlaceOnce(void)
{
	if (!lineFoundAlready) {
		if (compareAddresses(&programAt, &lineAfter) == 0 && nextLinePlace.line != 0)
			programPlace = nextLinePlace;
		else
			findPlace();
		lineFoundAlready = 1;
	}
}

/* goes back one instruction or line in the history of execution */
void far stepBack(void)
{
	int steps;
	int byInstruction;

	if (HAS_HISTORY) {
		byInstruction = stepsInstructions();
		steps = byInstruction ? 1 : distanceToSource();
		if (steps > 0) {
			while (steps-- && undoInstruction())
				;
			programAt = programCounter;
			codeToStubSegment(&programAt);
			findPlace();
			staleStack = 1;
			showWhereStopped();
		}
	}
}

#ifdef BC30
int far runsToAddress(void)
{
	return typeOfStop == UNTIL_ADDRESS;
}
#endif
