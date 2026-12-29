/* C1.H: package C1: running the program, and why it stopped. Include it after E1.H (addresses and places) and A3.H
   or B5.H. The program's registers are programRegs, its state is programState, and what the debugger wants of it is
   runMode */
#ifndef C1_H
#define C1_H

/* ---- functions that symbols.tsv has under a placeholder, which stays the name in the object file */
#define closeKeyLog		seg016_03CD
#define restoreEmulatorVectors	seg039_1A20
#define allowNmi		seg041_0203
#define waitForRemote		seg041_0637

/* ---- the program's registers, in the order in which the link sends them. ../tdremote has the same structure.
   Single words of it have names in symbols.tsv, too: programCounter (ip and cs), programCs, programStack (ss) */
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
extern struct regs programRegs;		/* 99EEh */
#define REG16(r)	(*(unsigned *)&programRegs.r)	/* its low word */
#define FLAGS16		(*(unsigned *)&programRegs.flags)

/* what is in the 8087, as FSAVE writes it */
struct fpu {
	char state[94];
};
extern struct fpu savedFpu;		/* 9E40h: the program's */
extern char fpuPatched;			/* 9E9Eh: savedFpu is filled. With an emulator: it has put real 8087
					   instructions in the place of its interrupts */
extern int _8087;			/* 96h, the library's: 0 none, 1: 8087, 2: 287, 3: 387, 4: 486 */
extern char cpuType;			/* 9D18h: 0: 8086, 1: 186, 2: 286, 3: 386, 4: 486 */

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
extern unsigned char hardwareNumber;	/* 86FBh: which hardware breakpoint, HARDWARE_ */
#define HARDWARE_KEY	0xFF		/* none: the button of the hardware debugger */
#define HARDWARE_STUCK	0xFE

/* ---- what the debugger wants */
extern char runMode;			/* 9CEEh: RUN_ */
#define RUN_FREELY	1
#define RUN_TRACE	2		/* one instruction */
#define RUN_STEP	3		/* one instruction, and calls as a whole */
#define RUN_TRACE_LINE	4
#define RUN_STEP_LINE	5
#define RUN_CHECK_LINES	6		/* freely, but look at the global breakpoints after every line */
#define RUN_STEP_SLOWLY	7		/* a line, by single instructions, which are recorded: fullHistory */
#define RUN_TRACE_SLOWLY 8
#define RUN_CHECK	9		/* freely, but look at the global breakpoints after every instruction */
#define RUN_TO_SOURCE	10		/* until there is source; keptMode goes on then */
#define RUN_INTO_INTS	11		/* one instruction, and into interrupts, too */
extern char keptMode;			/* 9CE4h */
extern char stopKind;			/* 9CECh: what the temporary breakpoint of C2 is for: UNTIL_ */
#define UNTIL_NONE	0
#define UNTIL_INT	1		/* an interrupt has returned */
#define UNTIL_CALL	2		/* a call has returned */
#define UNTIL_ADDRESS	3		/* "go to cursor" */
#define UNTIL_RETURN	4		/* the function has returned */
#define UNTIL_OVERLAY	5		/* an overlay is in memory */
extern char reloadStage;		/* 9A24h: the program has been loaded to run on at once (1), or to its start (2) */
extern char placeKnown;			/* 9A34h: currentPlace is up to date */
extern char onBreakpoint;		/* 9A35h: one instruction runs with the breakpoints away, and then the program */
extern char evaluating;			/* 9A25h: a breakpoint's expression is being worked out */
extern char callRuns;			/* 5C85h: a function of the program is called for an expression */
extern char stepDelay;			/* 5C84h: ticks between the steps of "animate"; -1 when it is off */
extern unsigned ownPsp;			/* 9CDAh: the debugger's */
extern unsigned currentPsp;		/* 9A28h: DOS's, while the program runs */
extern int ownSP;			/* 9A8Ch: the debugger's stack, for the time when the program stops */
extern address resumeAt;		/* 9CE8h: after a call that is run as a whole and not recorded; segment 0: none */

/* ---- RUN.C (seg039) */
void far pascal stateText(char *to);
unsigned far getPsp(void);			/* DOS's */
void far pascal setPsp(unsigned psp);
void far pascal switchPsp(unsigned psp);	/* the same, if the option -i allows it */
int far runsByLines(void);
void far runToReturn(void);
void far pascal runToAddress(address *a);
char * far askWhereTo(void);
int far runToText(char *text);			/* the address as text */
int far runToCursor(void);
void far runProgram(void);
int far pascal isScreenSegment(unsigned segment);
int far writesToScreen(void);
void far stepOver(void);
void far animateStep(void);
int far canRun(char mode);
int far askAnimate(void);
int far canRunFreely(void);
int far canStep(void);
void far traceInto(void);
void far traceIntoInts(void);
void far showWhereStopped(void);
void far programStopped(void);			/* why is in programState */
int far showStatus(void);
int far pascal callProgram(address *function, int how, int ownStack);
#define CALL_JUMP	0			/* how callProgram() enters the function: with nothing on the stack, */
#define CALL_FLAGS	2			/* with flags as an interrupt */
#define CALL_SAVE_BP	0x40			/* and BP before all */
int far mayRun(void);
void far keepEmulatorVectors(void);
void far restoreEmulatorVectors(void);
int far emulatorLoaded(void);			/* the program has the 8087 emulator */
int far isAtStart(void);			/* DS is still the PSP */
void far pascal overlayEvent(int kind, unsigned segment, unsigned offset);
void far findPlaceOnce(void);			/* fills currentPlace */
void far stepBack(void);

/* ---- KEYLOG.C (seg016): the keys that the program has read. FILE.TDK has them; KEYHOOK.C calls keyRead() and playKey() */
void far startPlayback(void);
void far startRecording(void);
void far stopRecording(void);
void far closeKeyLog(void);
void far recordKey(int key);
int far playsBack(void);
void far recordAgain(void);			/* the playback stops here, and recording goes on */
void far logStop(address *at);
char far getStop(int n, address *at);		/* the n-th of the stops that were recorded: its PS_ */
int far keysAtStop(int n);
int far stopCount(void);
void far playUntil(int n);
void far forgetStops(void);
void far startKeyLog(void);

void far installKeyboardHook(void);		/* KEYHOOK.C */
void far ovr173_027E(void);			/* the History window shows the new counts */

/* ---- SWITCH.C (seg041): between the debugger and the program. A3.H has the handlers */
int far dosDepth(void);				/* not 0: the program is in DOS */
int far dosBusy(void);
void far setDosFunction(int ax);
int far getDosFunction(void);
void far allowNmi(void);
void far startProgram(void);
void far waitForRemote(void);			/* until the program on the other machine stops */
void far callTarget(void);			/* goes on with the program, here or on the other machine */
void far detectCpu(void);
void far detectFpu(void);
int far hasFpu(void);
void far saveFpu(void);
void far restoreFpu(void);
void far setStartFlags(void);

/* ---- STEPDONE.C (seg042): a point of LINESCAN.ASM was reached. Both answer with GO_ */
int far pascal pointReached(int kind);		/* before its instruction runs */
int far pascal pointPassed(int kind);		/* after it has run alone */
int far waitsForOverlay(void);			/* a call or an odd instruction was run last */
long far pascal startOfLine(unsigned segment, unsigned offset, address far *to);	/* for LINESCAN.ASM: the number, or 0 */
long far pascal lineOfCall(unsigned segment, unsigned offset, address far *to);

#ifndef INT3
#define INT3		0xCC
#endif

/* ---- LINESCAN.ASM (seg043): puts INT 3 at the instructions of a line where the debugger has to look, and at the places
   where the line can be left. Between them the program runs at full speed */
typedef struct {
	address at;
	unsigned char kept;		/* the byte that INT 3 has replaced */
	char kind;			/* POINT_ */
} scanPoint;
#define POINT_DS	0		/* reads or writes memory at DS, which may be the screen's */
#define POINT_ES	1
#define POINT_DS_ES	2
#define POINT_CALL	3
#define POINT_INT	4		/* the screen may be needed: interrupts and ports */
#define POINT_ODD	5		/* its effect has to be seen by running it alone */
#define POINT_EXIT	6		/* not a part of the line any more */
#define POINT_FAR_CALL	7		/* a call whose target is not known before */
#define POINT_FAR_JUMP	8		/* a jump or return, the same */
#define POINT_AGAIN	9		/* the start of the line: a loop */
#define MAP_WORDS	256
#define POINT_BYTES	256
void far startScan(char *map, int words, scanPoint *points, int bytes);
int far scanLine(unsigned segment, unsigned from, unsigned start, int length, int mode);	/* 0: too much for it */
void far moveScanPoints(unsigned from, unsigned to);
int far findScanPoint(unsigned segment, unsigned offset);	/* its kind or -1 */
void far putPointsIn(unsigned segment);		/* a segment has been loaded */
void far takePointsFrom(unsigned segment);	/* it goes away */
void far dropScanPoints(void);
void far allowScreen(void);			/* takes away the points that watch for the screen */
void far takeScanPoint(void);			/* the one that findScanPoint() has found */
void far putScanPoint(void);
void far addExit(unsigned segment, unsigned offset);
int far isInLine(unsigned segment, unsigned offset);
extern char startsPassed;		/* 9DBBh: POINT_AGAIN was reached */
extern char kindAtStart;		/* 9DBAh: what POINT_AGAIN has replaced, or -1 */

/* what the steps of a line answer: how to go on */
#define GO_STOP		0
#define GO_NEXT_LINE	1		/* still inside a line: scan the rest of it */
#define GO_STEP		2		/* run one instruction */
#define GO_RUN		3
#define GO_SCAN		4		/* scan further from here */
#define GO_ON		5		/* as runMode says */

/* ---- of other packages */
extern unsigned overlayInstruction;		/* 5631h: INT 3Fh, or the program's own number: the first word of a stub */
int far pascal inStub(unsigned segment);	/* the segment is that of an overlay's stub */
void far pascal behindStub(address *a, int flow);	/* from a call's target to the code behind the stub */
void far pascal toStubAddress(address *a);
#endif
