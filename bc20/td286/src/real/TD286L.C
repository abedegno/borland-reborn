/* td286l: 005B */
/* td286l part: 0002-11B9 */
/* td286l bc30: 0059 */
/* td286l bc30 part: 000C-12FB */
/* td286l bc30 data: _DATA=00A0 _BSS~05FC */
/* td286l opts: -mm -O -Z -B -Tm5 */
/* td286l data: _DATA=00A0 _BSS~061A */
/* TD286L.C: the main module of TD286L, the part of the debugger that stays in real mode. It gives back to DOS the memory that the
   program has left behind, sets interrupt vectors, reads and writes far memory, starts the kernel, loads the program and writes part of
   its memory to a file for a DOS shell, reads the mouse, and answers the requests that the debugger makes with INT 3. Much of it is
   TD.EXE's, of TOOLS.C, VECTORS.C, LOADPROG.C, FARMEM.C and MOUSE.C, changed: there is no other machine and no TD386 to ask, and the
   program's PSP is the one in the block that the two halves share (realPart, PROTECT.H).
   The module is compiled through the assembler, with several passes (-B -Tm5): only so are the jumps to the end of
   freeLostMemory() short where they can be (proved). The program's assembler was not Turbo Assembler 2.51: it took CS for the
   segment of a function of this module, as 2.51 does with SMART, and the long form of an OR with a small number, as 2.51 does
   with NOSMART. Inferred: Turbo Assembler 2.0.
   Inferred: the name of the file, the names of the functions that TD.EXE does not have, and of the variables */
#include <dos.h>
#include <stdarg.h>
#include <fcntl.h>
#include <sys\stat.h>
#include <io.h>
#include <errno.h>
#include <setjmp.h>
#include "LOADPROG.H"
#include "PROTECT.H"

#define DOS_VERSION	0x30
#define DOS_LIST	0xC3		/* in segment 0: the segment of DOS's own data */

#define PATH_SIZE	80
#define KERNEL_NOT_LOADED 11		/* an answer of KERNEL_START() */
#define MOUSE		0x33		/* the mouse driver's interrupt; its functions: */
#define MOUSE_HANDLER	0x14		/* ES:DX is called for the events of CX */
#define MOUSE_STATE_SIZE 0x15		/* BX: the bytes of the driver's state */
#define MOUSE_SAVE	0x16		/* the state to ES:DX */
#define MOUSE_RESTORE	0x17
#define CELL_SHIFT	3		/* the driver counts in points, 8 to a cell */
#define DOUBLE_TIME	6		/* ticks: a second press that comes sooner makes a double click */
#define DUMMY_PARAGRAPHS 0x1000		/* the most that an empty program gets */
#define DOS_CHILD_PSP	0x5500		/* makes a PSP at DX; SI: the end of its memory */
#define PSP_ENVIRONMENT	0x2C		/* its environment's segment */
#define PSP_PARENT	0x16		/* the PSP of the program that started it */
#define PSP_COMMAND	0x80		/* the command line */
#define PSP_BYTES	0x100
#define DOS_FILES	20		/* handles that a program has */
#define DOS_GET_PSP	0x51
#define DOS_SET_PSP	0x50
#define PIECE		0xFE00		/* the most that DOS reads or writes at once here */
#define VECTORS		52		/* in a table of interrupt vectors: 0 to 33h */
#define EMULATOR_FIRST	0x34		/* the interrupts of the coprocessor's emulator */
#define EMULATOR_LAST	0x3F
struct hook {				/* an interrupt that is taken, and given back */
	int number;
	handler to;
	handler old;
};

extern unsigned _envseg;		/* the start-up module's: the segment of the environment */
unsigned thisPsp;
/* Turbo C 2.01 places the variables without a value by a number that it makes of the name, so the names below are ones that
   fit Borland's places (inferred) */
handler vectorsOfTheEmulator[EMULATOR_LAST - EMULATOR_FIRST + 1];
handler vectors[2][VECTORS];	/* whole tables of vectors, by the number of the set */
char unusedData[9];			/* match: nothing uses these bytes behind the tables; only their place is known */
unsigned pspThatDosKnows;		/* the PSP that DOS was last told */
unsigned pspOfCaller;		/* DOS's PSP when the request to run came */
#ifdef BC30
char diskPathOfProgram[PATH_SIZE];	/* this one's */
#endif
extern char isResident;			/* the second module's: the program was left in memory, and the debugger ends */
/* the kernel stubs' (AIKERNEL.ASM): the segment of the kernel that was loaded from the program's own file */
extern unsigned far KERNEL_SEG_BOUND;
int far KERNEL_START(int how);		/* 0, or what went wrong */

/* for the shell: DOS's header of a block of memory, and what is kept while a part of the program is in a file */
typedef struct { char bytes[16]; } memoryBlock;
#define HEADEROF(segment)	(*(memoryBlock far *)MK_FP((segment) - 1, 0))
#define KEPT_PARAGRAPHS	0x10		/* the program's PSP stays */
/* the second module's (SWITREAL.C) */
void far restoreFpu(void);
void far resume(void);
int far hasFpu(void);			/* 0 none, 1 an emulator, else _8087 + 1 */
int far pascal exec(char *name, void *block);
void far programTerminated(void);
void far overlayHook(void);

void far stayResident(void);
void far hardwareStopHandler(void);
void far saveFpu(void);
void far detectCpu(void);
void far detectFpu(void);
extern char stopKind;			/* PS_: why the program has stopped */
extern handler far realDos;		/* in its code: DOS's own INT 21h */
extern handler far oldHandler;		/* the third module's (KEYSREAL.C), in its code: INT 16h from before the hook */

/* the kernel stubs' (AIKERNEL.ASM); the names of the requests are TKERNEL's */
int far KERNEL_EXEC(char far *name, void far *unused, char far *commandLine, void far *environment, unsigned far *task);
unsigned far KERNEL_CHECK_HANDLE(unsigned task);
int far KERNEL_RUN_TASK(unsigned task, int how);
int far KERNEL_READ_LINEAR(unsigned task, unsigned selector, long offset, unsigned n, void far *to);
int far KERNEL_WRITE_LINEAR(unsigned task, unsigned selector, long offset, unsigned n, void far *from);
#define TASK_ENDED	0x1E		/* answers of KERNEL_RUN_TASK(): the debugger has ended, */
#define TASK_INT3	0x103		/* or it asks for something with INT 3 */

/* what the kernel keeps of the debugger's task, at offset 0 of the selector that KERNEL_CHECK_HANDLE() gives: the 286's
   task state, and more that is not used here */
struct taskState {
	unsigned link, sp0, ss0, sp1, ss1, sp2, ss2;
	unsigned ip, flags, ax, cx, dx, bx, sp, bp, si, di, es, cs, ss, ds, ldt;
	char more[326];
};
struct taskState debuggersTaskState;
unsigned tdTask;			/* the debugger's task, as the kernel names it */
unsigned tdSelector;
jmp_buf whenStopped;		/* stop() of the second module comes back here */

#define EMS		0x67
#define EMS_ALLHANDLES	0x4D		/* fills a table at ES:DI, and gives the number of handles in BX */
#define DOS		0x21
#define DOS_GET_VECTOR	0x35
#define DOS_EXIT_CODE	0x4D
#define DOS_ACTIVE_FLAG	0x34		/* ES:BX: the byte that is not 0 while DOS is at work */
#define DEVICE_NAME	10		/* offset in the header of a device */
#define DEVICE_NAME_LENGTH 8
#define KEYBOARD	0x16
#define INT_NMI		2
#define BIOS_SEGMENT	0x40
#define BIOS_PRINT_SCREEN 0x12		/* in it: the state of a screen print */
#define DRIVER_START	0		/* commands for the driver of hardware breakpoints */
#define DRIVER_END	7

#define NO_ROOM		6		/* execProgram()'s answer when DOS has too little memory */
#define PSP_TERMINATE	0xA		/* in a PSP: where INT 22h goes */
/* the block of DOS's function that loads a program without running it */
typedef struct {
	unsigned environment;
	char far *arguments;
	void far *fcb1, far *fcb2;
	unsigned sp, ss, ip, cs;
} loadBlock;
int timeOfLastEvent;		/* the mouse: the ticks of the last event, */
unsigned char flagsOfLastEvent;	/* and its ME_ */
int swap;			/* the file */
unsigned sizeOfSwapped;		/* paragraphs */
char far *swapOrigin;		/* only its segment is ever set */
memoryBlock headerOfBlock;		/* the header of the program's block, which DOS changes */
char fileName[81];
unsigned allSize;		/* paragraphs of the whole program */
realPart shared;			/* the block of PROTECT.H; the debugger gets its address with request 0 */

/* ---- the initialised data, in the order that the program has them */
unsigned _stklen = 0x600;		/* the library's: the size of the stack */

/* the handlers of the second module (TD.EXE's of HANDLERS.C) and of the third (KEYHOOK.C) */
void far stepHandler(void);
void far breakpointHandler(void);
void far nmiHandler(void);
void far keyboardHandler(void);
void far dosHandler(void);
void far keyboardHook(void);

/* the interrupts that are taken while the debugger runs */
struct hook stepInterrupt = { 1, (handler)stepHandler };
struct hook breakpointInterrupt = { 3, (handler)breakpointHandler };
struct hook nmiInterrupt = { 2, (handler)nmiHandler };
struct hook keyboardInterrupt = { 9, (handler)keyboardHandler };
struct hook dosInterrupt = { 0x21, (handler)dosHandler };
struct hook biosKeysInterrupt = { 0x16, (handler)keyboardHook };

char vectorsTaken = 0;			/* the interrupts above are ours */
int shellRoom = 0x1000;			/* paragraphs for a DOS shell: the option --s */
char swapName[] = "swap.$$$";
char firstRun = 1;
char freesItself = 0;			/* at the end the program's own memory is given back by hand */

/* where a version of DOS keeps the segment of its first memory block */
static struct dosVersion {
	unsigned version;		/* the major one is in the low byte */
	unsigned firstBlock;
} dosVersions[] = {
	{ 0x0002, 0x10C }, { 0x0B02, 0xEC }, { 0x0A02, 0xF8 },
	{ 0x0003, 0x12A }, { 0x0A03, 0x24 }, { 0x1403, 0x24 }, { 0x1E03, 0x24 }, { 0x1F03, 0x24 },
	{ 0x0004, 0x24 },
	{ 0 }
};

char swappedOut = 0;			/* a part of the program's memory is in the file */
char usage[] = "Syntax: TD286L [TD286L options] [TD options] [TD program name]\n\n  --s<#>       Set DOS shell room in Kb\n";
char emsDevice[] = "EMMXXXX0";

/* the head of a block of DOS's memory */
struct block {
	char mark;			/* 'M', and 'Z' for the last one */
	unsigned owner;			/* a PSP */
	unsigned size;			/* in paragraphs, without this one */
	char unused[11];
};
#define DOS_OWNS	8		/* as owner: DOS itself */

/* where this version of DOS keeps the segment of its first memory block; 0 when that is not known */
static unsigned near firstBlockAt(void)
{
	unsigned version;
	struct dosVersion *v;

	version = bdos(DOS_VERSION, 0, 0);
	for (v = dosVersions; v->version; v++)
		if (v->version == version)
			return v->firstBlock;
	return 0;
}

static void near pascal readBlockHead(struct block *to, unsigned segment)
{
	movedata(segment, 0, _DS, (unsigned)to, sizeof *to);
}

/* free the memory that the program has left behind: DOS's list of blocks is read from its start */
void far freeLostMemory(void)
{
	unsigned first;
	unsigned at;
	struct block b;
	int afterOurs;
	unsigned segment;

	if ((at = firstBlockAt()) != 0) {
		first = segment = *(unsigned far *)MK_FP(*(unsigned far *)MK_FP(0, DOS_LIST), at);
		readBlockHead(&b, segment);
		if (b.mark == 'M' && b.owner == DOS_OWNS) {
			afterOurs = 0;
			for (;;) {
				if (b.mark != 'M' && b.mark != 'Z')
					return;
				if (b.owner) {
					if (b.owner == thisPsp)
						afterOurs = 1;
					else if (afterOurs) {
						if (b.owner == shared.programPsp) {
							if (freemem(segment + 1) == -1)
								return;
							readBlockHead(&b, segment = first);
							continue;
						}
					}
				}
				if (b.mark == 'Z')
					return;
				readBlockHead(&b, segment += b.size + 1);
			}
		}
	}
}

/* keeps the vectors of the emulator's interrupts */
void far saveEmulatorVectors(void)
{
	int n;

	for (n = EMULATOR_FIRST; n <= EMULATOR_LAST; n++)
		vectorsOfTheEmulator[n - EMULATOR_FIRST] = getvect(n);
}

/* and sets them again, if they were kept */
void far restoreEmulatorVectors(void)
{
	int n;

	if (vectorsOfTheEmulator[0])
		for (n = EMULATOR_FIRST; n <= EMULATOR_LAST; n++)
			setvect(n, vectorsOfTheEmulator[n - EMULATOR_FIRST]);
}

static void near pascal takeInterrupt(struct hook *h)
{
	h->old = getvect(h->number);
	setvect(h->number, h->to);
}

static void near pascal giveInterruptBack(struct hook *h)
{
	if (h->old)
		setvect(h->number, h->old);
}

/* the vectors of 0 to 33h as they are now go into a set */
void far saveVectors(int set)
{
	movedata(0, 0, _DS, (unsigned)vectors[set], sizeof vectors[set]);
}

/* and the vectors of a set become the machine's */
void far useVectors(int set)
{
	movedata(_DS, (unsigned)vectors[set], 0, 0, sizeof vectors[set]);
}

/* ---- reading and writing far memory: TD.EXE's of FARMEM.C */
static int near pascal readFar(int file, void far *to, unsigned n)
{
	asm	mov	cx, n
	asm	mov	bx, file
	asm	mov	ah, 3Fh
	asm	push	ds
	asm	lds	dx, to
	asm	int	21h
	asm	pop	ds
	asm	jc	failed
	return _AX;
failed:
	return -1;
}

/* 1, or -1 when the file does not have as much */
int far pascal farRead(int file, void far *to, long n)
{
	unsigned count;

	while (n > 0) {
		count = n < PIECE ? n : PIECE;
		if (readFar(file, to, count) != count)
			return -1;
		n -= PIECE;
		((address *)&to)->segment += PIECE / 16;
	}
	return 1;
}

static int near pascal writeFar(int file, void far *from, unsigned n)
{
	asm	mov	cx, n
	asm	mov	bx, file
	asm	mov	ah, 40h
	asm	push	ds
	asm	lds	dx, from
	asm	int	21h
	asm	pop	ds
	asm	jc	failed
	return _AX;
failed:
	return -1;
}

/* 1, or -1 when not all could be written */
int far pascal farWrite(int file, void far *from, long n)
{
	unsigned count;

	while (n > 0) {
		count = n < PIECE ? n : PIECE;
		if (writeFar(file, from, count) != count)
			return -1;
		n -= PIECE;
		((address *)&from)->segment += PIECE / 16;
	}
	return 1;
}

/* ---- the PSP that DOS takes for the running program's */
unsigned far getPsp(void)
{
	union REGS r;

	r.h.ah = DOS_GET_PSP;
	intdos(&r, &r);
	return r.x.bx;
}

/* tells DOS, unless it has that one already */
void far pascal setPsp(unsigned psp)
{
	union REGS r;

	if (psp != pspThatDosKnows) {
		pspThatDosKnows = psp;
		r.h.ah = DOS_SET_PSP;
		r.x.bx = psp;
		intdos(&r, &r);
	}
}

/* ---- the end of the program */
/* the kernel's memory, when the debugger leaves the program behind */
void far freeKernel(void)
{
	if (isResident)
		freemem(KERNEL_SEG_BOUND);
}

/* gives the interrupts back and ends the program */
void far terminate(int code)
{
	if (vectorsTaken) {
		restoreEmulatorVectors();
		useVectors(0);
		giveInterruptBack(&keyboardInterrupt);
		giveInterruptBack(&dosInterrupt);
		giveInterruptBack(&biosKeysInterrupt);
		giveInterruptBack(&stepInterrupt);
		giveInterruptBack(&nmiInterrupt);
		giveInterruptBack(&breakpointInterrupt);
	}
	if (freesItself) {
		freemem(*(unsigned far *)MK_FP(thisPsp, PSP_ENVIRONMENT));
		freemem(thisPsp);
		setPsp(pspOfCaller);
	} else {
		setPsp(thisPsp);
		if (isResident) {
			freemem(*(unsigned far *)MK_FP(thisPsp, PSP_ENVIRONMENT));
			freemem(thisPsp);
		}
	}
	freeKernel();
	exit(code);
}

/* says what is wrong, in printf's way, and ends the program */
void far fatal(char *format, ...)
{
	va_list arguments;

	va_start(arguments, format);
	vprintf(format, arguments);
	terminate(1);
}

/* ---- the kernel */
void far startKernel(void)
{
	register int error, unused;	/* match: a second register variable that nothing uses: DI is saved for it */

	if ((error = KERNEL_START(1)) != 0)
		fatal(error == KERNEL_NOT_LOADED ? "OS/286 kernel not loaded" : "Error starting protected mode kernel");
}

/* ---- names of files: TD.EXE's of FILENAME.C */
/* the current directory of a drive, without the first backslash */
int far pascal readDirectory(char *to, char drive)
{
	int error;

	error = getcurdir(drive - '@', to);
	return !error;
}

/* add a name to a directory, with one backslash between them */
char * far pascal pathAndName(char *directory, char *name)
{
	int n;

	n = strlen(directory);
	directory[n] = '\\';
	if (n == 0 || directory[n - 1] == '\\')
		n--;
	strcpy(directory + n + 1, name);
	return directory;
}

/* make a full name of it, with the directory and without "." and ".."; the drive is there already. 0 when the drive does not
   exist or there are too many ".." */
int far pascal absolutePath(char *name)
{
	char *to;
	char *start;
	char full[130];
	char *p;

	strcpy(full, name + 2);
	if (name[2] != '\\') {
		char drive;

		drive = name[0];
		name[2] = '\\';
		if (!readDirectory(name + 3, drive))
			return 0;
		pathAndName(name, full);
	}
	p = name;
	while ((p = strchr(p, '\\')) != 0) {
		if (p[1] == '.') {
			if (p[2] == '.') {
				if (name + 2 == p)
					return 0;
				to = p;
				do
					to--;
				while ((*to != '\\') != 0);
				start = to;
				p += 3;
				while ((*to++ = *p++) != 0)
					;
				p = start;
			} else {
				to = p;
				p += 2;
				start = to;
				while ((*to++ = *p++) != 0)
					;
				p = start;
			}
		} else
			p++;
	}
	name[PATH_SIZE] = 0;
	return 1;
}

/* ---- a DOS shell: TD.EXE's of DOSSHELL.C. The program's memory goes to a file to make room */
/* gives DOS the program's memory, or as much of it as shellRoom says. 0 when the disk fails.
   bug (read, not run): with shellRoom 0 `largest' has no value when it is tested */
static int near swapOut(void)
{
	int ok = 1;
	unsigned largest;

	if (shellRoom != 0 && (largest = allocmem(0xFFFF, 0)) >= shellRoom)
		return ok;
	if (largest != 0)
		allocmem(largest, &largest);		/* so that the program's block cannot grow */
	allSize = setblock(shared.programPsp, 0xFFFF);	/* fails, and answers how large it can be */
	if (largest != 0)
		freemem(largest);
	sizeOfSwapped = allSize - KEPT_PARAGRAPHS;
	if (shellRoom > 0 && sizeOfSwapped > shellRoom)
		sizeOfSwapped = shellRoom;
	fileName[0] = getdisk() + 'A';
	fileName[1] = ':';
	strcpy(fileName + 2, swapName);
	absolutePath(fileName);
	if ((swap = open(fileName, O_CREAT | O_TRUNC | O_RDWR | O_BINARY, S_IREAD | S_IWRITE)) > 0) {
		((address *)&swapOrigin)->segment = shared.programPsp + allSize - sizeOfSwapped;
		headerOfBlock = HEADEROF(shared.programPsp);
		if (farWrite(swap, swapOrigin, (unsigned long)sizeOfSwapped << 4) < 0) {
			close(swap);
			unlink(fileName);
		} else {
			swappedOut++;
			setblock(shared.programPsp, allSize - sizeOfSwapped);
			lseek(swap, 0L, SEEK_SET);
			return ok;
		}
	}
	ok = 0;
	return ok;
}

/* takes the memory back. 0 when it is not all there again.
   bug (read, not run): as many bytes are read as shellRoom says, not as many as were written: none with --s0 */
static int near swapIn(void)
{
	int ok = 1;

	if (swappedOut) {
		if (setblock(shared.programPsp, allSize) != -1
		 || farRead(swap, swapOrigin, (long)shellRoom << 4) == -1)
			ok = 0;
		HEADEROF(shared.programPsp) = headerOfBlock;
		close(swap);
		unlink(fileName);
	}
	return ok;
}

/* runs a command of DOS; its answer, or -1 */
int far shell(char *command)
{
	int result;

	if (!swapOut())
		return -1;
	result = system(command);
	swapIn();
	return result;
}

/* the flags for a program that starts: none but interrupts */
void far setStartFlags(void)
{
	*(unsigned *)&shared.registers.flags = 0;
	asm	nosmart			/* match: the program's assembler took the long form of this OR */
	shared.registers.flags.interrupts = 1;
	asm	smart
}

/* ---- the program: TD.EXE's of LOADPROG.C and PROGMEM.C */
/* an empty program: a PSP of its own, so that there is memory to look at */
void far makeProgramPsp(void)
{
	union REGS r;
	unsigned size;

	size = allocmem(0xFFFF, 0);
	if (size > DUMMY_PARAGRAPHS)
		size = DUMMY_PARAGRAPHS;
	allocmem(size, &shared.programPsp);
	thisPsp = getPsp();
	r.x.ax = DOS_CHILD_PSP;
	r.x.bx = shared.programPsp - 1;
	r.x.dx = shared.programPsp;
	r.x.si = *(unsigned far *)MK_FP(thisPsp, PSP_END);
	intdos(&r, &r);
	shared.programPsp = pspOfCaller = getPsp();
	setPsp(thisPsp);
	*(unsigned far *)MK_FP(shared.programPsp, PSP_ENVIRONMENT) = 0;
	shared.registers.cs = shared.registers.ss = shared.registers.ds = shared.registers.es = shared.programPsp;
	shared.registers.ip = PSP_BYTES;
	*(unsigned *)&shared.registers.esp = PSP_COMMAND;	/* so the stack is in the PSP, too */
	setStartFlags();
}

/* ends the program and gives its memory back */
void far freeProgram(void)
{
	int file;
	unsigned environment;

	if (shared.programPsp != 0) {
		environment = *(unsigned far *)MK_FP(shared.programPsp, PSP_ENVIRONMENT);
		if (isResident && *(unsigned far *)MK_FP(shared.programPsp, PSP_PARENT) != shared.programPsp
		 && shared.programPsp != pspOfCaller)
			freesItself++;
		useVectors(0);
		if (environment)
			freemem(environment);
		setPsp(shared.programPsp);
		for (file = 0; file < DOS_FILES; file++)
			_close(file);
		setPsp(thisPsp);
		freemem(shared.programPsp);
		freeLostMemory();
		shared.programPsp = 0;
	}
	memset(&shared.registers, 0, sizeof shared.registers);
}

/* goes on with the program, as DOS's own program again */
void far resumeProgram(void)
{
	setPsp(pspOfCaller);
	restoreFpu();
	resume();
}

/* loads a program; 0, or what went wrong (NO_ROOM, LOAD_FAILED) */
int far execProgram(char *name, char *arguments, unsigned *psp)
{
	loadBlock block;
	struct xfcb first, second;
	int length;
	char *rest;

	thisPsp = getPsp();
	length = strlen(arguments);
	movmem(arguments, arguments + 1, length);
	arguments[0] = length;
	arguments[length + 1] = '\r';
	arguments[length + 2] = 0;
	block.environment = _envseg;
	block.arguments = arguments;
	rest = parsfnm(arguments + 1, &first.xfcb_fcb, 1);
	parsfnm(rest, &second.xfcb_fcb, 1);
	block.fcb1 = &first.xfcb_fcb;
	block.fcb2 = &second.xfcb_fcb;
	if (exec(name, &block) < 0) {
		if (errno == ENOMEM)		/* 8, the same as DOS's number */
			return NO_ROOM;
		return LOAD_FAILED;
	}
	shared.programPsp = *psp = getPsp();
	setPsp(thisPsp);
	*(unsigned far *)MK_FP(shared.programPsp, PSP_TERMINATE) = FP_OFF(programTerminated);
	*(unsigned far *)MK_FP(shared.programPsp, PSP_TERMINATE + 2) = FP_SEG(programTerminated);
	shared.registers.es = shared.registers.ds = pspOfCaller = shared.programPsp;
	shared.registers.cs = block.cs;
	shared.registers.ip = block.ip;
	shared.registers.ss = block.ss;
	*(unsigned *)&shared.registers.esp = block.sp + 2;
	setStartFlags();
	useVectors(0);
	saveVectors(1);
	shared.fpuType = hasFpu();
	return 0;
}

/* who has how much memory, and which interrupts lead to the program: for "Get info" */
void far memoryInformation(void)
{
	int n;
	char *changed;

	shared.ownPsp = _psp;
	shared.memoryEnd = *(unsigned far *)MK_FP(_psp, PSP_END);
	shared.largest = allocmem(0xFFFF, 0);
	changed = shared.vectorChanged;
	for (n = 0; n < VECTORS; n++)
		*changed++ = vectors[1][n] != vectors[0][n];
}

/* has the program's overlay manager report what it does: its pointer for debuggers gets overlayHook() */
void far plantOverlayHook(void)
{
	if (shared.pointer)
		*(void (far * far *)())shared.pointer = overlayHook;
}

/* ---- the mouse: TD.EXE's of MOUSE.C. The queue of events is in the shared block, where the debugger takes them */
/* the mouse driver calls this: AL what has changed, BL the buttons, CX and DX the place in points */
void far mouseHandler(void)
{
	place at;
	int now;
	unsigned char changed;
	char buttons;
	mouseEvent *e;
	unsigned since;

	changed = _AL;
	buttons = _BL;
	at.row = _DX >> CELL_SHIFT;
	at.column = _CX >> CELL_SHIFT;
	asm	mov	dx, DGROUP
	asm	mov	ds, dx
	since = biostime(0, 0L);
	now = since;
	since -= timeOfLastEvent;
	if (changed == ME_MOVED && shared.newestEvent && (WHOLE(shared.newestEvent->at) == WHOLE(at) || shared.newestEvent->changed == ME_MOVED)) {
		if (shared.newestEvent->changed == ME_MOVED)
			e = shared.newestEvent;
		else
			return;
	} else {
		if (shared.eventsQueued >= EVENTS)
			return;
		if ((flagsOfLastEvent & ME_DOUBLE) && ((changed & ME_LEFT_UP) || (changed & ME_RIGHT_UP)) && !buttons)
			flagsOfLastEvent &= ~ME_DOUBLE;
		else if (((flagsOfLastEvent & ME_LEFT_UP) && (changed & ME_LEFT_DOWN) || (flagsOfLastEvent & ME_RIGHT_UP) && (changed & ME_RIGHT_DOWN)) && since < DOUBLE_TIME)
			changed |= ME_DOUBLE;
		e = shared.newestEvent = &shared.events[shared.putAt++];
		flagsOfLastEvent = e->changed = changed;
		e->buttons = buttons;
		shared.eventsQueued++;
		shared.putAt %= EVENTS;
	}
	e->at = at;
	e->since = since > 255 ? 255 : since;
	timeOfLastEvent = now;
}

/* the driver calls mouseHandler() for every event */
void far hookMouse(void)
{
	_BX = _CS;
	_ES = _BX;
	/* match: TD.EXE has `_DX = (unsigned)mouseHandler' here. Turbo C 2.01 names the function's segment for that, with a
	   relocation; the program takes it from CS */
	asm	mov	ax, offset mouseHandler
	asm	mov	dx, cs
	asm	mov	dx, ax
	_CX = ME_MOVED | ME_LEFT_DOWN | ME_LEFT_UP | ME_RIGHT_DOWN | ME_RIGHT_UP;
	_AX = MOUSE_HANDLER;
	geninterrupt(MOUSE);
}

/* the driver's state to the buffer, and back from it */
void far saveMouseState(void)
{
	_BX = shared.value;
	_DX = shared.buffer;
	_AX = _DS;
	_ES = _AX;
	_AX = MOUSE_SAVE;
	geninterrupt(MOUSE);
}

void far restoreMouseState(void)
{
	_BX = shared.value;
	_DX = shared.buffer;
	_AX = _DS;
	_ES = _AX;
	_AX = MOUSE_RESTORE;
	geninterrupt(MOUSE);
}

/* how large the state is, and memory for it */
void far makeMouseBuffer(void)
{
	_AX = MOUSE_STATE_SIZE;
	geninterrupt(MOUSE);
	shared.value = _BX;
	shared.buffer = (unsigned)malloc(_BX);
}

/* ---- running the program */
/* lets the program run with GO, a function of the second module, until stop() there comes back; then says why it stopped */
void far run(void (far *go)(void))
{
	union REGS r;

	restoreFpu();
	if (setjmp(whenStopped) == 0)
		go();
	if (stopKind == PS_ENDED) {
		r.h.ah = DOS_EXIT_CODE;
		intdos(&r, &r);
		shared.exitCode = r.x.ax;
	}
	pspOfCaller = getPsp();
	shared.fpuType = hasFpu();
	setPsp(thisPsp);
	shared.stopKind = stopKind;
}

/* ---- expanded memory: TD.EXE's of EMS.C */
/* pages that all programs have together */
int far emsPagesInUse(void)
{
	struct emsHandle handles[255];
	struct emsHandle *h = handles;
	int count;
	int pages = 0;

	if (!shared.emsPresent)
		return 0;
	asm	mov	ax, ds
	asm	mov	es, ax
	asm	lea	di, handles
	asm	mov	ah, EMS_ALLHANDLES
	asm	int	EMS
	if (_AH)
		fatal("EMS error");
	asm	mov	count, bx
	while (count--) {
		asm	mov	bx, h
		asm	mov	ax, [bx + 2]		/* its pages */
		asm	add	pages, ax
		asm	add	h, 4
	}
	return pages;
}

/* a handler into both sets of vectors, the debugger's and the program's.
   match: in C this is `vectors[0][n] = vectors[1][n] = to'. Turbo C 2.01 stores the inner one as two numbers and loads ES:BX
   for the outer; the program loads ES:BX once and stores it twice. No form of C was found that gives that */
#define SET_BOTH(n, to) \
	asm	mov	bx, seg to; \
	asm	mov	es, bx; \
	asm	mov	bx, offset to; \
	asm	mov	word ptr DGROUP:vectors + (VECTORS + n) * 4 + 2, es; \
	asm	mov	word ptr DGROUP:vectors + (VECTORS + n) * 4, bx; \
	asm	mov	word ptr DGROUP:vectors + n * 4 + 2, es; \
	asm	mov	word ptr DGROUP:vectors + n * 4, bx;

#ifdef BC30
/* ---- the country's letters, for the comparisons of the debugger: DOS's tables of the characters from 80h on, since DOS 3.3 */
#define DOS_COUNTRY_CAPITALS 0x6504
#define DOS_COUNTRY_ORDER 0x6506
#define TABLE_HEAD	2		/* a table begins with its size */
struct {
	char kind;
	char far *table;
} dosData;				/* where DOS says that a table is */

void far * far _fmemcpy(void far *to, void far *from, unsigned n)	/* Turbo C 2.01's library has none */
{
	asm	push	ds
	asm	push	es
	asm	mov	cx, n
	asm	jcxz	done
	asm	cld
	asm	les	di, to
	asm	lds	si, from
	asm	rep	movsb
done:
	asm	pop	es
	asm	pop	ds
	return to;
}

void far fillCapitals(void)
{
	int c;

	for (c = 0; c < 128; c++)
		if (c >= 'a' && c <= 'z')
			shared.capitals[c] = c - ('a' - 'A');
		else
			shared.capitals[c] = c;
	asm	push	ds
	asm	pop	es
	asm	mov	ax, DOS_COUNTRY_CAPITALS
	asm	mov	bx, 0FFFFh		/* the code page and the country of now */
	asm	mov	cx, 5
	asm	mov	dx, bx
	asm	mov	di, offset DGROUP:dosData
	asm	int	21h
	_fmemcpy(shared.capitals + 128, dosData.table + TABLE_HEAD, 128);
}

void far fillOrder(void)
{
	asm	push	ds
	asm	pop	es
	asm	mov	ax, DOS_COUNTRY_ORDER
	asm	mov	bx, 0FFFFh
	asm	mov	cx, 5
	asm	mov	dx, bx
	asm	mov	di, offset DGROUP:dosData
	asm	int	21h
	_fmemcpy(shared.sortOrder, dosData.table + TABLE_HEAD, 256);
}
#endif

/* ---- what the debugger asks for with INT 3: the number is its AX. REALPART.C in ../ has the other side */
void far request(int number)
{
	switch (number) {
	case 0:				/* where the shared block is */
		debuggersTaskState.cx = FP_SEG((realPart far *)&shared);
		debuggersTaskState.bx = (unsigned)&shared;
		break;
	case 1:
		shared.answer = execProgram(shared.programName, shared.arguments, &shared.programPsp);
		break;
	case 2:
		freeProgram();
		break;
	case 3:
		makeProgramPsp();
		break;
	case 12:			/* the debugger ends, and the program stays */
		run(stayResident);
		break;
	case 4:
		if (firstRun) {
			firstRun = 0;
			if (!shared.noNmi) {
				SET_BOTH(INT_NMI, nmiHandler)
			}
		}
		run(resume);
		break;
	case 6:
		shared.answer = shell(shared.programName);
		break;
	case 7:
		memoryInformation();
		break;
	case 5:
		plantOverlayHook();
		break;
	case 8:
		makeMouseBuffer();
		break;
	case 9:
		hookMouse();
		break;
	case 10:
		saveMouseState();
		break;
	case 11:
		restoreMouseState();
		break;
	case 14:			/* INT 16h goes to the third module's hook */
		SET_BOTH(KEYBOARD, keyboardHook)
		oldHandler = getvect(KEYBOARD);
		biosKeysInterrupt.old = getvect(KEYBOARD);
		break;
	case 13: {			/* the BIOS's INT 16h, with the AX that the debugger has pushed */
		unsigned pushed;

		KERNEL_READ_LINEAR(tdTask, debuggersTaskState.ss, (unsigned long)debuggersTaskState.sp, sizeof pushed, &pushed);
		debuggersTaskState.sp += sizeof pushed;
		_AX = debuggersTaskState.flags;
		asm	push	ax
		_AX = pushed;
		asm	call	dword ptr DGROUP:biosKeysInterrupt + 6
		debuggersTaskState.ax = _AX;
		asm	pushf
		asm	pop	ax
		debuggersTaskState.flags = _AX;
		break;
	}
	case 15:			/* the handler that the program has for an interrupt */
		shared.place = shared.value < VECTORS ? vectors[1][shared.value] : getvect(shared.value);
		break;
#ifdef BC30
	case 20:			/* and another one for it */
		/* match: this is if (shared.value < VECTORS) vectors[1][shared.value] = shared.place; else setvect(shared.value, shared.place);
		   but the program takes setvect()'s arguments off with MOV SP, BP, which the compiler gives only in a function without
		   variables, and no such source was found that has it here */
		if (shared.value >= VECTORS)
			goto setNow;
		vectors[1][shared.value] = shared.place;
		asm	jmp	short set
setNow:
		asm	push	word ptr DGROUP:shared + 1ACh		/* .place */
		asm	push	word ptr DGROUP:shared + 1AAh
		asm	push	word ptr DGROUP:shared + 1A4h		/* .value */
		asm	call	far ptr _setvect
		asm	mov	sp, bp
set:
		break;
#endif
	case 16:
		shared.value = emsPagesInUse();
		break;
	case 17:			/* what the driver for hardware breakpoints is to call */
		shared.place = hardwareStopHandler;
		break;
#ifdef BC30
	case 18:
		fillCapitals();
		break;
	case 19:
		fillOrder();
		break;
#endif
	}
}

/* ---- the start */
/* 1 when there is an EMS driver: its name is in the header of its device, which is in the segment of its interrupt */
int far findEms(void)
{
	asm	push	di
	asm	push	si
	asm	mov	ah, DOS_GET_VECTOR
	asm	mov	al, EMS
	asm	int	DOS
	asm	mov	di, DEVICE_NAME
	asm	nosmart			/* match: the program's assembler left this LEA as it is */
	asm	lea	si, DGROUP:emsDevice
	asm	smart
	asm	mov	cx, DEVICE_NAME_LENGTH
	asm	cld
	asm	repe	cmpsb
	asm	jne	none
	asm	mov	ax, 1
	asm	jmp	short found
none:
	asm	mov	ax, 0
found:
	asm	pop	si
	asm	pop	di
}

/* a command to the driver for hardware breakpoints, the device TDHDEBUG; the first byte of its answer, or -1 */
static int near pascal driverCommand(int command, int driver)
{
	char request[28];
	char answer[20];

	request[0] = command;
	if (driver > 0 && _write(driver, request, sizeof request) != -1 && _read(driver, answer, 19) != -1)
		return answer[0];
	return -1;
}

/* starts the kernel, has it load TD286.EXE's protected-mode part as a task, and serves that task until it ends */
void far main(int argc, char **argv)
{
	int error;
	char tail[128];			/* the command line for the task */
	char *name;
	char *line;

	line = tail + 2;
	shared.segment = _DS;
#ifdef BC30
	{				/* the program's path is behind the environment */
		char far *p = MK_FP(*(unsigned far *)MK_FP(_psp, PSP_ENVIRONMENT), 0);
		char *to;

		to = diskPathOfProgram;
		name = to;
		while (*p)
			while (*p++)
				;
		p += 3;			/* the last zero and a count */
		while ((*to++ = *p++) != 0)
			;
	}
#else
	name = strlen(argv[0]) == 0 ? searchpath("TD286.EXE") : argv[0];
#endif
	tail[1] = tail[2] = 0;
	while (--argc) {
		char *argument;
		int number;

		argument = *++argv;
		number = atol(argument + 3);
		if ((*argument == '-' || *argument == '/') && (argument[1] == '-' || argument[1] == '/')) {
			switch (argument[2]) {
			case '?':
			case 'h':
				fatal(usage);
			case 's':
				shellRoom = number << 6;
				break;
			default:
				fatal("Bad flag: %s", argument);
			}
		} else {
			strcat(line, " ");
			strcat(line, *argv);
		}
	}
	strcat(line, "\r");
	tail[0] = strlen(line);
	takeInterrupt(&keyboardInterrupt);
	realDos = getvect(dosInterrupt.number);
	takeInterrupt(&dosInterrupt);
	saveEmulatorVectors();
	takeInterrupt(&stepInterrupt);
	takeInterrupt(&nmiInterrupt);
	giveInterruptBack(&nmiInterrupt);
	takeInterrupt(&breakpointInterrupt);
	{
		int driver;

		driver = open("TDHDEBUG", O_RDWR | O_BINARY);
		driverCommand(DRIVER_START, driver);
		saveVectors(0);
		saveVectors(1);
		driverCommand(DRIVER_END, driver);
		close(driver);
	}
	vectorsTaken++;
	detectCpu();
	detectFpu();
	shared.fpuType = hasFpu();
	_AH = DOS_ACTIVE_FLAG;
	geninterrupt(DOS);
	shared.dosActiveAt = MK_FP(_ES, _BX);
	shared.emsPresent = findEms();
	thisPsp = getPsp();
	startKernel();
	saveFpu();
	*(char far *)MK_FP(BIOS_SEGMENT, BIOS_PRINT_SCREEN) = 0;
	if (name == 0)
		fatal("Can't find TD286");
	if ((error = KERNEL_EXEC(name, 0L, tail, MK_FP(_envseg, 0), &tdTask)) != 0)
		fatal("Error %d loading %s into extended memory", error, name);
	tdSelector = KERNEL_CHECK_HANDLE(tdTask);
	for (;;) {
		switch (error = KERNEL_RUN_TASK(tdTask, 0)) {
		case TASK_ENDED:
			freeLostMemory();
			terminate(0);
		case TASK_INT3:
			KERNEL_READ_LINEAR(tdTask, tdSelector, 0L, sizeof debuggersTaskState, &debuggersTaskState);
			request(debuggersTaskState.ax);
			KERNEL_WRITE_LINEAR(tdTask, tdSelector, 0L, sizeof debuggersTaskState, &debuggersTaskState);
			break;
		default: {
			unsigned frame[3];	/* a stack frame of the task: BP, IP, CS */

			KERNEL_READ_LINEAR(tdTask, tdSelector, 0L, sizeof debuggersTaskState, &debuggersTaskState);
			while (debuggersTaskState.bp) {
				KERNEL_READ_LINEAR(tdTask, debuggersTaskState.ss, (unsigned long)debuggersTaskState.bp, sizeof frame, frame);
				printf("bp=%x ip=%x cs=%x\n", frame[0], frame[1], frame[2]);
				debuggersTaskState.bp = frame[0];
			}
			fatal("Error %d in protected mode task", error);
		}
		}
	}
}
