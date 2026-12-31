/* target: seg041_0008 */
/* part: 0008-0322 */
/* tdw: seg002_0E8A */
/* td286: seg012_0001 */
/* td286 part: 0001-01C2 */
/* td286 bc30: seg012_0005 */
/* td286 bc30 part: 0005-01C6 */
/* td286 opts: -Tm5 */
/* opts: -mm -O -d -Z -k- -Tm5 */
/* td bc30: seg040_000F */
/* td bc30 part: 000F-0323 */
/* td bc30 opts: -mm -O -d -Z -k- -B -Tm5 */
/* tdw opts: -mm -2 -WS -O -d -Z -v -Fc -B -Tm5 */
/* also at: 0008 00B5 00C6 01AF 01D3 01DC 01E5 023D 0248 0251 0259 0262 */
/* HANDLERS.C: the handlers of the program's interrupts. They run on the program's stack until they call stop() in
   SWITCH.C, which goes on in the debugger. 3.0's Turbo Debugger for Windows does not have this file.
   match: two files whose code is in one segment. Here a function has no frame when it needs none, which the option -Y does
   not allow; SWITCH.C has -Y, and calls allowNmi() as a function of another file */
#include <dos.h>
#include "VECTORS.H"
#include "KEYLOG.H"
#include "RUN.H"
#include "LOADPROG.H"
#include "OVERLAYS.H"
#include "HWBREAK.H"
#include "CONFIG.H"
#include "TOOLS.H"

#define PIC		20h		/* the interrupt controller */
#define END_OF_INTERRUPT 20h
#define KEYBOARD_DATA	0x60
#define SPEAKER		0x61		/* bit 7: the keyboard's data have been read */
#define KEY_BREAK	0x70		/* a scan code that counts as the interrupt key while the debugger runs */
#define BIOS_KEYS_READ	41Ah		/* BIOS data: where the next key is taken from the buffer, */
#define BIOS_KEYS_WRITTEN 41Ch		/* and where the next one goes. Equal: it is empty */
#define BIOS_SEGMENT	40h
#define BIOS_SHIFTS	17h		/* in BIOS_SEGMENT: the shift keys that are down now, in the low 4 bits */
#define INT_BREAK	1Bh		/* the BIOS calls it for Ctrl-Break, */
#define INT_CTRL_C	23h		/* and DOS this one when it finds that */
#define PC_AT_MODEL	0xFC		/* the computer's model, a byte of the BIOS */

#if !defined(TDW) && !defined(TD286)
char lastScanCode = 0;			/* that was taken from the program; 0: none */
#endif

extern unsigned _psp;

/* INT 21h while the program runs. When DOS is free afterwards, the interrupt key can stop the program, and the
   recorded keys can be written */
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
	asm	cmp	DGROUP:breakWanted, 0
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
	asm	cmp	byte ptr cs:depth, 0
	asm	jne	busy
	asm	call	far ptr handleKeyFiles
busy:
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
	asm	public	_realDos, _biosModel, _oldMask
	asm	dosFlags	dw	?	/* match: not "0", and so for all that follow: at a place without a value
					   TASM ends its record of data, and the order of the relocations depends on that */
	asm	depth		db	?	/* calls of DOS that the program is in */
	asm	_realDos	dd	?
	asm	unused		db	?
	asm	_biosModel	db	?
	asm	_oldMask	db	?	/* the interrupt controller's, for the program */
	asm	dosFunction	dw	?	/* AX of the last call */
}

/* not 0: the program is in DOS */
int far dosDepth(void)
{
	asm	mov	al, byte ptr cs:depth
	asm	xor	ah, ah
	/* match: the answer is in AX, with no return */
}

/* DOS cannot be called now: it is at work, and not in one of the functions for the console, which let others in */
int far dosBusy(void)
{
	unsigned function;

	asm	mov	ax, word ptr cs:dosFunction
	function = _AH;
	return *dosActive != 0 && (function == 0 || function >= 13);
}

void far setDosFunction(int ax)
{
#if !defined(TDW) && !defined(TD286)	/* TD286.EXE cannot write into its code, and its part in real mode has the handler of INT 21h */
	_AX = ax;
	asm	mov	word ptr cs:dosFunction, ax
#endif
}

int far getDosFunction(void)
{
#if !defined(TDW) && !defined(TD286)
	asm	mov	ax, word ptr cs:dosFunction
#endif
}

#if !defined(TDW) && !defined(TD286)
/* Windows has the interrupts; WINKEYS.C sees the keys. Only INT 21h's handler and those from allowNmi() on are left, and nobody
   sets them. In TD286.EXE the part in real mode has these handlers */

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
	asm	cmp	al, DGROUP:interruptKey
	asm	je	testShifts
	asm	cmp	DGROUP:inDebugger, 0
	asm	je	toOldHandler
	asm	cmp	al, KEY_BREAK
	asm	jne	toOldHandler
testShifts:
	asm	push	word ptr DGROUP:interruptShifts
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
	asm	cmp	DGROUP:isResident, 0
	asm	je	countCalls
	asm	push	es
	asm	push	bx
	asm	les	bx, DGROUP:dosActive
	asm	cmp	byte ptr es:[bx], 0
	asm	pop	bx
	asm	pop	es
	asm	je	stopNow
	asm	jmp	short inDos
countCalls:
	asm	cmp	byte ptr cs:depth, 0
	asm	je	stopNow
inDos:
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
	asm	call	dword ptr DGROUP:debuggerVectors + INT_BREAK * 4
	asm	xor	ax, ax
	asm	push	es
	asm	mov	es, ax
	asm	mov	es:[INT_CTRL_C * 4 + 2], cs
	asm	mov	word ptr es:[INT_CTRL_C * 4], offset breakKeyHandler
	asm	pop	es
	asm	jmp	short leave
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
	asm	mov	ax, word ptr DGROUP:programVectors + INT_CTRL_C * 4 + 2
	asm	mov	es:[INT_CTRL_C * 4 + 2], ax
	asm	mov	ax, word ptr DGROUP:programVectors + INT_CTRL_C * 4
	asm	mov	es:[INT_CTRL_C * 4], ax
	asm	pop	ds
	asm	pop	es
	asm	mov	al, PS_BREAK_KEY
	asm	call	far ptr stop
}

void far stepHandler(void)
{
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
	asm	mov	byte ptr cs:depth, 0
	asm	mov	ax, DGROUP
	asm	mov	ds, ax
	asm	mov	ax, DGROUP:_psp
	asm	mov	ss, ax
	asm	mov	sp, 100h
	asm	mov	bp, sp
	asm	push	ax
	asm	mov	al, PS_ENDED
	asm	call	far ptr stop
}

#endif

/* lets the hardware make another NMI */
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

/* the hardware debugger's driver comes here, with AX on the stack and the number of a breakpoint in AH */
void far hardwareStopHandler(void)
{
	asm	mov	al, PS_HARDWARE
	asm	call	far ptr stop
}

void far divideHandler(void)
{
	asm	push	ax
	asm	mov	al, PS_DIVIDE
	asm	call	far ptr stop
}

/* the program's overlay manager calls this: AX and ES:BX tell what it has done */
void far overlayHook(void)
{
	asm	push	ax
	asm	in	al, PIC_MASK
	asm	mov	byte ptr cs:_oldMask, al
	asm	or	al, OTHER_IRQS
	asm	out	PIC_MASK, al
	asm	pop	ax
	asm	push	es
	asm	push	ds
	asm	push	bp
	asm	mov	dx, DGROUP
	asm	mov	ds, dx
	asm	cmp	DGROUP:monitorRuns, 0
	asm	je	ownWay
	asm	push	ax
	asm	push	bx
	asm	mov	bx, MONITOR_GET_STACK
	asm	int	MONITOR
	asm	mov	word ptr DGROUP:REGS_SS, dx
	asm	.386
	asm	mov	dword ptr DGROUP:regsOfDebuggee.esp, eax
	asm	.8086
	asm	pop	bx
	asm	pop	ax
	asm	jmp	short stackKept
ownWay:
	asm	mov	word ptr DGROUP:REGS_SS, ss
	asm	mov	word ptr DGROUP:regsOfDebuggee.esp, sp
	asm	mov	dx, DGROUP
	asm	mov	ss, dx
	asm	mov	sp, DGROUP:savedStackPointer
stackKept:
	asm	mov	bp, 0
	asm	push	es
	asm	push	bx
	asm	push	ax
	programState = PS_OVERLAY;
	keepState();
	asm	pop	ax
	asm	pop	bx
	asm	pop	es
	overlayEvent(_AX, _ES, _BX);
	startProgram();
	asm	cmp	DGROUP:monitorRuns, 0
	asm	je	ownStack
	asm	mov	dx, word ptr DGROUP:REGS_SS
	asm	.386
	asm	mov	eax, dword ptr DGROUP:regsOfDebuggee.esp
	asm	.8086
	asm	mov	bx, MONITOR_SET_STACK
	asm	int	MONITOR
	asm	jmp	short tellDriver
ownStack:
	asm	mov	ss, word ptr DGROUP:REGS_SS
	asm	mov	sp, word ptr DGROUP:regsOfDebuggee.esp
tellDriver:
	asm	cmp	DGROUP:debugDriver, 0
	asm	je	leave
	asm	mov	es, DGROUP:debugDriver
	asm	mov	byte ptr es:[0], 1
leave:
	asm	cmp	DGROUP:monitorRuns, 0
	asm	pop	bp
	asm	pop	ds
	asm	pop	es
	asm	sti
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

void far setErrorHandler(void)
{
	asm	mov	cx, offset exceptionHandler
	asm	mov	dx, cs
	asm	mov	bx, MONITOR_SET_ERROR
	asm	int	MONITOR
}
