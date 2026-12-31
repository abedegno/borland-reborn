/* target: seg040 */
/* tprof: seg034 */
/* tdw: seg031_0000 */
/* td286: seg099 */
/* td286 bc30: seg103 */
/* opts: -mm -O -d -Y -Z */
/* tprof bc30: seg039 */
/* td bc30: seg039 */
/* tdw bc30: seg039_0000 */
/* tprofw bc30: seg031_0000 */
/* PROGMEM.C: the program's name, its end, and its memory. The memory is read and written through the target's routines: they
   are either those of this file or those of the link to TDREMOTE. TDW.EXE has DLLS.C's in place of those of this file, which ask
   WINDEBUG.DLL, and TD286.EXE those of the part in real mode */
#ifdef PROFILER
#define newNameWith	unusedNameWith	/* nothing calls the one here: TIMES.C has another newNameWith() */
#endif
#include <io.h>
#include <dos.h>
#include "PRIVATE.H"
#include "SYMBOLS.H"
#include "VIDEO.H"
#include "FILES.H"
#include "TARGET.H"
#include "RUN.H"
#include "HISTORY.H"
#include "PASUNITS.H"
#include "REMOTE.H"
#include "CONFIG.H"
#if defined(BC30) && defined(TDW)
#include "MSGWIN.H"
#endif
#if defined(BC30) && !defined(INSTALLER) && !defined(TDW)
#include "PROTECT.H"
extern unsigned screenParagraph;
#endif

/* variables that the headers declare */
#if !defined(PROFILER) && !defined(TD286) && (!defined(BC30) || defined(INSTALLER))
unsigned programPsp;		/* MAIN.C has it in Turbo Profiler, and RUN.C in TD286.EXE and from 3.0 on */
#endif
char *programCommand;
char exeFile;
address startPlace;
#ifndef TD286
#if defined(BC30) && !defined(INSTALLER)
unsigned far *selectors;
ONLY_HERE char stoppedInDll;
#else
#ifndef PROFILER
unsigned *selectors;
#endif
#endif
#endif
void far *currentDta;

#if defined(TDW) || defined(TD286) || defined(BC30) && !defined(INSTALLER)
/* LOADPROG.C was a part of this source there: see below */
#include "LOADPROG.H"
#endif

/* functions of TD386 that only this file uses; VECTORS.H has the others */
#define MONITOR_POKE		0xA
#define MONITOR_FREE_PSP	0x1A		/* CX: the program's PSP, DX: the debugger's */

#define DOS_FILES	20
#define EMS_FRAME	0x1000		/* paragraphs: 64 Kbytes */

/* linear addresses that a program finds other contents at than the debugger does */
#define VECTOR_BYTES	0xD0		/* the interrupt vectors that the debugger changes: VECTORS.C */
#define BIOS_VIDEO	0x449		/* 30 bytes: the BIOS's variables for the screen, as in videoState */
#define BIOS_VIDEO_END	0x467
#define BIOS_EGA	0x484		/* 12 bytes */
#define BIOS_EGA_END	0x490
#define BIOS_END_SEGMENT 0x50

#if (!defined(PROFILER) || defined(BC30)) && !defined(TD286)
int symbolsModuleHandle = 0;
#endif
char hasSymbolTable = 0;
char *path = 0;
static char defaultName[] = "td";
#if !defined(TDW) && !defined(TD286)
static address lowMemory = { 0x500, 0 };	/* where DOS begins. Before it are the vectors and the BIOS's variables */
#endif

/* how much memory the program has */
void far pascal programSize(int *kilobytes)
{
	address at;

	at.offset = PSP_END;
	at.segment = programPsp;
	*kilobytes = (unsigned)(readWord(&at) - programPsp) >> 6;
}

void far pascal setEditor(char *command)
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
	return &programCommand;
}

void far programIsLoaded(void)
{
	if (programState == PS_NONE)
		programState = PS_LOADED;
}

int far hasProgramName(void)
{
	return isLoaded() && programCommand && *programCommand;
}

char * far pascal newNameWith(char *extension)
{
	char *from, *name;

	if (hasProgramName())
		from = nameIn(path);
	else
		from = defaultName;
	name = newZeroed(strlen(from) + 5);
	if (name) {
		strcpy(name, from);
		changeExt(name, extension);
	}
	return name;
}

#if !defined(TDW) && !defined(TD286)
/* do what DOS would at the program's end: give back its memory and close its files */
void far freeProgram(void)
{
	int file;
	unsigned environment;

	environment = *(unsigned far *)MK_FP(programPsp, PSP_ENVIRONMENT);
	if (headerOfSymbols.flags & DF_OVERLAYS)
		freeUnitEms();
	if (environment)
		freemem(environment);
	setPsp(programPsp);
	for (file = 0; file < DOS_FILES; file++)
		_close(file);
	setPsp(ourPsp);
	freemem(programPsp);
#ifndef PROFILER
	suspendFiles();
	reopenFiles();
#endif
	freeLostMemory();
}

#endif

void far freeMonitorProgram(void)
{
	_CX = programPsp;
	_DX = ourPsp;
	_BX = MONITOR_FREE_PSP;
	geninterrupt(MONITOR);
}

void far unloadProgram(void)
{
	if (programPsp) {
		if (programState != PS_ENDED)
			(*target->endProgram)();
#if defined(BC30) && defined(TDW) && !defined(PROFILER)
		else
			leaveOwlDispatch();
#endif
#if !defined(TDW) && !defined(TD286)
		resetProgramVectors();
#endif
		switchToModule(0);
		setmem(&programPlace, sizeof(programPlace), 0);
		programPsp = pspNow = 0;
#ifndef PROFILER
		if (historyExists)
			clearHistory(1);
#endif
	}
	programState = PS_NONE;
}

#if !defined(TDW) && !defined(TD286)
static int near pascal isInEmsFrame(unsigned segment)
{
	return emsSegment && segment >= emsSegment && emsSegment + EMS_FRAME > segment;
}
#endif

#if !defined(TDW) && !defined(TD286) || defined(TD286) && defined(BC30)
#ifdef TD286
#define SCREEN_SEGMENT	screenParagraph		/* a real segment, for REALPART.C */
#else
#define SCREEN_SEGMENT	screenSegment
#endif
#if defined(TD286) || defined(BC30) && !defined(INSTALLER)	/* REALPART.C of TD286.EXE calls these three */
#define FOR_READHERE	far
#else
#define FOR_READHERE	near
static int near pascal overlapsScreen(address *from, int n);
static int near pascal readHidden(address *from, char *to);
static int near pascal writeHidden(address *to, char c);
#endif

/* is any of the N bytes in the screen's memory, whose contents are in program.cells now? Only the segment of FROM as it
   is written counts */
int FOR_READHERE pascal overlapsScreen(address *from, int n)
{
	address edge;
	address at;

	if (displayMode == DISPLAY_SWAP && from->segment >= SCREEN_SEGMENT) {
		at = *from;
		edge.segment = SCREEN_SEGMENT;
		edge.offset = ourScreen.rows * (COLUMNS * 2);
		if (compareAddresses(&at, &edge) < 0) {
			edge.offset = 0;
			at.offset += n;
			if (compareAddresses(&at, &edge) >= 0)
				return 1;
		}
	}
	return 0;
}

#endif

/* bytes that may not be what they seem are read one by one */
void far pascal readBlock(void *to, address *from, int n)
{
	address at;
#if !defined(TDW) && !defined(TD286)
	char inEms;
#endif

	at = *from;
#if !defined(TDW) && !defined(TD286)
	if (linkOpen || monitorRuns || overlapsScreen(from, n) || compareAddresses(from, &lowMemory) <= 0)
#endif
		while (n--) {
			*((char *)to)++ = readByte(&at);
			at.offset++;
		}
#if !defined(TDW) && !defined(TD286)
	else {
		if ((inEms = isInEmsFrame(from->segment)) != 0)
			restoreEmsMap();
		farMemmove(to, *(char far **)from, n);
		if (inEms)
			saveEmsMap();
	}
#endif
}

void far pascal writeBlock(void *from, address *to, int n)
{
	address at;
#if !defined(TDW) && !defined(TD286)
	char inEms;
#endif

	at = *to;
#if !defined(TDW) && !defined(TD286)
	if (linkOpen || monitorRuns || overlapsScreen(to, n) || compareAddresses(to, &lowMemory) <= 0)
#endif
		while (n--) {
			writeByte(&at, *((char *)from)++);
			at.offset++;
		}
#if !defined(TDW) && !defined(TD286)
	else {
		if ((inEms = isInEmsFrame(to->segment)) != 0)
			restoreEmsMap();
		farMemmove(*(char far **)to, from, n);
		if (inEms)
			saveEmsMap();
	}
#endif
}

int far pascal peekMonitor(address *from)
{
	_DI = from->offset;
	_ES = from->segment;
	_BX = MONITOR_PEEK;
	geninterrupt(MONITOR);
	return _AL;
}

void far pascal pokeMonitor(address *to, char c)
{
	_DI = to->offset;
	_ES = to->segment;
	_BX = MONITOR_POKE;
	_AL = c;
	geninterrupt(MONITOR);
}

char far pascal readByte(address *from)
{
	return (*target->readByte)(from);
}

#if !defined(TDW) && !defined(TD286) || defined(TD286) && defined(BC30)
/* a byte that the debugger has changed for itself; the program's is in a copy.
   bug (read, not run): the first byte of each of the two parts, 0000:0449 (the video mode) and 0000:0484 (the last row), is
   left out, here and in writeHidden(). It is read and written where the debugger has its own */
int FOR_READHERE pascal readHidden(address *from, char *to)
{
	long at;
#ifdef TD286
	void far *vector;
	char *bytes = (char *)&vector;
#endif

	if (from->segment < BIOS_END_SEGMENT) {
		at = from->offset + ((long)from->segment << 4);
		if (at < VECTOR_BYTES)
#ifdef TD286
		{
			vector = vectorOfProgram(at >> 2);
			*to = bytes[(unsigned)(at % 4)];
		}
#else
			*to = ((char *)programVectors)[(unsigned)at];
#endif
		else if (at > BIOS_VIDEO && at < BIOS_VIDEO_END)
			*to = ((char *)&screenOfProgram.mode - BIOS_VIDEO)[(unsigned)at];
		else if (at > BIOS_EGA && at < BIOS_EGA_END)
			*to = (&screenOfProgram.lastRow - BIOS_EGA)[(unsigned)at];
		else
			return 0;
		return 1;
	}
	return 0;
}

#endif

#if !defined(TDW) && !defined(TD286) && (!defined(BC30) || defined(INSTALLER))
#include "READHERE.H"
#endif

#if !defined(TDW) && !defined(TD286) || defined(TD286) && defined(BC30)
/* bug (read, not run): nothing checks for BIOS_EGA_END, so that what is meant for an address from 0000:0490 on, with a
   segment below 50h, is written into the debugger's own data, and the program's memory stays as it was */
int FOR_READHERE pascal writeHidden(address *to, char c)
{
	long at;
#ifdef TD286
	void far *vector;
	char *bytes = (char *)&vector;
#endif

	if (to->segment < BIOS_END_SEGMENT) {
		at = to->offset + ((long)to->segment << 4);
		if (at < VECTOR_BYTES)
#ifdef TD286
		{
			vector = vectorOfProgram(at >> 2);
			bytes[(unsigned)(at % 4)] = c;
			setVectorOfProgram(at >> 2, vector);
		}
#else
			((char *)programVectors)[(unsigned)at] = c;
#endif
		else if (at > BIOS_VIDEO && at < BIOS_VIDEO_END)
			((char *)&screenOfProgram.mode - BIOS_VIDEO)[(unsigned)at] = c;
		else if (at > BIOS_EGA)
			(&screenOfProgram.lastRow - BIOS_EGA)[(unsigned)at] = c;
		else
			return 0;
		return 1;
	}
	return 0;
}

#endif

#if defined(BC30) && !defined(TDW) && !defined(TD286) && !defined(INSTALLER)
#include "READHERE.H"
#endif

#if !defined(TDW) && !defined(TD286)
void far pascal writeHere(address *to, char c)
{
	char inEms;
	int at;

	if ((inEms = isInEmsFrame(to->segment)) != 0)
		restoreEmsMap();
	if (overlapsScreen(to, 1)) {
		at = (to->segment << 4) + to->offset - (screenSegment << 4);
		((char far *)screenOfProgram.cells)[at] = c;
	} else if (!writeHidden(to, c)) {
		if (monitorRuns)
			pokeMonitor(to, c);
		else
			**(char far **)to = c;
	}
	if (inEms)
		saveEmsMap();
}

#endif

int far pascal readWord(address *from)
{
	int word;

	readBlock(&word, from, sizeof(int));
	return word;
}

void far pascal writeByte(address *to, char c)
{
	(*target->writeByte)(to, c);
}

#if defined(TDW) || defined(TD286)
#include "LOADPROG.C"
#endif

#if defined(PROFILER) && !defined(BC30)
#define BY_PLACE			/* two ways to write a place are the same place */
#endif
#ifdef TD286
#define BY_PLACE
#endif
#ifdef BY_PLACE
/* the same place written in two ways is one place. -1, 0 or 1 */
int far pascal compareAddresses(address *a, address *b)
{
	long d;

	d = ((unsigned long)a->segment << 4) + a->offset - (((unsigned long)b->segment << 4) + b->offset);
	if (d < 0)
		return -1;
	return d > 0 ? 1 : 0;
}
#else
/* by segment first, and then by offset: the same place written in two ways is two places. -1, 0 or 1.
   bug (read, not run): the difference of the segments is taken as a signed number, so two segments that are 8000h or more
   apart come out the wrong way round: A000:0000 is below 0000:0500 */
int far pascal compareAddresses(address *a, address *b)
{
	int d;

	d = a->segment - b->segment;
	if (!d) {
		if (a->offset > b->offset)
			d = 1;
		else if (a->offset < b->offset)
			d = -1;
	}
	if (d < 0)
		return -1;
	return d > 0 ? 1 : 0;
}
#endif
