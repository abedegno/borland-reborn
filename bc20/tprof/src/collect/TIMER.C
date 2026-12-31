/* tprof: seg009 */
/* opts: -mm -O -d -Z -k- -TjSMART -Tm5 */
/* tprof bc30 opts: -mm -O -d -Z -r- -k- -TjSMART -Tm5 -B */
/* tprof bc30: seg011 */
/* tprofw bc30: seg013_0000 */
/* tprofw bc30 opts: -mm -2 -O -d -Z -r- -k- -TjSMART -Tm5 -B */
/* also at: 000E 0245 025D 032E 0339 0396 039E 0530 060D 0932 09D9 09E3 09EB */
/* TIMER.C: the clock, and the changes between the profiler and the program. It is what HANDLERS.C and SWITCH.C are in Turbo
   Debugger, in one file.

   The clock in active mode is counter 0 of the 8253, which runs through all 65536 values between two ticks of the BIOS:
   readClock() puts the ticks above them, so its unit is 1/1193180 second. The time is read when the program goes on
   (startTicks) and as the first thing when it stops (endTicks).
   In passive mode the counter interrupts ticksPerSecond times a second, and timerHandler() has COLLECT.C look where the
   program is.

   In Turbo Profiler for Windows, WINDEBUG.DLL runs the program: resumeWindows(), and the time between startTicks and endTicks
   includes what Windows does to change over. resume() and the handlers for DOS (all but keyboardHandler()) are
   still in it, but nothing there uses them; of the handlers only timerHandler() is put in place.

   -TjSMART gives TASM the short form of AND with a 32-bit register */
#include <dos.h>
#include <errno.h>

/* match: in front of the headers, for Borland C++ 3.0 gives them their places in memory from the last to the first. For the older
   compiler their names have to give the order, too */
#ifndef BC30
extern long *clockTarget;		/* these first, for to that compiler their names are equal to startTicks and pspSS */
extern unsigned pspSP;
#endif
char cpuType;
long startTicks;
long endTicks;
long *clockTarget;
char measureFromHere;
unsigned readingCost;
char programRunning;
char programState;
#ifdef BC30
int stopChar;				/* what comes behind the state in a packet. Nothing reads it */
#else
char stopChar;
#endif
#ifdef TDW
unsigned stackAtStart;			/* SP when the program was let go on */
#endif
char far *inInterrupt;
unsigned stoppedStack, stoppedOffset;	/* SS and SP at the last stop; under the monitor they are not the program's */
long countsPerTick;			/* of the timer in passive mode */
unsigned exceptionNumber;
unsigned errorCode;
#ifdef TDW
char costKnown;				/* findReadingCost() has run */
#else
char reportedFlow;
#endif
unsigned pspSS, pspSP;			/* PSP_STACK after the program was loaded */
long countsForBios;			/* since the BIOS had its last tick */
unsigned keptSP, savedSS;		/* the profiler's stack, while DOS loads the program */

#include "ACTIVITY.H"
#include "BREAKS.H"
#include "COLLECT.H"
#include "CONFIG.H"
#include "LOADPROG.H"
#include "OVERLAYS.H"
#include "REMOTE.H"
#include "RUN.H"
#include "SCREEN.H"
#include "SYMBOLS.H"
#include "TARGET.H"
#include "TIMER.H"
#include "TOOLS.H"
#include "VECTORS.H"
#ifdef TDW
#include "WINDEBUG.H"
#endif

#ifdef TDW				/* after 386 instructions: the processor that the compiler's own code is for */
#define COMPILED_FOR	.286
#else
#define COMPILED_FOR	.8086
#endif
#define PIC		0x20		/* the interrupt controller */
#define PIC_READ_IRR	0x0A		/* makes PIC give the interrupts that wait */
#define TIMER_COUNT	0x40
#define TIMER_MODE	0x43
#define TIMER_LATCH	0		/* counter 0: keep the count for two reads */
#define TIMER_RATE	0x34		/* counter 0, two bytes, mode 2: counts by one */
#define TIMER_SQUARE	0x36		/* mode 3, the usual one: counts by two */
#define TIMER_CLOCK	1193180L	/* counts per second */
#define TIMER_ROUND	0x10000L	/* counts between the ticks that the BIOS expects */
#define END_OF_INTERRUPT 0x20		/* tells PIC that the interrupt has been dealt with */
#define KEYBOARD_DATA	0x60
#define SPEAKER		0x61		/* bit 1: the loudspeaker is on. bit 7: the keyboard's data have been read */
#define KEY_BREAK	0x70		/* a scan code that counts as the interrupt key while the profiler runs */
#define PC_AT_MODEL	0xFC		/* the computer's model, a byte of the BIOS */
#define PASSIVE_IRQS	0x1A		/* OTHER_IRQS without the timer */
#define PSP_STACK	0x2E		/* in a PSP: SP and SS at the last call of DOS */
#define TF_HIGH		1		/* the trap flag, in the high byte of the flags */

/* what the other machine says when the program has stopped, or something has to be counted */
#define arrivedState	reply.data[0]		/* PS_ */
#define arrivedSysreq	reply.data[16]		/* stoppedBySysreq */
#define PS_INTERRUPT	0x14			/* an interrupt has been measured */
#define PS_FILE		0x15			/* DOS has done something with a file */
#define PS_SAMPLE	0x13			/* a tick in passive mode */
struct stopPacket {
	address at;
	char returns;				/* RETURNS_, or -1 */
	long time;
	unsigned flags, ss, sp;
};
struct overlayPacket {
	unsigned offset, segment;
	char kind;
	long time;
};
#define stopped		(*(struct stopPacket *)(reply.data + 1))
#define overlay		(*(struct overlayPacket *)(reply.data + 1))
#define file		((int *)(reply.data + 1))

struct runRequest {
	char command;				/* R_RUN */
	address at;
	unsigned flags;
};
#define request		(*(struct runRequest *)send.data)

extern unsigned _psp;
char inDebugger = 1;
char breakWanted = 0;
char lastScanCode = 0;			/* that was taken from the program; 0: none */
static unsigned far *biosTicks = (unsigned far *)0x0040006CL;

/* the time goes to clockTarget: the BIOS's ticks above, and below them what has gone of the next one. If the interrupt of
   the timer waits already and the counter has just begun again, the BIOS lacks a tick. Keeps all registers */
void far readClock(void)
{
	asm	pushf
	asm	cli
	asm	push	ax
	asm	push	bx
	asm	push	dx
	asm	xor	al, al
	asm	out	TIMER_MODE, al
	asm	jmp	short $+2
	asm	in	al, TIMER_COUNT
	asm	jmp	short $+2
	asm	mov	dl, al
	asm	in	al, TIMER_COUNT
	asm	mov	dh, al
	asm	dec	dx			/* it counts down, from 0, which is 65536 */
	asm	not	dx
	asm	mov	ax, dx
	asm	push	es
	asm	les	bx, DGROUP:biosTicks
	asm	mov	dx, es:[bx]
	asm	pop	es
	asm	mov	bx, DGROUP:clockTarget
	asm	mov	[bx], ax
	asm	mov	al, PIC_READ_IRR
	asm	out	PIC, al
	asm	jmp	short $+2
	asm	in	al, PIC
	asm	and	al, 1
	asm	je	noTick
	asm	mov	ax, [bx]
	asm	cmp	ah, 80h
	asm	ja	noTick
	asm	inc	dx
noTick:
	asm	mov	[bx + 2], dx
	asm	pop	dx
	asm	pop	bx
	asm	pop	ax
	asm	popf
}

/* before the program runs */
static void near toProgram(void)
{
	if (regsOfDebuggee.flags.trap)
		maskKeyboard();
	asm	cli
#ifndef TDW
	if (monitorRuns != 0) {
		useProgramVectors();
		asm	cli
		switchMonitor(1);
	}
	asm	mov	es, DGROUP:_psp		/* the program ends with the stack that it was loaded with */
	asm	mov	ax, DGROUP:pspSP
	asm	mov	es:[PSP_STACK], ax
	asm	mov	ax, DGROUP:pspSS
	asm	mov	es:[PSP_STACK + 2], ax
#endif
}

/* after it has stopped */
static void near toProfiler(void)
{
	if (programState != PS_BREAKPOINT && programState != PS_STEP) {
		asm	in	al, SPEAKER		/* the loudspeaker off */
		asm	and	al, 0FDh
		asm	out	SPEAKER, al
	}
#ifndef TDW
	if (monitorRuns != 0) {
		saveProgramVectors();
		useOwnVectors();
		switchMonitor(0);
	}
#endif
	asm	mov	al, byte ptr cs:_oldMask
	asm	out	PIC_MASK, al
	unmaskKeyboard();
}

/* the program has stopped, because of AL. On the stack are the return address of this function, AX, and the return
   address and flags of the interrupt */
void far stop(void)
{
	asm	pop	di			/* the compiler pushed them */
	asm	pop	si
	asm	push	ds
	asm	push	dx
	asm	mov	dx, DGROUP
	asm	mov	ds, dx
	if (programRunning == 0) {			/* the profiler's own interrupt: is ignored */
		asm	cmp	DGROUP:monitorRuns, 0
		asm	pop	dx
		asm	pop	ds
		asm	pop	ax
		asm	pop	ax
		asm	mov	al, byte ptr cs:_oldMask
		asm	out	PIC_MASK, al
		asm	pop	ax
		asm	iret			/* bug (read, not run): without a jump here, a program under the monitor returns the same way */
		asm	push	bx
		asm	mov	bx, MONITOR_RETURN
		asm	int	MONITOR
	}
	programRunning = 0;
	if (measureFromHere != 0) {
		clockTarget = &endTicks;
		readClock();
		measureFromHere = 0;
	}
	asm	push	ax
	asm	in	al, PIC_MASK
	asm	mov	byte ptr cs:_oldMask, al
	asm	or	al, OTHER_IRQS
	asm	out	PIC_MASK, al
	asm	pop	ax
	asm	sti
	asm	mov	DGROUP:programState, al
	inDebugger = 1;
	asm	mov	al, END_OF_INTERRUPT	/* in case it is one of the interrupt controller's */
	asm	out	PIC, al
	if (cpuType >= 3) {
		asm	.386
		asm	mov	word ptr DGROUP:REGS_FS, fs
		asm	mov	word ptr DGROUP:REGS_GS, gs
		asm	mov	dword ptr DGROUP:regsOfDebuggee.eax, eax
		asm	mov	dword ptr DGROUP:regsOfDebuggee.ebx, ebx
		asm	mov	dword ptr DGROUP:regsOfDebuggee.ecx, ecx
		asm	mov	dword ptr DGROUP:regsOfDebuggee.edx, edx
		asm	mov	dword ptr DGROUP:regsOfDebuggee.esi, esi
		asm	mov	dword ptr DGROUP:regsOfDebuggee.edi, edi
		asm	mov	dword ptr DGROUP:regsOfDebuggee.ebp, ebp
		asm	mov	dword ptr DGROUP:regsOfDebuggee.esp, esp
		asm	COMPILED_FOR
	} else {
		asm	mov	word ptr DGROUP:regsOfDebuggee.ebx, bx
		asm	mov	word ptr DGROUP:regsOfDebuggee.ecx, cx
		asm	mov	word ptr DGROUP:regsOfDebuggee.ebp, bp
		asm	mov	word ptr DGROUP:regsOfDebuggee.esi, si
		asm	mov	word ptr DGROUP:regsOfDebuggee.edi, di
	}
	asm	mov	word ptr DGROUP:REGS_SS, ss
	asm	mov	DGROUP:stoppedStack, ss
	asm	mov	word ptr DGROUP:REGS_ES, es
	asm	pop	word ptr DGROUP:regsOfDebuggee.edx
	asm	pop	word ptr DGROUP:REGS_DS
	asm	pop	ax
	asm	pop	ax
	asm	pop	word ptr DGROUP:regsOfDebuggee.eax
	if (programState == PS_EXCEPTION) {
		asm	pop	DGROUP:exceptionNumber
		asm	pop	DGROUP:errorCode
	}
	asm	pop	word ptr DGROUP:regsOfDebuggee.ip
	asm	pop	word ptr DGROUP:REGS_CS
	asm	pop	word ptr DGROUP:REGS_FLAGS
	asm	mov	word ptr DGROUP:regsOfDebuggee.esp, sp
	asm	mov	DGROUP:stoppedOffset, sp
	asm	mov	es, dx
	if (!monitorRuns || !*inInterrupt) {
		asm	mov	ss, dx
		asm	mov	sp, DGROUP:ownSP
	}
	asm	xor	bp, bp
	if (monitorRuns != 0) {
		asm	mov	bx, MONITOR_GET_STACK
		asm	int	MONITOR
		asm	mov	word ptr DGROUP:REGS_SS, dx
		asm	.386
		asm	mov	dword ptr DGROUP:regsOfDebuggee.esp, eax
		asm	COMPILED_FOR
	}
	toProfiler();
	reachedBreakpoint();
}

/* INT 21h while the program runs. When DOS is free afterwards, the interrupt key can stop the program */
void far dosHandler(void)
{
	asm	sti
	asm	pushf
	asm	pushf
	asm	inc	byte ptr cs:depth
	asm	popf
	asm	call	dword ptr cs:_realDos
	asm	pushf
	asm	cli
	asm	dec	byte ptr cs:depth
	asm	jne	inDos
	asm	push	ds
	asm	push	ax
	asm	mov	ax, DGROUP
	asm	mov	ds, ax
	asm	cmp	DGROUP:programRunning, 0
	asm	je	noBreak
	asm	cmp	DGROUP:breakWanted, 0
noBreak:
	asm	pop	ax
	asm	pop	ds
	asm	je	inDos
	asm	popf
	asm	push	ax
	asm	mov	al, PS_BREAK_KEY2
	asm	call	far ptr stop
inDos:
	asm	push	ds
	asm	push	ax
	asm	mov	ax, DGROUP
	asm	mov	ds, ax
	asm	pop	ax
	asm	pop	ds
	asm	pop	word ptr cs:dosFlags	/* DOS's flags go to those that the interrupt has pushed */
	asm	push	ax
	asm	push	bp
	asm	mov	bp, sp
	asm	mov	ax, word ptr cs:dosFlags
	asm	mov	[bp + 8], ax
	asm	pop	bp
	asm	pop	ax
	asm	iret
	asm	public	_realDos
	/* match: the first three have no values, the others have. TASM ends its record of data at the first and begins the next at the others,
	   and the order of the relocations in the three programs shows where */
	asm	dosFlags	dw	?
	asm	depth		db	?	/* calls of DOS that the program is in */
	asm	_realDos	dd	?
	asm	unused		db	0
	asm	_biosModel	db	0
	asm	_oldMask	db	0	/* the interrupt controller's, for the program */
}

/* not 0: the program is in DOS */
int far dosDepth(void)
{
	asm	mov	al, byte ptr cs:depth
	asm	xor	ah, ah
	/* match: the answer is in AX, with no return */
}

#ifndef TDW
/* the key has been read */
static void near endKey(void)
{
	asm	in	al, SPEAKER
	asm	mov	ah, al
	asm	or	al, 80h
	asm	out	SPEAKER, al
	asm	mov	al, ah
	asm	out	SPEAKER, al
	asm	mov	al, END_OF_INTERRUPT
	asm	out	PIC, al
}

/* IRQ 1. The interrupt key stops the program; any other goes to the old handler, whose address is put on the stack.
   When DOS is at work, the key is only noted, and dosHandler() stops the program later; if it comes a second time
   DOS gets a Ctrl-Break, and the program is stopped when DOS answers that with INT 23h */
void far keyboardHandler(void)
{
	asm	sub	sp, 6
	asm	push	ax
	asm	push	ds
	asm	mov	ax, DGROUP
	asm	mov	ds, ax
	asm	push	bp
	asm	mov	bp, sp
	asm	mov	ax, [bp + 16]		/* the flags */
	asm	mov	[bp + 10], ax
	asm	mov	ax, word ptr DGROUP:keyboardBefore
	asm	mov	[bp + 6], ax
	asm	mov	ax, word ptr DGROUP:keyboardBefore + 2
	asm	mov	[bp + 8], ax
	asm	pop	bp
	asm	in	al, KEYBOARD_DATA
	asm	cmp	al, DGROUP:lastScanCode
	asm	jne	anotherKey
	asm	cmp	DGROUP:inDebugger, 0
	asm	je	anotherKey
	asm	push	ds			/* the same key again: not when the BIOS has some still */
	asm	push	ax
	asm	xor	ax, ax
	asm	mov	ds, ax
	asm	mov	ax, ds:[41Ah]
	asm	cmp	ax, ds:[41Ch]
	asm	pop	ax
	asm	pop	ds
	asm	je	anotherKey
	asm	call	near ptr endKey
	asm	jmp	short leave
anotherKey:
	asm	mov	DGROUP:lastScanCode, al
	asm	test	al, 80h
	asm	je	pressed
	asm	mov	DGROUP:lastScanCode, 0
pressed:
	asm	cmp	al, DGROUP:interruptKey
	asm	je	testShifts
	asm	cmp	DGROUP:inDebugger, 0
	asm	je	toOldHandler
	asm	cmp	al, KEY_BREAK
	asm	jne	toOldHandler
testShifts:
	asm	push	word ptr DGROUP:interruptShifts
	asm	mov	ax, 40h
	asm	mov	ds, ax
	asm	pop	ax
	asm	mov	ah, ds:[17h]
	asm	and	ah, 0Fh
	asm	cmp	al, ah
	asm	jne	toOldHandler
	asm	call	near ptr endKey
	asm	mov	ax, DGROUP
	asm	mov	ds, ax
	asm	cmp	DGROUP:inDebugger, 0
	asm	jne	note
	asm	cmp	byte ptr cs:depth, 0
	asm	je	stopNow
	asm	cmp	DGROUP:breakWanted, 0
	asm	jne	secondTime
note:
	asm	inc	DGROUP:breakWanted
	asm	inc	DGROUP:ctrlBreakHit
leave:
	asm	pop	ds
	asm	pop	ax
	asm	add	sp, 6
	asm	iret
stopNow:
	asm	pop	ds
	asm	pop	ax
	asm	add	sp, 6
	asm	push	ax
	asm	mov	al, PS_BREAK_KEY2
	asm	call	far ptr stop
toOldHandler:
	asm	pop	ds
	asm	pop	ax
	asm	iret
secondTime:
	asm	mov	DGROUP:breakWanted, 0
	asm	pushf
	asm	call	dword ptr DGROUP:debuggerVectors + 1Bh * 4
	asm	xor	ax, ax
	asm	push	es
	asm	mov	es, ax
	asm	mov	es:[23h * 4 + 2], cs
	asm	mov	word ptr es:[23h * 4], offset breakKeyHandler
	asm	pop	es
	asm	jmp	short leave
}
#endif

/* INT 23h. DOS has called it, and is left for ever */
void far breakKeyHandler(void)
{
	asm	add	sp, 6
	asm	push	ax
	asm	mov	al, PS_BREAK_KEY
	asm	call	far ptr stop
}

/* INT 1. The instruction that was behind an INT 3 has run: the usual case, which is dealt with here at once. The INT 3
   comes back, and the program goes on with the clock from here, without a change to the profiler's stack */
void far stepHandler(void)
{
	asm	push	ds
	asm	push	dx
	asm	mov	dx, DGROUP
	asm	mov	ds, dx
	asm	push	ax
	if (!monitorRuns) {
		asm	push	bx
		asm	push	es
		asm	les	bx, dword ptr DGROUP:stepAt
		asm	mov	al, es:[bx]
		asm	cmp	al, DGROUP:originalByte
		asm	jne	unexpected
		asm	mov	byte ptr es:[bx], INT3
		unmaskKeyboard();
		asm	mov	bx, sp
		asm	and	byte ptr ss:[bx + 15], not TF_HIGH	/* in the flags that IRET takes */
		regsOfDebuggee.flags.trap = 0;
		stepping = 0;
		clockTarget = &startTicks;
		measureFromHere = 1;
		asm	pop	es
		asm	pop	bx
		asm	pop	ax
		asm	pop	dx
		readClock();
		asm	pop	ds
		asm	iret
unexpected:
		asm	pop	es
		asm	pop	bx
	}
	asm	pop	ax
	asm	pop	dx
	asm	pop	ds
	asm	push	ax
	asm	mov	al, PS_STEP
	asm	call	far ptr stop
}

void far breakpointHandler(void)
{
	asm	push	ax
	asm	mov	al, PS_BREAKPOINT
	asm	call	far ptr stop
}

/* DOS comes here when the program has ended: its PSP has this address */
void far programTerminated(void)
{
	asm	mov	ax, DGROUP
	asm	mov	ds, ax
	asm	mov	ax, DGROUP:_psp
	asm	mov	ss, ax
	asm	mov	sp, 100h
	asm	mov	bp, sp
	asm	push	ax
	asm	mov	al, PS_ENDED
	asm	push	es
	asm	push	bx
	asm	les	bx, DGROUP:inInterrupt
	asm	mov	byte ptr es:[bx], 0
	asm	pop	bx
	asm	pop	es
	asm	call	far ptr stop
}

/* ---- the program on the other machine */

#ifndef TDW
/* it goes on after it has told something */
static void near answerRemote(void)
{
	send.length = 0;
	transmitWholePacket();
}
#endif

void far callTarget(void)
{
	stepping = 0;
	if (ctrlBreakHit != 0) {
		ctrlBreakHit = breakWanted = 0;
		programState = PS_BREAK_KEY2;
		startTicks = endTicks + readingCost + 1;
		reachedBreakpoint();
	}
	target->goOn();
}

#ifndef TDW
/* lets the program run on the other machine, and deals with what comes from there. Does not return */
void far resumeRemote(void)
{
#ifdef BC30
	char hasStopped, goesOn;
	int answer;

#endif
	endTicks = startTicks = 0;
	send.length = 1 + sizeof(address) + sizeof(int) + 1;		/* one more than there is */
	request.command = R_RUN;
	request.at = programCounter;
	request.flags = FLAGS16;
	transmitWholePacket();
	for (;;) {
#ifdef BC30
		hasStopped = goesOn = 1;
#endif
		if (ctrlBreakHit != 0) {
			ctrlBreakHit = 0;
			breakWanted = 0;
			remoteStop();
		}
		if (!havePacket())
			continue;
		programState = arrivedState;
		stopChar = reply.data[1];
#ifdef BC30
		stoppedBySysreq = arrivedSysreq;
		answer = whatArrived();
		hasStopped = answer == AR_STOPPED;
		goesOn = answer == AR_GO_ON;
#endif
		if (programState == PS_OVERLAY) {
			endTicks = overlay.time;
			overlayMoved(overlay.kind, overlay.segment, overlay.offset);
			answerRemote();
			continue;
		}
#ifdef BC30
		if (hasStopped != 0) {
#endif
		if (programState == PS_INTERRUPT) {
			interruptPacket((remoteCall *)(reply.data + 1));
			answerRemote();
			continue;
		}
		if (programState == PS_FILE) {
			filePacket(file[0], file[1]);
			answerRemote();
			continue;
		}
		asm	mov	sp, DGROUP:ownSP
		asm	xor	bp, bp
		asm	push	bp
		asm	mov	bp, sp
		*(address *)&regsOfDebuggee.ip = stopped.at;	/* match: as programCounter it would still be in a register below */
		FLAGS16 = stopped.flags;
		if (programState == PS_SAMPLE) {
			programAt = programCounter;
			codeToStubSegment(&programAt);
			answerRemote();
#ifdef BC30
			sampleProgram();
		} else {
#else
			sampleProgram();
			continue;
		}
#endif
		programStack = stopped.ss;
		programSp = stopped.sp;
		reportedFlow = stopped.returns;
		endTicks = stopped.time;
		reachedBreakpoint();
#ifdef BC30
		}
		} else if (goesOn != 0)
			runRemote();
#endif
	}
}
#endif

/* goes on with the program */
void far resume(void)
{
	toProgram();
	if (cpuType >= 3) {
		asm	.386
		if (monitorRuns != 0) {
			asm	mov	dx, word ptr DGROUP:REGS_SS
			asm	mov	eax, dword ptr DGROUP:regsOfDebuggee.esp
			asm	mov	bx, MONITOR_SET_STACK
			asm	int	MONITOR
		}
		asm	mov	eax, dword ptr DGROUP:regsOfDebuggee.eax
		asm	mov	ebx, dword ptr DGROUP:regsOfDebuggee.ebx
		asm	mov	ecx, dword ptr DGROUP:regsOfDebuggee.ecx
		asm	mov	edx, dword ptr DGROUP:regsOfDebuggee.edx
		asm	mov	esi, dword ptr DGROUP:regsOfDebuggee.esi
		asm	mov	edi, dword ptr DGROUP:regsOfDebuggee.edi
		asm	mov	ebp, dword ptr DGROUP:regsOfDebuggee.ebp
		asm	mov	fs, word ptr DGROUP:REGS_FS
		asm	mov	gs, word ptr DGROUP:REGS_GS
		if (monitorRuns == 0) {
			asm	cli
			asm	mov	esp, dword ptr DGROUP:regsOfDebuggee.esp
			asm	COMPILED_FOR		/* match: after the brace it stops the optimiser */
		}
	} else {
		asm	mov	bp, word ptr DGROUP:regsOfDebuggee.ebp
		asm	mov	si, word ptr DGROUP:regsOfDebuggee.esi
		asm	mov	di, word ptr DGROUP:regsOfDebuggee.edi
		asm	mov	ax, word ptr DGROUP:regsOfDebuggee.eax
		asm	mov	bx, word ptr DGROUP:regsOfDebuggee.ebx
		asm	mov	cx, word ptr DGROUP:regsOfDebuggee.ecx
		asm	mov	dx, word ptr DGROUP:regsOfDebuggee.edx
	}
	if (monitorRuns != 0) {
		asm	push	bx
		asm	les	bx, DGROUP:inInterrupt
		asm	cmp	byte ptr es:[bx], 0
		asm	pop	bx
		asm	je	hasStack
		asm	mov	ss, DGROUP:stoppedStack
		asm	mov	sp, DGROUP:stoppedOffset
	} else {
		asm	mov	ss, word ptr DGROUP:REGS_SS
		asm	mov	sp, word ptr DGROUP:regsOfDebuggee.esp
	}
hasStack:
	asm	mov	es, word ptr DGROUP:REGS_ES
	inDebugger = 0;
	asm	push	word ptr DGROUP:REGS_FLAGS
	asm	push	word ptr DGROUP:REGS_CS
	asm	push	word ptr DGROUP:regsOfDebuggee.ip
	if (measureFromHere != 0) {
		clockTarget = &startTicks;
		readClock();
	}
	programRunning = 1;
	asm	cmp	DGROUP:monitorRuns, 0
	asm	mov	es, word ptr DGROUP:REGS_ES
	asm	mov	ds, word ptr DGROUP:REGS_DS
	asm	jne	byMonitor
	asm	iret
byMonitor:
	asm	push	bx
	asm	mov	bx, MONITOR_RETURN
	asm	int	MONITOR
}

#ifdef TDW
/* goOn() of localTarget: lets Windows run the program until something stops it. Does not return */
void far resumeWindows(void)
{
	if (!costKnown && profileMode == MODE_ACTIVE)
		findReadingCost();
	if (measureFromHere != 0) {
		clockTarget = &startTicks;
		readClock();
	}
	asm	mov	DGROUP:stackAtStart, sp
	programState = runToEvent();
	if (programState == PS_EXCEPTION) {
		exceptionNumber = eventSegment;
		errorCode = eventOffset;
	}
	asm	mov	sp, DGROUP:ownSP
	asm	mov	bp, 0
	asm	push	bp
	asm	mov	bp, sp
	if (measureFromHere != 0) {
		clockTarget = &endTicks;
		readClock();
		measureFromHere = 0;
	}
	reachedBreakpoint();
}
#endif

/* IRQ 0 in passive mode. The BIOS gets its ticks as often as it expects them, and COLLECT.C the place where the program is:
   not when the interrupt has come in the profiler itself */
void far timerHandler(void)
{
	asm	pop	di			/* the compiler pushed them */
	asm	pop	si
	asm	push	ds
	asm	push	ax
	asm	push	dx
	asm	mov	ax, DGROUP
	asm	mov	ds, ax
	if ((countsForBios = countsForBios + countsPerTick) >= TIMER_ROUND) {
		countsForBios -= TIMER_ROUND;
#ifdef TDW
		asm	pushf
		asm	call	dword ptr DGROUP:timerBefore
#else
		if (monitorRuns != 0) {
			asm	push	bx
			asm	mov	bl, MONITOR_CALL
			asm	mov	bh, 8
			asm	int	MONITOR
		} else {
			asm	pushf
			asm	call	dword ptr DGROUP:biosTimerHandler
		}
#endif
	} else {
		asm	sti
		asm	mov	al, 20h
		asm	out	PIC, al
	}
	asm	cli
	asm	pop	dx
	asm	pop	ax
	if (programRunning != 0) {
		programRunning = 0;
		asm	pop	word ptr DGROUP:REGS_DS
		if (cpuType >= 3) {
			asm	.386
			asm	mov	word ptr DGROUP:REGS_FS, fs
			asm	mov	word ptr DGROUP:REGS_GS, gs
			asm	mov	dword ptr DGROUP:regsOfDebuggee.eax, eax
			asm	mov	dword ptr DGROUP:regsOfDebuggee.ebx, ebx
			asm	mov	dword ptr DGROUP:regsOfDebuggee.ecx, ecx
			asm	mov	dword ptr DGROUP:regsOfDebuggee.edx, edx
			asm	mov	dword ptr DGROUP:regsOfDebuggee.esi, esi
			asm	mov	dword ptr DGROUP:regsOfDebuggee.edi, edi
			asm	mov	dword ptr DGROUP:regsOfDebuggee.ebp, ebp
			asm	mov	dword ptr DGROUP:regsOfDebuggee.esp, esp
			asm	COMPILED_FOR
		} else {
			asm	mov	word ptr DGROUP:regsOfDebuggee.eax, ax
			asm	mov	word ptr DGROUP:regsOfDebuggee.ebx, bx
			asm	mov	word ptr DGROUP:regsOfDebuggee.ecx, cx
			asm	mov	word ptr DGROUP:regsOfDebuggee.edx, dx
			asm	mov	word ptr DGROUP:regsOfDebuggee.ebp, bp
			asm	mov	word ptr DGROUP:regsOfDebuggee.esi, si
			asm	mov	word ptr DGROUP:regsOfDebuggee.edi, di
		}
		asm	mov	word ptr DGROUP:REGS_ES, es
		asm	mov	word ptr DGROUP:REGS_SS, ss
		asm	pop	word ptr DGROUP:regsOfDebuggee.ip
		asm	pop	word ptr DGROUP:REGS_CS
		asm	pop	word ptr DGROUP:REGS_FLAGS
		asm	mov	word ptr DGROUP:regsOfDebuggee.esp, sp
		asm	mov	ax, ds
		asm	mov	es, ax
#ifdef TDW
		asm	mov	ss, ax		/* the profiler's stack, 1K below what runToEvent() has in use */
		asm	mov	ax, DGROUP:stackAtStart
		asm	sub	ax, 400h
		asm	mov	sp, ax
		asm	mov	bp, 0
		asm	push	bp
		asm	mov	bp, sp
		asm	sti
		sampleProgram();
#else
		asm	cmp	DGROUP:monitorRuns, 0	/* the monitor may have changed the stack already */
		asm	je	ownStack
		asm	mov	dx, ss
		asm	cmp	ax, dx
		asm	je	stackDone
ownStack:
		asm	mov	ss, ax
		asm	mov	sp, DGROUP:ownSP
		asm	mov	bp, 0
stackDone:
		asm	sti
		if (monitorRuns != 0)
			switchMonitor(0);
		sampleProgram();
		if (monitorRuns != 0)
			switchMonitor(1);
#endif
		asm	cli
		asm	mov	bp, word ptr DGROUP:regsOfDebuggee.ebp
		asm	mov	si, word ptr DGROUP:regsOfDebuggee.esi
		asm	mov	di, word ptr DGROUP:regsOfDebuggee.edi
		asm	mov	es, word ptr DGROUP:REGS_ES
		asm	mov	dx, word ptr DGROUP:regsOfDebuggee.edx
		asm	mov	cx, word ptr DGROUP:regsOfDebuggee.ecx
		asm	mov	bx, word ptr DGROUP:regsOfDebuggee.ebx
		asm	mov	ax, word ptr DGROUP:regsOfDebuggee.eax
		asm	mov	es, word ptr DGROUP:REGS_ES
		asm	mov	ss, word ptr DGROUP:REGS_SS
		asm	mov	sp, word ptr DGROUP:regsOfDebuggee.esp
		asm	push	word ptr DGROUP:REGS_FLAGS
		asm	push	word ptr DGROUP:REGS_CS
		asm	push	word ptr DGROUP:regsOfDebuggee.ip
		asm	push	word ptr DGROUP:REGS_DS
		asm	cli
		programRunning = 1;
	}
#ifdef TDW
	asm	pop	ds
	asm	iret
#else
	asm	cmp	DGROUP:monitorRuns, 0
	asm	pop	ds
	asm	jne	byMonitor
	asm	iret
byMonitor:
	asm	push	bx
	asm	mov	bx, MONITOR_RETURN
	asm	int	MONITOR
#endif
}

/* interrupts per second; below 19 the timer runs as slowly as it can, 18.2 times. bug (seen by running): the divisor goes
   through an int, so from 19 to 36 countsPerTick is negative and the BIOS gets no ticks */
void far pascal setTimer(int rate)
{
	char low, high;
	long counts;

#ifndef BC30
	counts = rate;
#endif
	if ((counts = TIMER_CLOCK / rate) > 0xFFFFL) {
		rate = 0;
		countsPerTick = TIMER_ROUND;
	} else {
		rate = (int)counts;
		countsPerTick = rate;
	}
	low = rate & 0xFF;
	high = rate >> 8 & 0xFF;
	asm	mov	al, TIMER_SQUARE
	asm	out	TIMER_MODE, al
	asm	mov	al, low
	asm	out	TIMER_COUNT, al
	asm	mov	al, high
	asm	out	TIMER_COUNT, al
}

/* DOS's function to load a program without running it; -1 when it cannot, and errno is DOS's error then */
int far pascal exec(char *name, void *block)
{
	asm	mov	DGROUP:keptSP, sp
	asm	mov	DGROUP:savedSS, ss
	asm	mov	cx, DGROUP:_psp
	asm	mov	ax, ds
	asm	mov	es, ax
	asm	mov	bx, block
	asm	mov	dx, name
	asm	mov	ah, 4Bh
	asm	mov	al, 1
	asm	mov	ss, cx
	asm	mov	sp, 100h
	asm	int	21h
	asm	mov	dx, DGROUP
	asm	mov	ds, dx
	asm	cli
	asm	mov	ss, DGROUP:savedSS
	asm	mov	sp, DGROUP:keptSP
	asm	sti
	asm	mov	bp, sp
	asm	pushf
	asm	mov	es, DGROUP:_psp
	asm	mov	ax, es:[PSP_STACK]
	asm	mov	DGROUP:pspSP, ax
	asm	mov	ax, es:[PSP_STACK + 2]
	asm	mov	DGROUP:pspSS, ax
	asm	popf
	asm	jnc	ok
	asm	mov	cx, ax
	errno = _CX;
	return -1;
ok:
	return 0;
}

/* lets the hardware make another NMI. bug (read, not run): for Windows detectCpu() does not read the computer's model, so an AT
   is treated here as an XT */
void far allowNmi(void)
{
	if (noNmi != 0)
		return;
	asm	push	cx
	asm	cmp	byte ptr cs:_biosModel, PC_AT_MODEL
	asm	je	at
	asm	xor	al, al			/* PC and XT: port A0h turns the NMI off and on */
	asm	out	0A0h, al
	asm	mov	al, 80h
	asm	out	0A0h, al
	asm	mov	al, 48h
	asm	mov	cl, 20h
	asm	jmp	short toggle
at:
	asm	mov	al, 8Fh			/* AT: bit 7 of port 70h does */
	asm	out	70h, al
	asm	jmp	short $+2
	asm	in	al, 61h
	asm	mov	cl, 8
toggle:
	asm	or	al, cl
	asm	out	61h, al
	asm	jmp	short $+2
	asm	xor	al, cl
	asm	out	61h, al
	asm	mov	al, 0Fh
	asm	out	70h, al
	asm	pop	cx
}

/* sets cpuType and monitorRuns */
void far detectCpu(void)
{
#ifdef BC30
	static long unusedLong;		/* match: four bytes that nothing uses; only their place is known */
#endif
	static char descriptorTable[6];		/* its last byte is 0FFh on a 286. match: as a variable of the file it changes the
						   order of the relocations */

	monitorRuns = 0;
#ifndef TDW
	asm	mov	ax, 0FFFFh
	asm	mov	es, ax
	asm	mov	al, es:[0Eh]
	asm	mov	byte ptr cs:_biosModel, al
#endif
	asm	push	sp			/* the 286 and later push it as it was before */
	asm	pop	ax
	asm	cmp	ax, sp
	asm	je	protected
	asm	jmp	old
protected:
	asm	.386p
	asm	sgdt	fword ptr DGROUP:descriptorTable
	asm	cmp	byte ptr DGROUP:descriptorTable[5], 0FFh
	asm	jne	is386
	asm	mov	ax, 2
	asm	jmp	short known
is386:
	asm	mov	ax, 3
known:
	asm	cmp	ax, 3
	asm	jne	done
	asm	mov	edx, esp
	asm	and	esp, 0FFFFFFFCh
	asm	pushfd
	asm	pop	eax
	asm	mov	ecx, eax
	asm	xor	eax, 40000h		/* the 486's alignment check flag */
	asm	push	eax
	asm	popfd
	asm	pushfd
	asm	pop	eax
	asm	xor	eax, ecx
	asm	shr	eax, 18
	asm	and	eax, 1
	asm	mov	ax, 3
	asm	je	same
	asm	inc	ax
same:
	asm	push	ecx
	asm	popfd
	asm	mov	esp, edx
	asm	push	ax
#ifndef TDW
	asm	xor	bx, bx			/* INT 0FFh: the monitor takes it; without one it goes to noMonitor */
	asm	mov	es, bx
	asm	push	word ptr es:[3FCh]
	asm	push	word ptr es:[3FEh]
	asm	mov	word ptr es:[3FCh], offset noMonitor
	asm	mov	es:[3FEh], cs
	asm	mov	bx, MONITOR_DETECT
	asm	int	MONITOR
	monitorRuns = 1;
	asm	sub	sp, 6
	asm	noMonitor	label near
	asm	add	sp, 6			/* what the interrupt has pushed */
	asm	pop	word ptr es:[3FEh]
	asm	pop	word ptr es:[3FCh]
#endif
	asm	pop	ax
	asm	jmp	short done
	asm	COMPILED_FOR
old:
	asm	mov	ax, 1
	asm	mov	cl, 32			/* the 186 shifts by 32 & 31 */
	asm	shl	ax, cl
done:
	cpuType = _AL;
}

/* the program's overlay manager calls this: AX and ES:BX tell what it has done */
void far overlayHook(void)
{
	asm	push	ax
	asm	in	al, PIC_MASK
	asm	mov	byte ptr cs:_oldMask, al
	asm	or	al, PASSIVE_IRQS
	asm	out	PIC_MASK, al
	asm	pop	ax
	asm	push	es
	asm	push	ds
	asm	push	bp
	asm	mov	dx, DGROUP
	asm	mov	ds, dx
	asm	push	ax
	if (!profileMode) {
		measureFromHere = 1;
		clockTarget = &endTicks;
		readClock();
		asm	mov	al, byte ptr cs:_oldMask
		asm	or	al, 1			/* the timer */
		asm	out	PIC_MASK, al
	}
	asm	pop	ax
	programRunning = 0;
	asm	mov	word ptr DGROUP:REGS_SS, ss
	asm	mov	word ptr DGROUP:regsOfDebuggee.esp, sp
	asm	cmp	DGROUP:monitorRuns, 0
	asm	jne	hasStack
	asm	mov	ss, dx
	asm	mov	sp, DGROUP:ownSP
hasStack:
	asm	xor	bp, bp
	asm	push	es
	asm	push	bx
	asm	push	ax
	programState = PS_OVERLAY;
	toProfiler();
	asm	pop	ax
	asm	pop	bx
	asm	pop	es
	overlayMoved(_AX, _ES, _BX);
	toProgram();
	if (!monitorRuns) {
		asm	mov	ss, word ptr DGROUP:REGS_SS
		asm	mov	sp, word ptr DGROUP:regsOfDebuggee.esp
	}
	asm	sti
	asm	cmp	DGROUP:monitorRuns, 0
	asm	pop	bp
	programRunning = 1;
	asm	pop	ds
	asm	pop	es
	asm	je	done
	asm	mov	bx, MONITOR_RESUME
	asm	int	MONITOR
done:	;
}

/* tells the monitor of the overlay manager's pointer to a routine for debuggers, which overlayHook() is to be */
void far pascal setMonitorOverlayHook(void far *pointer)
{
	asm	les	di, pointer
	asm	mov	ax, offset overlayHook
	asm	mov	dx, cs
	asm	mov	bx, MONITOR_SET_CALL
	asm	int	MONITOR
}

void far nmiHandler(void)
{
	asm	push	ax
	asm	push	dx
	asm	pop	dx
	asm	mov	al, PS_NMI
	asm	call	far ptr stop
}

/* the monitor comes here with an exception of the processor */
void far exceptionHandler(void)
{
	asm	push	ax
	asm	mov	al, PS_EXCEPTION
	asm	call	far ptr stop
}

void far divideHandler(void)
{
	asm	push	ax
	asm	mov	al, PS_DIVIDE
	asm	call	far ptr stop
}

void far setErrorHandler(void)
{
	asm	mov	cx, offset exceptionHandler
	asm	mov	dx, cs
	asm	mov	bx, MONITOR_SET_ERROR
	asm	int	MONITOR
}

/* the flags for a program that starts: the profiler's, with interrupts */
void far setStartFlags(void)
{
	asm	pushf
	asm	pop	ax
	asm	and	ax, 0F02Ah		/* without the arithmetic flags, trap, interrupts and direction */
	asm	mov	word ptr DGROUP:REGS_FLAGS, ax
	regsOfDebuggee.flags.interrupts = 1;
}

/* ---- the timer as the BIOS has it, and as the clock needs it: 65536 counts between two ticks in both */

void far useTimerForBios(void)
{
	asm	cli
	asm	mov	al, TIMER_SQUARE
	asm	out	TIMER_MODE, al
	asm	jmp	short $+2
	asm	mov	al, 0
	asm	out	TIMER_COUNT, al
	asm	jmp	short $+2
	asm	out	TIMER_COUNT, al
	asm	sti
}

void far useTimerForClock(void)
{
	asm	cli
	asm	mov	al, TIMER_RATE
	asm	out	TIMER_MODE, al
	asm	jmp	short $+2
	asm	mov	al, 0
	asm	out	TIMER_COUNT, al
	asm	jmp	short $+2
	asm	out	TIMER_COUNT, al
	asm	sti
}

/* ---- how long the clock itself takes */

/* readClock() once more, for findReadingCost(): it takes as long, but does not correct the ticks. In AL bit 0 is 1 when the
   timer's interrupt waits */
void far readClockHere(void)
{
	asm	pushf
	asm	cli
	asm	push	ax
	asm	push	bx
	asm	push	dx
	asm	xor	al, al
	asm	out	TIMER_MODE, al
	asm	jmp	short $+2
	asm	in	al, TIMER_COUNT
	asm	jmp	short $+2
	asm	mov	dl, al
	asm	in	al, TIMER_COUNT
	asm	mov	dh, al
	asm	dec	dx
	asm	not	dx
	asm	mov	ax, dx
	asm	push	es
	asm	les	bx, DGROUP:biosTicks
	asm	mov	dx, es:[bx]
	asm	pop	es
	asm	mov	bx, DGROUP:clockTarget
	asm	mov	[bx], ax
	asm	mov	al, PIC_READ_IRR
	asm	out	PIC, al
	asm	jmp	short $+2
	asm	in	al, PIC
	asm	and	al, 1
	asm	je	noTick
noTick:
	asm	mov	[bx + 2], dx
	asm	pop	dx
	asm	pop	bx
	asm	pop	bx			/* AX is the answer */
	asm	popf
}

#ifdef TDW
#define BIOS_SEGMENT	0x40
#define BIOS_TICKS	0x6C

/* a program that stops at once */
void far stopAtOnce(void)
{
	asm	int	3
}

/* measures what is between two readings when the program does nothing: Windows runs stopAtOnce(). Again, when a tick was near */
void far findReadingCost(void)
{
	static struct regs kept;
	char tick;

	biosTicks = (unsigned far *)(((long)lowSelector(BIOS_SEGMENT) << 16) + BIOS_TICKS);
	kept = regsOfDebuggee;
	*(void (far **)(void))&programCounter = stopAtOnce;
	measureFromHere = 1;
	useTimerForClock();
	do {
		tick = 0;
		clockTarget = &endTicks;
		asm	cli
		readClockHere();
		programRunning = 0;
		runToEvent();
		clockTarget = &startTicks;
		readClockHere();
		asm	and	al, 1
		asm	mov	tick, al
		asm	sti
	} while (tick != 0);
	readingCost = (int)startTicks - (int)endTicks;
	useTimerForBios();
	costKnown = 1;
	regsOfDebuggee = kept;
}
#else
/* measures what is between two readings when the program does nothing: instructions like those that resume() has behind
   the first one and stop() before the second. Again, when a tick was near */
void far findReadingCost(void)
{
	char tick;

	if (linkOpen == 0) {
		measureFromHere = 1;
		useTimerForClock();
		do {
			tick = 0;
			clockTarget = &endTicks;
			asm	cli
			readClockHere();
#ifdef BC30
			programRunning = 0;
#endif
			asm	push	ax
			asm	pop	ax
			asm	mov	dx, DGROUP
			asm	mov	ds, dx
#ifndef BC30
			programRunning = 0;
#endif
			asm	cmp	DGROUP:monitorRuns, 0
			asm	mov	ax, word ptr DGROUP:REGS_DS
			asm	je	noMonitorHere
			asm	xor	di, di		/* the monitor's part of it */
			asm	mov	ax, 8000h
			asm	mov	es, ax
			asm	mov	bx, MONITOR_PEEK
			asm	int	MONITOR
			asm	xor	di, di
			asm	mov	es, ax
			asm	mov	bx, MONITOR_PEEK
			asm	int	MONITOR
			asm	push	ax
			asm	pop	ax
			asm	push	ax
			asm	pop	ax
			asm	push	ax
			asm	pop	ax
			asm	push	ax
			asm	pop	ax
			asm	push	ax
			asm	pop	ax
			asm	push	ax
			asm	pop	ax
			asm	push	ax
			asm	pop	ax
noMonitorHere:
			clockTarget = &startTicks;
			readClockHere();
			asm	and	al, 1
			asm	mov	tick, al
			asm	sti
		} while (tick != 0);
		readingCost = (int)startTicks - (int)endTicks;
		useTimerForBios();
	}
}
#endif

/* the stack to use when the monitor stops the program in an interrupt that is measured, before any other is known */
void far keepOwnStack(void)
{
	asm	mov	DGROUP:stoppedStack, ss
	asm	mov	DGROUP:stoppedOffset, sp
}
