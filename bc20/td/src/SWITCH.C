/* target: seg041_0322 */
/* part: 0322-0A40 */
/* opts: -mm -O -d -Y -Z -TjSMART -Tm5 */
/* SWITCH.C: changes between the debugger and the program, and finds out what the processor is. HANDLERS.C has the
   handlers of the program's interrupts; its code is in the same segment.
   -TjSMART gives TASM the short form of AND with a 32-bit register; ../tdremote was made with NOSMART */
#include <dos.h>
#include <errno.h>
#include "TD.H"
#include "E1.H"
#include "A3.H"
#include "C2.H"
#include "C1.H"

/* symbols.tsv has placeholders for these, which stay the names in the object file */

#define PIC_MASK	0x21		/* the interrupt controller's mask */
#define OTHER_IRQS	0x1B		/* the timer, the keyboard and two serial ports: off while the debugger runs */
#define SPEAKER		0x61		/* bit 1: the loudspeaker is on */
#define EMULATOR_INT	0x34

/* functions of the monitor: ../td386/src/TD386.ASM, MON_FUNCTIONS */
#define MONITOR_DETECT		4	/* any that does no harm: is there a monitor? */
#define MONITOR_RUN		13	/* back to the program */
#define MONITOR_GET_STACK	0x13	/* the program's, in DX:EAX */
#define MONITOR_SET_STACK	0x14
#define MONITOR_ARM_BREAKS	0x21
#define MONITOR_FPU		0x27	/* AL: FPU_SAVE or FPU_RESTORE */
#define FPU_SAVE		0x36
#define FPU_RESTORE		0x26

#define INSTRUCTION_INT		0xCD

struct packet {				/* SERIAL.C */
	unsigned char length;
	char data[129];
};
/* what the other machine says when the program has stopped */
struct stopPacket {
	unsigned char length;
	char state;			/* PS_ */
	char unknown1;
	int exitCode;			/* or the kind of an overlay event */
	char fpuType;
	unsigned overlayOffset, overlaySegment;
	char sysreq;
};
typedef struct {
	void (far *unknown0[8])(void);
	void (far *goOn)(void);		/* resume() or resumeRemote() */
} targetRoutines;


extern targetRoutines *target;		/* 41Ch */
extern struct packet send;
extern struct stopPacket reply;
extern char linkOpen;
extern char ctrlBreakHit;
extern unsigned debugDriver;		/* 5DC0h: a segment, whose first byte tells the driver that the program runs */
extern char hasHardware;		/* 86FAh: there is such a driver */
extern handler emulatorAtStart;		/* 9A20h: interrupt 34h before a program was loaded */
extern void far *programDta;		/* 9D02h */
extern char descriptorTable[6];		/* 9D08h: its last byte is 0FFh on a 286 */
extern unsigned control;		/* 9D0Eh */
extern int exitCode;			/* 9D12h: from the other machine */
extern char keptCount;			/* 9D14h */
extern unsigned keptSP;			/* 9D16h */
extern unsigned keptSS;			/* 9D1Ah */
extern unsigned errorCodes[2];		/* 9D1Ch: what the processor and TD386 push for an exception */
extern unsigned char far oldMask, far biosModel;	/* HANDLERS.C, in its code */
extern char stoppedBySysreq;		/* 9DB3h */
extern char remoteHasFpu;			/* 9DB4h: the other machine has an 8087 or an emulator */

void far stop(void);
void far startProgram(void);
void far keepState(void);
void interrupt (far * far vectorOf(int number))();
int far received(void);
void far sendPacket(void);
void far maskKeyboard(void);
void far unmaskKeyboard(void);
void far saveEmsMap(void);
void far restoreEmsMap(void);
void far activateHardwareBreaks(void);		/* tells the hardware debugger's driver that the program runs */
void far stopHardwareBreaks(void);		/* and that it has stopped */
void far readRemoteState(void);		/* gets the registers from the other machine */
void far sendProgramState(void);		/* sends them */
void far runRemote(void);		/* the program is to run */
void far remoteStop(void);		/* it is to stop */
int far whatArrived(void);		/* what has come: 1: the program has stopped, 0: it goes on */


/* all that has to be set before the program runs */
void far startProgram(void)
{
	restoreEmsMap();
	if (!(programRegs.flags.trap && runsByLines()) && !onBreakpoint && programState != PS_OVERLAY && !callRuns)
		plantBreakpoints();
	if (!reloadStage && !callRuns && hasHardware != 0)
		activateHardwareBreaks();
	if (monitorRuns != 0) {
		_BX = MONITOR_ARM_BREAKS;
		geninterrupt(MONITOR);
	}
	if (programRegs.flags.trap)
		maskKeyboard();
	allowNmi();
	disable();
	switchPsp(currentPsp);
	useProgramVectors();
	setdta(programDta);
}

/* breakpoints go away, but the count of the temporary one, which that sets to 0, is still wanted where it
   does not end the run */
#define LIFT_BREAKPOINTS() \
	keepCount = onBreakpoint != 0 || needsStepping(); \
	keptCount = (temporary = temporaryBreakpoint())->passCount; \
	liftBreakpoints(); \
	if (keepCount) \
		temporary->passCount = keptCount;

/* the program has stopped: keeps what it has set in the computer, and sets what the debugger needs */
void far keepState(void)
{
	register breakpoint *temporary;
	register int keepCount;

	if (programState != PS_OVERLAY) {
		asm	in	al, SPEAKER		/* the loudspeaker off */
		asm	and	al, 0FDh
		asm	out	SPEAKER, al
	}
	saveProgramVectors();
	useOwnVectors();
	if (!linkOpen)
		currentPsp = getPsp();
	programDta = getdta();
	switchPsp(ownPsp);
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
	asm	pop	bp
	asm	push	ds
	asm	push	dx
	asm	mov	dx, DGROUP
	asm	mov	ds, dx
	asm	mov	DGROUP:hardwareNumber, ah
	asm	mov	DGROUP:programState, al
	breakWanted = 0;
	inDebugger = 1;
	asm	mov	al, 20h			/* for the interrupt controller, when this is one of its */
	asm	out	20h, al
	if (cpuType >= 3) {
		asm	.386
		asm	mov	word ptr DGROUP:programRegs.fs, fs
		asm	mov	word ptr DGROUP:programRegs.gs, gs
		asm	mov	dword ptr DGROUP:programRegs.eax, eax
		asm	mov	dword ptr DGROUP:programRegs.ebx, ebx
		asm	mov	dword ptr DGROUP:programRegs.ecx, ecx
		asm	mov	dword ptr DGROUP:programRegs.edx, edx
		asm	mov	dword ptr DGROUP:programRegs.esi, esi
		asm	mov	dword ptr DGROUP:programRegs.edi, edi
		asm	mov	dword ptr DGROUP:programRegs.ebp, ebp
		asm	mov	dword ptr DGROUP:programRegs.esp, esp
		asm	.8086
	}
	asm	pop	word ptr DGROUP:programRegs.edx
	asm	pop	word ptr DGROUP:programRegs.ds
	asm	pop	ax
	asm	pop	ax
	asm	pop	word ptr DGROUP:programRegs.eax
	asm	mov	word ptr DGROUP:programRegs.ebx, bx
	asm	mov	word ptr DGROUP:programRegs.ecx, cx
	asm	mov	word ptr DGROUP:programRegs.ebp, bp
	asm	mov	word ptr DGROUP:programRegs.esi, si
	asm	mov	word ptr DGROUP:programRegs.edi, di
	asm	mov	word ptr DGROUP:programRegs.es, es
	asm	mov	word ptr DGROUP:programRegs.ss, ss
	if (programState == PS_EXCEPTION) {
		asm	pop	word ptr DGROUP:errorCodes
		asm	pop	word ptr DGROUP:errorCodes + 2
	}
	if (programState == PS_HARDWARE && hardwareNumber == HARDWARE_STUCK)
		programState = PS_DRIVER_STUCK;
	asm	pop	word ptr DGROUP:programRegs.ip
	asm	pop	word ptr DGROUP:programRegs.cs
	asm	pop	word ptr DGROUP:programRegs.flags
	asm	mov	word ptr DGROUP:programRegs.esp, sp
	asm	mov	es, dx
	asm	mov	ss, dx
	asm	mov	sp, DGROUP:ownSP
	if (monitorRuns != 0) {
		asm	mov	bx, MONITOR_GET_STACK
		asm	int	MONITOR
		asm	mov	word ptr DGROUP:programRegs.ss, dx
		asm	.386
		asm	mov	dword ptr DGROUP:programRegs.esp, eax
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
			asm	mov	dx, word ptr DGROUP:programRegs.ss
			asm	mov	eax, dword ptr DGROUP:programRegs.esp
			asm	mov	bx, MONITOR_SET_STACK
			asm	int	MONITOR
		}
		asm	mov	eax, dword ptr DGROUP:programRegs.eax
		asm	mov	ebx, dword ptr DGROUP:programRegs.ebx
		asm	mov	ecx, dword ptr DGROUP:programRegs.ecx
		asm	mov	edx, dword ptr DGROUP:programRegs.edx
		asm	mov	esi, dword ptr DGROUP:programRegs.esi
		asm	mov	edi, dword ptr DGROUP:programRegs.edi
		asm	mov	ebp, dword ptr DGROUP:programRegs.ebp
		asm	mov	fs, word ptr DGROUP:programRegs.fs
		asm	mov	gs, word ptr DGROUP:programRegs.gs
		if (monitorRuns == 0) {
			asm	cli
			asm	mov	esp, dword ptr DGROUP:programRegs.esp
		}
		asm	.8086
	}
	asm	mov	bp, word ptr DGROUP:programRegs.ebp
	asm	mov	si, word ptr DGROUP:programRegs.esi
	asm	mov	di, word ptr DGROUP:programRegs.edi
	asm	mov	ax, word ptr DGROUP:programRegs.eax
	asm	mov	bx, word ptr DGROUP:programRegs.ebx
	asm	mov	cx, word ptr DGROUP:programRegs.ecx
	asm	mov	dx, word ptr DGROUP:programRegs.edx
	asm	cmp	DGROUP:monitorRuns, 0
	asm	cli
	asm	jne	hasStack
	asm	mov	ss, word ptr DGROUP:programRegs.ss
	asm	mov	sp, word ptr DGROUP:programRegs.esp
hasStack:
	inDebugger = 0;
	asm	push	word ptr DGROUP:programRegs.flags
	asm	push	word ptr DGROUP:programRegs.cs
	asm	push	word ptr DGROUP:programRegs.ip
	if (breakWanted != 0) {				/* the interrupt key came meanwhile */
		breakWanted = 0;
		asm	push	word ptr DGROUP:programRegs.eax
		asm	mov	al, PS_BREAK_KEY2
		asm	mov	ds, word ptr DGROUP:programRegs.ds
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
	asm	mov	es, word ptr DGROUP:programRegs.es
	asm	mov	ds, word ptr DGROUP:programRegs.ds
	asm	jne	byMonitor
	asm	iret
byMonitor:
	asm	push	bx
	asm	mov	bx, MONITOR_RUN
	asm	int	MONITOR
}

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
		if (!received())
			continue;
		programState = reply.state;
		exitCode = reply.exitCode;
		remoteHasFpu = reply.fpuType;
		stoppedBySysreq = reply.sysreq;
		{
			register int answer = whatArrived();

			stopped = answer == 1;
			ended = answer == 0;
		}
		if (programState == PS_OVERLAY) {
			overlayEvent(reply.overlaySegment, reply.overlayOffset, reply.exitCode);
			send.length = 0;
			sendPacket();
			continue;
		}
		if (stopped != 0) {
			readRemoteState();
			asm	mov	sp, DGROUP:ownSP
			asm	mov	bp, 0
			asm	push	bp
			asm	mov	bp, sp
			if (programState != PS_OVERLAY && !callRuns) {
				register breakpoint *temporary;
				register int keepCount;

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
	if (!(programRegs.flags.trap && runsByLines()) && !onBreakpoint && programState != PS_OVERLAY && !callRuns)
		plantBreakpoints();
	runRemote();
	waitForRemote();
}

void far callTarget(void)
{
	if (ctrlBreakHit != 0) {
		ctrlBreakHit = breakWanted = 0;
		programState = PS_BREAK_KEY;
		programStopped();
	}
	target->goOn();
}

/* DOS's function to load a program without running it; -1 when it cannot, and errno is DOS's error then */
int far pascal exec(register char *name, register void *block)
{
	asm	mov	DGROUP:keptSP, sp
	asm	mov	DGROUP:keptSS, ss
	asm	mov	cx, DGROUP:_psp
	asm	mov	ax, ds
	asm	mov	es, ax
	_BX = (unsigned)block;
	_DX = (unsigned)name;
	asm	mov	ah, 4Bh
	asm	mov	al, 1
	asm	mov	ss, cx
	asm	mov	sp, 100h
	asm	int	21h
	asm	mov	dx, DGROUP
	asm	mov	ds, dx
	asm	mov	ss, DGROUP:keptSS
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
	asm	mov	ax, 0FFFFh
	asm	mov	es, ax
	asm	mov	al, es:[0Eh]
	asm	mov	byte ptr cs:biosModel, al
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
	emulatorAtStart = vectorOf(EMULATOR_INT);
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
	if (linkOpen != 0)
		return remoteHasFpu;
	return _8087 != 0 || emulatorLoaded();
}

/* the monitor saves or restores savedFpu; the operation is in AL */
static void near monitorFpu(void)
{
	register int operation = _AX;

	_DX = programRegs.ss;
	asm	.386
	asm	mov	eax, dword ptr DGROUP:programRegs.esp
	asm	.8086
	_BX = MONITOR_SET_STACK;
	geninterrupt(MONITOR);
	_AX = operation;
	_DX = (unsigned)&savedFpu;
	_CX = (unsigned)&fpuPatched;
	_BX = MONITOR_FPU;
	geninterrupt(MONITOR);
}

/* keeps the state of the 8087 or of the program's emulator in savedFpu */
void far saveFpu(void)
{
	if (!linkOpen) {
		fpuPatched = 0;
		if (emulatorLoaded()) {
			if (monitorRuns != 0) {
				_AL = FPU_SAVE;
				monitorFpu();
			} else {
				asm	mov	DGROUP:keptSP, sp
				asm	mov	DGROUP:keptSS, ss
				asm	mov	ss, word ptr DGROUP:programRegs.ss
				asm	mov	sp, word ptr DGROUP:programRegs.esp
				asm	instruction: fsave DGROUP:savedFpu
				asm	cmp	byte ptr cs:instruction, INSTRUCTION_INT
				asm	je	still
				fpuPatched = 1;
still:
				asm	mov	ss, DGROUP:keptSS
				asm	mov	sp, DGROUP:keptSP
			}
		} else if (_8087 != 0) {
			asm	noemul
			asm	fsave	DGROUP:savedFpu
			asm	fwait
			asm	emul
			fpuPatched = 1;
		}
	}
}

void far restoreFpu(void)
{
	if (!linkOpen) {
		if (emulatorLoaded()) {
			if (monitorRuns != 0) {
				_AL = FPU_RESTORE;
				monitorFpu();
			} else {
				asm	mov	DGROUP:keptSP, sp
				asm	mov	ax, ds
				asm	mov	es, ax
				asm	mov	DGROUP:keptSS, ss
				asm	mov	ss, word ptr DGROUP:programRegs.ss
				asm	mov	sp, word ptr DGROUP:programRegs.esp
				asm	frstor	DGROUP:savedFpu
				asm	mov	ss, DGROUP:keptSS
				asm	mov	sp, DGROUP:keptSP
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
	asm	and	ax, 0B02Ah
	asm	mov	word ptr DGROUP:programRegs.flags, ax
	programRegs.flags.interrupts = 1;
}
