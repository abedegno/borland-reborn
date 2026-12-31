/* tdw: seg037_0000 */
/* opts: -mm -O -d */
/* tdw bc30: seg047_0000 */
/* tprofw bc30: seg040_0000 */
/* DEBUG.C: the debugged program. WINDEBUG.DLL does the work: it has one entry, which gets a block that is like that of
   DosPtrace() in OS/2, with registers of 32 bits. WREMOTE has the same source with other names for what it calls
   (../../wremote/src/DEBUG.C) */
#include <dos.h>
#include "WINDEBUG.H"
#include "WINAPI.H"
#include "WINHEAP.H"
#include "LOADPROG.H"
#include "STRINGS.H"
#include "TOOLS.H"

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

/* the kinds of lists of P_LIST, in index. -1 there: no more lines are wanted */
#define L_GLOBAL	1
#define L_LOCAL		2
#define L_MODULES	5

#define TRAP		0x100	/* the flag for single steps */
#define USER_LEVEL	3	/* the bits of a selector that is a program's, not the system's */
#define LAST_BYTE	0xFFFF	/* of a segment: no word begins here */
#define STACKCOPY	64	/* words */
#define TEXT		80	/* what is used of scratch[] */

static char debugDll[] = "windebug.dll";
#ifdef BC30
static char afterWindows30 = 0;		/* Windows 3.1: a text that the program writes comes with its address in segment and offset */
#endif
char stoppedBySysreq = 0;
static struct ptrace ptrace = { 0 };
static int program = 0;		/* its module; NO_PROCESS while it is being loaded */
static char loaded = 0;		/* WINDEBUG.DLL */

/* match: 2.0's compiler puts these in the order of a sum over their names, that of 3.0 in the reverse of this one */
static unsigned childTask;
static unsigned stackPointer;
static int copyLength;
static int stackCopy[STACKCOPY];
static HANDLE library;
static int (far pascal *winDebugEntry)(struct ptrace far *);

loadParameters parametersOfLoad;
int memoryMissing;
unsigned eventSegment, eventOffset;

/* DLLS.C, which keeps the list of the program's modules */
int far moduleAdded();			/* match: no prototype, as in WREMOTE */
void far moduleDropped(int handle);
void far programEnded(void);
int far stopsAtStart(int number);

/* the place in the task's segment where Windows 3.0 keeps the stack pointer of a task that waits */
unsigned far * far taskStack(unsigned task)
{
	unsigned far *p;

	if (GetVersion() == 3) {
		FP_SEG(p) = task;
		FP_OFF(p) = 0;
		return p + 1;
	}
	return 0;
}

/* a path without its drive and directories */
static char * far pascal baseName(char *path)
{
	char *p;
	char *q;

	p = (p = strchr(path, ':')) == 0 ? path : p + 1;
	p = (q = strrchr(p, '\\')) == 0 ? p : q + 1;
	return p;
}

/* WINDEBUG.DLL's registers to regsOfDebuggee */
void far fetchRegs(void)
{
	unsigned far *p;

	REG16(eax) = ptrace.eax;
	REG16(ebx) = ptrace.ebx;
	REG16(ecx) = ptrace.ecx;
	REG16(edx) = ptrace.edx;
	REG16(esi) = ptrace.esi;
	REG16(edi) = ptrace.edi;
	REG16(ebp) = ptrace.ebp;
	stackPointer = REG16(esp) = ptrace.esp;
	p = taskStack(ptrace.process);
#ifdef BC30
	if (p) {
		copyLength = stackPointer - *p;
		if (p && copyLength < sizeof(stackCopy))
			movedata(ptrace.ss.value, *p, _DS, (unsigned)stackCopy, copyLength);
		else
			stackPointer = 0;
	}
#else
	copyLength = stackPointer - *p;		/* bug (read, not run): p is used before the test for NULL, which it is
						   under every Windows but 3.00 */
	if (p && copyLength < sizeof(stackCopy))
		movedata(ptrace.ss.value, *p, _DS, (unsigned)stackCopy, copyLength);
	else
		stackPointer = 0;
#endif
	regsOfDebuggee.ip = ptrace.eip;
	FLAGS16 = ptrace.eflags;
	regsOfDebuggee.cs = ptrace.cs.value;
	regsOfDebuggee.ds = ptrace.ds.value;
	regsOfDebuggee.es = ptrace.es.value;
	regsOfDebuggee.fs = ptrace.fs.value;
	regsOfDebuggee.gs = ptrace.gs.value;
	regsOfDebuggee.ss = ptrace.ss.value;
}

/* regsOfDebuggee to WINDEBUG.DLL's registers */
void far storeRegs(void)
{
	ptrace.eax = REG16(eax);
	ptrace.ebx = REG16(ebx);
	ptrace.ecx = REG16(ecx);
	ptrace.edx = REG16(edx);
	ptrace.esi = REG16(esi);
	ptrace.edi = REG16(edi);
	ptrace.ebp = REG16(ebp);
	ptrace.esp = REG16(esp);
	ptrace.eip = regsOfDebuggee.ip;
	ptrace.eflags = FLAGS16;
	ptrace.cs.value = regsOfDebuggee.cs;
	ptrace.ds.value = regsOfDebuggee.ds;
	ptrace.es.value = regsOfDebuggee.es;
	ptrace.fs.value = regsOfDebuggee.fs;
	ptrace.gs.value = regsOfDebuggee.gs;
	ptrace.ss.value = regsOfDebuggee.ss;
}

/* gives what WINDEBUG.DLL returns, or what has happened when that is 0 */
static int near pascal debug(int command)
{
	int result;

	if (program == 0)
		return E_ERROR;
	ptrace.command = command;
	result = loaded ? (*winDebugEntry)(&ptrace) : E_ERROR;
	if (result)
		return result;
	return ptrace.command;
}

/* there is no program yet. NOPROG.C calls it. 2.0 had nothing to do here */
void far noDebuggee(void)
{
#ifdef BC30
	afterWindows30 = GetVersion() > 3;	/* the low byte is the 3 of 3.x, the high one the rest: 0 for 3.00 */
#endif
}

/* loads WINDEBUG.DLL, if it is not loaded yet. Always 1: without it the debugger ends */
static int near loadDll(void)
{
	if (loaded == 0) {
		library = LoadLibrary(debugDll);
		if (library >= 32) {
			winDebugEntry = GetProcAddress(library, "WinDebug");
			loaded++;
			if (winDebugEntry)
				return 1;
		}
		fatal("Can't load WINDEBUG.DLL");
	}
	return 1;
}

/* the selector of segment NUMBER of a module, or of the program itself when module is 0 */
int far moduleSegment(int number, int module)
{
	unsigned old;

	old = ptrace.module;
	ptrace.module = module ? (unsigned)module : program;
	ptrace.value = number;
	if (ptrace.process == 0 || debug(P_SELECTOR)) {
		ptrace.module = old;
		return 0;
	}
	ptrace.module = old;
	return ptrace.segment;
}

/* lets go of it, and tells DLLS.C that the program has ended */
static void near freeDll(void)
{
	if (loaded) {
		programEnded();
		FreeLibrary(library);
		loaded--;
	}
	stackPointer = 0;
}

/* The answer to a question of Windows (STOP_QUESTION). What P_SELECT does with it in WINDEBUG.DLL is not known, but it can change
   the registers */
void far answerWindows(int key)
{
	ptrace.value = key;
	debug(P_SELECT);
	fetchRegs();
}

/* tells DLLS.C which module is loaded; its name is in scratch[] */
static void near moduleLoaded(void)
{
	moduleAdded(scratch, (unsigned)ptrace.module, program != NO_PROCESS ? 1 : 0);
}

#ifdef BC30
/* the address of the text that the program writes to eventSegment and eventOffset */
static void near messageAddress(void)
{
	if (afterWindows30) {
		eventSegment = ptrace.segment;
		eventOffset = ptrace.offset;
	} else {
		eventSegment = ptrace.buffer >> 16;
		eventOffset = ptrace.buffer;
	}
}

#endif
/* Loads the program and runs it to its start. notify is asked at a message (0) and at a question (1).
   0: it is loaded, LOAD_NO_ROOM: there is not enough memory, LOAD_FAILED: another error, LOAD_IN_DLL: it has stopped in the start-up code of a module,
   where the user wanted to begin (stopsAtStart()), LOAD_GONE: there was no module with the program's name */
int far loadDebuggee(char *name, char *arguments, int (far *notify)(int what))
{
	int event;
	int i;
#ifdef BC30
	char path[TEXT];		/* NAME in the characters of Windows */

	OemToAnsi(name, path);
#endif
	endDebuggee();
	if (!loadDll())
		return LOAD_FAILED;
	parametersOfLoad.show = 0;
	parametersOfLoad.reserved = 0;
	parametersOfLoad.environment = 0;
	parametersOfLoad.arguments = arguments;
#ifdef BC30
	ptrace.offset = (unsigned)path;
	ptrace.segment = _SS;
#else
	ptrace.offset = (unsigned)name;
	ptrace.segment = _DS;
#endif
	ptrace.buffer = (long)(void far *)&parametersOfLoad.environment;
	ptrace.index = -1L;
	program = NO_PROCESS;
	if (debug(P_LOAD)) {
		freeDll();
		return LOAD_FAILED;
	}
	ptrace.process = 0;
	while ((event = debug(P_WAIT)) != 0 && event != E_ERROR) {
		switch (event) {
		case E_LIBRARY:
			ptrace.module = ptrace.value;
		case E_LOADED:
			ptrace.buffer = (long)(char far *)scratch;
			ptrace.length = TEXT;
			debug(P_MODULENAME);
#ifdef BC30
			OemToAnsi(scratch, scratch);
			if (lstrcmpi(baseName(scratch), baseName(path)) == 0) {
#else
			if (stricmp(baseName(scratch), baseName(name)) == 0) {
#endif
				program = ptrace.module;
				childTask = ptrace.process;
			}
			moduleLoaded();
			if (program != NO_PROCESS && stopsAtStart(1)) {
				for (i = 0; i < 5; i++)
					debug(P_STEP);
				fetchRegs();
				return LOAD_IN_DLL;
			}
			break;
		case E_UNLOADED:
			moduleDropped(ptrace.module);
			break;
		case E_MESSAGE:
#ifdef BC30
			messageAddress();
#else
			eventSegment = ptrace.buffer;	/* bug (read, not run): the segment should go here, as in goOn(). A text that the
							   program writes while it is loaded is looked for at offset:offset */
			eventOffset = ptrace.buffer;
#endif
			(*notify)(0);
			break;
		case E_QUESTION:
			answerWindows((*notify)(1));
			break;
#ifdef BC30				/* match */
		default:
			break;
#endif
		}
	}
	if (program == NO_PROCESS) {
		program = ptrace.module;
		childTask = ptrace.process;
		return LOAD_GONE;
	}
	fetchRegs();
	if (event == 0)
		return 0;
	freeDll();
	return ptrace.value == 0 ? LOAD_NO_ROOM : LOAD_FAILED;
}

/* goes on with the program until something has happened that the debugger must know: PS_ or STOP_ */
int far goOn(int command)
{
	int event;

	for (;;) {
		event = debug(command);
		switch (event) {
		case E_STEP:
			return PS_STEP;
		case E_BREAKPOINT:
			return PS_BREAKPOINT;
		case E_END:
			if (childTask == ptrace.process) {
				fetchRegs();
				return PS_ENDED;
			}
			ptrace.module = (unsigned)program;
			break;
		case E_FAULT:
			eventSegment = ptrace.index;
			eventOffset = ptrace.value;
			return PS_EXCEPTION;
		case E_LIBRARY:
			ptrace.module = ptrace.value;
		case E_LOADED:
			ptrace.buffer = (long)(char far *)scratch;
			ptrace.length = TEXT;
			debug(P_MODULENAME);
			moduleLoaded();
			return STOP_MODULE;
		case E_UNLOADED:
			moduleDropped(ptrace.module);
			break;
		case E_MESSAGE:
#ifdef BC30
			messageAddress();
#else
			eventSegment = ptrace.buffer >> 16;
			eventOffset = ptrace.buffer;
#endif
			return STOP_MESSAGE;
		case E_QUESTION:
			return STOP_QUESTION;
		case E_STOPPED:
#ifdef BC30
			stoppedBySysreq = 1;
#else
			stoppedBySysreq++;
#endif
			return PS_BREAK_KEY2;
		default:
			eventSegment = event;
			eventOffset = ptrace.value;
			return PS_EXCEPTION;
		}
	}
}

/* goes on with the program until it stops; returns PS_ or STOP_ */
int far runDebuggee(void)
{
	int reason;
	unsigned far *p;
	int moved;
	unsigned *q;

	stoppedBySysreq = 0;
	/* Windows 3.0 has things on the stack below the program's. If the debugger has moved sp, they
	   move with it, and the first chain of pointers through them is changed */
	if (stackPointer != 0 && REG16(esp) != stackPointer) {
		p = taskStack(ptrace.process);
#ifdef BC30
		if (p) {
#endif
		moved = REG16(esp) - stackPointer;
		for (q = (unsigned *)stackCopy; q < (unsigned *)stackCopy + STACKCOPY; q++)
			if (*q >= *p && *q <= stackPointer) {
				unsigned old;

				do {
					old = *q;
					*q += moved;
					q = (unsigned *)((old & ~1) + (unsigned)stackCopy - *p);
				} while (old < stackPointer);
				break;
			}
		*p += moved;
		movedata(_DS, (unsigned)stackCopy, regsOfDebuggee.ss, REG16(esp) - copyLength, copyLength);
#ifdef BC30
		}
#endif
	}
	storeRegs();
	reason = goOn(ptrace.eflags & TRAP ? P_STEP : P_GO);
	if (program)
		fetchRegs();
	return reason;
}

/* the registers for when the program goes on. Nothing calls this one and the next */
void far setRegisters(struct regs *r)
{
	regsOfDebuggee = *r;
}

/* the registers of the program that has stopped */
void far getRegisters(struct regs *r)
{
	*r = regsOfDebuggee;
}

/* Memory is read and written in words. A byte that is the last one of its segment is the high byte of
   the word before it. Programs have no selectors of ring 0 */
unsigned far peekByte(unsigned segment, unsigned offset)
{
	memoryMissing = 0;
	if ((segment & USER_LEVEL) == 0) {
		memoryMissing++;
		return 0;
	}
	ptrace.segment = segment;
	ptrace.offset = offset;
	if (debug(P_READ)) {
		if (offset == 0)
			memoryMissing++;
		else {
			ptrace.offset = offset - 1;
			if (debug(P_READ))
				memoryMissing++;
			else
				ptrace.value >>= 8;
		}
	}
	return ptrace.value & 0xFF;
}

/* a word of the program. memoryMissing: it cannot be read */
int far peekWord(unsigned segment, unsigned offset)
{
	memoryMissing = 0;
	if (offset == LAST_BYTE || (segment & USER_LEVEL) == 0) {
		memoryMissing++;
		return 0;
	}
	ptrace.segment = segment;
	ptrace.offset = offset;
	if (debug(P_READ))
		memoryMissing++;
	return ptrace.value;
}

/* length bytes of the program, in words as far as that goes. Stops at the first that cannot be read */
void far peekBlock(unsigned segment, unsigned offset, char *buffer, int length)
{
	int isWord;

	if (ptrace.process == 0) {
		memoryMissing++;
		return;
	}
	while (length) {
		isWord = length > 1 ? 1 : 0;
		if (isWord)
			*((int *)buffer)++ = peekWord(segment, offset);
		else
			*buffer++ = peekByte(segment, offset);
		if (memoryMissing) {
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
void far pokeByte(unsigned segment, unsigned offset, unsigned char value)
{
	memoryMissing = 0;
	if ((segment & USER_LEVEL) == 0) {
		memoryMissing++;
		return;
	}
	ptrace.value = value | peekByte(segment, offset + 1) << 8;
	ptrace.segment = segment;
	ptrace.offset = offset;
	if (debug(P_WRITE)) {
		if (offset == 0) {
			memoryMissing++;
			return;
		}
		/* bug (read, not run): peekByte() has set the offset already, so a byte written to the last place of a segment
		   goes one byte too low, with its neighbour */
		offset--;
		ptrace.value = value << 8 | peekByte(segment, offset);
		ptrace.offset--;
		if (debug(P_WRITE))
			memoryMissing++;
	}
}

/* memoryMissing: it cannot be written */
void far pokeWord(unsigned segment, unsigned offset, int value)
{
	memoryMissing = 0;
	if (offset == LAST_BYTE || (segment & USER_LEVEL) == 0) {
		memoryMissing++;
		return;
	}
	ptrace.value = (unsigned)value;
	ptrace.segment = segment;
	ptrace.offset = offset;
	if (debug(P_WRITE))
		memoryMissing++;
}

/* length bytes to the program, in words as far as that goes */
void far pokeBlock(unsigned segment, unsigned offset, char *buffer, int length)
{
	int isWord;

	if (ptrace.process == 0) {
		memoryMissing++;
		return;
	}
	while (length) {
		isWord = length > 1 ? 1 : 0;
		if (isWord)
			pokeWord(segment, offset, *((int *)buffer)++);
		else
			pokeByte(segment, offset, *buffer++);
		if (memoryMissing)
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
void far endDebuggee(void)
{
	if (program != 0 && program != NO_PROCESS) {
		debug(P_END);
		ptrace.process = 0;
		program = 0;
	}
	freeDll();
	stoppedBySysreq = 0;
}

/* gives the lines of a list, without their line ends, to visit */
static void far showLines(int kind, int handle, void (far *visit)(char *line))
{
	char far *from;
	char *p;

	for (;;) {
		p = scratch;
		ptrace.value = handle;
		ptrace.index = kind;
		if (debug(P_LIST) != E_MESSAGE)
			break;
		from = (char far *)ptrace.buffer;
		while ((*p++ = *from++) != 0 && p < scratch + TEXT - 1)
			;
		*p = 0;
		scratch[strlen(scratch) - 2] = 0;
		if (ctrlBreakHit) {
			ptrace.index = -1;
			debug(P_LIST);
			break;
		}
		(*visit)(scratch);
	}
}

/* calls visit with each line of the list of global memory */
void far globalHeapLines(int start, void (far *visit)(char *line))
{
	showLines(L_GLOBAL, start, visit);
}

/* The same for the local heap of the program's data segment. Windows wants a 5 in the third word of that segment, as its
   start-up code has it; the lines are asked for only when a 0 is there */
void far localHeapLines(void (far *visit)(char *line))
{
	int old;

	old = peekWord(ptrace.ds.value, 4);
	if (old == 0) {
		pokeWord(ptrace.ds.value, 4, 5);
		showLines(L_LOCAL, 0, visit);
		pokeWord(ptrace.ds.value, 4, old);
	}
}

/* calls visit with each line of the list of modules */
void far moduleLines(void (far *visit)(char *line))
{
	showLines(L_MODULES, 0, visit);
}

/* the address of the memory of a local or global handle */
void far * far blockOfHandle(int handle, int isLocal)
{
	ptrace.index = isLocal ? 0 : 1;
	ptrace.value = handle;
	debug(P_TRANSLATE);
	return (void far *)(((long)ptrace.segment << 16) + ptrace.offset);
}

/* the program's task, for Turbo Pascal (WINKEYS.C) */
int far programTask(void)
{
	return ptrace.process;
}

/* how many programs use a module; DLLS.C asks for the emulator's */
int far usersOfModule(int module)
{
	return GetModuleUsage(module);
}
