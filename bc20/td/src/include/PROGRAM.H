/* PROGRAM.H: the program that is debugged: its registers, its state and its memory (PROGMEM.C, MEMBLOCK.C) */
#ifndef PROGRAM_H
#define PROGRAM_H

#include "TDWNAMES.H"
#include "TD.H"

/* ---- the program's registers, in the order in which the link sends them. ../tdremote has the same structure.
   Single words of it have names of their own below */
struct flags {
	unsigned low : 8;
	unsigned trap : 1;		/* stop after one instruction */
	unsigned interrupts : 1;
	unsigned high : 6;
};
struct regs {
	long eax, ebx, ecx, edx, esp, ebp, esi, edi;		/* the high words only on a 386 */
	struct flags flags;
	unsigned ip, cs, ds, ss, es, fs, gs;
};
#ifdef TD286
#define regsOfDebuggee registersProgram	/* its name there has to fit another order of the variables */
#define programPsp itsLoadedPrefix	/* likewise */
#define stoppedAt atStopped	/* likewise */
#define ourPsp prefixOwn	/* likewise */
#endif
#if defined(BC30) && !defined(TD286)
/* match: RUN.C has all variables from here to savedStackPointer, and its _BSS in 3.0 shows this order of their first declarations.
   What they are says the header where each belongs */
extern char resumeManner;
#endif
extern struct regs regsOfDebuggee;
#ifdef BC30
extern struct regs registersWere;	/* those of the program before it ran last. match: a name for the order of the variables */
#endif
#if defined(BC30) && !defined(TD286) && !defined(INSTALLER)
extern sourcePlace programPlace, nextLinePlace;
extern address lineAfter, programAt;
#if defined(TDW) && !defined(PROFILER)
extern address startPlace;
extern unsigned far *selectors;
#else
extern char reloadingPart;
#endif
extern char stoppedAt[];
extern char messageShown;
extern unsigned ourPsp, pspNow, programPsp;
#ifndef PROFILER
extern int savedStackPointer;
#endif
#endif
/* the words after the 32-bit registers for lines of assembler. match: Turbo C 2.01, which made TD286.EXE, does not take a
   member there that has the name of a register, or one that another structure has too ("Ambiguous symbol") */
#define REGS_FLAGS	regsOfDebuggee.ip - 2
#define REGS_CS		regsOfDebuggee.ip + 2
#define REGS_DS		regsOfDebuggee.ip + 4
#define REGS_SS		regsOfDebuggee.ip + 6
#define REGS_ES		regsOfDebuggee.ip + 8
#define REGS_FS		regsOfDebuggee.ip + 10
#define REGS_GS		regsOfDebuggee.ip + 12
#define REG16(r)	(*(unsigned *)&regsOfDebuggee.r)	/* its low word */
#define FLAGS16		(*(unsigned *)&regsOfDebuggee.flags)

/* what is in the 8087, as FSAVE writes it */
#define REGISTERS	8
typedef struct {
	int words[5];			/* the mantissa, from the low word up, and the exponent with the sign. match: extended of
					   LONGDBL.H has unsigned words, and setTag() needs signed ones */
} number80;
typedef struct {
	union {
		unsigned word;
		struct {
			unsigned masks : 6;
			unsigned unused : 2;
			unsigned precision : 2;
			unsigned rounding : 2;
			unsigned infinity : 1;
		} bits;
	} control;
	union {
		unsigned word;
		struct {
			unsigned exceptions : 8;
			unsigned codes : 3;		/* C0 to C2 */
			unsigned top : 3;		/* the register that is ST(0) */
			unsigned code3 : 1;
			unsigned busy : 1;
		} bits;
	} status;
	int tags;				/* TAG_ of each register, two bits; they are not counted from the top */
	unsigned instructionOffset;
	unsigned opcode : 12;			/* without the first five bits, which are the same in all */
	unsigned instructionHigh : 4;		/* bits 16 to 19 of the address */
	unsigned operandOffset;
	unsigned unused : 12;
	unsigned operandHigh : 4;
	number80 registers[REGISTERS];		/* from ST(0) on */
} fpuState;
extern fpuState savedFpu;		/* the program's */
extern char patchedFpu;			/* savedFpu is filled. With an emulator: it has put real 8087
					   instructions in the place of its interrupts */
extern int _8087;			/* the library's: 0 none, 1: 8087, 2: 287, 3: 387, 4: 486 */
extern char cpuType;			/* 0: 8086, 1: 186, 2: 286, 3: 386, 4: 486 */

#define programAx	(*(int *)&regsOfDebuggee)

#define programBx	REG16(ebx)
#define programDx	REG16(edx)
#define programSp	REG16(esp)
#define programBp	REG16(ebp)
#define programCounter	(*(address *)&regsOfDebuggee.ip)	/* its CS:IP */
#define programCs	regsOfDebuggee.cs
#define programDs	regsOfDebuggee.ds
#define programStack	regsOfDebuggee.ss
#define programEs	regsOfDebuggee.es
#ifdef TD286
#define staticsOfProgram	dataSegment	/* match: the order of the variables of CLASSES.C (CLASSES.H) */
#endif
extern unsigned staticsOfProgram;		/* segment of the program's data */

/* ---- why the program has stopped */
extern char programState;		/* PS_ */
#define PS_REPLAYED	-1		/* in the history of keys only: the end of the recording */
#define PS_NONE		0		/* there is no program */
#define PS_BREAK_KEY	1
#define PS_STEP		2		/* after one instruction */
#define PS_BREAKPOINT	3
#define PS_ENDED	4
#define PS_LOADED	5
#define PS_RUNNING	6
#define PS_LINE		8		/* a line is done */
#define PS_BREAK_KEY2	10		/* the interrupt key while the program runs */
#define PS_ARRIVED	11		/* at the temporary breakpoint, or where a call returns */
#define PS_GLOBAL	12		/* a breakpoint that is looked at after every instruction */
#define PS_NMI		13
#define PS_HARDWARE	14		/* a hardware breakpoint */
#define PS_OVERLAY	15		/* the overlay manager has moved code: not a stop that anybody sees */
#define PS_EXCEPTION	16		/* of the processor, from TD386 */
#define PS_DRIVER_STUCK	17
#define PS_DIVIDE	18
#define PS_MESSAGE	22		/* a breakpoint on a message of Windows */
extern char *stateTexts[];		/* by programState; "%s" stands for stoppedAt */
extern char stoppedAt[];		/* STOPPED_AT characters */
#define STOPPED_AT	82
extern char breakWanted;		/* the interrupt key came while DOS was busy */
extern char inDebugger;

/* ---- its memory (PROGMEM.C) */
int far pascal readWord(address *from);
void far pascal writeBlock(void *from, address *to, int n);
char far pascal readByte(address *from);
void far pascal writeByte(address *to, char c);
int far pascal compareAddresses(address *a, address *b);
void far pascal programSize(int *kilobytes);
void far pascal setEditor(char *command);
int far programCanRun(void);				/* there is one, and it has not ended */
char * far programPath(void);
char ** far commandLineAt(void);
void far programIsLoaded(void);
int far hasProgramName(void);
char * far pascal newNameWith(char *extension);		/* the program's name, or "td", in new memory */
void far freeProgram(void);
void far freeMonitorProgram(void);			/* the same when TD386 runs */
void far unloadProgram(void);				/* and forgets where it was */
void far pascal readBlock(void *to, address *from, int n);
int far pascal peekMonitor(address *from);
void far pascal pokeMonitor(address *to, char c);
char far pascal readHere(address *from);		/* readByte() and writeByte() for a program in this computer */
void far pascal writeHere(address *to, char c);
int far pascal codeSums(address *from, int length, int *sum5, int *sum3);
extern char *path;			/* PROGMEM.C: the program's */
extern char exeFile;			/* from loadTheTable(): 0 for a .COM program, whose segments begin at its PSP */
#if defined(BC30) && !defined(TD286)
#if !defined(TDW) || defined(PROFILER)	/* static in TDW.EXE */
extern char stoppedInDll;		/* PROGMEM.C: the last load answered LOAD_IN_DLL */
#endif
#endif
extern char *programCommand;		/* PROGMEM.C: the program and its arguments, as they were typed */

/* ---- MEMBLOCK.C */
void far pascal copyMemory(address to, address from, int n);
void far pascal fillProgramMemory(address to, char c, int n);
int far pascal loadMemory(int file, address to, long n);	/* 1, or -1 when the file does not have as much */
int far pascal storeMemory(int file, address from, long n);	/* 1, or -1 when the disk is full */
extern unsigned programPsp;			/* of the program that was loaded */
extern unsigned ourPsp;				/* the debugger's */
extern unsigned pspNow;			/* DOS's, while the program runs */

/* a change of segments in all addresses that are kept. TOOLS.C turns the segments of a Windows program into their numbers
   while it is not loaded, and back */
typedef struct {
	unsigned from, to;
} segmentMove;

extern int memoryMissing;		/* memory that was asked for is not there: the CPU window shows ??. In TD.EXE nothing sets it;
				   in TDW.EXE it is set when WINDEBUG.DLL cannot read or write (DEBUG.C) */

/* ---- offsets in its PSP */
#define PSP_END		2		/* the segment behind the program's memory */
#define PSP_ENVIRONMENT	0x2C
#define EXE_IMAGE	0x10		/* paragraphs from the PSP to the image of an .EXE file */

/* ---- the memory of the screen adapters, as segments. DOS's memory ends where it begins */
#define SCREEN_MEMORY	0xA000
#define SCREEN_MEMORY_END 0xC000

#endif
