/* target: CODE_1_RIRQ1B */
/* opts: -mm -G -O -Z -p */
/* Role: run-time library. Map of all sources: docs/SOURCE-MAP.md. */
/* Overview: BCC's Ctrl-Break handler.  INT 1Bh is the interrupt the BIOS
   keyboard code raises when Ctrl-Break is pressed.  RMAIN13C installs
   CTRL_BREAK_HANDLER_ENTRY as that vector, probably this function (it
   follows ABORT_AFTER_BREAK in the same segment).  The handler only sets
   CTRL_BREAK_SEEN; ABORT_AFTER_BREAK (RINIT.C) does the real work later, at a safe
   point.  EXIT (REXIT09F.C) puts the old vector back. */
/* The interrupt attribute saves the interrupted registers, loads DS and returns through
   IRET; the handler only sets the flag. */
#include "VERSION.H"
#ifdef IDE
/* The IDE's handlers for Ctrl-C and Ctrl-Break.  Neither ends the program:
   the compiler, the linker and the others ask CTRL_BREAK_PRESSED (RCTRL23.C) and stop by
   themselves.  The handlers were a module of their own, because RCTRL23.C's code reaches them
   as functions of another file; the use of ES and BX suggests assembler. */
#include "DATA.H"
extern void far VIDEO_CALL(void);           /* int 10h */
extern int IN_DOS_CALL;                     /* 1 while DOS works */

/* INT 23h: DOS has written ^C and started a new line; puts the cursor back one line up (inferred). */
void interrupt far CTRL_C_HANDLER(void)
{
    if(IN_DOS_CALL) {
        _BH=0;
        _AH=3;                  /* get the cursor's place */
        VIDEO_CALL();
        _DH--;
        _BH=0;
        _AH=2;                  /* and set it */
        VIDEO_CALL();
    }
}

/* INT 1Bh */
void interrupt far CTRL_BREAK_HANDLER(void)
{
    _ES=0x40;
    _BX=0x71;                   /* 0040:0071: the BIOS's own Ctrl-Break flag */
    *(unsigned char _es *)_BX&=0x7F;
    CTRL_BREAK_SEEN=1;
}
#else
#include "DATA.H"
#ifdef TC101
extern void far *SAVED_INT1B_VECTOR;
#endif
STATIC_20 void interrupt RIRQ1B(void)   /* Ctrl-Break interrupt handler: sets CTRL_BREAK_SEEN. */
{
    CTRL_BREAK_SEEN=1;
#ifdef TC101       /* 1.01 also calls the handler that was there before */
    (*(void interrupt (far *)())SAVED_INT1B_VECTOR)();
#endif
}
#endif
