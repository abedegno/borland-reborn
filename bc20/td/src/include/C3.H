/* C3.H: package C3: loading the program, and the state that it is in. Include it after B5.H (or TD.H), E1.H, A3.H, A4.H
   and C1.H, in this order; DLLS.C needs only TD.H, E1.H and A4.H */

/* ---- the modules of a Windows program and its libraries (DLLS.C, seg047). They are numbered from 1; the last one that was
   loaded comes first */
int far moduleAdded(char *path, int handle, char hasSymbols);
void far moduleDropped(int handle);
void far programEnded(void);
int far emulatorUses(void);
void far * far lockedHandle(int handle, int isLocal);
void far setHasSymbols(int number, int on);
list * far segmentsOf(char *path);
int far stopsAtStart(int number);
void far setStopsAtStart(int number, int on);
int far handleOfPath(char *path);
int far segmentOfProgram(int number);
void far windowProcedure(int window, address *to);
extern char emulatorInUse;		/* 79EEh */

/* ---- questions to the other side of the link about a Windows program (ovr162) */
int far dllFromPath(char *name);		/* the handle of a module */
int far usersOfModule(int module);		/* how many use it (inferred) */
void far procedureThere(int module, int number, address *to);	/* an exported function */
void far * far blockOfHandle(int handle, int isLocal);	/* what a handle of memory points to */
int far moduleSegment(int number, int module);	/* a segment of a module, or 0 */
void far procedureOfWindow(int window, address *to);	/* the window procedure */

#ifdef C1_H				/* the rest needs the other headers */
/* ---- the current symbol table, put away and taken again (TABLESET.C, ovr189). Nothing calls these */
typedef struct {
	symbolTables tables;
	debugHeader info;
	char more[32];			/* debugMore, with what a newer version may have behind it */
	char *program;
} savedTable;
typedef struct { char bytes[32]; } savedMore;
void far putTableAway(savedTable **to, char *program);
void far useSavedTable(savedTable *t);
void far forgetSavedTable(savedTable *t);
void far fetchSelectors(char *program);		/* fills selectors[] from the module of that name */

/* ---- without a program (NOPROG.C, ovr090) */
void far startWithoutProgram(void);
void far makeRemotePsp(void);
void far makeProgramPsp(void);
void far noProgram(void);
extern void far *programDta;		/* 9D02h: where DOS writes for the program */
void far readRemoteState(void);		/* fetches the program's registers over the link */
void far emptyRemoteProgram(void);		/* makes the other side do without a program (inferred) */
void far setOwnTypes(void);		/* empties the symbol table */

/* the table that target points to, as far as this package uses it: one for a program here, one under TD386, one for a
   program on the other machine */
typedef struct {
	targetRoutines more;
	void (far *makePsp)(void);
	int (far *load)(char *name, char *arguments, unsigned *psp);	/* LOAD_ or a number of DOS */
	void (far pascal *hookOverlays)(void far *hook);
} loadRoutines;
#define routines	((loadRoutines *)target)

/* ---- memory in use (MEMINFO.C, ovr160), for "Get info". The figures are in KB */
typedef struct {
	int dos, debugger, symbols, program, available;
	int emsDos, emsDebugger, emsProgram, emsAvailable;
	char hardware;			/* breakpoints are done by the machine */
	char hasEms;
	char vectorChanged[VECTORS];	/* interrupts that lead to the program */
	int dosVersion;
} memoryInfo;
void far pascal getMemoryInfo(memoryInfo *to);
extern void far *heapStart;		/* MEMORY.C: the symbols and everything else that is not in DGROUP begin here */
extern int overlayPages;		/* 4608h: of expanded memory, for the debugger's overlays: option -ye */
extern char hasHardware;		/* 86FAh */

/* ---- dialogs (ovr117): B4.H, with two more */
#include "B4.H"
void far selectRadioButton(dialog *d, int item, int choice);	/* turns on a choice of a group */
int far whichIsOn(dialog *d, int item);		/* which choice is on */

/* ---- a few options (OPTIONS.C, ovr131) */
int far languageAnswer(dialog *d, int item, int event);
void far askArguments(void);
int far askSourcePath(void);
int far buttonForChosenLanguage(void);
int far selectExpressionLanguage(void);
char * far integerFormatSetting(void);
char * far screenSwappingName(void);
void far pascal useSourceDirectories(char *names);
extern unsigned char integerFormat;	/* 2D44h: how whole numbers are shown: 0 hexadecimal, 1 decimal, 2 both */
extern char sourcePath[81];		/* 2F40h: the directories, with ; between them */
void far pascal addSourceDirectory(char *name);	/* adds a directory to sourceDirectories and sourcePath */
extern char hexText[], bothText[], cText[], pascalText[], assemblerText[], okText[], cancelText[];
void far programChanged(void);		/* WINDOWS.C: every window looks anew at the program */

/* messages */
#define NO_PROGRAM	33		/* errors: "No program loaded" */
#define RELOAD_NOW	40		/* "Reload program so arguments take effect?" */
#define TITLE_ARGUMENTS	33		/* headings: "Enter command line arguments" */
#define TITLE_SOURCE_PATH 34		/* "Enter source directory path" */

/* ---- loading (LOADPROG.C, ovr155) */
#define LOAD_FAILED	-1		/* answers of target->load(), besides 0 and the numbers of DOS's errors */
#define LOAD_IN_DLL	-2		/* the program on the other machine has stopped in the start-up code of a DLL */
#define LOAD_GONE	-3		/* inferred: there is no program there any more */
#define LOADED		-1		/* answer of loadCommandLine() and reloadProgram(), besides the numbers of messages */
int far loadRemote(char *name, char *arguments, unsigned *psp);
int far execProgram(char *name, char *arguments, unsigned *psp);
int far pascal loadCommandLine(char *command);
int far reloadProgram(void);
extern char *commandLine;		/* PROGMEM.C, 9CF8h: the program and its arguments, as they were typed */
extern char *path;			/* PROGMEM.C, 5DA7h: the program's */
extern char isExe;			/* 9CFAh, from loadTheTable(): 0 for a .COM program, whose segments begin at its PSP */
extern char allowPspSwitch;		/* 2D35h: the option -i (inferred) */
extern char stoppedInDll;		/* 9D06h: the last load answered LOAD_IN_DLL */
extern char startStage;			/* 9794h */
#define START_NORMAL	0
#define START_ON_THE_WAY 1		/* the program runs to the start of its own source */
#define START_IN_DLL	2		/* it has stopped in a DLL that has symbols */
#define START_IN_DLL_ONLY 3		/* or in one that has none */
int far pascal loadTheTable(char *name);	/* reads its symbol table: 0, or SYMBOLS_ */
#define SYMBOLS_NO_ROOM	2		/* inferred */
#define SYMBOLS_NO_FILE	3
void far pascal shiftSymbols(unsigned segment);	/* moves all symbols up to where the program was loaded */
int far pascal exec(char *name, void *block);	/* DOS's function 4B01h: loads and does not run. -1 with errno */
void interrupt far breakKeyHandler();	/* the program's INT 23h */
void interrupt far programTerminated();	/* INT 22h: where the program ends */

/* the link (ovr162) */
long far pascal remoteStampOfFile(char *name);	/* the time of the other machine's copy of a file */
int far pascal upload(char *name);	/* sends a file; 0 when that fails */
int far pascal loadProgramRemote(char *name, char *arguments, unsigned *psp);	/* loads there */

/* ---- loading as the user sees it (LOADUI.C, ovr132) */
int far pascal reloadAndRun(int stage);
int far loadOther(char *command);
int far askForProgram(void);
int far startAgain(void);
void far pascal showNewProgram(int isNew);
void far runToStart(void);
void far pascal sayWhatFailed(int number);

extern char startingUp;			/* 1FA6h: the screen has not been drawn yet */
extern char statusToShow;		/* 89F0h: the reason for the stop is to be shown before the next key */

/* views, of other packages */
int far pascal loadWindowsFromFile(char *name);	/* only the windows from a configuration file; 0 for the one in use */
void far showACpu(window *w);		/* opens a CPU window for what W shows, or for the program */
int far pascal buildModuleWindow(int tile, sourcePlace *at, place *size);	/* opens a Module window; 0 when it cannot */
int far pascal showSourceAt(sourcePlace *at, place *size);	/* shows a place in the Module window, or opens one */
int far pascal findPlaceInModule(sourcePlace *place, char toFront);
int far pascal openWatchesWindow(place *size);		/* opens a Watches window */
void far emptyWatchList(void);			/* empties the list of watches */
void far redrawCpu(void);
void far revealCpuWindow(void);			/* the CPU window, open or new, goes to the program */
void far forgetSourceFile(void);			/* forgets the file of the Module window */

/* ---- the program's overlays (OVERLAYS.C, ovr152). Each has a stub, a segment that stays, whose word at 0 is
   overlayInstruction. A debugger's address for code in an overlay has the segment of the stub */
#define STUB_RETURN	2		/* offsets in a stub: where to go on in the overlay after a call from it (inferred) */
#define STUB_LOADED	0x10		/* the segment that the overlay is in now, or 0 */
void far pascal toStubAddress(address *at);
void far pascal codeToStubSegment(address *at);
void far stubCodeOffset(address *at);
void far pascal plantHookHere(void far *hook);
void far lookForOverlayNames(void);
int far atMovableEntry(address *at);
int far pascal compareInOverlayCode(address *at, segmentRecord far *s);
void far pascal behindStub(address *at, int flow);
#define FLOW_FAR_CALL	4		/* inferred: only then can the target be a stub */
int far pascal inStub(unsigned segment);
extern unsigned programData;		/* 94CAh: segment of the program's data */
void interrupt far overlayHook();	/* the overlay manager calls it when it has loaded an overlay (inferred) */
char far pascal byteAt(unsigned segment, unsigned offset);	/* a byte of the program's memory */

/* ---- units, sets and files of Turbo Pascal (UNITS.C, ovr158) */
#ifndef UNKNOWN_TYPE
#define UNKNOWN_TYPE	-1
#endif
#ifndef TC_INTEGER			/* E8.H has these, too */
#define TC_INTEGER	0
#define TC_POINTER	3
#define TC_CHOICE	7		/* a character, a truth value or an enumeration */
#endif
int far pascal rangeValues(int type, long *first, long *count);		/* PICKSYM.C */
void far pascal scalarTypeText(char *to, long n, typeRecord far *t);	/* VALTEXT.C */
int far pascal getClassKind(int type);
int far pascal searchForClassNamedInScope(int scope, char *name);	/* findMemberNamed() for a scope: the member's number */
int far pascal isSubroutine(int id);
int far pascal inspectExpression(char *name);			/* opens an Inspector for an expression, and disposes of its text */
void far freeUnitEms(void);
int far pascal symbolNumberInUnit(int unit, unsigned *n);
void far pascal fileVariableAsText(address *at, char *to);
int far pascal lookInUnits(address *to, char *name, char class, int *flags);
int far pascal whereError(address *to);
int far pascal inspectObjectSymbol(symbol far *s);
symbol far * far pascal localSymbolInScope(int n, int scopeNumber);
int far mayBePointer(int type);
void far pascal elementBrackets(typeRecord far *t, char *value, char *to, unsigned first, unsigned n);
void far pascal putValueAsSet(address *at, char *to, int type, int elementType);

/* ---- the execution history (HISTORY.C, ovr108): a ring of bytes with a record for every instruction that can be taken
   back. Behind the record are the old contents of all that the instruction changed, in the order of the SR_ here */
typedef struct {
	unsigned changes;		/* SR_. The low byte has a bit for each register of the set in SR_SET */
	unsigned char segments;		/* a bit for each segment register, of segmentBits[]; SR_MEMORY */
} stepChanges;
typedef struct {
	stepChanges what;
	address at;			/* the instruction */
	unsigned previous;		/* where in the ring the record before this one is */
} stepRecord;
#define PREVIOUS_AT	7		/* the offset of previous */
#define SR_SET		0x700
#define SR_FPU		0		/* registers of the 8087 */
#define SR_WORDS	0x100		/* AX, CX, DX, BX, SP, BP, SI, DI */
#define SR_LONGS	0x200		/* EAX to EDI */
#define SR_LOW_BYTES	0x500		/* AL, CL, DL, BL */
#define SR_HIGH_BYTES	0x600		/* AH, CH, DH, BH */
#define SR_FLAGS	0x800
#define SR_FPU_STATE	0x1000
#define SR_TWO_BLOCKS	0x2000		/* two places in memory, not one */
#define SR_MEMORY	0x80		/* in segments */
#define FPU_REGISTER_BYTES	10
#define FPU_ENVIRONMENT_BYTES	14	/* what FSAVE writes before the registers */
#define SEGMENT_REGISTERS	6
int far numberOfSteps(void);
void far logStep(stepChanges *what, address *to, int n);
int far distanceToSource(void);
void far mapHistoryInFrame(void);
int far pascal isInHistory(char far *record, int n);
void far pascal stepAddress(address *to, int number);
void far pascal clearHistory(int show);
void far startHistory(void);
/* match: HISTORY.C should define these ten, for no other file comes before it; but the names that they have in other
   sources do not give the original's order */
extern int historyCount;		/* 9360h: instructions that can be taken back; -1: not counted yet */
extern unsigned historyOffset;		/* 9362h: of the memory that was got for the ring */
extern unsigned historySegment;		/* 9364h */
extern int historyExists;		/* 9366h */
extern unsigned historyEnd;		/* 9368h: where the newest bytes meet the oldest */
extern unsigned historyPages;		/* 936Ah: of expanded memory */
extern unsigned historySize;		/* 936Ch: bytes in the ring */
extern unsigned historyStart;		/* 936Eh: offset of the first one */
extern char far *lastStep;		/* 9370h: the newest record */
extern unsigned historyLast;		/* 9374h: offset of its last byte */
#define historyBlock	(*(char far **)&historyOffset)
/* where the registers are in programRegs and savedFpu, by the numbers that the processor gives them */
extern char *wordRegisters[];		/* 1139h */
extern char *byteRegisters[];		/* 1149h */
extern char *fpuRegisters[];		/* 35FFh */
extern char *segmentRegisters[];	/* 360Fh: ES, CS, SS, DS, FS, GS */
extern char registerBits[];		/* 361Bh: 1, 2, 4 ... */
extern char segmentBits[];		/* 3633h */
void far updateHistoryCounts(void);		/* the History window shows the new counts */

/* ---- the run-time library's */
char *strtok(char *s, char *between);
#endif
