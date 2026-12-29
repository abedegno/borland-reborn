/* target: seg040 */
/* opts: -mm -O -d -Y -Z */
/* PROGMEM.C: the program's name, its end, and its memory. The memory is read and written through the target's routines: they
   are either those of this file or those of the link to TDREMOTE */
#include <dos.h>
#include "TD.H"
#include "B1.H"
#include "E1.H"
#include "C1.H"
#include "C2.H"

/* functions of TD386, in BX */
#define MONITOR			0xFF
#define MONITOR_PEEK		9		/* AL = the byte at ES:DI in the program's memory */
#define MONITOR_POKE		0xA
#define MONITOR_FREE_PSP	0x1A		/* CX: the program's PSP, DX: the debugger's */

#define DOS_FILES	20
#define PSP_MEMORY_END	2		/* offsets in the PSP */
#define PSP_ENVIRONMENT	0x2C
#define EMS_FRAME	0x1000		/* paragraphs: 64 Kbytes */

/* linear addresses that a program finds other contents at than the debugger does */
#define VECTOR_BYTES	0xD0		/* the interrupt vectors that the debugger changes: VECTORS.C */
#define BIOS_VIDEO	0x449		/* 30 bytes: the BIOS's variables for the screen, as in videoState */
#define BIOS_VIDEO_END	0x467
#define BIOS_EGA	0x484		/* 12 bytes */
#define BIOS_EGA_END	0x490
#define BIOS_END_SEGMENT 0x50

typedef struct {
	void (far *unknown0[4])(void);
	void (far *endProgram)(void);
	void (far *unknown5[4])(void);
	char (far pascal *readByte)(address *from);
	void (far pascal *writeByte)(address *to, char c);
} targetRoutines;			/* one table for a program here, one for a remote one */
extern targetRoutines *target;

extern char monitorRuns;
extern unsigned programPsp, ownPsp, currentPsp;
extern char *commandLine;		/* 9CF8h: the program and its arguments, as they were typed */
extern char *path;			/* 5DA7h: the program's */
extern char editor[];			/* 2FE5h: the configuration's command for the editor */
extern int historyExists;		/* 9366h (ovr108) */
extern void interrupt (far *programVectors[])();

int _close(int file);
void far restoreEmsMap(void);
void far pascal changeExt(char *name, char *extension);	/* FILENAME.C */
void far saveEmsMap(void);				/* EMS.C */
void far resetProgramVectors(void);			/* VECTORS.C */
void far freeLostMemory(void);				/* TOOLS.C */
void far suspendFiles(void);
void far reopenFiles(void);				/* tells the windows that show the program's data */
void far pascal clearHistory(int show);				/* clears the execution history */
void far freeUnitEms(void);				/* gives back the program's EMS for overlays */

static char defaultName[] = "td";
static address lowMemory = { 0x500, 0 };	/* where DOS begins. Before it are the vectors and the BIOS's variables */

/* how much memory the program has */
void far pascal programSize(register int *kilobytes)
{
	address at;

	at.offset = PSP_MEMORY_END;
	at.segment = programPsp;
	*kilobytes = (unsigned)(readWord(&at) - programPsp) >> 6;
}

void far pascal setEditor(register char *command)
{
	strcpy(editor, command);
}

static int near isLoaded(void)
{
	return programState != PS_NONE;
}

int far programCanRun(void)
{
	return isLoaded() && programState != PS_ENDED;
}

char * far programPath(void)
{
	return path;
}

char ** far commandLineAt(void)
{
	return &commandLine;
}

void far programIsLoaded(void)
{
	if (programState == PS_NONE)
		programState = PS_LOADED;
}

int far hasProgramName(void)
{
	return isLoaded() && commandLine && *commandLine;
}

char * far pascal newNameWith(char *extension)
{
	register char *from, *name;

	if (hasProgramName())
		from = nameIn(path);
	else
		from = defaultName;
	if ((name = newZeroed(strlen(from) + 5)) != 0) {
		strcpy(name, from);
		changeExt(name, extension);
	}
	return name;
}

/* do what DOS would at the program's end: give back its memory and close its files */
void far freeProgram(void)
{
	register int file;
	register unsigned environment;

	environment = *(unsigned far *)MK_FP(programPsp, PSP_ENVIRONMENT);
	if (debugInfo.flags & DF_OVERLAYS)
		freeUnitEms();
	if (environment)
		freemem(environment);
	setPsp(programPsp);
	for (file = 0; file < DOS_FILES; file++)
		_close(file);
	setPsp(ownPsp);
	freemem(programPsp);
	suspendFiles();
	reopenFiles();
	freeLostMemory();
}

void far freeMonitorProgram(void)
{
	_CX = programPsp;
	_DX = ownPsp;
	_BX = MONITOR_FREE_PSP;
	geninterrupt(MONITOR);
}

void far unloadProgram(void)
{
	if (programPsp) {
		if (programState != PS_ENDED)
			(*target->endProgram)();
		resetProgramVectors();
		switchToModule(0);
		setmem(&currentPlace, sizeof(currentPlace), 0);
		programPsp = currentPsp = 0;
		if (historyExists)
			clearHistory(1);
	}
	programState = PS_NONE;
}

static int near pascal isInEmsFrame(register unsigned segment)
{
	return emsSegment && segment >= emsSegment && emsSegment + EMS_FRAME > segment;
}

/* is any of the N bytes in the screen's memory, whose contents are in program.cells now? Only the segment of FROM as it
   is written counts */
static int near pascal overlapsScreen(register address *from, register int n)
{
	address edge;
	address at;

	if (displayMode == DISPLAY_SWAP && from->segment >= screenSegment) {
		at = *from;
		edge.segment = screenSegment;
		edge.offset = own.rows * (COLUMNS * 2);
		if (compareAddresses(&at, &edge) < 0) {
			edge.offset = 0;
			at.offset += n;
			if (compareAddresses(&at, &edge) >= 0)
				return 1;
		}
	}
	return 0;
}

/* bytes that may not be what they seem are read one by one */
void far pascal readBlock(register void *to, register address *from, int n)
{
	address at;
	char inEms;

	at = *from;
	if (linkOpen || monitorRuns || overlapsScreen(from, n) || compareAddresses(from, &lowMemory) <= 0)
		while (n--) {
			*((char *)to)++ = readByte(&at);
			at.offset++;
		}
	else {
		if ((inEms = isInEmsFrame(from->segment)) != 0)
			restoreEmsMap();
		farMemmove(to, *(char far **)from, n);
		if (inEms)
			saveEmsMap();
	}
}

void far pascal writeBlock(void *from, register address *to, register int n)
{
	address at;
	char inEms;

	at = *to;
	if (linkOpen || monitorRuns || overlapsScreen(to, n) || compareAddresses(to, &lowMemory) <= 0)
		while (n--) {
			writeByte(&at, *((char *)from)++);
			at.offset++;
		}
	else {
		if ((inEms = isInEmsFrame(to->segment)) != 0)
			restoreEmsMap();
		farMemmove(*(char far **)to, from, n);
		if (inEms)
			saveEmsMap();
	}
}

int far pascal peekMonitor(register address *from)
{
	_DI = from->offset;
	_ES = from->segment;
	_BX = MONITOR_PEEK;
	geninterrupt(MONITOR);
	return _AL;
}

void far pascal pokeMonitor(register address *to, register char c)
{
	_DI = to->offset;
	_ES = to->segment;
	_BX = MONITOR_POKE;
	_AL = c;
	geninterrupt(MONITOR);
}

char far pascal readByte(register address *from)
{
	return (*target->readByte)(from);
}

/* a byte that the debugger has changed for itself; the program's is in a copy.
   bug: the first byte of each of the two parts, 0000:0449 (the video mode) and 0000:0484 (the last row), is left out, here
   and in writeHidden(). It is read and written where the debugger has its own */
static int near pascal readHidden(register address *from, register char *to)
{
	long at;

	if (from->segment < BIOS_END_SEGMENT) {
		at = from->offset + ((long)from->segment << 4);
		if (at < VECTOR_BYTES)
			*to = ((char *)programVectors)[(unsigned)at];
		else if (at > BIOS_VIDEO && at < BIOS_VIDEO_END)
			*to = ((char *)&program.mode - BIOS_VIDEO)[(unsigned)at];
		else if (at > BIOS_EGA && at < BIOS_EGA_END)
			*to = (&program.lastRow - BIOS_EGA)[(unsigned)at];
		else
			return 0;
		return 1;
	}
	return 0;
}

char far pascal readHere(register address *from)
{
	char c;
	char inEms;
	register int at;

	if ((inEms = isInEmsFrame(from->segment)) != 0)
		restoreEmsMap();
	if (overlapsScreen(from, 1)) {
		at = (from->segment << 4) + from->offset - (screenSegment << 4);
		c = ((char far *)program.cells)[at];
	} else if (!readHidden(from, &c)) {
		if (monitorRuns)
			c = peekMonitor(from);
		else
			c = **(char far **)from;
	}
	if (inEms)
		saveEmsMap();
	return c;
}

/* bug: nothing checks for BIOS_EGA_END, so that what is meant for an address from 0000:0490 on, with a segment below 50h, is
   written into the debugger's own data, and the program's memory stays as it was */
static int near pascal writeHidden(register address *to, char c)
{
	long at;

	if (to->segment < BIOS_END_SEGMENT) {
		at = to->offset + ((long)to->segment << 4);
		if (at < VECTOR_BYTES)
			((char *)programVectors)[(unsigned)at] = c;
		else if (at > BIOS_VIDEO && at < BIOS_VIDEO_END)
			((char *)&program.mode - BIOS_VIDEO)[(unsigned)at] = c;
		else if (at > BIOS_EGA)
			(&program.lastRow - BIOS_EGA)[(unsigned)at] = c;
		else
			return 0;
		return 1;
	}
	return 0;
}

void far pascal writeHere(register address *to, char c)
{
	char inEms;
	register int at;

	if ((inEms = isInEmsFrame(to->segment)) != 0)
		restoreEmsMap();
	if (overlapsScreen(to, 1)) {
		at = (to->segment << 4) + to->offset - (screenSegment << 4);
		((char far *)program.cells)[at] = c;
	} else if (!writeHidden(to, c)) {
		if (monitorRuns)
			pokeMonitor(to, c);
		else
			**(char far **)to = c;
	}
	if (inEms)
		saveEmsMap();
}

int far pascal readWord(register address *from)
{
	int word;

	readBlock(&word, from, sizeof(int));
	return word;
}

void far pascal writeByte(register address *to, char c)
{
	(*target->writeByte)(to, c);
}

/* by segment first, and then by offset: the same place written in two ways is two places. -1, 0 or 1 */
int far pascal compareAddresses(register address *a, register address *b)
{
	int d;

	if ((d = a->segment - b->segment) == 0) {
		if (a->offset > b->offset)
			d = 1;
		else if (a->offset < b->offset)
			d = -1;
	}
	if (d < 0)
		return -1;
	return d > 0 ? 1 : 0;
}
