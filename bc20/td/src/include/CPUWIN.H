/* CPUWIN.H: the CPU window and the Registers window (CPUWIN.C), the Dump window (DUMPWIN.C), its commands
   for blocks of memory and for ports (DUMPCMDS.C), and what these windows do when the program has changed (REDRAW.C) */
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
} memoryPane;

/* ---- what a CPU window keeps. The Dump and the Registers window have the same, and use a part of it */
#define MOST_LINES	40		/* instructions that the lengths are kept of */
#define KEPT_PLACES	5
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
#define CPU(w)		((cpuData *)(w)->data)
#define MIX_NO		0		/* only instructions: source lines where there is no name */
#define MIX_YES		1		/* the lines of the source, too */
#define MIX_BOTH	2		/* the line of the source instead of the instruction */

/* ---- REDRAW.C */
int far redrawIfDump(window *w);

/* ---- DUMPWIN.C */
int far pascal placeOfDump(window *w, address *to);
void far dumpFollowsDs(window *w);
void far openRegisters(void);
void far dumpSelected(window *w);				/* what W shows, in the Dump window */
void far openAnotherDump(window *w);			/* the same in another one */

/* ---- DUMPCMDS.C: commands of the local menus. They give 1 when something was changed */
int far readBytePort(void);
int far sendPortWord(void);
int far sendPortByte(void);
int far fillMemoryBlock(window *w);
int far loadBlock(window *w);
int far clearBlock(window *w);
int far moveMemoryBlock(window *w);
int far storeToFile(window *w);
int far inWord(void);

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
void far showLineOfProgram(window *w);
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
int far pascal howCpuMixes(window *w);	/* MIX_ */
void far arrangeDumpPane(window *w);
int far pascal makeDumpWindow(address *data, place *size, char another);	/* ANOTHER: also when there is one */
void far pascal dumpAddressAsText(window *w, char *to);
void far divideRegistersPanes(window *w);
int far pascal openRegistersAlone(place *size);	/* the Registers window */
int far alter32Bits(void);
char * far registersSetting(void);
void far set32BitRegisters(void);
int far longRegistersOf(window *w);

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
void far dropCodeLines(cpuData *d);
void far arrangeCpuPanes(window *w);
void far stepStackPaneBy(window *w, int *lines);
void far putAddressInHex(char *to, address *at);
void far prepareStackWord(char *to, int line, window *w);
int far countBytesBefore(window *w, int n);
void far codeLine(char *to, unsigned line, window *w);
void far pascal writeCodePlace(address *at, char *to, int size, int both);
void far scrollCodePaneBy(window *w, int *lines);
int far findColourOfLine(window *w, int line);
void far scrollThroughDump(window *w, int *lines);
void far prepareDumpLineText(char *to, int line, window *w);
int far countRegisters(cpuData *d);
char * far formatRegister(int n, cpuData *d);
int far countFlagsShown(void);
char * far flagText(int n);
void far cpuRegistersAreChanged(void);
void far showStackAtPointer(window *w, unsigned sp);
void far showDataPaneAgain(window *w);
void far prepareLineTexts(window *w, memoryPane *p, int first, int count);
int far trackMemoryBars(window *w, memoryPane *p, int what);
void far redrawLinesOfMemory(window *w, memoryPane *p, int what);
int far obeyMemoryPaneKey(window *w, memoryPane *p, unsigned key);
void far pascal drawCodePaneAgain(window *w);
void far goToCode(window *w, address *at, char how);
int far pascal showCodeAt(window *w, address *at);
void far pascal titleCpu(window *w);
int far pascal displayProgramInCpu(window *w);	/* this CPU window goes to the program */
void far refreshWholeCpu(window *w);
int far goToOffset(window *w);
void far redrawCpu(void);
void far redrawDumps(void);

#define CPU_CODE	1

#endif
