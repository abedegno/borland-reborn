/* TDREMOTE.H: what the files of TDREMOTE share, with REMOTE.H of TDRF */

/* here a packet that comes in is a request, and one that goes out an answer */
#define request		reply
#define answer		send
#define ARGUMENTS(type)	((type *)(request.data + 1))	/* what follows the command */
#define ANSWER_AS(type)	(*(type *)answer.data)

/* commands of the debugger, besides those in REMOTE.H */
#define R_HELLO		0x41
#define R_RECEIVEFILE	0x42	/* its time, name: packets with the file follow */
#define R_FILETIME	0x43
#define R_RUN		0x44	/* goes on with the program */
#define R_STOP		0x45	/* while the program runs: stop it */
#define R_READMEMORY	0x46
#define R_WRITEMEMORY	0x47
#define R_READPORT	0x48
#define R_WRITEPORT	0x49
#define R_READREGS	0x4A
#define R_WRITEREGS	0x4B
#define R_READFPU	0x4C
#define R_WRITEFPU	0x4D
#define R_LOAD		0x4E	/* name, arguments: loads a program */
#define R_NEWPROGRAM	0x4F	/* makes an empty program */
#define R_ENDPROGRAM	0x50
#define R_FILLMEMORY	0x51
#define R_MOVEMEMORY	0x52
#define R_MEMORYINFO	0x53
#define R_OVERLAYHOOK	0x54
#ifdef TFREMOTE
#define R_TIMER		0x61
#define R_HOOK		0x62	/* an interrupt's number */
#define R_UNHOOK	0x63
#else
#define R_RESIDENT	0x66	/* stay in memory, with the program */
#endif

/* cpuType */
#define CPU_386		3	/* 0 is an 8086, 1 a 186, 2 a 286, 4 a 486 */

/* why the program has stopped: goes to the debugger, the first byte of data */
#define STOP_STEP	2
#define STOP_BREAKPOINT	3
#define STOP_END	4
#define STOP_REMOTE	10	/* R_STOP */
#define STOP_NMI	13
#define STOP_OVERLAY	15
#ifdef TFREMOTE
#define STOP_DIVIDE	18
#define STOP_TICK	19	/* useTicksOnly: every tick */
#define STOP_INTERRUPT	20	/* an interrupt that R_HOOK asked for has returned */
#define STOP_FILE	21	/* a DOS call with a file is about to be made, while int 21h is hooked */
#endif

struct flags {
	unsigned low : 8;
	unsigned trap : 1;
	unsigned interrupts : 1;
	unsigned high : 6;
};

/* the program's registers, as the debugger gets them */
struct regs {
	long eax, ebx, ecx, edx, esp, ebp, esi, edi;
	struct flags flags;
	unsigned ip, cs, ds, ss, es, fs, gs;
};

/* what is in the 8087, as FSAVE writes it */
struct fpu {
	char state[94];
};

/* the arguments of requests */
struct fileArguments {
	long time;
	char name[1];
};
struct moveArguments {
	unsigned fromOffset, fromSegment, toOffset, toSegment, length;
};
struct fillArguments {
	unsigned offset, segment, length;
	char value;
};

#ifdef TFREMOTE
struct timerArguments {
	char rate;		/* ticks in a second */
	char unused;
	char countTicks;
};
#endif

#ifdef TFREMOTE
struct runArguments {
	char far *address;		/* where to go on, and `runPoint' */
	int runFlags;
};
struct stopAnswer {
	char reason;		/* STOP_... */
	void far *address;	/* but with STOP_END its first byte is the exit code */
	char callKind;		/* CALL_... */
	long time;		/* since the program went on */
	int stopFlags, stopSS, stopSP;
	int unused;
};

struct fileAnswer {
	char reason;		/* STOP_FILE */
	int ax, bx;
	char unused;
};
struct interruptAnswer {
	char reason;		/* STOP_INTERRUPT */
	char number;		/* of the interrupt */
	long start;		/* since the program went on */
	long time;		/* how long it took */
	char function;		/* ah, when it was called */
	char nesting;		/* hooked interrupts that have not returned, with this one */
	void far *fileBuffer;	/* ds:dx of the last DOS call with a file */
	int ax, bx, afterFlags;	/* ax and the flags after the last DOS call */
};

/* callKind; -1 when it looks like both */
#define CALL_NEAR	0
#define CALL_FAR	1
#define CALL_UNKNOWN	2
#endif

struct loaded {			/* the answer to R_LOAD */
	int result;		/* 0: loaded, else DOS's error or -1 */
	unsigned segment;	/* of its PSP */
	int fpu;		/* fpuType() */
};

struct overlayAnswer {
#ifndef TFREMOTE
	int reason;		/* STOP_OVERLAY */
	unsigned offset;
	char unused;
	unsigned segment;
	int function;
#else
	char reason;
	unsigned offset, segment;
	char function;
	long time;
#endif
};
struct memoryAnswer {		/* the answer to R_MEMORYINFO: sizes in KB */
	unsigned below;		/* memory below TDREMOTE */
	unsigned ours;
	unsigned zero;
	unsigned program;
	unsigned free;
	unsigned emsBefore;	/* EMS used before the program */
	unsigned emsZero;
	unsigned emsProgram;
	unsigned emsFree;
	char zero2;
	char ems;		/* there is EMS */
	char changed[52];	/* NVECTORS: whether the program has changed the interrupt vector */
	unsigned dosVersion;
};

#define EMULATORINT	0x34	/* the first of the floating-point emulator's interrupts */
#define NVECTORS	52	/* of the interrupt vectors that are kept for the program */
#define INSTRUCTION_INT	0xCD

typedef void interrupt (far *vector)();
typedef void (far *routine)(void);

/* TDREMOTE.C */
extern unsigned savedSP;	/* our stack, while the program runs */
void far serve(void);
void far dispatch(void);

/* CHILD.C: the program that is debugged */
extern vector int34;	/* of EMULATORINT, before the program */
extern struct fpu savedFpu;		/* the program's */
extern char resident;
void far emsInit(void);
unsigned far getPsp(void);
void far newProgram(void);
void far endProgram(void);
void far runProgram(void);
int far loadProgram(char *name, char *arguments, unsigned *segment);
int far emulator(void);
void far programStopped(void);
void far resetNMI(void);
void far pascal overlayLoaded(int function, unsigned segment, unsigned offset);
void far memoryInfo(void);
void far saveVectors(void);
void far restoreVectors(void);
void far findPsp(void);
void far usePsp(void);
void far restorePsp(void);
void far stayResident(void);
void far freeResident(void);

#ifdef TFREMOTE
extern char timerRate;
extern char useTicksOnly;		/* time is counted in ticks of the rate that was asked for, not measured */
extern long programTicksSent;
extern char hasStubs;		/* the program has an overlay manager that calls overlayHook */
extern vector realTimer, oldKeyboard;
extern char far *runPoint;	/* where to put a breakpoint back after one instruction */
void far countTick(void);
void far startTimer(void);
void far stopTimer(void);
void far waitAcknowledge(void);

/* HOOKS.C: interrupts whose time is measured */
void far initHooks(void);
void far pascal hookInterrupt(int number);
void far pascal unhookInterrupt(int number);
void far unhookAll(void);
void far timeHooks(void);
#endif

/* CPU.C: what has to be done in assembler */
extern struct regs programRegs;
extern char stopWhy;
extern char cpuType;		/* detectCpu()'s answer */
#ifndef TFREMOTE
void far beforeStep(void);
#endif
void far stepHandler(void);
void far overlayHook(void);
void far breakpointHandler(void);
void far terminated(void);
void far packetHandler(void);
void far resume(void);
int far pascal exec(char *name, void *block);
int far detectCpu(void);
void far detectFpu(void);
void far saveFpu(void);
void far restoreFpu(void);
void far fillMemory(unsigned segment, unsigned offset, char value, unsigned length);
int far fpuType(void);

#ifdef TFREMOTE
extern char isTiming;		/* the program's time is being measured */
extern char nowInProgram;		/* the program runs, not TFREMOTE */
extern long *resultTo;	/* where readTimer puts the time */
extern long startTime, stoppedTime;
extern unsigned overhead;	/* of measuring */
void far divideHandler(void);
void far keyboardHandler(void);
void far tickHandler(void);
void far timerHandler(void);
void far pascal setRate(int rate);
void far readTimer(void);
void far readTimer2(void);
void far normalTimer(void);
void far exactTimer(void);
void far timeTimer(void);
#endif

/* SERIAL.C, besides those in REMOTE.H */
void far pascal setHandler(void (far *f)(void));
void far waitSecond(void);
