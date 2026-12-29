/* opts: -mm -O -d -k- */
/* CHILD.C: the program that is debugged: its memory, its PSP and its interrupt vectors, and what the
   debugger is told when it stops */
#include <stdio.h>
#include <string.h>
#include <mem.h>
#include <alloc.h>
#include <bios.h>
#include <dir.h>
#include <dos.h>
#include <errno.h>
#include <io.h>
#include <process.h>
#include "REMOTE.H"
#include "TDREMOTE.H"

#define EMS		0x67
#define TIMERINT	8
#define KEYBOARDINT	9
#define FIRSTFILE	5	/* DOS's own handles are before it */
#define NFILES		20

/* DOS functions */
#define DOS_VERSION	0x30
#define DOS_EXITCODE	0x4D
#define DOS_SETPSP	0x50
#define DOS_GETPSP	0x51
#define DOS_NEWPSP	0x5500	/* makes a PSP, and makes it the current one */

#define ALLMEMORY	0xFFFF	/* allocmem(): more than there is; it returns how much there is */
#define PARAS_64K	0x1000	/* paragraphs in 64 KB */
#define SCREEN		0xA000	/* the segment where a program's memory ends */

/* the port of the memory parity check */
#define PARITY_PORT	0x61
#define PARITY_OFF	0x30

/* the start-up module's */
extern unsigned _envseg;	/* of our environment */
extern void far *_brklvl;	/* the end of our memory */

/* parts of a PSP */
#define PSP_END		2	/* where the memory ends */
#define PSP_TERMINATE	0xA
#define PSP_PARENT	0x16
#define PSP_ENVIRONMENT	0x2C

/* 8086 instructions */
#define PUSHCS		0x0E
#define CALLFAR		0x9A
#define BREAKPOINT	0xCC
#define CALL		0xE8
#define IRET		0xCF
#define INDIRECT	0xFF	/* with these in the next byte: */
#define INDIRECT_MASK	0x38
#define INDIRECT_CALL	0x10
#define INDIRECT_CALLFAR 0x18

#define STUB_SEGMENT	0x10	/* in an overlay's stub: where the overlay is, 0 when it is not in memory */

#define EMULATOR_MARK	0x87756D65L	/* "emu", 87h */

#define PSPWORD(psp, offset)	(*(unsigned far *)MK_FP(psp, offset))

#ifndef TFREMOTE
char resident = 0;		/* TDREMOTE has become resident */
#else
char timerRate = 1;
#endif
char emsName[] = "EMMXXXX0";
#ifdef TFREMOTE
int overlayCall = 0x3FCD;	/* int 3Fh: calls a function in an overlay */
#endif

/* match: the compiler puts these in the order of a sum over their names */
unsigned dosPsp;		/* DOS's, as switchPsp left it */
unsigned pagesElsewhere;		/* never set */
unsigned programPsp;		/* DOS's while the program runs: it may start others */
#ifndef TFREMOTE
vector int34;
#endif
unsigned programSegment;	/* its PSP, 0 without a program */
#ifndef TFREMOTE
unsigned programSegment2;	/* the same; not used */
#endif
unsigned emsUsed;		/* pages, before the program */
unsigned ourPsp;
unsigned emsFrame;		/* the page frame's segment; 0 without EMS */
#ifndef TFREMOTE
struct fpu savedFpu;
#endif
#ifdef TFREMOTE
char useTicksOnly;
long programTicksSent;
char hasStubs;
vector oldKeyboard;
char callKind;			/* CALL_NEAR etc., of the function that a breakpoint is in */
vector realTimer;
char far *runPoint;
char timeRuns;			/* startTimer() has been called */
#endif
vector startVectors[NVECTORS];	/* interrupts 0 to 33h as they were at the start */

/* is there an EMS driver? Then its interrupt goes to a segment that has the driver's name at 10 */
int far emsPresent(void)
{
	asm	push	di
	asm	push	si
	asm	mov	ah, 35h
	asm	mov	al, EMS
	asm	int	21h
	asm	mov	di, 10
	asm	lea	si, emsName
	asm	mov	cx, 8
	asm	cld
	asm	repe	cmpsb
	asm	jne	absent
	asm	mov	ax, 1
	asm	jmp	short done
absent:
	asm	mov	ax, 0
done:
	asm	pop	si
	asm	pop	di
}

void far emsError(void)
{
	fatal("EMS error");
}

/* what EMS tells of each handle */
struct handle {
	int number, pages;
};

/* EMS pages in use */
int far emsPagesUsed(void)
{
	int handles;
	int total;
	struct handle table[255];
	register struct handle *p;

	p = table;
	total = 0;
	asm	mov	ax, ds
	asm	mov	es, ax
	asm	lea	di, table
	asm	mov	ah, 4Dh
	asm	int	EMS
	asm	or	ah, ah
	asm	je	ok
	emsError();
ok:
	handles = _BX;
	while (handles--) {
		total += p->pages;
		p++;
	}
	return total;
}

/* looks for EMS, and notes how much of it is in use before a program is loaded */
void far emsInit(void)
{
	if (emsPresent()) {
		asm	mov	ah, 41h
		asm	int	EMS
		asm	or	ah, ah
		asm	je	ok
		emsError();
ok:
		emsFrame = _BX;
		emsUsed = emsPagesUsed();
	}
}

/* the free pages; 0 after an error */
int far emsPagesFree(void)
{
	asm	mov	ah, 42h
	asm	int	EMS
	asm	or	ah, ah
	asm	je	ok
	asm	mov	bx, 0
ok:
	return _BX;
}

/* DOS's current PSP: it decides whose the open files and the memory are */
unsigned far getPsp(void)
{
	union REGS r;

	r.h.ah = DOS_GETPSP;
	intdos(&r, &r);
	return r.x.bx;
}

#ifndef TFREMOTE
/* makes psp the current one */
void far setPsp(register unsigned psp)
{
	union REGS r;

	r.h.ah = DOS_SETPSP;
	r.x.bx = psp;
	intdos(&r, &r);
}

/* the same, when it is not the current one yet; dosPsp keeps it */
void far pascal switchPsp(register unsigned psp)
{
	if (psp != dosPsp) {
		dosPsp = psp;
		setPsp(psp);
	}
}
#else
/* makes psp DOS's current PSP, when it is not yet; dosPsp keeps it */
void far pascal switchPsp(register unsigned psp)
{
	union REGS r;

	if (psp != dosPsp) {
		dosPsp = psp;
		r.h.ah = DOS_SETPSP;
		r.x.bx = psp;
		intdos(&r, &r);
	}
}
#endif

/* a new program's flags: only the interrupts are on */
void far initFlags(void)
{
	*(unsigned *)&programRegs.flags = 0;
	programRegs.flags.interrupts = 1;
}

/* R_NEWPROGRAM: makes a program of up to 64 KB with nothing in it but a PSP */
void far newProgram(void)
{
	union REGS r;
	register unsigned size;

	size = allocmem(ALLMEMORY, 0);
	if (size > PARAS_64K)
		size = PARAS_64K;
	allocmem(size, &programSegment);
	ourPsp = getPsp();
	r.x.ax = DOS_NEWPSP;
	r.x.bx = programSegment - 1;
	r.x.dx = programSegment;
	r.x.si = PSPWORD(ourPsp, PSP_END);
	intdos(&r, &r);
#ifndef TFREMOTE
	programSegment2 =
#endif
	programSegment = programPsp = getPsp();
	switchPsp(ourPsp);
	PSPWORD(programSegment, PSP_ENVIRONMENT) = 0;
	programRegs.cs = programRegs.ss = programRegs.ds = programRegs.es = programSegment;
	programRegs.ip = 0x100;				/* behind the PSP */
	*(unsigned *)&programRegs.esp = 0x80;		/* a small stack in it, before the arguments */
	initFlags();
}

/* removes the program */
void far endProgram(void)
{
	register unsigned environment;
	register int file;

	if (programSegment) {
		environment = PSPWORD(programSegment, PSP_ENVIRONMENT);
		restoreVectors();
		if (environment)
			freemem(environment);
		switchPsp(programSegment);
		for (file = FIRSTFILE; file < NFILES; file++)
			_close(file);
		switchPsp(ourPsp);
		freemem(programSegment);
		programSegment = 0;
		while (bioskey(1))
			bioskey(0);
	}
	memset(&programRegs, 0, sizeof programRegs);
#ifdef TFREMOTE
	hasStubs = 0;
#endif
}

/* R_RUN: goes on with the program; programStopped() goes on here */
void far runProgram(void)
{
#ifdef TFREMOTE
	runPoint = *(void far **)&programRegs.ip = ARGUMENTS(struct runArguments)->address;
	*(int *)&programRegs.flags = ARGUMENTS(struct runArguments)->runFlags;
#endif
	switchPsp(programPsp);
#ifndef TFREMOTE
	restoreFpu();
#endif
	resume();
}

/* DOS's parameters for loading a program without running it */
struct execBlock {
	unsigned environment;
	char far *arguments;
	void far *fcb1;
	void far *fcb2;
	unsigned sp, ss, ip, cs;	/* the answer */
};

/* loads a program; gives 0, or -1 or 6 when it cannot be done. arguments must have two bytes behind it */
int far loadProgram(char *name, register char *arguments, unsigned *segment)
{
	int length;
	char *rest;
	struct execBlock block;
	struct xfcb fcb1, fcb2;
	register int file;

	ourPsp = getPsp();
	length = strlen(arguments);
	movmem(arguments, arguments + 1, length);
	arguments[0] = length;
	arguments[length + 1] = '\r';
	arguments[length + 2] = 0;
	block.environment = _envseg;
	block.arguments = arguments;
	rest = parsfnm(arguments + 1, &fcb1.xfcb_fcb, 1);
	parsfnm(rest, &fcb2.xfcb_fcb, 1);
	block.fcb1 = &fcb1.xfcb_fcb;
	block.fcb2 = &fcb2.xfcb_fcb;
	if (exec(name, &block) < 0) {
		if (errno == ENOMEM)
			return 6;
		return -1;
	}
	for (file = FIRSTFILE; file < NFILES; file++)
		_close(file);
#ifndef TFREMOTE
	programSegment2 =
#endif
	programSegment = *segment = getPsp();
	switchPsp(ourPsp);
	asm	mov	es, programSegment
	asm	mov	word ptr es:[PSP_TERMINATE], offset terminated
	asm	mov	word ptr es:[PSP_TERMINATE + 2], seg terminated
	programRegs.es = programRegs.ds = programPsp = programSegment;
	programRegs.cs = block.cs;
	programRegs.ip = block.ip;
	programRegs.ss = block.ss;
	*(unsigned *)&programRegs.esp = block.sp;
	initFlags();
	restoreVectors();
	return 0;
}

#ifndef TFREMOTE
/* has the program installed Borland's floating-point emulator? Its handler has the offset of a
   signature just before it */
int far emulator(void)
{
	unsigned far *p;

	p = (unsigned far *)getvect(EMULATORINT);
	if (p != NULL && *(char far *)p != (char)IRET && p != (unsigned far *)int34) {
		long signature;
		unsigned far *q;

		p--;
		FP_SEG(q) = programRegs.ss;
		FP_OFF(q) = *p;
		signature = *(long far *)q;
		return signature == EMULATOR_MARK;
	}
	return 0;
}

#else

/* does an overlay's stub begin at segment? */
static int far pascal isStub(register unsigned segment)
{
	if (hasStubs && segment < SCREEN && segment >= ourPsp && *(int far *)MK_FP(segment, 0) == overlayCall)
		return 1;
	return 0;
}

/* replaces the segment of a stub by that of its overlay; 0 when that is not in memory */
static int far pascal overlaySegment(register unsigned *segment)
{
	if ((*segment = *(unsigned far *)MK_FP(*segment, STUB_SEGMENT)) == 0)
		return 0;
	return 1;
}

/* replaces the segment of an overlay stub, if it is one, by where its code is; 0 when that is not in memory */
static int far pascal realSegment(register unsigned *segment)
{
	if (isStub(*segment))
		return overlaySegment(segment);
	return 1;
}

/* is an indirect call, FF /2 or FF /3, just before segment:offset? */
static int near pascal isIndirectCall(register unsigned segment, register unsigned offset, register int isFar)
{
	register int length;

	offset -= 2;
	for (length = 2; length <= 4; length++, offset--)
		if (*(unsigned char far *)MK_FP(segment, offset) == INDIRECT &&
		    (*(char far *)MK_FP(segment, offset + 1) & INDIRECT_MASK) == (isFar ? INDIRECT_CALLFAR : INDIRECT_CALL))
			return 1;
	return 0;
}

/* a word on the program's stack */
#define STACK(n)	(*(unsigned far *)MK_FP(programRegs.ss, *(unsigned *)&programRegs.esp + (n)))

/* sets callKind: how the function at address, whose first instruction is next, was called. It looks at
   the instruction before the return address */
static void near pascal findCall(register void far **address)
{
	register unsigned offset;
	void far *target;
	unsigned segment;
	unsigned char opcode;
	char farCall, nearCall;

	farCall = 0;
	nearCall = 0;
	opcode = *(char far *)MK_FP(programRegs.cs, (offset = STACK(0)) - 3);
	if ((opcode == CALL || opcode == BREAKPOINT) &&
	    *(int far *)MK_FP(programRegs.cs, offset - 2) + offset == FP_OFF(*address)) {
		if (*(char far *)MK_FP(programRegs.cs, offset - 4) == PUSHCS)
			farCall = 1;
		else
			nearCall = 1;
	} else {
		opcode = *(char far *)MK_FP(segment = STACK(2), (offset = STACK(0)) - 5);
		if (opcode == CALLFAR || opcode == BREAKPOINT) {
			FP_OFF(target) = *(unsigned far *)MK_FP(segment, offset - 4);
			FP_SEG(target) = *(unsigned far *)MK_FP(segment, offset - 2);
			if (*address == target)
				farCall = 1;
		} else if (hasStubs && *(int far *)MK_FP(segment, offset) == overlayCall)
			farCall = 1;
	}
	if (!farCall && !nearCall) {
		if (hasStubs && isStub(FP_SEG(target))) {
			if (*(int far *)target == overlayCall)
				FP_OFF(target) += 2;
			else
				FP_OFF(target)++;
			FP_OFF(target) = *(unsigned far *)target;
			realSegment(&FP_SEG(target));
			if (*address == target)
				farCall = 1;
		}
		if (!nearCall && !farCall)
			if (isIndirectCall(programRegs.cs, offset, 0))
				nearCall = 1;
			else if (isIndirectCall(segment, offset, 1))
				farCall = 1;
	}
	if (farCall ^ nearCall)
		callKind = farCall ? CALL_FAR : CALL_NEAR;
	else if (!farCall && !nearCall)
		callKind = CALL_UNKNOWN;
	else
		callKind = -1;
}

#endif

/* the program has stopped: tells the debugger why */
#ifndef TFREMOTE
void far programStopped(void)
{
	saveFpu();
	answer.length = 4;
	*(int *)answer.data = stopWhy;
	if (stopWhy == STOP_END) {
		asm	mov	ah, 4Dh			/* DOS: the exit code */
		asm	int	21h
		*(int *)(answer.data + 2) = _AX;
	}
	answer.data[4] = fpuType();		/* bug: not sent, the length is 4 */
	sendPacket();
	programPsp = getPsp();
	serve();
}
#else
void far programStopped(void)
{
	long time;
	char far *address;

	if (stopWhy == STOP_BREAKPOINT) {
		address = *(char far **)&programRegs.ip;
		address--;
		findCall(&address);
	}
	answer.length = sizeof(struct stopAnswer);
	answer.data[0] = stopWhy;
	if (stopWhy == STOP_END) {
		answer.data[1] = bdos(DOS_EXITCODE, 0, 0);		/* the exit code */
		while (bioskey(1))
			bioskey(0);
	} else {
		ANSWER_AS(struct stopAnswer).address = *(void far **)&programRegs.ip;
		ANSWER_AS(struct stopAnswer).callKind = callKind;
		ANSWER_AS(struct stopAnswer).stopFlags = *(int *)&programRegs.flags;
		ANSWER_AS(struct stopAnswer).stopSS = programRegs.ss;
		ANSWER_AS(struct stopAnswer).stopSP = *(int *)&programRegs.esp;
	}
	time = stoppedTime - startTime;
	if (overhead >= time)
		time = 1;
	else
		time -= overhead;
	ANSWER_AS(struct stopAnswer).time = time;
	sendPacket();
	programPsp = getPsp();
	serve();
}
#endif

/* switches the memory parity check off and on again */
void far resetNMI(void)
{
	int bits;

	bits = inportb(PARITY_PORT) | PARITY_OFF;
	outportb(PARITY_PORT, bits);
	bits = inportb(PARITY_PORT) & ~PARITY_OFF;
	outportb(PARITY_PORT, bits);
}

#ifndef TFREMOTE
/* is there an 8087, or has the program an emulator? Not used */
int far hasFpu(void)
{
	return _8087 || emulator();
}

#endif
#ifdef TFREMOTE
/* carries out requests until the profiler sends an acknowledgement */
void far waitAcknowledge(void)
{
	for (;;)
		if (received()) {
			if (request.length == 0)
				break;
			dispatch();
		}
}
#endif

/* the program's overlay manager has loaded an overlay: tells the debugger, and carries out requests
   until it sends an acknowledgement */
void far pascal overlayLoaded(int function, register unsigned segment, register unsigned offset)
{
#ifndef TFREMOTE
	answer.length = 9;
	ANSWER_AS(struct overlayAnswer).reason = STOP_OVERLAY;
	ANSWER_AS(struct overlayAnswer).offset = offset;
	ANSWER_AS(struct overlayAnswer).segment = segment;
	ANSWER_AS(struct overlayAnswer).function = function;
	sendPacket();
	for (;;)
		if (received()) {
			if (request.length == 0)
				break;
			dispatch();
		}
#else
	long time;

	answer.length = sizeof(struct overlayAnswer);
	ANSWER_AS(struct overlayAnswer).reason = STOP_OVERLAY;
	ANSWER_AS(struct overlayAnswer).offset = offset;
	ANSWER_AS(struct overlayAnswer).segment = segment;
	ANSWER_AS(struct overlayAnswer).function = function;
	time = stoppedTime - startTime;
	if (overhead >= time)
		time = 1;
	else
		time -= overhead;
	ANSWER_AS(struct overlayAnswer).time = time;
	sendPacket();
	waitAcknowledge();
#endif
}

#ifdef TFREMOTE
/* useTicksOnly: a tick; tells where the program is */
void far countTick(void)
{
	answer.length = 7;
	ANSWER_AS(struct stopAnswer).reason = STOP_TICK;
	ANSWER_AS(struct stopAnswer).address = *(void far **)&programRegs.ip;
	sendPacket();
	waitAcknowledge();
	programTicksSent++;
}
#endif

#define TO_KB(paragraphs)	((paragraphs) >> 6)

/* R_MEMORYINFO */
void far memoryInfo(void)
{
	unsigned free;
	char *p;
	register struct memoryAnswer *info;
	register int n;

	info = (struct memoryAnswer *)answer.data;
	free = allocmem(ALLMEMORY, 0);
	info->below = TO_KB(_psp);
	info->ours = TO_KB(_DS + (_stklen >> 4) - _psp);
	info->zero = 0;
	info->program = stopWhy == STOP_END ? 0 : TO_KB(PSPWORD(_psp, PSP_END) - programSegment - free);
	info->free = TO_KB(free);
	info->ems = emsFrame != 0;
	if (info->ems) {
		info->emsBefore = emsUsed << 4;
		info->emsZero = 0;
		info->emsProgram = (emsPagesUsed() - (emsUsed + pagesElsewhere)) << 4;
		info->emsFree = emsPagesFree() << 4;
	}
	info->dosVersion = bdos(DOS_VERSION, 0, 0);
	info->zero2 = 0;
	p = info->changed;
	for (n = 0; n < NVECTORS; n++)
		*p++ = startVectors[n] != *(vector far *)MK_FP(0, n * 4);
	answer.length = sizeof *info;
	sendPacket();
}

/* keeps the first NVECTORS interrupt vectors in startVectors */
void far saveVectors(void)
{
	movedata(0, 0, _DS, (unsigned)startVectors, sizeof startVectors);
}

/* and puts them back, after a program */
void far restoreVectors(void)
{
	movedata(_DS, (unsigned)startVectors, 0, 0, sizeof startVectors);
}

/* at the start: which PSP is TDREMOTE's? */
void far findPsp(void)
{
	ourPsp = getPsp();
	usePsp();
}

/* DOS shall work for TDREMOTE, not for the program */
void far usePsp(void)
{
	switchPsp(ourPsp);
}

#ifndef TFREMOTE
/* the same, whatever dosPsp says */
void far restorePsp(void)
{
	setPsp(ourPsp);
}

/* R_RESIDENT: leaves TDREMOTE and the program in memory */
void far stayResident(void)
{
	beforeStep();
	resident++;
	keep(0, FP_SEG(_brklvl) - _psp);
}

/* the debugger has gone while TDREMOTE is resident: frees the program that is running, but not
   the command interpreter, which is its own parent, nor the program that was loaded */
void far freeResident(void)
{
	if (PSPWORD(programPsp, PSP_PARENT) != programPsp && programPsp != programSegment) {
		freemem(PSPWORD(programPsp, PSP_ENVIRONMENT));
		freemem(programPsp);
	}
}
#else

/* starts measuring time, or counting ticks */
void far startTimer(void)
{
	if (timeRuns)
		stopTimer();
	realTimer = getvect(TIMERINT);
	oldKeyboard = getvect(KEYBOARDINT);
	setvect(KEYBOARDINT, (vector)keyboardHandler);
	if (useTicksOnly) {
		setvect(TIMERINT, (vector)tickHandler);
		setRate(timerRate);
	} else {
		exactTimer();
		setvect(TIMERINT, (vector)timerHandler);
		isTiming = 1;
	}
	timeRuns = 1;
}

/* stops what startTimer() started */
void far stopTimer(void)
{
	if (timeRuns) {
		setvect(TIMERINT, realTimer);
		setvect(KEYBOARDINT, oldKeyboard);
		normalTimer();
		timeRuns = 0;
	}
}

#endif
