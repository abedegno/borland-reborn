/* td286l: 0176 */
/* td286l part: 0009-05AC */
/* td286l bc30: 0188 */
/* td286l bc30 part: 000B-05AE */
/* td286l bc30 data: _DATA=0256 _BSS~1670 */
/* td286l opts: -mm -O -Z -B -Tm5 -TjNOSMART */
/* td286l data: _DATA=0260 _BSS~1438 */
/* SWITREAL.C: the second of Borland's modules of TD286L: lets the program run, has the handlers of its interrupts, and finds out what
   the processor and the coprocessor are. These are TD.EXE's functions of SWITCH.C and HANDLERS.C, in one file and in another
   order, and changed: no monitor, no other machine, no breakpoints and no EMS here, for the debugger sees to those in protected
   mode. What the program has in its registers goes into the block that the two halves share (realPart, PROTECT.H).
   Inferred: the name of the file, and the names that TD.EXE does not have */
#include <dos.h>
#include <errno.h>
#include <process.h>
#include <setjmp.h>
#include "PROTECT.H"
#include "VECTORS.H"
#include "HWBREAK.H"

#define PIC		20h		/* the interrupt controller */
#define END_OF_INTERRUPT 20h
#define TIMER_AND_KEYBOARD 3		/* their bits in PIC_MASK */
#define KEYBOARD_DATA	0x60
#define SPEAKER		0x61		/* bit 1: the loudspeaker is on; bit 7: the keyboard's data have been read */
#define PARITY_CHECKS	0x30		/* bits 4 and 5 of that port: they are off, and so is their NMI */
#define BIOS_KEYS_READ	41Ah		/* BIOS data: where the next key is taken from the buffer, */
#define BIOS_KEYS_WRITTEN 41Ch		/* and where the next one goes. Equal: it is empty */
#define BIOS_SEGMENT	40h
#define BIOS_SHIFTS	17h		/* in BIOS_SEGMENT: the shift keys that are down now, in the low 4 bits */
#define INT_BREAK	1Bh		/* the BIOS calls it for Ctrl-Break, */
#define INT_CTRL_C	23h		/* and DOS this one when it finds that */
#define EMULATOR_INT	0x34
#define EMULATOR_MARK	0x87756D65	/* the emulator's data begin with this */
#define I_IRET		0xCF
#define INSTRUCTION_INT	0CDh
#define DOS		21h
#define DOS_LOAD	4Bh		/* with AL = 1: loads a program and does not run it */

/* sets of vectors: TD286L.C's saveVectors() and useVectors() */
#define OWN_VECTORS	0
#define PROGRAM_VECTORS	1

/* the main module's (TD286L.C) */
extern realPart shared;
extern handler vectors[][VECTORS];
extern struct hook {
	int number;
	handler to;
	handler old;
} keyboardInterrupt;
extern jmp_buf whenStopped;		/* where the main module waits for the program to stop */
void far saveVectors(int set);
void far useVectors(int set);

extern unsigned _psp;
extern void far *_brklvl;		/* the library's: the end of the memory in use */

/* for lines of assembler: places in the block, for Turbo C 2.01 does not take shared.registers there ("Ambiguous symbol": fpuState
   has a member of that name, too). REGS_CS and the like of PROGRAM.H are built on the first */
#undef regsOfDebuggee
#define regsOfDebuggee	shared[2]
#define SHARED_FPU	shared[32h]
#define breakWanted	shared.breakHit

static char lastScanCode = 0;		/* that was taken from the program; 0: none */
char inDebugger = 1;

/* match: the compiler puts these in the order of a sum over their names */
char descriptorTables[6];		/* what SGDT stores: its last byte is 0FFh on a 286 */
unsigned controlWordOfFpu;			/* the control word of the 8087 */
handler oldInt23;			/* INT 23h while breakKeyHandler() stands in its place */
unsigned ourSS, ourSp;		/* a stack that is taken again later */
char cpuType;				/* 0 8086, 1 186, 2 286, 3 386, 4 486 */
char keysOff;			/* maskKeyboard() was called */
char stopKind;			/* PS_ */
handler fpuVector;		/* INT 34h */
char fpuIsPatched;			/* shared.fpu is filled. With an emulator: it has put real 8087 instructions into its code */
char isResident;			/* the program was left in memory, and the debugger ends */

void far stop(void);
void far saveFpu(void);
int far emulatorLoaded(void);

/* the timer and the keyboard, while the program runs one instruction */
void far maskKeyboard(void)
{
	keysOff = 1;
	asm	in	al, PIC_MASK
	asm	or	al, TIMER_AND_KEYBOARD
	asm	out	PIC_MASK, al
}

/* INT 23h, once */
void far breakKeyHandler(void)
{
	asm	push	ax
	asm	push	es
	asm	push	ds
	asm	xor	ax, ax
	asm	mov	es, ax
	asm	mov	ax, DGROUP
	asm	mov	ds, ax
	asm	mov	ax, word ptr DGROUP:oldInt23
	asm	mov	es:[INT_CTRL_C * 4 + 2], ax	/* bug (read, not run): the two words are the wrong way round */
	asm	mov	ax, word ptr DGROUP:oldInt23 + 2
	asm	mov	es:[INT_CTRL_C * 4], ax
	asm	pop	ds
	asm	pop	es
	asm	mov	al, PS_BREAK_KEY
	stop();
}

/* INT 21h while the program runs. When DOS is free afterwards, the interrupt key can stop the program */
void far dosHandler(void)
{
	asm	sti
	asm	pushf
	asm	pushf
	asm	inc	byte ptr cs:depth
	asm	mov	word ptr cs:dosFunction, ax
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
	asm	cmp	byte ptr DGROUP:breakWanted, 0
	asm	pop	ax
	asm	pop	ds
	asm	je	inDos
	asm	popf
	asm	push	ax
	asm	mov	al, PS_BREAK_KEY2
	stop();
inDos:
	asm	push	ds			/* TD.EXE writes the recorded keys here */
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
	asm	dosFlags	dw	?
	asm	depth		db	?	/* calls of DOS that the program is in */
	asm	_realDos	dd	?	/* INT 21h before this handler */
	asm	unused		db	?
	asm	dosFunction	dw	?	/* AX of the last call; nothing reads it */
}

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
	asm	mov	ax, word ptr DGROUP:keyboardInterrupt.old
	asm	mov	[bp + 6], ax
	asm	mov	ax, word ptr DGROUP:keyboardInterrupt.old + 2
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
	asm	mov	ax, ds:[BIOS_KEYS_READ]
	asm	cmp	ax, ds:[BIOS_KEYS_WRITTEN]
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
	asm	cmp	al, byte ptr DGROUP:shared.interruptKey
	asm	jne	toOldHandler
	asm	push	word ptr DGROUP:shared.interruptShifts
	asm	mov	ax, BIOS_SEGMENT
	asm	mov	ds, ax
	asm	pop	ax
	asm	mov	ah, ds:[BIOS_SHIFTS]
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
	asm	cmp	byte ptr DGROUP:breakWanted, 0
	asm	jne	secondTime
note:
	asm	inc	byte ptr DGROUP:breakWanted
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
	stop();
toOldHandler:
	asm	pop	ds
	asm	pop	ax
	asm	iret
secondTime:
	asm	mov	byte ptr DGROUP:breakWanted, 0
	asm	pushf
	asm	call	dword ptr DGROUP:vectors + INT_BREAK * 4
	asm	xor	ax, ax
	asm	push	es
	asm	mov	es, ax
	asm	mov	ax, es:[INT_CTRL_C * 4 + 2]
	asm	mov	word ptr DGROUP:oldInt23 + 2, ax
	asm	mov	ax, es:[INT_CTRL_C * 4]
	asm	mov	word ptr DGROUP:oldInt23, ax
	asm	mov	es:[INT_CTRL_C * 4 + 2], cs
	asm	mov	word ptr es:[INT_CTRL_C * 4], offset breakKeyHandler
	asm	pop	es
	asm	jmp	short leave
}

void far unmaskKeyboard(void)
{
	if (keysOff) {
		keysOff = 0;
		asm	in	al, PIC_MASK
		asm	and	al, not TIMER_AND_KEYBOARD
		asm	out	PIC_MASK, al
	}
}

/* all that has to be set before the program runs */
static void near startProgram(void)
{
	useVectors(PROGRAM_VECTORS);
	if (shared.registers.flags.trap)
		maskKeyboard();
}

/* ends the debugger and leaves the program in memory */
void far stayResident(void)
{
	startProgram();
	isResident++;
	inDebugger = 0;
	keep(0, FP_SEG(_brklvl) - _psp);
}

/* the program has stopped: keeps what it has set in the computer, and sets what the debugger needs */
static void near keepState(void)
{
	asm	in	al, SPEAKER		/* the loudspeaker off */
	asm	and	al, 0FDh
	asm	out	SPEAKER, al
	saveVectors(PROGRAM_VECTORS);
	unmaskKeyboard();
	useVectors(OWN_VECTORS);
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
	breakWanted = 0;
	asm	mov	byte ptr DGROUP:shared.hardwareBreak, ah
	asm	mov	DGROUP:stopKind, al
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
	if (stopKind == PS_HARDWARE && shared.hardwareBreak == HARDWARE_STUCK)
		stopKind = PS_DRIVER_STUCK;
	asm	pop	word ptr DGROUP:regsOfDebuggee.ip
	asm	pop	word ptr DGROUP:REGS_CS
	if (stopKind != PS_OVERLAY) {	/* overlayHook() is called, and is no interrupt */
		asm	pop	word ptr DGROUP:REGS_FLAGS
	}
	asm	mov	word ptr DGROUP:regsOfDebuggee.esp, sp
	inDebugger++;
	asm	sti
	keepState();
	saveFpu();
	longjmp(whenStopped, 1);
}

void far stepHandler(void)
{
	asm	push	ax
	asm	mov	al, PS_STEP
	stop();
}

/* the hardware debugger's driver comes here, with AX on the stack and the number of a breakpoint in AH */
void far hardwareStopHandler(void)
{
	asm	mov	al, PS_HARDWARE
	stop();
}

/* the program's overlay manager calls this */
void far overlayHook(void)
{
	asm	push	ax
	asm	mov	al, PS_OVERLAY
	stop();
}

void far breakpointHandler(void)
{
	asm	push	ax
	asm	mov	al, PS_BREAKPOINT
	stop();
}

/* DOS comes here when the program has ended: its PSP has this address */
void far programTerminated(void)
{
	asm	push	ax
	asm	mov	al, PS_ENDED
	stop();
}

/* lets the hardware make another NMI: turns the two checks that cause it off and on */
void far allowNmi(void)
{
	int port;

	asm	in	al, SPEAKER
	port = _AL | PARITY_CHECKS;
	_AL = port;
	asm	out	SPEAKER, al
	asm	in	al, SPEAKER
	port = _AL & ~PARITY_CHECKS;
	_AL = port;
	asm	out	SPEAKER, al
}

void far nmiHandler(void)
{
	asm	push	ax
	allowNmi();
	asm	mov	al, PS_NMI
	stop();
}

/* goes on with the program */
void far resume(void)
{
	startProgram();
	inDebugger = 0;
	if (cpuType >= 3) {
		asm	.386
		asm	mov	eax, dword ptr DGROUP:regsOfDebuggee.eax
		asm	mov	ebx, dword ptr DGROUP:regsOfDebuggee.ebx
		asm	mov	ecx, dword ptr DGROUP:regsOfDebuggee.ecx
		asm	mov	edx, dword ptr DGROUP:regsOfDebuggee.edx
		asm	mov	esi, dword ptr DGROUP:regsOfDebuggee.esi
		asm	mov	edi, dword ptr DGROUP:regsOfDebuggee.edi
		asm	mov	ebp, dword ptr DGROUP:regsOfDebuggee.ebp
		asm	mov	esp, dword ptr DGROUP:regsOfDebuggee.esp
		asm	mov	fs, word ptr DGROUP:REGS_FS
		asm	mov	gs, word ptr DGROUP:REGS_GS
		asm	.8086
	}
	asm	mov	bp, word ptr DGROUP:regsOfDebuggee.ebp
	asm	mov	si, word ptr DGROUP:regsOfDebuggee.esi
	asm	mov	di, word ptr DGROUP:regsOfDebuggee.edi
	asm	mov	ax, word ptr DGROUP:regsOfDebuggee.eax
	asm	mov	bx, word ptr DGROUP:regsOfDebuggee.ebx
	asm	mov	cx, word ptr DGROUP:regsOfDebuggee.ecx
	asm	mov	dx, word ptr DGROUP:regsOfDebuggee.edx
	asm	cli
	asm	mov	ss, word ptr DGROUP:REGS_SS
	asm	mov	sp, word ptr DGROUP:regsOfDebuggee.esp
	asm	sti
	asm	push	word ptr DGROUP:REGS_FLAGS
	asm	push	word ptr DGROUP:REGS_CS
	asm	push	word ptr DGROUP:regsOfDebuggee.ip
	asm	cmp	word ptr DGROUP:shared.driverFlagSegment, 0
	asm	je	go
	asm	mov	es, word ptr DGROUP:shared.driverFlagSegment
	asm	mov	byte ptr es:[0], 1
go:
	asm	mov	es, word ptr DGROUP:REGS_ES
	asm	mov	ds, word ptr DGROUP:REGS_DS
	asm	iret
}

/* DOS's function to load a program without running it; -1 when it cannot, and errno is DOS's error then */
int far pascal exec(char *name, void *block)
{
	asm	mov	ax, sp
	asm	mov	DGROUP:ourSp, ax
	asm	mov	ax, ss
	asm	mov	DGROUP:ourSS, ax
	asm	push	ds
	asm	pop	es
	_BX = (unsigned)block;
	_DX = (unsigned)name;
	asm	mov	ah, DOS_LOAD
	asm	mov	al, 1
	asm	int	DOS
	asm	mov	dx, DGROUP
	asm	mov	ds, dx
	asm	cli
	asm	mov	ss, DGROUP:ourSS
	asm	mov	sp, DGROUP:ourSp
	asm	sti
	asm	mov	bp, sp
	asm	jnc	ok
	asm	mov	cx, ax
	errno = _CX;
	return -1;
ok:
	return 0;
}

/* sets cpuType */
void far detectCpu(void)
{
	asm	push	sp			/* the 286 and later push it as it was before */
	asm	pop	ax
	asm	cmp	ax, sp
	asm	je	protected
	asm	jmp	old
protected:
	asm	.386p
	asm	sgdt	fword ptr DGROUP:descriptorTables
	asm	cmp	byte ptr DGROUP:descriptorTables[5], 0FFh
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
	fpuVector = getvect(EMULATOR_INT);
	asm	noemul
	asm	mov	bx, 0
	asm	fninit
	asm	mov	byte ptr DGROUP:controlWordOfFpu + 1, 0
	asm	fnstcw	DGROUP:controlWordOfFpu
	asm	mov	ah, byte ptr DGROUP:controlWordOfFpu + 1
	asm	cmp	ah, 3
	asm	jne	found
	asm	mov	bx, 1
	asm	and	DGROUP:controlWordOfFpu, 0FF7Fh	/* only an 8087 masks its interrupts by an instruction */
	asm	fldcw	DGROUP:controlWordOfFpu
	asm	fdisi
	asm	fstcw	DGROUP:controlWordOfFpu
	asm	test	DGROUP:controlWordOfFpu, 80h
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
	if (_BX == 3 && cpuType == 4)
		*(int *)&_8087 = 4;
}

/* keeps the state of the 8087 or of the program's emulator in the shared block */
void far saveFpu(void)
{
	fpuIsPatched = 0;
	if (emulatorLoaded()) {
		asm	fsave	DGROUP:SHARED_FPU
		asm	cmp	byte ptr cs:[$ - 5], INSTRUCTION_INT	/* the first byte of that FSAVE; match: with a label in front
									   of it, as in SWITCH.C, the compiler makes longer jumps */
		asm	je	still
		fpuIsPatched = 1;
still:		;
	} else if (_8087 != 0) {
		asm	noemul
		asm	fnsave	DGROUP:SHARED_FPU
		asm	fwait
		asm	emul
		fpuIsPatched = 1;
	}
}

void far restoreFpu(void)
{
	if (emulatorLoaded()) {
		asm	mov	DGROUP:ourSp, sp
		asm	mov	ax, ss
		asm	mov	DGROUP:ourSS, ax
		asm	mov	ss, word ptr DGROUP:REGS_SS
		asm	mov	sp, word ptr DGROUP:regsOfDebuggee.esp
		asm	frstor	DGROUP:SHARED_FPU
		asm	mov	ss, DGROUP:ourSS
		asm	mov	sp, DGROUP:ourSp
	} else if (_8087 != 0) {
		asm	noemul
		asm	frstor	DGROUP:SHARED_FPU
		asm	emul
	}
}

/* 0: there is no coprocessor. 1: the program has an emulator. Otherwise _8087 + 1 */
int far hasFpu(void)
{
	if (emulatorLoaded() && !fpuIsPatched)
		return 1;
	if (_8087 == 0)
		return 0;
	return _8087 + 1;
}

/* the program has the 8087 emulator: the word before interrupt 34h's handler has the address of its data, which begin with a mark */
int far emulatorLoaded(void)
{
	long mark;
	address data;
	unsigned char far *at;

	at = (unsigned char far *)getvect(EMULATOR_INT);
	if (at != 0 && *at != I_IRET && at != (unsigned char far *)fpuVector) {
		((address *)&at)->offset -= 2;
		data.segment = shared.registers.ss;
		data.offset = *(unsigned far *)at;
		mark = *(long far *)MK_FP(data.segment, data.offset);
		return mark == EMULATOR_MARK;
	}
	return 0;
}
