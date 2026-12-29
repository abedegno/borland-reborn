/* D4.H: package D4: the CPU window and the Registers window (CPUWIN.C, ovr122 and ovr123), the Dump window (DUMPWIN.C,
   ovr099), its commands for blocks of memory and for ports (DUMPCMDS.C, ovr098), and what the CPU window and the Dump
   windows do when the program has changed (REDRAW.C, ovr100). It reads the headers of the other packages itself */
#ifndef D4_H
#define D4_H

#include "B2.H"
#include "B3.H"
#include "E1.H"
#include "A2.H"
#include "A3.H"
#include "A4.H"
#include "C1.H"
#include "C2.H"
#include "C3.H"
#include "E8.H"
#include "D7.H"
#include "D6.H"
#include "F2.H"

/* ---- the table that target points to: one for a program in this machine, one for a program on the other one. A4.H and
   C3.H know other parts of it */
typedef struct {
	unsigned char (far *readPortByte)(int port);
	void (far *writePortByte)(int port, char value);
	int (far *readPortWord)(int port);
	void (far *writePortWord)(int port, int value);
	void (far *unknown10[7])(void);
	void (far pascal *fillMemory)(address to, char c, int n);
	void (far pascal *moveMemory)(address to, address from, int n);
	int (far pascal *loadMemory)(int file, address to, long n);	/* 1, or -1 when the file does not have as much */
	int (far pascal *storeMemory)(int file, address from, long n);	/* 1, or -1 when the disk is full */
} targetMemory;
#define memoryRoutines	((targetMemory *)target)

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

/* ---- REDRAW.C (ovr100); redrawCpu() and redrawDumps() are in B5.H */
int far redrawIfDump(window *w);

/* ---- DUMPWIN.C (ovr099) */
int far pascal placeOfDump(window *w, address *to);	/* 0000 */
void far dumpFollowsDs(window *w);			/* 0022 */
void far openRegisters(void);				/* 0050 */
void far dumpSelected(window *w);				/* 009D: what W shows, in the Dump window */
void far openAnotherDump(window *w);			/* 00AE: the same in another one */

/* ---- DUMPCMDS.C (ovr098): commands of the local menus. They give 1 when something was changed */
int far readBytePort(void);				/* 05B4 */
int far sendPortWord(void);				/* 063C */
int far sendPortByte(void);				/* 05E0 */
int far fillMemoryBlock(window *w);				/* 01BC */
int far loadBlock(window *w);				/* 0343 */
int far clearBlock(window *w);				/* 016D */
int far moveMemoryBlock(window *w);				/* 0247 */
int far storeToFile(window *w);				/* 0407 */
int far inWord(void);				/* 060E */

/* ---- CPUWIN.C (ovr122) */
int far alterSelectedFlag(window *w);	/* 0000 */
void far useByteFormat(void);	/* 0058 */
void far showWords(void);	/* 0065 */
void far putLongs(void);	/* 0073 */
void far putComp(void);	/* 0081 */
void far showAsFloat(void);	/* 008F */
void far putReals(void);	/* 009D */
void far putAsDoubles(void);	/* 00AB */
void far showDataAsExtended(void);	/* 00B9 */
void far stackOrigin(window *w);	/* 01E2 */
void far askForStackAddress(window *w);	/* 020A */
void far findStackPointedAt(window *w);	/* 02A2 */
void far moveToPreviousStack(window *w);	/* 02DB */
void far modifyStackItem(window *w);	/* 030C */
void far chooseDataFrom(window *w);	/* 0428 */
int far locateBytesInDump(window *w);	/* 051A */
void far nextInData(window *w);	/* 058F */
void far changeDump(window *w);	/* 05C7 */
int far takeSegmentBase(window *w);	/* 06E7 */
int far showFarPointerToData(window *w);	/* 06F9 */
int far goToOffset(window *w);	/* 070B */
int far jumpToNearTarget(window *w);	/* 07DB */
int far jumpToFarTarget(window *w);	/* 07EC */
void far oldDataShown(window *w);	/* 07FE */
int far pascal instructionAddress(window *w, address *to);	/* 084A: of the selected line of the code pane; 0 when that is not the current pane */
int far searchCode(window *w);	/* 0888 */
void far assembleOneLine(window *w);	/* 0979 */
void far cpuToOrigin(window *w);	/* 0A7F */
void far showLineOfProgram(window *w);	/* 0A99 */
void far requestCode(window *w);	/* 0B53 */
void far moveToPreviousCode(window *w);	/* 0BB1 */
void far continueHere(window *w);	/* 0BE4 */
void far followToTargetOfJump(window *w);	/* 0C30 */
void far callerInCode(window *w);	/* 0C65 */
int far alterMix(void);	/* 0C99 */
char * far mixingSetting(void);	/* 0CFB */
int far showSourceOfCode(window *w);	/* 0D14 */
void far incrementRegister(window *w);	/* 0E12 */
void far reduceRegisterByOne(window *w);	/* 0E24 */
void far clearARegister(window *w);	/* 0E36 */
int far changeInRegister(window *w);	/* 0E47 */
void far revealCpuWindow(void);	/* 0EC1: opens it when there is none; it goes to the program */
int far pascal makeCpuWindow(address *code, address *data, unsigned sp, int pane, place *size, int mixed);	/* 0FC9: PANE is the one that becomes current; MIXED: MIX_. SIZE 0: the usual one */
int far pascal howCpuMixes(window *w);	/* 11FC: MIX_ */
void far arrangeDumpPane(window *w);	/* 1210 */
int far pascal makeDumpWindow(address *data, place *size, char another);	/* 1235: ANOTHER: also when there is one */
void far pascal dumpAddressAsText(window *w, char *to);	/* 1302 */
void far divideRegistersPanes(window *w);	/* 1358 */
int far pascal openRegistersAlone(place *size);	/* 138B: the Registers window */
int far alter32Bits(void);	/* 1491 */
char * far registersSetting(void);	/* 14EE */
void far set32BitRegisters(void);	/* 1507 */
int far longRegistersOf(window *w);	/* 1548 */

/* ---- CPUWIN.C (ovr123) */
int far pascal dataHalves(window *w, char display);	/* 0000 */
void far showRegisters(window *w, int what);	/* 0025 */
int far memoryChanged(memoryPane *p, int size);	/* 004B */
void far showProgramCode(window *w, int what);	/* 00B3 */
void far showDumpInPane(window *w, int what);	/* 0112 */
void far showStackRows(window *w, int what);	/* 018C */
void far showFlagsOfCpu(window *w, int what);	/* 01DA */
int far pressedInRegisters(window *w, int key);	/* 0201 */
int far codePaneTakesKey(window *w, int key);	/* 021C */
int far keyDump(window *w, int key);	/* 023C */
int far stackGetsKey(window *w, int key);	/* 025B */
int far flagsTakesKey(window *w, int key);	/* 027B */
int far scrollRegisterList(window *w, int what);	/* 02B0 */
int far selectInCode(window *w, int what);	/* 02E7 */
int far placeDataCursor(window *w, int what);	/* 0307 */
int far selectInStack(window *w, int what);	/* 0326 */
int far flagsPaneSelected(window *w, int what);	/* 0346 */
void far disposeCpuPanes(window *w);	/* 039C */
void far dropCpuTexts(void);	/* 03E2 */
void far dropCodeLines(cpuData *d);	/* 0401 */
void far arrangeCpuPanes(window *w);	/* 0455 */
void far stepStackPaneBy(window *w, int *lines);	/* 053F */
void far putAddressInHex(char *to, address *at);	/* 0558 */
void far prepareStackWord(char *to, int line, window *w);	/* 0601 */
int far countBytesBefore(window *w, int n);	/* 0691 */
void far codeLine(char *to, unsigned line, window *w);	/* 06BE */
void far pascal writeCodePlace(address *at, char *to, int size, int both);	/* 094F */
void far scrollCodePaneBy(window *w, int *lines);	/* 0A11 */
int far findColourOfLine(window *w, int line);	/* 0BFB */
void far scrollThroughDump(window *w, int *lines);	/* 0C5B */
void far prepareDumpLineText(char *to, int line, window *w);	/* 0C94 */
int far countRegisters(cpuData *d);	/* 0EAA */
char * far formatRegister(int n, cpuData *d);	/* 0EC3 */
int far countFlagsShown(void);	/* 0F48 */
char * far flagText(int n);	/* 0F50 */
void far cpuRegistersAreChanged(void);	/* 0FF1 */
void far showStackAtPointer(window *w, unsigned sp);	/* 1022 */
void far showDataPaneAgain(window *w);	/* 1083 */
void far prepareLineTexts(window *w, memoryPane *p, int first, int count);	/* 10AC */
int far trackMemoryBars(window *w, memoryPane *p, int what);	/* 156D */
void far redrawLinesOfMemory(window *w, memoryPane *p, int what);	/* 17E6 */
int far obeyMemoryPaneKey(window *w, memoryPane *p, unsigned key);	/* 1A8B */
void far pascal drawCodePaneAgain(window *w);	/* 1BF4 */
void far goToCode(window *w, address *at, char how);	/* 1C1E */
int far pascal showCodeAt(window *w, address *at);	/* 1D83 */
void far pascal titleCpu(window *w);	/* 1DB8 */
int far pascal displayProgramInCpu(window *w);	/* 1E1B: this CPU window goes to the program */
void far refreshWholeCpu(window *w);	/* 1E8C */

/* ---- other packages */
void far takeScreenBack(void);
int far pascal askBytes(char **to, message far *title, list **history);	/* asks for bytes, and gives how many; *TO is a new
							   block with them */
/* these two are in D3.H, which has another askWhereTo() than C1.H */
int far pascal moveByKey(int key, char *column, char *row, long *line, int page, int across);
void far pascal sourceLine(sourcePlace *place, char *to, int room);
int far pascal assemble(address *at, char *text, int *error);	/* ovr091_131F: gives the number of bytes, or 0 and ERROR */
extern char assembledBytes[];				/* 87E2h: the last instruction that it made */
extern char *logPlaceTexts[];				/* 5AA0h: "No", "Yes", "Both" */
extern unsigned char lineArrow;				/* 09DCh: marks the line where the program stands */
int abs(int n);
int open(char *name, int access, ...);
int close(int file);
#endif
