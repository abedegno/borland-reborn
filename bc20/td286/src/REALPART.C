/* td286: seg118 */
/* td286 bc30: seg125 */
/* REALPART.C: the part of the debugger that stays in real mode, and the program's memory. The program that is debugged is a
   real-mode program, so the part of TD286.EXE in front of the protected-mode image loads it, runs it and catches its
   interrupts. The debugger asks that part with INT 3 and the number of a request in AX; arguments and answers are in a block
   of real memory that both can reach (realPart, PROTECT.H). These functions stand where TD.EXE has LOADPROG.C, PROGMEM.C and
   the switch of SWITCH.C.
   Read in the part in real mode (TD286L, the first 57AAh bytes of the file): the table of its request handler and what each
   entry does, which the list below says. Its block is in its DGROUP, and its handlers are TD.EXE's of HANDLERS.C and
   SWITCH.C, compiled there once more */
#include <dos.h>
#include "PROTECT.H"
#include "LISTS.H"
#include "MEMORY.H"
#include "EMS.H"
#include "FILES.H"
#include "RUN.H"
#include "LOADPROG.H"
#include "OVERLAYS.H"
#include "HWBREAK.H"
#include "VECTORS.H"
#include "CONFIG.H"

/* requests to the part in real mode */
#define RP_START		0	/* gives the block's address in CX:BX */
#define RP_LOAD			1	/* programName, arguments: answer, programPsp. TD.EXE's execProgram() there */
#define RP_FREE			2	/* its freeProgram() */
#define RP_NEW_PSP		3	/* its makeProgramPsp() */
#define RP_RUN			4	/* its resume(); when the program has stopped: stopKind, exitCode, hasFpu */
#define RP_HOOK_OVERLAYS	5	/* pointer: its plantHookHere() */
#define RP_SHELL		6	/* programName: answer */
#define RP_MEMORY		7	/* ownPsp, programPsp, memoryEnd, largest, vectorChanged */
#define RP_MOUSE_SIZE		8	/* INT 33h, AX = 15h: value is the size of the driver's state, and buffer memory for it */
#define RP_MOUSE_HOOK		9	/* INT 33h, AX = 14h: the handler there gets the driver's events */
#define RP_MOUSE_READ		10	/* INT 33h, AX = 16h: the state to buffer */
#define RP_MOUSE_WRITE		11	/* INT 33h, AX = 17h: the state from buffer */
#define RP_RESIDENT		12	/* lets the program run and ends the debugger, which stays in memory (DOS's function 31h) */
#define RP_KEYBOARD_BIOS	13	/* calls the BIOS's INT 16h with the AX that the caller has pushed, and takes that word off
					   its stack; AX and the flags come back. KEYHOOK.C makes this request, not this file */
#define RP_KEYBOARD_HOOK	14	/* INT 16h goes to the handler there, for the program and for the debugger */
#define RP_VECTOR		15	/* value: place, from the program's vectors below 34h, else DOS's */
#define RP_EMS_PAGES		16	/* value: the pages of all handles (INT 67h, AH = 4Dh) */
#define RP_HARDWARE_HANDLER	17	/* place: hardwareStopHandler() there, which the driver for hardware breakpoints calls */

#define DOS			0x21
#define DOS_FREE		0x49
#define DOS_VERSION		0x30
#define KERNEL_SELECTOR		0xE803	/* the kernel's: CX selectors for the 64 KB at the address SI:BX; DX = 0 */
#define EMS_FRAME		0x1000	/* paragraphs of the page frame */
#define EMS_PAGE		16	/* KB */
#define KB(paragraphs)		((paragraphs) >> 6)
#define KEPT			32	/* selectors that selectorInProgram() keeps */

/* match: the compiler puts these in the order of a sum over their names */
char monitorRuns;			/* TD386 cannot run under this debugger: nothing sets it, so it stays 0 (read) */
list *segmentsInProgram;		/* real segments, and at the same place in the other list the selector of each */
realPart far *real;
list *keptSelectors;

/* TD.EXE has it in the start-up module. Here it does nothing. TOOLS.C would make it an interrupt's handler if hasNumberedCalls were set;
   a handler would have to end with IRET, not with a far return as this one does (read) */
void far numberedCall(void)
{
}

/* nothing uses it, and what it was is not known */
void far unusedCall(void)
{
}

/* asks the part in real mode */
static void near pascal request(int number)
{
	_AX = number;
	geninterrupt(3);
}

void far pascal askRealPart(int number)
{
	request(number);
}

/* a new selector for the 64 KB at a segment of real mode */
unsigned far pascal selectorFor(unsigned segment)
{
	unsigned high, low;

	high = segment >> 12;
	low = segment << 4;
	_AX = KERNEL_SELECTOR;
	_CX = 1;
	_DX = 0;
	_SI = high;
	_BX = low;
	geninterrupt(DOS);
	/* match: the selector is in AX, with no return */
}

/* the same, but the last KEPT are kept, and found again for the same segment */
unsigned far pascal selectorInProgram(unsigned segment)
{
	unsigned n;

	n = findItem(segmentsInProgram, (void *)segment);
	if (n == 0) {
		if (listCount(keptSelectors) == KEPT) {
			_ES = (unsigned)listItem(keptSelectors, KEPT);
			_AH = DOS_FREE;
			geninterrupt(DOS);
		}
		n = selectorFor(segment);
		pushAndForget(keptSelectors, (void *)n, KEPT);
		pushAndForget(segmentsInProgram, (void *)segment, KEPT);
	} else
		n = (unsigned)listItem(keptSelectors, n);
	return n;
}

/* the functions of FARMEM.C for an address in the program */
void far pascal fillHere(void far *to, char c, int n)
{
	farMemset(MK_FP(selectorInProgram(FP_SEG(to)), FP_OFF(to)), c, n);
}

void far pascal moveHere(void far *to, void far *from, int n)
{
	farMemmove(MK_FP(selectorInProgram(FP_SEG(to)), FP_OFF(to)), MK_FP(selectorInProgram(FP_SEG(from)), FP_OFF(from)), n);
}

int far pascal loadHere(int file, void far *to, long n)
{
	return farRead(file, MK_FP(selectorInProgram(FP_SEG(to)), FP_OFF(to)), n);
}

int far pascal storeHere(int file, void far *from, long n)
{
	return farWrite(file, MK_FP(selectorInProgram(FP_SEG(from)), FP_OFF(from)), n);
}

static int near pascal isInEmsFrame(unsigned segment)
{
	return emsFrame && segment >= emsFrame && emsFrame + EMS_FRAME > segment;
}

/* a byte of the program */
char far pascal readHere(address *from)
{
	char c;
	char inEms;

	if ((inEms = isInEmsFrame(from->segment)) != 0)
		restoreEmsMap();
	c = *(char far *)MK_FP(selectorInProgram(from->segment), from->offset);
	if (inEms)
		saveEmsMap();
	return c;
}

void far pascal writeHere(address *to, char c)
{
	char inEms;

	if ((inEms = isInEmsFrame(to->segment)) != 0)
		restoreEmsMap();
	*(char far *)MK_FP(selectorInProgram(to->segment), to->offset) = c;
	if (inEms)
		saveEmsMap();
}

/* finds the block, and the things in real memory that it points to */
void far startRealPart(void)
{
	keptSelectors = newList(KEPT);
	segmentsInProgram = newList(KEPT);
	request(RP_START);
	((address *)&real)->offset = _BX;
	((address *)&real)->segment = selectorFor(_CX);
	dosActive = MK_FP(selectorFor(FP_SEG(real->dosActiveAt)), FP_OFF(real->dosActiveAt));
}

/* the program's registers as they are now */
void far fetchRegisters(void)
{
	regsOfDebuggee = real->registers;
	savedFpu = real->fpu;
}

/* lets the program run until it stops for a reason that the debugger is to see */
static void near run(int how)
{
	real->registers = regsOfDebuggee;
	real->fpu = savedFpu;
	for (;;) {
		restoreEmsMap();
		if (!reloadingPart && !callRuns)
			activateHardwareBreaks();
		request(how);
		programState = real->stopKind;
		codeAtExit = real->exitCode;
		hardwareIndex = real->hardwareBreak;
		saveEmsMap();
		switch (programState) {
		case PS_OVERLAY:
			overlayEvent((int)real->registers.eax, real->registers.es, (unsigned)real->registers.ebx);
			continue;
		}
		break;
	}
	stopHardwareBreaks();
	fetchRegisters();
}

void far runInRealMode(void)
{
	run(RP_RUN);
}

void far stayResident(void)
{
	run(RP_RESIDENT);
}

/* has the program's overlay manager report what it does */
void far pascal plantHookHere(void far *hook)
{
	real->pointer = hook;
	request(RP_HOOK_OVERLAYS);
}

/* ends the program and gives its memory back */
void far freeProgram(void)
{
	request(RP_FREE);
	fetchRegisters();
}

/* loads a program and gives the segment of its PSP; 0, or what went wrong (LOAD_ or a number of DOS) */
int far execProgram(char *name, char *arguments, unsigned *psp)
{
	int answer;

	farStrcpy(real->programName, name);
	farStrcpy(real->arguments, arguments);
	request(RP_LOAD);
	*psp = real->programPsp;
	if ((answer = real->answer) == 0) {
		suspendFiles();
		reopenFiles();
		fetchRegisters();
	}
	return answer;
}

void far makeRealPsp(void)
{
	request(RP_NEW_PSP);
	fetchRegisters();
}

int far realExitCode(void)
{
	return real->exitCode;
}

int far realShell(char *command)
{
	farStrcpy(real->programName, command);
	request(RP_SHELL);
	return real->answer;
}

/* who has how much memory, for "Get info" */
void far getMemoryInfo(memoryInfo *to)
{
	request(RP_MEMORY);
	to->dos = KB(real->ownPsp);
	to->debugger = KB(real->programPsp - real->ownPsp);
	to->symbols = 0;
	to->program = programState == PS_ENDED ? 0 : KB(real->memoryEnd - real->programPsp - real->largest);
	to->available = KB(real->largest);
	to->hasEms = emsSegment != 0;
	if (to->hasEms) {
		to->emsDos = usedEms * EMS_PAGE;
		to->emsDebugger = ownPages * EMS_PAGE;
		to->emsProgram = (emsPagesInUse() - (usedEms + ownPages)) * EMS_PAGE;
		to->emsAvailable = emsPagesFree() * EMS_PAGE;
	}
	to->dosVersion = bdos(DOS_VERSION, 0, 0);
	to->hardware = hasHardware;
	farMemmove(to->vectorChanged, real->vectorChanged, VECTORS);
}

/* the coprocessor as the part in real mode found it after the last run: 0 none, 1 the program's emulator, else _8087 + 1 */
int far realFpuType(void)
{
	return real->fpuType;
}

/* the state of the mouse driver, which is a real-mode program */
void far writeRealMouse(void *from, int n)
{
	farMemmove(MK_FP(FP_SEG(real), real->buffer), from, n);
	real->value = n;
	request(RP_MOUSE_WRITE);
}

void far readRealMouse(void *to, int n)
{
	real->value = n;
	request(RP_MOUSE_READ);
	farMemmove(to, MK_FP(FP_SEG(real), real->buffer), n);
}

int far realMouseStateSize(void)
{
	request(RP_MOUSE_SIZE);
	return real->value;
}

/* EMS pages that all programs have together */
int far realEmsPagesInUse(void)
{
	request(RP_EMS_PAGES);
	return real->value;
}

void far hookRealMouse(void)
{
	request(RP_MOUSE_HOOK);
}

void far hookRealKeyboard(void)
{
	request(RP_KEYBOARD_HOOK);
}

/* the handler in real mode that the driver for hardware breakpoints is to call */
void far * far realHardwareHandler(void)
{
	request(RP_HARDWARE_HANDLER);
	return real->place;
}

char far * far realBreakFlag(void)
{
	return &real->breakHit;
}

/* the handler that the program has for an interrupt */
void far * far vectorOfProgram(int number)
{
	real->value = number;
	request(RP_VECTOR);
	return real->place;
}

void far optionsToRealPart(void)
{
	real->noNmi = noNmi;
	real->interruptShifts = interruptShifts;
	real->interruptKey = interruptKey;
}

void far setRealDriverFlag(unsigned segment)
{
	real->driverFlagSegment = segment;
}

char far * far realArea(void)
{
	return real->area;
}
