/* target: seg041_0322 */
/* part: 0322-0A40 */
/* tdw: seg002_10E8 */
/* td286: seg012_01C2 */
/* td286 part: 01C2-075B */
/* td286 bc30: seg012_01C6 */
/* td286 bc30 part: 01C6-077C */
/* td286 opts: -zCHANDLERS_TEXT -TjNOSMART -Tm5 */
/* opts: -zCHANDLERS_TEXT -mm -O -d -Y -Z -TjSMART -Tm5 */
/* td bc30: seg040_0323 */
/* td bc30 part: 0323-0A5F */
/* td bc30 opts: -zCHANDLERS_TEXT -mm -O -d -Y -Z -B -TjSMART -Tm5 */
/* tdw opts: -zCHANDLERS_TEXT -mm -2 -WS -O -d -Z -v -Fc -B -TjSMART -Tm5 */
/* tdw bc30: seg039_06AC */
/* tdw bc30 opts: -mm -2 -WS -O -d -Z -v -Fc -B -TjSMART -Tm5 */
/* SWITCH.C: changes between the debugger and the program, and finds out what the processor is. HANDLERS.C has the
   handlers of the program's interrupts; its code is in the same segment.
   -TjSMART gives TASM the short form of AND with a 32-bit register; ../tdremote was made with NOSMART */
#include <dos.h>
#include <errno.h>
#include "BREAKS.H"
#include "SCREEN.H"
#include "TARGET.H"
#include "RUN.H"
#include "LOADPROG.H"
#include "REMOTE.H"
#include "HWBREAK.H"
#include "TOOLS.H"
#ifdef TDW
#include "WINAPI.H"
#include "WINDEBUG.H"
#endif
#ifdef TD286
#include "PROTECT.H"
#endif

/* variables that the headers declare */
char programState;
int codeAtExit;
char wordsKept, cpuType;
#if defined(TDW) || defined(TD286) || defined(BC30)
unsigned exceptionNumber, errorCode;
#else
unsigned stackedCodes[2];
#endif

#if defined(BC30) && !defined(TD286)
/* RUN.C has them */
extern char onStopPoint;		/* one instruction runs with the breakpoints away, and then the program */
extern handler fpuHandlerAtStart;
#endif

#define SPEAKER		0x61		/* bit 1: the loudspeaker is on */
#define EMULATOR_INT	0x34
#define DOS		0x21
#define PIC		0x20		/* the interrupt controller */
#define END_OF_INTERRUPT 0x20		/* tells it that the interrupt has been dealt with */
#define DOS_LOAD	0x4B		/* with AL = 1: loads a program and does not run it */
#define START_FLAGS	0B02Ah		/* the bits of the debugger's flags that a program starts with */

/* functions of the monitor that only this file uses; VECTORS.H has the others */
#define MONITOR_ARM_BREAKS	0x21
#define MONITOR_FPU		0x27	/* AL: FPU_SAVE or FPU_RESTORE */
#define FPU_SAVE		0x36
#define FPU_RESTORE		0x26

#define INSTRUCTION_INT		0xCD

/* what the other machine says when the program has stopped */
struct stopPacket {
	unsigned char length;
	char state;			/* PS_ */
	char unused;
	union {
		int exitCode;
		unsigned overlayOffset;		/* when STATE is PS_OVERLAY, and then the next two have a meaning */
	} u;
	char fpuType;
	unsigned overlaySegment;
	int event;			/* the kind: what the program's overlay manager has done */
	char sysreq;
};

#define arrived		(*(struct stopPacket *)&reply)	/* what has arrived (REMOTE.H) */
#ifdef TD286				/* match: names for the order of the variables, as in RUN.H */
#define descriptorTable	globalDescriptors
#define savedSS		ourSS
#endif
#if defined(BC30) && !defined(TD286)	/* match: the other order in memory */
static unsigned keptSP, savedSS;
static unsigned control;
static char descriptorTable[6];
#else
static char descriptorTable[6];		/* what SGDT stores: its last byte is 0FFh on a 286 */
#ifndef TD286
static unsigned control;			/* the control word of the 8087 */
#endif
static unsigned keptSP;		/* a stack that is taken again later */
static unsigned savedSS;
#endif
extern unsigned char far oldMask, far biosModel;	/* HANDLERS.C, in its code */

#if !defined(TDW) || !defined(BC30)	/* 3.0's debugger for Windows has only resumeWindows() */
/* all that has to be set before the program runs */
void far startProgram(void)
{
	restoreEmsMap();
	if (!(regsOfDebuggee.flags.trap && runsByLines()) && !onStopPoint && programState != PS_OVERLAY && !callRuns)
		plantBreakpoints();
	if (!reloadingPart && !callRuns && hasHardware != 0)
		activateHardwareBreaks();
	if (monitorRuns != 0) {
		_BX = MONITOR_ARM_BREAKS;
		geninterrupt(MONITOR);
	}
	if (regsOfDebuggee.flags.trap)
		maskKeyboard();
	allowNmi();
	disable();
#if !defined(TDW) && !defined(TD286)	/* in TD286.EXE the part in real mode has the program's PSP and its vectors */
	switchPsp(pspNow);
	useProgramVectors();
#endif
	setdta(currentDta);
}

#endif

/* breakpoints go away, but the count of the temporary one (from 3.0 on its group), which that sets to 0, is still wanted where it
   does not end the run */
#ifdef BC30
#define OR_RUNS_TO_ADDRESS	|| runsToAddress()
#else
#define OR_RUNS_TO_ADDRESS
#endif
#define LIFT_BREAKPOINTS() \
	keepCount = onStopPoint != 0 || needsStepping() OR_RUNS_TO_ADDRESS; \
	wordsKept = (temporary = temporaryBreakpoint())->ISWAITING; \
	liftBreakpoints(); \
	if (keepCount) \
		temporary->ISWAITING = wordsKept;

#if !defined(TDW) || !defined(BC30)
/* the program has stopped: keeps what it has set in the computer, and sets what the debugger needs */
void far keepState(void)
{
	int keepCount;
	breakpoint *temporary;

	if (programState != PS_OVERLAY) {
		asm	in	al, SPEAKER		/* the loudspeaker off */
		asm	and	al, 0FDh
		asm	out	SPEAKER, al
	}
#if !defined(TDW) && !defined(TD286)
	saveProgramVectors();
	useOwnVectors();
	if (!linkOpen)
		pspNow = getPsp();
#endif
	currentDta = getdta();
#if !defined(TDW) && !defined(TD286)
	switchPsp(ourPsp);
#endif
	if (programState != PS_OVERLAY && !callRuns) {
		LIFT_BREAKPOINTS()
	}
	asm	mov	al, byte ptr cs:oldMask
	asm	out	PIC_MASK, al
	unmaskKeyboard();
	saveEmsMap();
	if (!callRuns && hasHardware != 0)
		stopHardwareBreaks();
}

/* the program has stopped, because of AL. On the stack are the return address of this function, AX, and the return
   address and flags of the interrupt */
void far stop(void)
{
	asm	push	ax
	asm	in	al, PIC_MASK
	asm	mov	byte ptr cs:oldMask, al
	asm	or	al, OTHER_IRQS
	asm	out	PIC_MASK, al
	asm	pop	ax
	asm	sti
	asm	pop	di			/* the compiler pushed them */
	asm	pop	si
#if !defined(TDW) && !defined(TD286)	/* bug (read, not run): BP and DS are on the stack, too, but nothing comes here in Windows.
					   TD286.EXE's compiler makes no frame here */
	asm	pop	bp
#endif
	asm	push	ds
	asm	push	dx
	asm	mov	dx, DGROUP
	asm	mov	ds, dx
#ifndef TDW
	asm	mov	DGROUP:hardwareIndex, ah
#endif
	asm	mov	DGROUP:programState, al
	breakWanted = 0;
	inDebugger = 1;
	asm	mov	al, END_OF_INTERRUPT	/* for the interrupt controller, when this is one of its */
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
		asm	.8086
	}
	asm	pop	word ptr DGROUP:regsOfDebuggee.edx
	asm	pop	word ptr DGROUP:REGS_DS
	asm	pop	ax
	asm	pop	ax
	asm	pop	word ptr DGROUP:regsOfDebuggee.eax
	asm	mov	word ptr DGROUP:regsOfDebuggee.ebx, bx
	asm	mov	word ptr DGROUP:regsOfDebuggee.ecx, cx
	asm	mov	word ptr DGROUP:regsOfDebuggee.ebp, bp
	asm	mov	word ptr DGROUP:regsOfDebuggee.esi, si
	asm	mov	word ptr DGROUP:regsOfDebuggee.edi, di
	asm	mov	word ptr DGROUP:REGS_ES, es
	asm	mov	word ptr DGROUP:REGS_SS, ss
	if (programState == PS_EXCEPTION) {
#if defined(TDW) || defined(TD286) || defined(BC30)
		asm	pop	word ptr DGROUP:exceptionNumber
		asm	pop	word ptr DGROUP:errorCode
#else
		asm	pop	word ptr DGROUP:stackedCodes
		asm	pop	word ptr DGROUP:stackedCodes + 2
#endif
	}
#ifndef TDW
	if (programState == PS_HARDWARE && hardwareIndex == HARDWARE_STUCK)
		programState = PS_DRIVER_STUCK;
#endif
	asm	pop	word ptr DGROUP:regsOfDebuggee.ip
	asm	pop	word ptr DGROUP:REGS_CS
	asm	pop	word ptr DGROUP:REGS_FLAGS
	asm	mov	word ptr DGROUP:regsOfDebuggee.esp, sp
	asm	mov	es, dx
	asm	mov	ss, dx
	asm	mov	sp, DGROUP:savedStackPointer
	if (monitorRuns != 0) {
		asm	mov	bx, MONITOR_GET_STACK
		asm	int	MONITOR
		asm	mov	word ptr DGROUP:REGS_SS, dx
		asm	.386
		asm	mov	dword ptr DGROUP:regsOfDebuggee.esp, eax
		asm	.8086
	}
	asm	mov	bp, 0
	keepState();
	programStopped();
}

/* goes on with the program */
void far resume(void)
{
	startProgram();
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
		}
		asm	.8086
	}
	asm	mov	bp, word ptr DGROUP:regsOfDebuggee.ebp
	asm	mov	si, word ptr DGROUP:regsOfDebuggee.esi
	asm	mov	di, word ptr DGROUP:regsOfDebuggee.edi
	asm	mov	ax, word ptr DGROUP:regsOfDebuggee.eax
	asm	mov	bx, word ptr DGROUP:regsOfDebuggee.ebx
	asm	mov	cx, word ptr DGROUP:regsOfDebuggee.ecx
	asm	mov	dx, word ptr DGROUP:regsOfDebuggee.edx
	asm	cmp	DGROUP:monitorRuns, 0
	asm	cli
	asm	jne	hasStack
	asm	mov	ss, word ptr DGROUP:REGS_SS
	asm	mov	sp, word ptr DGROUP:regsOfDebuggee.esp
hasStack:
	inDebugger = 0;
	asm	push	word ptr DGROUP:REGS_FLAGS
	asm	push	word ptr DGROUP:REGS_CS
	asm	push	word ptr DGROUP:regsOfDebuggee.ip
	if (breakWanted != 0) {				/* the interrupt key came meanwhile */
		breakWanted = 0;
		asm	push	word ptr DGROUP:regsOfDebuggee.eax
		asm	mov	al, PS_BREAK_KEY2
		asm	mov	ds, word ptr DGROUP:REGS_DS
		stop();
	}
	asm	cmp	DGROUP:debugDriver, 0
	asm	jne	tellDriver
	asm	cmp	DGROUP:monitorRuns, 0
	asm	jmp	short go
tellDriver:
	asm	cmp	DGROUP:monitorRuns, 0
	asm	mov	es, DGROUP:debugDriver
	asm	mov	byte ptr es:[0], 1
go:
	asm	mov	es, word ptr DGROUP:REGS_ES
	asm	mov	ds, word ptr DGROUP:REGS_DS
	asm	jne	byMonitor
	asm	iret
byMonitor:
	asm	push	bx
	asm	mov	bx, MONITOR_RETURN
	asm	int	MONITOR
}

#endif

#ifdef TD286
/* goOn() of localTarget: the part in real mode runs the program, and comes back when it has stopped */
void far resumeInRealMode(void)
{
	if (!(regsOfDebuggee.flags.trap && runsByLines()) && !onStopPoint && programState != PS_OVERLAY && !callRuns)
		plantBreakpoints();
	runInRealMode();
	stoppedInRealMode();
}

/* the program has stopped in the part in real mode: goes on in the debugger, on the stack that it keeps for that. Does not
   return */
void far stoppedInRealMode(void)
{
	asm	mov	sp, DGROUP:savedStackPointer
	asm	mov	bp, 0
	asm	push	bp
	asm	mov	bp, sp
	if (programState != PS_OVERLAY && !callRuns) {
		breakpoint *temporary;
		int keepCount;

		LIFT_BREAKPOINTS()
	}
	programStopped();
}
#endif

#ifdef TDW
/* goes on with the program, until Windows tells of something that stops it. Does not return */
void far resumeWindows(void)
{
	if (!(regsOfDebuggee.flags.trap && runsByLines()) && !onStopPoint && programState != PS_OVERLAY && !callRuns)
		plantBreakpoints();
#ifdef BC30
	if (!reloadingPart && !callRuns && hasHardware != 0)
		activateHardwareBreaks();
#endif
	programState = runToEvent();
#ifdef BC30
	if (!callRuns && hasHardware != 0)
		stopHardwareBreaks();
#endif
	if (programState == PS_EXCEPTION) {
		exceptionNumber = eventSegment;
		errorCode = eventOffset;
	}
	if (programState != PS_OVERLAY && !callRuns) {
		breakpoint *temporary;
		int keepCount;

		LIFT_BREAKPOINTS()
	}
	asm	mov	sp, DGROUP:savedStackPointer
	asm	mov	bp, 0
	asm	push	bp
	asm	mov	bp, sp
	programStopped();
}
#else
/* the program runs on the other machine: waits until it stops, and handles that. Does not return */
void far waitForRemote(void)
{
	char stopped, ended;

	for (;;) {
		stopped = ended = 1;
		if (ctrlBreakHit != 0) {
			ctrlBreakHit = 0;
			breakWanted = 0;
			remoteStop();
		}
		if (!havePacket())
			continue;
		programState = arrived.state;
		codeAtExit = arrived.u.exitCode;
		remoteHasFpu = arrived.fpuType;
#ifndef TD286				/* it does not debug programs for Windows */
		stoppedBySysreq = arrived.sysreq;
		{
			int answer = whatArrived();

			stopped = answer == 1;
			ended = answer == 0;
		}
#endif
		if (programState == PS_OVERLAY) {
			overlayEvent(arrived.event, arrived.overlaySegment, arrived.u.overlayOffset);
			send.length = 0;
			transmitWholePacket();
			continue;
		}
		if (stopped != 0) {
			readRemoteState();
			asm	mov	sp, DGROUP:savedStackPointer
			asm	mov	bp, 0
			asm	push	bp
			asm	mov	bp, sp
			if (programState != PS_OVERLAY && !callRuns) {
				breakpoint *temporary;
				int keepCount;

				LIFT_BREAKPOINTS()
			}
			programStopped();
		} else if (ended != 0)
			runRemote();
	}
}

/* resume() for a program on the other machine */
void far resumeRemote(void)
{
	sendProgramState();
	if (!(regsOfDebuggee.flags.trap && runsByLines()) && !onStopPoint && programState != PS_OVERLAY && !callRuns)
		plantBreakpoints();
	runRemote();
	waitForRemote();
}
#endif

/* goes on with the program, here or on the other machine; a Ctrl-Break that waits stops it first */
void far callTarget(void)
{
	if (ctrlBreakHit != 0) {
		ctrlBreakHit = breakWanted = 0;
		programState = PS_BREAK_KEY;
		programStopped();
	}
	target->goOn();
}

/* match: behind the functions that use them. For TASM they are forward references there, and the order of the relocations
   shows that */
char inDebugger = 1;
char breakWanted = 0;
unsigned debugDriver = 0;

/* DOS's function to load a program without running it; -1 when it cannot, and errno is DOS's error then */
int far pascal exec(char *name, void *block)
{
#ifdef TD286				/* the same in other instructions */
	asm	mov	ax, sp
	asm	mov	DGROUP:keptSP, ax
	asm	mov	ax, ss
	asm	mov	DGROUP:savedSS, ax
	asm	mov	cx, DGROUP:_psp
	asm	push	ds
	asm	pop	es
#else
	asm	mov	DGROUP:keptSP, sp
	asm	mov	DGROUP:savedSS, ss
	asm	mov	cx, DGROUP:_psp
	asm	mov	ax, ds
	asm	mov	es, ax
#endif
	_BX = (unsigned)block;
	_DX = (unsigned)name;
	asm	mov	ah, DOS_LOAD
	asm	mov	al, 1
	asm	mov	ss, cx
	asm	mov	sp, 100h
	asm	int	DOS
	asm	mov	dx, DGROUP
	asm	mov	ds, dx
	asm	mov	ss, DGROUP:savedSS
	asm	mov	sp, DGROUP:keptSP
	asm	mov	bp, sp
	asm	jnc	ok
	asm	mov	cx, ax
	errno = _CX;
	return -1;
ok:
	return 0;
}

/* sets cpuType and monitorRuns */
void far detectCpu(void)
{
	monitorRuns = 0;
#if !defined(TDW) && !defined(TD286)	/* TD286.EXE cannot write into its code */
	asm	mov	ax, 0FFFFh
	asm	mov	es, ax
	asm	mov	al, es:[0Eh]
	asm	mov	byte ptr cs:biosModel, al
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
#if !defined(TDW) && !defined(TD286)	/* the monitor does not run below Windows, nor TD286.EXE under it */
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
	asm	.8086
old:
	asm	mov	ax, 1
	asm	mov	cl, 32			/* the 186 shifts by 32 & 31 */
	asm	shl	ax, cl
done:
	cpuType = _AL;
}

#ifndef TD286				/* there the coprocessor is the business of the part in real mode */
/* sets _8087 like Borland's start-up code: 1 8087, 2 287, 3 387; and 4 for the 486's */
void far detectFpu(void)
{
#ifndef TDW
	fpuHandlerAtStart = vectorOf(EMULATOR_INT);
#endif
	asm	noemul
	asm	mov	bx, 0
	asm	fninit
	asm	mov	byte ptr DGROUP:control + 1, 0
	asm	fnstcw	DGROUP:control
	asm	mov	ah, byte ptr DGROUP:control + 1
	asm	cmp	ah, 3
	asm	jne	found
	asm	mov	bx, 1
	asm	and	DGROUP:control, 0FF7Fh	/* only an 8087 masks its interrupts by an instruction */
	asm	fldcw	DGROUP:control
	asm	fdisi
	asm	fstcw	DGROUP:control
	asm	test	DGROUP:control, 80h
	asm	jne	found
	asm	mov	bx, 2
	asm	finit				/* only on a 387 is minus infinity less than infinity */
	asm	.287
	asm	fld1
	asm	fldz
	asm	fdiv
	asm	fld	st
	asm	fchs
	asm	fcompp
	asm	fstsw	ax
	asm	fclex
	asm	sahf
	asm	je	found
	asm	mov	bx, 3
	asm	emul
found:
	asm	mov	DGROUP:_8087, bx
	if (_8087 == 3 && cpuType == 4)
		*(int *)&_8087 = 4;
}

#endif

/* not 0 when the program has a coprocessor or, where that is looked for, an emulator */
int far hasFpu(void)
{
#ifdef TD286
	return realFpuType();
#else
#ifndef TDW
	if (linkOpen != 0)
		return remoteHasFpu;
#endif
	return _8087 != 0 || emulatorLoaded();
#endif
}

/* the monitor saves or restores savedFpu; the operation is in AL */
static void near monitorFpu(void)
{
	int operation = _AX;

	_DX = regsOfDebuggee.ss;
	asm	.386
	asm	mov	eax, dword ptr DGROUP:regsOfDebuggee.esp
#if defined(TDW) && defined(BC30)
	asm	.286				/* 3.0's compiler ends the function with LEAVE */
#else
	asm	.8086
#endif
	_BX = MONITOR_SET_STACK;
	geninterrupt(MONITOR);
	_AX = operation;
	_DX = (unsigned)&savedFpu;
	_CX = (unsigned)&patchedFpu;
	_BX = MONITOR_FPU;
	geninterrupt(MONITOR);
}

#ifndef TD286
/* keeps the state of the 8087 or of the program's emulator in savedFpu */
void far saveFpu(void)
{
#ifndef TDW
	if (!linkOpen)
#endif
	{
		patchedFpu = 0;
		if (emulatorLoaded()) {
			if (monitorRuns != 0) {
				_AL = FPU_SAVE;
				monitorFpu();
			} else {
#ifdef TDW
				fetchEmulator();
#else
				asm	mov	DGROUP:keptSP, sp
				asm	mov	DGROUP:savedSS, ss
				asm	mov	ss, word ptr DGROUP:REGS_SS
				asm	mov	sp, word ptr DGROUP:regsOfDebuggee.esp
				asm	instruction: fsave DGROUP:savedFpu
				asm	cmp	byte ptr cs:instruction, INSTRUCTION_INT
				asm	je	still
				patchedFpu = 1;
still:
				asm	mov	ss, DGROUP:savedSS
				asm	mov	sp, DGROUP:keptSP
#ifdef BC30
				return;		/* match: 3.0 has one jump more here */
#endif
#endif
			}
		} else if (_8087 != 0) {
			asm	noemul
			asm	fsave	DGROUP:savedFpu
			asm	fwait
#ifndef BC30				/* match: one line less keeps the jump over all this short; restoreFpu() has it */
			asm	emul
#endif
			patchedFpu = 1;
		}
	}
}

/* the reverse: savedFpu goes back there */
void far restoreFpu(void)
{
#ifndef TDW
	if (!linkOpen)
#endif
	{
		if (emulatorLoaded()) {
			if (monitorRuns != 0) {
				_AL = FPU_RESTORE;
				monitorFpu();
			} else {
#ifdef TDW
				storeEmulator();
#else
				asm	mov	DGROUP:keptSP, sp
				asm	mov	ax, ds
				asm	mov	es, ax
				asm	mov	DGROUP:savedSS, ss
				asm	mov	ss, word ptr DGROUP:REGS_SS
				asm	mov	sp, word ptr DGROUP:regsOfDebuggee.esp
#ifdef BC30
				asm	emul
#endif
				asm	frstor	DGROUP:savedFpu
				asm	mov	ss, DGROUP:savedSS
				asm	mov	sp, DGROUP:keptSP
#ifdef BC30
				return;		/* match: 3.0 has one jump more here */
#endif
#endif
			}
		} else if (_8087 != 0) {
			asm	noemul
#if defined(TDW) && defined(BC30)
			asm	fwait			/* TASM puts it there itself for an 8086, but not after .286 */
#endif
			asm	frstor	DGROUP:savedFpu
			asm	emul
		}
	}
}
#endif

/* the flags for a program that starts: the debugger's, with interrupts */
void far setStartFlags(void)
{
	asm	pushf
	asm	pop	ax
	asm	and	ax, START_FLAGS
	asm	mov	word ptr DGROUP:REGS_FLAGS, ax
	regsOfDebuggee.flags.interrupts = 1;
}
