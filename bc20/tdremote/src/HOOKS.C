/* opts: -mm -O -d -k- -r- */
/* opts30: -mm -O -Z -d -k- -r- -B */
/* HOOKS.C: only in TFREMOTE: measures the time that interrupts take, for R_HOOK. Each hooked interrupt
   has a number here, its place in hooks; int 21h always has the last one. */
#include <stdio.h>
#include <dos.h>
#include "REMOTE.H"
#include "TDREMOTE.H"

#define NHOOKS		6
#define DOS		0x21
#define DOSHOOK		(NHOOKS - 1)

/* DOS functions */
#define CREATE		0x3C
#define WRITE		0x40

static void near reportFile(void);
static void near pascal report(int n);
void far dosHook(void);
void far hook0(void);
void far hook1(void);
void far hook2(void);
void far hook3(void);
void far hook4(void);

struct hook {
	unsigned char number;		/* of the interrupt */
	void (far *handler)(void);
	char active;
} hooks[NHOOKS] = {
	{ 0, hook0, 0 }, { 0, hook1, 0 }, { 0, hook2, 0 }, { 0, hook3, 0 }, { 0, hook4, 0 }, { DOS, dosHook, 0 }
};

/* match: as in CPU.C. The four with _cs point to variables in the code segment, in hookReturn() */
#ifdef BC30
char hookCount;
char intNumber;
vector _cs *savedVectorTable;
char _cs *functions;
char _cs *depthNow;
char _cs *dosPlace;
unsigned hookSS;
unsigned hookSP;
unsigned dosDs;				/* ax, ds and the flags after a DOS call */
unsigned dosAx;
unsigned flagsReturned;
void far *fileBufferAddress;		/* ds:dx of the last DOS call with a file */
long callStarted[NHOOKS];		/* when each interrupt was called */
unsigned ourMeasuring;			/* of measuring: timeHooks() */
long returnedTime;			/* when it returned */
#else
/* the first two and `depthNow' and `functions' point to variables in the code segment, in hookReturn() */
char _cs *dosPlace;
vector _cs *savedVectorTable;
char hookCount;
void far *fileBufferAddress;		/* ds:dx of the last DOS call with a file */
unsigned dosAx;			/* ax, ds and the flags after a DOS call */
unsigned dosDs;
unsigned flagsReturned;
char _cs *depthNow;
char _cs *functions;
long callStarted[NHOOKS];		/* when each interrupt was called */
unsigned hookSS;
unsigned hookSP;
char intNumber;
long returnedTime;			/* when it returned */
unsigned ourMeasuring;		/* of measuring: timeHooks() */
#endif

/* the end of a handler: al is the hook's number. On the stack are the return address of this function
   and ax, then the return address of the interrupt */
static void near hookReturn(void)
{
	asm	pop	di			/* the compiler pushed them */
	asm	pop	si
	asm	sti
	asm	push	bx
	asm	push	cx
	asm	push	dx
	asm	push	ds
	asm	push	es
	asm	mov	dx, DGROUP
	asm	mov	ds, dx
	asm	mov	intNumber, al
	if (nowInProgram == 1) {
		nowInProgram = 0;
		asm	mov	hookSS, ss
		asm	mov	hookSP, sp
		asm	mov	ss, dx
		asm	mov	sp, savedSP
		asm	push	si
		asm	push	di
		report(intNumber);
		asm	pop	di
		asm	pop	si
		asm	mov	ss, hookSS
		asm	mov	sp, hookSP
		nowInProgram = 1;
	}
	asm	mov	bx, offset active
	asm	add	bl, intNumber
	asm	dec	byte ptr cs:[bx]
	asm	mov	bx, offset depth
	asm	dec	byte ptr cs:[bx]
	asm	pop	es
	asm	pop	ds
	asm	pop	dx
	asm	pop	cx
	asm	pop	bx
	asm	pop	ax
	asm	pop	ax
	asm	iret

	asm	vectors		label	dword	/* the handlers before these */
	asm	vector0		dd	0
	asm	vector1		dd	0
	asm	vector2		dd	0
	asm	vector3		dd	0
	asm	vector4		dd	0
	asm	dosVector	dd	0
	asm	active		db	0, 0, 0, 0, 0, 0	/* calls that have not returned */
	asm	called		db	0, 0, 0, 0, 0, 0	/* ah at the last call */
	asm	depth		db	0		/* the sum of active */
	asm	dosNumber	db	0		/* hookCount when int 21h was hooked */
	asm	returns		db	0		/* this DOS call returns, and TFREMOTE was not running */
}

/* the start of a handler: ax is the hook's number, dh the interrupt's ah */
void far hookCalled(void)
{
	asm	pushf
	asm	push	bx
	asm	mov	bx, ax
	asm	add	bx, offset active
	asm	cmp	byte ptr cs:[bx], 0
	asm	jne	inside
	asm	push	bx
	asm	mov	bx, ax
	asm	add	bx, offset called
	asm	mov	cs:[bx], dh
	asm	mov	bx, ax
	asm	shl	bx, 1
	asm	shl	bx, 1
	asm	push	ds
	asm	mov	ax, DGROUP
	asm	mov	ds, ax
	asm	add	bx, offset DGROUP:callStarted
	asm	mov	resultTo, bx
	if (!useTicksOnly) {
		readTimer();
		asm	mov	bx, resultTo
		asm	mov	ax, [bx + 2]
		asm	mov	word ptr returnedTime + 2, ax
		asm	mov	ax, [bx]
		asm	mov	word ptr returnedTime, ax
	} else {
		asm	mov	bx, resultTo
		asm	mov	ax, word ptr programTicksSent + 2
		asm	mov	word ptr returnedTime + 2, ax
		asm	mov	[bx + 2], ax
		asm	mov	ax, word ptr programTicksSent
		asm	mov	word ptr returnedTime, ax
		asm	mov	[bx], ax
	}
	asm	pop	ds
	asm	pop	bx
inside:
	asm	inc	byte ptr cs:[bx]
	asm	mov	bx, offset depth
	asm	inc	byte ptr cs:[bx]
	asm	pop	bx
	asm	popf
}

/* puts the flags of the old handler where the interrupt pushed its caller's: above the return address of
   this function, ax, and the return address of the interrupt */
static void near storeFlags(void)
{
	asm	push	bp
	asm	pushf
	asm	pop	ax
	asm	mov	bp, sp
	asm	mov	[bp + 10], ax
	asm	pop	bp
}

/* int 21h: tells the profiler of a function that works on a file, before it is called */
static void near reportFile(void)
{
	char function;

	function = *((char *)&programRegs.eax + 1);
	if (function >= CREATE && function <= WRITE) {
		FP_SEG(fileBufferAddress) = dosDs;
		FP_OFF(fileBufferAddress) = *(unsigned *)&programRegs.edx;
		ANSWER_AS(struct fileAnswer).reason = STOP_FILE;
		ANSWER_AS(struct fileAnswer).ax = *(int *)&programRegs.eax;
		ANSWER_AS(struct fileAnswer).bx = *(int *)&programRegs.ebx;
		answer.length = 6;
		sendPacket();
		waitAcknowledge();
	}
}

/* int 21h. The functions that do not return, or run another program, are not measured */
void far dosHook(void)
{
	asm	pop	di
	asm	pop	si
	asm	sti
	asm	pushf
	asm	mov	byte ptr cs:returns, 0
	asm	cmp	ah, 0
	asm	je	notMeasured
	asm	cmp	ah, 31h
	asm	je	notMeasured
	asm	cmp	ah, 4Bh
	asm	je	notMeasured
	asm	cmp	ah, 4Ch
	asm	je	notMeasured
	asm	jmp	short measured
notMeasured:
	asm	jmp	short callDos
measured:
	asm	mov	byte ptr cs:returns, 1
	asm	push	ax
	asm	push	bx
	asm	push	cx
	asm	push	dx
	asm	push	si
	asm	push	di
	asm	push	ds
	asm	push	es
	asm	push	ds
	asm	mov	cx, DGROUP
	asm	mov	ds, cx
	asm	pop	dosDs
	if (nowInProgram == 0) {
		asm	mov	byte ptr cs:returns, 0
	} else {
		nowInProgram = 0;
		asm	mov	word ptr programRegs.edx, dx
		asm	mov	word ptr programRegs.ebx, bx
		asm	mov	word ptr programRegs.eax, ax
		asm	mov	hookSS, ss
		asm	mov	hookSP, sp
		asm	mov	ss, cx
		asm	mov	sp, savedSP
		asm	mov	dx, ax
		asm	mov	ax, 0
		asm	mov	al, cs:dosNumber
		asm	call	far ptr hookCalled
		reportFile();
		asm	mov	ss, hookSS
		asm	mov	sp, hookSP
		nowInProgram = 1;
	}
	asm	pop	es
	asm	pop	ds
	asm	pop	di
	asm	pop	si
	asm	pop	dx
	asm	pop	cx
	asm	pop	bx
	asm	pop	ax
callDos:
	asm	popf
	asm	pushf
	asm	cli
	asm	call	dword ptr cs:dosVector
	asm	push	ax
	asm	push	ds
	asm	push	ax
	asm	pushf
	asm	mov	ax, DGROUP
	asm	mov	ds, ax
	asm	pop	flagsReturned
	asm	pop	dosAx
	asm	pop	ds
	storeFlags();
	asm	cmp	byte ptr cs:returns, 0
	asm	jne	reported
	asm	pop	ax
	asm	iret
reported:
	asm	xor	ah, ah
	asm	mov	al, cs:dosNumber
	hookReturn();
}

/* the other interrupts */
#define HOOK(name, n, vector)			\
void far name(void)				\
{						\
	asm	sti;				\
	asm	push	ax;			\
	asm	push	dx;			\
	asm	mov	dx, ax;			\
	asm	mov	ax, 0;			\
	asm	mov	al, n;			\
	asm	call	far ptr hookCalled;	\
	asm	pop	dx;			\
	asm	pop	ax;			\
	asm	pushf;				\
	asm	cli;				\
	asm	call	dword ptr cs:vector;	\
	asm	push	ax;			\
	storeFlags();				\
	asm	mov	ax, n;			\
	hookReturn();				\
}

HOOK(hook0, 0, vector0)
HOOK(hook1, 1, vector1)
HOOK(hook2, 2, vector2)
HOOK(hook3, 3, vector3)
HOOK(hook4, 4, vector4)

/* the interrupt of hook n, or -1 */
static int near pascal interruptNumber(int n)
{
	if (hooks[n].active)
		return hooks[n].number;
	return -1;
}

/* an interrupt has returned: tells the profiler */
static void near pascal report(int n)
{
	long time, now;

	if (!useTicksOnly)
		goto measure;
	asm	jmp	short ticks		/* match: with an `else' the compiler leaves out `short' */
measure:
	resultTo = &returnedTime;
	readTimer();
	time = returnedTime - callStarted[n];
	if (ourMeasuring >= time) {
		time = 1;
		returnedTime = callStarted[n] + 1;
	} else {
		time -= ourMeasuring;
		returnedTime -= ourMeasuring;
	}
	goto known;
ticks:
	time = programTicksSent - callStarted[n];
known:
	ANSWER_AS(struct interruptAnswer).reason = STOP_INTERRUPT;
	ANSWER_AS(struct interruptAnswer).number = interruptNumber(n);
	ANSWER_AS(struct interruptAnswer).start = callStarted[n] - startTime;
	ANSWER_AS(struct interruptAnswer).time = time;
	ANSWER_AS(struct interruptAnswer).function = functions[n];
	ANSWER_AS(struct interruptAnswer).nesting = *depthNow;
	ANSWER_AS(struct interruptAnswer).fileBuffer = fileBufferAddress;
	ANSWER_AS(struct interruptAnswer).ax = dosAx;
	ANSWER_AS(struct interruptAnswer).bx = *(int *)&programRegs.ebx;
	ANSWER_AS(struct interruptAnswer).afterFlags = flagsReturned;
	answer.length = sizeof(struct interruptAnswer);
	sendPacket();
	waitAcknowledge();
	if (!useTicksOnly) {
		resultTo = &now;		/* the link's time is not the program's */
		readTimer();
		startTime += now - returnedTime;
	}
}

void far initHooks(void)
{
	asm	mov	savedVectorTable, offset vectors
	asm	mov	depthNow, offset depth
	asm	mov	functions, offset called
	asm	mov	dosPlace, offset dosNumber
}

/* puts back the vectors that nobody has changed since */
void far unhookAll(void)
{
	int n, number, place;

	for (n = 0; n < hookCount; n++)
		if ((number = interruptNumber(n)) != -1) {
			place = number == DOS ? DOSHOOK : n;
			if (getvect(number) == (vector)hooks[place].handler)
				setvect(number, savedVectorTable[place]);
		}
}

/* R_HOOK. bug: does not look whether there is a place left */
void far pascal hookInterrupt(int number)
{
	struct hook *p;

	p = &hooks[hookCount];
	p->active = 1;
	if ((p->number = number) == DOS) {
		*dosPlace = hookCount;
		p = &hooks[number = DOSHOOK];
		p->active = 1;
	} else
		number = hookCount;
	if (getvect(p->number) != (vector)p->handler) {
		savedVectorTable[number] = *(vector far *)MK_FP(0, p->number * 4);
		setvect(p->number, (vector)p->handler);
	}
	hookCount++;
}

/* gives the place of an interrupt in hooks, from 1; 0 when it is not there */
static int near pascal find(int number)
{
	int n;

	for (n = 0; n < hookCount; n++)
		if (hooks[n].number == number)
			return n + 1;
	return 0;
}

/* R_UNHOOK, and moves the hooks after it down, but each place keeps its handler */
void far pascal unhookInterrupt(int number)
{
	int n, place;
	struct hook *p;
	void (far *handler)(void);

	number = find(number) - 1;
	if (number != -1) {
		p = &hooks[number];
		if (number == DOS) {		/* bug: number is a place now, so this is never so */
			place = number;
			p = &hooks[number = DOSHOOK];
			p->active = 0;
		}
		if (getvect(p->number) == (vector)p->handler)
			setvect(p->number, savedVectorTable[number]);
		if (p->number != DOS) {
			p = &hooks[place];	/* bug: place has no value */
			p->active = 0;
		}
		for (n = number; n < NHOOKS - 2; n++) {
			handler = hooks[n].handler;
			hooks[n] = hooks[n + 1];
			hooks[n].handler = handler;
		}
		hooks[NHOOKS - 2].number = 0;
		hookCount--;
	}
}

/* For timeHooks(): these three do what report(), storeFlags() and hookReturn() do until the time is read */
static void near pascal timeReport(int n)
{
	long time;

	asm	cmp	useTicksOnly, 0
	asm	jmp	short next
next:
	time = *(resultTo = &startTime);
	readTimer2();
}

static void near timeFlags(void)
{
	asm	push	bp
	asm	pushf
	asm	pop	ax
	asm	mov	bp, sp
	asm	mov	[bp - 2], ax
	asm	pop	bp
}

void far timeReturn(void)
{
	asm	push	ax
	asm	pop	ax
	asm	push	ax
	asm	pop	ax
	asm	push	ax
	asm	pop	ax
	asm	push	ax
	asm	pop	ax
	asm	mov	dx, DGROUP
	asm	mov	ds, dx
	asm	mov	intNumber, al
	asm	cmp	nowInProgram, 0
	asm	je	next
next:
	nowInProgram = 0;
	asm	mov	hookSS, ss
	asm	mov	hookSP, sp
	asm	mov	ax, dx
	asm	mov	ax, savedSP
	timeReport(intNumber);
}

/* measures ourMeasuring: does what hookCalled() does after it has read the time, and then the above */
void far timeHooks(void)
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
		asm	pop	ax
		asm	mov	dx, ax
		asm	xor	ah, ah
		asm	mov	al, 0
		asm	push	ax
		asm	pop	ax
		asm	mov	bx, ax
		asm	add	bx, offset active
		asm	cmp	byte ptr cs:[bx], 0
		asm	jne	next
next:
		asm	push	bx
		asm	pop	bx
		asm	mov	bx, ax
		asm	add	bx, offset called
		asm	mov	cs:[bx], al
		asm	mov	bx, ax
		asm	shl	bx, 1
		asm	shl	bx, 1
		asm	mov	ax, DGROUP
		asm	mov	ds, ax
		asm	add	bx, offset DGROUP:callStarted
		asm	mov	resultTo, bx
		asm	cmp	useTicksOnly, 0
		asm	jmp	short next2
next2:
		timeFlags();
		asm	mov	ax, 0
		timeReturn();
		asm	and	al, 1
		asm	mov	again, al
		asm	sti
	} while (again != 0);
	ourMeasuring = (unsigned)startTime - (unsigned)stoppedTime;
	normalTimer();
}
