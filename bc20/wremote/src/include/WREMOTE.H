/* WREMOTE.H: what the files of WREMOTE share. The protocol is that of TDRF and TDREMOTE
   (../../../tdrf/src/include/REMOTE.H), with requests of its own */

#define MAXDATA		129	/* a command and 128 bytes */

/* a packet: its length goes over the line first, and is answered with one byte, then the data */
struct packet {
	unsigned char length;		/* of data */
	char data[MAXDATA];
};

/* What follows the command, which is the first byte of data. A program that the other side has not
   loaded has no registers but these: the fields are those of TDREMOTE, with room for 32 bits */
struct regs {
	int ax, axHigh, bx, bxHigh, cx, cxHigh, dx, dxHigh;
	int sp, spHigh, bp, bpHigh, si, siHigh, di, diHigh;
	int flags, ip, cs, ds, ss, es, fs, gs;
};

/* the numeric processor, as FSAVE writes it */
struct fpuReg {
	int mantissa[4];
	int exponent;
};
struct fpu {
	int control;
	struct {
		unsigned flags : 11;
		unsigned top : 3;
		unsigned rest : 2;
	} status;
	int tag;
	int pointers[4];			/* to the last instruction and its operand */
	struct fpuReg regs[8];
};

/* requests, the first byte of data */
#define R_HELLO		0x41
#define R_RECEIVEFILE	0x42	/* its time, name: packets with the file follow */
#define R_FILETIME	0x43
#define R_RUN		0x44
#define R_READMEMORY	0x46
#define R_WRITEMEMORY	0x47
#define R_READPORT	0x48
#define R_WRITEPORT	0x49
#define R_READREGS	0x4A
#define R_WRITEREGS	0x4B
#define R_READFPU	0x4C
#define R_WRITEFPU	0x4D
#define R_LOAD		0x4E	/* name, arguments */
#define R_NEWPROGRAM	0x4F	/* does nothing here */
#define R_ENDPROGRAM	0x50
#define R_FILLMEMORY	0x51
#define R_MOVEMEMORY	0x52
#define R_MEMORYINFO	0x53
#define R_QUIT		0x55
#define R_ISDIR		0x56	/* path: 1 a directory, 0 not, -1 no such drive */
#define R_SENDFILE	0x57
#define R_MKDIR		0x58
#define R_RMDIR		0x59
#define R_DELETE	0x5A
#define R_RENAME	0x5B	/* the old name; then the new one in a second packet */
#define R_DIR		0x5C	/* pattern: an answer for each file, then the free space */
#define R_CHDIR		0x5D
#define R_GETCWD	0x5E
#define R_FINDFIRST	0x5F
#define R_FINDNEXT	0x60
/* only WREMOTE has these */
#define R_TRANSLATE	0x68	/* handle, local: the address of its memory */
#define R_WINDOWPROC	0x69	/* window: the address of its procedure */
#define R_LIST		0x6A	/* LIST_...: a packet for each line of text */
#define R_SELECT	0x6B	/* a byte for WINDEBUG.DLL's function 101; what it means is not known */
#define R_SELECTOR	0x6C	/* number of a segment, module: its selector */
#define R_MODULENAME	0x6D	/* name: the module's handle */
#define R_MODULE	0x6E	/* the same with a handle */
#define R_PROCADDRESS	0x6F	/* module, number */

#define LIST_GLOBAL	0
#define LIST_LOCAL	1
#define LIST_MODULES	2

/* why the program has stopped: the reply to R_RUN */
#define STOP_STEP	2
#define STOP_BREAKPOINT	3
#define STOP_END	4
#define STOP_REMOTE	10
#define STOP_FAULT	0x10
#define STOP_MODULE	0x17	/* a module was loaded */
#define STOP_MESSAGE	0x18	/* OutputDebugString() */
#define STOP_QUESTION	0x19
/* and what the other side is told without asking */
#define TELL_START	0x1A	/* the program is loaded */
#define TELL_LOADED	0x1B	/* a module is loaded: its name */
#define TELL_UNLOADED	0x1C
#define TELL_END	0x1D	/* WINDEBUG.DLL is let go of */

#define NO_PROCESS	(-1)

/* WREMOTE.C */
extern char breakCount;
void message(char *format, ...);
void clockOn(void);
void clockOff(void);

/* DEBUG.C: the debugged program, through WINDEBUG.DLL */
extern char stopRequested;
extern int stopSegment, offsetOfStop;	/* where the program stopped, for STOP_FAULT; the text of STOP_MESSAGE */
int loadProgram(char *name, char *arguments, int (*notify)(int what));
void endProgram(void);
int runProgram(void);
void select(int what);
unsigned selectorOf(int number, unsigned module);
void setRegs(struct regs *r);
void getRegs(struct regs *r);
void readMemory(unsigned segment, unsigned offset, char *buffer, int length);
void writeMemory(unsigned segment, unsigned offset, char *buffer, int length);
void listGlobal(int handle, void (*output)(char *line));
void listLocal(void (*output)(char *line));
void listModules(void (*output)(char *line));
long translate(int handle, int local);

/* SERIAL.C */
extern struct packet request, reply;
int openLink(unsigned speed, int port);
void closeLink(void);
void flushLink(void);
void sendPacket(void);
void setHandler(void (*handler)(void));
void poll(void);
int received(void);
void waitPacket(void);

/* COMMANDS.C */
extern struct fpu fpuRegs;
int dispatch(void);
int tellStart(unsigned module);
int tellLoaded();	/* name, module, whether the program itself is loaded. match: no prototype */
void tellUnloaded(unsigned module);
void tellEnd(void);

/* KEYBOARD.C */
int detectCpu(void);
void hookKeyboard(void);
void keyboardOn(void);
void keyboardOff(void);
void unhookKeyboard(void);
int keyboard(int command);
