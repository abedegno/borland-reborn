/* target: ovr102 */
/* opts: -mm -O -d -Y -Z */
/* DOSSHELL.C: runs DOS's command processor, or the user's editor. While it runs, the upper part of the memory of the
   program that is debugged is in the file swap.$$$ */
#include <dos.h>
#include <fcntl.h>
#include <io.h>
#include <sys\stat.h>
#include "B5.H"
#include "E1.H"
#include "A3.H"
#include "A4.H"
#include "C1.H"
#include "C2.H"
#include "C3.H"
#include "C5.H"

#define LINE_SIZE	128		/* of DOS's command line */
#define KEPT_PARAGRAPHS	0x10		/* the program's PSP stays */

#define SWAP_IN_FAILED	5		/* messages: "Error swapping in user program, program reloaded" */
#define NO_EDITOR	6		/* "Edit program not specified" */
#define SWAP_OUT_FAILED	7		/* "Can't swap user program to disk" */
#define NO_SHELL	8		/* "Can't execute DOS command processor" */
#define WHILE_RESIDENT	87		/* errors: "Can't do this when Turbo Debugger is resident" */

typedef struct { char bytes[16]; } memoryBlock;		/* DOS's header of a block of memory */
#define HEADEROF(segment)	(*(memoryBlock far *)MK_FP((segment) - 1, 0))

static char swapName[] = "swap.$$$";
static char swappedOut = 0;

extern char exitText[];			/* 5910h: "Type EXIT to return to Turbo Debugger..." */

static int swapFile;
static unsigned swappedSize;		/* paragraphs */
static char far *swappedMemory;		/* only its segment is ever set */
static memoryBlock keptBlock;		/* the header of the program's block, which DOS changes */
static char fileName[82];
static unsigned fullSize;		/* paragraphs of the whole program */
char inShell;

int printf(char *format, ...);
int far largestDosBlock(void);		/* MEMORY.C: in paragraphs */

/* gives DOS the program's memory, or as much of it as shellSwapSize says. 0 when the disk fails */
static int near swapOut(void)
{
	register int ok = 1;
	int largest;

	if (currentPsp == 0 || monitorRuns || programState == PS_ENDED || linkOpen)
		return ok;
	if (shellSwapSize != 0 && largestDosBlock() >= shellSwapSize)
		return ok;
	if ((largest = largestDosBlock()) != 0)
		allocmem(largest, (unsigned *)&largest);	/* so that the program's block cannot grow */
	fullSize = setblock(currentPsp, 0xFFFF);		/* fails, and answers how large it can be */
	if (largest != 0)
		freemem(largest);
	swappedSize = fullSize - KEPT_PARAGRAPHS;
	if (shellSwapSize > 0 && swappedSize > shellSwapSize)
		swappedSize = shellSwapSize;
	strcpy(fileName, swapName);
	absolutePath(fileName);
	if ((swapFile = open(fileName, O_CREAT | O_TRUNC | O_RDWR | O_BINARY, S_IREAD | S_IWRITE)) > 0) {
		FP_SEG(swappedMemory) = currentPsp + fullSize - swappedSize;
		keptBlock = HEADEROF(currentPsp);
		if (farWrite(swapFile, swappedMemory, (unsigned long)swappedSize << 4) < 0) {
			close(swapFile);
			unlink(fileName);
		} else {
			swappedOut = 1;
			setblock(currentPsp, fullSize - swappedSize);
			lseek(swapFile, 0L, SEEK_SET);
			return ok;
		}
	}
	ok = 0;
	return ok;
}

/* takes the memory back. 0 when it is not all there again */
static int near swapIn(void)
{
	register int ok = 1;

	if (swappedOut) {
		swappedOut = 0;
		if (setblock(currentPsp, fullSize) != -1
		 || farRead(swapFile, swappedMemory, (unsigned long)swappedSize << 4) == -1)
			ok = 0;
		HEADEROF(currentPsp) = keptBlock;
		close(swapFile);
		unlink(fileName);
	}
	return ok;
}

/* bug: the editor's command (up to 81 characters) and the name together can be longer than the line */
int far pascal editFile(register char *name)
{
	char line[LINE_SIZE];

	if (editor[0] != 0) {
		strcpy(line, editor);
		strcat(line, blankText);
		strcat(line, name);
		runInShell(line, 0);
		suspendFiles();			/* so that a file that shows is read again */
		reopenFiles();
		return 1;
	}
	showMessage(&messages[NO_EDITOR]);
	return 0;
}

int far pascal runInShell(char *command, int showHint)
{
	int page = started.page;
	videoState kept;
	int result;
	register int ok;

	inShell = 1;
	if (isResident) {
		showMessage(&errors[WHILE_RESIDENT]);	/* bug: inShell stays 1 */
		return 0;
	}
	if (!swapOut()) {
		inShell = 0;
		showMessage(&messages[SWAP_OUT_FAILED]);
		return 0;
	}
	kept = program;
	hideMouse();
	if (displayMode == DISPLAY_TWO) {
		clearOnShell();
		setCursor(program.page, 0, 0);
	} else {
		if (displayMode == DISPLAY_FLIP)
			started.page = own.page;
		showStartScreen();
	}
	seg019_0A3F();
	if (showHint)
		printf("%s", exitText);
	restoreStartVectors();
	result = runShell(command);
	useOwnVectors();
	ok = swapIn();
	cursorOff();
	takeScreen(0);
	program = kept;
	started.page = page;
	redraw = 1;
	redrawAll();
	showScreen();
	if (currentWindow)
		markLine(currentWindow, PM_SHOW);
	showMouse();
	if (result == -1)
		showMessage(&messages[NO_SHELL]);
	if (!ok) {
		showMessage(&messages[SWAP_IN_FAILED]);
		startAgain();
	}
	inShell = 0;
	return 1;
}
