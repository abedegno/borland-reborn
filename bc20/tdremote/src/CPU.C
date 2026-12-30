/* opts: -mm -O -d -k- */
/* opts30: -mm -O -Z -d -k- -B */
/* CPU.C: changes between TDREMOTE and the program that is debugged, and finds out what the processor is.
   A handler of the program's interrupts runs on the program's stack until it calls stop(), which keeps
   the registers in programRegs and goes on in programStopped() on TDREMOTE's stack. */
#include <stdio.h>
#include <dos.h>
#include <errno.h>
#include "REMOTE.H"
#include "TDREMOTE.H"

#define PIC_MASK	0x21
#define IRQ0_1		3	/* the timer and the keyboard */

#define BREAKPOINT	0xCC	/* the instruction */

#ifdef TFREMOTE
/* the interval timer, whose channel 0 makes the timer interrupt: it counts down from 65536 */
#define TIMER		0x40
#define TIMER_MODE	0x43
#define TIMER_CLOCK	1193180L	/* its counts in a second */

long far *biosTicks = (long far *)0x40006CL;	/* the BIOS's clock */
#endif

/* match: Borland C++ 2.0's compiler puts these in the order of a sum over their names, 3.0's in the opposite order */
#ifdef BC30
#ifndef TFREMOTE
extern vector int34;		/* of EMULATORINT, before the program */
char fpuPatched;		/* the emulator has put real 8087 instructions in the place of its interrupts */
#else
char nowInProgram;
#endif
char stopWhy;
#ifdef TFREMOTE
long startTime, stoppedTime;
long *resultTo;
char isTiming;
unsigned overhead;
#endif
char cpuType;
#ifdef TFREMOTE
char neverUsed;
long irq0CountedSince;		/* timer interrupts since exactTimer() */
long countLength;		/* what setRate() has made the timer count from */
char noKeyboard;
long clockSince;		/* by the timer, since the last tick that the BIOS was given */
#endif
unsigned keepSP;
unsigned savedSS;
#ifndef TFREMOTE
unsigned control;
#endif
char descriptorTable[6];	/* the descriptor table's register: its last byte is 0FFh on a 286 */
#else
struct regs programRegs;
char descriptorTable[6];
#ifndef TFREMOTE
extern vector int34;
unsigned control;
#else
char isTiming;
#endif
char stopWhy;
#ifdef TFREMOTE
char nowInProgram;
char noKeyboard;
long irq0CountedSince;		/* timer interrupts since exactTimer() */
#endif
unsigned keepSP;
char cpuType;
#ifdef TFREMOTE
long countLength;			/* what setRate() has made the timer count from */
#endif
unsigned savedSS;
#ifdef TFREMOTE
long clockSince;			/* by the timer, since the last tick that the BIOS was given */
long *resultTo;
long startTime, stoppedTime;
unsigned neverUsed;
unsigned overhead;
#else
char fpuPatched;
#endif
#endif

/* no more timer and keyboard interrupts */
void far maskIrqs(void)
{
#ifdef TFREMOTE
	noKeyboard = 1;
#endif
	outportb(PIC_MASK, inportb(PIC_MASK) | IRQ0_1);
}

/* and on again */
void far unmaskIrqs(void)
{
#ifdef TFREMOTE
	if (noKeyboard) {
		outportb(PIC_MASK, inportb(PIC_MASK) & ~IRQ0_1);
		noKeyboard = 0;
	}
#else
	outportb(PIC_MASK, inportb(PIC_MASK) & ~IRQ0_1);
#endif
}

/* no timer and keyboard interrupts while one instruction is run */
#ifdef TFREMOTE
static void near beforeStep(void)
#else
void far beforeStep(void)
#endif
{
	if (programRegs.flagBits.trap)
		maskIrqs();
}

/* what is done after each stop, on TDREMOTE's stack */
static void near afterStop(void)
{
	asm	in	al, 61h			/* the loudspeaker off */
	asm	and	al, 0FDh
	asm	out	61h, al
#ifndef TFREMOTE
	if (programRegs.flagBits.trap)
		unmaskIrqs();
#endif
}

/* the program has stopped, because of al. On the stack are the return address of this function, ax, and
   the return address and flags of the interrupt */
void far stop(void)
{
	asm	pop	di			/* the compiler pushed them */
	asm	pop	si
	asm	push	ds
	asm	push	dx
	asm	mov	dx, DGROUP
	asm	mov	ds, dx
#ifdef TFREMOTE
	if (nowInProgram == 0) {			/* TFREMOTE itself: ignore it */
		asm	pop	dx
		asm	pop	ds
		asm	pop	ax
		asm	pop	ax
		asm	pop	ax
		asm	iret
	}
	nowInProgram = 0;
	if (isTiming) {
		resultTo = &stoppedTime;
		readTimer();
		isTiming = 0;
	}
	asm	mov	stopWhy, al
	asm	mov	al, 20h			/* for the interrupt controller, when this is one of its */
	asm	out	20h, al
	if (cpuType == CPU_386) {		/* bug: not on a 486, where cpuType is 4 */
#else
	asm	mov	stopWhy, al
	if (cpuType >= CPU_386) {
#endif
		asm	.386
		asm	mov	word ptr programRegs.segFS, fs
		asm	mov	word ptr programRegs.segGS, gs
		asm	mov	dword ptr programRegs.eax, eax
		asm	mov	dword ptr programRegs.ebx, ebx
		asm	mov	dword ptr programRegs.ecx, ecx
		asm	mov	dword ptr programRegs.edx, edx
		asm	mov	dword ptr programRegs.esi, esi
		asm	mov	dword ptr programRegs.edi, edi
		asm	mov	dword ptr programRegs.ebp, ebp
		asm	mov	dword ptr programRegs.esp, esp
		asm	.8086
	}
#ifdef TFREMOTE
	else {
		asm	mov	word ptr programRegs.ebx, bx
		asm	mov	word ptr programRegs.ecx, cx
		asm	mov	word ptr programRegs.ebp, bp
		asm	mov	word ptr programRegs.esi, si
		asm	mov	word ptr programRegs.edi, di
	}
	asm	mov	word ptr programRegs.segES, es
	asm	mov	word ptr programRegs.segSS, ss
#endif
	asm	pop	word ptr programRegs.edx
	asm	pop	word ptr programRegs.segDS
	asm	pop	ax
	asm	pop	ax
	asm	pop	word ptr programRegs.eax
#ifndef TFREMOTE
	asm	mov	word ptr programRegs.ebx, bx
	asm	mov	word ptr programRegs.ecx, cx
	asm	mov	word ptr programRegs.ebp, bp
	asm	mov	word ptr programRegs.esi, si
	asm	mov	word ptr programRegs.edi, di
	asm	mov	word ptr programRegs.segES, es
	asm	mov	word ptr programRegs.segSS, ss
#endif
	asm	pop	word ptr programRegs.ip
	asm	pop	word ptr programRegs.segCS
	asm	pop	word ptr programRegs.flagBits
	asm	mov	word ptr programRegs.esp, sp
#if defined(BC30) && !defined(TFREMOTE)
	asm	mov	ss, dx
	asm	mov	es, dx
#else
	asm	mov	es, dx
	asm	mov	ss, dx
#endif
	asm	mov	sp, savedSP
	asm	sti
	afterStop();
	programStopped();
}

#ifndef TFREMOTE
/* interrupt 1: one instruction has run */
void far stepHandler(void)
{
	asm	push	ax
	asm	mov	al, STOP_STEP
	stop();
}
#else
/* one instruction has run, the one at a breakpoint: puts the breakpoint back, and goes on */
void far stepHandler(void)
{
	asm	push	ds
	asm	push	dx
	asm	mov	dx, DGROUP
	asm	mov	ds, dx
	asm	push	ax
	asm	push	bx
	asm	push	cx
	asm	push	es
	*runPoint = BREAKPOINT;
	unmaskIrqs();
	asm	mov	bx, sp			/* no trap flag in the flags on the stack */
	asm	and	byte ptr ss:[bx + 17], 0FEh
	resultTo = &startTime;
	isTiming = 1;
	asm	pop	es
	asm	pop	cx
	asm	pop	bx
	asm	pop	ax
	asm	pop	dx
	readTimer();
	asm	pop	ds
	asm	iret
}
#endif

/* the program's overlay manager calls this: ax and es:bx tell what it has done */
void far overlayHook(void)
{
	asm	push	es
	asm	push	ds
	asm	push	bp
	asm	mov	dx, DGROUP
	asm	mov	ds, dx
#ifdef TFREMOTE
	asm	push	ax
	if (!useTicksOnly) {
		isTiming = 1;
		resultTo = &stoppedTime;
		readTimer();
	}
	asm	pop	ax
	nowInProgram = 0;
#endif
	asm	mov	word ptr programRegs.segSS, ss
	asm	mov	word ptr programRegs.esp, sp
#ifndef TFREMOTE
	asm	cli
#endif
	asm	mov	ss, dx
	asm	mov	sp, savedSP
#ifndef TFREMOTE
	asm	sti
#endif
	asm	mov	bp, sp
	asm	push	es
	asm	push	bx
	asm	push	ax
	afterStop();
#ifdef TFREMOTE
	asm	sti
#endif
	asm	pop	ax
	asm	pop	bx
	asm	pop	es
	overlayLoaded(_AX, _ES, _BX);
	beforeStep();
	asm	mov	ss, word ptr programRegs.segSS
	asm	mov	sp, word ptr programRegs.esp
	asm	pop	bp
#ifdef TFREMOTE
	nowInProgram = 1;
#endif
	asm	pop	ds
	asm	pop	es
}

/* interrupt 3: a breakpoint */
void far breakpointHandler(void)
{
	asm	push	ax
	asm	mov	al, STOP_BREAKPOINT
	stop();
}

/* DOS comes here when the program has ended */
void far terminated(void)
{
	asm	mov	ax, DGROUP
	asm	mov	ds, ax
	asm	mov	ax, _psp
	asm	mov	ss, ax
	asm	mov	sp, 100h
	asm	mov	bp, sp
	asm	push	ax
	asm	mov	al, STOP_END
	stop();
}

/* not used */
void far nmiHandler(void)
{
	asm	push	ax
	asm	mov	al, STOP_NMI
	resetNMI();
	stop();
}

#ifdef TFREMOTE
/* interrupt 0: a division by 0 */
void far divideHandler(void)
{
	asm	push	ax
	asm	mov	al, STOP_DIVIDE
	stop();
}
#endif

/* SERIAL.C calls this when a packet has come in while its interrupt handler runs. R_STOP stops the
   program: the registers the interrupt handler pushed are taken off the stack */
void far packetHandler(void)
{
	asm	sti
	if (request.length > 0 && request.data[0] == R_STOP) {
		received();
		asm	pop	ax
		asm	pop	ax
		asm	pop	ax
		asm	pop	ax
		asm	pop	bp
		asm	pop	di
		asm	pop	si
		asm	pop	ds
		asm	pop	es
		asm	pop	dx
		asm	pop	cx
		asm	pop	bx
		asm	mov	al, STOP_REMOTE
		stop();
	}
}

#ifndef TFREMOTE
/* goes on with the program */
void far resume(void)
{
	beforeStep();
	if (cpuType >= CPU_386) {
		asm	.386
		asm	mov	eax, dword ptr programRegs.eax
		asm	mov	ebx, dword ptr programRegs.ebx
		asm	mov	ecx, dword ptr programRegs.ecx
		asm	mov	edx, dword ptr programRegs.edx
		asm	mov	esi, dword ptr programRegs.esi
		asm	mov	edi, dword ptr programRegs.edi
		asm	mov	ebp, dword ptr programRegs.ebp
		asm	mov	esp, dword ptr programRegs.esp
		asm	mov	fs, word ptr programRegs.segFS
		asm	mov	gs, word ptr programRegs.segGS
		asm	.8086
	}
	asm	mov	bp, word ptr programRegs.ebp
	asm	mov	si, word ptr programRegs.esi
	asm	mov	di, word ptr programRegs.edi
	asm	mov	es, word ptr programRegs.segES
	asm	mov	ax, word ptr programRegs.eax
	asm	mov	bx, word ptr programRegs.ebx
	asm	mov	cx, word ptr programRegs.ecx
	asm	mov	dx, word ptr programRegs.edx
	asm	cli
	asm	mov	ss, word ptr programRegs.segSS
	asm	mov	sp, word ptr programRegs.esp
	asm	sti
	asm	push	word ptr programRegs.flagBits
	asm	push	word ptr programRegs.segCS
	asm	push	word ptr programRegs.ip
	asm	mov	ds, word ptr programRegs.segDS
	asm	iret
}
#else
/* goes on with the program */
void far resume(void)
{
	beforeStep();
	if (cpuType == CPU_386) {
		asm	.386
		asm	mov	eax, dword ptr programRegs.eax
		asm	mov	ebx, dword ptr programRegs.ebx
		asm	mov	ecx, dword ptr programRegs.ecx
		asm	mov	edx, dword ptr programRegs.edx
		asm	mov	esi, dword ptr programRegs.esi
		asm	mov	edi, dword ptr programRegs.edi
		asm	mov	ebp, dword ptr programRegs.ebp
		asm	mov	esp, dword ptr programRegs.esp
		asm	mov	fs, word ptr programRegs.segFS
		asm	mov	gs, word ptr programRegs.segGS
		asm	.8086
	} else {
		asm	mov	bp, word ptr programRegs.ebp
		asm	mov	si, word ptr programRegs.esi
		asm	mov	di, word ptr programRegs.edi
		asm	mov	ax, word ptr programRegs.eax
		asm	mov	bx, word ptr programRegs.ebx
		asm	mov	cx, word ptr programRegs.ecx
		asm	mov	dx, word ptr programRegs.edx
	}
	asm	mov	ss, word ptr programRegs.segSS
	asm	mov	sp, word ptr programRegs.esp
	asm	push	word ptr programRegs.flagBits
	asm	push	word ptr programRegs.segCS
	asm	push	word ptr programRegs.ip
	if (isTiming) {
		resultTo = &startTime;
		readTimer();
	}
	nowInProgram = 1;
	asm	mov	es, word ptr programRegs.segES
	asm	mov	ds, word ptr programRegs.segDS
	asm	iret
}

/* no timer interrupts while the BIOS or the program handles a key */
void far keyboardHandler(void)
{
	asm	pop	di			/* the compiler pushed them */
	asm	pop	si
	asm	push	ax
	asm	push	ds
	asm	mov	ax, DGROUP
	asm	mov	ds, ax
	asm	in	al, PIC_MASK
	asm	or	al, 1
	asm	out	PIC_MASK, al
	asm	pushf
	asm	call	dword ptr oldKeyboard
	asm	in	al, PIC_MASK
	asm	and	al, 0FEh
	asm	out	PIC_MASK, al
	asm	pop	ds
	asm	pop	ax
	asm	iret
}

/* the timer's handler with useTicksOnly: the timer runs at setRate()'s rate. The old handler gets its 18.2
   ticks in a second; the profiler gets each one that comes while the program runs */
void far tickHandler(void)
{
	asm	pop	di
	asm	pop	si
	asm	push	ds
	asm	push	ax
	asm	push	dx
	asm	mov	ax, DGROUP
	asm	mov	ds, ax
	if ((clockSince = clockSince + countLength) >= 65536L) {
		clockSince -= 65536L;
		asm	pushf
		asm	call	dword ptr realTimer
	} else {
		asm	sti
		asm	mov	al, 20h
		asm	out	20h, al
	}
	asm	cli
	asm	pop	dx
	asm	pop	ax
	if (nowInProgram) {
		nowInProgram = 0;
		asm	pop	word ptr programRegs.segDS
		asm	mov	word ptr programRegs.eax, ax
		asm	mov	word ptr programRegs.ebx, bx
		asm	mov	word ptr programRegs.ecx, cx
		asm	mov	word ptr programRegs.edx, dx
		asm	mov	word ptr programRegs.ebp, bp
		asm	mov	word ptr programRegs.esi, si
		asm	mov	word ptr programRegs.edi, di
		asm	mov	word ptr programRegs.segES, es
		asm	mov	word ptr programRegs.segSS, ss
		asm	pop	word ptr programRegs.ip
		asm	pop	word ptr programRegs.segCS
		asm	pop	word ptr programRegs.flagBits
		asm	mov	word ptr programRegs.esp, sp
		asm	mov	ax, ds
		asm	mov	es, ax
		asm	mov	ss, ax
		asm	mov	sp, savedSP
		asm	sti
		countTick();
		asm	cli
		asm	mov	bp, word ptr programRegs.ebp
		asm	mov	si, word ptr programRegs.esi
		asm	mov	di, word ptr programRegs.edi
		asm	mov	es, word ptr programRegs.segES
		asm	mov	dx, word ptr programRegs.edx
		asm	mov	cx, word ptr programRegs.ecx
		asm	mov	bx, word ptr programRegs.ebx
		asm	mov	ax, word ptr programRegs.eax
		asm	mov	ss, word ptr programRegs.segSS
		asm	mov	sp, word ptr programRegs.esp
		asm	push	word ptr programRegs.flagBits
		asm	push	word ptr programRegs.segCS
		asm	push	word ptr programRegs.ip
		asm	push	word ptr programRegs.segDS
		nowInProgram = 1;
	}
	asm	pop	ds
	asm	iret
}

/* makes the timer interrupt come rate times in a second */
void far pascal setRate(int rate)
{
	char low, high;
	long divisor;

	divisor = rate;
	if ((divisor = TIMER_CLOCK / rate) > 0xFFFFL) {	/* slower than the timer can */
		rate = 0;			/* 65536 */
		countLength = 65536L;
	} else {
		rate = divisor;
		countLength = rate;			/* bug: negative when it is above 32767, for a rate of 19 to 36 */
	}
	low = rate & 0xFF;
	high = (rate >> 8) & 0xFF;
	asm	mov	al, 36h			/* channel 0, two bytes, mode 3 */
	asm	out	TIMER_MODE, al
	asm	mov	al, low
	asm	out	TIMER, al
	asm	mov	al, high
	asm	out	TIMER, al
}
#endif

/* DOS's function to load a program without running it; -1 when it cannot, and errno is DOS's error then */
int far pascal exec(char *name, void *block)
{
	asm	mov	keepSP, sp
	asm	mov	savedSS, ss
	asm	mov	ax, ds
	asm	mov	es, ax
	asm	mov	bx, block
	asm	mov	dx, name
	asm	mov	ah, 4Bh
	asm	mov	al, 1
	asm	int	21h
#ifdef TFREMOTE
	asm	mov	dx, DGROUP
#else
	asm	mov	dx, seg errno		/* match: DGROUP too, but this puts the relocations in order */
#endif
	asm	mov	ds, dx
	asm	cli
	asm	mov	ss, savedSS
	asm	mov	sp, keepSP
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
int far detectCpu(void)
{
	asm	push	sp			/* the 286 and later push it as it was before */
	asm	pop	ax
	asm	cmp	ax, sp
	asm	je	protected
	asm	jmp	short old
protected:
	asm	.386p
	asm	sgdt	fword ptr descriptorTable
	asm	cmp	byte ptr descriptorTable[5], 0FFh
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

#ifndef TFREMOTE
/* sets fpuKind as Borland's start-up code: 1 8087, 2 287, 3 387; and 4 for the 486's */
void far detectFpu(void)
{
	int34 = getvect(EMULATORINT);
	asm	noemul
	asm	mov	bx, 0
	asm	fninit
	asm	mov	byte ptr control + 1, 0
	asm	fnstcw	control
	asm	mov	ah, byte ptr control + 1
	asm	cmp	ah, 3
	asm	jne	found
	asm	mov	bx, 1
	asm	and	control, 0FF7Fh	/* only an 8087 masks its interrupts by an instruction */
	asm	fldcw	control
	asm	fdisi
	asm	fstcw	control
	asm	test	control, 80h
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
#ifdef BC30
	asm	mov	fpuKind, bl
	if (fpuKind == 3 && cpuType == 4)
		fpuKind = 4;
#else
	asm	mov	fpuKind, bx
	if (fpuKind == 3 && cpuType == 4)
		*(int *)&fpuKind = 4;
#endif
}

/* keeps the state of the 8087 or of the program's emulator in savedFpu */
void far saveFpu(void)
{
	fpuPatched = 0;
	if (emulator()) {
		asm	mov	keepSP, sp
		asm	mov	savedSS, ss
		asm	mov	ss, word ptr programRegs.segSS
		asm	mov	sp, word ptr programRegs.esp
		asm	instruction	label byte
		asm	fsave	savedFpu
		asm	cmp	byte ptr cs:instruction, INSTRUCTION_INT
		asm	je	still
		fpuPatched = 1;
still:
		asm	mov	ss, savedSS
		asm	mov	sp, keepSP
	} else if (fpuKind) {
		asm	noemul
		asm	fnsave	savedFpu
		asm	fwait
		asm	emul
		fpuPatched = 1;
	}
}

/* loads the program's 8087 again, or its emulator's, which needs the program's stack segment */
void far restoreFpu(void)
{
	if (emulator()) {
		asm	mov	keepSP, sp
		asm	mov	savedSS, ss
		asm	mov	ss, word ptr programRegs.segSS
		asm	mov	sp, word ptr programRegs.esp
		asm	frstor	savedFpu
		asm	mov	ss, savedSS
		asm	mov	sp, keepSP
	} else if (fpuKind) {
		asm	noemul
		asm	frstor	savedFpu
		asm	emul
	}
}
#endif

/* length bytes from segment:start become value */
void far fillMemory(unsigned segment, unsigned start, char value, unsigned length)
{
	asm	push	di
	asm	mov	es, segment
	asm	mov	di, start
	asm	mov	cx, length
	asm	mov	al, value
	asm	cld
	asm	rep	stosb
	asm	pop	di
}

#ifndef TFREMOTE
/* 0: no 8087, 1: an emulator, 2: 8087, 3: 287, 4: 387, 5: 486 */
int far fpuType(void)
{
	if (emulator() && !fpuPatched)
		return 1;
#ifdef BC30
	if (!fpuKind)
#else
	if (fpuKind == 0)
#endif
		return 0;
	return fpuKind + 1;
}
#else
/* puts the time in *resultTo, in counts of the timer: the low word is what it has counted, the high word
   the BIOS's ticks, with one more when the interrupt for it is still to come. Keeps all registers */
void far readTimer(void)
{
	asm	pushf
	asm	cli
	asm	push	ax
	asm	push	bx
	asm	push	dx
	asm	xor	al, al			/* keep the count of channel 0 */
	asm	out	TIMER_MODE, al
	asm	jmp	short $+2
	asm	in	al, TIMER
	asm	jmp	short $+2
	asm	mov	dl, al
	asm	in	al, TIMER
	asm	mov	dh, al
	asm	dec	dx
	asm	not	dx			/* it counts down */
	asm	mov	ax, dx
	asm	push	es
	asm	les	bx, biosTicks
	asm	mov	dx, es:[bx]
	asm	pop	es
	asm	mov	bx, resultTo
	asm	mov	[bx], ax
	asm	mov	al, 0Ah			/* which interrupts wait? */
	asm	out	20h, al
	asm	jmp	short $+2
	asm	in	al, 20h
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

/* the timer as the BIOS sets it, from 65536 down in mode 3 */
void far normalTimer(void)
{
	asm	cli
	asm	mov	al, 36h
	asm	out	TIMER_MODE, al
	asm	jmp	short $+2
	asm	mov	al, 0
	asm	out	TIMER, al
	asm	jmp	short $+2
	asm	out	TIMER, al
	asm	sti
}

/* the timer in mode 2, in which it counts down by ones and not by twos */
void far exactTimer(void)
{
	irq0CountedSince = 0;
	asm	cli
	asm	mov	al, 34h
	asm	out	TIMER_MODE, al
	asm	jmp	short $+2
	asm	mov	al, 0
	asm	out	TIMER, al
	asm	jmp	short $+2
	asm	out	TIMER, al
	asm	sti
}

/* the timer's handler without useTicksOnly: counts, and goes on in the old handler, with the flags of the
   interrupted program but without interrupts */
void far timerHandler(void)
{
	asm	sti
	asm	sub	sp, 6
	asm	push	ax
	asm	push	dx
	asm	push	ds
	asm	mov	ax, DGROUP
	asm	mov	ds, ax
	asm	push	bp
	asm	mov	bp, sp
	asm	mov	ax, [bp + 18]
	asm	and	ax, 0FDFFh
	asm	mov	[bp + 12], ax
	asm	mov	ax, word ptr realTimer
	asm	mov	[bp + 8], ax
	asm	mov	ax, word ptr realTimer + 2
	asm	mov	[bp + 10], ax
	asm	pop	bp
	irq0CountedSince++;
	asm	pop	ds
	asm	pop	dx
	asm	pop	ax
	asm	iret
}

/* takes the time that readTimer() takes, for timeTimer() and timeHooks(). Gives in al whether a timer
   interrupt waits: then it must be done again */
void far readTimer2(void)
{
	asm	pushf
	asm	cli
	asm	push	ax
	asm	push	bx
	asm	push	dx
	asm	xor	al, al
	asm	out	TIMER_MODE, al
	asm	jmp	short $+2
	asm	in	al, TIMER
	asm	jmp	short $+2
	asm	mov	dl, al
	asm	in	al, TIMER
	asm	mov	dh, al
	asm	dec	dx
	asm	not	dx
	asm	mov	bx, resultTo
	asm	mov	[bx], dx
	asm	mov	dx, word ptr irq0CountedSince
	asm	mov	al, 0Ah
	asm	out	20h, al
	asm	jmp	short $+2
	asm	in	al, 20h
	asm	and	al, 1
	asm	je	noTick
noTick:
	asm	mov	[bx + 2], dx
	asm	pop	dx
	asm	pop	bx
	asm	pop	bx			/* not ax: al is the answer */
	asm	popf
}

/* measures overhead: does what stop() and resume() do between the two times they read */
void far timeTimer(void)
{
	char again;

	isTiming = 1;
	exactTimer();
	do {
		again = 0;
		resultTo = &stoppedTime;
		asm	cli
		readTimer2();
		asm	push	ax
		asm	mov	al, 3
		asm	pop	ax
		asm	mov	dx, DGROUP
		asm	mov	ds, dx
		asm	cmp	nowInProgram, 0
		asm	jne	next
next:
		nowInProgram = 0;
		asm	push	ax
		asm	pop	ax
		asm	push	ax
		asm	pop	ax
		resultTo = &startTime;
		asm	mov	ax, word ptr programRegs.segES
		asm	mov	ax, word ptr programRegs.segDS
		readTimer2();
		asm	and	al, 1
		asm	mov	again, al
		asm	sti
	} while (again != 0);
	overhead = (unsigned)startTime - (unsigned)stoppedTime;
	normalTimer();
}
#endif
