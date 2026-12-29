/* target: seg024 */
/* opts: -mm -O -d -Z -Y -r- */
/* VECTORS.C: the interrupt vectors of the debugger and of the program */
#include <dos.h>
#include "VECTORS.H"
#include "HWBREAK.H"
#include "TOOLS.H"

/* variables that the headers declare */
handler keyboardBefore;
handler earliestVectors[VECTORS];
handler ownVectors[VECTORS];
handler programVectors[VECTORS];

#define INT_DIVIDE	0
#define INT_STEP	1
#define INT_NMI		2
#define INT_BREAKPOINT	3
#define INT_KEYBOARD	9
#define INT_BREAK	0x1B
#define INT_DOS		0x21
#define INT_ERROR	0x24
#define TABLE_BYTES	(VECTORS * sizeof(handler))

/* functions of the monitor. Two set a vector; what makes them different is not known */
#define MONITOR_SET	0x11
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

void far pascal setMonitorVector(int number, handler to)
{
	_DX = FP_SEG(to);
	_CX = FP_OFF(to);
	_AL = number;
	_BX = MONITOR_SET;
	geninterrupt(MONITOR);
}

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
	saveVectors(earliestVectors);
	keyboardBefore = earliestVectors[INT_KEYBOARD];
	realDos = earliestVectors[INT_DOS];
	if (!monitorRuns) {
		setVector(INT_DIVIDE, (handler)divideHandler);
		setVector(INT_STEP, (handler)stepHandler);
		if (!noNmi)
			setVector(INT_NMI, (handler)nmiHandler);
		setVector(INT_BREAKPOINT, (handler)breakpointHandler);
	}
	if (monitorRuns != 0) {
		switchMonitor(0);
		setMonitorVector(INT_DIVIDE, (handler)divideHandler);
		setMonitorVector(INT_STEP, (handler)stepHandler);
		if (!noNmi)
			setMonitorVector(INT_NMI, (handler)nmiHandler);
		setMonitorVector(INT_BREAKPOINT, (handler)breakpointHandler);
		ownVectors[INT_KEYBOARD] = keyboardHandler;
		ownVectors[INT_BREAK] = breakHandler;
	}
	/* match: with (long) the offset is loaded into DX */
	openHardwareDebugger((void far *)(long)hardwareStopHandler);
	saveVectors(programVectors);
	movmem(programVectors, savedVectors, 4 * sizeof(handler));
	setvect(INT_BREAK, breakHandler);
	ctrlbrk(keepRunning);
	useNumberedCalls();
	setvect(INT_ERROR, (handler)int24Handler);
	if (!monitorRuns) {
		setVector(INT_ERROR, (handler)int24Handler);
		programVectors[INT_KEYBOARD] = keyboardHandler;
		setVector(INT_KEYBOARD, (handler)keyboardHandler);
		programVectors[INT_DOS] = dosHandler;
	}
	saveVectors(ownVectors);
}

/* at the end. bug: does nothing when the offset of the first vector at the start was a multiple of 256; this
   byte is taken as the sign that the table has been filled */
void far restoreStartVectors(void)
{
	if (*(char *)earliestVectors != 0)
		restoreVectors(earliestVectors);
}

void far useOwnVectors(void)
{
	switchMonitor(0);
	restoreVectors(ownVectors);
}

void far useProgramVectors(void)
{
	restoreVectors(programVectors);
	switchMonitor(1);
}

void far saveProgramVectors(void)
{
	saveVectors(programVectors);
}

/* the vectors for a program that is started again */
void far resetProgramVectors(void)
{
	movmem(earliestVectors, programVectors, sizeof(handler));
	movmem(savedVectors, programVectors, 4 * sizeof(handler));
	movmem(earliestVectors + 4, programVectors + 4, TABLE_BYTES - 4 * sizeof(handler));
	if (!monitorRuns) {
		programVectors[INT_KEYBOARD] = keyboardHandler;
		programVectors[INT_DOS] = dosHandler;
	}
	hookProgramKeyboard();
}

void interrupt (far * far programVector(unsigned number))()
{
	return number < VECTORS ? programVectors[number] : vectorOf(number);
}

/* the library's functions call this one, too */
void far setvect(int number, handler to)
{
	if (monitorRuns != 0)
		setMonitorVector2(number, to);
	else
		setVector(number, to);
}
