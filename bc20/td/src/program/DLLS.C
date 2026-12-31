/* target: seg047 */
/* tdw: seg036_0DE6 */
/* opts: -mm -O -d -Y -Z -B -Tm5 */
/* td bc30: seg048 */
/* tprof bc30: seg008 */
/* tdw bc30: seg046_10F4 */
/* tprofw bc30: seg004_0000 */
/* match: -B, though nothing here needs TASM: the relocations of TD.EXE are in the order that TASM gives them */
/* DLLS.C: the modules of a Windows program: the program itself and its libraries. The other side of the link tells when
   Windows loads one and drops one (REMOTE.C), and is asked for everything that only Windows knows. In TDW.EXE that is DEBUG.C,
   which asks WINDEBUG.DLL, and the routines of the local target are here. Modules are numbered from 1 */
#include "FILES.H"
#include "WINPROG.H"
#include "REMOTE.H"
#include "TOOLS.H"
#ifdef BC30
#include "LOADPROG.H"
#ifdef PROFILER
#include "SYMBOLS.H"
#include "MAINCMDS.H"
#include "AREAS.H"
#endif
#endif
#ifdef TDW
#include "CONFIG.H"
#include "LOADPROG.H"
#include "SYMLOAD.H"
#include "WINDEBUG.H"
#include "WINSELF.H"
#include "VECTORS.H"
#include "WINAPI.H"
#ifdef PROFILER
#include "AREALIST.H"
#include "TIMER.H"
#endif
#ifdef BC30
#include "MSGWIN.H"
#endif
#endif

typedef struct {
	unsigned hasSymbols : 1;	/* "Load symbols" */
	unsigned stopsAtStart : 1;	/* "Debug startup": stop where its own start-up code begins */
	unsigned rejected : 1;		/* there was no symbol table for it */
	int handle;			/* Windows's; 0 while it is not loaded */
	char *name;			/* the path, in capitals */
	list *segments;			/* what moduleSegment() gave for each, or 0 until that is asked */
#ifdef BC30
	savedTable TABLE_FAR *table;	/* its symbol table, put away, or 0 */
#endif
} module;

#ifndef TDW
int memoryMissing = 0;
#endif
static char emulator[] = "win87em.dll";
static list *modules = 0;
char emulatorInUse = 0;			/* the program's start made one more use it: REMOTE.C sets it, and execProgram() here */

#ifdef TDW
/* the start of this group is at an odd address, so that these three are not of another source, which would begin at an even one */
int _8087 = 0;				/* the library's; the debugger has its own instead */
char ctrlBreakHit = 0;
char monitorRuns = 0;
static char exitCode[4] = { 0xB4, 0x4C, 0xCD, 0x21 };	/* mov ah, 4Ch / int 21h */
#endif

#ifdef BC30
int far usersOfName(char *name);
#endif

static int found;			/* the number of the module that a search has found */
#if defined(TDW) && defined(PROFILER)
static address programEntry;		/* where the program stood when it had been loaded */
#endif

int far disposeModule(module *m)
{
	dispose(m->name);
	disposeList(m->segments);
	return 1;
}

int far handleOfName(char *name)
{
	return dllFromPath(name);
}

int far dropIfHandle(module *m, int handle, int number)
{
	if (m->handle == handle) {
		if (!m->stopsAtStart && !BY_VERSION(handleOfName, usersOfName)(m->name)) {
			disposeModule(m);
			removeRange(modules, number, 1, 1);
		}
		return 0;
	}
	return 1;
}

/* forget every module but those that are to be stopped at the next time */
void far programEnded(void)
{
	module *m;
	int n;

	n = 1;
	while (listCount(modules) >= n) {
		m = listItem(modules, n);
#ifdef BC30
#ifdef PROFILER
		if (m->stopsAtStart || m->table && stricmp(nameIn(m->name), nameIn(programPath()))) {	/* its counts are still wanted */
#else
		if (m->stopsAtStart) {
#endif
			disposeList(m->segments);
			m->segments = 0;
			m->handle = 0;
			n++;
		} else {
			disposeModule(m);
			removeRange(modules, n, 1, 1);
		}
#else
		if (!m->stopsAtStart) {
			disposeModule(m);
			removeRange(modules, n, 1, 1);
		} else {
			disposeList(m->segments);
			m->segments = 0;
			m->handle = 0;
			n++;
		}
#endif
	}
}

/* Windows has dropped a module */
void far moduleDropped(int handle)
{
	forEach(modules, (visitor)dropIfHandle, (void *)handle);
}

int far hasName(module *m, char *name, int number)
{
	found = number;
	return stricmp(nameIn(m->name), name) ? 1 : 0;
}

/* Windows has loaded a module, or the user names one that is not loaded yet (HANDLE 0). 1 when it was not known */
int far moduleAdded(char *path, int handle, char hasSymbols)
{
	module *m;
	char *name;

	name = nameIn(path);
	toCapitals(path);
	if (!modules)
		modules = newList(0);
	if (forEach(modules, (visitor)hasName, name)) {
		m = newZeroed(sizeof(module));
		if (m) {
			m->hasSymbols = hasSymbols;
			m->name = copyText(path);
			m->handle = handle;
			insertItem(modules, m, 0);
		}
#if defined(BC30) && defined(PROFILER)
		if (hasSymbols) {
			char text[82];

			strcpy(text, name);
			libraryLoaded(text);
		}
#endif
		return 1;
	}
	if (handle) {
		m = listItem(modules, found);
		m->handle = handle;
		removeRange(modules, found, 1, 0);
		insertItem(modules, m, 0);
	}
	return 0;
}

#ifdef BC30
int far usersOfName(char *name)
{
	return usersOfModule(dllFromPath(name));
}
#endif

int far emulatorUses(void)
{
#ifdef BC30
	return usersOfName(emulator);
#else
	return usersOfModule(dllFromPath(emulator));
#endif
}

void far importAddress(char *name, int number, address *to)
{
#ifdef TDW
	procedureThere(handleOfName(name), number, to);
#else
	procedureThere(dllFromPath(name), number, to);
#endif
}

#ifdef TDW
/* ---- the program's memory, and running it, where the DOS debugger has REMOTE.C or its own machine: localTarget of EMPTY.C */

/* The selector for a segment of the first megabyte, for which Windows has nine. MUST: another segment is an error */
static unsigned near pascal selectorForSegment(unsigned segment, int must)
{
	switch (segment) {
	case 0:
		return (unsigned)&_0000H;
	case 0x40:
		return (unsigned)&_0040H;
	case 0xA000:
		return (unsigned)&_A000H;
	case 0xB000:
		return (unsigned)&_B000H;
	case 0xB800:
		return (unsigned)&_B800H;
	case 0xC000:
		return (unsigned)&_C000H;
	case 0xD000:
		return (unsigned)&_D000H;
	case 0xE000:
		return (unsigned)&_E000H;
	case 0xF000:
		return (unsigned)&_F000H;
	}
	if (must)
		fatal("Can't get selector for segment %x", segment);
	return 0;
}

unsigned far selectorIfAny(unsigned segment)
{
	return selectorForSegment(segment, 0);
}

unsigned far pascal lowSelector(unsigned segment)
{
	return selectorForSegment(segment, 1);
}

/* nothing uses these two */
void far nothingToOpen(void)
{
}

void far nothingToClose(void)
{
}

void far pascal fillHere(address to, char c, int n)
{
	farMemset(*(char far **)&to, c, n);
}

void far pascal moveHere(address to, address from, int n)
{
	farMemmove(*(char far **)&to, *(char far **)&from, n);
}

/* target->loadMemory: N bytes of the file into the program's memory; -1 when that memory is not there or goes over the end of the
   segment, and what farRead() gives otherwise.
   bug (read, not run): only the last byte is tried, and N is taken as 16 bits for that */
int far pascal loadHere(int file, address to, long n)
{
	char c;
	unsigned last;

	peekBlock(to.segment, last = to.offset + (unsigned)n - 1, &c, 1);
	if (last < to.offset || memoryMissing)
		return -1;
	return farRead(file, *(char far **)&to, n);
}

/* the same from the program's memory into the file */
int far pascal storeHere(int file, address from, long n)
{
	char c;
	unsigned last;

	peekBlock(from.segment, last = from.offset + (unsigned)n - 1, &c, 1);
	if (last < from.offset || memoryMissing)
		return -1;
	return farWrite(file, *(char far **)&from, n);
}

/* 0 where there is nothing that can be read */
char far pascal readHere(address *from)
{
	char c;

	c = 0;
	peekBlock(from->segment, from->offset, &c, 1);
	return c;
}

void far pascal writeHere(address *to, char c)
{
	pokeBlock(to->segment, to->offset, &c, 1);
}

/* When the program has not ended, it does so itself: where it began it gets the two instructions of exitCode */
void far freeProgram(void)
{
#if defined(BC30) && !defined(PROFILER)
	leaveOwlDispatch();
#endif
	if (programState != PS_ENDED && programState != PS_NONE) {
		programCounter = programEntry;
		writeBlock(exitCode, &programCounter, sizeof(exitCode));
		giveScreen();
		regsOfDebuggee.flags.trap = 0;
		runDebuggee();
	}
	endDebuggee();
	programState = PS_NONE;
	programEntry.segment = 0;
}

int far execProgram(char *name, char *arguments, unsigned *psp)
{
#ifdef BC30
	int answer;
#else
	register int answer;		/* match: register */
#endif
	int users;

	users = emulatorUses();
	*psp = 1;			/* Windows gives no PSP: 1 stands for it, because 0 means that there is no program */
	emulatorInUse = 0;
	giveScreen();
	goToProgram();
	answer = loadDebuggee(name, arguments, remoteConsole);
	if (answer != LOAD_FAILED)
		programEntry = programCounter;
	comeFromProgram();
	emulatorInUse = emulatorUses() > users;
	return answer;
}

/* let the program run until it stops for the debugger. What it writes and asks for in between is done here. With the debugger
   on a screen of its own the program counts as shown while it runs, so that goToProgram() gives it Windows' pointer, but not
   for a single step */
int far runToEvent(void)
{
	char shown;
	int reason;

	shown = programShown;
	programShown = programShown || !regsOfDebuggee.flags.trap && displayMode == DISPLAY_TWO;
	goToProgram();
	for (;;) {
#ifdef PROFILER
		programRunning = 1;
		reason = runDebuggee();
		programRunning = 0;
		switch (reason) {
#else
		switch (reason = runDebuggee()) {
#endif
		case STOP_MESSAGE:
			remoteConsole(0);
			continue;
		case STOP_QUESTION:
			answerWindows(remoteConsole(1));
			continue;
		case STOP_MODULE:
#ifdef BC30
			if (stopsAtStart(1)) {
				loadSymbolsFor(programCs);
				break;
			}
			continue;
#else
			if (!stopsAtStart(1))
				continue;
			loadSymbolsFor(programCs);
			break;
#endif
		}
#ifdef BC30
		comeFromProgram();
		programShown = shown;
		return reason;
	}
#else
		break;
	}
	comeFromProgram();
	programShown = shown;
	return reason;
#endif
}
#endif

int far windowsModules(void)
{
	return listCount(modules);
}

/* what a handle of a block of memory points to */
void far * far lockedHandle(int handle, int isLocal)
{
	return blockOfHandle(handle, isLocal);
}

void far setHasSymbols(int number, int on)
{
	((module *)listItem(modules, number))->hasSymbols = on;
}

/* segment NUMBER of the module with HANDLE, counted from 1; 0 when there are no more. Handle 0 is the program itself (inferred) */
int far segmentOfModule(int number, int handle)
{
	return moduleSegment(number, handle);
}

void far findSegments(module *m)
{
	int segment;
	int n;

	if (!m->segments && m->handle) {
		m->segments = newList(0);
		for (n = 1; (segment = segmentOfModule(n, m->handle)) != 0; n++)
			addItem(m->segments, (void *)segment);
	}
}

/* the segments of the module in the file PATH, whose extension does not matter; 0 when it is not known */
list * far segmentsOf(char *path)
{
	module *m;
	char name[20];
	char other[80];
	int n;

	strcpy(name, nameIn(path));
	cutExt(name);
	for (n = 1; listCount(modules) >= n; n++) {
		m = listItem(modules, n);
		strcpy(other, m->name);
		cutExt(other);
		if (stricmp(name, nameIn(other)) == 0) {
			findSegments(m);
			return m->segments;
		}
	}
	return 0;
}

int far moduleHasSymbols(int number)
{
	return ((module *)listItem(modules, number))->hasSymbols;
}

int far moduleRejected(int number)
{
	return ((module *)listItem(modules, number))->rejected;
}

void far rejectModule(int number)
{
	((module *)listItem(modules, number))->rejected = 1;
}

int far stopsAtStart(int number)
{
	return ((module *)listItem(modules, number))->stopsAtStart;
}

/* the handle of the module in the file PATH, or 0 */
int far handleOfPath(char *path)
{
	return !forEach(modules, (visitor)hasName, nameIn(path)) ? moduleHandle(found) : 0;
}

int far moduleHandle(int number)
{
	return ((module *)listItem(modules, number))->handle;
}

char * far dllName(int number)
{
#ifdef TDW
	return listCount(modules) < number ? 0 : ((module *)listItem(modules, number))->name;
#else
	return listCount(modules) < number ? 0 : nameIn(((module *)listItem(modules, number))->name);
#endif
}

void far setStopsAtStart(int number, int on)
{
	((module *)listItem(modules, number))->stopsAtStart = on;
}

int far hasSegment(module *m, void *segment, int number)
{
	if (m->hasSymbols) {
		findSegments(m);
		if (findItem(m->segments, segment)) {
			found = number;
			return 0;
		}
	}
	return 1;
}

/* the number of the module that has SEGMENT and may have symbols, or 0 */
int far moduleOfSegment(unsigned segment)
{
	found = 0;
	forEach(modules, (visitor)hasSegment, (void *)segment);
	return found;
}

int far segmentOfProgram(int number)
{
	return segmentOfModule(number, 0);
}

/* where the window procedure of WINDOW is */
void far windowProcedure(int window, address *to)
{
	procedureOfWindow(window, to);
}

#ifdef BC30
int far isEnhanced(void)
{
#ifdef TDW
	return isEnhancedMode();
#else
	return enhancedMode();
#endif
}
#endif

int far usesEmulator(void)
{
	return emulatorInUse;
}

/* call VISIT for all segments of the modules that may have symbols, up to the first that may not. It gets the number of
   the library, from dllNumber(), in the high byte and the segment's own in the low one */
void far forEachSegment(segmentVisitor visit, int context)
{
	module *m;
	int number;
	int n;
	int library;

	if (isWindows()) {
		for (number = 1; listCount(modules) >= number; number++) {
			m = listItem(modules, number);
			if (!moduleHasSymbols(number))
				break;
			findSegments(m);
			library = dllNumber(m->name);
			for (n = 1; listCount(m->segments) >= n; n++)
				visit((int)listItem(m->segments, n), (library << 8) + n, context);
		}
	}
}

#ifdef BC30
/* The access rights and the limit of SELECTOR on this machine; RIGHTS is 0 when it is not valid. Turbo Debugger for Windows calls it
   as describeSelector(). In the others nothing calls it: there the program is on the other machine, and REMOTE.C asks that one */
#ifdef TDW
void far describeSelector(unsigned selector, unsigned *rights, unsigned *limit)
#else
void far describeOwnSelector(unsigned selector, unsigned *rights, unsigned *limit)
#endif
{
	*rights = 0;
	_AX = selector;
	asm	.286p
	asm	lar	bx, ax
	asm	jnz	notValid
	*rights = _BX;
	asm	lsl	bx, ax
	*limit = _BX;
notValid:;
}

/* ---- the symbol tables of the modules */
int far forgetTable(module *m)
{
	if (m->table) {
		m->table->sorting = 0;
		useSavedTable(m->table);
#ifdef TDW
		disposeTables();
#endif
		forgetSavedTable(m->table);
		m->table = 0;
	}
	return 1;
}

void far forgetTables(void)
{
	forEach(modules, (visitor)forgetTable, 0);
}

void far keepTable(char *path)
{
	found = 0;
	if (!forEach(modules, (visitor)hasName, nameIn(path)))
		putTableAway(&((module *)listItem(modules, found))->table, path);
}

int far useTable(char *path)
{
	module *m;

	found = 0;
	if (!forEach(modules, (visitor)hasName, nameIn(path))) {
		m = listItem(modules, found);
		if (m->table) {
			useSavedTable(m->table);
			return 1;
		}
	}
	return 0;
}

static int walked;			/* the number of the module that nextTable() was at */

void far firstTable(void)
{
	walked = 0;
}

savedTable TABLE_FAR * far nextTable(void)
{
	module *m;

	while ((m = listItem(modules, ++walked)) != 0)
		if (m->table)
			return m->table;
	return 0;
}

#ifdef PROFILER
/* calls SEARCH with the table of the program and of each library in use until it returns 0, and ends with the table that was in use
   before when RETURNS is not 0; else it leaves out that one.
   bug (read, not run): for a program of DOS, SEARCH does not get WHAT */
void far searchTables(int (far *search)(void *what), int returns, void *what)
{
	savedTable far *t;
	savedTable far *before;

	before = currentTable;
	saveProfile();
	if (isWindows()) {
		firstTable();
		while ((t = nextTable()) != 0) {
			if (t == before && !returns)
				continue;
			useSavedTable(t);
			if (!search(what))
				break;
		}
		if (returns)
			useSavedTable(before);
	} else
		((int (far *)(void))search)();
}
#endif
#endif
