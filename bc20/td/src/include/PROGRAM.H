/* PROGRAM.H: the program that is debugged: its registers, its state and its memory (PROGMEM.C, seg040, and MEMBLOCK.C, ovr161) */
#ifndef PROGRAM_H
#define PROGRAM_H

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
extern struct regs regsOfDebuggee;		/* 99EEh */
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
extern fpuState savedFpu;		/* 9E40h: the program's */
extern char patchedFpu;			/* 9E9Eh: savedFpu is filled. With an emulator: it has put real 8087
					   instructions in the place of its interrupts */
extern int _8087;			/* 96h, the library's: 0 none, 1: 8087, 2: 287, 3: 387, 4: 486 */
extern char cpuType;			/* 9D18h: 0: 8086, 1: 186, 2: 286, 3: 386, 4: 486 */

#define programAx	(*(int *)&regsOfDebuggee)

#ifndef PROFILER
#define programBx	REG16(ebx)
#define programDx	REG16(edx)
#define programSp	REG16(esp)
#define programBp	REG16(ebp)
#define programCounter	(*(address *)&regsOfDebuggee.ip)	/* its CS:IP */
#define programCs	regsOfDebuggee.cs
#define programDs	regsOfDebuggee.ds
#define programStack	regsOfDebuggee.ss
#define programEs	regsOfDebuggee.es
#else		/* TIMER.C does not match with the above, so these are still separate names for places in regsOfDebuggee */
extern unsigned programBx, programDx, programSp, programBp, programCs, programDs, programStack, programEs;
extern address programCounter;
#endif
extern unsigned staticsOfProgram;		/* 94CAh: segment of the program's data */

/* ---- why the program has stopped */
extern char programState;		/* 9D10h: PS_ */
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
extern char *stateTexts[];		/* 5C5Eh: by programState; "%s" stands for stoppedAt */
extern char stoppedAt[];		/* 9A3Ah: 82 characters */
extern char breakWanted;		/* 5DBFh: the interrupt key came while DOS was busy */
extern char inDebugger;			/* 5DBEh */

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
extern char *commandLine;		/* PROGMEM.C, 9CF8h: the program and its arguments, as they were typed */
extern char *path;			/* PROGMEM.C, 5DA7h: the program's */
extern char exeProgram;			/* 9CFAh, from loadTheTable(): 0 for a .COM program, whose segments begin at its PSP */

/* ---- MEMBLOCK.C (ovr161) */
void far pascal copyMemory(address to, address from, int n);
void far pascal fillProgramMemory(address to, char c, int n);
int far pascal loadMemory(int file, address to, long n);	/* 1, or -1 when the file does not have as much */
int far pascal storeMemory(int file, address from, long n);	/* 1, or -1 when the disk is full */
extern unsigned programPsp;			/* 9CF6h: of the program that was loaded */
extern unsigned ourPsp;				/* 9CDAh: the debugger's */
extern unsigned pspNow;			/* 9A28h: DOS's, while the program runs */

/* a change of segments in all addresses that are kept. TOOLS.C turns the segments of a Windows program into their numbers
   while it is not loaded, and back */
typedef struct {
	unsigned from, to;
} segmentMove;

extern int memoryMissing;		/* 79DEh: memory that was asked for is not there (inferred): the CPU window shows ?? */

/* ---- offsets in its PSP */
#define PSP_END		2		/* in a PSP: the segment behind the program's memory */
#define PSP_ENVIRONMENT	0x2C

#endif
