/* target: seg025 */
/* opts: -mm -p -Y -O -Z -d -y */
/* in 3.0: 20 at 0000 */
/* CTRLBRK.C: Ctrl-Break and Ctrl-C.  Neither ends the program: the compiler, the linker and all others who work for long ask
   breakPressed() and stop by themselves. */
#include <dos.h>
#include "KEYS.H"
#include "HELPNUMS.H"
#include "VECTORS.H"
#include "VIDEO.H"

#define GET_BREAK	0x3300		/* DOS functions: whether every call of DOS looks for Ctrl-C, */
#define SET_BREAK	0x3301		/* and whether it is to */
#define BIOS_DATA	0x40
#define BREAK_FLAG	0x71		/* its top bit: Ctrl-Break was pressed */

#define KEY_CTRL_C	3

int abortPending = 0;			/* 1: the user stopped a DOS call that failed; 2: DOSVIDEO.ASM goes back for it */
int abortError = 0;			/* and its error */

unsigned char dosBreak;			/* what GET_BREAK gave */
int dosAtWork;				/* 1 during an INT 21h of DOSVIDEO.ASM */
int stopSeen;				/* Ctrl-Break was pressed, and breakPressed() has not been asked since */
void interrupt (far *oldBreak)();
void interrupt (far *oldCtrlC)();

/* INT 23h.  DOS has written ^C and begun a new line: puts the cursor one line up again */
void interrupt ctrlCTyped(void)
{
	if (dosAtWork) {
		_BH = 0;
		_AH = 3;
		VIDEO_CALL();
		_DH--;
		_BH = 0;
		_AH = 2;
		VIDEO_CALL();
	}
}

/* INT 1Bh */
void interrupt breakTyped(void)
{
	_ES = BIOS_DATA;
	_BX = BREAK_FLAG;
#ifdef TC101
	*(char _es *)_BX &= 0x7F;
#else
	asm and	byte ptr es:[bx], 7Fh
#endif
	stopSeen = 1;
}

/* takes INT 1Bh and INT 23h.  SWITCHDOS: DOS's own look for Ctrl-C at every call is noted and turned off, too */
void catchBreak(int switchDos)
{
	if (switchDos) {
		_AX = GET_BREAK;
		geninterrupt(0x21);
		dosBreak = _DL;
		stopSeen = 0;
		_AX = SET_BREAK;
		_DL = 0;
		geninterrupt(0x21);
	}
	oldBreak = RTL_GETVECT(BREAK_KEY);
	RTL_SETVECT(BREAK_KEY, breakTyped);
	oldCtrlC = RTL_GETVECT(CTRL_C);
	RTL_SETVECT(CTRL_C, ctrlCTyped);
}

/* gives the two interrupts back, and with SWITCHDOS sets DOS's look for Ctrl-C as it was */
void releaseBreak(int switchDos)
{
	RTL_SETVECT(BREAK_KEY, oldBreak);
	RTL_SETVECT(CTRL_C, oldCtrlC);
	if (switchDos) {
		_AX = SET_BREAK;
		_DL = dosBreak;
		geninterrupt(0x21);
	}
}

/* 1 when Ctrl-Break was pressed, or Ctrl-C is the next key; the key is taken away.  Sets the status line and the help
   topic for the time of the wait */
int breakPressed(void)
{
	statusText = statusForState();
	helpNumber = HC_PROGRESS_WINDOW;
	if ((PEEK_KEY() & 0xFF) == KEY_CTRL_C || stopSeen) {
		READ_KEY();
		stopSeen = 0;
		return 1;
	}
	return 0;
}
