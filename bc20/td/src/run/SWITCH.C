/* target: seg041_0322 */
/* part: 0322-0A40 */
/* tdw: seg002_10E8 */
/* opts: -zCHANDLERS_TEXT -mm -O -d -Y -Z -TjSMART -Tm5 */
/* tdw opts: -zCHANDLERS_TEXT -mm -2 -WS -O -d -Z -v -Fc -B -TjSMART -Tm5 */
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

/* variables that the headers declare */
char programState;
int codeAtExit;
char wordsKept, cpuType;
#ifdef TDW
unsigned exceptionNumber, errorCode;
#else
unsigned stackedCodes[2];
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
char descriptorTable[6];		/* what SGDT stores: its last byte is 0FFh on a 286 */
unsigned control;			/* the control word of the 8087 */
unsigned keptSP, savedSS;		/* a stack that is taken again later */
extern unsigned char far oldMask, far biosModel;	/* HANDLERS.C, in its code */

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
#ifndef TDW
	switchPsp(pspNow);
	useProgramVectors();
#endif
	setdta(currentDta);
}

/* breakpoints go away, but the count of the temporary one, which that sets to 0, is still wanted where it
   does not end the run */
#define LIFT_BREAKPOINTS() \
	keepCount = onStopPoint != 0 || needsStepping(); \
	wordsKept = (temporary = temporaryBreakpoint())->passCount; \
	liftBreakpoints(); \
	if (keepCount) \
		temporary->passCount = wordsKept;

/* the program has stopped: keeps what it has set in the computer, and sets what the debugger needs */
void far keepState(void)
{
	breakpoint *temporary;
	int keepCount;

	if (programState != PS_OVERLAY) {
		asm	in	al, SPEAKER		/* the loudspeaker off */
		asm	and	al, 0FDh
		asm	out	SPEAKER, al
	}
#ifndef TDW
	saveProgramVectors();
	useOwnVectors();
	if (!linkOpen)
		pspNow = getPsp();
#endif
	currentDta = getdta();
#ifndef TDW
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
#ifndef TDW				/* bug (read, not run): BP and DS are on the stack, too, but nothing comes here in Windows */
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
		asm	mov	word ptr DGROUP:regsOfDebuggee.fs, fs
		asm	mov	word ptr DGROUP:regsOfDebuggee.gs, gs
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
	asm	pop	word ptr DGROUP:regsOfDebuggee.ds
	asm	pop	ax
	asm	pop	ax
	asm	pop	word ptr DGROUP:regsOfDebuggee.eax
	asm	mov	word ptr DGROUP:regsOfDebuggee.ebx, bx
	asm	mov	word ptr DGROUP:regsOfDebuggee.ecx, cx
	asm	mov	word ptr DGROUP:regsOfDebuggee.ebp, bp
	asm	mov	word ptr DGROUP:regsOfDebuggee.esi, si
	asm	mov	word ptr DGROUP:regsOfDebuggee.edi, di
	asm	mov	word ptr DGROUP:regsOfDebuggee.es, es
	asm	mov	word ptr DGROUP:regsOfDebuggee.ss, ss
	if (programState == PS_EXCEPTION) {
#ifdef TDW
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
	asm	pop	word ptr DGROUP:regsOfDebuggee.cs
	asm	pop	word ptr DGROUP:regsOfDebuggee.flags
	asm	mov	word ptr DGROUP:regsOfDebuggee.esp, sp
	asm	mov	es, dx
	asm	mov	ss, dx
	asm	mov	sp, DGROUP:savedStackPointer
	if (monitorRuns != 0) {
		asm	mov	bx, MONITOR_GET_STACK
		asm	int	MONITOR
		asm	mov	word ptr DGROUP:regsOfDebuggee.ss, dx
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
			asm	mov	dx, word ptr DGROUP:regsOfDebuggee.ss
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
		asm	mov	fs, word ptr DGROUP:regsOfDebuggee.fs
		asm	mov	gs, word ptr DGROUP:regsOfDebuggee.gs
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
	asm	mov	ss, word ptr DGROUP:regsOfDebuggee.ss
	asm	mov	sp, word ptr DGROUP:regsOfDebuggee.esp
hasStack:
	inDebugger = 0;
	asm	push	word ptr DGROUP:regsOfDebuggee.flags
	asm	push	word ptr DGROUP:regsOfDebuggee.cs
	asm	push	word ptr DGROUP:regsOfDebuggee.ip
	if (breakWanted != 0) {				/* the interrupt key came meanwhile */
		breakWanted = 0;
		asm	push	word ptr DGROUP:regsOfDebuggee.eax
		asm	mov	al, PS_BREAK_KEY2
		asm	mov	ds, word ptr DGROUP:regsOfDebuggee.ds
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
	asm	mov	es, word ptr DGROUP:regsOfDebuggee.es
	asm	mov	ds, word ptr DGROUP:regsOfDebuggee.ds
	asm	jne	byMonitor
	asm	iret
byMonitor:
	asm	push	bx
	asm	mov	bx, MONITOR_RETURN
	asm	int	MONITOR
}

#ifdef TDW
/* goes on with the program, until Windows tells of something that stops it. Does not return */
void far resumeWindows(void)
{
	if (!(regsOfDebuggee.flags.trap && runsByLines()) && !onStopPoint && programState != PS_OVERLAY && !callRuns)
		plantBreakpoints();
	programState = runToEvent();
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
		stoppedBySysreq = arrived.sysreq;
		{
			int answer = whatArrived();

			stopped = answer == 1;
			ended = answer == 0;
		}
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
	asm	mov	DGROUP:keptSP, sp
	asm	mov	DGROUP:savedSS, ss
	asm	mov	cx, DGROUP:_psp
	asm	mov	ax, ds
	asm	mov	es, ax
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
#ifndef TDW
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
#ifndef TDW				/* the monitor does not run below Windows */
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

int far hasFpu(void)
{
#ifndef TDW
	if (linkOpen != 0)
		return remoteHasFpu;
#endif
	return _8087 != 0 || emulatorLoaded();
}

/* the monitor saves or restores savedFpu; the operation is in AL */
static void near monitorFpu(void)
{
	int operation = _AX;

	_DX = regsOfDebuggee.ss;
	asm	.386
	asm	mov	eax, dword ptr DGROUP:regsOfDebuggee.esp
	asm	.8086
	_BX = MONITOR_SET_STACK;
	geninterrupt(MONITOR);
	_AX = operation;
	_DX = (unsigned)&savedFpu;
	_CX = (unsigned)&patchedFpu;
	_BX = MONITOR_FPU;
	geninterrupt(MONITOR);
}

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
				asm	mov	ss, word ptr DGROUP:regsOfDebuggee.ss
				asm	mov	sp, word ptr DGROUP:regsOfDebuggee.esp
				asm	instruction: fsave DGROUP:savedFpu
				asm	cmp	byte ptr cs:instruction, INSTRUCTION_INT
				asm	je	still
				patchedFpu = 1;
still:
				asm	mov	ss, DGROUP:savedSS
				asm	mov	sp, DGROUP:keptSP
#endif
			}
		} else if (_8087 != 0) {
			asm	noemul
			asm	fsave	DGROUP:savedFpu
			asm	fwait
			asm	emul
			patchedFpu = 1;
		}
	}
}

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
				asm	mov	ss, word ptr DGROUP:regsOfDebuggee.ss
				asm	mov	sp, word ptr DGROUP:regsOfDebuggee.esp
				asm	frstor	DGROUP:savedFpu
				asm	mov	ss, DGROUP:savedSS
				asm	mov	sp, DGROUP:keptSP
#endif
			}
		} else if (_8087 != 0) {
			asm	noemul
			asm	frstor	DGROUP:savedFpu
			asm	emul
		}
	}
}

/* the flags for a program that starts: the debugger's, with interrupts */
void far setStartFlags(void)
{
	asm	pushf
	asm	pop	ax
	asm	and	ax, START_FLAGS
	asm	mov	word ptr DGROUP:regsOfDebuggee.flags, ax
	regsOfDebuggee.flags.interrupts = 1;
}
