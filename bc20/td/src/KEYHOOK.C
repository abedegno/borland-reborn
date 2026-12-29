/* target: seg017 */
/* opts: -mm -O -d -Z -r- -k- -Tm5 */
/* also at: 0064 0155 */
/* KEYHOOK.C: takes the program's calls of INT 16h, to record its keys and to play them back. Both run on a stack
   of their own, because the program's may be small.
   -Tm5 lets TASM go over the file again, which takes out the NOPs that it leaves behind short jumps forwards: the
   original has none */
#include <dos.h>
#include "VECTORS.H"
#include "KEYLOG.H"
#include "TOOLS.H"

#define KEYBOARD	0x16
#define READ_KEY	0		/* functions of INT 16h; + 10h for keyboards with 101 keys */
#define PEEK_KEY	1
#define ENHANCED	0x10
#define MONITOR_RETURN	13		/* back to the program, from a handler that the monitor has called */
#define MONITOR_CALL	0x2D		/* the program's own handler of interrupt BH */

char filesBusy = 0;			/* handleKeyFiles() runs */
unsigned callersSS, callersSP;		/* the stack while the hook uses its own */

/* The hook's stack. bug: every "mov sp" below lacks DGROUP: in front of the name. So TASM gives the offset in the segment
   _BSS and not that in DGROUP, which is 7DD0h more. SP becomes 0D5Ah, and the bytes below that are tables of the
   assembler (0CA6h to 0D59h, ovr091 and ovr092): they are overwritten whenever a key is recorded or played back.
   In a changed program it is other data. With CORRECTED defined the stack is where it should be */
#define HOOK_STACK_SIZE	256
#ifdef CORRECTED
#define HOOK_STACK	DGROUP:_keyHookStack + HOOK_STACK_SIZE
#else
#define HOOK_STACK	_keyHookStack + HOOK_STACK_SIZE
#endif
char keyHookStack[HOOK_STACK_SIZE];

/* dosHandler() calls this when DOS is free: reads or writes the file with the keys */
void far handleKeyFiles(void)
{
	if (!filesBusy) {
		filesBusy++;
		inHook++;
		asm	mov	DGROUP:callersSS, ss
		asm	mov	DGROUP:callersSP, sp
		asm	push	ds
		asm	pop	ss
		asm	mov	sp, OFFSET HOOK_STACK
		asm	push	dx
		asm	push	cx
		asm	push	bx
		asm	push	es
		if (recordsKeys != 0)
			flushKeysIfNeeded();
		if (playsKeys != 0)
			fillKeysIfNeeded();
		asm	pop	es
		asm	pop	bx
		asm	pop	cx
		asm	pop	dx
		asm	mov	ss, DGROUP:callersSS
		asm	mov	sp, DGROUP:callersSP
		inHook--;
		filesBusy--;
	}
}

/* the flags go into those that the caller's interrupt has pushed: above BP, AX, this return address and the
   interrupt's */
static void near setCallersFlags(void)
{
	asm	push	ax
	asm	push	bp
	asm	pushf
	asm	pop	ax
	asm	mov	bp, sp
	asm	mov	[bp + 10], ax
	asm	pop	bp
	asm	pop	ax
}

/* not a function: the old handler's address, in the code segment */
static void near oldHandler(void)
{
	asm	dd	0
}

/* the other way round */
static void near getCallersFlags(void)
{
	asm	push	bp
	asm	mov	bp, sp
	asm	push	word ptr [bp + 8]
	asm	popf
	asm	pop	bp
}

/* INT 16h without the monitor */
void far keyboardHook(void)
{
	asm	pop	di			/* the compiler pushed them */
	asm	pop	si
	asm	sti
	asm	push	ds
	asm	push	dx
	asm	mov	dx, DGROUP
	asm	mov	ds, dx
	asm	mov	DGROUP:biosRequest, ax
	if (inHook != 0)
		goto notOurs;
	if (recordsKeys == 0)
		goto notRecording;
	asm	pop	dx
	asm	pop	ds
	getCallersFlags();
	asm	pushf
	asm	cli
	asm	call	dword ptr cs:oldHandler
	setCallersFlags();
	asm	push	ds
	asm	push	dx
	asm	mov	dx, DGROUP
	asm	mov	ds, dx
	asm	mov	DGROUP:waitingAnswer, ax
	asm	mov	ax, DGROUP:biosRequest
	asm	cmp	ah, PEEK_KEY
	asm	je	onlyPeeked
	asm	cmp	ah, PEEK_KEY + 10	/* no such function: 11h must be meant. It does no harm, as
						   keyRead() records nothing for 11h either */
	asm	je	onlyPeeked
	asm	jmp	short record
onlyPeeked:
	asm	mov	ax, DGROUP:waitingAnswer
	goto done;
record:
	asm	mov	DGROUP:callersSS, ss
	asm	mov	DGROUP:callersSP, sp
	asm	mov	ss, dx
	asm	mov	sp, OFFSET HOOK_STACK
	asm	push	cx
	asm	push	bx
	asm	push	es
	keyRead();
	asm	pop	es
	asm	pop	bx
	asm	pop	cx
	asm	mov	ss, DGROUP:callersSS
	asm	mov	sp, DGROUP:callersSP
	goto done;
notRecording:
	asm	cmp	DGROUP:playsKeys, 0
	asm	je	notOurs
	asm	mov	DGROUP:callersSS, ss
	asm	mov	DGROUP:callersSP, sp
	asm	mov	ss, dx
	asm	mov	sp, OFFSET HOOK_STACK
	asm	push	cx
	asm	push	bx
	asm	push	es
	playKey();
	asm	mov	bx, DGROUP:biosRequest
	asm	cmp	bh, PEEK_KEY
	asm	je	compared
	asm	cmp	bh, PEEK_KEY + ENHANCED
compared:
	asm	pop	es
	asm	pop	bx
	asm	pop	cx
	asm	mov	ss, DGROUP:callersSS
	asm	mov	sp, DGROUP:callersSP
	asm	pop	dx
	asm	pop	ds
	asm	je	peeked
	asm	jmp	short leave
peeked:
	asm	push	bp			/* the zero flag says that there is no key */
	asm	mov	bp, sp
	asm	push	ax
	asm	cmp	ax, 0
	asm	mov	ax, [bp + 6]
	asm	je	noKey
	asm	and	ax, not 40h
	asm	jmp	short setFlags
noKey:
	asm	or	ax, 40h
setFlags:
	asm	mov	[bp + 6], ax
	asm	pop	ax
	asm	pop	bp
	asm	jmp	short leave
notOurs:
	asm	pop	dx
	asm	pop	ds
	getCallersFlags();
	asm	pushf
	asm	cli
	asm	push	word ptr cs:oldHandler + 2
	asm	push	word ptr cs:oldHandler
	asm	iret
	setCallersFlags();				/* not reached */
	asm	push	ds
	asm	push	dx
done:
	asm	pop	dx
	asm	pop	ds
leave:
	asm	iret
}

/* INT 16h with the monitor, which calls it and wants to be told of the end */
void far monitorKeyboardHook(void)
{
	asm	sti
	asm	push	ds
	asm	push	dx
	asm	mov	dx, DGROUP
	asm	mov	ds, dx
	asm	mov	DGROUP:biosRequest, ax
	if (inHook != 0)
		goto notOurs;
	if (recordsKeys == 0)
		goto notRecording;
	asm	pop	dx
	asm	pop	ds
	getCallersFlags();
	asm	push	bx
	asm	mov	bl, MONITOR_CALL
	asm	mov	bh, KEYBOARD
	asm	int	MONITOR
	setCallersFlags();
	asm	push	ds
	asm	push	dx
	asm	mov	dx, DGROUP
	asm	mov	ds, dx
	asm	mov	DGROUP:waitingAnswer, ax
	asm	mov	ax, DGROUP:biosRequest
	asm	cmp	ah, PEEK_KEY
	asm	jne	record
	asm	mov	ax, DGROUP:waitingAnswer
	goto done;
record:
	asm	mov	DGROUP:callersSS, ss
	asm	mov	DGROUP:callersSP, sp
	asm	mov	ss, dx
	asm	mov	sp, OFFSET HOOK_STACK
	asm	push	cx
	asm	push	bx
	asm	push	es
	keyRead();
	asm	pop	es
	asm	pop	bx
	asm	pop	cx
	asm	mov	ss, DGROUP:callersSS
	asm	mov	sp, DGROUP:callersSP
	goto done;
notRecording:
	asm	cmp	DGROUP:playsKeys, 0
	asm	je	notOurs
	asm	mov	DGROUP:callersSS, ss
	asm	mov	DGROUP:callersSP, sp
	asm	mov	ss, dx
	asm	mov	sp, OFFSET HOOK_STACK
	asm	push	cx
	asm	push	bx
	asm	push	es
	playKey();
	asm	mov	bx, DGROUP:biosRequest
	asm	cmp	bh, PEEK_KEY		/* bug: not for function 11h, as above */
	asm	pop	es
	asm	pop	bx
	asm	pop	cx
	asm	mov	ss, DGROUP:callersSS
	asm	mov	sp, DGROUP:callersSP
	asm	pop	dx
	asm	pop	ds
	asm	je	peeked
	asm	jmp	short leave
peeked:
	asm	push	bp
	asm	mov	bp, sp
	asm	push	ax
	asm	cmp	ax, 0
	asm	mov	ax, [bp + 6]
	asm	je	noKey
	asm	and	ax, not 40h
	asm	jmp	short setFlags
noKey:
	asm	or	ax, 40h
setFlags:
	asm	mov	[bp + 6], ax
	asm	pop	ax
	asm	pop	bp
	asm	jmp	short leave
notOurs:
	asm	pop	dx
	asm	pop	ds
	getCallersFlags();
	asm	pushf
	asm	cli
	asm	push	word ptr cs:oldHandler + 2
	asm	push	word ptr cs:oldHandler
	asm	push	bx
	asm	mov	bl, MONITOR_RETURN
	asm	int	MONITOR
	setCallersFlags();
	asm	push	ds
	asm	push	dx
done:
	asm	pop	dx
	asm	pop	ds
leave:
	asm	push	bx
	asm	mov	bx, MONITOR_RETURN
	asm	int	MONITOR
}

void far installKeyboardHook(void)
{
	unsigned old = (unsigned)oldHandler;

	farMemmove(MK_FP(_CS, old), MK_FP(0, KEYBOARD * 4), 4);
	if (monitorRuns != 0)
		setMonitorVector(KEYBOARD, (handler)monitorKeyboardHook);
	else
		programVectors[KEYBOARD] = (handler)keyboardHook;
}

/* after the program's vectors have been set anew */
void far hookProgramKeyboard(void)
{
	if (!monitorRuns && hookKeyboard != 0)
		programVectors[KEYBOARD] = (handler)keyboardHook;
}
