/* target: seg039 */
/* opts: -mm -O -d -Y -Z */
/* RUN.C: runs the program in all ways that there are, from one instruction to "until something happens", and decides
   what to do when it stops. programStopped() is where SWITCH.C comes to each time: often it only goes on again, because
   what the user has asked for is not done. The debugger's stack begins anew at each stop, so goOn() does not return.

   A line is run by LINESCAN.ASM's points. If there are too many for it, the line is run by single instructions */
#include <dos.h>
#include "B4.H"			/* has TD.H, B1.H and B5.H */
#include "E1.H"
#include "A3.H"
#include "C2.H"
#include "C1.H"

int intdos(union REGS *in, union REGS *out);
int memcmp(void *a, void *b, unsigned n);

/* the overlay manager's setjmp() and longjmp(). UNMANGLE.H has them, too, but does not go with E1.H */
typedef struct {
	int frame, bp, ip, cs, di, ds, si;
} taskState;
int far pascal saveFrame(taskState *state);
void far pascal jumpFrame(taskState *state, int value);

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
#define MR_REGISTER	7
#define EMULATOR_FIRST	0x34		/* interrupts of the 8087 emulator */
#define EMULATOR_LAST	0x3D
#define EMULATOR_VECTORS 0x3F		/* the last one that is kept */

#define DOS_SET_PSP	0x50
#define DOS_GET_PSP	0x51
#define DOS_EXIT_CODE	0x4D
#define EXIT_RESIDENT	0x300		/* the high byte of the exit code */
#define DOS_GET_DEVICE	0x4400
#define DOS_SET_DEVICE	0x4401
#define NOT_AT_END	0x40

#define TITLE_ADDRESS	36		/* headings: "Enter code address to execute to" */
#define TITLE_ANIMATE	37		/* "Enter animate delay (10ths of sec)" */
#define PROGRAM_ENDED	28		/* messages: "Program already terminated, Reload?" */
#define NO_PROGRAM	29		/* "No program loaded" */
#define SYNTAX_ERROR	63		/* errors */
#define HELP_STATUS	0x16F

#define SWAP_ALWAYS	2		/* screenSwapping */
#define STATE_RUNNING	3		/* setState() */
#define NO_ANIMATION	-1		/* stepDelay */

/* ---- variables of the program that is debugged, or of the way it runs */
extern address lineAt;			/* 9A36h: where the scan of a line begins */
extern char gotoPending;		/* 9A26h: gotoAddress has to get the temporary breakpoint again */
extern long delayStart;			/* 9A2Ah: ticks() when the program stopped */
extern char scanMap[MAP_WORDS];		/* 9A8Eh: for startScan() */
extern int lineState;			/* 9B8Eh: the kind of the point that was reached last */
extern scanPoint scanPoints[];		/* 9B90h */
extern unsigned lineFrom;		/* 9CC0h: offset of the line's first instruction */
extern address callAt;			/* 9CC2h: the function that callProgram() runs; it returns to here, too */
extern address gotoAddress;		/* 9CC6h */
extern int lineLength;			/* 9CCAh */
extern taskState callState;		/* 9CCCh */
extern unsigned callSP;			/* 9CE6h: when this is SP again, the function has returned */
extern char callByte;			/* 9CEDh: what INT 3 has replaced at callAt */
extern int exitCode;			/* 9D12h: from the other machine */
extern char keptCount;			/* 9D14h: the count of the temporary breakpoint, while the breakpoints are away */
extern int errorCodes[2];		/* 9D1Ch */
extern handler emulatorAtStart;		/* 9A20h */
extern handler emulatorVectors[];	/* 9C90h: the program's */
extern char animateText[];		/* 99EAh */
extern int recordAll;			/* 2D49h: the option "full history" */
extern unsigned char allowPspSwitch;	/* 2D35h: the option -i */
extern char startStage;			/* 9794h */
extern char statusToShow;		/* 89F0h: the reason for the stop is to be shown before the next key */
extern int historyExists;		/* 9366h */
extern char startingUp;			/* 1FA6h */
extern char statusShows;		/* 9A1Eh */
extern char ctrlBreakHit;
extern unsigned programCs;		/* 9A12h */
extern message far errors[];
extern char noText[], traceText[], stepText[];

/* ---- functions of other packages */
void interrupt (far * far vectorOf(int number))();
int far isWindows(void);
int far isLoadedSegment(int segment);
int far mayLeaveWindows(void);
void far programChanged(void);
int far pascal lookUp(unsigned char *pairs, unsigned char key);	/* the value of a key, or -1 */
char far pascal byteAt(unsigned segment, unsigned offset);	/* a byte of the program's memory */
void far dropMouseEvents(void);			/* the mouse: forgets what was pressed (inferred) */
int far pascal testIsTrue(void *code, char steps, void *types, char typeCount);	/* the value: true or not */
int far pascal disassemble(address *at, char *to, int size);	/* the length of the instruction there */
void far saveStep(void);			/* records the state before the next instruction */
int far pascal isCallTarget(address *at);	/* the length, when it is a call; AT becomes the target */
void far mainLoop(void);
void far pascal clearHistory(int show);		/* forgets the history of execution */
int far distanceToSource(void);			/* steps back to the last line */
void far refreshTheHierarchy(void);
void far pascal logAction(breakpoint *b);		/* writes the expression of a BA_LOG to the log */
void far revealCpuWindow(void);
int far pascal displayProgramInCpu(window *w);	/* this CPU window goes to the program */
void far runToStart(void);			/* LOADUI.C */
int far pascal reloadAndRun(int stage);
void far pascal scopeAddress(address *to, int number);	/* where a register is kept that a function further up uses (inferred) */
int far pascal scopeOfAddress(address *at);	/* the function's number there (inferred) */
void far pascal codeToStubSegment(address *at);	/* OVERLAYS.C */
int far pascal whereError(address *to);	/* UNITS.C */
void far updateHistoryCounts(void);
int far pascal buildModuleWindow(int tile, sourcePlace *at, place *size);
void far pascal leaveModuleWindow(window *w);
char * far pascal wordAtCursor(window *w, int full);	/* a name at the cursor, as a proposal */
void far forgetCursorPlace(void);
int far pascal findPlaceInModule(sourcePlace *place, char toFront);
void far pascal updateArrowsIn(sourcePlace *place);
int far pascal showCode(address *at, char inside);
void far refreshVariables(void);
int far pascal scopeOfNames(address *at);
void far refreshStackWindows(void);
typedef struct {
	int unknown0;
	unsigned offset, segment;	/* where it goes on */
} activeCall;
pairs * far callList(void);

/* ---- data */
char programIsResident = 0;
static char globalText[] = "Global breakpoint %s";
char *stateTexts[] = {			/* by PS_ */
	"No program loaded", "Control Break", traceText, "Breakpoint at %s", "%s", "Loaded", noText, noText, stepText, noText,
	"Interrupt", "Stopped at %s", globalText, "NMI Interrupt", globalText, noText, "Exception %s",
	"Hardware device driver stuck", "Divide by zero"
};
char stepDelay = NO_ANIMATION;
char callRuns = 0;
static unsigned char prefixes[] = {	/* for lookUp(): only whether it finds them matters */
	9,
	0xF2, 0, 0xF3, 0, 0xF0, 0, 0x26, 0, 0x36, 0, 0x2E, 0, 0x3E, 0, 0x66, 0, 0x67, 0
};
static list *addresses = 0;		/* what was typed for "Execute to" */
static unsigned char writesMemory[15] = {	/* a bit for each instruction from 88h to 0FFh */
	0x0F, 0, 0, 0x3F, 0x3C, 0, 0, 0xC0
};
static char animateDelay = 3;		/* in tenths of a second */
static char runsOn[10] = { 0, 0, 1, 1, 1, 1, 0, 0, 0, 1 };	/* by runMode: a program loaded anew runs at once */

void far programStopped(void);
static int near watchLine(void);
static void near goOn(void);
static void near findPlace(void);

/* the text for programState */
void far pascal stateText(register char *to)
{
	stoppedAt[81 - strlen(stateTexts[programState])] = 0;
	sprintf(to, stateTexts[programState], stoppedAt);
}

/* ---- the program's registers */

/* an INT 3 has run: back to where it is */
static void near backOverBreakpoint(void)
{
	if (linkOpen == 0 || windowsProgram == 0) {
		programCounter.offset--;
		programAt.offset--;
	}
}

static void near passBreakpoint(void)
{
	programCounter.offset++;
	programAt.offset++;
}

static void near setTrap(void)
{
	programRegs.flags.trap = 1;
}

static void near clearTrap(void)
{
	programRegs.flags.trap = 0;
}

unsigned far getPsp(void)
{
	union REGS r;

	r.h.ah = DOS_GET_PSP;
	intdos(&r, &r);
	return r.x.bx;
}

void far pascal setPsp(register unsigned psp)
{
	union REGS r;

	if (!linkOpen) {
		r.h.ah = DOS_SET_PSP;
		r.x.bx = psp;
		intdos(&r, &r);
	}
}

void far pascal switchPsp(register unsigned psp)
{
	if (allowPspSwitch != 0)
		setPsp(psp);
}

static void near pascal push(int word)
{
	address at;

	at.segment = programStack;
	REG16(esp) -= 2;
	at.offset = REG16(esp);
	writeBlock(&word, &at, 2);
}

static void near pushFlags(void)
{
	clearTrap();
	push(FLAGS16);
}

/* ---- instructions */

/* the length of an instruction that can be run as a whole, behind its prefixes; 0 for others. LOOP is one, but not
   where a line is recorded */
static int near lengthOfCall(register int prefixBytes)
{
	unsigned char c;
	address at;
	unsigned char modeByte;

	at = programCounter;
	at.offset += prefixBytes;
	if ((c = readByte(&at)) >= 0xA4 && c <= 0xA7 || c >= 0xAA && c <= 0xAF)		/* string instructions */
		return 1;
	if (c >= 0xE0 && c <= 0xE2 && runMode != RUN_STEP_SLOWLY)
		return 2;
	if (c == I_CALL)
		return 3;
	if (c == I_CALL_FAR)
		return 5;
	if (c == I_GROUP) {
		at.offset++;
		modeByte = readByte(&at);
		if ((modeByte & MR_OPERATION) == MR_CALL || (modeByte & MR_OPERATION) == MR_CALL_FAR) {
			unsigned char mode = modeByte & MR_MODE;

			if (!mode)
				return (modeByte & MR_REGISTER) == 6 ? 4 : 2;
			if (mode == 0x40)
				return 3;
			if (mode == 0x80)
				return 4;
			return 2;
		}
	}
	return 0;
}

static int near pascal isPrefix(register address *at)
{
	return lookUp(prefixes, readByte(at)) == -1 ? 0 : 1;
}

/* of an instruction that is run as a whole by "step over", or 0 */
static int near lengthToStepOver(void)
{
	address at;
	register int prefixBytes;
	register int length;

	at = programCounter;
	for (prefixBytes = 0; ; prefixBytes++, at.offset++)
		if (!isPrefix(&at))
			return (length = lengthOfCall(prefixBytes)) != 0 ? length + prefixBytes : 0;
}

int far runsByLines(void)
{
	return runMode >= RUN_TRACE_LINE && runMode <= RUN_CHECK_LINES;
}

/* the library functions of Windows are run as a whole */
static int near stepOverLibrary(void)
{
	address at;
	register int c;

	if (isWindows()) {
		c = (unsigned char)readByte(&programCounter);
		at = programCounter;
		if ((runMode == RUN_TRACE_SLOWLY || runMode == RUN_CHECK) && (c == I_CALL_FAR || c == I_GROUP)
		 && isCallTarget(&at) && !isLoadedSegment(at.segment)) {
			address after;
			register int length = lengthToStepOver();

			after = programAt;
			after.offset += length;
			stopKind = UNTIL_CALL;
			setTemporary(&after);
			if (!onBreakpoint)
				clearTrap();
			return 1;
		}
	}
	return 0;
}

/* as if the program had stopped: with a new stack */
static void far stopHere(void)
{
	_SP = ownSP;
	_BP = 0;
	programStopped();
}

/* the temporary breakpoint still waits for a call or an interrupt to return */
static int far waitsForReturn(void)
{
	return (stopKind == UNTIL_CALL || stopKind == UNTIL_INT) && temporaryBreakpoint()->passCount != 0;
}

/* goes on with the program in the way of runMode. An interrupt instruction is not run with the trap flag set, because
   the processor would clear that: it is imitated, or run as a whole */
static void near goOn(void)
{
	if (runMode == RUN_STEP || runMode == RUN_STEP_SLOWLY && !waitsForReturn()) {
		register int length = lengthToStepOver();

		if (length) {
			address after;

			after = programAt;
			after.offset += length;
			stopKind = UNTIL_CALL;
			setTemporary(&after);
			if (!onBreakpoint)
				clearTrap();
		} else {
			onBreakpoint = 0;
			setTrap();
		}
	}
	if (programRegs.flags.trap) {
		unsigned char c;
		address at;
		char isInt, isReturn;
		address target;
		unsigned char number;

		isInt = (c = readByte(&programCounter)) == I_INT;
		isReturn = 0;
		if (c == I_RETF) {			/* used as a call of an interrupt: its address and flags are on the stack */
			isReturn = 1;
			at.segment = programStack;
			at.offset = REG16(esp) + 2;
			isInt = (unsigned)readWord(&at) < currentPsp;
		}
		if (programOverlaid != 0 && readWord(&programCounter) == overlayInstruction) {
			if (historyExists != 0)
				clearHistory(0);
			clearTrap();
		} else if (isInt != 0) {
			target = programCounter;
			if (isReturn != 0) {		/* which interrupt has this address? */
				int i;
				address entry, table;

				table.segment = 0;
				table.offset = 0;
				at.offset -= 2;
				readBlock(&at, &at, 4);
				for (i = 0; i < 256; i++, table.offset += 4) {
					readBlock(&entry, &table, 4);
					if (memcmp(&entry, &at, 4) == 0) {
						number = i;
						break;
					}
				}
			} else {
				target.offset++;
				number = readByte(&target);
			}
			/* bug: no number is both below 34h and above 3Dh: with a breakpoint here an interrupt is never
			   imitated (read) */
			if (!isWindows() && (runMode == RUN_INTO_INTS
			 || onBreakpoint != 0 && number < EMULATOR_FIRST && number > EMULATOR_LAST)) {
				address here;

				here = programCounter;
				if (historyExists != 0)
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
					*(handler *)&programCounter = programVector(number);
				programRegs.flags.interrupts = 0;
				programState = PS_STEP;
				stopHere();
			} else {
				onBreakpoint = 0;
				if (stopKind == UNTIL_ADDRESS && temporaryBreakpoint()->passCount != 0)
					gotoPending = 1;
				target.offset = programCounter.offset + disassemble(&programCounter, 0, 0);
				stopKind = UNTIL_INT;
				setTemporary(resumeAt.segment == 0 ? &target : &resumeAt);
				resumeAt.segment = 0;
				if (historyExists != 0)
					clearHistory(0);
				clearTrap();
			}
		} else if (c == I_PUSHF && !isWindows()) {	/* the trap flag must not be in what it pushes */
			if (historyExists != 0)
				saveStep();
			pushFlags();
			programCounter.offset++;
			programAt.offset++;
			programState = PS_STEP;
			stopHere();
		} else if (c == INT3) {
			programCounter.offset++;
			programAt.offset++;
			programState = PS_STEP;
			stopHere();
		} else if (stepOverLibrary())
			;
	}
	if (historyExists != 0) {
		if (programRegs.flags.trap) {
			saveStep();
			if (resumeAt.segment == 0) {
				address at;
				register int length;

				at = programCounter;
				if ((length = isCallTarget(&at)) != 0) {
					codeToStubSegment(&at);
					if (placeOf(&at, &currentPlace) == 0) {
						resumeAt = programAt;
						resumeAt.offset += length;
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
	register int hasNext;

	if (runMode != RUN_TO_SOURCE) {
		lineAt = programAt;
		hasNext = lineRangeAddress(&lineAt, &lineFrom, &lineLength);
		if (lineLength != 0) {
			startScan(scanMap, MAP_WORDS, scanPoints, POINT_BYTES);
			startsPassed = lineFrom != lineAt.offset;
			if (scanLine(lineAt.segment, lineAt.offset, lineFrom, lineLength, runMode)) {
				if (hasNext)
					addExit(lineAt.segment, lineFrom + lineLength);
				if (!programShown)
					hideMouse();
				return 1;
			}
			if (runMode == RUN_STEP_LINE)
				runMode = RUN_STEP;
			else {
				if (runMode == RUN_CHECK_LINES)
					runMode = RUN_CHECK;
				else
					runMode = RUN_TRACE;
				setTrap();
			}
		} else if (dosDepth()) {
			clearTrap();
			runMode = RUN_FREELY;
		} else {
			keptMode = runMode;
			runMode = RUN_TO_SOURCE;
			setTrap();
		}
	}
	return 0;
}

/* a step is one instruction, and not a line: in the CPU window, or without source */
static int near stepsInstructions(void)
{
	return currentWindow->kind == W_CPU || !findKind(W_MODULE) && findKind(W_CPU) || currentPlace.line == 0;
}

static void near breakpointHit(void)
{
	passBreakpoint();
	programState = PS_BREAKPOINT;
	stopHere();
}

static int near isAtBreakpoint(void)
{
	return breakpointAt(&programAt) || isMessageBreak(&programAt) || isTemporary(&programAt);
}

/* ---- the commands */

/* runs the program in the way of runMode */
static void near go(void)
{
	char isInt3;
	register window *w;

	resumeAt.segment = onBreakpoint = 0;
	if (programCanRun() || mayRun()) {
		w = currentWindow;
		if (reloadStage == 1) {
			clearTrap();
			reloadStage = 2;
			runToStart();
			reloadStage = 0;
		} else {
			if (runMode == RUN_FREELY && needsStepping() && !reloadStage)
				if ((runMode = stepsInstructions() ? RUN_CHECK : RUN_CHECK_LINES) == RUN_CHECK)
					setTrap();
			if (w->kind == W_MODULE)
				leaveModuleWindow(w);
			programState = PS_RUNNING;
			if (startingUp == 0 && reloadStage == 0)
				setState(STATE_RUNNING);
			if (isAtBreakpoint()) {
				if (!reloadStage) {
					if (!programRegs.flags.trap) {
						setTrap();
						onBreakpoint = 1;
					}
				} else
					breakpointHit();
			}
			if (runsByLines()) {
				isInt3 = (unsigned char)readByte(&programCounter) == INT3;
				if (watchLine()) {
					if (isInt3 != 0)
						passBreakpoint();
					else if (onBreakpoint != 0 && findScanPoint(programAt.segment, programAt.offset) != -1)
						onBreakpoint = 0;
					if (!onBreakpoint)
						clearTrap();
				}
			}
			restoreFpu();
			goOn();
		}
	}
}

void far runToReturn(void)
{
	register activeCall *caller;
	register pairs *calls;
	address at;

	calls = callList();
	if ((caller = secondOf(calls, 2)) != 0) {
		at.segment = caller->segment;
		at.offset = caller->offset;
		stopKind = UNTIL_RETURN;
		setTemporary(&at);
		runProgram();
	} else
		shortBeep();
}

void far pascal runToAddress(register address *a)
{
	if (canBreakAt(a)) {
		stopKind = UNTIL_ADDRESS;
		gotoAddress = *a;
		setTemporary(a);
		runProgram();
	}
}

/* 0, or the text of an address */
char * far askWhereTo(void)
{
	register char *answer, *proposal;

	if (!programCanRun()) {
		if (!mayRun())
			return 0;
		updateScreen(1);
	}
	answer = editWithHistory(&headings[TITLE_ADDRESS], &addresses, proposal = wordAtCursor(currentWindow, 1));
	dispose(proposal);
	return answer;
}

int far runToText(register char *text)
{
	address at;
	register int found;

	if ((found = evaluateAddress(text, &at, programCs)) != 0)
		runToAddress(&at);
	forgetCursorPlace();
	return found;
}

int far runToCursor(void)
{
	address at;

	if (currentWindow != 0 && (currentWindow->kind == W_MODULE || currentWindow->kind == W_CPU) && scopeOfNames(&at))
		runToAddress(&at);
	shortBeep();				/* runToAddress() has not returned, if it could run the program */
	return 0;
}

void far runProgram(void)
{
	runMode = RUN_FREELY;
	clearTrap();
	if ((unsigned char)readByte(&programCounter) == INT3) {
		programAt.offset++;
		programCounter.offset++;
	}
	go();
}

/* and DOS's, whose functions may write to it */
int far pascal isScreenSegment(register unsigned segment)
{
	return segment >= 0xA000 && segment < 0xC000 || segment < 0x500;
}

/* the next instruction may write to the screen, by its segments */
int far writesToScreen(void)
{
	unsigned char c;
	address at;

	at = programCounter;
	while (isPrefix(&at))
		at.offset++;
	if ((c = readByte(&at)) >= 0x88 && (isScreenSegment(programRegs.ds) || isScreenSegment(programRegs.es))) {
		c -= 0x88;
		return writesMemory[c >> 3] & 1 << (c & 7);
	}
	return 0;
}

void far stepOver(void)
{
	if (mayLeaveWindows()) {
		runMode = stepsInstructions() ? RUN_STEP : recordAll != 0 ? RUN_STEP_SLOWLY : RUN_STEP_LINE;
		go();
	}
}

void far animateStep(void)
{
	updateHints();
	traceInto();
}

/* there is a program that can run in this mode, or the user lets it be loaded again */
int far canRun(char mode)
{
	char kept = runMode;
	register int can = 0;

	runMode = mode;
	if (programCanRun() || mayRun())
		can = 1;
	runMode = kept;
	return can;
}

int far askAnimate(void)
{
	register int can = 0;
	register char *text;
	int tenths;

	sprintf(animateText, "%d", animateDelay);
	if ((text = askLine(&headings[TITLE_ANIMATE], animateText)) != 0) {
		if ((tenths = numberOf(text)) >= 0) {
			if ((stepDelay = tenths * 18 / 10) < 0)
				stepDelay = 127;
			animateDelay = tenths;
			can = canRun(RUN_TRACE);
		} else
			showMessage(&errors[SYNTAX_ERROR]);
		dispose(text);
	}
	return can;
}

int far canRunFreely(void)
{
	return canRun(RUN_FREELY);
}

int far canStep(void)
{
	return canRun(RUN_TRACE);
}

void far traceInto(void)
{
	if (mayLeaveWindows()) {
		if ((runMode = stepsInstructions() ? RUN_TRACE : recordAll != 0 ? RUN_TRACE_SLOWLY : RUN_TRACE_LINE) != RUN_TRACE_LINE)
			setTrap();
		go();
	}
}

void far traceIntoInts(void)
{
	runMode = RUN_INTO_INTS;
	setTrap();
	go();
}

/* ---- breakpoints with conditions */

/* an expression can call functions of the program */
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

/* does what a breakpoint has to do when the program is there. 1 when the program is to stop */
static int near tryBreakpoint(register breakpoint *b)
{
	char happened = 0;
	char stops = 0;
	address at;
	register int i;

	switch (b->condition) {
	case BC_ALWAYS:
	case BC_HARDWARE:
		happened = 1;
		break;
	case BC_CHANGED:
		if (b->when.memory.where > BW_MEMORY) {
			if (b->when.memory.where > BW_REGISTER) {
				scopeAddress(&at, b->when.memory.where - 2);
				if (scopeOfAddress(&at) != scopeOfAddress(&programAt))
					break;
			}
			if (memcmp((void *)b->when.memory.at.offset, b->when.memory.contents, b->when.memory.size)) {
				happened = 1;
				statusToShow = 1;
			}
		} else {
			if (b->when.memory.at.segment >= 0xA000 && b->when.memory.at.segment < 0xC000)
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
		temporaryBreakpoint()->passCount = keptCount;
	return stops;
}

/* the breakpoints that are looked at everywhere. *WHICH becomes the one that stops the program */
static int near pascal tryGlobals(breakpoint **which)
{
	char stops = 0;
	register breakpoint *b;
	register int n = 1;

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
static int near pascal decide(register int how, register breakpoint **which)
{
	switch (how) {
	case GO_STOP:
		if (runMode == RUN_CHECK_LINES && !tryGlobals(which))
			_AX = isAtBreakpoint();
		else
			_AX = -1;
		return;			/* match: with the value in a return statement the second jump is another one */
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
		lineAt = programAt;
		scanLine(lineAt.segment, lineAt.offset, lineFrom, lineLength, runMode);
	}
	goOn();
}

/* ---- the program has stopped */

static void near programHasEnded(void)
{
	char *text;
	union REGS r;
	register int file;
	register int code;

	for (file = 0; file < 5; file++) {	/* its standard files: "not at the end" again, after a Ctrl-Z */
		_AX = DOS_GET_DEVICE;
		_BX = file;
		_CX = 0;
		geninterrupt(0x21);
		_AX = DOS_SET_DEVICE;
		_BX = file;
		_CX = 0;
		_DX |= NOT_AT_END;
		_DH ^= _DH;		/* match: _DH = 0 gives a MOV */
		geninterrupt(0x21);
	}
	r.h.ah = DOS_EXIT_CODE;
	intdos(&r, &r);
	code = linkOpen != 0 ? exitCode : r.x.ax;
	text = "Terminated, exit code %d";
	if ((programIsResident = (code & 0xFF00) == EXIT_RESIDENT) != 0) {
		code &= 0xFF;
		text = "Resident, exit code %d";
	}
	sprintf(stoppedAt, text, code);
	statusToShow = 1;
	if (historyExists != 0)
		clearHistory(0);
}

/* brings all windows up to date, and shows the place in a Module window or the CPU window */
void far showWhereStopped(void)
{
	register window *cpu;
	register int shown;

	reopenFiles();
	redraw = 1;
	refreshStackWindows();
	refreshVariables();
	refreshTheHierarchy();
	changedKind(W_BREAKPOINTS);
	programChanged();
	if (currentPlace.line != 0)
		switchToModule(currentPlace.module);
	if (!startStage) {
		updateArrowsIn(&currentPlace);
		if (!findKind(W_CPU) && (!findKind(W_MODULE) || currentPlace.line <= 0) && programState != PS_ENDED) {
			if (currentPlace.line > 0)
				buildModuleWindow(0, &currentPlace, 0);
			else
				revealCpuWindow();
		} else {
			shown = findPlaceInModule(&currentPlace, 0);
			if (programState != PS_ENDED) {
				cpu = findKind(W_CPU);
				if (!shown && !cpu || currentPlace.line <= 0 && currentWindow->kind == W_MODULE)
					revealCpuWindow();
				else if (cpu)
					displayProgramInCpu(cpu);
			}
		}
	} else {
		startStage = 0;
		if (!reloadStage)
			showBreakpoints();
		if (isWindows() && findKind(W_CPU))
			revealCpuWindow();
	}
	updateHistoryCounts();
	if (currentWindow != 0 && !(currentWindow->flags & WF_CHANGED))
		tellPane(PS_ENTER);
}

/* SWITCH.C comes here with the debugger's stack, and why is in programState. This returns to where the command came from
   when the user is to see the stop; otherwise goOn() has run the program again */
void far programStopped(void)
{
	address at;
	breakpoint *which;
	int isInt3 = 0;				/* the program has come to an INT 3 */
	int kept;
	breakpoint *b;
	char stops;
	char text[80];
	register int how;
	register int n;

	if (programState == PS_ENDED) {
		if (!allowPspSwitch) {
			setPsp(ownPsp);
			suspendFiles();
		}
		if (!isWindows())
			programCounter.segment = programCounter.offset = 0;
	}
	programAt = programCounter;
	if (callRuns > 0) {			/* a function that callProgram() has called */
		writeByte(&callAt, callByte);
		if (REG16(esp) >= callSP || programState != PS_STEP && programState != PS_BREAKPOINT) {
			callRuns = 0;
			jumpFrame(&callState, 1);
		}
		if (programState == PS_STEP) {
			clearTrap();
			writeByte(&callAt, INT3);
		} else {			/* the function has called itself, or returned */
			backOverBreakpoint();
			setTrap();
		}
		callTarget();
	}
	placeKnown = 0;
	how = -1;
	which = 0;
	if (programState != PS_BREAKPOINT)
		codeToStubSegment(&programAt);
	if (stepDelay != NO_ANIMATION)
		delayStart = ticks();
	staleStack = 1;
	if (isWindows())
		loadSymbolsFor(programCs);
	if (programState == PS_STEP) {
stepped:
		if (onBreakpoint != 0) {	/* the instruction at the breakpoint is done: the run can begin */
			onBreakpoint = 0;
			if (isAtBreakpoint()) {
				if (runMode != RUN_TRACE && runMode != RUN_INTO_INTS)
					breakpointHit();
			} else {
				if (runMode == RUN_FREELY || runsByLines() || waitsForReturn())
					clearTrap();
				else
					setTrap();
				if (!runsByLines() || screenSwapping == SWAP_ALWAYS)
					giveScreenIfNeeded();
				if (historyExists != 0 && !programRegs.flags.trap)
					clearHistory(0);
				callTarget();
			}
		} else if (runsByLines()) {
			clearTrap();
			how = decide(pointPassed(lineState), &which);
		} else
			switch (runMode) {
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
				if (isInt3 == 0 && ((unsigned char)readByte(&programCounter) == INT3 || isTemporary(&programAt)))
					breakpointHit();
				setTrap();
				goto runOn;
			case RUN_TO_SOURCE:
				if (!placeKnown) {
					findPlace();
					placeKnown = 1;
				}
				if (currentPlace.line <= 0) {
					if (!dosDepth())
						setTrap();
					else {
						clearTrap();
						runMode = RUN_FREELY;
					}
					goOn();
				}
				if ((runMode = keptMode) == RUN_CHECK_LINES) {
					clearTrap();
					how = decide(GO_STOP, &which);
				}
			}
	} else if (programState == PS_BREAKPOINT || programState == PS_GLOBAL) {
		kept = lineState;
		backOverBreakpoint();
		isInt3 = 1;
		codeToStubSegment(&programAt);
		n = breakpointAt(&programAt);
		if (runsByLines() && (lineState = findScanPoint(programAt.segment, programAt.offset)) != -1) {
			how = decide(pointReached(lineState), &which);
			if (runMode == RUN_STEP_LINE)
				programState = PS_LINE;
			else if (runMode == RUN_TRACE_LINE)
				programState = PS_STEP;
		} else if (n == 0) {
			if ((b = (breakpoint *)messageArrived()) != 0) {
				if ((int)b < 0) {
					temporaryBreakpoint()->passCount = keptCount;
					setTrap();
					onBreakpoint = 1;
					goOn();
				}
				programState = PS_MESSAGE;
				goto decided;
			}
temporary:
			which = temporaryBreakpoint();
			which->passCount = 0;
			programState = PS_ARRIVED;
			if (stopKind != UNTIL_ADDRESS) {
				findPlace();
				placeKnown = 1;
				if (stopKind == UNTIL_RETURN) {
					if (currentPlace.line <= 0) {
						runMode = RUN_TRACE_LINE;
						watchLine();
						goOn();
					}
				} else if (stopKind == UNTIL_INT || stopKind == UNTIL_CALL) {
					if (runMode == RUN_FREELY) {
						onBreakpoint = 1;
						goto stepped;
					}
					lineState = kept;
					goto stepped;
				} else if (stopKind == UNTIL_OVERLAY) {
					programState = PS_STEP;
					goto stepped;
				}
			}
		}
		if (n != 0) {
			stops = 0;
			while ((b = breakpointNumbered(n++)) != 0 && compareAddresses(&b->at, &programAt) == 0)
				if ((stops = tryBreakpoint(b)) != 0)
					which = b;
			if (!stops && (programState == PS_BREAKPOINT || programState == PS_GLOBAL)) {
				if (compareAddresses(&temporaryBreakpoint()->at, &programAt) == 0) {
					n = 0;
					goto temporary;
				}
				setTrap();
				onBreakpoint = 1;
				goOn();
			}
		}
	} else if (programState == PS_HARDWARE) {
		if (hardwareNumber == HARDWARE_KEY)
			programState = PS_BREAK_KEY2;
		else if (!tryBreakpoint(which = breakpointNumbered(breakpointOfHardware(hardwareNumber))))
			goOn();
		else
			programState = PS_HARDWARE;
	}
decided:
	dropScanPoints();
	if (how == 0) {
		watchLine();
runOn:
		if (resumeAt.segment == programAt.segment && resumeAt.offset == programAt.offset)
			resumeAt.segment = 0;
		if (gotoPending != 0) {
			stopKind = UNTIL_ADDRESS;
			setTemporary(&gotoAddress);
			gotoPending = 0;
		}
		goOn();
	} else if (how > 0)
		breakpointHit();
	findPlaceOnce();
	if ((programState == PS_STEP || programState == PS_LINE) && (runMode == RUN_TRACE_SLOWLY || runMode == RUN_STEP_SLOWLY)
	 && currentPlace.line <= 0) {
		if (resumeAt.segment == programAt.segment && resumeAt.offset == programAt.offset)
			resumeAt.segment = 0;
		if (isAtBreakpoint())
			breakpointHit();
		setTrap();
		goOn();
	}
	if (currentPlace.line == 0)
		setmem(&currentPlace, sizeof(sourcePlace), 0);
	saveFpu();
	takeScreenBack();
	switch (programState) {
	case PS_BREAKPOINT:
	case PS_ARRIVED:
		symbolicAddress(&programAt, stoppedAt, which->nameKind);
		if (which->condition == BC_TRUE) {
			sprintf(scratch, " \"%s\" true", which->when.test.text);
			strncat(stoppedAt, scratch, 80 - strlen(stoppedAt));
		}
		break;
	case PS_HARDWARE:
	case PS_GLOBAL:
		temporaryBreakpoint()->passCount = 0;
		sprintf(stoppedAt, "%d at ", which->at.offset);
		symbolicAddress(&programAt, stoppedAt + strlen(stoppedAt), NAME_ANY);
		statusToShow = 1;
		break;
	case PS_ENDED:
		programHasEnded();
		break;
	case PS_EXCEPTION:
		sprintf(stoppedAt, "%d, Error code %d", errorCodes[0], errorCodes[1]);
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
	if (reloadStage != 0)
		keepAllContents();
	if (stepDelay != NO_ANIMATION) {
		if (programState == PS_STEP || programState == PS_LINE || reloadStage != 0) {
			menusOpen = 0;
			reloadStage = 0;
			redrawOrShow();
			while (ticks() < delayStart + stepDelay)
				;
			if (!ctrlBreakHit && !keyWaits())
				traceInto();
			if (!ctrlBreakHit)
				readKey();
		}
		stepDelay = NO_ANIMATION;
	}
	logStop(&programCounter);
	reloadStage = 0;
	gotoPending = 0;
	if (!startingUp && !linkOpen && !playsBack()) {
		while (biosKey(1))		/* keys that the program has not read */
			biosKey(0);
		dropMouseEvents();
	}
	if (programState != PS_STEP && programState != PS_LINE) {
		stateText(text);
		recordLine(text);
	}
	stopKind = UNTIL_NONE;
	mainLoop();
}

int far showStatus(void)
{
	message status;

	statusShows = 1;
	status.text = stateTexts[programState];
	status.help = HELP_STATUS;
	showWithoutBeep(&status, stoppedAt);
	statusShows = 0;
	return 0;
}

/* runs a function of the program. It returns to its own first instruction: there an INT 3 waits after that has run once,
   and SP shows whether it has returned. HOW: CALL_ */
int far pascal callProgram(address *function, register int how, int ownStack)
{
	int keptSP = ownSP;
	int wasShown = programShown;
	int saveBP;
	register char *stack;

	callRuns = 1;
	if ((stack = newZeroed(512)) != 0) {
		if (ownStack != 0)
			ownSP = (int)(stack + 512);
		if (!saveFrame(&callState)) {
			saveBP = how & CALL_SAVE_BP;
			how &= ~CALL_SAVE_BP;
			callSP = REG16(esp);
			callAt = programCounter = *function;
			callByte = readByte(&programCounter);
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
		ownSP = keptSP;
	} else
		outOfMemory();
}

/* the program has ended: asks whether it is to be loaded again */
int far mayRun(void)
{
	char runs;

	if (programState == PS_ENDED) {
		statusToShow = 0;
		if (askQuestion(&messages[PROGRAM_ENDED]) == 1) {
			runs = runsOn[runMode] != 0 || stepDelay != NO_ANIMATION;
			return reloadAndRun(runs);
		}
	} else
		showMessage(&messages[NO_PROGRAM]);
	return 0;
}

/* ---- the 8087 emulator in the program */

void far keepEmulatorVectors(void)
{
	register int n;

	for (n = EMULATOR_FIRST; n <= EMULATOR_VECTORS; n++)
		emulatorVectors[n - EMULATOR_FIRST] = vectorOf(n);
}

void far restoreEmulatorVectors(void)
{
	register int n;

	if (emulatorVectors[0] != 0)
		for (n = EMULATOR_FIRST; n <= EMULATOR_VECTORS; n++)
			setVector(n, emulatorVectors[n - EMULATOR_FIRST]);
}

/* the word before interrupt 34h's handler has the address of its data, which begin with a mark */
int far emulatorLoaded(void)
{
	location v;
	long mark;
	address data;

	v.pointer = (char far *)vectorOf(EMULATOR_FIRST);
	if (v.pointer != 0 && *(unsigned char far *)v.pointer != 0xCF && v.pointer != (char far *)emulatorAtStart) {
		v.at.offset -= 2;
		data.segment = programStack;
		data.offset = readWord(&v.at);
		readBlock(&mark, &data, 4);
		return mark == 0x87756D65L;	/* "em", and 75h 87h */
	}
	return 0;
}

int far isAtStart(void)
{
	return currentPsp == programRegs.ds;
}

/* the overlay manager has done something with the overlay whose stub is SEGMENT. KIND: 0: loaded for a call to OFFSET,
   1: gone; others: loaded for a return (inferred) */
void far pascal overlayEvent(register int kind, register unsigned segment, unsigned offset)
{
	int waits = 0;
	address at;

	if (kind == 1) {
		if (runsByLines())
			takePointsFrom(segment);
		liftFrom(segment);
	} else {
		if (offset != 0xFFFF) {
			if (runsByLines()) {
				if (kind != 0)
					putPointsIn(segment);
				waits = waitsForOverlay();
			}
			if (waits != 0 || runMode == RUN_TRACE || runMode == RUN_CHECK || runMode == RUN_TRACE_SLOWLY
			 || runMode == RUN_INTO_INTS || runMode == RUN_STEP_SLOWLY && temporaryBreakpoint()->passCount == 0) {
				liftTemporary();
				at.segment = segment;
				at.offset = offset;
				stopKind = UNTIL_OVERLAY;
				setTemporary(&at);
				if (kind == 0)
					plantTemporaryIn(segment);
			}
		}
		if (kind != 0)
			plantIn(segment);
	}
}

/* ---- where the program stands */

static void near findPlace(void)
{
	if (programOverlaid != 0 && inStub(programCs)) {
		currentPlace.line = 0;
		currentPlace.module = 0;
	} else
		placeOf(&programAt, &currentPlace);
}

void far findPlaceOnce(void)
{
	if (!placeKnown) {
		if (compareAddresses(&programAt, &nextLineAt) == 0 && nextLinePlace.line != 0)
			currentPlace = nextLinePlace;
		else
			findPlace();
		placeKnown = 1;
	}
}

/* goes back one instruction or line in the history of execution */
void far stepBack(void)
{
	register int steps;
	register int byInstruction;

	if (historyExists != 0) {
		byInstruction = stepsInstructions();
		if ((steps = byInstruction ? 1 : distanceToSource()) > 0) {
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
