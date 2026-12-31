/* CPUWIN.H: the CPU window and the Registers window (CPUWIN.C), the Dump window (DUMPWIN.C), its commands
   for blocks of memory and for ports (DUMPCMDS.C), and what these windows do when the program has changed (CPUDRAW.C) */
#ifndef CPUWIN_H
#define CPUWIN_H

#include "LISTPANE.H"
#include "PROGRAM.H"

/* ---- a pane that shows memory: the CPU window has three, for the program's data, code and stack, and the Dump window one.
   Lines and columns are counted from 0 */
typedef struct memoryPane {
	void (far *scroll)(window *w, int *lines);	/* moves the pane's address; sets LINES to what it could do */
	void (far *text)(char *to, int line, window *w);
	int (far *colour)(window *w, int line);		/* or 0: as the window's text */
	char row;			/* the cursor's line */
	int column;			/* the cursor's column, with those out of sight at the left */
	address at;			/* the first line that shows */
	char *wanted;			/* what was searched for last */
	int wantedSize;
	list *lines;			/* the texts of the lines, or 0 when there was no memory for them */
	char changed;			/* they have to be made again */
	char summed;			/* the sums are those of the bytes that show */
	int sum1, sum2;			/* codeSums() */
	unsigned segment;		/* the program's DS, CS or SS when the pane was made */
#ifdef BC30
	char selecting;			/* from ANCHOR to CURSOR is selected */
	address anchor, cursor;		/* CURSOR: of the item with the cursor; it follows only while SELECTING */
#endif
} memoryPane;

/* ---- what a CPU window keeps. The Dump and the Registers window have the same, and use a part of it */
#define MOST_LINES	40		/* instructions that the lengths are kept of */
#define KEPT_PLACES	5
#ifdef BC30
typedef struct {			/* the same with another order */
	memoryPane code;
	memoryPane data;
	memoryPane stack;
#ifndef TD286
	memoryPane selectors;		/* of a Windows program: the descriptors, a line each. The offset is that in the table */
#endif
	unsigned codeSegment;
	char mixed;
	unsigned char lengths[MOST_LINES];
	char programLine;
	char display;
	char longRegisters;
	listPane *flags;
	listPane *registers;
	address previousCode;
	address previousData[KEPT_PLACES];
	char previousCount;
	unsigned previousStack;
	char dataPane, registersPane, flagsPane;
#ifndef TD286
	char selectorsPane;
#endif
	unsigned es;
} cpuData;
#else
typedef struct {
	listPane *registers;
	memoryPane data;
	memoryPane code;
	memoryPane stack;
	listPane *flags;
	unsigned char lengths[MOST_LINES];	/* of the instructions that show; 0: a line with a name or a line of the source */
	char display;			/* DA_: what the data are shown as */
	char programLine;		/* the line of the code pane with the program's place, counted from 1; or 0 */
	char mixed;			/* MIX_: lines of the source in the code pane */
	char longRegisters;		/* the registers of a 386 with 32 bits */
	address previousCode;		/* for "Previous" of each pane */
	address previousData[KEPT_PLACES];
	char previousCount;
	unsigned previousStack;
	char dataPane, registersPane, flagsPane;	/* the numbers of these panes */
	unsigned codeSegment;		/* of code.at; for an overlay the segment of its stub */
	unsigned es;			/* the program's ES when it was looked at */
} cpuData;
#endif
#define CPU(w)		((cpuData *)(w)->data)
#define MIX_NO		0		/* only instructions: source lines where there is no name */
#define MIX_YES		1		/* the lines of the source, too */
#define MIX_BOTH	2		/* the line of the source instead of the instruction */

#if defined(BC30) && !defined(TD286)	/* match: the order of the entries of CPUWIN.C */
int far pascal makeCpuWindow(address *code, address *data, unsigned sp, int pane, place *size, int mixed);
void far pascal selectRegisterLine(window *w, int pane, int line);
int far pascal instructionAddress(window *w, address *to);
int far pascal makeDumpWindow(address *data, place *size, char another);
void far revealCpuWindow(void);
int far pascal openRegistersAlone(place *size);
void far pascal selectedWord(address *to, cpuData *d);
void far incrementRegister(window *w);
void far reduceRegisterByOne(window *w);
void far clearARegister(window *w);
int far changeInRegister(window *w);
int far alter32Bits(void);
char * far registersSetting(void);
void far requestCode(window *w);
void far cpuToOrigin(window *w);
void far assembleOneLine(window *w);
void far moveToPreviousCode(window *w);
void far followToTargetOfJump(window *w);
void far callerInCode(window *w);
void far continueHere(window *w);
int far showSourceOfCode(window *w);
int far searchCode(window *w);
int far alterMix(void);
char * far mixingSetting(void);
void far useByteFormat(void);
void far showWords(void);
void far putLongs(void);
void far showAsFloat(void);
void far putAsDoubles(void);
void far putReals(void);
void far showDataAsExtended(void);
void far putComp(void);
void far chooseDataFrom(window *w);
int far locateBytesInDump(window *w);
void far nextInData(window *w);
void far changeDump(window *w);
void far oldDataShown(window *w);
int far jumpToNearTarget(window *w);
int far jumpToFarTarget(window *w);
int far goToOffset(window *w);
int far showFarPointerToData(window *w);
int far takeSegmentBase(window *w);
void far askForStackAddress(window *w);
void far stackOrigin(window *w);
void far findStackPointedAt(window *w);
void far moveToPreviousStack(window *w);
void far modifyStackItem(window *w);
int far alterSelectedFlag(window *w);
void far chooseSelector(window *w);
void far examineSelector(window *w);
void far showLineOfProgram(window *w);
void far scrollSelectors(window *w, int *lines);
void far selectorLine(char *to, int line, window *w);
void far arrangeDumpPane(window *w);
void far divideRegistersPanes(window *w);

/* ---- CPUPANES.C */
int far pascal showCodeAt(window *w, address *at);
void * far registerPlace(int n);
char * far registerWithValue(int n, char wide);
char * far registerNameAt(int n, char wide);
char * far flagText(int n);
void far dropCpuTexts(void);
void far refreshWholeCpu(window *w);
int far pascal displayProgramInCpu(window *w);
void far pascal writeCodePlace(address *at, char *to, int size, int both);
int far memoryChanged(memoryPane *p, int size);
void far pascal processorTitle(char *to);
void far putPlace(char **to, address *at, char *order);
void far prepareLineTexts(window *w, memoryPane *p, int first, int count);
int far findColourOfLine(window *w, int line);
void far pascal selectionChanged(window *w, cpuData *d, memoryPane *p);	/* a selection has begun or ended in P */
int far pascal dataHalves(window *w, char display);
void far showRegisters(window *w, int what);
int far countBytesBefore(window *w, int n);
void far dropCodeLines(cpuData *d);
void far showProgramCode(window *w, int what);
void far showDumpInPane(window *w, int what);
void far showStackRows(window *w, int what);
void far showFlagsOfCpu(window *w, int what);
void far showSelectors(window *w, int what);
int far pressedInRegisters(window *w, int key);
int far codePaneTakesKey(window *w, int key);
int far keyDump(window *w, int key);
int far stackGetsKey(window *w, int key);
int far flagsTakesKey(window *w, int key);
int far selectorsTakeKey(window *w, int key);
int far scrollRegisterList(window *w, int what);
int far selectInCode(window *w, int what);
int far placeDataCursor(window *w, int what);
int far selectInStack(window *w, int what);
int far flagsPaneSelected(window *w, int what);
int far copyRegister(int n, cpuData *d);
void far clipOfCpuRegisters(window *w, int what);
int far pascal selectedData(address *to, window *w);
void far pascal drawCodePaneAgain(window *w);
void far clipOfCode(window *w, int what);
void far pascal selectedBlock(window *w, address *at, int *size);
void far clipOfData(window *w, int what);
void far clipOfStack(window *w, int what);
int far copyFlag(int n, void *context);
void far clipOfFlags(window *w, int what);
void far clipOfSelectors(window *w, int what);
int far trackSelectors(window *w, int what);
void far disposeCpuPanes(window *w);
void far arrangeCpuPanes(window *w);
void far stepStackPaneBy(window *w, int *lines);
void far prepareStackWord(char *to, int line, window *w);
int far colourOfStackLine(window *w, int line);
int far colourOfSelector(window *w, int line);
void far codeLine(char *to, unsigned line, window *w);
void far scrollCodePaneBy(window *w, int *lines);
void far scrollThroughDump(window *w, int *lines);
void far prepareDumpLineText(char *to, int line, window *w);
int far countRegisters(window *w);
int far colourOfRegister(int n, window *w);
char * far formatRegister(int n, window *w);
int far countFlagsShown(void);
int far colourOfFlag(int n, window *w);
void far cpuRegistersAreChanged(void);
void far showStackAtPointer(window *w, unsigned sp);
void far showDataPaneAgain(window *w);
void far goToCode(window *w, address *at, char how);
void far pascal titleCpu(window *w);
#endif

/* ---- CPUDRAW.C */

/* ---- DUMPWIN.C */
void far dumpFollowsDs(window *w);
int far pascal placeOfDump(window *w, address *to);
void far set32BitRegisters(void);
int far longRegistersOf(window *w);
int far pascal howCpuMixes(window *w);	/* MIX_ */

/* ---- DUMPCMDS.C: commands of the local menus. They give 1 when something was changed */
int far clearBlock(window *w);
int far fillMemoryBlock(window *w);
int far moveMemoryBlock(window *w);
int far loadBlock(window *w);
int far storeToFile(window *w);
int far readBytePort(void);
int far sendPortByte(void);
int far inWord(void);
int far sendPortWord(void);

/* ---- CPUWIN.C */
int far alterSelectedFlag(window *w);
void far useByteFormat(void);
void far showWords(void);
void far putLongs(void);
void far putComp(void);
void far showAsFloat(void);
void far putReals(void);
void far putAsDoubles(void);
void far showDataAsExtended(void);
void far stackOrigin(window *w);
void far askForStackAddress(window *w);
void far findStackPointedAt(window *w);
void far moveToPreviousStack(window *w);
void far modifyStackItem(window *w);
void far chooseDataFrom(window *w);
int far locateBytesInDump(window *w);
void far nextInData(window *w);
void far changeDump(window *w);
int far takeSegmentBase(window *w);
int far showFarPointerToData(window *w);
int far jumpToNearTarget(window *w);
int far jumpToFarTarget(window *w);
void far oldDataShown(window *w);
int far pascal instructionAddress(window *w, address *to);	/* of the selected line of the code pane; 0 when that is not the current pane */
int far searchCode(window *w);
void far assembleOneLine(window *w);
void far cpuToOrigin(window *w);
void far requestCode(window *w);
void far moveToPreviousCode(window *w);
void far continueHere(window *w);
void far followToTargetOfJump(window *w);
void far callerInCode(window *w);
int far alterMix(void);
char * far mixingSetting(void);
int far showSourceOfCode(window *w);
void far incrementRegister(window *w);
void far reduceRegisterByOne(window *w);
void far clearARegister(window *w);
int far changeInRegister(window *w);
void far revealCpuWindow(void);	/* opens it when there is none; it goes to the program */
int far pascal makeCpuWindow(address *code, address *data, unsigned sp, int pane, place *size, int mixed);	/* PANE is the one that becomes current; MIXED: MIX_. SIZE 0: the usual one */
void far openRegisters(void);
void far arrangeDumpPane(window *w);
int far pascal makeDumpWindow(address *data, place *size, char another);	/* ANOTHER: also when there is one */
void far redrawCpu(void);
void far divideRegistersPanes(window *w);
int far pascal openRegistersAlone(place *size);	/* the Registers window */
int far alter32Bits(void);
char * far registersSetting(void);
void far dumpSelected(window *w);				/* what W shows, in the Dump window */
void far openAnotherDump(window *w);			/* the same in another one */

/* ---- CPUWIN.C */
int far pascal dataHalves(window *w, char display);
void far showRegisters(window *w, int what);
int far memoryChanged(memoryPane *p, int size);
void far showProgramCode(window *w, int what);
void far showDumpInPane(window *w, int what);
void far showStackRows(window *w, int what);
void far showFlagsOfCpu(window *w, int what);
int far pressedInRegisters(window *w, int key);
int far codePaneTakesKey(window *w, int key);
int far keyDump(window *w, int key);
int far stackGetsKey(window *w, int key);
int far flagsTakesKey(window *w, int key);
int far scrollRegisterList(window *w, int what);
int far selectInCode(window *w, int what);
int far placeDataCursor(window *w, int what);
int far selectInStack(window *w, int what);
int far flagsPaneSelected(window *w, int what);
void far disposeCpuPanes(window *w);
void far dropCpuTexts(void);
void far arrangeCpuPanes(window *w);
#if !defined(BC30) || defined(TD286)
void far putAddressInHex(char *to, address *at);
#endif
void far pascal writeCodePlace(address *at, char *to, int size, int both);
void far cpuRegistersAreChanged(void);
void far showStackAtPointer(window *w, unsigned sp);
void far showDataPaneAgain(window *w);
void far prepareLineTexts(window *w, memoryPane *p, int first, int count);
void far pascal drawCodePaneAgain(window *w);
void far goToCode(window *w, address *at, char how);
int far pascal showCodeAt(window *w, address *at);
void far pascal titleCpu(window *w);
int far pascal displayProgramInCpu(window *w);	/* this CPU window goes to the program */
void far refreshWholeCpu(window *w);
int far goToOffset(window *w);
void far redrawDumps(void);
void far pascal dumpAddressAsText(window *w, char *to);

#define CPU_CODE	1

#ifdef BC30
/* ---- CPUPANES.C: registers and flags by the number of their line, for the clipboard */
void * far registerPlace(int n);			/* where the debugger keeps it; N from 0 on, but from 1 on below */
char * far registerNameAt(int n, char wide);		/* WIDE: of 32 bits */
char * far registerWithValue(int n, char wide);		/* the line of the pane: two blanks or the E, the name and the value */
char * far flagText(int n);
void far pascal selectedBlock(window *w, address *at, int *size);	/* what is selected in the data pane */
/* ---- CPUWIN.C */
void far pascal selectRegisterLine(window *w, int pane, int line);	/* PANE as in the Registers window: 1 or 2 */
#endif

#endif
