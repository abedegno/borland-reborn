/* VECTORS.H: interrupt vectors (VECTORS.C) and where the program's interrupts end up (HANDLERS.C); TD386 hands them on */
#ifndef VECTORS_H
#define VECTORS_H

#include "TDWNAMES.H"

/* ---- the services of TD386, the monitor that runs the debugger and the program on a 386 in virtual 8086 mode:
   INT 0FFh with the number in BX. Without it monitorRuns is 0. ../td386/src/TD386.ASM has the list, MON_FUNCTIONS */
#ifdef TD286
#define monitorRuns	monitorIsRunning	/* match: for the order of the variables */
#endif
extern char monitorRuns;
#define MONITOR		0xFF
#define MONITOR_DETECT	4		/* any that does no harm: is there a monitor? */
#define MONITOR_PEEK	9		/* AL = the byte at ES:DI in the program's memory */
#define MONITOR_RETURN	13		/* to the program, also from a handler that the monitor has called */
#define MONITOR_RESUME	14
#define MONITOR_GET_STACK	0x13	/* the program's, in DX:EAX */
#define MONITOR_SET_STACK	0x14
#define MONITOR_SET_CALL	0x1C	/* ES:DI: the overlay manager's pointer; DX:AX: what it is to call */
#define MONITOR_SHELL	0x1F
#define MONITOR_SET_ERROR	0x28
#define MONITOR_CALL	0x2D		/* with this number in BL: calls the program's handler of the interrupt in BH */
#define MONITOR_RESIDENT 0x31
#define OTHER_IRQS	0x1B		/* the timer, the keyboard and two serial ports: off while the debugger runs */
#define PIC_MASK	0x21		/* the interrupt controller's mask */

/* ---- interrupt vectors (VECTORS.C). The debugger, the program and DOS at the start each have a table of 0 to 33h */
typedef void interrupt (far *handler)();
#define VECTORS		52
extern handler programVectors[];
extern handler debuggerVectors[2][VECTORS];	/* one array, because MEMINFO.C takes a vector from either table by number */
#define EARLIEST	0		/* those from before the debugger */
#define OWN		1		/* what they are while the debugger runs */

/* DOS.H declares setvect(), which is this file's and not the library's */
#ifndef TDW				/* static there, and without a body */
void far pascal setMonitorVector(int number, handler to);
#endif
void far pascal setVector(int number, handler to);
void far installVectors(void);
void far restoreStartVectors(void);
#ifdef PROFILER
/* TIMER.C has the handlers */
#ifndef TDW
void far pascal clearMonitorVector(int number);		/* takes back what setMonitorVector() did */
void far pascal switchMonitor(int toProgram);
#endif
void far plantHandlers(void);		/* of the breakpoints, before the program goes on */
void far hookTimer(void);		/* INT 8 of the program goes to timerHandler(), unless profileMode is MODE_ACTIVE */
#endif
void far useOwnVectors(void);
void far useProgramVectors(void);
void far saveProgramVectors(void);
void far resetProgramVectors(void);
handler far programVector(unsigned number);

/* ---- the keyboard hook (KEYHOOK.C) */
void far hookProgramKeyboard(void);

/* ---- where the program's interrupts end up */
/* HANDLERS.C has written the entry and the exit of these itself: with the word "interrupt" the compiler would push the registers */
void far divideHandler(void);
void far stepHandler(void);
void far nmiHandler(void);
void far breakpointHandler(void);
void far keyboardHandler(void);
void far dosHandler(void);
void far hardwareStopHandler(void);
extern handler far realDos;			/* INT 21h before dosHandler(). It lies in the code, where the handler finds it without DS */
#ifdef TD286
void interrupt (*getvect(int number))();		/* the library's */
#define vectorOf	getvect
#else
void interrupt (far * far vectorOf(int number))();
#endif
void far setErrorHandler(void);
void far breakKeyHandler(void);		/* the program's INT 23h. An interrupt, but written in assembler: it saves nothing */
void far allowNmi(void);
extern handler keyboardBefore;
#ifdef PROFILER
extern handler biosTimerHandler;	/* INT 8 at the start, before timerHandler() */
#endif
#ifdef TD286
#define fpuHandlerAtStart vectorStart	/* its name there has to fit another order of the variables */
#endif
#if !defined(BC30) || defined(TD286)		/* match: RUN.C has it behind variables of its own in 3.0 */
extern handler fpuHandlerAtStart;
#endif
#ifdef TD286
#define dosActive	dosActiveFlag		/* match: for the order of the variables */
#endif
extern char far *dosActive;
extern unsigned char noNmi;
void interrupt far int24Handler(unsigned bp, unsigned di, unsigned si, unsigned ds, unsigned es, unsigned dx,
	unsigned cx, unsigned bx, unsigned ax);	/* FARMEM.C: INT 24h */

#endif
