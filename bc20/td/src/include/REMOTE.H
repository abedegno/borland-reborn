/* REMOTE.H: the program on another machine: the serial link (SERIAL.C) and the talk with TDREMOTE or WREMOTE (REMOTE.C) */
#ifndef REMOTE_H
#define REMOTE_H

#include "TD.H"
#include "GETINFO.H"

/* ---- the link to TDREMOTE (SERIAL.C). A packet goes over the line as its length and that many bytes */
struct packet {
	unsigned char length;		/* of data */
	char data[129];
};
#ifdef TD286
#define send		toSend		/* match: the linker's name; see EXPR.H */
#endif
extern struct packet send, reply;
extern char linkOpen;
#ifdef BC30
void far netError(char result);		/* ends the debugger when NetBIOS's return code is an error */
#endif
int far pascal openLink(int port, int speed);
void far closeLink(void);
int far havePacket(void);
void far transmitWholePacket(void);
void far waitReplyInOneSecond(void);
void far waitForReply(void);
void far pascal setHandler(void (far *f)(void));
void far doWithoutWaiting(void);
#ifdef BC30
extern char netOpen;			/* there is a session over the network */
void far openNetwork(void);		/* REMOTE.C: for REMOTE_NETWORK, waits until the other machine answers */
#endif

/* ---- the protocol: that of ../tdrf/src/include/REMOTE.H and ../tdremote/src/include/TDREMOTE.H, and for Windows of
   ../wremote/src/include/WREMOTE.H. The first byte of a request says what is wanted */
#define R_HELLO		0x41		/* only in the answer to an empty packet, which asks who is there */
#define R_RECEIVEFILE	0x42		/* its time, name: packets with the file follow */
#define R_FILETIME	0x43
#define R_RUN		0x44		/* goes on with the program */
#define R_STOP		0x45		/* while the program runs: stop it. WREMOTE does not know it */
#define R_READMEMORY	0x46
#define R_WRITEMEMORY	0x47
#define R_READPORT	0x48
#define R_WRITEPORT	0x49
#define R_READREGS	0x4A
#define R_WRITEREGS	0x4B
#define R_READFPU	0x4C
#define R_WRITEFPU	0x4D
#define R_LOAD		0x4E		/* name, arguments: loads a program */
#define R_NEWPROGRAM	0x4F		/* makes an empty program */
#define R_ENDPROGRAM	0x50
#define R_FILLMEMORY	0x51
#define R_MOVEMEMORY	0x52
#define R_MEMORYINFO	0x53
#define R_OVERLAYHOOK	0x54
#define R_QUIT		0x55
#define R_RESIDENT	0x66		/* only TDREMOTE has it: stay in memory, with the program */
/* only WREMOTE has these */
#define R_TRANSLATE	0x68		/* handle, local: the address of its memory */
#define R_WINDOWPROC	0x69		/* window: the address of its procedure */
#define R_LIST		0x6A		/* LIST_...: a packet for each line of text */
#define R_SELECT	0x6B
#define R_SELECTOR	0x6C		/* number of a segment, module: its selector */
#define R_MODULENAME	0x6D		/* name: the module's handle */
#define R_MODULE	0x6E		/* module: see usersOfModule() */
#define R_PROCADDRESS	0x6F		/* module, number */
#define R_DESCRIPTOR	0x70		/* selector: its access rights and its limit. This and the next are from Borland C++ 3.0 on */
#define R_OEM_TABLE	0x71		/* 1 or 2: half of a table of 256 bytes: what AnsiToOem() makes of each character, */
#define R_ANSI_TABLE	0x72		/* OemToAnsi(), */
#define R_CAPITAL_TABLE	0x73		/* AnsiUpper() */
#define R_SMALL_TABLE	0x74		/* and AnsiLower() (all inferred from their use) */
#define R_COMPARE	0x75		/* two texts, each in COMPARED bytes: which comes first, as strcmp() tells it */
#define COMPARED	13
#define R_ENHANCED	0x76		/* 1 when Windows runs in 386 enhanced mode */

#ifdef PROFILER				/* only TFREMOTE has these */
#define R_TIMER		0x61		/* ticks in a second, MODE_ */
#define R_HOOK		0x62		/* number of an interrupt: time its calls */
#define R_UNHOOK	0x63
#endif

#define LIST_GLOBAL	0
#define LIST_LOCAL	1
#define LIST_MODULES	2

/* what WREMOTE tells besides the reasons for a stop that PROGRAM.H has (PS_) */
#define PS_MODULE	0x17		/* a library was loaded, and is to stop at its start */
#define TELL_MESSAGE	0x18		/* the text of OutputDebugString() */
#define TELL_QUESTION	0x19		/* Windows wants a key */
#define TELL_START	0x1A		/* the program is loaded: is it to stop in its start-up code? */
#define TELL_LOADED	0x1B		/* a module is loaded: its name */
#define TELL_UNLOADED	0x1C
#define TELL_END	0x1D		/* WINDEBUG.DLL is let go of */

/* ---- REMOTE.C. Those with the marks (n) are in remoteTarget, the table that target points to while the program is
   on the other machine */
extern unsigned char remoteCpu;		/* cpuType of the other machine */
extern char stoppedBySysreq;		/* Ctrl-Alt-SysReq has stopped the Windows program */
#ifdef TD286
#define remoteHasFpu	hasFpuThere		/* match: the linker's name; see EXPR.H */
#endif
extern char remoteHasFpu;		/* the other machine has an 8087 or an emulator */
extern address programStart;		/* where the program stood when it was loaded */

void far awaitHello(void);				/* waits until TDREMOTE answers, and fills remoteCpu */
void far pascal commandRemote(char command);		/* sends a request without arguments */
char far pascal getByteFromRemote(address *from);	/* (9) */
void far pascal writeRemoteByteTo(address *to, char c);	/* (10) */
void far readRemoteState(void);				/* fetches the registers, also those of the 8087 */
long far pascal remoteStampOfFile(char *path);		/* the time of the other machine's copy of a file; 0: none */
int far pascal upload(char *path);			/* sends a file; 0 when that fails */
int far pascal loadProgramRemote(char *path, char *arguments, unsigned *psp);	/* LOAD_, or a number of DOS */
void far sendProgramState(void);			/* sends them */
void far killRemoteProgram(void);			/* (4) */
void far emptyRemoteProgram(void);			/* has the other side make an empty program */
void far runRemote(void);
void far remoteStop(void);
void far outputRemoteByte(int port, unsigned char value);	/* (1) */
int far inPortByte(int port);				/* (0) */
void far outRemotePortInt(int port, int value);		/* (3) */
int far readRemotePort(int port);			/* (2) */
void far pascal fillRemote(address to, char c, int n);	/* (11) */
void far pascal remoteMoveBytes(address to, address from, int n);	/* (12) */
int far pascal sendRemoteBytes(int file, address to, long n);	/* (13): 1, or -1 when the file does not have as much */
int far pascal copyToDisk(int file, address from, long n);	/* (14): 1, or -1 when the disk is full */
void far breakSession(void);				/* the other side goes back to waiting */
void far pascal reportOverlays(void far *hook);		/* (7): has the overlay manager at HOOK report what it does */
void far makeResidentRemote(void);
#ifdef PROFILER
void far askTicks(int rate);				/* sets the timer there: so many ticks a second */
void far countInterruptCalls(int number);		/* times the calls of an interrupt there */
void far finishCounting(int number);			/* no longer */
#endif
void far * far blockOfHandle(int handle, int isLocal);	/* what a handle of memory points to */
void far procedureOfWindow(int window, address *to);
void far procedureThere(int module, int number, address *to);	/* an exported function */
void far getLines(int what, int handle, void (far *visit)(char *line));	/* LIST_ */
void far answerChoice(char key);			/* for TELL_QUESTION */
int far moduleSegment(int number, int module);		/* the selector of a segment, or 0 */
#if defined(BC30) && !defined(TD286)
void far describeSelector(unsigned selector, unsigned *rights, unsigned *limit);	/* RIGHTS as LAR gives them; 0: not valid */
#endif
int far dllFromPath(char *path);			/* the handle of a module, or 0 */
void far tellStop(void);				/* these four deal with the TELL_ packets */
void far moduleArrived(void);
void far forgetLibrary(void);
void far toldThatEnd(void);
int far usersOfModule(int module);
int far whatArrived(void);				/* deals with the packet in reply, which programState is from: AR_ */
#define AR_GO_ON	0				/* tell the other side to go on */
#define AR_STOPPED	1				/* the program has stopped */
#define AR_ANSWERED	(-1)				/* nothing is to be done any more */
void far pascal readMemoryInfo(memoryInfo *to);
#if defined(BC30) && !defined(TD286)
int far enhancedMode(void);				/* does Windows run in 386 enhanced mode? */
#endif

#endif
