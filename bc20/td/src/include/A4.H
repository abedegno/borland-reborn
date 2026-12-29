/* A4.H: memory, DOS and small tools */

/* ---- the link to TDREMOTE (SERIAL.C). A packet goes over the line as its length and that many bytes */
struct packet {
	unsigned char length;		/* of data */
	char data[129];
};
extern struct packet send, reply;
/* The link to TDREMOTE is open: the program is on the other machine. symbols.tsv has this byte under a name
   that does not fit; without the next line the name linkOpen can take its place */
extern char linkOpen;
extern void interrupt (far *ownVectors[])();		/* the vectors while the debugger runs */
void far pascal setHandler(void (far *f)(void));
int far pascal openLink(int port, int speed);
void far closeLink(void);
int far received(void);
void far sendPacket(void);
void far waitReply(void);
void far waitSecond(void);
void far setNoWait(void);

void far fatal(char *format, ...);

/* ---- TD386 (A3.H has more) */
extern char monitorRuns;		/* the debugger runs under TD386 */
#define MONITOR		0xFF		/* its interrupt; the function is in BX */

/* ---- expanded memory (EMS.C). Pages have 16 KB */
struct emsHandle {
	int handle, pages;
};
extern int emsUsed, monitorMapsEms, firstEms, emsFound, savedEms, historyEms, symbolsEms;
extern unsigned emsSegment;
extern char emsDevice[];		/* EMSERROR.C */
extern char useEms;			/* the configuration allows it, and there is some */
extern char symbolPages, symbolsInEms;	/* for the symbol table: ovr086 */
extern char savedAreasInEms;		/* for what windows cover: seg012 */
extern int historyInEms;			/* ovr108 */
int far findEms(void);
int far emsPagesInUse(void);
void far startEms(void);
int far emsPagesFree(void);
int far pascal emsForSymbols(int pages);
int far pascal emsForSavedAreas(int pages);
int far pascal emsForHistory(int pages);
void far saveEmsMap(void);
void far restoreEmsMap(void);
void far pascal mapPage(int handle, unsigned page, char framePage, unsigned char pages);
void far pascal freeEms(int handle, int ofProgram);
void far freeSymbolsEms(void);
void far freeHistoryEms(void);
void far freeSavedAreasEms(void);
void far emsError(void);		/* EMSERROR.C: does not return */
void far forgetSymbolPage(void);	/* ovr086: no page of the symbol table is in the frame */

/* ---- tasks in the background (TASKS.C) */
void far startTasks(void);
int far newTask(void (far *run)(void), int stackSize);
void far endTask(int number);
void far nextTask(void);
void far pauseTask(void);
int far taskCount(void);
/* the overlay manager's part of it (seg002) */
int far pascal taskCreate(void (far *run)(void), void far *stack, int stackSize);
void far pascal taskSwitch(int number);
int far pascal taskRemove(int number);

/* ---- parts of names of files (FILENAME.C) */
int far pascal absolutePath(char *name);
int far pascal searchDirectories(char *name, char *found, int mode, int hereLast);
int far pascal readDirectory(char *to, char drive);
char far currentDriveName(void);
char * far pascal pathAndName(char *directory, char *name);
char * far pascal addExt(char *name, char *extension);
void far pascal cutExt(char *name);
void far pascal changeExt(char *name, char *extension);
int far pascal extensionIn(char *name);
int far pascal fileFound(char *name);
char * far pascal nameIn(char *path);
long far pascal bytesOfOpenFile(int file);
int far pascal isRoot(char *path);
void far pascal dropBackslash(char *path);
int far pascal canCreate(char *name);
extern char searchDirectory[];		/* where searchDirectories() looks after the current directory */

/* ---- characters, DOS services and other small things (TOOLS.C) */
long far pascal fileTime(char *name);
void far pascal printable(char *to, char *from, int n);
void far restoreScreens(void);
void far cleanUp(void);
int far pascal isLetter(char c);
int far pascal isDigit(char c);
int far askYesOrNo(void);
int far askRetry(int ax);
int far keepRunning(void);
int far runShell(char *command);
void far useNumberedCalls(void);
void far dropNumberedCalls(void);
void far pascal setSearchDirectory(char *name);
void far freeLostMemory(void);
int far pascal isHexValue(char c);
int far pascal hexValue(char c);
int far upperCase(int c);
int far debugsWindows(void);
int far dllNumber(char *name);
void far rememberDlls(void);
void far forgetDlls(void);
int far isWindows(void);
int far isLoadedSegment(int segment);
int far mayLeaveWindows(void);
int far remoteConsole(int what);
extern unsigned char windowsProgram;		/* 2D3Dh */
extern char ctrlBreakHit;
extern char hasNumberedCalls;
extern char errorBoxRuns;

/* ---- the end of the program (RESIDENT.C) */
void far dropProgram(void);
void far goResident(void);
void far leave(void);
void far noFiles(void);
void far quit(int code);
extern char isResident;

/* ---- of other packages. A name with a number has no better one yet */
#ifndef B1_H				/* B1.H, which must come first, has the same */
typedef struct {
	char far *text;
	int help;
} message;
extern message far messages[];		/* seg348 */
#endif
extern message far errors[];		/* seg303 */
#define NOT_RESIDENT		86	/* errors: "Can't go resident until user program terminates" */
#define NO_WINDOWS_PROGRAM	33	/* messages: "You are not debugging a Windows program" */
#define SYSREQ_DANGER		34	/* "Ctrl-Alt-Sysreq interrupt, system crash possible, continue?" */
void far showMessage(message far *m, ...);	/* ovr170_019A */
int far askQuestion(message far *m, ...);	/* ovr171_006E: 1 for yes */
int far biosKey(int function);			/* seg023 */
void far failDosCall(int unused);		/* seg023 */
void far pascal readBlock(void *to, address *from, int n);	/* seg040 */
int far pascal wordAt(unsigned segment, unsigned offset);	/* seg022_002C: in the program's memory */
typedef void (far *segmentVisitor)(int segment, int number, int context);
void far forEachSegment(segmentVisitor visit, int context);	/* seg047_0506: segments of the Windows program */
char * far dllName(int n);			/* seg047_041C */
extern char hookKeyboard;			/* A3.H */
extern char programShown;			/* B1.H */
extern char scratch[];
extern unsigned ownPsp;				/* 9CDAh: the debugger's */
extern unsigned programPsp;			/* 9CF6h: of the program that was loaded */
extern unsigned currentPsp;			/* 9A28h: DOS's, while the program runs */
extern unsigned programCs;			/* 9A12h */
extern char stoppedBySysreq;			/* 9DB3h, inferred: comes with the packet that says why the program stopped */
#define MONITOR_SHELL	0x1F
#define MONITOR_RESIDENT 0x31
void interrupt numberedCall(void);			/* seg001_02CA, in the start-up module */
void far freeScreens(void);
void far dropPalettes(void);
void far restoreStartVectors(void);
void far forgetSymbols(void);			/* ovr089_1F13 */
void far forgetLastFound(void);
void far unloadProgram(void);			/* lets the program end, and forgets it */
void far closeFiles(void);
void far closeLog(void);			/* ovr069_0074 */
void far restoreEmulatorVectors(void);
void far closeDriver(void);			/* closes the driver TDHDEBUG */
void far closeKeyLog(void);
void far breakSession(void);			/* ovr162_0761 */
void far seg019_0A3F(void);
void far clearOwnScreen(void);
void far showState(void);
void far showStartScreen(void);
void far allowNmi(void);
void far pascal __OvrExit(void);		/* seg002_019C: the overlay manager ends */
void far reportLog(char *format, ...);		/* ovr069_048A */
void far showNewestLine(void);
struct window * far pascal buildWindow(rectangle *frame, struct windowType *type);	/* ovr106_02DB */
void far redrawOrShow(void);			/* seg020_1918 */
void far breakpointsMoved(int segment, int number, int context);
void far messageBreaksMoved(int segment, int number, int context);

/* ---- of other packages, for RESIDENT.C */
extern char programState;		/* 9D10h */
extern char programIsResident;		/* 5C48h */
extern char useRemote;			/* 2D37h: option -r */
extern unsigned debugDriver;		/* 5DC0h: a segment, from ovr085 */
extern char inDebugger;			/* 5DBEh, inferred */
typedef struct {
	void (far *unknown0[4])(void);
	void (far *endProgram)(void);
} targetRoutines;			/* one table for a program here, one for a remote one */
extern targetRoutines *target;		/* 41Ch */
void _exit(int code);
void far plantBreakpoints(void);
void far pascal setState(char state);	/* which line of hints to show */
void far makeResidentRemote(void);			/* ovr162_076D */
void far waitForRemote(void);			/* waits for the remote program to stop */
void far giveScreen(void);
void far useProgramVectors(void);
void far activateHardwareBreaks(void);
void far suspendFiles(void);
int far playsBack(void);
void far pascal setPsp(unsigned psp);		/* seg039_00B1 */

/* ---- the library's, and seg023, for FILENAME.C */
char *strchr(char *s, int c);
char *strrchr(char *s, int c);
int far pascal farStrlen(char far *s);
void far pascal farMemmove(void far *to, void far *from, unsigned n);
