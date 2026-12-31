/* target: ovr102 */
/* tprof: ovr126 */
/* tdw: seg016_11D6 */
/* td286: seg053 */
/* td286 bc30: seg056 */
/* opts: -mm -O -d -Y -Z */
/* tprof bc30: ovr135 */
/* tdw bc30: seg017_1372 */
/* tprofw bc30: seg031_0694 */
/* td bc30: ovr106 */
/* DOSSHELL.C: runs DOS's command processor, or the user's editor. While it runs, the upper part of the memory of the
   program that is debugged is in the file swap.$$$. Turbo Debugger for Windows starts the editor as a program of Windows, and swaps
   nothing */
#include <dos.h>
#include <fcntl.h>
#include <io.h>
#include <sys\stat.h>
#include "MESSAGES.H"
#include "VIDEO.H"
#include "FILES.H"
#include "LOADPROG.H"
#include "REMOTE.H"
#include "CONFIG.H"
#include "SHELL.H"
#include "TOOLS.H"
#include "TEXTS.H"
#ifdef TD286
#include "PROTECT.H"
#endif
#ifdef TDW
#include "WINAPI.H"
#endif

#define DOS_LINE	128		/* of DOS's command line */
#define KEPT_PARAGRAPHS	0x10		/* the program's PSP stays */

#define SWAP_IN_FAILED	5		/* messages: "Error swapping in user program, program reloaded" */
#define NO_EDITOR	6		/* "Edit program not specified" */
#define SWAP_OUT_FAILED	7		/* "Can't swap user program to disk" */
#define NO_SHELL	8		/* "Can't execute DOS command processor" */

#if !defined(TDW) && !defined(TD286)	/* TD286.EXE swaps nothing: its part in real mode runs the shell */
typedef struct { char bytes[16]; } memoryBlock;		/* DOS's header of a block of memory */
#define HEADEROF(segment)	(*(memoryBlock far *)MK_FP((segment) - 1, 0))

static char swapName[] = "swap.$$$";
static char swappedOut = 0;

static unsigned swappedSize;		/* paragraphs */
static char far *swappedMemory;		/* only its segment is ever set */
static unsigned fullSize;		/* paragraphs of the whole program */
static memoryBlock keptBlock;		/* the header of the program's block, which DOS changes */
static char fileName[BY_VERSION(82, 81)];
static int swapFile;
#endif
char runningShell;

#if !defined(TDW) && !defined(TD286)

/* gives DOS the program's memory, or as much of it as shellSwapSize says. 0 when the disk fails */
static int near swapOut(void)
{
	int ok = 1;
	int largest;

	if (pspNow == 0 || monitorRuns || programState == PS_ENDED || linkOpen)
		return ok;
	if (shellSwapSize != 0 && largestDosBlock() >= shellSwapSize)
		return ok;
	largest = largestDosBlock();
	if (largest)
		allocmem(largest, (unsigned *)&largest);	/* so that the program's block cannot grow */
	fullSize = setblock(pspNow, 0xFFFF);		/* fails, and answers how large it can be */
	if (largest != 0)
		freemem(largest);
	swappedSize = fullSize - KEPT_PARAGRAPHS;
	if (shellSwapSize > 0 && swappedSize > shellSwapSize)
		swappedSize = shellSwapSize;
	strcpy(fileName, swapName);
	absolutePath(fileName);
	if ((swapFile = open(fileName, O_CREAT | O_TRUNC | O_RDWR | O_BINARY, S_IREAD | S_IWRITE)) > 0) {
		FP_SEG(swappedMemory) = pspNow + fullSize - swappedSize;
		keptBlock = HEADEROF(pspNow);
		if (farWrite(swapFile, swappedMemory, (unsigned long)swappedSize << 4) < 0) {
			close(swapFile);
			unlink(fileName);
			ok = 0;
		} else {
			swappedOut = 1;
			setblock(pspNow, fullSize - swappedSize);
			lseek(swapFile, 0L, SEEK_SET);
		}
	} else
		ok = 0;
	return ok;
}

/* takes the memory back. 0 when it is not all there again */
static int near swapIn(void)
{
	int ok = 1;

	if (swappedOut) {
		swappedOut = 0;
		if (setblock(pspNow, fullSize) != -1
		 || farRead(swapFile, swappedMemory, (unsigned long)swappedSize << 4) == -1)
			ok = 0;
		HEADEROF(pspNow) = keptBlock;
		close(swapFile);
		unlink(fileName);
	}
	return ok;
}
#endif

/* bug (read, not run): the editor's command (up to 81 characters) and the name together can be longer than the line */
int far pascal editFile(char *name)
{
	char line[DOS_LINE];

	if (editor[0] != 0) {
		strcpy(line, editor);
		strcat(line, blankText);
		strcat(line, name);
		runInShell(line, 0);
#ifndef PROFILER
		suspendFiles();			/* so that a file that shows is read again */
		reopenFiles();
#endif
		return 1;
	}
	showMessage(&messages[NO_EDITOR]);
	return 0;
}

#ifdef TDW
/* The command becomes a program of Windows, and the debugger goes on at once.
   bug (read, not run): the second argument is 0, which Windows takes as SW_HIDE, so the program's window does not show */
int far pascal runInShell(char *command, int showHint)
{
	runningShell = 1;
	WinExec(command, SW_HIDE);
	cursorOff();
	takeScreen(0);
	redraw = 1;
	redrawAll();
	if (frontWindow)
		markLine(frontWindow, PM_SHOW);
	runningShell = 0;
	return 1;
}
#else
int far pascal runInShell(char *command, int showHint)
{
#ifdef BC30				/* match: the order that suits each program */
	int result, ok;
	int page = firstVideo.page;
	videoState kept;
#else
#ifdef TD286
	int page = firstVideo.page;
	videoState kept;
	int result;
#else
	videoState kept;
	int result;
	int page = firstVideo.page;
#endif
#endif

	runningShell = 1;
#ifndef PROFILER
	if (isResident) {
		showMessage(&errors[WHILE_RESIDENT]);	/* bug (read, not run): runningShell stays 1 */
		return 0;
	}
#endif
#ifndef TD286
	if (!swapOut()) {
		runningShell = 0;
		showMessage(&messages[SWAP_OUT_FAILED]);
		return 0;
	}
#endif
	kept = screenOfProgram;
	hideMouse();
	if (displayMode == DISPLAY_TWO) {
		clearOnShell();
		setCursor(screenOfProgram.page, 0, 0);
	} else {
		if (displayMode == DISPLAY_FLIP)
			firstVideo.page = ourScreen.page;
		showStartScreen();
	}
	restoreStartMouse();
	if (showHint)
		printf("%s", exitText);
	{
#ifndef BC30
		int ok;		/* match: in a block of its own it has its place on the stack in both programs */
#endif

#ifndef TD286
		restoreStartVectors();
#endif
#ifdef TD286
		result = realShell(command);
#else
		result = runShell(command);
#endif
#ifndef TD286
		useOwnVectors();
		ok = swapIn();
#endif
		cursorOff();
		takeScreen(0);
		screenOfProgram = kept;
		firstVideo.page = page;
		redraw = 1;
		redrawAll();
		showScreen();
		if (frontWindow)
			markLine(frontWindow, PM_SHOW);
		showMouse();
		if (result == -1)
			showMessage(&messages[NO_SHELL]);
		/* bug (read, not run): TD286.EXE never sets ok, for it swaps nothing, and still asks it: the program is loaded again
		   whenever the word on the stack happens to be 0 */
		if (!ok) {
			showMessage(&messages[SWAP_IN_FAILED]);
			startAgain();
		}
	}
	runningShell = 0;
	return 1;
}
#endif
