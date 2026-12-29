/* target: ovr129 */
/* opts: -mm -O -d -Y -Z */
/* STARTUP.C: what the debugger makes once, at the start: the memory for its windows, their list, and the table of the help
   file */
#include <fcntl.h>
#include "B4.H"
#include "A4.H"

extern char noMemoryText[];		/* 58FEh: "Not enough memory" */
extern readFile *helpFile;		/* HELP.C */
extern unsigned topicCount;
extern char helpLoaded;			/* 1 when the table is there, -1 when not */
extern unsigned far interruptCode[];	/* seg001_02FA: a table of the start-up module; NOPs when it is not used */
#define TWO_NOPS	0x9090
#define NUMBERED_CALLS	128

/* COVERED.C: the block for what windows cover */
extern unsigned blockSize;
extern char blockPages;
extern unsigned blockStart, blockSegment;
extern unsigned blockEnd;
extern unsigned char spareArea;		/* for the message box when memory is out */
extern void *reserve;

#define PAGE		0x4000		/* of expanded memory */
#define MOST_ROWS	25
#define SPARE_CELLS	700
#define RESERVE		1400

void far *farmalloc(unsigned long size);

void far openHelpFile(void)
{
	register int n;

	if ((helpFile = openAnywhere(helpFileName, O_RDONLY | O_BINARY)) != 0) {
		helpFile->flags |= RF_KEEP;
		topicCount = readIntegerFromFile(helpFile);
		for (n = 0; n < HELP_TOPICS; n++)
			topicLengths[n] = readIntegerFromFile(helpFile);
		helpLoaded = 1;
	} else
		helpLoaded = -1;
}

void far startSavedAreas(void)
{
	if (monitorRuns)
		blockSize = 0x7800;
	else if (heightOf(&largestScreen) > MOST_ROWS)
		blockSize = 0x5000;
	else
		blockSize = 0x3000;
	if (emsForSavedAreas(blockPages = blockSize / PAGE + (blockSize % PAGE ? 1 : 0))) {
		blockSegment = emsSegment;
		blockStart = 0;
	} else if ((*(void far **)&blockStart = farmalloc(blockSize)) == 0)
		fatal(noMemoryText);
	blockEnd = blockStart;
	spareArea = takeArea(SPARE_CELLS);
	reserve = newZeroed(RESERVE);
}

void far startWindows(void)
{
	windows = newList(5);
	currentWindow = 0;
}

void far checkNumberedCalls(void)
{
	register int n;

	for (n = 0; n < NUMBERED_CALLS; n++)
		if (interruptCode[n] != TWO_NOPS)
			break;
	if (n != NUMBERED_CALLS)
		hasNumberedCalls = 1;
}
