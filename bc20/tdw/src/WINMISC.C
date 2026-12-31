/* tdw: seg037_16DE */
/* opts: -mm -O -d */
/* tdw bc30: seg048_0000 */
/* tprofw bc30: seg041_0000 */
/* WINMISC.C: small functions around Windows': message boxes, modules, memory in use; and the memory for the library's malloc() */
#include <dos.h>
#include "WINAPI.H"
#include "WINDEBUG.H"
#include "WINSELF.H"

#define DOS_VERSION	0x30		/* a function of DOS */
#define PATH_LENGTH	80		/* what the callers of ownFileName() have room for */

#ifdef BC30
/* does Windows run in 386 enhanced mode? */
int far isEnhancedMode(void)
{
	return (GetWinFlags() & WF_ENHANCED) != 0;
}

#endif
/* a text of a Windows file becomes one in the characters of the screen */
void far fromAnsi(char *text)
{
	AnsiToOem(text, text);
}

#ifndef BC30		/* match: the order of the variables */
static char *heapStart = 0;		/* 0: it was not asked for yet */
#endif
static char *heapTop;			/* up to here it has been given away */
static char *heapEnd;
#ifdef PROFILER
HANDLE ownHandle;			/* the profiler's own, from Windows; WINMAIN.C has it in TDW.EXE */
#endif

#ifdef PROFILER
#define PRODUCT		"Turbo Profiler"
#else
#define PRODUCT		"Turbo Debugger"
#endif

#ifdef BC30
static char boxTitle[] = PRODUCT;
#else
#define boxTitle	PRODUCT
#endif

/* a message box of Windows with an OK button */
void far sayInWindow(char *text)
{
	MessageBox(0, text, boxTitle, MB_OK);
}

/* the same with an exclamation mark */
void far warnInWindow(char *text)
{
	MessageBox(0, text, boxTitle, MB_ICONEXCLAMATION);
}

/* the address of a window's procedure; its segment is 0 when there is no such window */
void far procedureOfWindow(int window, address *to)
{
	to->segment = 0;
	if (IsWindow(window))
		*(long *)to = GetWindowLong(window, GWL_WNDPROC);
}

/* the address of an exported function, by its number */
void far procedureThere(int module, int number, address *to)
{
	*(FARPROC *)to = GetProcAddress(module, (char far *)(long)number);
}

/* the handle of a module, or 0 */
int far dllFromPath(char *path)
{
	return GetModuleHandle(path);
}

/* the full name of TDW.EXE */
void far ownFileName(char *to)
{
	GetModuleFileName(ownHandle, to, PATH_LENGTH);
}

/* for "Get info": the version of DOS, and how much memory Windows still has */
void far memoryInWindows(windowsMemory *to)
{
	int flags;

	flags = GetWinFlags();
	to->dosVersion = bdos(DOS_VERSION, 0, 0);
	to->banked = GetFreeSpace(0);
	to->notBanked = GetFreeSpace(GMEM_NOT_BANKED);
	to->largest = GlobalCompact(0);
	to->largeFrame = (flags & WF_LARGEFRAME) != 0;
	to->smallFrame = (flags & WF_SMALLFRAME) != 0;
	if (!to->largeFrame && !to->smallFrame)
		to->banked = 0;
}

/* a block of Windows' memory. In protected mode its selector stays the same without a lock */
void far * far windowsBlock(unsigned size)
{
	HANDLE block;
	void far *at;

#ifdef BC30
	block = GlobalAlloc(GMEM_MOVEABLE, size == 0 ? 0x10000L : size);
#else
	block = GlobalAlloc(GMEM_MOVEABLE, size);
#endif
	at = GlobalLock(block);
	GlobalUnlock(block);
	return at;
}

/* ---- in place of the library's: the heap is one block of the local heap, as large as it can be */

#ifdef BC30
static char *heapStart = 0;		/* 0: it was not asked for yet */
#endif

static void near startHeap(void)
{
	HANDLE block;

	if (heapStart == 0) {
		block = LocalAlloc(LMEM_ZEROINIT | LMEM_NOCOMPACT, LocalCompact(0));
		heapStart = heapTop = LocalLock(block);
		heapEnd = heapStart + LocalSize(block);
	}
}

/* what the heap can still grow by */
unsigned far coreleft(void)
{
	return heapEnd - heapTop;
}

/* the library's: the heap ends at END from now on; -1 when that is outside the block */
int far __brk(char *end)
{
	startHeap();
	if (end < heapStart || end > heapEnd)
		return -1;
	heapTop = end;
	return 0;
}

/* the library's: MORE bytes at the end of the heap, or -1 */
void * far __sbrk(int more)
{
	char *old;
	char *end;

	startHeap();
	old = end = heapTop;
	end += more;
	if (end < heapStart || end > heapEnd)
		return (void *)-1;
	heapTop = end;
	return old;
}
