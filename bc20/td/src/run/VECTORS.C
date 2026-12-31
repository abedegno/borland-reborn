/* target: seg024 */
/* tprof: seg015 */
/* opts: -mm -O -d -Z -Y -r- */
/* installer: -mm -O -d -Z */
/* opts30: -mm -O -Z -d -B */
/* td bc30: seg024 */
/* td bc30 opts: -mm -O -d -Z -Y -B -r- */
/* tprof bc30: seg019 */
/* tprof bc30 opts: -mm -O -d -Z -Y -B -r- */
/* tprofw bc30: seg018_0000 */
/* tprofw bc30 opts: -mm -2 -WS -O -d -Z -v */
/* VECTORS.C: the interrupt vectors of the debugger and of the program */
#include <dos.h>
#include "VECTORS.H"
#ifdef TDW

/* Windows gives a program no table of vectors to change, so nothing here does anything. TPROFW.EXE has the file with empty functions,
   and nothing calls them; TDW.EXE does not have it. Their arguments and the order show which is which. That the last one is
   resetProgramVectors(), and not hookTimer() or programVector(), is a guess */

void interrupt (far * far vectorOf(int number))()
{
}

static void near pascal setMonitorVector(int number, handler to)
{
}

void far pascal setVector(int number, handler to)
{
}

static void near pascal switchMonitor(int toProgram)
{
}

static void near pascal saveVectors(handler *to)
{
}

static void near pascal restoreVectors(handler *from)
{
}

void far installVectors(void)
{
}

void far restoreStartVectors(void)
{
}

void far plantHandlers(void)
{
}

void far useOwnVectors(void)
{
}

void far useProgramVectors(void)
{
}

void far saveProgramVectors(void)
{
}

void far resetProgramVectors(void)
{
}
#else
#include "HWBREAK.H"
#include "TOOLS.H"
#if defined(PROFILER) && !defined(INSTALLER)
#include "CONFIG.H"
#include "TIMER.H"
#endif

/* variables that the headers declare */
handler keyboardBefore;
#ifdef PROFILER
handler biosTimerHandler;
#endif
handler debuggerVectors[2][VECTORS];
handler programVectors[VECTORS];

#define INT_DIVIDE	0
#define INT_STEP	1
#define INT_NMI		2
#define INT_BREAKPOINT	3
#define INT_TIMER	8
#define INT_KEYBOARD	9
#define INT_BREAK	0x1B
#define INT_DOS		0x21
#define INT_ERROR	0x24
#define TABLE_BYTES	(VECTORS * sizeof(handler))

/* functions of the monitor. Two set a vector; what makes them different is not known */
#define MONITOR_SET	0x11
#define MONITOR_CLEAR	0x12
#define MONITOR_SWITCH	0x26
#define MONITOR_SET2	0x34

handler savedVectors[4];		/* the first four that the program had at the start */

void interrupt (far * far vectorOf(int number))()
{
	asm	mov	ax, number
	asm	shl	ax, 1
	asm	shl	ax, 1
	asm	xor	dx, dx
	asm	mov	bx, ax
	asm	mov	es, dx
	asm	cli
	asm	mov	dx, es:[bx + 2]
	asm	mov	ax, es:[bx]
	asm	sti
	/* match: the answer is in DX and AX, with no return */
}

#ifndef INSTALLER
void far pascal setMonitorVector(int number, handler to)
{
	_DX = FP_SEG(to);
	_CX = FP_OFF(to);
	_AL = number;
	_BX = MONITOR_SET;
	geninterrupt(MONITOR);
}

#ifdef PROFILER
void far pascal clearMonitorVector(int number)
{
	_AL = number;
	_BX = MONITOR_CLEAR;
	geninterrupt(MONITOR);
}
#endif

#endif
void far pascal setVector(int number, handler to)
{
	asm	mov	dx, word ptr to + 2
	asm	mov	ax, word ptr to
	asm	mov	bx, number
	asm	shl	bx, 1
	asm	shl	bx, 1
	asm	xor	cx, cx
	asm	mov	es, cx
	asm	cli
	asm	mov	es:[bx + 2], dx
	asm	mov	es:[bx], ax
	asm	sti
}

#ifdef INSTALLER
#ifndef PROFILER
void far pascal setMonitorVector2(int number, handler to)
{
	_DX = FP_SEG(to);
	_CX = FP_OFF(to);
	_AL = number;
	_BX = MONITOR_SET2;
	geninterrupt(MONITOR);
}
#endif
#else
#ifdef PROFILER
void far pascal switchMonitor(int toProgram)
{
	_AX = toProgram;
	_BX = MONITOR_SWITCH;
	geninterrupt(MONITOR);
}
#else
void far pascal setMonitorVector2(int number, handler to)
{
	_DX = FP_SEG(to);
	_CX = FP_OFF(to);
	_AL = number;
	_BX = MONITOR_SET2;
	geninterrupt(MONITOR);
}

/* tells the monitor whether the program or the debugger runs next */
static void near pascal switchMonitor(int toProgram)
{
	if (monitorRuns != 0) {
		_AX = toProgram;
		_BX = MONITOR_SWITCH;
		geninterrupt(MONITOR);
	}
}
#endif

#endif
static void near pascal saveVectors(handler *to)
{
	farMemmove(to, (void far *)0L, TABLE_BYTES);
}

static void near pascal restoreVectors(handler *from)
{
	farMemmove((void far *)0L, from, TABLE_BYTES);
}

void far installVectors(void)
{
	saveVectors(debuggerVectors[EARLIEST]);
#ifndef INSTALLER
	keyboardBefore = debuggerVectors[EARLIEST][INT_KEYBOARD];
	realDos = debuggerVectors[EARLIEST][INT_DOS];
#ifdef PROFILER
	biosTimerHandler = debuggerVectors[EARLIEST][INT_TIMER];
#endif
#ifndef PROFILER
	if (!monitorRuns) {
		setVector(INT_DIVIDE, (handler)divideHandler);
		setVector(INT_STEP, (handler)stepHandler);
		if (!noNmi)
			setVector(INT_NMI, (handler)nmiHandler);
		setVector(INT_BREAKPOINT, (handler)breakpointHandler);
	}
#endif
	if (monitorRuns != 0) {
		switchMonitor(0);
#ifndef PROFILER
		setMonitorVector(INT_DIVIDE, (handler)divideHandler);
		setMonitorVector(INT_STEP, (handler)stepHandler);
		if (!noNmi)
			setMonitorVector(INT_NMI, (handler)nmiHandler);
		setMonitorVector(INT_BREAKPOINT, (handler)breakpointHandler);
#endif
		debuggerVectors[OWN][INT_KEYBOARD] = keyboardHandler;
		debuggerVectors[OWN][INT_BREAK] = breakHandler;
	}
#ifdef PROFILER
	else
		setVector(INT_DIVIDE, (handler)divideHandler);
#else
	openHardwareDebugger((long)hardwareStopHandler);
#endif
#endif
	saveVectors(programVectors);
	movmem(programVectors, savedVectors, 4 * sizeof(handler));
#ifdef PROFILER
	setVector(INT_BREAK, breakHandler);
#else
	setvect(INT_BREAK, breakHandler);
#endif
	ctrlbrk(keepRunning);
	useNumberedCalls();
#ifdef INSTALLER
	setVector(INT_ERROR, (handler)int24Handler);
#else
#ifndef PROFILER
	setvect(INT_ERROR, (handler)int24Handler);
#endif
	if (!monitorRuns) {
		setVector(INT_ERROR, (handler)int24Handler);
		programVectors[INT_KEYBOARD] = keyboardHandler;
		setVector(INT_KEYBOARD, (handler)keyboardHandler);
		programVectors[INT_DOS] = dosHandler;
	}
	saveVectors(debuggerVectors[OWN]);
#endif
}

/* at the end. bug (read, not run): does nothing when the offset of the first vector at the start was a multiple of 256; this
   byte is taken as the sign that the table has been filled */
void far restoreStartVectors(void)
{
	if (*(char *)debuggerVectors[EARLIEST] != 0)
		restoreVectors(debuggerVectors[EARLIEST]);
}

#ifndef INSTALLER
#ifdef PROFILER
void far plantHandlers(void)
{
	if (!monitorRuns) {
		programVectors[INT_STEP] = (handler)stepHandler;
		if (!noNmi)
			setVector(INT_NMI, (handler)nmiHandler);
		programVectors[INT_BREAKPOINT] = (handler)breakpointHandler;
	} else {
		switchMonitor(0);
		setMonitorVector(INT_STEP, (handler)stepHandler);
		if (!noNmi)
			setMonitorVector(INT_NMI, (handler)nmiHandler);
		setMonitorVector(INT_BREAKPOINT, (handler)breakpointHandler);
	}
}
#endif

void far useOwnVectors(void)
{
#ifndef PROFILER
	switchMonitor(0);
#endif
	restoreVectors(debuggerVectors[OWN]);
}

void far useProgramVectors(void)
{
	restoreVectors(programVectors);
#ifndef PROFILER
	switchMonitor(1);
#endif
}

void far saveProgramVectors(void)
{
	saveVectors(programVectors);
}

/* the vectors for a program that is started again */
void far resetProgramVectors(void)
{
	movmem(debuggerVectors[EARLIEST], programVectors, sizeof(handler));
	movmem(savedVectors, programVectors, 4 * sizeof(handler));
	movmem(debuggerVectors[EARLIEST] + 4, programVectors + 4, TABLE_BYTES - 4 * sizeof(handler));
	if (!monitorRuns) {
		programVectors[INT_KEYBOARD] = keyboardHandler;
		programVectors[INT_DOS] = dosHandler;
	}
#ifndef PROFILER
	hookProgramKeyboard();
#endif
}

#ifdef PROFILER
/* the program's INT 8: timerHandler(), but in MODE_ACTIVE the one that was there.
   bug (read, not run): the last test looks at the vectors from before the debugger, whose INT 8 is biosTimerHandler itself;
   programVectors must be meant. When the user changes to MODE_ACTIVE without loading the program again, its INT 8 stays
   timerHandler() */
void far hookTimer(void)
{
	if (monitorRuns) {
		if (profileMode)
			setMonitorVector(INT_TIMER, (handler)timerHandler);
		else
			clearMonitorVector(INT_TIMER);
	} else if (profileMode)
		programVectors[INT_TIMER] = (handler)timerHandler;
	else if (debuggerVectors[EARLIEST][INT_TIMER] == (handler)timerHandler)
		programVectors[INT_TIMER] = biosTimerHandler;
}
#endif

#endif
void interrupt (far * far programVector(unsigned number))()
{
	return number < VECTORS ? programVectors[number] : vectorOf(number);
}

#ifndef PROFILER
/* the library's functions call this one, too */
void far setvect(int number, handler to)
{
	if (monitorRuns != 0)
		setMonitorVector2(number, to);
	else
		setVector(number, to);
}
#endif
#endif
