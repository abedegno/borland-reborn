/* target: ovr129 */
/* tprof: ovr112 */
/* tdw: seg005_13B6 */
/* td286: seg027 */
/* td286 bc30: seg028 */
/* opts: -mm -O -d -Y -Z */
/* td bc30 opts: -mm -O -d -Y */
/* tprof bc30: ovr120 */
/* tdw bc30: seg006_18EC */
/* tprofw bc30: seg026_0000 */
/* td bc30: ovr135 */
/* STARTUP.C: what the debugger makes once, at the start: the memory for its windows, their list, and the table of the help
   file */
#include <fcntl.h>
#include "HELP.H"
#include "EMS.H"
#include "VECTORS.H"
#include "STARTUP.H"
#include "TOOLS.H"
#include "TEXTS.H"

#if defined(BC30) && defined(TDW) && !defined(PROFILER)
extern unsigned subjectCount;
extern readFile *helpFile;		/* HELP.C. The order of the variables shows that no header had these two */
#else
extern readFile *helpFile;		/* HELP.C. The order of the variables in 3.0 shows that no header had these two */
extern unsigned subjectCount;
#endif
extern char hasNumberedCalls;		/* TOOLS.C */
extern unsigned far interruptCode[];	/* a table of the start-up module; NOPs when it is not used */
#define TWO_NOPS	0x9090
#define NUMBERED_CALLS	128

#define PAGE		0x4000		/* of expanded memory */
#define MOST_ROWS	25
#define SPARE_CELLS	700

#ifndef INSTALLER
void far openHelpFile(void)
{
	int n;

	if ((helpFile = openAnywhere(helpFileName, O_RDONLY | O_BINARY)) != 0) {
		helpFile->flags |= RF_KEEP;
		subjectCount = readIntegerFromFile(helpFile);
		for (n = 0; n < HELP_TOPICS; n++)
			TOPIC_LENGTH(n) = readIntegerFromFile(helpFile);
		helpLoaded = 1;
	} else
		helpLoaded = -1;
}
#endif

void far startSavedAreas(void)
{
#if defined(TDW) || defined(TD286)
	areaSize = 0xFC00;
#else
	if (monitorRuns)
		areaSize = 0x7800;
	else if (heightOf(&largestScreen) > MOST_ROWS)
		areaSize = 0x5000;
	else
		areaSize = 0x3000;
#endif
#ifndef INSTALLER
	if (emsForSavedAreas(blockPages = areaSize / PAGE + (areaSize % PAGE ? 1 : 0))) {
#ifdef TD286
		_DX = emsSegment;		/* match: the two halves of a far pointer in registers first */
		_AX = 0;
		blockAddress.segment = _DX;
		blockAddress.offset = _AX;
#else
		blockAddress.segment = emsSegment;
		blockAddress.offset = 0;
#endif
	} else
#endif
	if ((*(void far **)&blockAddress = farmalloc(areaSize)) == 0)
		fatal(noMemoryText);
	limitOfBlock = blockAddress.offset;
	areaInReserve = takeArea(SPARE_CELLS);
	keptInReserve = newZeroed(RESERVE);
}

void far startWindows(void)
{
	windows = newList(5);
	frontWindow = 0;
}

#if !defined(TDW) && !defined(TD286)
void far checkNumberedCalls(void)
{
	int n;

	for (n = 0; n < NUMBERED_CALLS; n++)
		if (interruptCode[n] != TWO_NOPS)
			break;
	if (n != NUMBERED_CALLS)
		hasNumberedCalls = 1;
}
#endif
