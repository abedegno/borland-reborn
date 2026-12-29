/* td286l: 005B */
/* td286l part: 0002-0400 */
/* td286l opts: -mm -O -Z -B -Tm5 */
/* td286l data: _DATA=00EC */
/* TD286L.C: the main module of TD286L, the part of the debugger that stays in real mode. So far its first 18 functions: the
   memory that the program has left behind is given back to DOS, the interrupt vectors, reading and writing far memory, the
   PSP, and the end of the program. The first three are TD.EXE's of TOOLS.C, changed: the block's head is read with movedata(),
   there is no other machine and no TD386 to ask, and the program's PSP is the one in the block that the two halves share
   (realPart, PROTECT.H). The four for far memory are TD.EXE's of FARMEM.C. Behind these the module has the kernel's start, files,
   the program, the mouse, the requests of INT 3 and main(): not written yet. Until then the module's variables are only
   declared here; its data begin at DS:00A0.
   The module is compiled through the assembler, with several passes (-B -Tm5): only so are the jumps to the end of
   freeLostMemory() short where they can be (proved). So it has inline assembler further down.
   Inferred: the name of the file, the names of the functions that TD.EXE does not have, and of the variables */
#include <dos.h>
#include <stdarg.h>
#include "PROTECT.H"

#define DOS_VERSION	0x30
#define DOS_LIST	0xC3		/* in segment 0: the segment of DOS's own data */

#define PSP_ENVIRONMENT	0x2C		/* in a PSP: the segment of its environment */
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

extern unsigned ourPsp;
/* match: these are the module's own; they are only declared as long as the part of it that is written has no line for its _BSS */
extern handler emulatorVectors[EMULATOR_LAST - EMULATOR_FIRST + 1];
extern handler vectors[][VECTORS];	/* whole tables of vectors, by the number of the set */
extern unsigned pspInDos;		/* the PSP that DOS was last told */
extern unsigned callersPsp;		/* DOS's PSP when the request to run came */
extern char vectorsTaken;		/* the interrupts below are ours */
extern char freesItself;		/* at the end the program's own memory is given back by hand */
extern char isResident;			/* the program was left in memory, and the debugger ends */
/* the interrupts that are taken while the debugger runs, with the handlers of the module behind this one and of the keyboard
   hook; in this order in the data */
extern struct hook stepHook, breakpointHook, nmiHook, keyboardHook, dosHook, biosKeysHook;
/* the kernel stubs' (AIKERNEL.ASM): the segment of the kernel that was loaded from the program's own file */
extern unsigned far KERNEL_SEG_BOUND;
extern realPart shared;			/* the block of PROTECT.H; the debugger gets its address with request 0 */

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
					if (b.owner == ourPsp)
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
		emulatorVectors[n - EMULATOR_FIRST] = getvect(n);
}

/* and sets them again, if they were kept */
void far restoreEmulatorVectors(void)
{
	int n;

	if (emulatorVectors[0])
		for (n = EMULATOR_FIRST; n <= EMULATOR_LAST; n++)
			setvect(n, emulatorVectors[n - EMULATOR_FIRST]);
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

	if (psp != pspInDos) {
		pspInDos = psp;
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
		giveInterruptBack(&keyboardHook);
		giveInterruptBack(&dosHook);
		giveInterruptBack(&biosKeysHook);
		giveInterruptBack(&stepHook);
		giveInterruptBack(&nmiHook);
		giveInterruptBack(&breakpointHook);
	}
	if (freesItself) {
		freemem(*(unsigned far *)MK_FP(ourPsp, PSP_ENVIRONMENT));
		freemem(ourPsp);
		setPsp(callersPsp);
	} else {
		setPsp(ourPsp);
		if (isResident) {
			freemem(*(unsigned far *)MK_FP(ourPsp, PSP_ENVIRONMENT));
			freemem(ourPsp);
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
