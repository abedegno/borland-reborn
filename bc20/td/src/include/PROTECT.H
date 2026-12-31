/* PROTECT.H: what TD286.EXE needs in protected mode. The kernel that the file carries in front of the debugger, A.I. Architects' and a
   relative of TKERNEL.EXE, makes selectors and calls real-mode interrupts; a part of the
   debugger that stays in real mode runs the program and answers through a block that both can reach (REALPART.C in ../td286/src).
   The names are guesses */
#ifndef PROTECT_H
#define PROTECT_H

#include "PROGRAM.H"
#include "GETINFO.H"
#include "MOUSE.H"

/* ---- a real-mode interrupt: INT 21h with AH = REAL_INTERRUPT, the number of the interrupt in AL, DS:DX = these and BX = their size.
   The interrupt gets them, and leaves its own there */
#define REAL_INTERRUPT	0xE3
typedef struct {
	unsigned ax, bx, cx, dx, bp, si, di, ds, es;
} realRegisters;

/* ---- addresses of real mode */
#define BIOS_DATA	0x40
unsigned far pascal selectorFor(unsigned segment);	/* a new selector for the 64 KB at a segment of real mode */
unsigned far pascal selectorInProgram(unsigned segment);	/* the same, but it is kept, and found again for the same segment */

/* ---- the block that the part in real mode shares with us. What is not named has not been seen in use. The meanings are inferred
   from what the debugger does with a field, and for the requests of REALPART.C read in the part in real mode. There the block is
   in DGROUP, at DS:07C3 */
typedef struct {
	int answer;			/* 000h  0 when it went well, or what DOS said */
	struct regs registers;		/* 002h  those of the program */
	fpuState fpu;			/* 032h  and of its coprocessor */
	char stopKind;			/* 090h  PS_: why the program has stopped */
	int exitCode;			/* 091h */
	unsigned ownPsp;		/* 093h  segments: where the part in real mode begins, */
	unsigned programPsp;		/* 095h  the program, */
	unsigned memoryEnd;		/* 097h  and where DOS's memory ends */
	unsigned largest;		/* 099h  paragraphs of the largest free block */
	void far *pointer;		/* 09Bh  what a service gets */
	char programName[80];		/* 09Fh  or the command for a shell */
	char arguments[128];		/* 0EFh */
	char vectorChanged[VECTORS];	/* 16Fh  memoryInfo's */
	char fpuType;			/* 1A3h  after a run: 0 no coprocessor, 1 the program's emulator, else _8087 + 1 */
	int value;			/* 1A4h  what a service gets or gives */
	int unknown1;
	unsigned buffer;		/* 1A8h  offset, in the block's segment, of the bytes that a service gets or gives */
	void far *place;		/* 1AAh  what a service gives */
	unsigned putAt;			/* 1AEh  the queue of MOUSE.C, for the handler there: where the next event goes, */
	unsigned eventsQueued;		/* 1B0h  how many there are, */
	mouseEvent events[EVENTS];	/* 1B2h  the events, */
	mouseEvent far *newestEvent;	/* 202h  and the newest one while it waits, or 0 */
	char far *dosActiveAt;		/* 206h  DOS's own flag, an address of real mode */
	char breakHit;			/* 20Ah  set by our handler of Ctrl-Break */
	char unknown3[4];
	char emsPresent;		/* 20Fh */
	char noNmi;			/* 210h  the three settings that the handlers there need */
	char interruptShifts;		/* 211h */
	char interruptKey;		/* 212h */
#ifdef BC30				/* what follows lies 200h bytes higher then */
	char capitals[256];		/* 213h  the country's capital letters */
	char sortOrder[256];		/* 313h  and the places of the characters in its alphabet */
#endif
	unsigned driverFlagSegment;	/* 213h  HWBREAK.C tells it: the segment of the flag of the driver for hardware breakpoints */
	unsigned char hardwareBreak;	/* 215h  which hardware breakpoint has stopped the program */
	char recordsKeys, playsKeys;	/* 216h  KEYLOG.C's, for the interrupt handlers there */
	char inHook;			/* 218h */
	int keys[256];			/* 219h  the buffer of KEYLOG.C, and what goes with it */
	int far *currentKey;		/* 419h */
	int lastShifts;			/* 41Dh */
	unsigned keyPosition;		/* 41Fh */
	unsigned playEnd;		/* 421h */
	char area[1570];		/* 423h  memory that real-mode services can reach; SCRNINIT.C takes it for the colours, a keptColours of VIDEO.H */
	unsigned segment;		/* A45h  of this block in real mode */
} realPart;
extern realPart far *real;

/* ---- REALPART.C: services of the part in real mode. Those that stand for functions of TD.EXE keep their names and are declared
   in the headers of those: freeProgram(), execProgram(), plantHookHere(), readHere(), writeHere(), getMemoryInfo() */
void far startRealPart(void);			/* finds the block; before anything else here */
void far fetchRegisters(void);			/* regsOfDebuggee and savedFpu as the part in real mode has them */
void far runInRealMode(void);			/* lets the program run, and comes back when it has stopped */
void far stayResident(void);			/* the same with the debugger resident in DOS: it comes back when a program has stopped */
void far makeRealPsp(void);			/* an empty program */
int far realExitCode(void);
int far realShell(char *command);		/* runs a command of DOS; 0 when it went well */
int far realFpuType(void);			/* the coprocessor of the machine */
void far writeRealMouse(void *from, int n);	/* the state of the mouse driver */
void far readRealMouse(void *to, int n);
int far realMouseStateSize(void);
void far hookRealMouse(void);
int far realEmsPagesInUse(void);
void far hookRealKeyboard(void);
void far * far realHardwareHandler(void);	/* the real-mode handler that the driver for hardware breakpoints is to call */
char far * far realBreakFlag(void);		/* where to say that Ctrl-Break was hit */
void far * far vectorOfProgram(int number);	/* the handler that the program has for an interrupt */
#ifdef BC30
void far setVectorOfProgram(int number, void far *handler);
void far fillCapitalTable(void);		/* TOOLS.C's tables, from DOS 3.3 on */
void far fillSortOrder(void);
#endif
void far optionsToRealPart(void);
void far setRealDriverFlag(unsigned segment);	/* of the driver for hardware breakpoints: its first byte is not 0 while the program runs */
char far * far realArea(void);
/* the program's memory, for localTarget */
void far pascal fillHere(void far *to, char c, int n);
void far pascal moveHere(void far *to, void far *from, int n);
int far pascal loadHere(int file, void far *to, long n);
int far pascal storeHere(int file, void far *from, long n);

#endif
