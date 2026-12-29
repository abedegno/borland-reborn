/* target: seg047 */
/* opts: -mm -O -d -Y -Z -B -Tm5 */
/* match: -B, though nothing here needs TASM: the relocations of TD.EXE are in the order that TASM gives them */
/* DLLS.C: the modules of a Windows program: the program itself and its libraries. The other side of the link tells when
   Windows loads one and drops one (ovr162), and is asked for everything that only Windows knows. Modules are numbered from 1 */
#include "FILES.H"
#include "WINPROG.H"
#include "REMOTE.H"
#include "TOOLS.H"

typedef struct {
	unsigned hasSymbols : 1;	/* "Load symbols" */
	unsigned stopsAtStart : 1;	/* "Debug startup": stop where its own start-up code begins */
	unsigned rejected : 1;		/* there was no symbol table for it */
	int handle;			/* Windows's; 0 while it is not loaded */
	char *name;			/* the path, in capitals */
	list *segments;			/* what moduleSegment() gave for each, or 0 until that is asked */
} module;

int memoryMissing = 0;
static char emulator[] = "win87em.dll";
static list *modules = 0;
char emulatorInUse = 0;			/* set by ovr162 when the program's start made one more use it */

static int found;			/* the number of the module that a search has found */

int far disposeModule(register module *m)
{
	dispose(m->name);
	disposeList(m->segments);
	return 1;
}

int far handleOfName(register char *name)
{
	return dllFromPath(name);
}

int far dropIfHandle(register module *m, int handle, register int number)
{
	if (m->handle == handle) {
		if (!m->stopsAtStart && !handleOfName(m->name)) {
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
	register module *m;
	register int n;

	n = 1;
	while (listCount(modules) >= n) {
		m = listItem(modules, n);
		if (!m->stopsAtStart) {
			disposeModule(m);
			removeRange(modules, n, 1, 1);
		} else {
			disposeList(m->segments);
			m->segments = 0;
			m->handle = 0;
			n++;
		}
	}
}

/* Windows has dropped a module */
void far moduleDropped(register int handle)
{
	forEach(modules, (visitor)dropIfHandle, (void *)handle);
}

int far hasName(register module *m, char *name, register int number)
{
	found = number;
	return stricmp(nameIn(m->name), name) ? 1 : 0;
}

/* Windows has loaded a module, or the user names one that is not loaded yet (HANDLE 0). 1 when it was not known */
int far moduleAdded(char *path, register int handle, char hasSymbols)
{
	register module *m;
	char *name;

	name = nameIn(path);
	toCapitals(path);
	if (!modules)
		modules = newList(0);
	if (forEach(modules, (visitor)hasName, name)) {
		if ((m = newZeroed(sizeof(module))) != 0) {
			m->hasSymbols = hasSymbols;
			m->name = copyText(path);
			m->handle = handle;
			insertItem(modules, m, 0);
		}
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

int far emulatorUses(void)
{
	return usersOfModule(dllFromPath(emulator));
}

void far importAddress(char *name, register int number, register address *to)
{
	procedureThere(dllFromPath(name), number, to);
}

int far windowsModules(void)
{
	return listCount(modules);
}

/* what a handle of a block of memory points to */
void far * far lockedHandle(register int handle, register int isLocal)
{
	return blockOfHandle(handle, isLocal);
}

void far setHasSymbols(register int number, register int on)
{
	((module *)listItem(modules, number))->hasSymbols = on;
}

/* segment NUMBER of the module with HANDLE, counted from 1; 0 when there are no more. Handle 0 is the program itself (inferred) */
int far segmentOfModule(register int number, register int handle)
{
	return moduleSegment(number, handle);
}

void far findSegments(register module *m)
{
	int segment;
	register int n;

	if (!m->segments && m->handle) {
		m->segments = newList(0);
		for (n = 1; (segment = segmentOfModule(n, m->handle)) != 0; n++)
			addItem(m->segments, (void *)segment);
	}
}

/* the segments of the module in the file PATH, whose extension does not matter; 0 when it is not known */
list * far segmentsOf(char *path)
{
	register module *m;
	char name[20];
	char other[80];
	register int n;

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

int far moduleHasSymbols(register int number)
{
	return ((module *)listItem(modules, number))->hasSymbols;
}

int far moduleRejected(register int number)
{
	return ((module *)listItem(modules, number))->rejected;
}

void far rejectModule(register int number)
{
	((module *)listItem(modules, number))->rejected = 1;
}

int far stopsAtStart(register int number)
{
	return ((module *)listItem(modules, number))->stopsAtStart;
}

/* the handle of the module in the file PATH, or 0 */
int far handleOfPath(register char *path)
{
	return !forEach(modules, (visitor)hasName, nameIn(path)) ? moduleHandle(found) : 0;
}

int far moduleHandle(register int number)
{
	return ((module *)listItem(modules, number))->handle;
}

char * far dllName(register int number)
{
	return listCount(modules) < number ? 0 : nameIn(((module *)listItem(modules, number))->name);
}

void far setStopsAtStart(register int number, register int on)
{
	((module *)listItem(modules, number))->stopsAtStart = on;
}

int far hasSegment(register module *m, void *segment, register int number)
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
int far moduleOfSegment(register unsigned segment)
{
	found = 0;
	forEach(modules, (visitor)hasSegment, (void *)segment);
	return found;
}

int far segmentOfProgram(register int number)
{
	return segmentOfModule(number, 0);
}

/* where the window procedure of WINDOW is */
void far windowProcedure(register int window, register address *to)
{
	procedureOfWindow(window, to);
}

int far usesEmulator(void)
{
	return emulatorInUse;
}

/* call VISIT for all segments of the modules that may have symbols, up to the first that may not. It gets the number of
   the library, from dllNumber(), in the high byte and the segment's own in the low one */
void far forEachSegment(segmentVisitor visit, int context)
{
	register module *m;
	int number;
	int library;
	register int n;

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
