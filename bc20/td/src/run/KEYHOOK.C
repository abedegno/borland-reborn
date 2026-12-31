/* target: seg017 */
/* td286: seg014 */
/* td286 bc30: seg015 */
/* td bc30: seg017 */
/* td286 opts: -Tm5 */
/* tdw: seg039_0B6C */
/* tdw opts: -mm -2 -WS -O -d -Z -v -Fc -B -Tm5 */
/* opts: -mm -O -d -Z -r- -k- -Tm5 */
/* td bc30 opts: -mm -O -d -Z -r- -k- -B -Tm5 */
/* tdw bc30: seg051_0B76 */
/* tdw bc30 opts: -mm -2 -O -d -Z -v -r- -k- -Fc -B -Tm5 */
/* also at: 0155 */
/* KEYHOOK.C: takes the program's calls of INT 16h, to record its keys and to play them back. Both run on a stack
   of their own, because the program's may be small.
   -Tm5 lets TASM go over the file again, which takes out the NOPs that it leaves behind short jumps forwards: the
   original has none.
   Turbo Debugger for Windows has the hook, but installKeyboardHook() is empty there, so nothing reaches it. 2.0's is compiled with a
   stack frame for every function, 3.0's without, as here in TD.EXE (inferred from the code) */
#include <dos.h>
#include "PRIVATE.H"
#include "VECTORS.H"
#include "KEYLOG.H"
#include "TOOLS.H"

#define KEYBOARD	0x16

#ifndef TD286L
char filesBusy = 0;			/* handleKeyFiles() runs */
#endif
unsigned callersAX, returnedAX;

/* The hook's stack. bug (run): every "mov sp" below lacks DGROUP: in front of the name. So TASM gives the offset
   in the segment _BSS and not that in DGROUP, which is 7DD0h more. SP becomes 0D5Ah, and the bytes below that are tables of the
   assembler: they are overwritten whenever a key is recorded or played back.
   In a changed program it is other data. With CORRECTED defined the stack is where it should be.
   Turbo Debugger for Windows has the right address in its code. Why: there the stack is a communal variable (-Fc), which has no
   segment of this file to be counted from (inferred from the switch) */
#define HOOK_STACK_SIZE	256
#if defined(CORRECTED) || defined(TD286) || defined(TD286L)
#define HOOK_STACK	DGROUP:_keyHookStack + HOOK_STACK_SIZE
#else
#define HOOK_STACK	_keyHookStack + HOOK_STACK_SIZE
#endif
#ifdef BC30				/* only here the mistake was put right (read, not run) */
#define FILES_STACK	DGROUP:_keyHookStack + HOOK_STACK_SIZE
#else
#define FILES_STACK	HOOK_STACK
#endif
ONLY_HERE char keyHookStack[HOOK_STACK_SIZE];
ONLY_HERE unsigned callersSS;		/* the program's stack, while the hook uses its own */
ONLY_HERE unsigned callersSP;

#ifndef TD286L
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
		asm	mov	sp, OFFSET FILES_STACK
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
#endif

#ifdef TD286
#define REQUEST_OLD	13		/* of the kernel's INT 3, in AX: call the old handler. The caller's AX is on the stack */

/* compares a flag of the shared block (realPart) with 0; all registers stay as they are */
#ifdef BC30
#define RECORDS		416h
#define PLAYS		417h
#define BUSY		418h
#else
#define RECORDS		216h
#define PLAYS		217h
#define BUSY		218h
#endif
#define TEST_SHARED(flag)	asm push es; asm push di; asm les di, DGROUP:real; asm push ax; asm mov ax, di; asm add ax, flag; asm mov di, ax; asm pop ax; asm cmp byte ptr es:[di], 0; asm pop di; asm pop es;
#endif

/* the flags go into those that the caller's interrupt has pushed: above BP, AX, this return address and the
   interrupt's.
   The old handler's address lies behind the function's own ret, and is no function of its own: 2.0's Turbo Debugger for Windows
   has one frame around both (inferred from its code).
   bug (read, not run): with that frame the flags go into the word below, the caller's CS. Nothing calls the hook there */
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
	asm	ret
#ifdef TD286L				/* there the main module restores the handler, too */
	asm	public	_oldHandler
	asm	_oldHandler label dword
#endif
	asm	oldHandler label dword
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
#ifndef TD286L
	asm	pop	di			/* the compiler pushed them */
	asm	pop	si
#endif
	asm	sti
	asm	push	ds
	asm	push	dx
	asm	mov	dx, DGROUP
	asm	mov	ds, dx
	asm	mov	DGROUP:callersAX, ax
#ifdef TD286
	TEST_SHARED(BUSY)
	asm	je	notBusy
	goto notOurs;
notBusy:
	TEST_SHARED(RECORDS)
	asm	jne	recording
	goto notRecording;
recording:
#else
#ifdef TD286L
	if (inDebugger)
		goto notOurs;
#endif
	if (inHook != 0)
		goto notOurs;
	if (recordsKeys == 0)
		goto notRecording;
#endif
	asm	pop	dx
	asm	pop	ds
	getCallersFlags();
#ifdef TD286
	asm	push	ax
	asm	mov	ax, REQUEST_OLD
	asm	int	3
#else
	asm	pushf
	asm	cli
	asm	call	dword ptr cs:oldHandler
#endif
	setCallersFlags();
	asm	push	ds
	asm	push	dx
	asm	mov	dx, DGROUP
	asm	mov	ds, dx
	asm	mov	DGROUP:returnedAX, ax
	asm	mov	ax, DGROUP:callersAX
	asm	cmp	ah, PEEK_KEY
	asm	je	onlyPeeked
	asm	cmp	ah, PEEK_KEY + 10	/* no such function: 11h must be meant. It does no harm, as
						   keyRead() records nothing for 11h either */
	asm	je	onlyPeeked
	asm	jmp	short record
onlyPeeked:
	asm	mov	ax, DGROUP:returnedAX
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
#ifdef TD286
	TEST_SHARED(PLAYS)
#else
	asm	cmp	byte ptr DGROUP:playsKeys, 0
#endif
	asm	je	notOurs
	asm	mov	DGROUP:callersSS, ss
	asm	mov	DGROUP:callersSP, sp
	asm	mov	ss, dx
	asm	mov	sp, OFFSET HOOK_STACK
	asm	push	cx
	asm	push	bx
	asm	push	es
	playKey();
	asm	mov	bx, DGROUP:callersAX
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
#ifdef TD286
	asm	push	ax
	asm	mov	ax, REQUEST_OLD
	asm	int	3
	asm	ret	2			/* TASM makes a far one: this function is far */
#else
	getCallersFlags();
	asm	pushf
	asm	cli
	asm	push	word ptr cs:oldHandler + 2
	asm	push	word ptr cs:oldHandler
	asm	iret
#endif
	setCallersFlags();				/* not reached */
	asm	push	ds
	asm	push	dx
done:
	asm	pop	dx
	asm	pop	ds
leave:
	asm	iret
}

#ifndef TD286L				/* the main module there installs the hook */
#ifdef TD286
void far installKeyboardHook(void)
{
	setvect(KEYBOARD, (handler)keyboardHook);
	hookRealKeyboard();
}

void far hookProgramKeyboard(void)
{
}
#else
#ifndef TDW
/* INT 16h with the monitor, which calls it and wants to be told of the end */
void far monitorKeyboardHook(void)
{
	asm	sti
	asm	push	ds
	asm	push	dx
	asm	mov	dx, DGROUP
	asm	mov	ds, dx
	asm	mov	DGROUP:callersAX, ax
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
	asm	mov	DGROUP:returnedAX, ax
	asm	mov	ax, DGROUP:callersAX
	asm	cmp	ah, PEEK_KEY
	asm	jne	record
	asm	mov	ax, DGROUP:returnedAX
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
	asm	mov	bx, DGROUP:callersAX
	asm	cmp	bh, PEEK_KEY		/* bug (read, not run): not for function 11h, as above */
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

#endif

void far installKeyboardHook(void)
{
#ifndef TDW
	unsigned old;

	asm	mov	old, offset oldHandler

	farMemmove(MK_FP(_CS, old), MK_FP(0, KEYBOARD * 4), 4);
	if (monitorRuns != 0)
		setMonitorVector(KEYBOARD, (handler)monitorKeyboardHook);
	else
		programVectors[KEYBOARD] = (handler)keyboardHook;
#endif
}

/* after the program's vectors have been set anew */
void far hookProgramKeyboard(void)
{
#ifndef TDW
	if (!monitorRuns && hookKeyboard != 0)
		programVectors[KEYBOARD] = (handler)keyboardHook;
#endif
}
#endif
#endif
