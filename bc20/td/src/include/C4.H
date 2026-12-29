/* C4.H: package C4: the link to TDREMOTE or WREMOTE on the other machine (REMOTE.C, ovr162), and the window of Windows
   messages (MSGWIN.C, ovr187, and MSGNAMES.C, ovr188). Include it after TD.H, E1.H, A4.H and C3.H; C2.H is needed for the
   messages */
#ifndef C4_H
#define C4_H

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

#define LIST_GLOBAL	0
#define LIST_LOCAL	1
#define LIST_MODULES	2

/* what WREMOTE tells besides the reasons for a stop that C1.H has (PS_) */
#define PS_MODULE	0x17		/* a library was loaded, and is to stop at its start */
#define TELL_MESSAGE	0x18		/* the text of OutputDebugString() */
#define TELL_QUESTION	0x19		/* Windows wants a key */
#define TELL_START	0x1A		/* the program is loaded: is it to stop in its start-up code? */
#define TELL_LOADED	0x1B		/* a module is loaded: its name */
#define TELL_UNLOADED	0x1C
#define TELL_END	0x1D		/* WINDEBUG.DLL is let go of */

#ifdef routines				/* C3.H has been read, with all that it needs */
/* ---- REMOTE.C (ovr162). Those with the marks (n) are in remoteTarget, the table that target points to while the program is
   on the other machine */
extern address programStart;		/* 9DAEh: where the program stood when it was loaded */
extern unsigned char remoteCpu;		/* 9DB2h: cpuType of the other machine */
extern char stoppedBySysreq;		/* 9DB3h: Ctrl-Alt-SysReq has stopped the Windows program */
extern char remoteHasFpu;		/* 9DB4h: the other machine has an 8087 or an emulator */

void far pascal commandRemote(char command);		/* sends a request without arguments */
void far awaitHello(void);				/* waits until TDREMOTE answers, and fills remoteCpu */
char far pascal getByteFromRemote(address *from);	/* (9) */
void far pascal writeRemoteByteTo(address *to, char c);	/* (10) */
void far readRemoteState(void);				/* fetches the registers, also those of the 8087 */
void far sendProgramState(void);			/* sends them */
long far pascal remoteStampOfFile(char *path);		/* the time of the other machine's copy of a file; 0: none */
void far killRemoteProgram(void);			/* (4) */
void far emptyRemoteProgram(void);			/* has the other side make an empty program */
int far pascal upload(char *path);			/* sends a file; 0 when that fails */
int far pascal loadProgramRemote(char *path, char *arguments, unsigned *psp);	/* LOAD_, or a number of DOS */
void far pascal reportOverlays(void far *hook);		/* (7): has the overlay manager at HOOK report what it does */
void far runRemote(void);
void far remoteStop(void);
void far outRemotePortInt(int port, int value);		/* (3) */
void far outputRemoteByte(int port, unsigned char value);	/* (1) */
int far readRemotePort(int port);			/* (2) */
int far inPortByte(int port);				/* (0) */
void far pascal fillRemote(address to, char c, int n);	/* (11) */
void far pascal remoteMoveBytes(address to, address from, int n);	/* (12) */
void far pascal readMemoryInfo(memoryInfo *to);
int far pascal sendRemoteBytes(int file, address to, long n);	/* (13): 1, or -1 when the file does not have as much */
int far pascal copyToDisk(int file, address from, long n);	/* (14): 1, or -1 when the disk is full */
void far breakSession(void);				/* the other side goes back to waiting */
void far makeResidentRemote(void);
int far whatArrived(void);				/* deals with the packet in reply, which programState is from: AR_ */
#define AR_GO_ON	0				/* tell the other side to go on */
#define AR_STOPPED	1				/* the program has stopped */
#define AR_ANSWERED	(-1)				/* nothing is to be done any more */
void far * far blockOfHandle(int handle, int isLocal);	/* what a handle of memory points to */
void far procedureOfWindow(int window, address *to);
void far procedureThere(int module, int number, address *to);	/* an exported function */
void far getLines(char what, int handle, void (far *visit)(char *line));	/* LIST_ */
void far answerChoice(char key);			/* for TELL_QUESTION */
int far moduleSegment(int number, int module);		/* the selector of a segment, or 0 */
int far usersOfModule(int module);
int far dllFromPath(char *path);			/* the handle of a module, or 0 */
void far tellStop(void);				/* these four deal with the TELL_ packets */
void far moduleArrived(void);
void far forgetLibrary(void);
void far toldThatEnd(void);
#endif

/* ---- MSGNAMES.C (ovr188) */
#define MC_MOUSE	0		/* the classes of messages: messageChoice.class */
#define MC_WINDOW	1
#define MC_INPUT	2
#define MC_SYSTEM	3
#define MC_START	4		/* "Initialization" */
#define MC_CLIPBOARD	5
#define MC_DDE		6
#define MC_NON_CLIENT	7
#define MC_OTHER	8
int far isOfClass(int message, char class);
int far findNumberNamed(char far *name);
void far messageName(char far *to, int message);

#ifdef C2_H
/* ---- MSGWIN.C (ovr187): the window for the breakpoints of MSGBREAK.C */
int far openMessagesWindow(void);
int far pascal openMessagesWindowSized(place *size);	/* 0 when there is no memory. SIZE 0: the usual one */
int far useMessagesLog(window *w, int key);		/* a key for the pane of the log */
void far messageLine(char *to, messageRecord *m);	/* a line of the log */
int far forgetEveryTarget(window *w);			/* no window is watched any more. W: to draw it again, or 0 */
#endif

#endif
