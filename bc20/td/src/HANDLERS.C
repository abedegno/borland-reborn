/* target: seg041_0008 */
/* part: 0008-0322 */
/* opts: -mm -O -d -Z -k- -Tm5 */
/* also at: 0008 00B5 00C6 01AF 01D3 01DC 01E5 023D 0248 0251 0259 0262 */
/* HANDLERS.C: the handlers of the program's interrupts. They run on the program's stack until they call stop() in
   SWITCH.C, which goes on in the debugger.
   HANDLERS.C and SWITCH.C are two files whose code is in one segment. That there are two is proven: here a function
   has no frame when it needs none, which the option -Y does not allow; there -Y is in use, and startProgram() calls
   allowNmi() as a function of another file */
#include <dos.h>
#include "TD.H"
#include "E1.H"
#include "C2.H"
#include "C1.H"

/* symbols.tsv has placeholders for these, which stay the names in the object file */

#define PIC_MASK	0x21		/* the interrupt controller's mask */
#define OTHER_IRQS	0x1B		/* the timer, the keyboard and two serial ports: off while the debugger runs */
#define KEYBOARD_DATA	0x60
#define SPEAKER		0x61		/* bit 7: the keyboard's data have been read */
#define KEY_BREAK	0x70		/* a scan code that counts as the interrupt key while the debugger runs */
#define PC_AT_MODEL	0xFC		/* the computer's model, a byte of the BIOS */

/* functions of the monitor: ../td386/src/TD386.ASM, MON_FUNCTIONS */
#define MONITOR		0xFF		/* its interrupt, with the number in BX */
#define MONITOR_RESUME		14
#define MONITOR_GET_STACK	0x13	/* the program's, in DX:EAX */
#define MONITOR_SET_STACK	0x14
#define MONITOR_SET_CALL	0x1C	/* ES:DI: the overlay manager's pointer; DX:AX: what it is to call */
#define MONITOR_SET_ERROR	0x28

/* match: A3.H cannot be included, because its handlers have the word "interrupt", with which the compiler would push
   the registers here */
typedef void interrupt (far *handler)();
extern char monitorRuns;		/* the debugger runs under TD386 */

char lastScanCode = 0;			/* that was taken from the program; 0: none */
char neverUsed = 0;
char inDebugger = 1;
char breakWanted = 0;

extern char isResident;
extern char ctrlBreakHit;
extern char noNmi;
extern char interruptKey;		/* 2D21h: scan code */
extern char interruptShifts;		/* 2D2Fh: and the shift keys with it */
extern handler oldKeyboard, startVectors[], programVectors[];
extern unsigned debugDriver;		/* 5DC0h: a segment, whose first byte tells the driver that the program runs */
extern char far *dosBusyFlag;		/* 8A00h */
extern unsigned _psp;

void far stop(void);
void far handleKeyFiles(void);
void far breakKeyHandler(void);
void far keepState(void);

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
	asm	dosFlags	dw	0
	asm	depth		db	0	/* calls of DOS that the program is in */
	asm	_realDos	dd	0
	asm	unused		db	0
	asm	_biosModel	db	0
	asm	_oldMask	db	0	/* the interrupt controller's, for the program */
	asm	dosFunction	dw	0	/* AX of the last call */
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
	register unsigned function;

	asm	mov	ax, word ptr cs:dosFunction
	function = _AH;
	return *dosBusyFlag != 0 && (function == 0 || function >= 13);
}

void far setDosFunction(register int ax)
{
	_AX = ax;
	asm	mov	word ptr cs:dosFunction, ax
}

int far getDosFunction(void)
{
	asm	mov	ax, word ptr cs:dosFunction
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
	asm	mov	al, 20h
	asm	out	20h, al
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
	asm	mov	ax, word ptr DGROUP:oldKeyboard
	asm	mov	[bp + 6], ax
	asm	mov	ax, word ptr DGROUP:oldKeyboard + 2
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
	asm	mov	ax, ds:[41Ah]
	asm	cmp	ax, ds:[41Ch]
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
	asm	mov	ax, 40h
	asm	mov	ds, ax
	asm	pop	ax
	asm	mov	ah, ds:[17h]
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
	asm	les	bx, DGROUP:dosBusyFlag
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
	asm	call	dword ptr DGROUP:startVectors + 1Bh * 4
	asm	xor	ax, ax
	asm	push	es
	asm	mov	es, ax
	asm	mov	es:[23h * 4 + 2], cs
	asm	mov	word ptr es:[23h * 4], offset breakKeyHandler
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
	asm	mov	ax, word ptr DGROUP:programVectors + 23h * 4 + 2
	asm	mov	es:[23h * 4 + 2], ax
	asm	mov	ax, word ptr DGROUP:programVectors + 23h * 4
	asm	mov	es:[23h * 4], ax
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
	asm	mov	word ptr DGROUP:programRegs.ss, dx
	asm	.386
	asm	mov	dword ptr DGROUP:programRegs.esp, eax
	asm	.8086
	asm	pop	bx
	asm	pop	ax
	asm	jmp	short stackKept
ownWay:
	asm	mov	word ptr DGROUP:programRegs.ss, ss
	asm	mov	word ptr DGROUP:programRegs.esp, sp
	asm	mov	dx, DGROUP
	asm	mov	ss, dx
	asm	mov	sp, DGROUP:ownSP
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
	asm	mov	dx, word ptr DGROUP:programRegs.ss
	asm	.386
	asm	mov	eax, dword ptr DGROUP:programRegs.esp
	asm	.8086
	asm	mov	bx, MONITOR_SET_STACK
	asm	int	MONITOR
	asm	jmp	short tellDriver
ownStack:
	asm	mov	ss, word ptr DGROUP:programRegs.ss
	asm	mov	sp, word ptr DGROUP:programRegs.esp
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
