/* opts: -ms -2 -WS -O -d -Fc */
/* DEBUG.C: the debugged program. WINDEBUG.DLL does the work: it has one entry, which gets a block that is
   like that of DosPtrace() in OS/2, with registers of 32 bits */
#include <windows.h>
#include <dos.h>
#include <string.h>
#include "WREMOTE.H"

struct selector {		/* a segment register */
	int value;
	int descriptor[5];
};
struct ptrace {
	long process;
	long thread;
	long command;		/* P_...; the reply to what has happened */
	long value;
	unsigned long offset;
	unsigned segment;
	long buffer;		/* a far pointer */
	long length;		/* of buffer */
	long index;
	long module;
	long eax, ebx, ecx, edx, esi, edi, ebp, esp, eip, eflags;
	struct selector cs, ds, es, fs, gs, ss;
};

/* commands */
#define P_READ		1
#define P_WRITE		4
#define P_GO		7
#define P_END		8
#define P_STEP		9
#define P_WAIT		10
#define P_SELECTOR	13	/* the selector of a segment of a module */
#define P_MODULENAME	16
#define P_LOAD		21
#define P_LIST		100	/* a line of a list for each call */
#define P_SELECT	101
#define P_TRANSLATE	102	/* the address of a handle's memory */

/* what has happened */
#define E_ERROR		-1
#define E_STEP		-3
#define E_BREAKPOINT	-4
#define E_END		-6
#define E_FAULT		-7
#define E_LIBRARY	-8
#define E_STOPPED	-11
#define E_MESSAGE	-101
#define E_QUESTION	-102
#define E_LOADED	-103
#define E_UNLOADED	-104

/* the kinds of lists of P_LIST */
#define L_GLOBAL	1
#define L_LOCAL		2
#define L_MODULES	5

#define TRAP		0x100	/* the flag for single steps */
#define USER_LEVEL	3	/* the bits of a selector that is a program's, not the system's */
#define LAST_BYTE	0xFFFF	/* of a segment: no word begins here */
#define STACKCOPY	64	/* words */

char debugDll[] = "windebug.dll";
char stopRequested = 0;
static struct ptrace ptrace = { 0 };
static int program = 0;		/* its module; NO_PROCESS while it is being loaded */
static char loaded = 0;		/* WINDEBUG.DLL */

/* match: the compiler puts these in the order of a sum over their names */
static int (FAR PASCAL *winDebugEntry)(struct ptrace far *);
static struct regs programRegs;
static int copyLength;
static char moduleText[80];
static struct regs spareRegs;
static int stackCopy[STACKCOPY];
static unsigned childTask;
static unsigned stackPointer;
static HANDLE library;

/* what LoadModule() wants */
struct loadParameters {
	int environment;
	char far *arguments;
	int far *show;
	void far *reserved;
} loadBlock;
int accessError;
int stopSegment, offsetOfStop;

/* the place in the task's segment where Windows 3.0 keeps the stack pointer of a task that waits */
unsigned far *far taskStack(unsigned task)
{
	unsigned far *p;

	if (GetVersion() == 3) {
		FP_SEG(p) = task;
		FP_OFF(p) = 0;
		return p + 1;
	}
	return NULL;
}

/* a path without its drive and directories */
static char *near pascal baseName(char *path)
{
	char *p;
	char *q;

	p = (p = strchr(path, ':')) == NULL ? path : p + 1;
	p = (q = strrchr(p, '\\')) == NULL ? p : q + 1;
	return p;
}

/* WINDEBUG.DLL's registers to programRegs */
void fetchRegs(void)
{
	unsigned far *p;

	programRegs.ax = ptrace.eax;
	programRegs.bx = ptrace.ebx;
	programRegs.cx = ptrace.ecx;
	programRegs.dx = ptrace.edx;
	programRegs.si = ptrace.esi;
	programRegs.di = ptrace.edi;
	programRegs.bp = ptrace.ebp;
	stackPointer = programRegs.sp = ptrace.esp;
	p = taskStack(ptrace.process);
	copyLength = stackPointer - *p;		/* bug: p is used before the test for NULL */
	if (p && copyLength < sizeof stackCopy)
		movedata(ptrace.ss.value, *p, _DS, (unsigned)stackCopy, copyLength);
	else
		stackPointer = 0;
	programRegs.ip = ptrace.eip;
	programRegs.flags = ptrace.eflags;
	programRegs.cs = ptrace.cs.value;
	programRegs.ds = ptrace.ds.value;
	programRegs.es = ptrace.es.value;
	programRegs.fs = ptrace.fs.value;
	programRegs.gs = ptrace.gs.value;
	programRegs.ss = ptrace.ss.value;
}

/* and back */
void storeRegs(void)
{
	ptrace.eax = (unsigned)programRegs.ax;
	ptrace.ebx = (unsigned)programRegs.bx;
	ptrace.ecx = (unsigned)programRegs.cx;
	ptrace.edx = (unsigned)programRegs.dx;
	ptrace.esi = (unsigned)programRegs.si;
	ptrace.edi = (unsigned)programRegs.di;
	ptrace.ebp = (unsigned)programRegs.bp;
	ptrace.esp = (unsigned)programRegs.sp;
	ptrace.eip = (unsigned)programRegs.ip;
	ptrace.eflags = (unsigned)programRegs.flags;
	ptrace.cs.value = programRegs.cs;
	ptrace.ds.value = programRegs.ds;
	ptrace.es.value = programRegs.es;
	ptrace.fs.value = programRegs.fs;
	ptrace.gs.value = programRegs.gs;
	ptrace.ss.value = programRegs.ss;
}

/* gives what WINDEBUG.DLL returns, or what has happened when that is 0 */
static int near pascal debug(int command)
{
	int result;

	if (program == 0)
		return -1;
	ptrace.command = command;
	result = loaded ? (*winDebugEntry)(&ptrace) : -1;
	if (result)
		return result;
	return ptrace.command;
}

/* not used */
void nothing2(void)
{
}

/* loads WINDEBUG.DLL, if it is not loaded yet; 0 after an error */
int loadDll(void)
{
	if (loaded == 0) {
		if ((library = LoadLibrary(debugDll)) >= 32) {
			winDebugEntry = GetProcAddress(library, "WinDebug");
			loaded++;
			if (winDebugEntry)
				return 1;
		}
		message("Can't load WINDEBUG.DLL");
		return 0;
	}
	return 1;
}

/* the selector of segment NUMBER of a module, or of the program itself when module is 0 */
unsigned selectorOf(int number, unsigned module)
{
	unsigned old;

	old = ptrace.module;
	ptrace.module = module ? module : program;
	ptrace.value = number;
	if (ptrace.process == 0 || debug(P_SELECTOR)) {
		ptrace.module = old;
		return 0;
	}
	ptrace.module = old;
	return ptrace.segment;
}

/* lets go of it, and tells the other side */
void freeDll(void)
{
	if (loaded) {
		tellEnd();
		FreeLibrary(library);
		loaded--;
	}
	stackPointer = 0;
}

/* R_SELECT; what it does in WINDEBUG.DLL is not known, but it can change the registers */
void select(int what)
{
	ptrace.value = what;
	debug(P_SELECT);
	fetchRegs();
}

/* tells the other side which module is loaded */
int moduleLoaded(void)
{
	return tellLoaded(moduleText, (unsigned)ptrace.module, program != NO_PROCESS ? 1 : 0);
}

/* Loads the program and runs it to its start. notify is asked at a message (0) and at a question (1).
   0: the program has ended already, 6: there is not enough memory, -1: another error, -2: the other
   side wants to go on from the first instruction, -3: there was no module with the program's name */
int loadProgram(char *name, char *arguments, int (*notify)(int what))
{
	int event;
	int i;

	endProgram();
	if (!loadDll())
		return -1;
	loadBlock.show = NULL;
	loadBlock.reserved = NULL;
	loadBlock.environment = 0;
	loadBlock.arguments = arguments;
	ptrace.offset = (unsigned)name;
	ptrace.segment = _DS;
	ptrace.buffer = (long)(void far *)&loadBlock;
	ptrace.index = -1L;
	program = NO_PROCESS;
	if (debug(P_LOAD)) {
		freeDll();
		return -1;
	}
	ptrace.process = 0;
	while ((event = debug(P_WAIT)) != 0 && event != E_ERROR) {
		switch (event) {
		case E_LIBRARY:
			ptrace.module = ptrace.value;
		case E_LOADED:
			ptrace.buffer = (long)(char far *)moduleText;
			ptrace.length = sizeof moduleText;
			debug(P_MODULENAME);
			if (stricmp(baseName(moduleText), baseName(name)) == 0) {
				program = ptrace.module;
				childTask = ptrace.process;
			}
			moduleLoaded();
			if (program != NO_PROCESS && tellStart(1)) {
				for (i = 0; i < 5; i++)
					debug(P_STEP);
				fetchRegs();
				return -2;
			}
			break;
		case E_UNLOADED:
			tellUnloaded(ptrace.module);
			break;
		case E_MESSAGE:
			stopSegment = ptrace.buffer;	/* bug: the segment should go here */
			offsetOfStop = ptrace.buffer;
			(*notify)(0);
			break;
		case E_QUESTION:
			select((*notify)(1));
			break;
		}
	}
	if (program == NO_PROCESS) {
		program = ptrace.module;
		childTask = ptrace.process;
		return -3;
	}
	fetchRegs();
	if (event == 0)
		return 0;
	freeDll();
	return ptrace.value == 0 ? 6 : -1;
}

/* goes on with the program until something has happened that the other side must know */
int goOn(int command)
{
	int event;

	for (;;) {
		event = debug(command);
		switch (event) {
		case E_STEP:
			return STOP_STEP;
		case E_BREAKPOINT:
			return STOP_BREAKPOINT;
		case E_END:
			if (childTask == ptrace.process) {
				fetchRegs();
				return STOP_END;
			}
			ptrace.module = (unsigned)program;
			break;
		case E_FAULT:
			stopSegment = ptrace.index;
			offsetOfStop = ptrace.value;
			return STOP_FAULT;
		case E_LIBRARY:
			ptrace.module = ptrace.value;
		case E_LOADED:
			ptrace.buffer = (long)(char far *)moduleText;
			ptrace.length = sizeof moduleText;
			debug(P_MODULENAME);
			moduleLoaded();
			return STOP_MODULE;
		case E_UNLOADED:
			tellUnloaded(ptrace.module);
			break;
		case E_MESSAGE:
			stopSegment = ptrace.buffer >> 16;
			offsetOfStop = ptrace.buffer;
			return STOP_MESSAGE;
		case E_QUESTION:
			return STOP_QUESTION;
		case E_STOPPED:
			stopRequested++;
			return STOP_REMOTE;
		default:
			stopSegment = event;
			offsetOfStop = ptrace.value;
			return STOP_FAULT;
		}
	}
}

/* goes on with the program until it stops; returns STOP_... */
int runProgram(void)
{
	int reason;
	unsigned far *p;
	int moved;
	unsigned old;
	unsigned *q;

	stopRequested = 0;
	/* Windows 3.0 has things on the stack below the program's. If the debugger has moved sp, they
	   move with it, and the first chain of pointers through them is changed */
	if (stackPointer != 0 && programRegs.sp != stackPointer) {
		p = taskStack(ptrace.process);
		moved = programRegs.sp - stackPointer;
		for (q = (unsigned *)stackCopy; q < (unsigned *)stackCopy + STACKCOPY; q++)
			if (*q >= *p && *q <= stackPointer) {
				do {
					old = *q;
					*q += moved;
					q = (unsigned *)((old & ~1) + (unsigned)stackCopy - *p);
				} while (old < stackPointer);
				break;
			}
		*p += moved;
		movedata(_DS, (unsigned)stackCopy, programRegs.ss, programRegs.sp - copyLength, copyLength);
	}
	storeRegs();
	reason = goOn(ptrace.eflags & TRAP ? P_STEP : P_GO);
	if (program)
		fetchRegs();
	return reason;
}

/* the registers for when the program goes on */
void setRegs(struct regs *r)
{
	programRegs = *r;
}

/* the registers of the program that has stopped */
void getRegs(struct regs *r)
{
	*r = programRegs;
}

/* Memory is read and written in words. A byte that is the last one of its segment is the high byte of
   the word before it. Programs have no selectors of ring 0 */
unsigned readByte(unsigned segment, unsigned offset)
{
	accessError = 0;
	if ((segment & USER_LEVEL) == 0) {
		accessError++;
		return 0;
	}
	ptrace.segment = segment;
	ptrace.offset = offset;
	if (debug(P_READ)) {
		if (offset == 0)
			accessError++;
		else {
			ptrace.offset = offset - 1;
			if (debug(P_READ))
				accessError++;
			else
				ptrace.value >>= 8;
		}
	}
	return ptrace.value & 0xFF;
}

/* a word of the program. accessError: it cannot be read */
int readWord(unsigned segment, unsigned offset)
{
	accessError = 0;
	if (offset == LAST_BYTE || (segment & USER_LEVEL) == 0) {
		accessError++;
		return 0;
	}
	ptrace.segment = segment;
	ptrace.offset = offset;
	if (debug(P_READ))
		accessError++;
	return ptrace.value;
}

/* length bytes of the program, in words as far as that goes. Stops at the first that cannot be read */
void readMemory(unsigned segment, unsigned offset, char *buffer, int length)
{
	int isWord;

	if (ptrace.process == 0) {
		accessError++;
		return;
	}
	while (length) {
		if (isWord = length > 1 ? 1 : 0)
			*((int *)buffer)++ = readWord(segment, offset);
		else
			*buffer++ = readByte(segment, offset);
		if (accessError) {
			if (isWord)
				*--((int *)buffer) = 0;
			else
				*--buffer = 0;
			return;
		}
		offset++;
		length--;
		if (isWord) {
			length--;
			offset++;
		}
	}
}

/* WINDEBUG.DLL writes only words, so the byte next to it is read first */
void writeByte(unsigned segment, unsigned offset, unsigned char value)
{
	accessError = 0;
	if ((segment & USER_LEVEL) == 0) {
		accessError++;
		return;
	}
	ptrace.value = value | readByte(segment, offset + 1) << 8;
	ptrace.segment = segment;
	ptrace.offset = offset;
	if (debug(P_WRITE)) {
		if (offset == 0) {
			accessError++;
			return;
		}
		/* bug: readByte() has set the offset already, so the word goes one byte too low */
		offset--;
		ptrace.value = value << 8 | readByte(segment, offset);
		ptrace.offset--;
		if (debug(P_WRITE))
			accessError++;
	}
}

/* accessError: it cannot be written */
void writeWord(unsigned segment, unsigned offset, int value)
{
	accessError = 0;
	if (offset == LAST_BYTE || (segment & USER_LEVEL) == 0) {
		accessError++;
		return;
	}
	ptrace.value = (unsigned)value;
	ptrace.segment = segment;
	ptrace.offset = offset;
	if (debug(P_WRITE))
		accessError++;
}

/* length bytes to the program, in words as far as that goes */
void writeMemory(unsigned segment, unsigned offset, char *buffer, int length)
{
	int isWord;

	if (ptrace.process == 0) {
		accessError++;
		return;
	}
	while (length) {
		if (isWord = length > 1 ? 1 : 0)
			writeWord(segment, offset, *((int *)buffer)++);
		else
			writeByte(segment, offset, *buffer++);
		if (accessError)
			return;
		offset++;
		length--;
		if (isWord) {
			length--;
			offset++;
		}
	}
}

/* ends the program and lets go of WINDEBUG.DLL */
void endProgram(void)
{
	if (program != 0 && program != NO_PROCESS) {
		debug(P_END);
		ptrace.process = 0;
		program = 0;
	}
	freeDll();
	stopRequested = 0;
}

/* gives the lines of a list, without their line ends, to output */
void list(int kind, int handle, void (*output)(char *line))
{
	char far *from;
	char *p;

	for (;;) {
		p = moduleText;
		ptrace.value = handle;
		ptrace.index = kind;
		if (debug(P_LIST) != E_MESSAGE)
			break;
		from = (char far *)ptrace.buffer;
		while ((*p++ = *from++) != 0 && p < moduleText + sizeof moduleText - 1)
			;
		*p = 0;
		moduleText[strlen(moduleText) - 2] = 0;
		(*output)(moduleText);
	}
}

/* calls output with each line of the list of global memory */
void listGlobal(int handle, void (*output)(char *line))
{
	list(L_GLOBAL, handle, output);
}

/* Windows wants a 5 in the third word of a program's data segment, as its start-up code has it */
void listLocal(void (*output)(char *line))
{
	int old;

	if ((old = readWord(ptrace.ds.value, 4)) == 0) {
		writeWord(ptrace.ds.value, 4, 5);
		list(L_LOCAL, 0, output);
		writeWord(ptrace.ds.value, 4, old);
	}
}

/* the same for the modules */
void listModules(void (*output)(char *line))
{
	list(L_MODULES, 0, output);
}

/* the address of the memory of a local or global handle */
long translate(int handle, int local)
{
	ptrace.index = local ? 0 : 1;
	ptrace.value = handle;
	debug(P_TRANSLATE);
	return ((long)ptrace.segment << 16) + ptrace.offset;
}

/* the program's task. Not used */
int currentTask(void)
{
	return ptrace.process;
}

/* not used */
int moduleUsage(int module)
{
	return GetModuleUsage(module);
}
